package feathers.layout
{
   import feathers.core.IFeathersControl;
   import feathers.core.IMeasureDisplayObject;
   import feathers.core.IValidating;
   import flash.errors.IllegalOperationError;
   import flash.geom.Point;
   import starling.display.DisplayObject;
   
   public class HorizontalLayout extends BaseLinearLayout implements IVariableVirtualLayout, ITrimmedVirtualLayout
   {
      
      public static const VERTICAL_ALIGN_TOP:String = "top";
      
      public static const VERTICAL_ALIGN_MIDDLE:String = "middle";
      
      public static const VERTICAL_ALIGN_BOTTOM:String = "bottom";
      
      public static const VERTICAL_ALIGN_JUSTIFY:String = "justify";
      
      public static const HORIZONTAL_ALIGN_LEFT:String = "left";
      
      public static const HORIZONTAL_ALIGN_CENTER:String = "center";
      
      public static const HORIZONTAL_ALIGN_RIGHT:String = "right";
      
      protected var _distributeWidths:Boolean = false;
      
      protected var _requestedColumnCount:int = 0;
      
      protected var _maxColumnCount:int = 0;
      
      protected var _scrollPositionHorizontalAlign:String = "center";
      
      public function HorizontalLayout()
      {
         super();
      }
      
      override public function get horizontalAlign() : String
      {
         return this._horizontalAlign;
      }
      
      override public function get verticalAlign() : String
      {
         return this._verticalAlign;
      }
      
      public function get distributeWidths() : Boolean
      {
         return this._distributeWidths;
      }
      
      public function set distributeWidths(param1:Boolean) : void
      {
         if(this._distributeWidths == param1)
         {
            return;
         }
         this._distributeWidths = param1;
         this.dispatchEventWith("change");
      }
      
      public function get requestedColumnCount() : int
      {
         return this._requestedColumnCount;
      }
      
      public function set requestedColumnCount(param1:int) : void
      {
         if(param1 < 0)
         {
            throw RangeError("requestedColumnCount requires a value >= 0");
         }
         if(this._requestedColumnCount == param1)
         {
            return;
         }
         this._requestedColumnCount = param1;
         this.dispatchEventWith("change");
      }
      
      public function get maxColumnCount() : int
      {
         return this._maxColumnCount;
      }
      
      public function set maxColumnCount(param1:int) : void
      {
         if(param1 < 0)
         {
            throw RangeError("maxColumnCount requires a value >= 0");
         }
         if(this._maxColumnCount == param1)
         {
            return;
         }
         this._maxColumnCount = param1;
         this.dispatchEventWith("change");
      }
      
      public function get scrollPositionHorizontalAlign() : String
      {
         return this._scrollPositionHorizontalAlign;
      }
      
      public function set scrollPositionHorizontalAlign(param1:String) : void
      {
         this._scrollPositionHorizontalAlign = param1;
      }
      
      public function layout(param1:Vector.<DisplayObject>, param2:ViewPortBounds = null, param3:LayoutBoundsResult = null) : LayoutBoundsResult
      {
         var _loc24_:Number = NaN;
         var _loc22_:Number = NaN;
         var _loc23_:Number = NaN;
         var _loc40_:int = 0;
         var _loc20_:DisplayObject = null;
         var _loc11_:int = 0;
         var _loc45_:Number = NaN;
         var _loc6_:ILayoutDisplayObject = null;
         var _loc30_:Number = NaN;
         var _loc14_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc26_:Number = NaN;
         var _loc29_:Number = NaN;
         var _loc18_:HorizontalLayoutData = null;
         var _loc13_:Number = NaN;
         var _loc31_:IFeathersControl = null;
         var _loc53_:Number = NaN;
         var _loc49_:Number = NaN;
         var _loc27_:Number = NaN;
         var _loc52_:Number = param2 ? param2.scrollX : 0;
         var _loc50_:Number = param2 ? param2.scrollY : 0;
         var _loc47_:Number = param2 ? param2.x : 0;
         var _loc48_:Number = param2 ? param2.y : 0;
         var _loc41_:Number = param2 ? param2.minWidth : 0;
         var _loc10_:Number = param2 ? param2.minHeight : 0;
         var _loc16_:Number = param2 ? param2.maxWidth : Infinity;
         var _loc34_:Number = param2 ? param2.maxHeight : Infinity;
         var _loc46_:Number = param2 ? param2.explicitWidth : NaN;
         var _loc51_:Number = param2 ? param2.explicitHeight : NaN;
         if(this._useVirtualLayout)
         {
            this.prepareTypicalItem(_loc51_ - this._paddingTop - this._paddingBottom);
            _loc24_ = this._typicalItem ? this._typicalItem.width : 0;
            _loc22_ = this._typicalItem ? this._typicalItem.height : 0;
         }
         var _loc42_:Boolean = _loc46_ !== _loc46_;
         var _loc39_:Boolean = _loc51_ !== _loc51_;
         if(!_loc42_ && this._distributeWidths)
         {
            _loc23_ = this.calculateDistributedWidth(param1,_loc46_,_loc41_,_loc16_,false);
            if(this._useVirtualLayout)
            {
               _loc24_ = _loc23_;
            }
         }
         if(!this._useVirtualLayout || this._hasVariableItemDimensions || this._distributeWidths || this._verticalAlign != "justify" || _loc39_)
         {
            this.validateItems(param1,_loc51_ - this._paddingTop - this._paddingBottom,_loc10_ - this._paddingTop - this._paddingBottom,_loc34_ - this._paddingTop - this._paddingBottom,_loc46_ - this._paddingLeft - this._paddingRight,_loc41_ - this._paddingLeft - this._paddingRight,_loc16_ - this._paddingLeft - this._paddingRight,_loc23_);
         }
         if(_loc42_ && this._distributeWidths)
         {
            _loc23_ = this.calculateDistributedWidth(param1,_loc46_,_loc41_,_loc16_,false);
         }
         var _loc28_:Boolean = _loc23_ === _loc23_;
         if(!this._useVirtualLayout)
         {
            this.applyPercentWidths(param1,_loc46_,_loc41_,_loc16_);
         }
         var _loc32_:Boolean = this._firstGap === this._firstGap;
         var _loc25_:Boolean = this._lastGap === this._lastGap;
         var _loc19_:Number = this._useVirtualLayout ? _loc22_ : 0;
         var _loc9_:Number = _loc47_ + this._paddingLeft;
         var _loc43_:int;
         var _loc44_:int = _loc43_ = int(param1.length);
         var _loc12_:Number = 0;
         var _loc36_:Number = Infinity;
         if(this._useVirtualLayout && !this._hasVariableItemDimensions)
         {
            _loc44_ += this._beforeVirtualizedItemCount + this._afterVirtualizedItemCount;
            _loc9_ += this._beforeVirtualizedItemCount * (_loc24_ + this._gap);
            if(_loc32_ && this._beforeVirtualizedItemCount > 0)
            {
               _loc9_ = _loc9_ - this._gap + this._firstGap;
            }
         }
         var _loc17_:int = _loc44_ - 2;
         this._discoveredItemsCache.length = 0;
         var _loc33_:int = 0;
         var _loc35_:Number = 0;
         _loc40_ = 0;
         while(_loc40_ < _loc43_)
         {
            if(!this._useVirtualLayout)
            {
               if(this._maxColumnCount > 0 && this._maxColumnCount == _loc40_)
               {
                  _loc36_ = _loc9_;
               }
               if(this._requestedColumnCount > 0 && this._requestedColumnCount == _loc40_)
               {
                  _loc12_ = _loc9_;
               }
            }
            _loc20_ = param1[_loc40_];
            _loc11_ = _loc40_ + this._beforeVirtualizedItemCount;
            _loc35_ = this._gap;
            if(_loc32_ && _loc11_ == 0)
            {
               _loc35_ = this._firstGap;
            }
            else if(_loc25_ && _loc11_ > 0 && _loc11_ == _loc17_)
            {
               _loc35_ = this._lastGap;
            }
            if(this._useVirtualLayout && this._hasVariableItemDimensions)
            {
               _loc45_ = Number(this._virtualCache[_loc11_]);
            }
            if(this._useVirtualLayout && !_loc20_)
            {
               if(!this._hasVariableItemDimensions || _loc45_ !== _loc45_)
               {
                  _loc9_ += _loc24_ + _loc35_;
               }
               else
               {
                  _loc9_ += _loc45_ + _loc35_;
               }
            }
            else
            {
               _loc6_ = _loc20_ as ILayoutDisplayObject;
               if(!(_loc6_ !== null && !_loc6_.includeInLayout))
               {
                  _loc30_ = _loc20_.pivotX;
                  if(_loc30_ != 0)
                  {
                     _loc30_ *= _loc20_.scaleX;
                  }
                  _loc20_.x = _loc30_ + _loc9_;
                  if(_loc28_)
                  {
                     _loc20_.width = _loc14_ = _loc23_;
                  }
                  else
                  {
                     _loc14_ = _loc20_.width;
                  }
                  _loc7_ = _loc20_.height;
                  if(this._useVirtualLayout)
                  {
                     if(this._hasVariableItemDimensions)
                     {
                        if(_loc14_ != _loc45_)
                        {
                           this._virtualCache[_loc11_] = _loc14_;
                           if(_loc9_ < _loc52_ && _loc45_ !== _loc45_ && _loc14_ != _loc24_)
                           {
                              this.dispatchEventWith("scroll",false,new Point(_loc14_ - _loc24_,0));
                           }
                           this.dispatchEventWith("change");
                        }
                     }
                     else if(_loc24_ >= 0)
                     {
                        _loc14_ = _loc24_;
                        if(_loc20_ !== this._typicalItem || _loc20_.width != _loc14_)
                        {
                           _loc20_.width = _loc14_;
                        }
                     }
                  }
                  _loc9_ += _loc14_ + _loc35_;
                  if(_loc7_ > _loc19_)
                  {
                     _loc19_ = _loc7_;
                  }
                  if(this._useVirtualLayout)
                  {
                     this._discoveredItemsCache[_loc33_] = _loc20_;
                     _loc33_++;
                  }
               }
            }
            _loc40_++;
         }
         if(this._useVirtualLayout && !this._hasVariableItemDimensions)
         {
            _loc9_ += this._afterVirtualizedItemCount * (_loc24_ + this._gap);
            if(_loc25_ && this._afterVirtualizedItemCount > 0)
            {
               _loc9_ = _loc9_ - this._gap + this._lastGap;
            }
         }
         if(!this._useVirtualLayout && this._requestedColumnCount > _loc43_)
         {
            if(_loc43_ > 0)
            {
               _loc12_ = this._requestedColumnCount * _loc9_ / _loc43_;
            }
            else
            {
               _loc12_ = 0;
            }
         }
         var _loc37_:Vector.<DisplayObject> = this._useVirtualLayout ? this._discoveredItemsCache : param1;
         var _loc21_:int = int(_loc37_.length);
         var _loc4_:Number = _loc19_ + this._paddingTop + this._paddingBottom;
         var _loc5_:Number = _loc51_;
         if(_loc5_ !== _loc5_)
         {
            _loc5_ = _loc4_;
            if(_loc5_ < _loc10_)
            {
               _loc5_ = _loc10_;
            }
            else if(_loc5_ > _loc34_)
            {
               _loc5_ = _loc34_;
            }
         }
         var _loc15_:Number = _loc9_ - _loc35_ + this._paddingRight - _loc47_;
         var _loc38_:Number = _loc46_;
         if(_loc38_ !== _loc38_)
         {
            if(this._requestedColumnCount > 0)
            {
               if(this._useVirtualLayout)
               {
                  _loc38_ = (_loc24_ + this._gap) * this._requestedColumnCount - this._gap + this._paddingLeft + this._paddingRight;
               }
               else
               {
                  _loc38_ = _loc12_;
               }
            }
            else
            {
               _loc38_ = _loc15_;
               if(this._maxColumnCount > 0)
               {
                  if(this._useVirtualLayout)
                  {
                     _loc36_ = (_loc24_ + this._gap) * this._maxColumnCount - this._gap + this._paddingLeft + this._paddingRight;
                  }
                  if(_loc36_ < _loc38_)
                  {
                     _loc38_ = _loc36_;
                  }
               }
            }
            if(_loc38_ < _loc41_)
            {
               _loc38_ = _loc41_;
            }
            else if(_loc38_ > _loc16_)
            {
               _loc38_ = _loc16_;
            }
         }
         if(_loc15_ < _loc38_)
         {
            _loc26_ = 0;
            if(this._horizontalAlign == "right")
            {
               _loc26_ = _loc38_ - _loc15_;
            }
            else if(this._horizontalAlign == "center")
            {
               _loc26_ = Math.round((_loc38_ - _loc15_) / 2);
            }
            if(_loc26_ != 0)
            {
               _loc40_ = 0;
               while(_loc40_ < _loc21_)
               {
                  _loc20_ = _loc37_[_loc40_];
                  if(!(_loc20_ is ILayoutDisplayObject && !ILayoutDisplayObject(_loc20_).includeInLayout))
                  {
                     _loc20_.x += _loc26_;
                  }
                  _loc40_++;
               }
            }
         }
         var _loc8_:Number = _loc5_ - this._paddingTop - this._paddingBottom;
         _loc40_ = 0;
         while(_loc40_ < _loc21_)
         {
            _loc20_ = _loc37_[_loc40_];
            _loc6_ = _loc20_ as ILayoutDisplayObject;
            if(!(_loc6_ !== null && !_loc6_.includeInLayout))
            {
               _loc29_ = _loc20_.pivotY;
               if(_loc29_ != 0)
               {
                  _loc29_ *= _loc20_.scaleY;
               }
               if(this._verticalAlign == "justify")
               {
                  _loc20_.y = _loc29_ + _loc48_ + this._paddingTop;
                  _loc20_.height = _loc8_;
               }
               else
               {
                  if(_loc6_ !== null)
                  {
                     _loc18_ = _loc6_.layoutData as HorizontalLayoutData;
                     if(_loc18_ !== null)
                     {
                        _loc13_ = _loc18_.percentHeight;
                        if(_loc13_ === _loc13_)
                        {
                           if(_loc13_ < 0)
                           {
                              _loc13_ = 0;
                           }
                           if(_loc13_ > 100)
                           {
                              _loc13_ = 100;
                           }
                           _loc7_ = _loc13_ * _loc8_ / 100;
                           if(_loc20_ is IFeathersControl)
                           {
                              _loc31_ = IFeathersControl(_loc20_);
                              _loc53_ = Number(_loc31_.explicitMinHeight);
                              if(_loc53_ > _loc8_)
                              {
                                 _loc53_ = _loc8_;
                              }
                              if(_loc7_ < _loc53_)
                              {
                                 _loc7_ = _loc53_;
                              }
                              else
                              {
                                 _loc49_ = Number(_loc31_.explicitMaxHeight);
                                 if(_loc7_ > _loc49_)
                                 {
                                    _loc7_ = _loc49_;
                                 }
                              }
                           }
                           _loc20_.height = _loc7_;
                        }
                     }
                  }
                  _loc27_ = _loc5_;
                  if(_loc4_ > _loc27_)
                  {
                     _loc27_ = _loc4_;
                  }
                  switch(this._verticalAlign)
                  {
                     case "bottom":
                        _loc20_.y = _loc29_ + _loc48_ + _loc27_ - this._paddingBottom - _loc20_.height;
                        break;
                     case "middle":
                        _loc20_.y = _loc29_ + _loc48_ + this._paddingTop + Math.round((_loc27_ - this._paddingTop - this._paddingBottom - _loc20_.height) / 2);
                        break;
                     default:
                        _loc20_.y = _loc29_ + _loc48_ + this._paddingTop;
                  }
               }
            }
            _loc40_++;
         }
         this._discoveredItemsCache.length = 0;
         if(!param3)
         {
            param3 = new LayoutBoundsResult();
         }
         param3.contentX = 0;
         param3.contentWidth = _loc15_;
         param3.contentY = 0;
         param3.contentHeight = this._verticalAlign == "justify" ? _loc5_ : _loc4_;
         param3.viewPortWidth = _loc38_;
         param3.viewPortHeight = _loc5_;
         return param3;
      }
      
      public function measureViewPort(param1:int, param2:ViewPortBounds = null, param3:Point = null) : Point
      {
         var _loc13_:Number = NaN;
         var _loc4_:Number = NaN;
         var _loc8_:int = 0;
         var _loc14_:Number = NaN;
         var _loc15_:Number = NaN;
         var _loc5_:Number = NaN;
         var _loc11_:Number = NaN;
         if(!param3)
         {
            param3 = new Point();
         }
         if(!this._useVirtualLayout)
         {
            throw new IllegalOperationError("measureViewPort() may be called only if useVirtualLayout is true.");
         }
         var _loc16_:Number = param2 ? param2.explicitWidth : NaN;
         var _loc21_:Number = param2 ? param2.explicitHeight : NaN;
         var _loc6_:Boolean = _loc16_ !== _loc16_;
         var _loc20_:Boolean = _loc21_ !== _loc21_;
         if(!_loc6_ && !_loc20_)
         {
            param3.x = _loc16_;
            param3.y = _loc21_;
            return param3;
         }
         var _loc9_:Number = param2 ? param2.minWidth : 0;
         var _loc17_:Number = param2 ? param2.minHeight : 0;
         var _loc22_:Number = param2 ? param2.maxWidth : Infinity;
         var _loc19_:Number = param2 ? param2.maxHeight : Infinity;
         this.prepareTypicalItem(_loc21_ - this._paddingTop - this._paddingBottom);
         var _loc12_:Number = this._typicalItem ? this._typicalItem.width : 0;
         var _loc7_:Number = this._typicalItem ? this._typicalItem.height : 0;
         var _loc10_:Boolean = this._firstGap === this._firstGap;
         var _loc18_:Boolean = this._lastGap === this._lastGap;
         if(this._distributeWidths)
         {
            _loc13_ = (_loc12_ + this._gap) * param1;
         }
         else
         {
            _loc13_ = 0;
            _loc4_ = _loc7_;
            if(!this._hasVariableItemDimensions)
            {
               _loc13_ += (_loc12_ + this._gap) * param1;
            }
            else
            {
               _loc8_ = 0;
               while(_loc8_ < param1)
               {
                  _loc14_ = Number(this._virtualCache[_loc8_]);
                  if(_loc14_ !== _loc14_)
                  {
                     _loc13_ += _loc12_ + this._gap;
                  }
                  else
                  {
                     _loc13_ += _loc14_ + this._gap;
                  }
                  _loc8_++;
               }
            }
         }
         _loc13_ -= this._gap;
         if(_loc10_ && param1 > 1)
         {
            _loc13_ = _loc13_ - this._gap + this._firstGap;
         }
         if(_loc18_ && param1 > 2)
         {
            _loc13_ = _loc13_ - this._gap + this._lastGap;
         }
         if(_loc6_)
         {
            if(this._requestedColumnCount > 0)
            {
               _loc15_ = (_loc12_ + this._gap) * this._requestedColumnCount - this._gap + this._paddingLeft + this._paddingRight;
            }
            else
            {
               _loc15_ = _loc13_ + this._paddingLeft + this._paddingRight;
               if(this._maxColumnCount > 0)
               {
                  _loc5_ = (_loc12_ + this._gap) * this._maxColumnCount - this._gap + this._paddingLeft + this._paddingRight;
                  if(_loc5_ < _loc15_)
                  {
                     _loc15_ = _loc5_;
                  }
               }
            }
            if(_loc15_ < _loc9_)
            {
               _loc15_ = _loc9_;
            }
            else if(_loc15_ > _loc22_)
            {
               _loc15_ = _loc22_;
            }
            param3.x = _loc15_;
         }
         else
         {
            param3.x = _loc16_;
         }
         if(_loc20_)
         {
            _loc11_ = _loc4_ + this._paddingTop + this._paddingBottom;
            if(_loc11_ < _loc17_)
            {
               _loc11_ = _loc17_;
            }
            else if(_loc11_ > _loc19_)
            {
               _loc11_ = _loc19_;
            }
            param3.y = _loc11_;
         }
         else
         {
            param3.y = _loc21_;
         }
         return param3;
      }
      
      public function getVisibleIndicesAtScrollPosition(param1:Number, param2:Number, param3:Number, param4:Number, param5:int, param6:Vector.<int> = null) : Vector.<int>
      {
         var _loc8_:Number = NaN;
         var _loc27_:int = 0;
         var _loc30_:int = 0;
         var _loc28_:int = 0;
         var _loc22_:int = 0;
         var _loc16_:Number = NaN;
         var _loc24_:Number = NaN;
         var _loc17_:Number = NaN;
         var _loc10_:Number = NaN;
         var _loc13_:int = 0;
         var _loc9_:int = 0;
         var _loc14_:int = 0;
         var _loc15_:int = 0;
         if(param6)
         {
            param6.length = 0;
         }
         else
         {
            param6 = new Vector.<int>(0);
         }
         if(!this._useVirtualLayout)
         {
            throw new IllegalOperationError("getVisibleIndicesAtScrollPosition() may be called only if useVirtualLayout is true.");
         }
         this.prepareTypicalItem(param4 - this._paddingTop - this._paddingBottom);
         var _loc23_:Number = this._typicalItem ? this._typicalItem.width : 0;
         var _loc20_:Number = this._typicalItem ? this._typicalItem.height : 0;
         var _loc11_:Boolean = this._firstGap === this._firstGap;
         var _loc26_:Boolean = this._lastGap === this._lastGap;
         var _loc7_:int = 0;
         var _loc25_:int = Math.ceil(param3 / (_loc23_ + this._gap)) + 1;
         if(!this._hasVariableItemDimensions)
         {
            _loc8_ = param5 * (_loc23_ + this._gap) - this._gap;
            if(_loc11_ && param5 > 1)
            {
               _loc8_ = _loc8_ - this._gap + this._firstGap;
            }
            if(_loc26_ && param5 > 2)
            {
               _loc8_ = _loc8_ - this._gap + this._lastGap;
            }
            _loc27_ = 0;
            if(_loc8_ < param3)
            {
               if(this._horizontalAlign == "right")
               {
                  _loc27_ = Math.ceil((param3 - _loc8_) / (_loc23_ + this._gap));
               }
               else if(this._horizontalAlign == "center")
               {
                  _loc27_ = Math.ceil((param3 - _loc8_) / (_loc23_ + this._gap) / 2);
               }
            }
            _loc30_ = (param1 - this._paddingLeft) / (_loc23_ + this._gap);
            if(_loc30_ < 0)
            {
               _loc30_ = 0;
            }
            _loc30_ -= _loc27_;
            _loc28_ = _loc30_ + _loc25_;
            if(_loc28_ >= param5)
            {
               _loc28_ = param5 - 1;
            }
            _loc30_ = _loc28_ - _loc25_;
            if(_loc30_ < 0)
            {
               _loc30_ = 0;
            }
            _loc22_ = _loc30_;
            while(_loc22_ <= _loc28_)
            {
               if(_loc22_ >= 0 && _loc22_ < param5)
               {
                  param6[_loc7_] = _loc22_;
               }
               else if(_loc22_ < 0)
               {
                  param6[_loc7_] = param5 + _loc22_;
               }
               else if(_loc22_ >= param5)
               {
                  param6[_loc7_] = _loc22_ - param5;
               }
               _loc7_++;
               _loc22_++;
            }
            return param6;
         }
         var _loc18_:int = param5 - 2;
         var _loc19_:Number = param1 + param3;
         var _loc12_:Number = this._paddingLeft;
         _loc22_ = 0;
         while(_loc22_ < param5)
         {
            _loc16_ = this._gap;
            if(_loc11_ && _loc22_ == 0)
            {
               _loc16_ = this._firstGap;
            }
            else if(_loc26_ && _loc22_ > 0 && _loc22_ == _loc18_)
            {
               _loc16_ = this._lastGap;
            }
            _loc24_ = Number(this._virtualCache[_loc22_]);
            if(_loc24_ !== _loc24_)
            {
               _loc17_ = _loc23_;
            }
            else
            {
               _loc17_ = _loc24_;
            }
            _loc10_ = _loc12_;
            _loc12_ += _loc17_ + _loc16_;
            if(_loc12_ > param1 && _loc10_ < _loc19_)
            {
               param6[_loc7_] = _loc22_;
               _loc7_++;
            }
            if(_loc12_ >= _loc19_)
            {
               break;
            }
            _loc22_++;
         }
         var _loc29_:int = int(param6.length);
         var _loc21_:int = _loc25_ - _loc29_;
         if(_loc21_ > 0 && _loc29_ > 0)
         {
            _loc13_ = param6[0];
            _loc9_ = _loc13_ - _loc21_;
            if(_loc9_ < 0)
            {
               _loc9_ = 0;
            }
            _loc22_ = _loc13_ - 1;
            while(_loc22_ >= _loc9_)
            {
               param6.insertAt(0,_loc22_);
               _loc22_--;
            }
         }
         _loc7_ = _loc29_ = int(param6.length);
         _loc21_ = _loc25_ - _loc29_;
         if(_loc21_ > 0)
         {
            _loc14_ = int(_loc29_ > 0 ? param6[_loc29_ - 1] + 1 : 0);
            _loc15_ = _loc14_ + _loc21_;
            if(_loc15_ > param5)
            {
               _loc15_ = param5;
            }
            _loc22_ = _loc14_;
            while(_loc22_ < _loc15_)
            {
               param6[_loc7_] = _loc22_;
               _loc7_++;
               _loc22_++;
            }
         }
         return param6;
      }
      
      public function getNearestScrollPositionForIndex(param1:int, param2:Number, param3:Number, param4:Vector.<DisplayObject>, param5:Number, param6:Number, param7:Number, param8:Number, param9:Point = null) : Point
      {
         var _loc12_:Number = NaN;
         var _loc10_:Number = NaN;
         var _loc14_:Number = NaN;
         var _loc11_:Number = this.calculateMaxScrollXOfIndex(param1,param4,param5,param6,param7,param8);
         if(this._useVirtualLayout)
         {
            if(this._hasVariableItemDimensions)
            {
               _loc12_ = Number(this._virtualCache[param1]);
               if(_loc12_ !== _loc12_)
               {
                  _loc12_ = this._typicalItem.width;
               }
            }
            else
            {
               _loc12_ = this._typicalItem.width;
            }
         }
         else
         {
            _loc12_ = param4[param1].width;
         }
         if(!param9)
         {
            param9 = new Point();
         }
         var _loc13_:Number = _loc11_ - (param7 - _loc12_);
         if(param2 >= _loc13_ && param2 <= _loc11_)
         {
            param9.x = param2;
         }
         else
         {
            _loc10_ = Math.abs(_loc11_ - param2);
            _loc14_ = Math.abs(_loc13_ - param2);
            if(_loc14_ < _loc10_)
            {
               param9.x = _loc13_;
            }
            else
            {
               param9.x = _loc11_;
            }
         }
         param9.y = 0;
         return param9;
      }
      
      public function calculateNavigationDestination(param1:Vector.<DisplayObject>, param2:int, param3:uint, param4:LayoutBoundsResult) : int
      {
         var _loc9_:Number = NaN;
         var _loc5_:Number = NaN;
         var _loc14_:int = 0;
         var _loc8_:int = 0;
         var _loc13_:int = 0;
         var _loc11_:Number = NaN;
         var _loc6_:DisplayObject = null;
         var _loc7_:int = int(param1.length);
         var _loc10_:int = _loc7_ + this._beforeVirtualizedItemCount + this._afterVirtualizedItemCount;
         if(this._useVirtualLayout)
         {
            this.prepareTypicalItem(param4.viewPortHeight - this._paddingTop - this._paddingBottom);
            _loc9_ = this._typicalItem ? this._typicalItem.width : 0;
         }
         var _loc12_:* = param2;
         if(param3 == 36)
         {
            if(_loc10_ > 0)
            {
               _loc12_ = 0;
            }
         }
         else if(param3 == 35)
         {
            _loc12_ = int(_loc10_ - 1);
         }
         else if(param3 == 33)
         {
            _loc5_ = 0;
            _loc14_ = 0;
            if(this._useVirtualLayout && this._hasVariableItemDimensions)
            {
               _loc14_ = -this._beforeVirtualizedItemCount;
            }
            _loc8_ = param2;
            while(_loc8_ >= 0)
            {
               _loc13_ = _loc8_ + _loc14_;
               if(this._useVirtualLayout && this._hasVariableItemDimensions)
               {
                  _loc11_ = Number(this._virtualCache[_loc8_]);
               }
               if(_loc13_ < 0 || _loc13_ >= _loc7_)
               {
                  if(_loc11_ === _loc11_)
                  {
                     _loc5_ += _loc11_;
                  }
                  else
                  {
                     _loc5_ += _loc9_;
                  }
               }
               else
               {
                  _loc6_ = param1[_loc13_];
                  if(_loc6_ === null)
                  {
                     if(_loc11_ === _loc11_)
                     {
                        _loc5_ += _loc11_;
                     }
                     else
                     {
                        _loc5_ += _loc9_;
                     }
                  }
                  else
                  {
                     _loc5_ += _loc6_.width;
                  }
               }
               if(_loc5_ > param4.viewPortWidth)
               {
                  break;
               }
               _loc5_ += this._gap;
               _loc12_ = _loc8_;
               _loc8_--;
            }
         }
         else if(param3 == 34)
         {
            _loc5_ = 0;
            _loc14_ = 0;
            if(this._useVirtualLayout && this._hasVariableItemDimensions)
            {
               _loc14_ = -this._beforeVirtualizedItemCount;
            }
            _loc8_ = param2;
            while(_loc8_ < _loc10_)
            {
               _loc13_ = _loc8_ + _loc14_;
               if(this._useVirtualLayout && this._hasVariableItemDimensions)
               {
                  _loc11_ = Number(this._virtualCache[_loc8_]);
               }
               if(_loc13_ < 0 || _loc13_ >= _loc7_)
               {
                  if(_loc11_ === _loc11_)
                  {
                     _loc5_ += _loc11_;
                  }
                  else
                  {
                     _loc5_ += _loc9_;
                  }
               }
               else
               {
                  _loc6_ = param1[_loc13_];
                  if(_loc6_ === null)
                  {
                     if(_loc11_ === _loc11_)
                     {
                        _loc5_ += _loc11_;
                     }
                     else
                     {
                        _loc5_ += _loc9_;
                     }
                  }
                  else
                  {
                     _loc5_ += _loc6_.width;
                  }
               }
               if(_loc5_ > param4.viewPortWidth)
               {
                  break;
               }
               _loc5_ += this._gap;
               _loc12_ = _loc8_;
               _loc8_++;
            }
         }
         else if(param3 == 37)
         {
            _loc12_--;
         }
         else if(param3 == 39)
         {
            _loc12_++;
         }
         if(_loc12_ < 0)
         {
            return 0;
         }
         if(_loc12_ >= _loc10_)
         {
            return _loc10_ - 1;
         }
         return _loc12_;
      }
      
      public function getScrollPositionForIndex(param1:int, param2:Vector.<DisplayObject>, param3:Number, param4:Number, param5:Number, param6:Number, param7:Point = null) : Point
      {
         var _loc9_:Number = NaN;
         var _loc8_:Number = this.calculateMaxScrollXOfIndex(param1,param2,param3,param4,param5,param6);
         if(this._useVirtualLayout)
         {
            if(this._hasVariableItemDimensions)
            {
               _loc9_ = Number(this._virtualCache[param1]);
               if(_loc9_ !== _loc9_)
               {
                  _loc9_ = this._typicalItem.width;
               }
            }
            else
            {
               _loc9_ = this._typicalItem.width;
            }
         }
         else
         {
            _loc9_ = param2[param1].width;
         }
         if(this._scrollPositionHorizontalAlign == "center")
         {
            _loc8_ -= Math.round((param5 - _loc9_) / 2);
         }
         else if(this._scrollPositionHorizontalAlign == "right")
         {
            _loc8_ -= param5 - _loc9_;
         }
         param7.x = _loc8_;
         param7.y = 0;
         return param7;
      }
      
      protected function validateItems(param1:Vector.<DisplayObject>, param2:Number, param3:Number, param4:Number, param5:Number, param6:Number, param7:Number, param8:Number) : void
      {
         var _loc23_:int = 0;
         var _loc20_:DisplayObject = null;
         var _loc12_:IFeathersControl = null;
         var _loc9_:ILayoutDisplayObject = null;
         var _loc19_:HorizontalLayoutData = null;
         var _loc13_:Number = NaN;
         var _loc16_:Number = NaN;
         var _loc18_:Number = NaN;
         var _loc25_:IMeasureDisplayObject = null;
         var _loc21_:Number = NaN;
         var _loc11_:Number = NaN;
         var _loc15_:Number = NaN;
         var _loc22_:Boolean = param5 !== param5;
         var _loc17_:Boolean = param2 !== param2;
         var _loc14_:Number = param5;
         if(_loc22_)
         {
            _loc14_ = param6;
         }
         var _loc10_:Boolean = this._verticalAlign == "justify";
         var _loc24_:int = int(param1.length);
         _loc23_ = 0;
         while(_loc23_ < _loc24_)
         {
            _loc20_ = param1[_loc23_];
            if(!(!_loc20_ || _loc20_ is ILayoutDisplayObject && !ILayoutDisplayObject(_loc20_).includeInLayout))
            {
               if(this._distributeWidths)
               {
                  _loc20_.width = param8;
               }
               if(_loc10_)
               {
                  _loc20_.height = param2;
                  if(_loc20_ is IFeathersControl)
                  {
                     _loc12_ = IFeathersControl(_loc20_);
                     _loc12_.minHeight = param3;
                     _loc12_.maxHeight = param4;
                  }
               }
               else if(_loc20_ is ILayoutDisplayObject)
               {
                  _loc9_ = ILayoutDisplayObject(_loc20_);
                  _loc19_ = _loc9_.layoutData as HorizontalLayoutData;
                  if(_loc19_ !== null)
                  {
                     _loc13_ = _loc19_.percentWidth;
                     _loc16_ = _loc19_.percentHeight;
                     if(_loc13_ === _loc13_)
                     {
                        if(_loc13_ < 0)
                        {
                           _loc13_ = 0;
                        }
                        if(_loc13_ > 100)
                        {
                           _loc13_ = 100;
                        }
                        _loc18_ = _loc14_ * _loc13_ / 100;
                        _loc25_ = IMeasureDisplayObject(_loc20_);
                        _loc21_ = _loc25_.explicitMinWidth;
                        if(_loc25_.explicitMinWidth === _loc25_.explicitMinWidth && _loc18_ < _loc21_)
                        {
                           _loc18_ = _loc21_;
                        }
                        _loc25_.maxWidth = _loc18_;
                        _loc20_.width = NaN;
                     }
                     if(_loc16_ === _loc16_)
                     {
                        if(_loc16_ < 0)
                        {
                           _loc16_ = 0;
                        }
                        if(_loc16_ > 100)
                        {
                           _loc16_ = 100;
                        }
                        _loc11_ = param2 * _loc16_ / 100;
                        _loc25_ = IMeasureDisplayObject(_loc20_);
                        _loc15_ = _loc25_.explicitMinHeight;
                        if(_loc25_.explicitMinHeight === _loc25_.explicitMinHeight && _loc11_ < _loc15_)
                        {
                           _loc11_ = _loc15_;
                        }
                        if(_loc11_ > param4)
                        {
                           _loc11_ = param4;
                        }
                        _loc20_.height = _loc11_;
                        if(_loc25_.explicitHeight !== _loc25_.explicitHeight && _loc25_.maxHeight > param4)
                        {
                           _loc25_.maxHeight = param4;
                        }
                     }
                  }
               }
               if(_loc20_ is IValidating)
               {
                  IValidating(_loc20_).validate();
               }
            }
            _loc23_++;
         }
      }
      
      protected function prepareTypicalItem(param1:Number) : void
      {
         var _loc4_:ILayoutDisplayObject = null;
         var _loc2_:VerticalLayoutData = null;
         var _loc3_:Number = NaN;
         if(!this._typicalItem)
         {
            return;
         }
         if(this._resetTypicalItemDimensionsOnMeasure)
         {
            this._typicalItem.width = this._typicalItemWidth;
         }
         var _loc5_:Boolean = false;
         if(this._verticalAlign == "justify" && param1 === param1)
         {
            _loc5_ = true;
            this._typicalItem.height = param1;
         }
         else if(this._typicalItem is ILayoutDisplayObject)
         {
            _loc4_ = ILayoutDisplayObject(this._typicalItem);
            _loc2_ = _loc4_.layoutData as VerticalLayoutData;
            if(_loc2_ !== null)
            {
               _loc3_ = _loc2_.percentHeight;
               if(_loc3_ === _loc3_)
               {
                  if(_loc3_ < 0)
                  {
                     _loc3_ = 0;
                  }
                  if(_loc3_ > 100)
                  {
                     _loc3_ = 100;
                  }
                  _loc5_ = true;
                  this._typicalItem.height = param1 * _loc3_ / 100;
               }
            }
         }
         if(!_loc5_ && this._resetTypicalItemDimensionsOnMeasure)
         {
            this._typicalItem.height = this._typicalItemHeight;
         }
         if(this._typicalItem is IValidating)
         {
            IValidating(this._typicalItem).validate();
         }
      }
      
      protected function calculateDistributedWidth(param1:Vector.<DisplayObject>, param2:Number, param3:Number, param4:Number, param5:Boolean) : Number
      {
         var _loc8_:int = 0;
         var _loc6_:DisplayObject = null;
         var _loc12_:Number = NaN;
         var _loc11_:Boolean = false;
         var _loc7_:Boolean = param2 !== param2;
         var _loc13_:Number = 0;
         var _loc14_:int = 0;
         var _loc9_:int = int(param1.length);
         _loc8_ = 0;
         while(_loc8_ < _loc9_)
         {
            _loc6_ = param1[_loc8_];
            if(!(_loc6_ is ILayoutDisplayObject && !ILayoutDisplayObject(_loc6_).includeInLayout))
            {
               _loc14_++;
               _loc12_ = _loc6_.width;
               if(_loc12_ > _loc13_)
               {
                  _loc13_ = _loc12_;
               }
            }
            _loc8_++;
         }
         if(param5 && _loc7_)
         {
            param2 = _loc13_ * _loc14_ + this._paddingLeft + this._paddingRight + this._gap * (_loc14_ - 1);
            _loc11_ = false;
            if(param2 > param4)
            {
               param2 = param4;
               _loc11_ = true;
            }
            else if(param2 < param3)
            {
               param2 = param3;
               _loc11_ = true;
            }
            if(!_loc11_)
            {
               return _loc13_;
            }
         }
         var _loc10_:Number = param2;
         if(_loc7_ && param4 < Infinity)
         {
            _loc10_ = param4;
         }
         _loc10_ = _loc10_ - this._paddingLeft - this._paddingRight - this._gap * (_loc14_ - 1);
         if(_loc14_ > 1 && this._firstGap === this._firstGap)
         {
            _loc10_ += this._gap - this._firstGap;
         }
         if(_loc14_ > 2 && this._lastGap === this._lastGap)
         {
            _loc10_ += this._gap - this._lastGap;
         }
         return _loc10_ / _loc14_;
      }
      
      protected function applyPercentWidths(param1:Vector.<DisplayObject>, param2:Number, param3:Number, param4:Number) : void
      {
         var _loc8_:int = 0;
         var _loc6_:DisplayObject = null;
         var _loc7_:ILayoutDisplayObject = null;
         var _loc5_:HorizontalLayoutData = null;
         var _loc14_:Number = NaN;
         var _loc11_:IFeathersControl = null;
         var _loc12_:Boolean = false;
         var _loc18_:Number = NaN;
         var _loc17_:Number = NaN;
         var _loc16_:Number = NaN;
         var _loc19_:Number = param2;
         this._discoveredItemsCache.length = 0;
         var _loc20_:Number = 0;
         var _loc9_:Number = 0;
         var _loc10_:Number = 0;
         var _loc15_:int = int(param1.length);
         var _loc13_:int = 0;
         _loc8_ = 0;
         for(; _loc8_ < _loc15_; _loc8_++)
         {
            _loc6_ = param1[_loc8_];
            if(_loc6_ is ILayoutDisplayObject)
            {
               _loc7_ = ILayoutDisplayObject(_loc6_);
               if(!_loc7_.includeInLayout)
               {
                  continue;
               }
               _loc5_ = _loc7_.layoutData as HorizontalLayoutData;
               if(_loc5_)
               {
                  _loc14_ = _loc5_.percentWidth;
                  if(_loc14_ === _loc14_)
                  {
                     if(_loc14_ < 0)
                     {
                        _loc14_ = 0;
                     }
                     if(_loc7_ is IFeathersControl)
                     {
                        _loc11_ = IFeathersControl(_loc7_);
                        _loc9_ += _loc11_.minWidth;
                     }
                     _loc10_ += _loc14_;
                     _loc20_ += this._gap;
                     this._discoveredItemsCache[_loc13_] = _loc6_;
                     _loc13_++;
                     continue;
                  }
               }
            }
            _loc20_ += _loc6_.width + this._gap;
         }
         _loc20_ -= this._gap;
         if(this._firstGap === this._firstGap && _loc15_ > 1)
         {
            _loc20_ += this._firstGap - this._gap;
         }
         else if(this._lastGap === this._lastGap && _loc15_ > 2)
         {
            _loc20_ += this._lastGap - this._gap;
         }
         _loc20_ += this._paddingLeft + this._paddingRight;
         if(_loc10_ < 100)
         {
            _loc10_ = 100;
         }
         if(_loc19_ !== _loc19_)
         {
            _loc19_ = _loc20_ + _loc9_;
            if(_loc19_ < param3)
            {
               _loc19_ = param3;
            }
            else if(_loc19_ > param4)
            {
               _loc19_ = param4;
            }
         }
         _loc19_ -= _loc20_;
         if(_loc19_ < 0)
         {
            _loc19_ = 0;
         }
         do
         {
            _loc12_ = false;
            _loc18_ = _loc19_ / _loc10_;
            _loc8_ = 0;
            while(_loc8_ < _loc13_)
            {
               _loc7_ = ILayoutDisplayObject(this._discoveredItemsCache[_loc8_]);
               if(_loc7_)
               {
                  _loc5_ = HorizontalLayoutData(_loc7_.layoutData);
                  _loc14_ = _loc5_.percentWidth;
                  if(_loc14_ < 0)
                  {
                     _loc14_ = 0;
                  }
                  _loc17_ = _loc18_ * _loc14_;
                  if(_loc7_ is IFeathersControl)
                  {
                     _loc11_ = IFeathersControl(_loc7_);
                     _loc16_ = Number(_loc11_.explicitMinWidth);
                     if(_loc16_ > _loc19_)
                     {
                        _loc16_ = _loc19_;
                     }
                     if(_loc17_ < _loc16_)
                     {
                        _loc17_ = _loc16_;
                        _loc19_ -= _loc17_;
                        _loc10_ -= _loc14_;
                        this._discoveredItemsCache[_loc8_] = null;
                        _loc12_ = true;
                     }
                  }
                  _loc7_.width = _loc17_;
                  if(_loc7_ is IValidating)
                  {
                     IValidating(_loc7_).validate();
                  }
               }
               _loc8_++;
            }
         }
         while(_loc12_);
         this._discoveredItemsCache.length = 0;
      }
      
      protected function calculateMaxScrollXOfIndex(param1:int, param2:Vector.<DisplayObject>, param3:Number, param4:Number, param5:Number, param6:Number) : Number
      {
         var _loc12_:Number = NaN;
         var _loc9_:Number = NaN;
         var _loc10_:int = 0;
         var _loc8_:DisplayObject = null;
         var _loc18_:int = 0;
         var _loc16_:Number = NaN;
         var _loc21_:Number = NaN;
         if(this._useVirtualLayout)
         {
            this.prepareTypicalItem(param6 - this._paddingTop - this._paddingBottom);
            _loc12_ = this._typicalItem ? this._typicalItem.width : 0;
            _loc9_ = this._typicalItem ? this._typicalItem.height : 0;
         }
         var _loc11_:Boolean = this._firstGap === this._firstGap;
         var _loc19_:Boolean = this._lastGap === this._lastGap;
         var _loc13_:Number = param3 + this._paddingLeft;
         var _loc22_:Number = 0;
         var _loc20_:Number = this._gap;
         var _loc17_:int = 0;
         var _loc23_:Number = 0;
         var _loc14_:int;
         var _loc15_:int = _loc14_ = int(param2.length);
         if(this._useVirtualLayout && !this._hasVariableItemDimensions)
         {
            _loc15_ += this._beforeVirtualizedItemCount + this._afterVirtualizedItemCount;
            if(param1 < this._beforeVirtualizedItemCount)
            {
               _loc17_ = param1 + 1;
               _loc22_ = _loc12_;
               _loc20_ = this._gap;
            }
            else
            {
               _loc17_ = this._beforeVirtualizedItemCount;
               _loc23_ = param1 - param2.length - this._beforeVirtualizedItemCount + 1;
               if(_loc23_ < 0)
               {
                  _loc23_ = 0;
               }
               _loc13_ += _loc23_ * (_loc12_ + this._gap);
            }
            _loc13_ += _loc17_ * (_loc12_ + this._gap);
         }
         param1 -= _loc17_ + _loc23_;
         var _loc7_:int = _loc15_ - 2;
         _loc10_ = 0;
         while(_loc10_ <= param1)
         {
            _loc8_ = param2[_loc10_];
            _loc18_ = _loc10_ + _loc17_;
            if(_loc11_ && _loc18_ == 0)
            {
               _loc20_ = this._firstGap;
            }
            else if(_loc19_ && _loc18_ > 0 && _loc18_ == _loc7_)
            {
               _loc20_ = this._lastGap;
            }
            else
            {
               _loc20_ = this._gap;
            }
            if(this._useVirtualLayout && this._hasVariableItemDimensions)
            {
               _loc16_ = Number(this._virtualCache[_loc18_]);
            }
            if(this._useVirtualLayout && !_loc8_)
            {
               if(!this._hasVariableItemDimensions || _loc16_ !== _loc16_)
               {
                  _loc22_ = _loc12_;
               }
               else
               {
                  _loc22_ = _loc16_;
               }
            }
            else
            {
               _loc21_ = _loc8_.width;
               if(this._useVirtualLayout)
               {
                  if(this._hasVariableItemDimensions)
                  {
                     if(_loc21_ != _loc16_)
                     {
                        this._virtualCache[_loc18_] = _loc21_;
                        this.dispatchEventWith("change");
                     }
                  }
                  else if(_loc12_ >= 0)
                  {
                     _loc8_.width = _loc21_ = _loc12_;
                  }
               }
               _loc22_ = _loc21_;
            }
            _loc13_ += _loc22_ + _loc20_;
            _loc10_++;
         }
         return _loc13_ - (_loc22_ + _loc20_);
      }
   }
}

