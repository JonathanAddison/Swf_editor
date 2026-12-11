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
      
      override public function addAsset(param1:String, param2:Object, param3:String = null) : void
      {
         if(param3 == null && param2 is AnimationAtlas)
         {
            param3 = "animationAtlas";
         }
         super.addAsset(param1,param2,param3);
      }
      
      public function getAnimationAtlas(param1:String) : AnimationAtlas
      {
         return getAsset("animationAtlas",param1) as AnimationAtlas;
      }
      
      public function getAnimationAtlasNames(param1:String = "", param2:Vector.<String> = null) : Vector.<String>
      {
         return getAssetNames("animationAtlas",param1,true,param2);
      }
      
      public function createAnimation(param1:String) : Animation
      {
         var _loc3_:AnimationAtlas = null;
         var _loc4_:Vector.<String> = getAnimationAtlasNames("",sNames);
         var _loc5_:Animation = null;
         for each(var _loc2_:String in _loc4_)
         {
            _loc3_ = getAnimationAtlas(_loc2_);
            if(_loc3_.hasAnimation(param1))
            {
               _loc5_ = _loc3_.createAnimation(param1);
               break;
            }
         }
         if(_loc5_ == null && _loc4_.indexOf(param1) != -1)
         {
            _loc5_ = getAnimationAtlas(param1).createAnimation();
         }
         sNames.length = 0;
         return _loc5_;
      }
      
      override protected function getNameFromUrl(param1:String) : String
      {
         var _loc3_:String = super.getNameFromUrl(param1);
         var _loc2_:String = super.getExtensionFromUrl(param1);
         if(_loc3_.match(/spritemap\d?/) && (_loc2_ == "png" || _loc2_ == "atf"))
         {
            return AnimationAtlasFactory.getName(param1,_loc3_,false);
         }
         return _loc3_;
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
   
   internal static function getName(param1:String, param2:String, param3:Boolean) : String
   {
      var _loc4_:Array = null;
      var _loc5_:String = null;
      var _loc6_:String = null;
      var _loc7_:String = "/";
      if(param1 == null)
      {
         if(param3)
         {
            return param2;
         }
         param2 = param2.replace("_animation","");
         param2 = param2.replace("_spritemap","");
      }
      if((param2 == "Animation" || param2.match(/spritemap\d*/)) && param1.indexOf(_loc7_) != -1)
      {
         _loc4_ = param1.split(_loc7_);
         _loc5_ = _loc4_[_loc4_.length - 2];
         _loc6_ = param2 == "Animation" ? "_animation" : "_spritemap";
         if(param3)
         {
            return _loc5_ + _loc6_;
         }
         return _loc5_;
      }
      return param2;
   }
   
   override public function create(param1:AssetReference, param2:AssetFactoryHelper, param3:Function, param4:Function) : void
   {
      var asset:AssetReference = param1;
      var helper:AssetFactoryHelper = param2;
      var onComplete:Function = param3;
      var onError:Function = param4;
      var onObjectComplete:* = function(param1:String, param2:Object):void
      {
         var name:String = param1;
         var json:Object = param2;
         var baseName:String = getName(asset.url,name,false);
         var fullName:String = getName(asset.url,name,true);
         if(json.ATLAS && json.meta)
         {
            helper.addPostProcessor(function(param1:AssetManager):void
            {
               var _loc2_:Texture = param1.getTexture(baseName);
               if(_loc2_ == null)
               {
                  onError("Missing texture " + baseName);
               }
               else
               {
                  param1.addAsset(baseName,new JsonTextureAtlas(_loc2_,json));
               }
            },100);
         }
         else if(json.ANIMATION && json.SYMBOL_DICTIONARY || json.AN && json.SD)
         {
            helper.addPostProcessor(function(param1:AssetManager):void
            {
               var _loc2_:TextureAtlas = param1.getTextureAtlas(baseName);
               if(_loc2_ == null)
               {
                  onError("Missing texture atlas " + baseName);
               }
               else
               {
                  param1.addAsset(baseName,new AnimationAtlas(json,_loc2_),"animationAtlas");
               }
            });
         }
         onComplete(fullName,json);
      };
      super.create(asset,helper,onObjectComplete,onError);
   }
}
