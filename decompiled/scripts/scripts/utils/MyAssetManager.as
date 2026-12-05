package utils
{
   import flash.utils.Dictionary;
   import starling.display.Image;
   import starling.extensions.animate.AnimAssetManager;
   import starling.textures.Texture;
   
   public class MyAssetManager extends AnimAssetManager
   {
      
      private static var instance:MyAssetManager;
      
      private var texturesInUse:Dictionary = new Dictionary();
      
      public function MyAssetManager()
      {
         super();
      }
      
      public static function getInstance() : MyAssetManager
      {
         if(instance == null)
         {
            instance = new MyAssetManager();
         }
         return instance;
      }
      
      public function getTextureAsImage(name:String) : Image
      {
         try
         {
            return new Image(getTexture(name));
         }
         catch(e:Error)
         {
            var _loc4_:* = null;
         }
         return _loc4_;
      }
      
      override public function getTexture(name:String) : Texture
      {
         var texture:Texture = null;
         try
         {
            texture = super.getTexture(name);
            if(texture != null)
            {
               if(texturesInUse[name] == null)
               {
                  texturesInUse[name] = 1;
               }
               else
               {
                  var _loc4_:* = name;
                  var _loc5_:Number = texturesInUse[_loc4_] + 1;
                  texturesInUse[_loc4_] = _loc5_;
               }
            }
            return texture;
         }
         catch(e:Error)
         {
            _loc4_ = null;
         }
         return _loc4_;
      }
      
      override public function removeTexture(name:String, dispose:Boolean = true) : void
      {
         return removeMyTexture(name,dispose);
      }
      
      public function removeMyTexture(name:String, dispose:Boolean = true) : void
      {
         if(texturesInUse[name] != null)
         {
            var _loc3_:String = name;
            var _loc4_:Number = texturesInUse[_loc3_] - 1;
            texturesInUse[_loc3_] = _loc4_;
         }
         if(texturesInUse[name] != null && texturesInUse[name] > 0)
         {
            return;
         }
         super.removeTexture(name,dispose);
      }
      
      public function checkStandaloneTextureName(name:String = "") : Boolean
      {
         var textures:Vector.<String> = Vector.<String>(getTextureNames(name));
         return textures.indexOf(name) >= 0;
      }
   }
}

