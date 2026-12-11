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
      
      public function getTextureAsImage(param1:String) : Image
      {
         try
         {
            return new Image(getTexture(param1));
         }
         catch(e:Error)
         {
            var _loc4_:* = null;
         }
         return _loc4_;
      }
      
      override public function getTexture(param1:String) : Texture
      {
         var _loc2_:Texture = null;
         try
         {
            _loc2_ = super.getTexture(param1);
            if(_loc2_ != null)
            {
               if(texturesInUse[param1] == null)
               {
                  texturesInUse[param1] = 1;
               }
               else
               {
                  var _loc4_:* = param1;
                  var _loc5_:Number = texturesInUse[_loc4_] + 1;
                  texturesInUse[_loc4_] = _loc5_;
               }
            }
            return _loc2_;
         }
         catch(e:Error)
         {
            _loc4_ = null;
         }
         return _loc4_;
      }
      
      override public function removeTexture(param1:String, param2:Boolean = true) : void
      {
         return removeMyTexture(param1,param2);
      }
      
      public function removeMyTexture(param1:String, param2:Boolean = true) : void
      {
         if(texturesInUse[param1] != null)
         {
            var _loc3_:String = param1;
            var _loc4_:Number = texturesInUse[_loc3_] - 1;
            texturesInUse[_loc3_] = _loc4_;
         }
         if(texturesInUse[param1] != null && texturesInUse[param1] > 0)
         {
            return;
         }
         super.removeTexture(param1,param2);
      }
      
      public function checkStandaloneTextureName(param1:String = "") : Boolean
      {
         var _loc2_:Vector.<String> = Vector.<String>(getTextureNames(param1));
         return _loc2_.indexOf(param1) >= 0;
      }
   }
}

