package starling.extensions.animate
{
   import starling.assets.AssetManager;
   
   public class AnimAssetManager extends AssetManager
   {
      
      private static var sNames:Vector.<String> = new Vector.<String>(0);
      
      public function AnimAssetManager()
      {
         super();
         registerFactory(new AnimationAtlasFactory(),10);
      }
      
      override public function addAsset(name:String, asset:Object, type:String = null) : void
      {
         if(type == null && asset is AnimationAtlas)
         {
            type = "animationAtlas";
         }
         super.addAsset(name,asset,type);
      }
      
      public function getAnimationAtlas(name:String) : AnimationAtlas
      {
         return getAsset("animationAtlas",name) as AnimationAtlas;
      }
      
      public function getAnimationAtlasNames(prefix:String = "", out:Vector.<String> = null) : Vector.<String>
      {
         return getAssetNames("animationAtlas",prefix,true,out);
      }
      
      public function createAnimation(name:String) : Animation
      {
         var atlas:AnimationAtlas = null;
         var atlasNames:Vector.<String> = getAnimationAtlasNames("",sNames);
         var animation:Animation = null;
         for each(var atlasName:String in atlasNames)
         {
            atlas = getAnimationAtlas(atlasName);
            if(atlas.hasAnimation(name))
            {
               animation = atlas.createAnimation(name);
               break;
            }
         }
         if(animation == null && atlasNames.indexOf(name) != -1)
         {
            animation = getAnimationAtlas(name).createAnimation();
         }
         sNames.length = 0;
         return animation;
      }
      
      override protected function getNameFromUrl(url:String) : String
      {
         var defaultName:String = super.getNameFromUrl(url);
         var defaultExt:String = super.getExtensionFromUrl(url);
         if(defaultName.match(/spritemap\d?/) && (defaultExt == "png" || defaultExt == "atf"))
         {
            return AnimationAtlasFactory.getName(url,defaultName,false);
         }
         return defaultName;
      }
   }
}

import starling.assets.AssetFactoryHelper;
import starling.assets.AssetManager;
import starling.assets.AssetReference;
import starling.assets.JsonFactory;
import starling.extensions.animate.AnimationAtlas;
import starling.extensions.animate.JsonTextureAtlas;
import starling.textures.Texture;
import starling.textures.TextureAtlas;

class AnimationAtlasFactory extends JsonFactory
{
   
   public static const ANIMATION_SUFFIX:String = "_animation";
   
   public static const SPRITEMAP_SUFFIX:String = "_spritemap";
   
   public function AnimationAtlasFactory()
   {
      super();
   }
   
   internal static function getName(url:String, stdName:String, addSuffix:Boolean) : String
   {
      var elements:Array = null;
      var folderName:String = null;
      var suffix:String = null;
      var separator:String = "/";
      if(url == null)
      {
         if(addSuffix)
         {
            return stdName;
         }
         stdName = stdName.replace("_animation","");
         stdName = stdName.replace("_spritemap","");
      }
      if((stdName == "Animation" || stdName.match(/spritemap\d*/)) && url.indexOf(separator) != -1)
      {
         elements = url.split(separator);
         folderName = elements[elements.length - 2];
         suffix = stdName == "Animation" ? "_animation" : "_spritemap";
         if(addSuffix)
         {
            return folderName + suffix;
         }
         return folderName;
      }
      return stdName;
   }
   
   override public function create(asset:AssetReference, helper:AssetFactoryHelper, onComplete:Function, onError:Function) : void
   {
      var onObjectComplete:* = function(name:String, json:Object):void
      {
         var baseName:String = getName(asset.url,name,false);
         var fullName:String = getName(asset.url,name,true);
         if(json.ATLAS && json.meta)
         {
            helper.addPostProcessor(function(assets:AssetManager):void
            {
               var texture:Texture = assets.getTexture(baseName);
               if(texture == null)
               {
                  onError("Missing texture " + baseName);
               }
               else
               {
                  assets.addAsset(baseName,new JsonTextureAtlas(texture,json));
               }
            },100);
         }
         else if(json.ANIMATION && json.SYMBOL_DICTIONARY || json.AN && json.SD)
         {
            helper.addPostProcessor(function(assets:AssetManager):void
            {
               var atlas:TextureAtlas = assets.getTextureAtlas(baseName);
               if(atlas == null)
               {
                  onError("Missing texture atlas " + baseName);
               }
               else
               {
                  assets.addAsset(baseName,new AnimationAtlas(json,atlas),"animationAtlas");
               }
            });
         }
         onComplete(fullName,json);
      };
      super.create(asset,helper,onObjectComplete,onError);
   }
}
