package feathers.controls.text
{
   import feathers.core.IFeathersControl;
   import feathers.core.ITextRenderer;
   import feathers.core.IToggle;
   import feathers.skins.IStyleProvider;
   import feathers.text.BitmapFontTextFormat;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import starling.display.Image;
   import starling.display.MeshBatch;
   import starling.rendering.Painter;
   import starling.styles.MeshStyle;
   import starling.text.BitmapChar;
   import starling.text.BitmapFont;
   import starling.text.TextField;
   import starling.text.TextFormat;
   import starling.textures.Texture;
   import starling.utils.MathUtil;
   import starling.utils.Pool;
   
   public class BitmapFontTextRenderer extends BaseTextRenderer implements ITextRenderer
   {
      
      private static const CHARACTER_ID_SPACE:int = 32;
      
      private static const CHARACTER_ID_TAB:int = 9;
      
      private static const CHARACTER_ID_LINE_FEED:int = 10;
      
      private static const CHARACTER_ID_CARRIAGE_RETURN:int = 13;
      
      private static var CHARACTER_BUFFER:Vector.<CharLocation>;
      
      private static var CHAR_LOCATION_POOL:Vector.<CharLocation>;
      
      private static const FUZZY_MAX_WIDTH_PADDING:Number = 0.000001;
      
      public static var globalStyleProvider:IStyleProvider;
      
      private static const HELPER_RESULT:MeasureTextResult = new MeasureTextResult();
      
      protected var _characterBatch:MeshBatch = null;
      
      protected var _batchX:Number = 0;
      
      protected var _textFormatChanged:Boolean = true;
      
      protected var _currentFontStyles:TextFormat = null;
      
      protected var _fontStylesTextFormat:BitmapFontTextFormat;
      
      protected var _currentVerticalAlign:String;
      
      protected var _verticalAlignOffsetY:Number = 0;
      
      protected var _currentTextFormat:BitmapFontTextFormat;
      
      protected var _numLines:int = 0;
      
      protected var _textFormatForState:Object;
      
      protected var _textFormat:BitmapFontTextFormat;
      
      protected var _disabledTextFormat:BitmapFontTextFormat;
      
      protected var _selectedTextFormat:BitmapFontTextFormat;
      
      protected var _textureSmoothing:String = null;
      
      protected var _pixelSnapping:Boolean = true;
      
      protected var _breakLongWords:Boolean = false;
      
      protected var _truncateToFit:Boolean = true;
      
      protected var _truncationText:String = "...";
      
      protected var _useSeparateBatch:Boolean = true;
      
      protected var _defaultStyle:MeshStyle = null;
      
      protected var _style:MeshStyle = null;
      
      protected var _image:Image = null;
      
      private var _compilerWorkaround:Object;
      
      protected var _lastLayoutWidth:Number = 0;
      
      protected var _lastLayoutHeight:Number = 0;
      
      protected var _lastLayoutIsTruncated:Boolean = false;
      
      public function BitmapFontTextRenderer()
      {
         super();
         if(!CHAR_LOCATION_POOL)
         {
            CHAR_LOCATION_POOL = new Vector.<CharLocation>(0);
         }
         if(!CHARACTER_BUFFER)
         {
            CHARACTER_BUFFER = new Vector.<CharLocation>(0);
         }
         this.isQuickHitAreaEnabled = true;
      }
      
      public function get currentTextFormat() : BitmapFontTextFormat
      {
         return this._currentTextFormat;
      }
      
      override protected function get defaultStyleProvider() : IStyleProvider
      {
         return BitmapFontTextRenderer.globalStyleProvider;
      }
      
      override public function set maxWidth(param1:Number) : void
      {
         var _loc2_:Boolean = param1 > this._explicitMaxWidth && this._lastLayoutIsTruncated;
         super.maxWidth = param1;
         if(_loc2_)
         {
            this.invalidate("size");
         }
      }
      
      public function get numLines() : int
      {
         return this._numLines;
      }
      
      public function get textFormat() : BitmapFontTextFormat
      {
         return this._textFormat;
      }
      
      public function set textFormat(param1:BitmapFontTextFormat) : void
      {
         if(this._textFormat == param1)
         {
            return;
         }
         this._textFormat = param1;
         this.invalidate("styles");
      }
      
      public function get disabledTextFormat() : BitmapFontTextFormat
      {
         return this._disabledTextFormat;
      }
      
      public function set disabledTextFormat(param1:BitmapFontTextFormat) : void
      {
         if(this._disabledTextFormat == param1)
         {
            return;
         }
         this._disabledTextFormat = param1;
         this.invalidate("styles");
      }
      
      public function get selectedTextFormat() : BitmapFontTextFormat
      {
         return this._selectedTextFormat;
      }
      
      public function set selectedTextFormat(param1:BitmapFontTextFormat) : void
      {
         if(this._selectedTextFormat == param1)
         {
            return;
         }
         this._selectedTextFormat = param1;
         this.invalidate("styles");
      }
      
      public function get textureSmoothing() : String
      {
         return this._textureSmoothing;
      }
      
      public function set textureSmoothing(param1:String) : void
      {
         if(this._textureSmoothing == param1)
         {
            return;
         }
         this._textureSmoothing = param1;
         this.invalidate("styles");
      }
      
      public function get pixelSnapping() : Boolean
      {
         return _pixelSnapping;
      }
      
      public function set pixelSnapping(param1:Boolean) : void
      {
         if(this._pixelSnapping === param1)
         {
            return;
         }
         this._pixelSnapping = param1;
         this.invalidate("styles");
      }
      
      public function get breakLongWords() : Boolean
      {
         return _breakLongWords;
      }
      
      public function set breakLongWords(param1:Boolean) : void
      {
         if(this._breakLongWords === param1)
         {
            return;
         }
         this._breakLongWords = param1;
         this.invalidate("styles");
      }
      
      public function get truncateToFit() : Boolean
      {
         return _truncateToFit;
      }
      
      public function set truncateToFit(param1:Boolean) : void
      {
         if(this._truncateToFit == param1)
         {
            return;
         }
         this._truncateToFit = param1;
         this.invalidate("data");
      }
      
      public function get truncationText() : String
      {
         return _truncationText;
      }
      
      public function set truncationText(param1:String) : void
      {
         if(this._truncationText == param1)
         {
            return;
         }
         this._truncationText = param1;
         this.invalidate("data");
      }
      
      public function get useSeparateBatch() : Boolean
      {
         return this._useSeparateBatch;
      }
      
      public function set useSeparateBatch(param1:Boolean) : void
      {
         if(this._useSeparateBatch == param1)
         {
            return;
         }
         this._useSeparateBatch = param1;
         this.invalidate("styles");
      }
      
      public function get style() : MeshStyle
      {
         return this._style;
      }
      
      public function set style(param1:MeshStyle) : void
      {
         if(this._style == param1)
         {
            return;
         }
         this._style = param1;
         this.invalidate("styles");
      }
      
      public function get baseline() : Number
      {
         if(this._currentTextFormat === null)
         {
            return 0;
         }
         var _loc4_:BitmapFont = this._currentTextFormat.font;
         var _loc1_:Number = this._currentTextFormat.size;
         var _loc3_:Number = _loc1_ / _loc4_.size;
         if(_loc3_ !== _loc3_)
         {
            _loc3_ = 1;
         }
         var _loc2_:Number = _loc4_.baseline;
         this._compilerWorkaround = _loc2_;
         if(_loc2_ !== _loc2_)
         {
            return _loc4_.lineHeight * _loc3_;
         }
         return _loc2_ * _loc3_;
      }
      
      override public function render(param1:Painter) : void
      {
         this._characterBatch.x = this._batchX;
         this._characterBatch.y = this._verticalAlignOffsetY;
         super.render(param1);
      }
      
      public function measureText(param1:Point = null) : Point
      {
         return this.measureTextInternal(param1,true);
      }
      
      public function getTextFormatForState(param1:String) : BitmapFontTextFormat
      {
         if(this._textFormatForState === null)
         {
            return null;
         }
         return BitmapFontTextFormat(this._textFormatForState[param1]);
      }
      
      public function setTextFormatForState(param1:String, param2:BitmapFontTextFormat) : void
      {
         if(param2)
         {
            if(!this._textFormatForState)
            {
               this._textFormatForState = {};
            }
            this._textFormatForState[param1] = param2;
         }
         else
         {
            delete this._textFormatForState[param1];
         }
         if(this._stateContext && this._stateContext.currentState === param1)
         {
            this.invalidate("state");
         }
      }
      
      override protected function initialize() : void
      {
         if(this._characterBatch === null)
         {
            this._characterBatch = new MeshBatch();
            this._characterBatch.touchable = false;
            this.addChild(this._characterBatch);
         }
      }
      
      override protected function draw() : void
      {
         var _loc1_:Boolean = false;
         var _loc4_:Boolean = this.isInvalid("data");
         var _loc5_:Boolean = this.isInvalid("styles");
         var _loc3_:Boolean = this.isInvalid("state");
         if(_loc5_ || _loc3_)
         {
            this.refreshTextFormat();
         }
         if(_loc5_)
         {
            this._characterBatch.pixelSnapping = this._pixelSnapping;
            this._characterBatch.batchable = !this._useSeparateBatch;
         }
         var _loc2_:Number = this._explicitWidth;
         if(_loc2_ !== _loc2_)
         {
            _loc2_ = this._explicitMaxWidth;
         }
         if(this._wordWrap)
         {
            _loc1_ = _loc2_ != this._lastLayoutWidth;
         }
         else
         {
            _loc1_ = _loc2_ < this._lastLayoutWidth;
            if(!_loc1_)
            {
               _loc1_ = this._lastLayoutIsTruncated && _loc2_ != this._lastLayoutWidth;
            }
            if(!_loc1_)
            {
               _loc1_ = this._currentTextFormat.align !== "left";
            }
         }
         if(_loc4_ || _loc1_ || _loc5_ || this._textFormatChanged)
         {
            this._textFormatChanged = false;
            this._characterBatch.clear();
            if(!this._currentTextFormat || this._text === null)
            {
               this.saveMeasurements(0,0,0,0);
               return;
            }
            this.layoutCharacters(HELPER_RESULT);
            if(this._style !== null)
            {
               this._characterBatch.style = this._style;
            }
            else
            {
               this._defaultStyle = this._currentTextFormat.font.getDefaultMeshStyle(this._defaultStyle,this._currentFontStyles,null);
               if(this._defaultStyle)
               {
                  this._characterBatch.style = this._defaultStyle;
               }
            }
            this._lastLayoutWidth = HELPER_RESULT.width;
            this._lastLayoutHeight = HELPER_RESULT.height;
            this._lastLayoutIsTruncated = HELPER_RESULT.isTruncated;
         }
         this.saveMeasurements(this._lastLayoutWidth,this._lastLayoutHeight,this._lastLayoutWidth,this._lastLayoutHeight);
         this._verticalAlignOffsetY = this.getVerticalAlignOffsetY();
      }
      
      protected function layoutCharacters(param1:MeasureTextResult = null) : MeasureTextResult
      {
         var _loc10_:Point = null;
         var _loc20_:String = null;
         var _loc24_:int = 0;
         var _loc21_:int = 0;
         var _loc31_:Number = NaN;
         var _loc14_:Boolean = false;
         var _loc34_:Boolean = false;
         var _loc15_:BitmapChar = null;
         var _loc19_:Number = NaN;
         var _loc32_:CharLocation = null;
         var _loc9_:String = null;
         if(!param1)
         {
            param1 = new MeasureTextResult();
         }
         this._numLines = 1;
         var _loc35_:BitmapFont = this._currentTextFormat.font;
         var _loc25_:Number = this._currentTextFormat.size;
         var _loc28_:Number = this._currentTextFormat.letterSpacing;
         var _loc3_:Boolean = this._currentTextFormat.isKerningEnabled;
         var _loc7_:Number = _loc25_ / _loc35_.size;
         if(_loc7_ !== _loc7_)
         {
            _loc7_ = 1;
         }
         var _loc33_:Number = _loc35_.lineHeight * _loc7_ + this._currentTextFormat.leading;
         var _loc11_:Number = _loc35_.offsetX * _loc7_;
         var _loc13_:Number = _loc35_.offsetY * _loc7_;
         var _loc12_:Boolean = this._explicitWidth === this._explicitWidth;
         var _loc26_:Boolean = this._currentTextFormat.align != "left";
         var _loc6_:Number = _loc12_ ? this._explicitWidth : this._explicitMaxWidth;
         if(_loc26_ && _loc6_ == Infinity)
         {
            _loc10_ = Pool.getPoint();
            this.measureText(_loc10_);
            _loc6_ = _loc10_.x;
            Pool.putPoint(_loc10_);
         }
         var _loc16_:String = this._text;
         if(this._truncateToFit)
         {
            _loc20_ = this.getTruncatedText(_loc6_);
            param1.isTruncated = _loc20_ !== _loc16_;
            _loc16_ = _loc20_;
         }
         else
         {
            param1.isTruncated = false;
         }
         CHARACTER_BUFFER.length = 0;
         var _loc5_:Number = 0;
         var _loc29_:Number = 0;
         var _loc8_:Number = 0;
         var _loc30_:Number = NaN;
         var _loc4_:Boolean = false;
         var _loc18_:Number = 0;
         var _loc17_:Number = 0;
         var _loc22_:int = 0;
         var _loc27_:int = 0;
         var _loc23_:BitmapChar = null;
         var _loc2_:int = int(_loc16_ ? _loc16_.length : 0);
         _loc24_ = 0;
         while(_loc24_ < _loc2_)
         {
            _loc4_ = false;
            _loc21_ = _loc16_.charCodeAt(_loc24_);
            if(_loc21_ == 10 || _loc21_ == 13)
            {
               _loc29_ -= _loc28_;
               if(_loc23_ !== null)
               {
                  _loc29_ -= (_loc23_.xAdvance - _loc23_.width) * _loc7_;
               }
               if(_loc29_ < 0)
               {
                  _loc29_ = 0;
               }
               if(this._wordWrap || _loc26_)
               {
                  this.alignBuffer(_loc6_,_loc29_,0);
                  this.addBufferToBatch(0);
               }
               if(_loc5_ < _loc29_)
               {
                  _loc5_ = _loc29_;
               }
               _loc30_ = NaN;
               _loc29_ = 0;
               _loc8_ += _loc33_;
               _loc18_ = 0;
               _loc17_ = 0;
               _loc22_ = 0;
               _loc27_ = 0;
               this._numLines++;
            }
            else
            {
               _loc23_ = _loc35_.getChar(_loc21_);
               if(_loc23_ === null)
               {
                  trace("Missing character " + String.fromCharCode(_loc21_) + " in font " + _loc35_.name + ".");
               }
               else
               {
                  if(_loc3_ && _loc30_ === _loc30_)
                  {
                     _loc29_ += _loc23_.getKerning(_loc30_) * _loc7_;
                  }
                  _loc31_ = _loc23_.xAdvance * _loc7_;
                  if(this._wordWrap)
                  {
                     _loc14_ = _loc21_ == 32 || _loc21_ == 9;
                     _loc34_ = _loc30_ == 32 || _loc30_ == 9;
                     if(_loc14_)
                     {
                        if(!_loc34_)
                        {
                           _loc15_ = _loc35_.getChar(_loc30_);
                           _loc17_ = _loc28_ + (_loc15_.xAdvance - _loc15_.width) * _loc7_;
                        }
                        _loc17_ += _loc31_;
                     }
                     else if(_loc34_)
                     {
                        _loc18_ = _loc29_;
                        _loc22_ = 0;
                        _loc27_++;
                        _loc4_ = true;
                     }
                     if(_loc4_ && !_loc26_)
                     {
                        this.addBufferToBatch(0);
                     }
                     _loc19_ = _loc23_.width * _loc7_;
                     if(!_loc14_ && (_loc27_ > 0 || this._breakLongWords) && _loc29_ + _loc19_ - _loc6_ > 0.000001)
                     {
                        if(_loc27_ == 0)
                        {
                           _loc22_ = 0;
                           _loc18_ = _loc29_;
                           _loc17_ = 0;
                           if(_loc30_ === _loc30_)
                           {
                              _loc15_ = _loc35_.getChar(_loc30_);
                              _loc17_ = _loc28_ + (_loc15_.xAdvance - _loc15_.width) * _loc7_;
                           }
                           if(!_loc26_)
                           {
                              this.addBufferToBatch(0);
                           }
                        }
                        if(_loc26_)
                        {
                           this.trimBuffer(_loc22_);
                           this.alignBuffer(_loc6_,_loc18_ - _loc17_,_loc22_);
                           this.addBufferToBatch(_loc22_);
                        }
                        this.moveBufferedCharacters(-_loc18_,_loc33_,0);
                        _loc17_ = _loc18_ - _loc17_;
                        if(_loc5_ < _loc17_)
                        {
                           _loc5_ = _loc17_;
                        }
                        _loc30_ = NaN;
                        _loc29_ -= _loc18_;
                        _loc8_ += _loc33_;
                        _loc18_ = 0;
                        _loc17_ = 0;
                        _loc22_ = 0;
                        _loc4_ = false;
                        _loc27_ = 0;
                        this._numLines++;
                     }
                  }
                  if(this._wordWrap || _loc26_)
                  {
                     _loc32_ = CHAR_LOCATION_POOL.length > 0 ? CHAR_LOCATION_POOL.shift() : new CharLocation();
                     _loc32_.char = _loc23_;
                     _loc32_.x = _loc29_ + _loc11_ + _loc23_.xOffset * _loc7_;
                     _loc32_.y = _loc8_ + _loc13_ + _loc23_.yOffset * _loc7_;
                     _loc32_.scale = _loc7_;
                     CHARACTER_BUFFER[CHARACTER_BUFFER.length] = _loc32_;
                     _loc22_++;
                  }
                  else
                  {
                     this.addCharacterToBatch(_loc23_,_loc29_ + _loc11_ + _loc23_.xOffset * _loc7_,_loc8_ + _loc13_ + _loc23_.yOffset * _loc7_,_loc7_);
                  }
                  _loc29_ += _loc31_ + _loc28_;
                  _loc30_ = _loc21_;
               }
            }
            _loc24_++;
         }
         _loc29_ -= _loc28_;
         if(_loc23_ !== null)
         {
            _loc29_ -= (_loc23_.xAdvance - _loc23_.width) * _loc7_;
         }
         if(_loc29_ < 0)
         {
            _loc29_ = 0;
         }
         if(this._wordWrap || _loc26_)
         {
            this.alignBuffer(_loc6_,_loc29_,0);
            this.addBufferToBatch(0);
         }
         if(this._wordWrap)
         {
            while(_loc29_ > _loc6_ && !MathUtil.isEquivalent(_loc29_,_loc6_))
            {
               _loc29_ -= _loc6_;
               _loc8_ += _loc33_;
               if(_loc6_ == 0)
               {
                  break;
               }
            }
         }
         if(_loc5_ < _loc29_)
         {
            _loc5_ = _loc29_;
         }
         if(_loc26_ && !_loc12_)
         {
            _loc9_ = this._currentTextFormat.align;
            if(_loc9_ == "center")
            {
               this._batchX = (_loc5_ - _loc6_) / 2;
            }
            else if(_loc9_ == "right")
            {
               this._batchX = _loc5_ - _loc6_;
            }
         }
         else
         {
            this._batchX = 0;
         }
         this._characterBatch.x = this._batchX;
         param1.width = _loc5_;
         param1.height = _loc8_ + _loc33_ - this._currentTextFormat.leading;
         return param1;
      }
      
      protected function trimBuffer(param1:int) : void
      {
         var _loc5_:int = 0;
         var _loc6_:CharLocation = null;
         var _loc7_:BitmapChar = null;
         var _loc4_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:int = CHARACTER_BUFFER.length - param1;
         _loc5_ = _loc3_ - 1;
         while(_loc5_ >= 0)
         {
            _loc6_ = CHARACTER_BUFFER[_loc5_];
            _loc7_ = _loc6_.char;
            _loc4_ = _loc7_.charID;
            if(!(_loc4_ == 32 || _loc4_ == 9))
            {
               break;
            }
            _loc2_++;
            _loc5_--;
         }
         if(_loc2_ > 0)
         {
            CHARACTER_BUFFER.splice(_loc5_ + 1,_loc2_);
         }
      }
      
      protected function alignBuffer(param1:Number, param2:Number, param3:int) : void
      {
         var _loc4_:String = this._currentTextFormat.align;
         if(_loc4_ == "center")
         {
            this.moveBufferedCharacters(Math.round((param1 - param2) / 2),0,param3);
         }
         else if(_loc4_ == "right")
         {
            this.moveBufferedCharacters(param1 - param2,0,param3);
         }
      }
      
      protected function addBufferToBatch(param1:int) : void
      {
         var _loc3_:int = 0;
         var _loc4_:CharLocation = null;
         var _loc2_:int = CHARACTER_BUFFER.length - param1;
         var _loc5_:int = int(CHAR_LOCATION_POOL.length);
         _loc3_ = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = CHARACTER_BUFFER.shift();
            this.addCharacterToBatch(_loc4_.char,_loc4_.x,_loc4_.y,_loc4_.scale);
            _loc4_.char = null;
            CHAR_LOCATION_POOL[_loc5_] = _loc4_;
            _loc5_++;
            _loc3_++;
         }
      }
      
      protected function moveBufferedCharacters(param1:Number, param2:Number, param3:int) : void
      {
         var _loc5_:int = 0;
         var _loc6_:CharLocation = null;
         var _loc4_:int = CHARACTER_BUFFER.length - param3;
         _loc5_ = 0;
         while(_loc5_ < _loc4_)
         {
            _loc6_ = CHARACTER_BUFFER[_loc5_];
            _loc6_.x = _loc6_.x + param1;
            _loc6_.y += param2;
            _loc5_++;
         }
      }
      
      protected function addCharacterToBatch(param1:BitmapChar, param2:Number, param3:Number, param4:Number, param5:Painter = null) : void
      {
         var _loc6_:Texture = param1.texture;
         var _loc7_:Rectangle = _loc6_.frame;
         if(_loc7_)
         {
            if(_loc7_.width == 0 || _loc7_.height == 0)
            {
               return;
            }
         }
         else if(_loc6_.width == 0 || _loc6_.height == 0)
         {
            return;
         }
         var _loc8_:BitmapFont = this._currentTextFormat.font;
         if(this._image === null)
         {
            this._image = new Image(_loc6_);
         }
         else
         {
            this._image.texture = _loc6_;
            this._image.readjustSize();
         }
         this._image.scaleX = param4;
         this._image.scaleY = param4;
         this._image.x = param2;
         this._image.y = param3;
         this._image.color = this._currentTextFormat.color;
         if(this._textureSmoothing !== null)
         {
            this._image.textureSmoothing = this._textureSmoothing;
         }
         else
         {
            this._image.textureSmoothing = _loc8_.smoothing;
         }
         if(param5 !== null)
         {
            param5.pushState();
            param5.setStateTo(this._image.transformationMatrix);
            param5.batchMesh(this._image);
            param5.popState();
         }
         else
         {
            this._characterBatch.addMesh(this._image);
         }
      }
      
      protected function refreshTextFormat() : void
      {
         var _loc2_:BitmapFontTextFormat = null;
         var _loc1_:String = null;
         if(this._stateContext !== null)
         {
            if(this._textFormatForState !== null)
            {
               _loc1_ = this._stateContext.currentState;
               if(_loc1_ in this._textFormatForState)
               {
                  _loc2_ = BitmapFontTextFormat(this._textFormatForState[_loc1_]);
               }
            }
            if(_loc2_ === null && this._disabledTextFormat !== null && this._stateContext is IFeathersControl && !IFeathersControl(this._stateContext).isEnabled)
            {
               _loc2_ = this._disabledTextFormat;
            }
            if(_loc2_ === null && this._selectedTextFormat !== null && this._stateContext is IToggle && Boolean(IToggle(this._stateContext).isSelected))
            {
               _loc2_ = this._selectedTextFormat;
            }
         }
         else if(!this._isEnabled && this._disabledTextFormat !== null)
         {
            _loc2_ = this._disabledTextFormat;
         }
         if(_loc2_ === null)
         {
            _loc2_ = this._textFormat;
         }
         if(_loc2_ === null)
         {
            _loc2_ = this.getTextFormatFromFontStyles();
         }
         else
         {
            this._currentVerticalAlign = "top";
            if(this._currentFontStyles === null)
            {
               this._currentFontStyles = new TextFormat();
            }
            this._currentFontStyles.size = _loc2_.size;
         }
         if(this._currentTextFormat !== _loc2_)
         {
            this._currentTextFormat = _loc2_;
            this._textFormatChanged = true;
         }
      }
      
      protected function getTextFormatFromFontStyles() : BitmapFontTextFormat
      {
         var _loc1_:TextFormat = null;
         var _loc2_:BitmapFont = null;
         if(this.isInvalid("styles") || this.isInvalid("state"))
         {
            if(this._fontStyles !== null)
            {
               _loc1_ = this._fontStyles.getTextFormatForTarget(this);
               this._currentFontStyles = _loc1_;
            }
            if(_loc1_ !== null)
            {
               this._fontStylesTextFormat = new BitmapFontTextFormat(_loc1_.font,_loc1_.size,_loc1_.color,_loc1_.horizontalAlign,_loc1_.leading);
               this._fontStylesTextFormat.isKerningEnabled = _loc1_.kerning;
               this._fontStylesTextFormat.letterSpacing = _loc1_.letterSpacing;
               this._currentVerticalAlign = _loc1_.verticalAlign;
            }
            else if(this._fontStylesTextFormat === null)
            {
               if(!TextField.getBitmapFont("mini"))
               {
                  _loc2_ = new BitmapFont();
                  TextField.registerCompositor(_loc2_,_loc2_.name);
               }
               this._fontStylesTextFormat = new BitmapFontTextFormat("mini",NaN,0);
               this._currentVerticalAlign = "top";
            }
         }
         return this._fontStylesTextFormat;
      }
      
      protected function measureTextInternal(param1:Point, param2:Boolean) : Point
      {
         var _loc19_:int = 0;
         var _loc17_:int = 0;
         var _loc25_:Number = NaN;
         var _loc10_:Boolean = false;
         var _loc27_:Boolean = false;
         var _loc11_:BitmapChar = null;
         var _loc15_:Number = NaN;
         if(!param1)
         {
            param1 = new Point();
         }
         var _loc16_:Boolean = !param2 || this._explicitWidth !== this._explicitWidth;
         var _loc12_:Boolean = !param2 || this._explicitHeight !== this._explicitHeight;
         if(!_loc16_ && !_loc12_)
         {
            param1.x = this._explicitWidth;
            param1.y = this._explicitHeight;
            return param1;
         }
         if(this.isInvalid("styles") || this.isInvalid("state"))
         {
            this.refreshTextFormat();
         }
         if(!this._currentTextFormat || this._text === null)
         {
            param1.setTo(0,0);
            return param1;
         }
         var _loc29_:BitmapFont = this._currentTextFormat.font;
         var _loc20_:Number = this._currentTextFormat.size;
         var _loc22_:Number = this._currentTextFormat.letterSpacing;
         var _loc4_:Boolean = this._currentTextFormat.isKerningEnabled;
         var _loc8_:Number = _loc20_ / _loc29_.size;
         if(_loc8_ !== _loc8_)
         {
            _loc8_ = 1;
         }
         var _loc26_:Number = _loc29_.lineHeight * _loc8_ + this._currentTextFormat.leading;
         var _loc7_:Number = this._explicitWidth;
         if(_loc7_ !== _loc7_)
         {
            _loc7_ = this._explicitMaxWidth;
         }
         var _loc6_:Number = 0;
         var _loc23_:Number = 0;
         var _loc9_:Number = 0;
         var _loc24_:Number = NaN;
         var _loc3_:int = this._text.length;
         var _loc14_:Number = 0;
         var _loc13_:Number = 0;
         var _loc21_:int = 0;
         var _loc5_:String = "";
         var _loc28_:String = "";
         var _loc18_:BitmapChar = null;
         _loc19_ = 0;
         while(_loc19_ < _loc3_)
         {
            _loc17_ = this._text.charCodeAt(_loc19_);
            if(_loc17_ == 10 || _loc17_ == 13)
            {
               _loc23_ -= _loc22_;
               if(_loc18_ !== null)
               {
                  _loc23_ -= (_loc18_.xAdvance - _loc18_.width) * _loc8_;
               }
               if(_loc23_ < 0)
               {
                  _loc23_ = 0;
               }
               if(_loc6_ < _loc23_)
               {
                  _loc6_ = _loc23_;
               }
               _loc24_ = NaN;
               _loc23_ = 0;
               _loc9_ += _loc26_;
               _loc14_ = 0;
               _loc21_ = 0;
               _loc13_ = 0;
            }
            else
            {
               _loc18_ = _loc29_.getChar(_loc17_);
               if(_loc18_ === null)
               {
                  trace("Missing character " + String.fromCharCode(_loc17_) + " in font " + _loc29_.name + ".");
               }
               else
               {
                  if(_loc4_ && _loc24_ === _loc24_)
                  {
                     _loc23_ += _loc18_.getKerning(_loc24_) * _loc8_;
                  }
                  _loc25_ = _loc18_.xAdvance * _loc8_;
                  if(this._wordWrap)
                  {
                     _loc10_ = _loc17_ == 32 || _loc17_ == 9;
                     _loc27_ = _loc24_ == 32 || _loc24_ == 9;
                     if(_loc10_)
                     {
                        if(!_loc27_)
                        {
                           _loc11_ = _loc29_.getChar(_loc24_);
                           _loc13_ = _loc22_ + (_loc11_.xAdvance - _loc11_.width) * _loc8_;
                        }
                        _loc13_ += _loc25_;
                     }
                     else if(_loc27_)
                     {
                        _loc14_ = _loc23_;
                        _loc21_++;
                        _loc5_ += _loc28_;
                        _loc28_ = "";
                     }
                     _loc15_ = _loc18_.width * _loc8_;
                     if(!_loc10_ && (_loc21_ > 0 || this._breakLongWords) && _loc23_ + _loc15_ > _loc7_)
                     {
                        if(_loc21_ == 0)
                        {
                           _loc14_ = _loc23_;
                           if(_loc24_ === _loc24_)
                           {
                              _loc11_ = _loc29_.getChar(_loc24_);
                              _loc13_ = _loc22_ + (_loc11_.xAdvance - _loc11_.width) * _loc8_;
                           }
                        }
                        _loc13_ = _loc14_ - _loc13_;
                        if(_loc6_ < _loc13_)
                        {
                           _loc6_ = _loc13_;
                        }
                        _loc24_ = NaN;
                        _loc23_ -= _loc14_;
                        _loc9_ += _loc26_;
                        _loc14_ = 0;
                        _loc13_ = 0;
                        _loc21_ = 0;
                        _loc5_ = "";
                     }
                  }
                  _loc23_ += _loc25_ + _loc22_;
                  _loc24_ = _loc17_;
                  _loc28_ += String.fromCharCode(_loc17_);
               }
            }
            _loc19_++;
         }
         _loc23_ -= _loc22_;
         if(_loc18_ !== null)
         {
            _loc23_ -= (_loc18_.xAdvance - _loc18_.width) * _loc8_;
         }
         if(_loc23_ < 0)
         {
            _loc23_ = 0;
         }
         if(this._wordWrap)
         {
            while(_loc23_ > _loc7_ && !MathUtil.isEquivalent(_loc23_,_loc7_))
            {
               _loc23_ -= _loc7_;
               _loc9_ += _loc26_;
               if(_loc7_ == 0)
               {
                  break;
               }
            }
         }
         if(_loc6_ < _loc23_)
         {
            _loc6_ = _loc23_;
         }
         if(_loc16_)
         {
            param1.x = _loc6_;
         }
         else
         {
            param1.x = this._explicitWidth;
         }
         if(_loc12_)
         {
            param1.y = _loc9_ + _loc26_ - this._currentTextFormat.leading;
         }
         else
         {
            param1.y = this._explicitHeight;
         }
         return param1;
      }
      
      protected function getTruncatedText(param1:Number) : String
      {
         var _loc8_:* = 0;
         var _loc6_:int = 0;
         var _loc9_:BitmapChar = null;
         var _loc14_:Number = NaN;
         var _loc2_:Number = NaN;
         var _loc15_:Number = NaN;
         if(!this._text)
         {
            return "";
         }
         if(param1 == Infinity || this._wordWrap || this._text.indexOf(String.fromCharCode(10)) >= 0 || this._text.indexOf(String.fromCharCode(13)) >= 0)
         {
            return this._text;
         }
         var _loc16_:BitmapFont = this._currentTextFormat.font;
         var _loc10_:Number = this._currentTextFormat.size;
         var _loc11_:Number = this._currentTextFormat.letterSpacing;
         var _loc5_:Boolean = this._currentTextFormat.isKerningEnabled;
         var _loc7_:Number = _loc10_ / _loc16_.size;
         if(_loc7_ !== _loc7_)
         {
            _loc7_ = 1;
         }
         var _loc12_:Number = 0;
         var _loc13_:Number = NaN;
         var _loc3_:int = this._text.length;
         var _loc4_:* = -1;
         _loc8_ = 0;
         while(_loc8_ < _loc3_)
         {
            _loc6_ = this._text.charCodeAt(_loc8_);
            _loc9_ = _loc16_.getChar(_loc6_);
            if(_loc9_ !== null)
            {
               _loc14_ = 0;
               if(_loc5_ && _loc13_ === _loc13_)
               {
                  _loc14_ = _loc9_.getKerning(_loc13_) * _loc7_;
               }
               _loc2_ = _loc9_.width * _loc7_;
               _loc12_ += _loc14_ + _loc2_;
               if(_loc12_ > param1)
               {
                  _loc15_ = Math.abs(_loc12_ - param1);
                  if(_loc15_ > 0.000001)
                  {
                     _loc4_ = _loc8_;
                     _loc12_ += _loc9_.xAdvance * _loc7_ - _loc2_;
                     break;
                  }
               }
               _loc12_ += _loc11_ + _loc9_.xAdvance * _loc7_ - _loc2_;
               _loc13_ = _loc6_;
            }
            _loc8_++;
         }
         if(_loc4_ >= 0)
         {
            _loc3_ = this._truncationText.length;
            _loc8_ = 0;
            while(_loc8_ < _loc3_)
            {
               _loc6_ = this._truncationText.charCodeAt(_loc8_);
               _loc9_ = _loc16_.getChar(_loc6_);
               if(_loc9_ !== null)
               {
                  _loc14_ = 0;
                  if(_loc5_ && _loc13_ === _loc13_)
                  {
                     _loc14_ = _loc9_.getKerning(_loc13_) * _loc7_;
                  }
                  _loc12_ += _loc14_ + _loc9_.xAdvance * _loc7_ + _loc11_;
                  _loc13_ = _loc6_;
               }
               _loc8_++;
            }
            _loc12_ -= _loc11_;
            if(_loc9_ !== null)
            {
               _loc12_ -= (_loc9_.xAdvance - _loc9_.width) * _loc7_;
            }
            _loc8_ = _loc4_;
            while(_loc8_ >= 0)
            {
               _loc6_ = this._text.charCodeAt(_loc8_);
               _loc13_ = _loc8_ > 0 ? this._text.charCodeAt(_loc8_ - 1) : NaN;
               _loc9_ = _loc16_.getChar(_loc6_);
               if(_loc9_ !== null)
               {
                  _loc14_ = 0;
                  if(_loc5_ && _loc13_ === _loc13_)
                  {
                     _loc14_ = _loc9_.getKerning(_loc13_) * _loc7_;
                  }
                  _loc12_ -= _loc14_ + _loc9_.xAdvance * _loc7_ + _loc11_;
                  if(_loc12_ <= param1)
                  {
                     return this._text.substr(0,_loc8_) + this._truncationText;
                  }
               }
               _loc8_--;
            }
            return this._truncationText;
         }
         return this._text;
      }
      
      protected function getVerticalAlignOffsetY() : Number
      {
         var _loc5_:BitmapFont = this._currentTextFormat.font;
         var _loc3_:Number = this._currentTextFormat.size;
         var _loc2_:Number = _loc3_ / _loc5_.size;
         if(_loc2_ !== _loc2_)
         {
            _loc2_ = 1;
         }
         var _loc4_:Number = _loc5_.lineHeight * _loc2_ + this._currentTextFormat.leading;
         var _loc1_:Number = this._numLines * _loc4_;
         if(_loc1_ > this.actualHeight)
         {
            return 0;
         }
         if(this._currentVerticalAlign === "bottom")
         {
            return this.actualHeight - _loc1_;
         }
         if(this._currentVerticalAlign === "center")
         {
            return (this.actualHeight - _loc1_) / 2;
         }
         return 0;
      }
   }
}

import starling.text.BitmapChar;

class CharLocation
{
   
   public var char:BitmapChar;
   
   public var scale:Number;
   
   public var x:Number;
   
   public var y:Number;
   
   public function CharLocation()
   {
      super();
   }
}
