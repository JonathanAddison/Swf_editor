package com.emibap.textureAtlas
{
   import flash.display.Bitmap;
   import flash.display.BitmapData;
   import flash.display.Sprite;
   
   public class TextureItem extends Sprite
   {
      
      private var _graphic:BitmapData;
      
      private var _textureName:String = "";
      
      private var _frameName:String = "";
      
      private var _frameX:int = 0;
      
      private var _frameY:int = 0;
      
      private var _frameWidth:int = 0;
      
      private var _frameHeight:int = 0;
      
      public function TextureItem(param1:BitmapData, param2:String, param3:String, param4:int = 0, param5:int = 0, param6:int = 0, param7:int = 0)
      {
         super();
         _graphic = param1;
         _textureName = param2;
         _frameName = param3;
         _frameWidth = param6;
         _frameHeight = param7;
         _frameX = param4;
         _frameY = param5;
         var _loc8_:Bitmap = new Bitmap(param1,"auto",false);
         addChild(_loc8_);
      }
      
      public function get textureName() : String
      {
         return _textureName;
      }
      
      public function get frameName() : String
      {
         return _frameName;
      }
      
      public function get graphic() : BitmapData
      {
         return _graphic;
      }
      
      public function get frameX() : int
      {
         return _frameX;
      }
      
      public function get frameY() : int
      {
         return _frameY;
      }
      
      public function get frameWidth() : int
      {
         return _frameWidth;
      }
      
      public function get frameHeight() : int
      {
         return _frameHeight;
      }
   }
}

