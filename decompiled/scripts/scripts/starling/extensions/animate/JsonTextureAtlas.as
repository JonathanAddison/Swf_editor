package starling.extensions.animate
{
   import flash.geom.Rectangle;
   import starling.textures.SubTexture;
   import starling.textures.Texture;
   import starling.textures.TextureAtlas;
   import starling.utils.Pool;
   
   public class JsonTextureAtlas extends TextureAtlas
   {
      
      public function JsonTextureAtlas(param1:Texture, param2:* = null)
      {
         super(param1,param2);
      }
      
      override protected function parseAtlasData(param1:*) : void
      {
         if(param1 is Object)
         {
            parseAtlasJson(param1 as Object);
         }
         else
         {
            super.parseAtlasData(param1);
         }
      }
      
      private function parseAtlasJson(param1:Object) : void
      {
         var _loc2_:Object = null;
         var _loc3_:SubTexture = null;
         var _loc4_:Rectangle = Pool.getRectangle();
         for each(var _loc5_:Object in param1.ATLAS.SPRITES)
         {
            _loc2_ = _loc5_.SPRITE;
            _loc4_.setTo(_loc2_.x,_loc2_.y,_loc2_.w,_loc2_.h);
            _loc3_ = new SubTexture(texture,_loc4_,false,null,_loc2_.rotated);
            addSubTexture(_loc2_.name,_loc3_);
         }
         Pool.putRectangle(_loc4_);
      }
   }
}

