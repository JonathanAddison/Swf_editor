package com.emibap.textureAtlas
{
   import flash.display.BitmapData;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.geom.ColorTransform;
   import flash.geom.Matrix;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.text.Font;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.utils.getQualifiedClassName;
   import starling.text.BitmapFont;
   import starling.text.TextField;
   import starling.textures.Texture;
   import starling.textures.TextureAtlas;
   
   public class DynamicAtlas
   {
      
      protected static const DEFAULT_CANVAS_WIDTH:Number = 2048;
      
      protected static var canvasWidth:Number = 2048;
      
      protected static var _items:Array;
      
      protected static var _canvas:Sprite;
      
      protected static var _currentLab:String;
      
      protected static var _x:Number;
      
      protected static var _y:Number;
      
      protected static var _bData:BitmapData;
      
      protected static var _mat:Matrix;
      
      protected static var _margin:Number;
      
      protected static var _preserveColor:Boolean;
      
      protected static var pivots:Object = {};
      
      public function DynamicAtlas()
      {
         super();
      }
      
      protected static function appendIntToString(param1:int, param2:int) : String
      {
         var _loc4_:int = 0;
         var _loc3_:String = param1.toString();
         var _loc5_:String = "";
         _loc4_ = 0;
         while(_loc4_ < param2 - _loc3_.length)
         {
            _loc5_ += "0";
            _loc4_++;
         }
         return _loc5_ + _loc3_;
      }
      
      protected static function layoutChildren() : void
      {
         var _loc2_:TextureItem = null;
         var _loc5_:uint = 0;
         var _loc6_:Number = 0;
         var _loc1_:Number = 0;
         var _loc4_:Number = 0;
         var _loc3_:int = int(_items.length);
         _loc5_ = 0;
         while(_loc5_ < _loc3_)
         {
            _loc2_ = _items[_loc5_];
            if(_loc6_ + _loc2_.width > canvasWidth)
            {
               _loc6_ = 0;
               _loc1_ += _loc4_;
               _loc4_ = 0;
            }
            if(_loc2_.height + 1 > _loc4_)
            {
               _loc4_ = _loc2_.height + 1;
            }
            _loc2_.x = _loc6_;
            _loc2_.y = _loc1_;
            _loc6_ += _loc2_.width + 1;
            _loc5_++;
         }
      }
      
      protected static function isEmbedded(param1:String) : Boolean
      {
         var _loc2_:int = 0;
         var _loc3_:Vector.<Font> = Vector.<Font>(Font.enumerateFonts());
         _loc2_ = _loc3_.length - 1;
         while(_loc2_ > -1 && _loc3_[_loc2_].fontName != param1)
         {
            _loc2_--;
         }
         return _loc2_ > -1;
      }
      
      protected static function getRealBounds(param1:DisplayObject) : Rectangle
      {
         var _loc7_:int = 0;
         var _loc2_:Array = null;
         var _loc8_:int = 0;
         var _loc4_:BitmapData = null;
         var _loc3_:Rectangle = null;
         var _loc5_:Rectangle = param1.getBounds(param1.parent);
         _loc5_.x = Math.floor(_loc5_.x);
         _loc5_.y = Math.floor(_loc5_.y);
         _loc5_.height = Math.ceil(_loc5_.height);
         _loc5_.width = Math.ceil(_loc5_.width);
         var _loc6_:Rectangle = new Rectangle(0,0,_loc5_.width + _margin * 2,_loc5_.height + _margin * 2);
         if(param1.filters.length > 0)
         {
            _loc7_ = 0;
            _loc2_ = param1.filters;
            _loc8_ = int(_loc2_.length);
            _loc4_ = new BitmapData(_loc6_.width,_loc6_.height,false);
            _loc3_ = _loc4_.generateFilterRect(_loc4_.rect,_loc2_[_loc7_]);
            _loc6_ = _loc6_.union(_loc3_);
            _loc4_.dispose();
            while(++_loc7_ < _loc8_)
            {
               _loc4_ = new BitmapData(_loc3_.width,_loc3_.height,true,0);
               _loc3_ = _loc4_.generateFilterRect(_loc4_.rect,_loc2_[_loc7_]);
               _loc6_ = _loc6_.union(_loc3_);
               _loc4_.dispose();
            }
         }
         _loc6_.offset(_loc5_.x,_loc5_.y);
         _loc6_.width = Math.max(_loc6_.width,1);
         _loc6_.height = Math.max(_loc6_.height,1);
         _loc4_ = null;
         return _loc6_;
      }
      
      protected static function drawItem(param1:DisplayObject, param2:String = "", param3:String = "", param4:ColorTransform = null, param5:Rectangle = null) : TextureItem
      {
         var _loc7_:Rectangle = getRealBounds(param1);
         _bData = new BitmapData(_loc7_.width,_loc7_.height,true,0);
         _mat = param1.transform.matrix;
         _mat.translate(-_loc7_.x + _margin,-_loc7_.y + _margin);
         _bData.draw(param1,_mat,_preserveColor ? param4 : null);
         var _loc8_:String = "";
         if(param1 is MovieClip)
         {
            if(param1["currentLabel"] != _currentLab && param1["currentLabel"] != null)
            {
               _currentLab = param1["currentLabel"];
               _loc8_ = _currentLab;
            }
         }
         if(param5)
         {
            _loc7_.x = param5.x - _loc7_.x;
            _loc7_.y = param5.y - _loc7_.y;
            _loc7_.width = param5.width;
            _loc7_.height = param5.height;
         }
         var _loc6_:TextureItem = new TextureItem(_bData,param2,_loc8_,_loc7_.x,_loc7_.y,_loc7_.width,_loc7_.height);
         _items.push(_loc6_);
         _canvas.addChild(_loc6_);
         _bData = null;
         return _loc6_;
      }
      
      public static function setCanvasWidth(param1:int) : void
      {
         canvasWidth = param1;
      }
      
      public static function getPivot(param1:String) : Point
      {
         return pivots[param1];
      }
      
      public static function fromClassVector(param1:Vector.<Class>, param2:Number = 1, param3:uint = 0, param4:Boolean = true, param5:Boolean = false) : TextureAtlas
      {
         var _loc8_:DisplayObject = null;
         var _loc6_:MovieClip = new MovieClip();
         for each(var _loc7_:Class in param1)
         {
            _loc8_ = new _loc7_();
            _loc8_.name = getQualifiedClassName(_loc7_);
            _loc6_.addChild(_loc8_);
         }
         return fromMovieClipContainer(_loc6_,param2,param3,param4,param5);
      }
      
      public static function getTexturesByClass(param1:TextureAtlas, param2:Class) : Vector.<Texture>
      {
         return param1.getTextures(getQualifiedClassName(param2));
      }
      
      public static function fromMovieClipContainer(param1:Sprite, param2:Number = 1, param3:uint = 0, param4:Boolean = true, param5:Boolean = false) : TextureAtlas
      {
         var _loc14_:DisplayObject = null;
         var _loc10_:int = 0;
         var _loc25_:ColorTransform = null;
         var _loc11_:BitmapData = null;
         var _loc17_:Texture = null;
         var _loc13_:XML = null;
         var _loc23_:XML = null;
         var _loc6_:TextureAtlas = null;
         var _loc7_:int = 0;
         var _loc16_:TextureItem = null;
         var _loc24_:uint = 0;
         var _loc27_:Vector.<Point> = undefined;
         var _loc19_:uint = 0;
         var _loc21_:Array = null;
         var _loc15_:int = 0;
         var _loc26_:Object = null;
         var _loc20_:uint = 0;
         var _loc22_:uint = 0;
         var _loc8_:Point = null;
         var _loc9_:Boolean = false;
         var _loc18_:Rectangle = new Rectangle(0,0,0,0);
         var _loc12_:uint = uint(param1.numChildren);
         _margin = param3;
         _preserveColor = param4;
         _items = [];
         if(!_canvas)
         {
            _canvas = new Sprite();
         }
         if(param1 is MovieClip)
         {
            MovieClip(param1).gotoAndStop(1);
         }
         if(param2 != 1)
         {
            _loc27_ = new Vector.<Point>(_loc12_,true);
         }
         _loc19_ = 0;
         while(_loc19_ < _loc12_)
         {
            _loc14_ = param1.getChildAt(_loc19_);
            _loc25_ = _loc14_.transform.colorTransform;
            _x = _loc14_.x;
            _y = _loc14_.y;
            if(param2 != 1)
            {
               _loc27_[_loc19_] = new Point(_loc14_.scaleX,_loc14_.scaleY);
               _loc14_.scaleX *= param2;
               _loc14_.scaleY *= param2;
               if(_loc14_.filters.length > 0)
               {
                  _loc21_ = _loc14_.filters;
                  _loc15_ = int(_loc14_.filters.length);
                  _loc20_ = 0;
                  while(_loc20_ < _loc15_)
                  {
                     _loc26_ = _loc21_[_loc20_];
                     if(_loc26_.hasOwnProperty("blurX"))
                     {
                        _loc26_.blurX *= param2;
                        _loc26_.blurY *= param2;
                     }
                     if(_loc26_.hasOwnProperty("distance"))
                     {
                        _loc26_.distance *= param2;
                     }
                     _loc20_++;
                  }
                  _loc14_.filters = _loc21_;
               }
            }
            if(_loc14_ is MovieClip)
            {
               _loc10_ = int(MovieClip(_loc14_).totalFrames);
               if(param5)
               {
                  MovieClip(_loc14_).gotoAndStop(0);
                  _loc18_ = getRealBounds(_loc14_);
                  _loc24_ = 1;
                  while(++_loc24_ <= _loc10_)
                  {
                     MovieClip(_loc14_).gotoAndStop(_loc24_);
                     _loc18_ = _loc18_.union(getRealBounds(_loc14_));
                  }
                  pivots[_loc14_.name] = new Point(-_loc18_.x + param3,-_loc18_.y + param3);
               }
            }
            else
            {
               _loc10_ = 1;
            }
            _loc24_ = 0;
            while(++_loc24_ <= _loc10_)
            {
               if(_loc14_ is MovieClip)
               {
                  MovieClip(_loc14_).gotoAndStop(_loc24_);
               }
               drawItem(_loc14_,_loc14_.name + "_" + appendIntToString(_loc24_ - 1,5),_loc14_.name,_loc25_,_loc18_);
            }
            _loc19_++;
         }
         _currentLab = "";
         layoutChildren();
         _loc11_ = new BitmapData(_canvas.width,_canvas.height,true,0);
         _loc11_.draw(_canvas);
         _loc13_ = new XML(<TextureAtlas></TextureAtlas>);
         _loc13_.@imagePath = "atlas.png";
         _loc7_ = int(_items.length);
         _loc22_ = 0;
         while(_loc22_ < _loc7_)
         {
            _loc16_ = _items[_loc22_];
            _loc16_.graphic.dispose();
            _loc23_ = new XML(<SubTexture />);
            _loc23_.@name = _loc16_.textureName;
            _loc23_.@x = _loc16_.x;
            _loc23_.@y = _loc16_.y;
            _loc23_.@width = _loc16_.width;
            _loc23_.@height = _loc16_.height;
            _loc23_.@frameX = _loc16_.frameX;
            _loc23_.@frameY = _loc16_.frameY;
            _loc23_.@frameWidth = _loc16_.frameWidth;
            _loc23_.@frameHeight = _loc16_.frameHeight;
            if(_loc16_.frameName != "")
            {
               _loc23_.@frameLabel = _loc16_.frameName;
            }
            _loc13_.appendChild(_loc23_);
            _loc22_++;
         }
         _loc17_ = Texture.fromBitmapData(_loc11_);
         _loc6_ = new TextureAtlas(_loc17_,_loc13_);
         _items.length = 0;
         _canvas.removeChildren();
         _items = null;
         _loc13_ = null;
         _canvas = null;
         _currentLab = null;
         if(param2 != 1)
         {
            _loc19_ = 0;
            while(_loc19_ < _loc12_)
            {
               _loc8_ = _loc27_[_loc19_];
               _loc14_ = param1.getChildAt(_loc19_);
               _loc14_.scaleX = _loc8_.x;
               _loc14_.scaleY = _loc8_.y;
               _loc19_++;
            }
         }
         return _loc6_;
      }
      
      public static function bitmapFontFromString(param1:String, param2:String, param3:Number = 12, param4:Boolean = false, param5:Boolean = false, param6:int = 0, param7:String = "") : void
      {
         var _loc9_:TextFormat = new TextFormat(param2,param3,16777215,param4,param5);
         var _loc8_:flash.text.TextField = new flash.text.TextField();
         _loc8_.autoSize = "left";
         if(isEmbedded(param2))
         {
            _loc8_.antiAliasType = "advanced";
            _loc8_.embedFonts = true;
         }
         _loc8_.defaultTextFormat = _loc9_;
         _loc8_.text = param1;
         if(param7 == "")
         {
            param7 = param2;
         }
         bitmapFontFromTextField(_loc8_,param6,param7);
      }
      
      public static function bitmapFontFromTextField(param1:flash.text.TextField, param2:int = 0, param3:String = "") : void
      {
         var _loc15_:BitmapData = null;
         var _loc6_:Texture = null;
         var _loc17_:XML = null;
         var _loc11_:String = null;
         var _loc4_:TextureItem = null;
         var _loc8_:int = 0;
         var _loc10_:int = 0;
         var _loc18_:XML = null;
         var _loc12_:uint = 0;
         var _loc5_:Vector.<String> = Vector.<String>(param1.text.split(""));
         var _loc7_:TextFormat = param1.defaultTextFormat;
         var _loc16_:String = _loc7_.font;
         var _loc19_:Object = _loc7_.size;
         var _loc13_:String = param1.autoSize;
         param1.autoSize = "left";
         _margin = 0;
         _preserveColor = true;
         _items = [];
         if(!_canvas)
         {
            _canvas = new Sprite();
         }
         if(_loc5_.indexOf(" ") == -1)
         {
            _loc5_.push(" ");
         }
         _loc10_ = _loc5_.length - 1;
         while(_loc10_ > -1)
         {
            _loc11_ = param1.text = _loc5_[_loc10_];
            drawItem(param1,_loc11_.charCodeAt().toString());
            _loc10_--;
         }
         _currentLab = "";
         layoutChildren();
         _loc15_ = new BitmapData(_canvas.width,_canvas.height,true,0);
         _loc15_.draw(_canvas);
         _loc8_ = int(_items.length);
         _loc17_ = new XML(<font></font>);
         var _loc9_:XML = new XML(<info />);
         _loc9_.@face = param3 == "" ? _loc16_ : param3;
         _loc9_.@size = _loc19_;
         _loc17_.appendChild(_loc9_);
         var _loc20_:XML = new XML(<common />);
         _loc20_.@lineHeight = _loc19_;
         _loc17_.appendChild(_loc20_);
         _loc17_.appendChild(new XML(<pages><page id="0" file="texture.png" /></pages>));
         var _loc14_:XML = new XML(<chars> </chars>);
         _loc14_.@count = _loc8_;
         _loc12_ = 0;
         while(_loc12_ < _loc8_)
         {
            _loc4_ = _items[_loc12_];
            _loc4_.graphic.dispose();
            _loc18_ = new XML(<char page="0" xoffset="0" yoffset="0"/>);
            _loc18_.@id = _loc4_.textureName;
            _loc18_.@x = _loc4_.x;
            _loc18_.@y = _loc4_.y;
            _loc18_.@width = _loc4_.width;
            _loc18_.@height = _loc4_.height;
            _loc18_.@xadvance = _loc4_.width + 2 * param2;
            _loc14_.appendChild(_loc18_);
            _loc12_++;
         }
         _loc17_.appendChild(_loc14_);
         _loc6_ = Texture.fromBitmapData(_loc15_);
         starling.text.TextField.registerCompositor(new BitmapFont(_loc6_,_loc17_),param3 || _loc16_);
         _items.length = 0;
         _canvas.removeChildren();
         param1.autoSize = _loc13_;
         param1.text = _loc5_.join();
         _items = null;
         _loc17_ = null;
         _canvas = null;
         _currentLab = null;
      }
   }
}

