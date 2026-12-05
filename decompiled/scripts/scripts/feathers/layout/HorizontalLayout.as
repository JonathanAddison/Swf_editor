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
      
      public function set distributeWidths(value:Boolean) : void
      {
         if(this._distributeWidths == value)
         {
            return;
         }
         this._distributeWidths = value;
         this.dispatchEventWith("change");
      }
      
      public function get requestedColumnCount() : int
      {
         return this._requestedColumnCount;
      }
      
      public function set requestedColumnCount(value:int) : void
      {
         if(value < 0)
         {
            throw RangeError("requestedColumnCount requires a value >= 0");
         }
         if(this._requestedColumnCount == value)
         {
            return;
         }
         this._requestedColumnCount = value;
         this.dispatchEventWith("change");
      }
      
      public function get maxColumnCount() : int
      {
         return this._maxColumnCount;
      }
      
      public function set maxColumnCount(value:int) : void
      {
         if(value < 0)
         {
            throw RangeError("maxColumnCount requires a value >= 0");
         }
         if(this._maxColumnCount == value)
         {
            return;
         }
         this._maxColumnCount = value;
         this.dispatchEventWith("change");
      }
      
      public function get scrollPositionHorizontalAlign() : String
      {
         return this._scrollPositionHorizontalAlign;
      }
      
      public function set scrollPositionHorizontalAlign(value:String) : void
      {
         this._scrollPositionHorizontalAlign = value;
      }
      
      public function layout(items:Vector.<DisplayObject>, viewPortBounds:ViewPortBounds = null, result:LayoutBoundsResult = null) : LayoutBoundsResult
      {
         var calculatedTypicalItemWidth:Number = NaN;
         var calculatedTypicalItemHeight:Number = NaN;
         var distributedWidth:Number = NaN;
         var i:int = 0;
         var item:DisplayObject = null;
         var iNormalized:int = 0;
         var cachedWidth:Number = NaN;
         var layoutItem:ILayoutDisplayObject = null;
         var pivotX:Number = NaN;
         var itemWidth:Number = NaN;
         var itemHeight:Number = NaN;
         var horizontalAlignOffsetX:Number = NaN;
         var pivotY:Number = NaN;
         var layoutData:HorizontalLayoutData = null;
         var percentHeight:Number = NaN;
         var feathersItem:IFeathersControl = null;
         var itemMinHeight:Number = NaN;
         var itemMaxHeight:Number = NaN;
         var verticalAlignHeight:Number = NaN;
         var scrollX:Number = viewPortBounds ? viewPortBounds.scrollX : 0;
         var scrollY:Number = viewPortBounds ? viewPortBounds.scrollY : 0;
         var boundsX:Number = viewPortBounds ? viewPortBounds.x : 0;
         var boundsY:Number = viewPortBounds ? viewPortBounds.y : 0;
         var minWidth:Number = viewPortBounds ? viewPortBounds.minWidth : 0;
         var minHeight:Number = viewPortBounds ? viewPortBounds.minHeight : 0;
         var maxWidth:Number = viewPortBounds ? viewPortBounds.maxWidth : Infinity;
         var maxHeight:Number = viewPortBounds ? viewPortBounds.maxHeight : Infinity;
         var explicitWidth:Number = viewPortBounds ? viewPortBounds.explicitWidth : NaN;
         var explicitHeight:Number = viewPortBounds ? viewPortBounds.explicitHeight : NaN;
         if(this._useVirtualLayout)
         {
            this.prepareTypicalItem(explicitHeight - this._paddingTop - this._paddingBottom);
            calculatedTypicalItemWidth = this._typicalItem ? this._typicalItem.width : 0;
            calculatedTypicalItemHeight = this._typicalItem ? this._typicalItem.height : 0;
         }
         var needsExplicitWidth:Boolean = explicitWidth !== explicitWidth;
         var needsExplicitHeight:Boolean = explicitHeight !== explicitHeight;
         if(!needsExplicitWidth && this._distributeWidths)
         {
            distributedWidth = this.calculateDistributedWidth(items,explicitWidth,minWidth,maxWidth,false);
            if(this._useVirtualLayout)
            {
               calculatedTypicalItemWidth = distributedWidth;
            }
         }
         if(!this._useVirtualLayout || this._hasVariableItemDimensions || this._distributeWidths || this._verticalAlign != "justify" || needsExplicitHeight)
         {
            this.validateItems(items,explicitHeight - this._paddingTop - this._paddingBottom,minHeight - this._paddingTop - this._paddingBottom,maxHeight - this._paddingTop - this._paddingBottom,explicitWidth - this._paddingLeft - this._paddingRight,minWidth - this._paddingLeft - this._paddingRight,maxWidth - this._paddingLeft - this._paddingRight,distributedWidth);
         }
         if(needsExplicitWidth && this._distributeWidths)
         {
            distributedWidth = this.calculateDistributedWidth(items,explicitWidth,minWidth,maxWidth,false);
         }
         var hasDistributedWidth:Boolean = distributedWidth === distributedWidth;
         if(!this._useVirtualLayout)
         {
            this.applyPercentWidths(items,explicitWidth,minWidth,maxWidth);
         }
         var hasFirstGap:Boolean = this._firstGap === this._firstGap;
         var hasLastGap:Boolean = this._lastGap === this._lastGap;
         var maxItemHeight:Number = this._useVirtualLayout ? calculatedTypicalItemHeight : 0;
         var positionX:Number = boundsX + this._paddingLeft;
         var itemCount:int;
         var totalItemCount:int = itemCount = int(items.length);
         var requestedColumnAvailableWidth:Number = 0;
         var maxColumnAvailableWidth:Number = Infinity;
         if(this._useVirtualLayout && !this._hasVariableItemDimensions)
         {
            totalItemCount += this._beforeVirtualizedItemCount + this._afterVirtualizedItemCount;
            positionX += this._beforeVirtualizedItemCount * (calculatedTypicalItemWidth + this._gap);
            if(hasFirstGap && this._beforeVirtualizedItemCount > 0)
            {
               positionX = positionX - this._gap + this._firstGap;
            }
         }
         var secondToLastIndex:int = totalItemCount - 2;
         this._discoveredItemsCache.length = 0;
         var discoveredItemsCacheLastIndex:int = 0;
         var gap:Number = 0;
         for(i = 0; i < itemCount; )
         {
            if(!this._useVirtualLayout)
            {
               if(this._maxColumnCount > 0 && this._maxColumnCount == i)
               {
                  maxColumnAvailableWidth = positionX;
               }
               if(this._requestedColumnCount > 0 && this._requestedColumnCount == i)
               {
                  requestedColumnAvailableWidth = positionX;
               }
            }
            item = items[i];
            iNormalized = i + this._beforeVirtualizedItemCount;
            gap = this._gap;
            if(hasFirstGap && iNormalized == 0)
            {
               gap = this._firstGap;
            }
            else if(hasLastGap && iNormalized > 0 && iNormalized == secondToLastIndex)
            {
               gap = this._lastGap;
            }
            if(this._useVirtualLayout && this._hasVariableItemDimensions)
            {
               cachedWidth = Number(this._virtualCache[iNormalized]);
            }
            if(this._useVirtualLayout && !item)
            {
               if(!this._hasVariableItemDimensions || cachedWidth !== cachedWidth)
               {
                  positionX += calculatedTypicalItemWidth + gap;
               }
               else
               {
                  positionX += cachedWidth + gap;
               }
            }
            else
            {
               layoutItem = item as ILayoutDisplayObject;
               if(!(layoutItem !== null && !layoutItem.includeInLayout))
               {
                  pivotX = item.pivotX;
                  if(pivotX != 0)
                  {
                     pivotX *= item.scaleX;
                  }
                  item.x = pivotX + positionX;
                  if(hasDistributedWidth)
                  {
                     item.width = itemWidth = distributedWidth;
                  }
                  else
                  {
                     itemWidth = item.width;
                  }
                  itemHeight = item.height;
                  if(this._useVirtualLayout)
                  {
                     if(this._hasVariableItemDimensions)
                     {
                        if(itemWidth != cachedWidth)
                        {
                           this._virtualCache[iNormalized] = itemWidth;
                           if(positionX < scrollX && cachedWidth !== cachedWidth && itemWidth != calculatedTypicalItemWidth)
                           {
                              this.dispatchEventWith("scroll",false,new Point(itemWidth - calculatedTypicalItemWidth,0));
                           }
                           this.dispatchEventWith("change");
                        }
                     }
                     else if(calculatedTypicalItemWidth >= 0)
                     {
                        itemWidth = calculatedTypicalItemWidth;
                        if(item !== this._typicalItem || item.width != itemWidth)
                        {
                           item.width = itemWidth;
                        }
                     }
                  }
                  positionX += itemWidth + gap;
                  if(itemHeight > maxItemHeight)
                  {
                     maxItemHeight = itemHeight;
                  }
                  if(this._useVirtualLayout)
                  {
                     this._discoveredItemsCache[discoveredItemsCacheLastIndex] = item;
                     discoveredItemsCacheLastIndex++;
                  }
               }
            }
            i++;
         }
         if(this._useVirtualLayout && !this._hasVariableItemDimensions)
         {
            positionX += this._afterVirtualizedItemCount * (calculatedTypicalItemWidth + this._gap);
            if(hasLastGap && this._afterVirtualizedItemCount > 0)
            {
               positionX = positionX - this._gap + this._lastGap;
            }
         }
         if(!this._useVirtualLayout && this._requestedColumnCount > itemCount)
         {
            if(itemCount > 0)
            {
               requestedColumnAvailableWidth = this._requestedColumnCount * positionX / itemCount;
            }
            else
            {
               requestedColumnAvailableWidth = 0;
            }
         }
         var discoveredItems:Vector.<DisplayObject> = this._useVirtualLayout ? this._discoveredItemsCache : items;
         var discoveredItemCount:int = int(discoveredItems.length);
         var totalHeight:Number = maxItemHeight + this._paddingTop + this._paddingBottom;
         var availableHeight:Number = explicitHeight;
         if(availableHeight !== availableHeight)
         {
            availableHeight = totalHeight;
            if(availableHeight < minHeight)
            {
               availableHeight = minHeight;
            }
            else if(availableHeight > maxHeight)
            {
               availableHeight = maxHeight;
            }
         }
         var totalWidth:Number = positionX - gap + this._paddingRight - boundsX;
         var availableWidth:Number = explicitWidth;
         if(availableWidth !== availableWidth)
         {
            if(this._requestedColumnCount > 0)
            {
               if(this._useVirtualLayout)
               {
                  availableWidth = (calculatedTypicalItemWidth + this._gap) * this._requestedColumnCount - this._gap + this._paddingLeft + this._paddingRight;
               }
               else
               {
                  availableWidth = requestedColumnAvailableWidth;
               }
            }
            else
            {
               availableWidth = totalWidth;
               if(this._maxColumnCount > 0)
               {
                  if(this._useVirtualLayout)
                  {
                     maxColumnAvailableWidth = (calculatedTypicalItemWidth + this._gap) * this._maxColumnCount - this._gap + this._paddingLeft + this._paddingRight;
                  }
                  if(maxColumnAvailableWidth < availableWidth)
                  {
                     availableWidth = maxColumnAvailableWidth;
                  }
               }
            }
            if(availableWidth < minWidth)
            {
               availableWidth = minWidth;
            }
            else if(availableWidth > maxWidth)
            {
               availableWidth = maxWidth;
            }
         }
         if(totalWidth < availableWidth)
         {
            horizontalAlignOffsetX = 0;
            if(this._horizontalAlign == "right")
            {
               horizontalAlignOffsetX = availableWidth - totalWidth;
            }
            else if(this._horizontalAlign == "center")
            {
               horizontalAlignOffsetX = Math.round((availableWidth - totalWidth) / 2);
            }
            if(horizontalAlignOffsetX != 0)
            {
               for(i = 0; i < discoveredItemCount; )
               {
                  item = discoveredItems[i];
                  if(!(item is ILayoutDisplayObject && !ILayoutDisplayObject(item).includeInLayout))
                  {
                     item.x += horizontalAlignOffsetX;
                  }
                  i++;
               }
            }
         }
         var availableHeightMinusPadding:Number = availableHeight - this._paddingTop - this._paddingBottom;
         for(i = 0; i < discoveredItemCount; )
         {
            item = discoveredItems[i];
            layoutItem = item as ILayoutDisplayObject;
            if(!(layoutItem !== null && !layoutItem.includeInLayout))
            {
               pivotY = item.pivotY;
               if(pivotY != 0)
               {
                  pivotY *= item.scaleY;
               }
               if(this._verticalAlign == "justify")
               {
                  item.y = pivotY + boundsY + this._paddingTop;
                  item.height = availableHeightMinusPadding;
               }
               else
               {
                  if(layoutItem !== null)
                  {
                     layoutData = layoutItem.layoutData as HorizontalLayoutData;
                     if(layoutData !== null)
                     {
                        percentHeight = layoutData.percentHeight;
                        if(percentHeight === percentHeight)
                        {
                           if(percentHeight < 0)
                           {
                              percentHeight = 0;
                           }
                           if(percentHeight > 100)
                           {
                              percentHeight = 100;
                           }
                           itemHeight = percentHeight * availableHeightMinusPadding / 100;
                           if(item is IFeathersControl)
                           {
                              feathersItem = IFeathersControl(item);
                              itemMinHeight = Number(feathersItem.explicitMinHeight);
                              if(itemMinHeight > availableHeightMinusPadding)
                              {
                                 itemMinHeight = availableHeightMinusPadding;
                              }
                              if(itemHeight < itemMinHeight)
                              {
                                 itemHeight = itemMinHeight;
                              }
                              else
                              {
                                 itemMaxHeight = Number(feathersItem.explicitMaxHeight);
                                 if(itemHeight > itemMaxHeight)
                                 {
                                    itemHeight = itemMaxHeight;
                                 }
                              }
                           }
                           item.height = itemHeight;
                        }
                     }
                  }
                  verticalAlignHeight = availableHeight;
                  if(totalHeight > verticalAlignHeight)
                  {
                     verticalAlignHeight = totalHeight;
                  }
                  switch(this._verticalAlign)
                  {
                     case "bottom":
                        item.y = pivotY + boundsY + verticalAlignHeight - this._paddingBottom - item.height;
                        break;
                     case "middle":
                        item.y = pivotY + boundsY + this._paddingTop + Math.round((verticalAlignHeight - this._paddingTop - this._paddingBottom - item.height) / 2);
                        break;
                     default:
                        item.y = pivotY + boundsY + this._paddingTop;
                  }
               }
            }
            i++;
         }
         this._discoveredItemsCache.length = 0;
         if(!result)
         {
            result = new LayoutBoundsResult();
         }
         result.contentX = 0;
         result.contentWidth = totalWidth;
         result.contentY = 0;
         result.contentHeight = this._verticalAlign == "justify" ? availableHeight : totalHeight;
         result.viewPortWidth = availableWidth;
         result.viewPortHeight = availableHeight;
         return result;
      }
      
      public function measureViewPort(itemCount:int, viewPortBounds:ViewPortBounds = null, result:Point = null) : Point
      {
         var positionX:Number = NaN;
         var maxItemHeight:Number = NaN;
         var i:int = 0;
         var cachedWidth:Number = NaN;
         var resultWidth:Number = NaN;
         var maxColumnResultWidth:Number = NaN;
         var resultHeight:Number = NaN;
         if(!result)
         {
            result = new Point();
         }
         if(!this._useVirtualLayout)
         {
            throw new IllegalOperationError("measureViewPort() may be called only if useVirtualLayout is true.");
         }
         var explicitWidth:Number = viewPortBounds ? viewPortBounds.explicitWidth : NaN;
         var explicitHeight:Number = viewPortBounds ? viewPortBounds.explicitHeight : NaN;
         var needsWidth:Boolean = explicitWidth !== explicitWidth;
         var needsHeight:Boolean = explicitHeight !== explicitHeight;
         if(!needsWidth && !needsHeight)
         {
            result.x = explicitWidth;
            result.y = explicitHeight;
            return result;
         }
         var minWidth:Number = viewPortBounds ? viewPortBounds.minWidth : 0;
         var minHeight:Number = viewPortBounds ? viewPortBounds.minHeight : 0;
         var maxWidth:Number = viewPortBounds ? viewPortBounds.maxWidth : Infinity;
         var maxHeight:Number = viewPortBounds ? viewPortBounds.maxHeight : Infinity;
         this.prepareTypicalItem(explicitHeight - this._paddingTop - this._paddingBottom);
         var calculatedTypicalItemWidth:Number = this._typicalItem ? this._typicalItem.width : 0;
         var calculatedTypicalItemHeight:Number = this._typicalItem ? this._typicalItem.height : 0;
         var hasFirstGap:Boolean = this._firstGap === this._firstGap;
         var hasLastGap:Boolean = this._lastGap === this._lastGap;
         if(this._distributeWidths)
         {
            positionX = (calculatedTypicalItemWidth + this._gap) * itemCount;
         }
         else
         {
            positionX = 0;
            maxItemHeight = calculatedTypicalItemHeight;
            if(!this._hasVariableItemDimensions)
            {
               positionX += (calculatedTypicalItemWidth + this._gap) * itemCount;
            }
            else
            {
               i = 0;
               while(i < itemCount)
               {
                  cachedWidth = Number(this._virtualCache[i]);
                  if(cachedWidth !== cachedWidth)
                  {
                     positionX += calculatedTypicalItemWidth + this._gap;
                  }
                  else
                  {
                     positionX += cachedWidth + this._gap;
                  }
                  i++;
               }
            }
         }
         positionX -= this._gap;
         if(hasFirstGap && itemCount > 1)
         {
            positionX = positionX - this._gap + this._firstGap;
         }
         if(hasLastGap && itemCount > 2)
         {
            positionX = positionX - this._gap + this._lastGap;
         }
         if(needsWidth)
         {
            if(this._requestedColumnCount > 0)
            {
               resultWidth = (calculatedTypicalItemWidth + this._gap) * this._requestedColumnCount - this._gap + this._paddingLeft + this._paddingRight;
            }
            else
            {
               resultWidth = positionX + this._paddingLeft + this._paddingRight;
               if(this._maxColumnCount > 0)
               {
                  maxColumnResultWidth = (calculatedTypicalItemWidth + this._gap) * this._maxColumnCount - this._gap + this._paddingLeft + this._paddingRight;
                  if(maxColumnResultWidth < resultWidth)
                  {
                     resultWidth = maxColumnResultWidth;
                  }
               }
            }
            if(resultWidth < minWidth)
            {
               resultWidth = minWidth;
            }
            else if(resultWidth > maxWidth)
            {
               resultWidth = maxWidth;
            }
            result.x = resultWidth;
         }
         else
         {
            result.x = explicitWidth;
         }
         if(needsHeight)
         {
            resultHeight = maxItemHeight + this._paddingTop + this._paddingBottom;
            if(resultHeight < minHeight)
            {
               resultHeight = minHeight;
            }
            else if(resultHeight > maxHeight)
            {
               resultHeight = maxHeight;
            }
            result.y = resultHeight;
         }
         else
         {
            result.y = explicitHeight;
         }
         return result;
      }
      
      public function getVisibleIndicesAtScrollPosition(scrollX:Number, scrollY:Number, width:Number, height:Number, itemCount:int, result:Vector.<int> = null) : Vector.<int>
      {
         var totalItemWidth:Number = NaN;
         var indexOffset:int = 0;
         var minimum:int = 0;
         var maximum:int = 0;
         var i:int = 0;
         var gap:Number = NaN;
         var cachedWidth:Number = NaN;
         var itemWidth:Number = NaN;
         var oldPositionX:Number = NaN;
         var firstExistingIndex:int = 0;
         var lastIndexToAdd:int = 0;
         var startIndex:int = 0;
         var endIndex:int = 0;
         if(result)
         {
            result.length = 0;
         }
         else
         {
            result = new Vector.<int>(0);
         }
         if(!this._useVirtualLayout)
         {
            throw new IllegalOperationError("getVisibleIndicesAtScrollPosition() may be called only if useVirtualLayout is true.");
         }
         this.prepareTypicalItem(height - this._paddingTop - this._paddingBottom);
         var calculatedTypicalItemWidth:Number = this._typicalItem ? this._typicalItem.width : 0;
         var calculatedTypicalItemHeight:Number = this._typicalItem ? this._typicalItem.height : 0;
         var hasFirstGap:Boolean = this._firstGap === this._firstGap;
         var hasLastGap:Boolean = this._lastGap === this._lastGap;
         var resultLastIndex:int = 0;
         var maxVisibleTypicalItemCount:int = Math.ceil(width / (calculatedTypicalItemWidth + this._gap)) + 1;
         if(!this._hasVariableItemDimensions)
         {
            totalItemWidth = itemCount * (calculatedTypicalItemWidth + this._gap) - this._gap;
            if(hasFirstGap && itemCount > 1)
            {
               totalItemWidth = totalItemWidth - this._gap + this._firstGap;
            }
            if(hasLastGap && itemCount > 2)
            {
               totalItemWidth = totalItemWidth - this._gap + this._lastGap;
            }
            indexOffset = 0;
            if(totalItemWidth < width)
            {
               if(this._horizontalAlign == "right")
               {
                  indexOffset = Math.ceil((width - totalItemWidth) / (calculatedTypicalItemWidth + this._gap));
               }
               else if(this._horizontalAlign == "center")
               {
                  indexOffset = Math.ceil((width - totalItemWidth) / (calculatedTypicalItemWidth + this._gap) / 2);
               }
            }
            minimum = (scrollX - this._paddingLeft) / (calculatedTypicalItemWidth + this._gap);
            if(minimum < 0)
            {
               minimum = 0;
            }
            minimum -= indexOffset;
            maximum = minimum + maxVisibleTypicalItemCount;
            if(maximum >= itemCount)
            {
               maximum = itemCount - 1;
            }
            minimum = maximum - maxVisibleTypicalItemCount;
            if(minimum < 0)
            {
               minimum = 0;
            }
            for(i = minimum; i <= maximum; )
            {
               if(i >= 0 && i < itemCount)
               {
                  result[resultLastIndex] = i;
               }
               else if(i < 0)
               {
                  result[resultLastIndex] = itemCount + i;
               }
               else if(i >= itemCount)
               {
                  result[resultLastIndex] = i - itemCount;
               }
               resultLastIndex++;
               i++;
            }
            return result;
         }
         var secondToLastIndex:int = itemCount - 2;
         var maxPositionX:Number = scrollX + width;
         var positionX:Number = this._paddingLeft;
         for(i = 0; i < itemCount; )
         {
            gap = this._gap;
            if(hasFirstGap && i == 0)
            {
               gap = this._firstGap;
            }
            else if(hasLastGap && i > 0 && i == secondToLastIndex)
            {
               gap = this._lastGap;
            }
            cachedWidth = Number(this._virtualCache[i]);
            if(cachedWidth !== cachedWidth)
            {
               itemWidth = calculatedTypicalItemWidth;
            }
            else
            {
               itemWidth = cachedWidth;
            }
            oldPositionX = positionX;
            positionX += itemWidth + gap;
            if(positionX > scrollX && oldPositionX < maxPositionX)
            {
               result[resultLastIndex] = i;
               resultLastIndex++;
            }
            if(positionX >= maxPositionX)
            {
               break;
            }
            i++;
         }
         var resultLength:int = int(result.length);
         var visibleItemCountDifference:int = maxVisibleTypicalItemCount - resultLength;
         if(visibleItemCountDifference > 0 && resultLength > 0)
         {
            firstExistingIndex = result[0];
            lastIndexToAdd = firstExistingIndex - visibleItemCountDifference;
            if(lastIndexToAdd < 0)
            {
               lastIndexToAdd = 0;
            }
            for(i = firstExistingIndex - 1; i >= lastIndexToAdd; )
            {
               result.insertAt(0,i);
               i--;
            }
         }
         resultLastIndex = resultLength = int(result.length);
         visibleItemCountDifference = maxVisibleTypicalItemCount - resultLength;
         if(visibleItemCountDifference > 0)
         {
            startIndex = int(resultLength > 0 ? result[resultLength - 1] + 1 : 0);
            endIndex = startIndex + visibleItemCountDifference;
            if(endIndex > itemCount)
            {
               endIndex = itemCount;
            }
            for(i = startIndex; i < endIndex; )
            {
               result[resultLastIndex] = i;
               resultLastIndex++;
               i++;
            }
         }
         return result;
      }
      
      public function getNearestScrollPositionForIndex(index:int, scrollX:Number, scrollY:Number, items:Vector.<DisplayObject>, x:Number, y:Number, width:Number, height:Number, result:Point = null) : Point
      {
         var itemWidth:Number = NaN;
         var leftDifference:Number = NaN;
         var rightDifference:Number = NaN;
         var maxScrollX:Number = this.calculateMaxScrollXOfIndex(index,items,x,y,width,height);
         if(this._useVirtualLayout)
         {
            if(this._hasVariableItemDimensions)
            {
               itemWidth = Number(this._virtualCache[index]);
               if(itemWidth !== itemWidth)
               {
                  itemWidth = this._typicalItem.width;
               }
            }
            else
            {
               itemWidth = this._typicalItem.width;
            }
         }
         else
         {
            itemWidth = items[index].width;
         }
         if(!result)
         {
            result = new Point();
         }
         var rightPosition:Number = maxScrollX - (width - itemWidth);
         if(scrollX >= rightPosition && scrollX <= maxScrollX)
         {
            result.x = scrollX;
         }
         else
         {
            leftDifference = Math.abs(maxScrollX - scrollX);
            rightDifference = Math.abs(rightPosition - scrollX);
            if(rightDifference < leftDifference)
            {
               result.x = rightPosition;
            }
            else
            {
               result.x = maxScrollX;
            }
         }
         result.y = 0;
         return result;
      }
      
      public function calculateNavigationDestination(items:Vector.<DisplayObject>, index:int, keyCode:uint, bounds:LayoutBoundsResult) : int
      {
         var calculatedTypicalItemWidth:Number = NaN;
         var xPosition:Number = NaN;
         var indexOffset:int = 0;
         var i:int = 0;
         var iNormalized:int = 0;
         var cachedWidth:Number = NaN;
         var item:DisplayObject = null;
         var itemArrayCount:int = int(items.length);
         var itemCount:int = itemArrayCount + this._beforeVirtualizedItemCount + this._afterVirtualizedItemCount;
         if(this._useVirtualLayout)
         {
            this.prepareTypicalItem(bounds.viewPortHeight - this._paddingTop - this._paddingBottom);
            calculatedTypicalItemWidth = this._typicalItem ? this._typicalItem.width : 0;
         }
         var result:* = index;
         if(keyCode == 36)
         {
            if(itemCount > 0)
            {
               result = 0;
            }
         }
         else if(keyCode == 35)
         {
            result = int(itemCount - 1);
         }
         else if(keyCode == 33)
         {
            xPosition = 0;
            indexOffset = 0;
            if(this._useVirtualLayout && this._hasVariableItemDimensions)
            {
               indexOffset = -this._beforeVirtualizedItemCount;
            }
            for(i = index; i >= 0; )
            {
               iNormalized = i + indexOffset;
               if(this._useVirtualLayout && this._hasVariableItemDimensions)
               {
                  cachedWidth = Number(this._virtualCache[i]);
               }
               if(iNormalized < 0 || iNormalized >= itemArrayCount)
               {
                  if(cachedWidth === cachedWidth)
                  {
                     xPosition += cachedWidth;
                  }
                  else
                  {
                     xPosition += calculatedTypicalItemWidth;
                  }
               }
               else
               {
                  item = items[iNormalized];
                  if(item === null)
                  {
                     if(cachedWidth === cachedWidth)
                     {
                        xPosition += cachedWidth;
                     }
                     else
                     {
                        xPosition += calculatedTypicalItemWidth;
                     }
                  }
                  else
                  {
                     xPosition += item.width;
                  }
               }
               if(xPosition > bounds.viewPortWidth)
               {
                  break;
               }
               xPosition += this._gap;
               result = i;
               i--;
            }
         }
         else if(keyCode == 34)
         {
            xPosition = 0;
            indexOffset = 0;
            if(this._useVirtualLayout && this._hasVariableItemDimensions)
            {
               indexOffset = -this._beforeVirtualizedItemCount;
            }
            for(i = index; i < itemCount; )
            {
               iNormalized = i + indexOffset;
               if(this._useVirtualLayout && this._hasVariableItemDimensions)
               {
                  cachedWidth = Number(this._virtualCache[i]);
               }
               if(iNormalized < 0 || iNormalized >= itemArrayCount)
               {
                  if(cachedWidth === cachedWidth)
                  {
                     xPosition += cachedWidth;
                  }
                  else
                  {
                     xPosition += calculatedTypicalItemWidth;
                  }
               }
               else
               {
                  item = items[iNormalized];
                  if(item === null)
                  {
                     if(cachedWidth === cachedWidth)
                     {
                        xPosition += cachedWidth;
                     }
                     else
                     {
                        xPosition += calculatedTypicalItemWidth;
                     }
                  }
                  else
                  {
                     xPosition += item.width;
                  }
               }
               if(xPosition > bounds.viewPortWidth)
               {
                  break;
               }
               xPosition += this._gap;
               result = i;
               i++;
            }
         }
         else if(keyCode == 37)
         {
            result--;
         }
         else if(keyCode == 39)
         {
            result++;
         }
         if(result < 0)
         {
            return 0;
         }
         if(result >= itemCount)
         {
            return itemCount - 1;
         }
         return result;
      }
      
      public function getScrollPositionForIndex(index:int, items:Vector.<DisplayObject>, x:Number, y:Number, width:Number, height:Number, result:Point = null) : Point
      {
         var itemWidth:Number = NaN;
         var maxScrollX:Number = this.calculateMaxScrollXOfIndex(index,items,x,y,width,height);
         if(this._useVirtualLayout)
         {
            if(this._hasVariableItemDimensions)
            {
               itemWidth = Number(this._virtualCache[index]);
               if(itemWidth !== itemWidth)
               {
                  itemWidth = this._typicalItem.width;
               }
            }
            else
            {
               itemWidth = this._typicalItem.width;
            }
         }
         else
         {
            itemWidth = items[index].width;
         }
         if(this._scrollPositionHorizontalAlign == "center")
         {
            maxScrollX -= Math.round((width - itemWidth) / 2);
         }
         else if(this._scrollPositionHorizontalAlign == "right")
         {
            maxScrollX -= width - itemWidth;
         }
         result.x = maxScrollX;
         result.y = 0;
         return result;
      }
      
      protected function validateItems(items:Vector.<DisplayObject>, explicitHeight:Number, minHeight:Number, maxHeight:Number, explicitWidth:Number, minWidth:Number, maxWidth:Number, distributedWidth:Number) : void
      {
         var i:int = 0;
         var item:DisplayObject = null;
         var feathersItem:IFeathersControl = null;
         var layoutItem:ILayoutDisplayObject = null;
         var layoutData:HorizontalLayoutData = null;
         var percentWidth:Number = NaN;
         var percentHeight:Number = NaN;
         var itemWidth:Number = NaN;
         var measureItem:IMeasureDisplayObject = null;
         var itemExplicitMinWidth:Number = NaN;
         var itemHeight:Number = NaN;
         var itemExplicitMinHeight:Number = NaN;
         var needsWidth:Boolean = explicitWidth !== explicitWidth;
         var needsHeight:Boolean = explicitHeight !== explicitHeight;
         var containerWidth:Number = explicitWidth;
         if(needsWidth)
         {
            containerWidth = minWidth;
         }
         var isJustified:Boolean = this._verticalAlign == "justify";
         var itemCount:int = int(items.length);
         for(i = 0; i < itemCount; )
         {
            item = items[i];
            if(!(!item || item is ILayoutDisplayObject && !ILayoutDisplayObject(item).includeInLayout))
            {
               if(this._distributeWidths)
               {
                  item.width = distributedWidth;
               }
               if(isJustified)
               {
                  item.height = explicitHeight;
                  if(item is IFeathersControl)
                  {
                     feathersItem = IFeathersControl(item);
                     feathersItem.minHeight = minHeight;
                     feathersItem.maxHeight = maxHeight;
                  }
               }
               else if(item is ILayoutDisplayObject)
               {
                  layoutItem = ILayoutDisplayObject(item);
                  layoutData = layoutItem.layoutData as HorizontalLayoutData;
                  if(layoutData !== null)
                  {
                     percentWidth = layoutData.percentWidth;
                     percentHeight = layoutData.percentHeight;
                     if(percentWidth === percentWidth)
                     {
                        if(percentWidth < 0)
                        {
                           percentWidth = 0;
                        }
                        if(percentWidth > 100)
                        {
                           percentWidth = 100;
                        }
                        itemWidth = containerWidth * percentWidth / 100;
                        measureItem = IMeasureDisplayObject(item);
                        itemExplicitMinWidth = measureItem.explicitMinWidth;
                        if(measureItem.explicitMinWidth === measureItem.explicitMinWidth && itemWidth < itemExplicitMinWidth)
                        {
                           itemWidth = itemExplicitMinWidth;
                        }
                        measureItem.maxWidth = itemWidth;
                        item.width = NaN;
                     }
                     if(percentHeight === percentHeight)
                     {
                        if(percentHeight < 0)
                        {
                           percentHeight = 0;
                        }
                        if(percentHeight > 100)
                        {
                           percentHeight = 100;
                        }
                        itemHeight = explicitHeight * percentHeight / 100;
                        measureItem = IMeasureDisplayObject(item);
                        itemExplicitMinHeight = measureItem.explicitMinHeight;
                        if(measureItem.explicitMinHeight === measureItem.explicitMinHeight && itemHeight < itemExplicitMinHeight)
                        {
                           itemHeight = itemExplicitMinHeight;
                        }
                        if(itemHeight > maxHeight)
                        {
                           itemHeight = maxHeight;
                        }
                        item.height = itemHeight;
                        if(measureItem.explicitHeight !== measureItem.explicitHeight && measureItem.maxHeight > maxHeight)
                        {
                           measureItem.maxHeight = maxHeight;
                        }
                     }
                  }
               }
               if(item is IValidating)
               {
                  IValidating(item).validate();
               }
            }
            i++;
         }
      }
      
      protected function prepareTypicalItem(justifyHeight:Number) : void
      {
         var layoutItem:ILayoutDisplayObject = null;
         var layoutData:VerticalLayoutData = null;
         var percentHeight:Number = NaN;
         if(!this._typicalItem)
         {
            return;
         }
         if(this._resetTypicalItemDimensionsOnMeasure)
         {
            this._typicalItem.width = this._typicalItemWidth;
         }
         var hasSetHeight:Boolean = false;
         if(this._verticalAlign == "justify" && justifyHeight === justifyHeight)
         {
            hasSetHeight = true;
            this._typicalItem.height = justifyHeight;
         }
         else if(this._typicalItem is ILayoutDisplayObject)
         {
            layoutItem = ILayoutDisplayObject(this._typicalItem);
            layoutData = layoutItem.layoutData as VerticalLayoutData;
            if(layoutData !== null)
            {
               percentHeight = layoutData.percentHeight;
               if(percentHeight === percentHeight)
               {
                  if(percentHeight < 0)
                  {
                     percentHeight = 0;
                  }
                  if(percentHeight > 100)
                  {
                     percentHeight = 100;
                  }
                  hasSetHeight = true;
                  this._typicalItem.height = justifyHeight * percentHeight / 100;
               }
            }
         }
         if(!hasSetHeight && this._resetTypicalItemDimensionsOnMeasure)
         {
            this._typicalItem.height = this._typicalItemHeight;
         }
         if(this._typicalItem is IValidating)
         {
            IValidating(this._typicalItem).validate();
         }
      }
      
      protected function calculateDistributedWidth(items:Vector.<DisplayObject>, explicitWidth:Number, minWidth:Number, maxWidth:Number, measureItems:Boolean) : Number
      {
         var i:int = 0;
         var item:DisplayObject = null;
         var itemWidth:Number = NaN;
         var needsRecalculation:Boolean = false;
         var needsWidth:Boolean = explicitWidth !== explicitWidth;
         var maxItemWidth:Number = 0;
         var includedItemCount:int = 0;
         var itemCount:int = int(items.length);
         for(i = 0; i < itemCount; )
         {
            item = items[i];
            if(!(item is ILayoutDisplayObject && !ILayoutDisplayObject(item).includeInLayout))
            {
               includedItemCount++;
               itemWidth = item.width;
               if(itemWidth > maxItemWidth)
               {
                  maxItemWidth = itemWidth;
               }
            }
            i++;
         }
         if(measureItems && needsWidth)
         {
            explicitWidth = maxItemWidth * includedItemCount + this._paddingLeft + this._paddingRight + this._gap * (includedItemCount - 1);
            needsRecalculation = false;
            if(explicitWidth > maxWidth)
            {
               explicitWidth = maxWidth;
               needsRecalculation = true;
            }
            else if(explicitWidth < minWidth)
            {
               explicitWidth = minWidth;
               needsRecalculation = true;
            }
            if(!needsRecalculation)
            {
               return maxItemWidth;
            }
         }
         var availableSpace:Number = explicitWidth;
         if(needsWidth && maxWidth < Infinity)
         {
            availableSpace = maxWidth;
         }
         availableSpace = availableSpace - this._paddingLeft - this._paddingRight - this._gap * (includedItemCount - 1);
         if(includedItemCount > 1 && this._firstGap === this._firstGap)
         {
            availableSpace += this._gap - this._firstGap;
         }
         if(includedItemCount > 2 && this._lastGap === this._lastGap)
         {
            availableSpace += this._gap - this._lastGap;
         }
         return availableSpace / includedItemCount;
      }
      
      protected function applyPercentWidths(items:Vector.<DisplayObject>, explicitWidth:Number, minWidth:Number, maxWidth:Number) : void
      {
         var i:int = 0;
         var item:DisplayObject = null;
         var layoutItem:ILayoutDisplayObject = null;
         var layoutData:HorizontalLayoutData = null;
         var percentWidth:Number = NaN;
         var feathersItem:IFeathersControl = null;
         var needsAnotherPass:Boolean = false;
         var percentToPixels:Number = NaN;
         var itemWidth:Number = NaN;
         var itemMinWidth:Number = NaN;
         var remainingWidth:Number = explicitWidth;
         this._discoveredItemsCache.length = 0;
         var totalExplicitWidth:Number = 0;
         var totalMinWidth:Number = 0;
         var totalPercentWidth:Number = 0;
         var itemCount:int = int(items.length);
         var pushIndex:int = 0;
         for(i = 0; i < itemCount; i++)
         {
            item = items[i];
            if(item is ILayoutDisplayObject)
            {
               layoutItem = ILayoutDisplayObject(item);
               if(!layoutItem.includeInLayout)
               {
                  continue;
               }
               layoutData = layoutItem.layoutData as HorizontalLayoutData;
               if(layoutData)
               {
                  percentWidth = layoutData.percentWidth;
                  if(percentWidth === percentWidth)
                  {
                     if(percentWidth < 0)
                     {
                        percentWidth = 0;
                     }
                     if(layoutItem is IFeathersControl)
                     {
                        feathersItem = IFeathersControl(layoutItem);
                        totalMinWidth += feathersItem.minWidth;
                     }
                     totalPercentWidth += percentWidth;
                     totalExplicitWidth += this._gap;
                     this._discoveredItemsCache[pushIndex] = item;
                     pushIndex++;
                     continue;
                  }
               }
            }
            totalExplicitWidth += item.width + this._gap;
         }
         totalExplicitWidth -= this._gap;
         if(this._firstGap === this._firstGap && itemCount > 1)
         {
            totalExplicitWidth += this._firstGap - this._gap;
         }
         else if(this._lastGap === this._lastGap && itemCount > 2)
         {
            totalExplicitWidth += this._lastGap - this._gap;
         }
         totalExplicitWidth += this._paddingLeft + this._paddingRight;
         if(totalPercentWidth < 100)
         {
            totalPercentWidth = 100;
         }
         if(remainingWidth !== remainingWidth)
         {
            remainingWidth = totalExplicitWidth + totalMinWidth;
            if(remainingWidth < minWidth)
            {
               remainingWidth = minWidth;
            }
            else if(remainingWidth > maxWidth)
            {
               remainingWidth = maxWidth;
            }
         }
         remainingWidth -= totalExplicitWidth;
         if(remainingWidth < 0)
         {
            remainingWidth = 0;
         }
         do
         {
            needsAnotherPass = false;
            percentToPixels = remainingWidth / totalPercentWidth;
            for(i = 0; i < pushIndex; )
            {
               layoutItem = ILayoutDisplayObject(this._discoveredItemsCache[i]);
               if(layoutItem)
               {
                  layoutData = HorizontalLayoutData(layoutItem.layoutData);
                  percentWidth = layoutData.percentWidth;
                  if(percentWidth < 0)
                  {
                     percentWidth = 0;
                  }
                  itemWidth = percentToPixels * percentWidth;
                  if(layoutItem is IFeathersControl)
                  {
                     feathersItem = IFeathersControl(layoutItem);
                     itemMinWidth = Number(feathersItem.explicitMinWidth);
                     if(itemMinWidth > remainingWidth)
                     {
                        itemMinWidth = remainingWidth;
                     }
                     if(itemWidth < itemMinWidth)
                     {
                        itemWidth = itemMinWidth;
                        remainingWidth -= itemWidth;
                        totalPercentWidth -= percentWidth;
                        this._discoveredItemsCache[i] = null;
                        needsAnotherPass = true;
                     }
                  }
                  layoutItem.width = itemWidth;
                  if(layoutItem is IValidating)
                  {
                     IValidating(layoutItem).validate();
                  }
               }
               i++;
            }
         }
         while(needsAnotherPass);
         this._discoveredItemsCache.length = 0;
      }
      
      protected function calculateMaxScrollXOfIndex(index:int, items:Vector.<DisplayObject>, x:Number, y:Number, width:Number, height:Number) : Number
      {
         var calculatedTypicalItemWidth:Number = NaN;
         var calculatedTypicalItemHeight:Number = NaN;
         var i:int = 0;
         var item:DisplayObject = null;
         var iNormalized:int = 0;
         var cachedWidth:Number = NaN;
         var itemWidth:Number = NaN;
         if(this._useVirtualLayout)
         {
            this.prepareTypicalItem(height - this._paddingTop - this._paddingBottom);
            calculatedTypicalItemWidth = this._typicalItem ? this._typicalItem.width : 0;
            calculatedTypicalItemHeight = this._typicalItem ? this._typicalItem.height : 0;
         }
         var hasFirstGap:Boolean = this._firstGap === this._firstGap;
         var hasLastGap:Boolean = this._lastGap === this._lastGap;
         var positionX:Number = x + this._paddingLeft;
         var lastWidth:Number = 0;
         var gap:Number = this._gap;
         var startIndexOffset:int = 0;
         var endIndexOffset:Number = 0;
         var itemCount:int;
         var totalItemCount:int = itemCount = int(items.length);
         if(this._useVirtualLayout && !this._hasVariableItemDimensions)
         {
            totalItemCount += this._beforeVirtualizedItemCount + this._afterVirtualizedItemCount;
            if(index < this._beforeVirtualizedItemCount)
            {
               startIndexOffset = index + 1;
               lastWidth = calculatedTypicalItemWidth;
               gap = this._gap;
            }
            else
            {
               startIndexOffset = this._beforeVirtualizedItemCount;
               endIndexOffset = index - items.length - this._beforeVirtualizedItemCount + 1;
               if(endIndexOffset < 0)
               {
                  endIndexOffset = 0;
               }
               positionX += endIndexOffset * (calculatedTypicalItemWidth + this._gap);
            }
            positionX += startIndexOffset * (calculatedTypicalItemWidth + this._gap);
         }
         index -= startIndexOffset + endIndexOffset;
         var secondToLastIndex:int = totalItemCount - 2;
         for(i = 0; i <= index; )
         {
            item = items[i];
            iNormalized = i + startIndexOffset;
            if(hasFirstGap && iNormalized == 0)
            {
               gap = this._firstGap;
            }
            else if(hasLastGap && iNormalized > 0 && iNormalized == secondToLastIndex)
            {
               gap = this._lastGap;
            }
            else
            {
               gap = this._gap;
            }
            if(this._useVirtualLayout && this._hasVariableItemDimensions)
            {
               cachedWidth = Number(this._virtualCache[iNormalized]);
            }
            if(this._useVirtualLayout && !item)
            {
               if(!this._hasVariableItemDimensions || cachedWidth !== cachedWidth)
               {
                  lastWidth = calculatedTypicalItemWidth;
               }
               else
               {
                  lastWidth = cachedWidth;
               }
            }
            else
            {
               itemWidth = item.width;
               if(this._useVirtualLayout)
               {
                  if(this._hasVariableItemDimensions)
                  {
                     if(itemWidth != cachedWidth)
                     {
                        this._virtualCache[iNormalized] = itemWidth;
                        this.dispatchEventWith("change");
                     }
                  }
                  else if(calculatedTypicalItemWidth >= 0)
                  {
                     item.width = itemWidth = calculatedTypicalItemWidth;
                  }
               }
               lastWidth = itemWidth;
            }
            positionX += lastWidth + gap;
            i++;
         }
         return positionX - (lastWidth + gap);
      }
   }
}

