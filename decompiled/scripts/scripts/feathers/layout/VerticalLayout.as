package feathers.layout
{
   import feathers.core.IFeathersControl;
   import feathers.core.IMeasureDisplayObject;
   import feathers.core.IValidating;
   import flash.errors.IllegalOperationError;
   import flash.geom.Point;
   import starling.display.DisplayObject;
   import starling.display.DisplayObjectContainer;
   import starling.utils.Pool;
   
   public class VerticalLayout extends BaseLinearLayout implements IVariableVirtualLayout, ITrimmedVirtualLayout, IGroupedLayout
   {
      
      public static const VERTICAL_ALIGN_TOP:String = "top";
      
      public static const VERTICAL_ALIGN_MIDDLE:String = "middle";
      
      public static const VERTICAL_ALIGN_BOTTOM:String = "bottom";
      
      public static const HORIZONTAL_ALIGN_LEFT:String = "left";
      
      public static const HORIZONTAL_ALIGN_CENTER:String = "center";
      
      public static const HORIZONTAL_ALIGN_RIGHT:String = "right";
      
      public static const HORIZONTAL_ALIGN_JUSTIFY:String = "justify";
      
      protected var _stickyHeader:Boolean = false;
      
      protected var _headerIndices:Vector.<int>;
      
      protected var _distributeHeights:Boolean = false;
      
      protected var _requestedRowCount:int = 0;
      
      protected var _maxRowCount:int = 0;
      
      protected var _scrollPositionVerticalAlign:String = "middle";
      
      protected var _headerScrollPositionVerticalAlign:String = "top";
      
      public function VerticalLayout()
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
      
      public function get stickyHeader() : Boolean
      {
         return this._stickyHeader;
      }
      
      public function set stickyHeader(param1:Boolean) : void
      {
         if(this._stickyHeader == param1)
         {
            return;
         }
         this._stickyHeader = param1;
         this.dispatchEventWith("change");
      }
      
      public function get headerIndices() : Vector.<int>
      {
         return this._headerIndices;
      }
      
      public function set headerIndices(param1:Vector.<int>) : void
      {
         if(this._headerIndices == param1)
         {
            return;
         }
         this._headerIndices = param1;
         this.dispatchEventWith("change");
      }
      
      public function get distributeHeights() : Boolean
      {
         return this._distributeHeights;
      }
      
      public function set distributeHeights(param1:Boolean) : void
      {
         if(this._distributeHeights == param1)
         {
            return;
         }
         this._distributeHeights = param1;
         this.dispatchEventWith("change");
      }
      
      public function get requestedRowCount() : int
      {
         return this._requestedRowCount;
      }
      
      public function set requestedRowCount(param1:int) : void
      {
         if(param1 < 0)
         {
            throw RangeError("requestedRowCount requires a value >= 0");
         }
         if(this._requestedRowCount == param1)
         {
            return;
         }
         this._requestedRowCount = param1;
         this.dispatchEventWith("change");
      }
      
      public function get maxRowCount() : int
      {
         return this._maxRowCount;
      }
      
      public function set maxRowCount(param1:int) : void
      {
         if(param1 < 0)
         {
            throw RangeError("maxRowCount requires a value >= 0");
         }
         if(this._maxRowCount == param1)
         {
            return;
         }
         this._maxRowCount = param1;
         this.dispatchEventWith("change");
      }
      
      public function get scrollPositionVerticalAlign() : String
      {
         return this._scrollPositionVerticalAlign;
      }
      
      public function set scrollPositionVerticalAlign(param1:String) : void
      {
         this._scrollPositionVerticalAlign = param1;
      }
      
      public function get headerScrollPositionVerticalAlign() : String
      {
         return this._headerScrollPositionVerticalAlign;
      }
      
      public function set headerScrollPositionVerticalAlign(param1:String) : void
      {
         this._headerScrollPositionVerticalAlign = param1;
      }
      
      override public function get requiresLayoutOnScroll() : Boolean
      {
         return this._useVirtualLayout || this._headerIndices && this._stickyHeader;
      }
      
      public function layout(param1:Vector.<DisplayObject>, param2:ViewPortBounds = null, param3:LayoutBoundsResult = null) : LayoutBoundsResult
      {
         var _loc25_:Number = NaN;
         var _loc23_:Number = NaN;
         var _loc41_:Number = NaN;
         var _loc45_:int = 0;
         var _loc20_:DisplayObject = null;
         var _loc11_:int = 0;
         var _loc13_:Number = NaN;
         var _loc6_:ILayoutDisplayObject = null;
         var _loc32_:Number = NaN;
         var _loc14_:Number = NaN;
         var _loc7_:Number = NaN;
         var _loc31_:DisplayObject = null;
         var _loc40_:Number = NaN;
         var _loc33_:Number = NaN;
         var _loc18_:VerticalLayoutData = null;
         var _loc36_:Number = NaN;
         var _loc34_:IFeathersControl = null;
         var _loc30_:Number = NaN;
         var _loc24_:Number = NaN;
         var _loc12_:Number = NaN;
         var _loc59_:Number = param2 ? param2.scrollX : 0;
         var _loc56_:Number = param2 ? param2.scrollY : 0;
         var _loc52_:Number = param2 ? param2.x : 0;
         var _loc54_:Number = param2 ? param2.y : 0;
         var _loc46_:Number = param2 ? param2.minWidth : 0;
         var _loc9_:Number = param2 ? param2.minHeight : 0;
         var _loc16_:Number = param2 ? param2.maxWidth : Infinity;
         var _loc38_:Number = param2 ? param2.maxHeight : Infinity;
         var _loc50_:Number = param2 ? param2.explicitWidth : NaN;
         var _loc57_:Number = param2 ? param2.explicitHeight : NaN;
         if(this._useVirtualLayout)
         {
            this.prepareTypicalItem(_loc50_ - this._paddingLeft - this._paddingRight);
            _loc25_ = this._typicalItem ? this._typicalItem.width : 0;
            _loc23_ = this._typicalItem ? this._typicalItem.height : 0;
         }
         var _loc47_:Boolean = _loc50_ !== _loc50_;
         var _loc44_:Boolean = _loc57_ !== _loc57_;
         if(!_loc44_ && this._distributeHeights)
         {
            _loc41_ = this.calculateDistributedHeight(param1,_loc57_,_loc9_,_loc38_,false);
            if(this._useVirtualLayout)
            {
               _loc23_ = _loc41_;
            }
         }
         if(!this._useVirtualLayout || this._hasVariableItemDimensions || this._distributeHeights || this._horizontalAlign != "justify" || _loc47_)
         {
            this.validateItems(param1,_loc50_ - this._paddingLeft - this._paddingRight,_loc46_ - this._paddingLeft - this._paddingRight,_loc16_ - this._paddingLeft - this._paddingRight,_loc57_ - this._paddingTop - this._paddingBottom,_loc9_ - this._paddingTop - this._paddingBottom,_loc38_ - this._paddingTop - this._paddingBottom,_loc41_);
         }
         if(_loc44_ && this._distributeHeights)
         {
            _loc41_ = this.calculateDistributedHeight(param1,_loc57_,_loc9_,_loc38_,true);
         }
         var _loc19_:Boolean = _loc41_ === _loc41_;
         if(!this._useVirtualLayout)
         {
            this.applyPercentHeights(param1,_loc57_,_loc9_,_loc38_);
         }
         var _loc35_:Boolean = this._firstGap === this._firstGap;
         var _loc28_:Boolean = this._lastGap === this._lastGap;
         var _loc58_:Number = this._useVirtualLayout ? _loc25_ : 0;
         var _loc26_:Number;
         var _loc10_:Number = _loc26_ = _loc54_ + this._paddingTop;
         var _loc53_:int = 0;
         var _loc48_:int;
         var _loc49_:int = _loc48_ = int(param1.length);
         var _loc55_:Number = 0;
         var _loc60_:Number = Infinity;
         if(this._useVirtualLayout && !this._hasVariableItemDimensions)
         {
            _loc49_ += this._beforeVirtualizedItemCount + this._afterVirtualizedItemCount;
            _loc53_ = this._beforeVirtualizedItemCount;
            _loc10_ += this._beforeVirtualizedItemCount * (_loc23_ + this._gap);
            if(_loc35_ && this._beforeVirtualizedItemCount > 0)
            {
               _loc10_ = _loc10_ - this._gap + this._firstGap;
            }
         }
         var _loc17_:int = _loc49_ - 2;
         this._discoveredItemsCache.length = 0;
         var _loc37_:int = 0;
         var _loc39_:Number = 0;
         var _loc27_:int = -1;
         var _loc22_:int = -1;
         var _loc8_:int = 0;
         var _loc51_:Number = Infinity;
         if(this._headerIndices && this._stickyHeader)
         {
            _loc8_ = int(this._headerIndices.length);
            if(_loc8_ > 0)
            {
               _loc27_ = 0;
               _loc22_ = this._headerIndices[_loc27_];
            }
         }
         _loc45_ = 0;
         while(_loc45_ < _loc48_)
         {
            if(!this._useVirtualLayout)
            {
               if(this._maxRowCount > 0 && this._maxRowCount == _loc45_)
               {
                  _loc60_ = _loc10_;
               }
               if(this._requestedRowCount > 0 && this._requestedRowCount == _loc45_)
               {
                  _loc55_ = _loc10_;
               }
            }
            _loc20_ = param1[_loc45_];
            _loc11_ = _loc45_ + _loc53_;
            if(_loc22_ == _loc11_)
            {
               if(_loc10_ < _loc56_)
               {
                  if(++_loc27_ < _loc8_)
                  {
                     _loc22_ = this._headerIndices[_loc27_];
                  }
               }
               else if(--_loc27_ >= 0)
               {
                  _loc22_ = this._headerIndices[_loc27_];
                  _loc51_ = _loc10_;
               }
            }
            _loc39_ = this._gap;
            if(_loc35_ && _loc11_ == 0)
            {
               _loc39_ = this._firstGap;
            }
            else if(_loc28_ && _loc11_ > 0 && _loc11_ == _loc17_)
            {
               _loc39_ = this._lastGap;
            }
            if(this._useVirtualLayout && this._hasVariableItemDimensions)
            {
               _loc13_ = Number(this._virtualCache[_loc11_]);
            }
            if(this._useVirtualLayout && !_loc20_)
            {
               if(!this._hasVariableItemDimensions || _loc13_ !== _loc13_)
               {
                  _loc10_ += _loc23_ + _loc39_;
               }
               else
               {
                  _loc10_ += _loc13_ + _loc39_;
               }
            }
            else
            {
               _loc6_ = _loc20_ as ILayoutDisplayObject;
               if(!(_loc6_ !== null && !_loc6_.includeInLayout))
               {
                  _loc32_ = _loc20_.pivotY;
                  if(_loc32_ != 0)
                  {
                     _loc32_ *= _loc20_.scaleY;
                  }
                  _loc20_.y = _loc32_ + _loc10_;
                  _loc14_ = _loc20_.width;
                  if(_loc19_)
                  {
                     _loc20_.height = _loc7_ = _loc41_;
                  }
                  else
                  {
                     _loc7_ = _loc20_.height;
                  }
                  if(this._useVirtualLayout)
                  {
                     if(this._hasVariableItemDimensions)
                     {
                        if(_loc7_ != _loc13_)
                        {
                           this._virtualCache[_loc11_] = _loc7_;
                           if(_loc10_ < _loc56_ && _loc13_ !== _loc13_ && _loc7_ != _loc23_)
                           {
                              this.dispatchEventWith("scroll",false,new Point(0,_loc7_ - _loc23_));
                           }
                           this.dispatchEventWith("change");
                        }
                     }
                     else if(_loc23_ >= 0)
                     {
                        _loc7_ = _loc23_;
                        if(_loc20_ !== this._typicalItem || _loc20_.height != _loc7_)
                        {
                           _loc20_.height = _loc7_;
                        }
                     }
                  }
                  _loc10_ += _loc7_ + _loc39_;
                  if(_loc14_ > _loc58_)
                  {
                     _loc58_ = _loc14_;
                  }
                  if(this._useVirtualLayout)
                  {
                     this._discoveredItemsCache[_loc37_] = _loc20_;
                     _loc37_++;
                  }
               }
            }
            _loc45_++;
         }
         if(this._useVirtualLayout && !this._hasVariableItemDimensions)
         {
            _loc10_ += this._afterVirtualizedItemCount * (_loc23_ + this._gap);
            if(_loc28_ && this._afterVirtualizedItemCount > 0)
            {
               _loc10_ = _loc10_ - this._gap + this._lastGap;
            }
         }
         if(_loc22_ >= 0)
         {
            _loc31_ = param1[_loc22_];
            this.positionStickyHeader(_loc31_,_loc56_,_loc51_);
         }
         if(!this._useVirtualLayout && this._requestedRowCount > _loc48_)
         {
            if(_loc48_ > 0)
            {
               _loc55_ = this._requestedRowCount * _loc10_ / _loc48_;
            }
            else
            {
               _loc55_ = 0;
            }
         }
         var _loc42_:Vector.<DisplayObject> = this._useVirtualLayout ? this._discoveredItemsCache : param1;
         var _loc21_:int = int(_loc42_.length);
         var _loc15_:Number = _loc58_ + this._paddingLeft + this._paddingRight;
         var _loc43_:Number = _loc50_;
         if(_loc43_ !== _loc43_)
         {
            _loc43_ = _loc15_;
            if(_loc43_ < _loc46_)
            {
               _loc43_ = _loc46_;
            }
            else if(_loc43_ > _loc16_)
            {
               _loc43_ = _loc16_;
            }
         }
         var _loc4_:Number = _loc10_ - _loc39_ + this._paddingBottom - _loc54_;
         var _loc5_:Number = _loc57_;
         if(_loc5_ !== _loc5_)
         {
            _loc5_ = _loc4_;
            if(this._requestedRowCount > 0)
            {
               if(this._useVirtualLayout)
               {
                  _loc5_ = this._requestedRowCount * (_loc23_ + this._gap) - this._gap + this._paddingTop + this._paddingBottom;
               }
               else
               {
                  _loc5_ = _loc55_;
               }
            }
            else
            {
               _loc5_ = _loc4_;
               if(this._maxRowCount > 0)
               {
                  if(this._useVirtualLayout)
                  {
                     _loc60_ = this._maxRowCount * (_loc23_ + this._gap) - this._gap + this._paddingTop + this._paddingBottom;
                  }
                  if(_loc60_ < _loc5_)
                  {
                     _loc5_ = _loc60_;
                  }
               }
            }
            if(_loc5_ < _loc9_)
            {
               _loc5_ = _loc9_;
            }
            else if(_loc5_ > _loc38_)
            {
               _loc5_ = _loc38_;
            }
         }
         if(_loc4_ < _loc5_)
         {
            _loc40_ = 0;
            if(this._verticalAlign == "bottom")
            {
               _loc40_ = _loc5_ - _loc4_;
            }
            else if(this._verticalAlign == "middle")
            {
               _loc40_ = Math.round((_loc5_ - _loc4_) / 2);
            }
            if(_loc40_ != 0)
            {
               _loc45_ = 0;
               while(_loc45_ < _loc21_)
               {
                  _loc20_ = _loc42_[_loc45_];
                  if(!(_loc20_ is ILayoutDisplayObject && !ILayoutDisplayObject(_loc20_).includeInLayout))
                  {
                     _loc20_.y += _loc40_;
                  }
                  _loc45_++;
               }
            }
         }
         var _loc29_:Number = _loc43_ - this._paddingLeft - this._paddingRight;
         _loc45_ = 0;
         while(_loc45_ < _loc21_)
         {
            _loc20_ = _loc42_[_loc45_];
            _loc6_ = _loc20_ as ILayoutDisplayObject;
            if(!(_loc6_ !== null && !_loc6_.includeInLayout))
            {
               _loc33_ = _loc20_.pivotX;
               if(_loc33_ != 0)
               {
                  _loc33_ *= _loc20_.scaleX;
               }
               if(this._horizontalAlign == "justify")
               {
                  _loc20_.x = _loc33_ + _loc52_ + this._paddingLeft;
                  _loc20_.width = _loc29_;
               }
               else
               {
                  if(_loc6_ !== null)
                  {
                     _loc18_ = _loc6_.layoutData as VerticalLayoutData;
                     if(_loc18_ !== null)
                     {
                        _loc36_ = _loc18_.percentWidth;
                        if(_loc36_ === _loc36_)
                        {
                           if(_loc36_ < 0)
                           {
                              _loc36_ = 0;
                           }
                           if(_loc36_ > 100)
                           {
                              _loc36_ = 100;
                           }
                           _loc14_ = _loc36_ * _loc29_ / 100;
                           if(_loc20_ is IFeathersControl)
                           {
                              _loc34_ = IFeathersControl(_loc20_);
                              _loc30_ = Number(_loc34_.explicitMinWidth);
                              if(_loc30_ > _loc29_)
                              {
                                 _loc30_ = _loc29_;
                              }
                              if(_loc14_ < _loc30_)
                              {
                                 _loc14_ = _loc30_;
                              }
                              else
                              {
                                 _loc24_ = Number(_loc34_.explicitMaxWidth);
                                 if(_loc14_ > _loc24_)
                                 {
                                    _loc14_ = _loc24_;
                                 }
                              }
                           }
                           _loc20_.width = _loc14_;
                        }
                     }
                  }
                  _loc12_ = _loc43_;
                  if(_loc15_ > _loc12_)
                  {
                     _loc12_ = _loc15_;
                  }
                  switch(this._horizontalAlign)
                  {
                     case "right":
                        _loc20_.x = _loc33_ + _loc52_ + _loc12_ - this._paddingRight - _loc20_.width;
                        break;
                     case "center":
                        _loc20_.x = _loc33_ + _loc52_ + this._paddingLeft + Math.round((_loc12_ - this._paddingLeft - this._paddingRight - _loc20_.width) / 2);
                        break;
                     default:
                        _loc20_.x = _loc33_ + _loc52_ + this._paddingLeft;
                  }
               }
            }
            _loc45_++;
         }
         this._discoveredItemsCache.length = 0;
         if(!param3)
         {
            param3 = new LayoutBoundsResult();
         }
         param3.contentX = 0;
         param3.contentWidth = this._horizontalAlign == "justify" ? _loc43_ : _loc15_;
         param3.contentY = 0;
         param3.contentHeight = _loc4_;
         param3.viewPortWidth = _loc43_;
         param3.viewPortHeight = _loc5_;
         return param3;
      }
      
      public function measureViewPort(param1:int, param2:ViewPortBounds = null, param3:Point = null) : Point
      {
         var _loc14_:Number = NaN;
         var _loc21_:Number = NaN;
         var _loc6_:int = 0;
         var _loc18_:Number = NaN;
         var _loc11_:Number = NaN;
         var _loc9_:Number = NaN;
         var _loc15_:Number = NaN;
         if(!param3)
         {
            param3 = new Point();
         }
         if(!this._useVirtualLayout)
         {
            throw new IllegalOperationError("measureViewPort() may be called only if useVirtualLayout is true.");
         }
         var _loc12_:Number = param2 ? param2.explicitWidth : NaN;
         var _loc20_:Number = param2 ? param2.explicitHeight : NaN;
         var _loc4_:Boolean = _loc12_ !== _loc12_;
         var _loc19_:Boolean = _loc20_ !== _loc20_;
         if(!_loc4_ && !_loc19_)
         {
            param3.x = _loc12_;
            param3.y = _loc20_;
            return param3;
         }
         var _loc7_:Number = param2 ? param2.minWidth : 0;
         var _loc13_:Number = param2 ? param2.minHeight : 0;
         var _loc22_:Number = param2 ? param2.maxWidth : Infinity;
         var _loc17_:Number = param2 ? param2.maxHeight : Infinity;
         this.prepareTypicalItem(_loc12_ - this._paddingLeft - this._paddingRight);
         var _loc10_:Number = this._typicalItem ? this._typicalItem.width : 0;
         var _loc5_:Number = this._typicalItem ? this._typicalItem.height : 0;
         var _loc8_:Boolean = this._firstGap === this._firstGap;
         var _loc16_:Boolean = this._lastGap === this._lastGap;
         if(this._distributeHeights)
         {
            _loc14_ = (_loc5_ + this._gap) * param1;
         }
         else
         {
            _loc14_ = 0;
            _loc21_ = _loc10_;
            if(!this._hasVariableItemDimensions)
            {
               _loc14_ += (_loc5_ + this._gap) * param1;
            }
            else
            {
               _loc6_ = 0;
               while(_loc6_ < param1)
               {
                  _loc18_ = Number(this._virtualCache[_loc6_]);
                  if(_loc18_ !== _loc18_)
                  {
                     _loc14_ += _loc5_ + this._gap;
                  }
                  else
                  {
                     _loc14_ += _loc18_ + this._gap;
                  }
                  _loc6_++;
               }
            }
         }
         _loc14_ -= this._gap;
         if(_loc8_ && param1 > 1)
         {
            _loc14_ = _loc14_ - this._gap + this._firstGap;
         }
         if(_loc16_ && param1 > 2)
         {
            _loc14_ = _loc14_ - this._gap + this._lastGap;
         }
         if(_loc4_)
         {
            _loc11_ = _loc21_ + this._paddingLeft + this._paddingRight;
            if(_loc11_ < _loc7_)
            {
               _loc11_ = _loc7_;
            }
            else if(_loc11_ > _loc22_)
            {
               _loc11_ = _loc22_;
            }
            param3.x = _loc11_;
         }
         else
         {
            param3.x = _loc12_;
         }
         if(_loc19_)
         {
            if(this._requestedRowCount > 0)
            {
               _loc9_ = (_loc5_ + this._gap) * this._requestedRowCount - this._gap;
            }
            else
            {
               _loc9_ = _loc14_;
               if(this._maxRowCount > 0)
               {
                  _loc15_ = (_loc5_ + this._gap) * this._maxRowCount - this._gap;
                  if(_loc15_ < _loc9_)
                  {
                     _loc9_ = _loc15_;
                  }
               }
            }
            _loc9_ += this._paddingTop + this._paddingBottom;
            if(_loc9_ < _loc13_)
            {
               _loc9_ = _loc13_;
            }
            else if(_loc9_ > _loc17_)
            {
               _loc9_ = _loc17_;
            }
            param3.y = _loc9_;
         }
         else
         {
            param3.y = _loc20_;
         }
         return param3;
      }
      
      public function getVisibleIndicesAtScrollPosition(param1:Number, param2:Number, param3:Number, param4:Number, param5:int, param6:Vector.<int> = null) : Vector.<int>
      {
         var _loc15_:Number = NaN;
         var _loc33_:int = 0;
         var _loc36_:int = 0;
         var _loc34_:int = 0;
         var _loc26_:int = 0;
         var _loc18_:Number = NaN;
         var _loc19_:Number = NaN;
         var _loc8_:Number = NaN;
         var _loc12_:Number = NaN;
         var _loc21_:Boolean = false;
         var _loc13_:int = 0;
         var _loc10_:int = 0;
         var _loc16_:int = 0;
         var _loc17_:int = 0;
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
         this.prepareTypicalItem(param3 - this._paddingLeft - this._paddingRight);
         var _loc27_:Number = this._typicalItem ? this._typicalItem.width : 0;
         var _loc24_:Number = this._typicalItem ? this._typicalItem.height : 0;
         var _loc11_:Boolean = this._firstGap === this._firstGap;
         var _loc32_:Boolean = this._lastGap === this._lastGap;
         var _loc7_:int = 0;
         var _loc30_:int = Math.ceil(param4 / (_loc24_ + this._gap)) + 1;
         if(!this._hasVariableItemDimensions)
         {
            _loc15_ = param5 * (_loc24_ + this._gap) - this._gap;
            if(_loc11_ && param5 > 1)
            {
               _loc15_ = _loc15_ - this._gap + this._firstGap;
            }
            if(_loc32_ && param5 > 2)
            {
               _loc15_ = _loc15_ - this._gap + this._lastGap;
            }
            _loc33_ = 0;
            if(_loc15_ < param4)
            {
               if(this._verticalAlign == "bottom")
               {
                  _loc33_ = Math.ceil((param4 - _loc15_) / (_loc24_ + this._gap));
               }
               else if(this._verticalAlign == "middle")
               {
                  _loc33_ = Math.ceil((param4 - _loc15_) / (_loc24_ + this._gap) / 2);
               }
            }
            _loc36_ = (param2 - this._paddingTop) / (_loc24_ + this._gap);
            if(_loc36_ < 0)
            {
               _loc36_ = 0;
            }
            _loc36_ -= _loc33_;
            _loc34_ = _loc36_ + _loc30_;
            if(_loc34_ >= param5)
            {
               _loc34_ = param5 - 1;
            }
            _loc36_ = _loc34_ - _loc30_;
            if(_loc36_ < 0)
            {
               _loc36_ = 0;
            }
            _loc26_ = _loc36_;
            while(_loc26_ <= _loc34_)
            {
               if(_loc26_ >= 0 && _loc26_ < param5)
               {
                  param6[_loc7_] = _loc26_;
               }
               else if(_loc26_ < 0)
               {
                  param6[_loc7_] = param5 + _loc26_;
               }
               else if(_loc26_ >= param5)
               {
                  param6[_loc7_] = _loc26_ - param5;
               }
               _loc7_++;
               _loc26_++;
            }
            return param6;
         }
         var _loc31_:int = -1;
         var _loc22_:int = -1;
         var _loc9_:int = 0;
         if(this._headerIndices && this._stickyHeader)
         {
            _loc9_ = int(this._headerIndices.length);
            if(_loc9_ > 0)
            {
               _loc31_ = 0;
               _loc22_ = this._headerIndices[_loc31_];
            }
         }
         var _loc20_:int = param5 - 2;
         var _loc23_:Number = param2 + param4;
         var _loc28_:Number = this._paddingTop;
         var _loc29_:Boolean = false;
         var _loc14_:Number = _loc28_;
         _loc26_ = 0;
         while(_loc26_ < param5)
         {
            if(_loc22_ == _loc26_)
            {
               if(_loc14_ < param2)
               {
                  if(++_loc31_ < _loc9_)
                  {
                     _loc22_ = this._headerIndices[_loc31_];
                  }
               }
               else if(--_loc31_ >= 0)
               {
                  _loc22_ = this._headerIndices[_loc31_];
                  _loc29_ = true;
               }
            }
            _loc18_ = this._gap;
            if(_loc11_ && _loc26_ == 0)
            {
               _loc18_ = this._firstGap;
            }
            else if(_loc32_ && _loc26_ > 0 && _loc26_ == _loc20_)
            {
               _loc18_ = this._lastGap;
            }
            _loc19_ = Number(this._virtualCache[_loc26_]);
            if(_loc19_ !== _loc19_)
            {
               _loc8_ = _loc24_;
            }
            else
            {
               _loc8_ = _loc19_;
            }
            _loc12_ = _loc14_;
            _loc14_ += _loc8_ + _loc18_;
            if(_loc14_ > param2 && _loc12_ < _loc23_)
            {
               param6[_loc7_] = _loc26_;
               _loc7_++;
            }
            if(_loc14_ >= _loc23_)
            {
               if(!_loc29_)
               {
                  if(--_loc31_ >= 0)
                  {
                     _loc22_ = this._headerIndices[_loc31_];
                  }
               }
               break;
            }
            _loc26_++;
         }
         if(_loc22_ >= 0 && param6.indexOf(_loc22_) < 0)
         {
            _loc21_ = false;
            _loc26_ = 0;
            while(_loc26_ < _loc7_)
            {
               if(_loc22_ <= param6[_loc26_])
               {
                  param6.insertAt(_loc26_,_loc22_);
                  _loc21_ = true;
                  break;
               }
               _loc26_++;
            }
            if(!_loc21_)
            {
               param6[_loc7_] = _loc22_;
            }
            _loc7_++;
         }
         var _loc35_:int = int(param6.length);
         var _loc25_:int = _loc30_ - _loc35_;
         if(_loc25_ > 0 && _loc35_ > 0)
         {
            _loc13_ = param6[0];
            _loc10_ = _loc13_ - _loc25_;
            if(_loc10_ < 0)
            {
               _loc10_ = 0;
            }
            _loc26_ = _loc13_ - 1;
            while(_loc26_ >= _loc10_)
            {
               if(_loc26_ != _loc22_)
               {
                  param6.insertAt(0,_loc26_);
               }
               _loc26_--;
            }
         }
         _loc35_ = int(param6.length);
         _loc25_ = _loc30_ - _loc35_;
         _loc7_ = _loc35_;
         if(_loc25_ > 0)
         {
            _loc16_ = int(_loc35_ > 0 ? param6[_loc35_ - 1] + 1 : 0);
            _loc17_ = _loc16_ + _loc25_;
            if(_loc17_ > param5)
            {
               _loc17_ = param5;
            }
            _loc26_ = _loc16_;
            while(_loc26_ < _loc17_)
            {
               if(_loc26_ != _loc22_)
               {
                  param6[_loc7_] = _loc26_;
                  _loc7_++;
               }
               _loc26_++;
            }
         }
         return param6;
      }
      
      public function getNearestScrollPositionForIndex(param1:int, param2:Number, param3:Number, param4:Vector.<DisplayObject>, param5:Number, param6:Number, param7:Number, param8:Number, param9:Point = null) : Point
      {
         var _loc11_:Number = NaN;
         var _loc15_:Number = NaN;
         var _loc17_:Number = NaN;
         var _loc14_:Point = Pool.getPoint();
         this.calculateScrollRangeOfIndex(param1,param4,param5,param6,param7,param8,_loc14_);
         var _loc16_:Number = _loc14_.x;
         var _loc10_:Number = _loc14_.y;
         var _loc13_:Number = _loc10_ - _loc16_;
         Pool.putPoint(_loc14_);
         if(this._useVirtualLayout)
         {
            if(this._hasVariableItemDimensions)
            {
               _loc11_ = Number(this._virtualCache[param1]);
               if(_loc11_ !== _loc11_)
               {
                  _loc11_ = this._typicalItem.height;
               }
            }
            else
            {
               _loc11_ = this._typicalItem.height;
            }
         }
         else
         {
            _loc11_ = param4[param1].height;
         }
         if(!param9)
         {
            param9 = new Point();
         }
         param9.x = 0;
         var _loc12_:Number = _loc10_ - (_loc13_ - _loc11_);
         if(param3 >= _loc12_ && param3 <= _loc10_)
         {
            param9.y = param3;
         }
         else
         {
            _loc15_ = Math.abs(_loc10_ - param3);
            _loc17_ = Math.abs(_loc12_ - param3);
            if(_loc17_ < _loc15_)
            {
               param9.y = _loc12_;
            }
            else
            {
               param9.y = _loc10_;
            }
         }
         return param9;
      }
      
      public function calculateNavigationDestination(param1:Vector.<DisplayObject>, param2:int, param3:uint, param4:LayoutBoundsResult) : int
      {
         var _loc7_:Number = NaN;
         var _loc14_:int = 0;
         var _loc8_:Number = NaN;
         var _loc9_:int = 0;
         var _loc13_:int = 0;
         var _loc15_:Number = NaN;
         var _loc5_:DisplayObject = null;
         var _loc6_:int = int(param1.length);
         var _loc11_:int = _loc6_ + this._beforeVirtualizedItemCount + this._afterVirtualizedItemCount;
         if(this._useVirtualLayout)
         {
            this.prepareTypicalItem(param4.viewPortWidth - this._paddingLeft - this._paddingRight);
            _loc7_ = this._typicalItem ? this._typicalItem.height : 0;
         }
         var _loc10_:Boolean = false;
         var _loc12_:* = param2;
         if(param3 == 36)
         {
            _loc10_ = true;
            if(_loc11_ > 0)
            {
               _loc12_ = 0;
            }
         }
         else if(param3 == 35)
         {
            _loc12_ = int(_loc11_ - 1);
         }
         else if(param3 == 33)
         {
            _loc10_ = true;
            _loc14_ = 0;
            if(this._useVirtualLayout && this._hasVariableItemDimensions)
            {
               _loc14_ = -this._beforeVirtualizedItemCount;
            }
            _loc8_ = 0;
            _loc9_ = param2;
            while(_loc9_ >= 0)
            {
               _loc13_ = _loc9_ + _loc14_;
               if(this._useVirtualLayout && this._hasVariableItemDimensions)
               {
                  _loc15_ = Number(this._virtualCache[_loc9_]);
               }
               if(_loc13_ < 0 || _loc13_ >= _loc6_)
               {
                  if(_loc15_ === _loc15_)
                  {
                     _loc8_ += _loc15_;
                  }
                  else
                  {
                     _loc8_ += _loc7_;
                  }
               }
               else
               {
                  _loc5_ = param1[_loc13_];
                  if(_loc5_ === null)
                  {
                     if(_loc15_ === _loc15_)
                     {
                        _loc8_ += _loc15_;
                     }
                     else
                     {
                        _loc8_ += _loc7_;
                     }
                  }
                  else
                  {
                     _loc8_ += _loc5_.height;
                  }
               }
               if(_loc8_ > param4.viewPortHeight)
               {
                  break;
               }
               _loc8_ += this._gap;
               _loc12_ = _loc9_;
               _loc9_--;
            }
         }
         else if(param3 == 34)
         {
            _loc8_ = 0;
            _loc14_ = 0;
            if(this._useVirtualLayout && this._hasVariableItemDimensions)
            {
               _loc14_ = -this._beforeVirtualizedItemCount;
            }
            _loc9_ = param2;
            while(_loc9_ < _loc11_)
            {
               _loc13_ = _loc9_ + _loc14_;
               if(this._useVirtualLayout && this._hasVariableItemDimensions)
               {
                  _loc15_ = Number(this._virtualCache[_loc9_]);
               }
               if(_loc13_ < 0 || _loc13_ >= _loc6_)
               {
                  if(_loc15_ === _loc15_)
                  {
                     _loc8_ += _loc15_;
                  }
                  else
                  {
                     _loc8_ += _loc7_;
                  }
               }
               else
               {
                  _loc5_ = param1[_loc13_];
                  if(_loc5_ === null)
                  {
                     if(_loc15_ === _loc15_)
                     {
                        _loc8_ += _loc15_;
                     }
                     else
                     {
                        _loc8_ += _loc7_;
                     }
                  }
                  else
                  {
                     _loc8_ += _loc5_.height;
                  }
               }
               if(_loc8_ > param4.viewPortHeight)
               {
                  break;
               }
               _loc8_ += this._gap;
               _loc12_ = _loc9_;
               _loc9_++;
            }
         }
         else if(param3 == 38)
         {
            _loc10_ = true;
            _loc12_--;
         }
         else if(param3 == 40)
         {
            _loc12_++;
         }
         if(_loc12_ < 0)
         {
            _loc12_ = 0;
         }
         if(_loc12_ >= _loc11_)
         {
            _loc12_ = int(_loc11_ - 1);
         }
         while(this._headerIndices !== null && this._headerIndices.indexOf(_loc12_) != -1)
         {
            if(_loc10_)
            {
               if(_loc12_ == 0)
               {
                  _loc10_ = false;
                  _loc12_++;
               }
               else
               {
                  _loc12_--;
               }
            }
            else
            {
               _loc12_++;
            }
         }
         return _loc12_;
      }
      
      public function getScrollPositionForIndex(param1:int, param2:Vector.<DisplayObject>, param3:Number, param4:Number, param5:Number, param6:Number, param7:Point = null) : Point
      {
         var _loc10_:Number = NaN;
         var _loc12_:Point = Pool.getPoint();
         this.calculateScrollRangeOfIndex(param1,param2,param3,param4,param5,param6,_loc12_);
         var _loc13_:Number = _loc12_.x;
         var _loc9_:Number = _loc12_.y;
         var _loc11_:Number = _loc9_ - _loc13_;
         Pool.putPoint(_loc12_);
         if(this._useVirtualLayout)
         {
            if(this._hasVariableItemDimensions)
            {
               _loc10_ = Number(this._virtualCache[param1]);
               if(_loc10_ !== _loc10_)
               {
                  _loc10_ = this._typicalItem.height;
               }
            }
            else
            {
               _loc10_ = this._typicalItem.height;
            }
         }
         else
         {
            _loc10_ = param2[param1].height;
         }
         if(!param7)
         {
            param7 = new Point();
         }
         param7.x = 0;
         var _loc8_:String = this._scrollPositionVerticalAlign;
         if(this._headerIndices !== null && this._headerIndices.indexOf(param1) != -1)
         {
            _loc8_ = this._headerScrollPositionVerticalAlign;
         }
         switch(_loc8_)
         {
            case "middle":
               _loc9_ -= Math.round((_loc11_ - _loc10_) / 2);
               break;
            case "bottom":
               _loc9_ -= _loc11_ - _loc10_;
         }
         param7.y = _loc9_;
         return param7;
      }
      
      protected function validateItems(param1:Vector.<DisplayObject>, param2:Number, param3:Number, param4:Number, param5:Number, param6:Number, param7:Number, param8:Number) : void
      {
         var _loc15_:int = 0;
         var _loc10_:DisplayObject = null;
         var _loc16_:IFeathersControl = null;
         var _loc12_:ILayoutDisplayObject = null;
         var _loc9_:VerticalLayoutData = null;
         var _loc17_:Number = NaN;
         var _loc22_:Number = NaN;
         var _loc24_:Number = NaN;
         var _loc21_:IMeasureDisplayObject = null;
         var _loc11_:Number = NaN;
         var _loc14_:Number = NaN;
         var _loc20_:Number = NaN;
         var _loc23_:Boolean = param5 !== param5;
         var _loc19_:Number = param5;
         if(_loc23_)
         {
            _loc19_ = param6;
         }
         var _loc13_:Boolean = this._horizontalAlign == "justify";
         var _loc18_:int = int(param1.length);
         _loc15_ = 0;
         while(_loc15_ < _loc18_)
         {
            _loc10_ = param1[_loc15_];
            if(!(!_loc10_ || _loc10_ is ILayoutDisplayObject && !ILayoutDisplayObject(_loc10_).includeInLayout))
            {
               if(_loc13_)
               {
                  _loc10_.width = param2;
                  if(_loc10_ is IFeathersControl)
                  {
                     _loc16_ = IFeathersControl(_loc10_);
                     _loc16_.minWidth = param3;
                     _loc16_.maxWidth = param4;
                  }
               }
               else if(_loc10_ is ILayoutDisplayObject)
               {
                  _loc12_ = ILayoutDisplayObject(_loc10_);
                  _loc9_ = _loc12_.layoutData as VerticalLayoutData;
                  if(_loc9_ !== null)
                  {
                     _loc17_ = _loc9_.percentWidth;
                     _loc22_ = _loc9_.percentHeight;
                     if(_loc17_ === _loc17_)
                     {
                        if(_loc17_ < 0)
                        {
                           _loc17_ = 0;
                        }
                        if(_loc17_ > 100)
                        {
                           _loc17_ = 100;
                        }
                        _loc24_ = param2 * _loc17_ / 100;
                        _loc21_ = IMeasureDisplayObject(_loc10_);
                        _loc11_ = _loc21_.explicitMinWidth;
                        if(_loc21_.explicitMinWidth === _loc21_.explicitMinWidth && _loc24_ < _loc11_)
                        {
                           _loc24_ = _loc11_;
                        }
                        if(_loc24_ > param4)
                        {
                           _loc24_ = param4;
                        }
                        _loc10_.width = _loc24_;
                        if(_loc21_.explicitWidth !== _loc21_.explicitWidth && _loc21_.maxWidth > param4)
                        {
                           _loc21_.maxWidth = param4;
                        }
                     }
                     if(_loc22_ === _loc22_)
                     {
                        _loc14_ = _loc19_ * _loc22_ / 100;
                        _loc21_ = IMeasureDisplayObject(_loc10_);
                        _loc20_ = _loc21_.explicitMinHeight;
                        if(_loc21_.explicitMinHeight === _loc21_.explicitMinHeight && _loc14_ < _loc20_)
                        {
                           _loc14_ = _loc20_;
                        }
                        _loc21_.maxHeight = _loc14_;
                        _loc10_.height = NaN;
                     }
                  }
               }
               if(this._distributeHeights)
               {
                  _loc10_.height = param8;
               }
               if(_loc10_ is IValidating)
               {
                  IValidating(_loc10_).validate();
               }
            }
            _loc15_++;
         }
      }
      
      protected function prepareTypicalItem(param1:Number) : void
      {
         var _loc4_:ILayoutDisplayObject = null;
         var _loc3_:VerticalLayoutData = null;
         var _loc5_:Number = NaN;
         if(!this._typicalItem)
         {
            return;
         }
         var _loc2_:Boolean = false;
         if(this._horizontalAlign == "justify" && param1 === param1)
         {
            _loc2_ = true;
            this._typicalItem.width = param1;
         }
         else if(this._typicalItem is ILayoutDisplayObject)
         {
            _loc4_ = ILayoutDisplayObject(this._typicalItem);
            _loc3_ = _loc4_.layoutData as VerticalLayoutData;
            if(_loc3_ !== null)
            {
               _loc5_ = _loc3_.percentWidth;
               if(_loc5_ === _loc5_)
               {
                  if(_loc5_ < 0)
                  {
                     _loc5_ = 0;
                  }
                  if(_loc5_ > 100)
                  {
                     _loc5_ = 100;
                  }
                  _loc2_ = true;
                  this._typicalItem.width = param1 * _loc5_ / 100;
               }
            }
         }
         if(!_loc2_ && this._resetTypicalItemDimensionsOnMeasure)
         {
            this._typicalItem.width = this._typicalItemWidth;
         }
         if(this._resetTypicalItemDimensionsOnMeasure)
         {
            this._typicalItem.height = this._typicalItemHeight;
         }
         if(this._typicalItem is IValidating)
         {
            IValidating(this._typicalItem).validate();
         }
      }
      
      protected function calculateDistributedHeight(param1:Vector.<DisplayObject>, param2:Number, param3:Number, param4:Number, param5:Boolean) : Number
      {
         var _loc9_:int = 0;
         var _loc7_:DisplayObject = null;
         var _loc8_:Number = NaN;
         var _loc12_:Boolean = false;
         var _loc13_:Boolean = param2 !== param2;
         var _loc14_:int = 0;
         var _loc6_:Number = 0;
         var _loc10_:int = int(param1.length);
         _loc9_ = 0;
         while(_loc9_ < _loc10_)
         {
            _loc7_ = param1[_loc9_];
            if(!(_loc7_ is ILayoutDisplayObject && !ILayoutDisplayObject(_loc7_).includeInLayout))
            {
               _loc14_++;
               _loc8_ = _loc7_.height;
               if(_loc8_ > _loc6_)
               {
                  _loc6_ = _loc8_;
               }
            }
            _loc9_++;
         }
         if(param5 && _loc13_)
         {
            param2 = _loc6_ * _loc14_ + this._paddingTop + this._paddingBottom + this._gap * (_loc14_ - 1);
            _loc12_ = false;
            if(param2 > param4)
            {
               param2 = param4;
               _loc12_ = true;
            }
            else if(param2 < param3)
            {
               param2 = param3;
               _loc12_ = true;
            }
            if(!_loc12_)
            {
               return _loc6_;
            }
         }
         var _loc11_:Number = param2;
         if(_loc13_ && param4 < Infinity)
         {
            _loc11_ = param4;
         }
         _loc11_ = _loc11_ - this._paddingTop - this._paddingBottom - this._gap * (_loc14_ - 1);
         if(_loc14_ > 1 && this._firstGap === this._firstGap)
         {
            _loc11_ += this._gap - this._firstGap;
         }
         if(_loc14_ > 2 && this._lastGap === this._lastGap)
         {
            _loc11_ += this._gap - this._lastGap;
         }
         return _loc11_ / _loc14_;
      }
      
      protected function applyPercentHeights(param1:Vector.<DisplayObject>, param2:Number, param3:Number, param4:Number) : void
      {
         var _loc10_:int = 0;
         var _loc7_:DisplayObject = null;
         var _loc8_:ILayoutDisplayObject = null;
         var _loc6_:VerticalLayoutData = null;
         var _loc17_:Number = NaN;
         var _loc11_:IFeathersControl = null;
         var _loc12_:Boolean = false;
         var _loc19_:Number = NaN;
         var _loc9_:Number = NaN;
         var _loc20_:Number = NaN;
         var _loc5_:Number = param2;
         this._discoveredItemsCache.length = 0;
         var _loc16_:Number = 0;
         var _loc18_:Number = 0;
         var _loc13_:Number = 0;
         var _loc15_:int = int(param1.length);
         var _loc14_:int = 0;
         _loc10_ = 0;
         for(; _loc10_ < _loc15_; _loc10_++)
         {
            _loc7_ = param1[_loc10_];
            if(_loc7_ is ILayoutDisplayObject)
            {
               _loc8_ = ILayoutDisplayObject(_loc7_);
               if(!_loc8_.includeInLayout)
               {
                  continue;
               }
               _loc6_ = _loc8_.layoutData as VerticalLayoutData;
               if(_loc6_)
               {
                  _loc17_ = _loc6_.percentHeight;
                  if(_loc17_ === _loc17_)
                  {
                     if(_loc17_ < 0)
                     {
                        _loc17_ = 0;
                     }
                     if(_loc8_ is IFeathersControl)
                     {
                        _loc11_ = IFeathersControl(_loc8_);
                        _loc18_ += _loc11_.minHeight;
                     }
                     _loc13_ += _loc17_;
                     _loc16_ += this._gap;
                     this._discoveredItemsCache[_loc14_] = _loc7_;
                     _loc14_++;
                     continue;
                  }
               }
            }
            _loc16_ += _loc7_.height + this._gap;
         }
         _loc16_ -= this._gap;
         if(this._firstGap === this._firstGap && _loc15_ > 1)
         {
            _loc16_ += this._firstGap - this._gap;
         }
         else if(this._lastGap === this._lastGap && _loc15_ > 2)
         {
            _loc16_ += this._lastGap - this._gap;
         }
         _loc16_ += this._paddingTop + this._paddingBottom;
         if(_loc13_ < 100)
         {
            _loc13_ = 100;
         }
         if(_loc5_ !== _loc5_)
         {
            _loc5_ = _loc16_ + _loc18_;
            if(_loc5_ < param3)
            {
               _loc5_ = param3;
            }
            else if(_loc5_ > param4)
            {
               _loc5_ = param4;
            }
         }
         _loc5_ -= _loc16_;
         if(_loc5_ < 0)
         {
            _loc5_ = 0;
         }
         do
         {
            _loc12_ = false;
            _loc19_ = _loc5_ / _loc13_;
            _loc10_ = 0;
            while(_loc10_ < _loc14_)
            {
               _loc8_ = ILayoutDisplayObject(this._discoveredItemsCache[_loc10_]);
               if(_loc8_)
               {
                  _loc6_ = VerticalLayoutData(_loc8_.layoutData);
                  _loc17_ = _loc6_.percentHeight;
                  if(_loc17_ < 0)
                  {
                     _loc17_ = 0;
                  }
                  _loc9_ = _loc19_ * _loc17_;
                  if(_loc8_ is IFeathersControl)
                  {
                     _loc11_ = IFeathersControl(_loc8_);
                     _loc20_ = Number(_loc11_.explicitMinHeight);
                     if(_loc20_ > _loc5_)
                     {
                        _loc20_ = _loc5_;
                     }
                     if(_loc9_ < _loc20_)
                     {
                        _loc9_ = _loc20_;
                        _loc5_ -= _loc9_;
                        _loc13_ -= _loc17_;
                        this._discoveredItemsCache[_loc10_] = null;
                        _loc12_ = true;
                     }
                  }
                  _loc8_.height = _loc9_;
                  if(_loc8_ is IValidating)
                  {
                     IValidating(_loc8_).validate();
                  }
               }
               _loc10_++;
            }
         }
         while(_loc12_);
         this._discoveredItemsCache.length = 0;
      }
      
      protected function calculateScrollRangeOfIndex(param1:int, param2:Vector.<DisplayObject>, param3:Number, param4:Number, param5:Number, param6:Number, param7:Point) : void
      {
         var _loc22_:Number = NaN;
         var _loc20_:Number = NaN;
         var _loc21_:int = 0;
         var _loc18_:DisplayObject = null;
         var _loc12_:int = 0;
         var _loc14_:Number = NaN;
         var _loc8_:Number = NaN;
         if(this._useVirtualLayout)
         {
            this.prepareTypicalItem(param5 - this._paddingLeft - this._paddingRight);
            _loc22_ = this._typicalItem ? this._typicalItem.width : 0;
            _loc20_ = this._typicalItem ? this._typicalItem.height : 0;
         }
         var _loc26_:int = -1;
         var _loc19_:int = -1;
         var _loc9_:int = 0;
         var _loc17_:Number = 0;
         if(this._headerIndices && this._stickyHeader)
         {
            _loc9_ = int(this._headerIndices.length);
            if(_loc9_ > 0)
            {
               _loc26_ = 0;
               _loc19_ = this._headerIndices[_loc26_];
            }
         }
         var _loc10_:Boolean = this._firstGap === this._firstGap;
         var _loc27_:Boolean = this._lastGap === this._lastGap;
         var _loc11_:Number = param4 + this._paddingTop;
         var _loc15_:Number = 0;
         var _loc13_:Number = this._gap;
         var _loc25_:int = 0;
         var _loc28_:Number = 0;
         var _loc23_:int;
         var _loc24_:int = _loc23_ = int(param2.length);
         if(this._useVirtualLayout && !this._hasVariableItemDimensions)
         {
            _loc24_ += this._beforeVirtualizedItemCount + this._afterVirtualizedItemCount;
            if(param1 < this._beforeVirtualizedItemCount)
            {
               _loc25_ = param1 + 1;
               _loc15_ = _loc20_;
               _loc13_ = this._gap;
            }
            else
            {
               _loc25_ = this._beforeVirtualizedItemCount;
               _loc28_ = param1 - param2.length - this._beforeVirtualizedItemCount + 1;
               if(_loc28_ < 0)
               {
                  _loc28_ = 0;
               }
               _loc11_ += _loc28_ * (_loc20_ + this._gap);
            }
            _loc11_ += _loc25_ * (_loc20_ + this._gap);
         }
         param1 -= _loc25_ + _loc28_;
         var _loc16_:int = _loc24_ - 2;
         _loc21_ = 0;
         while(_loc21_ <= param1)
         {
            _loc18_ = param2[_loc21_];
            _loc12_ = _loc21_ + _loc25_;
            if(_loc10_ && _loc12_ == 0)
            {
               _loc13_ = this._firstGap;
            }
            else if(_loc27_ && _loc12_ > 0 && _loc12_ == _loc16_)
            {
               _loc13_ = this._lastGap;
            }
            else
            {
               _loc13_ = this._gap;
            }
            if(this._useVirtualLayout && this._hasVariableItemDimensions)
            {
               _loc14_ = Number(this._virtualCache[_loc12_]);
            }
            if(this._useVirtualLayout && !_loc18_)
            {
               if(!this._hasVariableItemDimensions || _loc14_ !== _loc14_)
               {
                  _loc15_ = _loc20_;
               }
               else
               {
                  _loc15_ = _loc14_;
               }
            }
            else
            {
               _loc8_ = _loc18_.height;
               if(this._useVirtualLayout)
               {
                  if(this._hasVariableItemDimensions)
                  {
                     if(_loc8_ != _loc14_)
                     {
                        this._virtualCache[_loc12_] = _loc8_;
                        this.dispatchEventWith("change");
                     }
                  }
                  else if(_loc20_ >= 0)
                  {
                     _loc18_.height = _loc8_ = _loc20_;
                  }
               }
               _loc15_ = _loc8_;
            }
            _loc11_ += _loc15_ + _loc13_;
            if(_loc19_ == _loc12_)
            {
               _loc17_ = _loc15_;
               if(++_loc26_ < _loc9_)
               {
                  _loc19_ = this._headerIndices[_loc26_];
               }
            }
            _loc21_++;
         }
         _loc11_ -= _loc15_ + _loc13_;
         param7.x = _loc11_ - param6;
         if(this._stickyHeader && this._headerIndices !== null && this._headerIndices.indexOf(param1) == -1)
         {
            _loc11_ -= _loc17_;
         }
         param7.y = _loc11_;
      }
      
      protected function positionStickyHeader(param1:DisplayObject, param2:Number, param3:Number) : void
      {
         if(!param1 || param1.y >= param2)
         {
            return;
         }
         if(param1 is IValidating)
         {
            IValidating(param1).validate();
         }
         param3 -= param1.height;
         if(param3 > param2)
         {
            param3 = param2;
         }
         param1.y = param3;
         var _loc4_:DisplayObjectContainer = param1.parent;
         if(_loc4_)
         {
            _loc4_.setChildIndex(param1,_loc4_.numChildren - 1);
         }
      }
   }
}

