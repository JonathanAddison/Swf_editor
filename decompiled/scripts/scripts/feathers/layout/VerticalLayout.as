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
      
      public function set stickyHeader(value:Boolean) : void
      {
         if(this._stickyHeader == value)
         {
            return;
         }
         this._stickyHeader = value;
         this.dispatchEventWith("change");
      }
      
      public function get headerIndices() : Vector.<int>
      {
         return this._headerIndices;
      }
      
      public function set headerIndices(value:Vector.<int>) : void
      {
         if(this._headerIndices == value)
         {
            return;
         }
         this._headerIndices = value;
         this.dispatchEventWith("change");
      }
      
      public function get distributeHeights() : Boolean
      {
         return this._distributeHeights;
      }
      
      public function set distributeHeights(value:Boolean) : void
      {
         if(this._distributeHeights == value)
         {
            return;
         }
         this._distributeHeights = value;
         this.dispatchEventWith("change");
      }
      
      public function get requestedRowCount() : int
      {
         return this._requestedRowCount;
      }
      
      public function set requestedRowCount(value:int) : void
      {
         if(value < 0)
         {
            throw RangeError("requestedRowCount requires a value >= 0");
         }
         if(this._requestedRowCount == value)
         {
            return;
         }
         this._requestedRowCount = value;
         this.dispatchEventWith("change");
      }
      
      public function get maxRowCount() : int
      {
         return this._maxRowCount;
      }
      
      public function set maxRowCount(value:int) : void
      {
         if(value < 0)
         {
            throw RangeError("maxRowCount requires a value >= 0");
         }
         if(this._maxRowCount == value)
         {
            return;
         }
         this._maxRowCount = value;
         this.dispatchEventWith("change");
      }
      
      public function get scrollPositionVerticalAlign() : String
      {
         return this._scrollPositionVerticalAlign;
      }
      
      public function set scrollPositionVerticalAlign(value:String) : void
      {
         this._scrollPositionVerticalAlign = value;
      }
      
      public function get headerScrollPositionVerticalAlign() : String
      {
         return this._headerScrollPositionVerticalAlign;
      }
      
      public function set headerScrollPositionVerticalAlign(value:String) : void
      {
         this._headerScrollPositionVerticalAlign = value;
      }
      
      override public function get requiresLayoutOnScroll() : Boolean
      {
         return this._useVirtualLayout || this._headerIndices && this._stickyHeader;
      }
      
      public function layout(items:Vector.<DisplayObject>, viewPortBounds:ViewPortBounds = null, result:LayoutBoundsResult = null) : LayoutBoundsResult
      {
         var calculatedTypicalItemWidth:Number = NaN;
         var calculatedTypicalItemHeight:Number = NaN;
         var distributedHeight:Number = NaN;
         var i:int = 0;
         var item:DisplayObject = null;
         var iNormalized:int = 0;
         var cachedHeight:Number = NaN;
         var layoutItem:ILayoutDisplayObject = null;
         var pivotY:Number = NaN;
         var itemWidth:Number = NaN;
         var itemHeight:Number = NaN;
         var header:DisplayObject = null;
         var verticalAlignOffsetY:Number = NaN;
         var pivotX:Number = NaN;
         var layoutData:VerticalLayoutData = null;
         var percentWidth:Number = NaN;
         var feathersItem:IFeathersControl = null;
         var itemMinWidth:Number = NaN;
         var itemMaxWidth:Number = NaN;
         var horizontalAlignWidth:Number = NaN;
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
            this.prepareTypicalItem(explicitWidth - this._paddingLeft - this._paddingRight);
            calculatedTypicalItemWidth = this._typicalItem ? this._typicalItem.width : 0;
            calculatedTypicalItemHeight = this._typicalItem ? this._typicalItem.height : 0;
         }
         var needsExplicitWidth:Boolean = explicitWidth !== explicitWidth;
         var needsExplicitHeight:Boolean = explicitHeight !== explicitHeight;
         if(!needsExplicitHeight && this._distributeHeights)
         {
            distributedHeight = this.calculateDistributedHeight(items,explicitHeight,minHeight,maxHeight,false);
            if(this._useVirtualLayout)
            {
               calculatedTypicalItemHeight = distributedHeight;
            }
         }
         if(!this._useVirtualLayout || this._hasVariableItemDimensions || this._distributeHeights || this._horizontalAlign != "justify" || needsExplicitWidth)
         {
            this.validateItems(items,explicitWidth - this._paddingLeft - this._paddingRight,minWidth - this._paddingLeft - this._paddingRight,maxWidth - this._paddingLeft - this._paddingRight,explicitHeight - this._paddingTop - this._paddingBottom,minHeight - this._paddingTop - this._paddingBottom,maxHeight - this._paddingTop - this._paddingBottom,distributedHeight);
         }
         if(needsExplicitHeight && this._distributeHeights)
         {
            distributedHeight = this.calculateDistributedHeight(items,explicitHeight,minHeight,maxHeight,true);
         }
         var hasDistributedHeight:Boolean = distributedHeight === distributedHeight;
         if(!this._useVirtualLayout)
         {
            this.applyPercentHeights(items,explicitHeight,minHeight,maxHeight);
         }
         var hasFirstGap:Boolean = this._firstGap === this._firstGap;
         var hasLastGap:Boolean = this._lastGap === this._lastGap;
         var maxItemWidth:Number = this._useVirtualLayout ? calculatedTypicalItemWidth : 0;
         var startPositionY:Number;
         var positionY:Number = startPositionY = boundsY + this._paddingTop;
         var indexOffset:int = 0;
         var itemCount:int;
         var totalItemCount:int = itemCount = int(items.length);
         var requestedRowAvailableHeight:Number = 0;
         var maxRowAvailableHeight:Number = Infinity;
         if(this._useVirtualLayout && !this._hasVariableItemDimensions)
         {
            totalItemCount += this._beforeVirtualizedItemCount + this._afterVirtualizedItemCount;
            indexOffset = this._beforeVirtualizedItemCount;
            positionY += this._beforeVirtualizedItemCount * (calculatedTypicalItemHeight + this._gap);
            if(hasFirstGap && this._beforeVirtualizedItemCount > 0)
            {
               positionY = positionY - this._gap + this._firstGap;
            }
         }
         var secondToLastIndex:int = totalItemCount - 2;
         this._discoveredItemsCache.length = 0;
         var discoveredItemsCacheLastIndex:int = 0;
         var gap:Number = 0;
         var headerIndicesIndex:int = -1;
         var nextHeaderIndex:int = -1;
         var headerCount:int = 0;
         var stickyHeaderMaxY:Number = Infinity;
         if(this._headerIndices && this._stickyHeader)
         {
            headerCount = int(this._headerIndices.length);
            if(headerCount > 0)
            {
               headerIndicesIndex = 0;
               nextHeaderIndex = this._headerIndices[headerIndicesIndex];
            }
         }
         for(i = 0; i < itemCount; )
         {
            if(!this._useVirtualLayout)
            {
               if(this._maxRowCount > 0 && this._maxRowCount == i)
               {
                  maxRowAvailableHeight = positionY;
               }
               if(this._requestedRowCount > 0 && this._requestedRowCount == i)
               {
                  requestedRowAvailableHeight = positionY;
               }
            }
            item = items[i];
            iNormalized = i + indexOffset;
            if(nextHeaderIndex == iNormalized)
            {
               if(positionY < scrollY)
               {
                  if(++headerIndicesIndex < headerCount)
                  {
                     nextHeaderIndex = this._headerIndices[headerIndicesIndex];
                  }
               }
               else if(--headerIndicesIndex >= 0)
               {
                  nextHeaderIndex = this._headerIndices[headerIndicesIndex];
                  stickyHeaderMaxY = positionY;
               }
            }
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
               cachedHeight = Number(this._virtualCache[iNormalized]);
            }
            if(this._useVirtualLayout && !item)
            {
               if(!this._hasVariableItemDimensions || cachedHeight !== cachedHeight)
               {
                  positionY += calculatedTypicalItemHeight + gap;
               }
               else
               {
                  positionY += cachedHeight + gap;
               }
            }
            else
            {
               layoutItem = item as ILayoutDisplayObject;
               if(!(layoutItem !== null && !layoutItem.includeInLayout))
               {
                  pivotY = item.pivotY;
                  if(pivotY != 0)
                  {
                     pivotY *= item.scaleY;
                  }
                  item.y = pivotY + positionY;
                  itemWidth = item.width;
                  if(hasDistributedHeight)
                  {
                     item.height = itemHeight = distributedHeight;
                  }
                  else
                  {
                     itemHeight = item.height;
                  }
                  if(this._useVirtualLayout)
                  {
                     if(this._hasVariableItemDimensions)
                     {
                        if(itemHeight != cachedHeight)
                        {
                           this._virtualCache[iNormalized] = itemHeight;
                           if(positionY < scrollY && cachedHeight !== cachedHeight && itemHeight != calculatedTypicalItemHeight)
                           {
                              this.dispatchEventWith("scroll",false,new Point(0,itemHeight - calculatedTypicalItemHeight));
                           }
                           this.dispatchEventWith("change");
                        }
                     }
                     else if(calculatedTypicalItemHeight >= 0)
                     {
                        itemHeight = calculatedTypicalItemHeight;
                        if(item !== this._typicalItem || item.height != itemHeight)
                        {
                           item.height = itemHeight;
                        }
                     }
                  }
                  positionY += itemHeight + gap;
                  if(itemWidth > maxItemWidth)
                  {
                     maxItemWidth = itemWidth;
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
            positionY += this._afterVirtualizedItemCount * (calculatedTypicalItemHeight + this._gap);
            if(hasLastGap && this._afterVirtualizedItemCount > 0)
            {
               positionY = positionY - this._gap + this._lastGap;
            }
         }
         if(nextHeaderIndex >= 0)
         {
            header = items[nextHeaderIndex];
            this.positionStickyHeader(header,scrollY,stickyHeaderMaxY);
         }
         if(!this._useVirtualLayout && this._requestedRowCount > itemCount)
         {
            if(itemCount > 0)
            {
               requestedRowAvailableHeight = this._requestedRowCount * positionY / itemCount;
            }
            else
            {
               requestedRowAvailableHeight = 0;
            }
         }
         var discoveredItems:Vector.<DisplayObject> = this._useVirtualLayout ? this._discoveredItemsCache : items;
         var discoveredItemCount:int = int(discoveredItems.length);
         var totalWidth:Number = maxItemWidth + this._paddingLeft + this._paddingRight;
         var availableWidth:Number = explicitWidth;
         if(availableWidth !== availableWidth)
         {
            availableWidth = totalWidth;
            if(availableWidth < minWidth)
            {
               availableWidth = minWidth;
            }
            else if(availableWidth > maxWidth)
            {
               availableWidth = maxWidth;
            }
         }
         var totalHeight:Number = positionY - gap + this._paddingBottom - boundsY;
         var availableHeight:Number = explicitHeight;
         if(availableHeight !== availableHeight)
         {
            availableHeight = totalHeight;
            if(this._requestedRowCount > 0)
            {
               if(this._useVirtualLayout)
               {
                  availableHeight = this._requestedRowCount * (calculatedTypicalItemHeight + this._gap) - this._gap + this._paddingTop + this._paddingBottom;
               }
               else
               {
                  availableHeight = requestedRowAvailableHeight;
               }
            }
            else
            {
               availableHeight = totalHeight;
               if(this._maxRowCount > 0)
               {
                  if(this._useVirtualLayout)
                  {
                     maxRowAvailableHeight = this._maxRowCount * (calculatedTypicalItemHeight + this._gap) - this._gap + this._paddingTop + this._paddingBottom;
                  }
                  if(maxRowAvailableHeight < availableHeight)
                  {
                     availableHeight = maxRowAvailableHeight;
                  }
               }
            }
            if(availableHeight < minHeight)
            {
               availableHeight = minHeight;
            }
            else if(availableHeight > maxHeight)
            {
               availableHeight = maxHeight;
            }
         }
         if(totalHeight < availableHeight)
         {
            verticalAlignOffsetY = 0;
            if(this._verticalAlign == "bottom")
            {
               verticalAlignOffsetY = availableHeight - totalHeight;
            }
            else if(this._verticalAlign == "middle")
            {
               verticalAlignOffsetY = Math.round((availableHeight - totalHeight) / 2);
            }
            if(verticalAlignOffsetY != 0)
            {
               for(i = 0; i < discoveredItemCount; )
               {
                  item = discoveredItems[i];
                  if(!(item is ILayoutDisplayObject && !ILayoutDisplayObject(item).includeInLayout))
                  {
                     item.y += verticalAlignOffsetY;
                  }
                  i++;
               }
            }
         }
         var availableWidthMinusPadding:Number = availableWidth - this._paddingLeft - this._paddingRight;
         for(i = 0; i < discoveredItemCount; )
         {
            item = discoveredItems[i];
            layoutItem = item as ILayoutDisplayObject;
            if(!(layoutItem !== null && !layoutItem.includeInLayout))
            {
               pivotX = item.pivotX;
               if(pivotX != 0)
               {
                  pivotX *= item.scaleX;
               }
               if(this._horizontalAlign == "justify")
               {
                  item.x = pivotX + boundsX + this._paddingLeft;
                  item.width = availableWidthMinusPadding;
               }
               else
               {
                  if(layoutItem !== null)
                  {
                     layoutData = layoutItem.layoutData as VerticalLayoutData;
                     if(layoutData !== null)
                     {
                        percentWidth = layoutData.percentWidth;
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
                           itemWidth = percentWidth * availableWidthMinusPadding / 100;
                           if(item is IFeathersControl)
                           {
                              feathersItem = IFeathersControl(item);
                              itemMinWidth = Number(feathersItem.explicitMinWidth);
                              if(itemMinWidth > availableWidthMinusPadding)
                              {
                                 itemMinWidth = availableWidthMinusPadding;
                              }
                              if(itemWidth < itemMinWidth)
                              {
                                 itemWidth = itemMinWidth;
                              }
                              else
                              {
                                 itemMaxWidth = Number(feathersItem.explicitMaxWidth);
                                 if(itemWidth > itemMaxWidth)
                                 {
                                    itemWidth = itemMaxWidth;
                                 }
                              }
                           }
                           item.width = itemWidth;
                        }
                     }
                  }
                  horizontalAlignWidth = availableWidth;
                  if(totalWidth > horizontalAlignWidth)
                  {
                     horizontalAlignWidth = totalWidth;
                  }
                  switch(this._horizontalAlign)
                  {
                     case "right":
                        item.x = pivotX + boundsX + horizontalAlignWidth - this._paddingRight - item.width;
                        break;
                     case "center":
                        item.x = pivotX + boundsX + this._paddingLeft + Math.round((horizontalAlignWidth - this._paddingLeft - this._paddingRight - item.width) / 2);
                        break;
                     default:
                        item.x = pivotX + boundsX + this._paddingLeft;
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
         result.contentWidth = this._horizontalAlign == "justify" ? availableWidth : totalWidth;
         result.contentY = 0;
         result.contentHeight = totalHeight;
         result.viewPortWidth = availableWidth;
         result.viewPortHeight = availableHeight;
         return result;
      }
      
      public function measureViewPort(itemCount:int, viewPortBounds:ViewPortBounds = null, result:Point = null) : Point
      {
         var positionY:Number = NaN;
         var maxItemWidth:Number = NaN;
         var i:int = 0;
         var cachedHeight:Number = NaN;
         var resultWidth:Number = NaN;
         var resultHeight:Number = NaN;
         var maxRowResultHeight:Number = NaN;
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
         this.prepareTypicalItem(explicitWidth - this._paddingLeft - this._paddingRight);
         var calculatedTypicalItemWidth:Number = this._typicalItem ? this._typicalItem.width : 0;
         var calculatedTypicalItemHeight:Number = this._typicalItem ? this._typicalItem.height : 0;
         var hasFirstGap:Boolean = this._firstGap === this._firstGap;
         var hasLastGap:Boolean = this._lastGap === this._lastGap;
         if(this._distributeHeights)
         {
            positionY = (calculatedTypicalItemHeight + this._gap) * itemCount;
         }
         else
         {
            positionY = 0;
            maxItemWidth = calculatedTypicalItemWidth;
            if(!this._hasVariableItemDimensions)
            {
               positionY += (calculatedTypicalItemHeight + this._gap) * itemCount;
            }
            else
            {
               i = 0;
               while(i < itemCount)
               {
                  cachedHeight = Number(this._virtualCache[i]);
                  if(cachedHeight !== cachedHeight)
                  {
                     positionY += calculatedTypicalItemHeight + this._gap;
                  }
                  else
                  {
                     positionY += cachedHeight + this._gap;
                  }
                  i++;
               }
            }
         }
         positionY -= this._gap;
         if(hasFirstGap && itemCount > 1)
         {
            positionY = positionY - this._gap + this._firstGap;
         }
         if(hasLastGap && itemCount > 2)
         {
            positionY = positionY - this._gap + this._lastGap;
         }
         if(needsWidth)
         {
            resultWidth = maxItemWidth + this._paddingLeft + this._paddingRight;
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
            if(this._requestedRowCount > 0)
            {
               resultHeight = (calculatedTypicalItemHeight + this._gap) * this._requestedRowCount - this._gap;
            }
            else
            {
               resultHeight = positionY;
               if(this._maxRowCount > 0)
               {
                  maxRowResultHeight = (calculatedTypicalItemHeight + this._gap) * this._maxRowCount - this._gap;
                  if(maxRowResultHeight < resultHeight)
                  {
                     resultHeight = maxRowResultHeight;
                  }
               }
            }
            resultHeight += this._paddingTop + this._paddingBottom;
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
         var totalItemHeight:Number = NaN;
         var indexOffset:int = 0;
         var minimum:int = 0;
         var maximum:int = 0;
         var i:int = 0;
         var gap:Number = NaN;
         var cachedHeight:Number = NaN;
         var itemHeight:Number = NaN;
         var oldPositionY:Number = NaN;
         var addedStickyHeader:Boolean = false;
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
         this.prepareTypicalItem(width - this._paddingLeft - this._paddingRight);
         var calculatedTypicalItemWidth:Number = this._typicalItem ? this._typicalItem.width : 0;
         var calculatedTypicalItemHeight:Number = this._typicalItem ? this._typicalItem.height : 0;
         var hasFirstGap:Boolean = this._firstGap === this._firstGap;
         var hasLastGap:Boolean = this._lastGap === this._lastGap;
         var resultLastIndex:int = 0;
         var maxVisibleTypicalItemCount:int = Math.ceil(height / (calculatedTypicalItemHeight + this._gap)) + 1;
         if(!this._hasVariableItemDimensions)
         {
            totalItemHeight = itemCount * (calculatedTypicalItemHeight + this._gap) - this._gap;
            if(hasFirstGap && itemCount > 1)
            {
               totalItemHeight = totalItemHeight - this._gap + this._firstGap;
            }
            if(hasLastGap && itemCount > 2)
            {
               totalItemHeight = totalItemHeight - this._gap + this._lastGap;
            }
            indexOffset = 0;
            if(totalItemHeight < height)
            {
               if(this._verticalAlign == "bottom")
               {
                  indexOffset = Math.ceil((height - totalItemHeight) / (calculatedTypicalItemHeight + this._gap));
               }
               else if(this._verticalAlign == "middle")
               {
                  indexOffset = Math.ceil((height - totalItemHeight) / (calculatedTypicalItemHeight + this._gap) / 2);
               }
            }
            minimum = (scrollY - this._paddingTop) / (calculatedTypicalItemHeight + this._gap);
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
         var headerIndicesIndex:int = -1;
         var nextHeaderIndex:int = -1;
         var headerCount:int = 0;
         if(this._headerIndices && this._stickyHeader)
         {
            headerCount = int(this._headerIndices.length);
            if(headerCount > 0)
            {
               headerIndicesIndex = 0;
               nextHeaderIndex = this._headerIndices[headerIndicesIndex];
            }
         }
         var secondToLastIndex:int = itemCount - 2;
         var maxPositionY:Number = scrollY + height;
         var startPositionY:Number = this._paddingTop;
         var foundSticky:Boolean = false;
         var positionY:Number = startPositionY;
         for(i = 0; i < itemCount; )
         {
            if(nextHeaderIndex == i)
            {
               if(positionY < scrollY)
               {
                  if(++headerIndicesIndex < headerCount)
                  {
                     nextHeaderIndex = this._headerIndices[headerIndicesIndex];
                  }
               }
               else if(--headerIndicesIndex >= 0)
               {
                  nextHeaderIndex = this._headerIndices[headerIndicesIndex];
                  foundSticky = true;
               }
            }
            gap = this._gap;
            if(hasFirstGap && i == 0)
            {
               gap = this._firstGap;
            }
            else if(hasLastGap && i > 0 && i == secondToLastIndex)
            {
               gap = this._lastGap;
            }
            cachedHeight = Number(this._virtualCache[i]);
            if(cachedHeight !== cachedHeight)
            {
               itemHeight = calculatedTypicalItemHeight;
            }
            else
            {
               itemHeight = cachedHeight;
            }
            oldPositionY = positionY;
            positionY += itemHeight + gap;
            if(positionY > scrollY && oldPositionY < maxPositionY)
            {
               result[resultLastIndex] = i;
               resultLastIndex++;
            }
            if(positionY >= maxPositionY)
            {
               if(!foundSticky)
               {
                  if(--headerIndicesIndex >= 0)
                  {
                     nextHeaderIndex = this._headerIndices[headerIndicesIndex];
                  }
               }
               break;
            }
            i++;
         }
         if(nextHeaderIndex >= 0 && result.indexOf(nextHeaderIndex) < 0)
         {
            addedStickyHeader = false;
            for(i = 0; i < resultLastIndex; )
            {
               if(nextHeaderIndex <= result[i])
               {
                  result.insertAt(i,nextHeaderIndex);
                  addedStickyHeader = true;
                  break;
               }
               i++;
            }
            if(!addedStickyHeader)
            {
               result[resultLastIndex] = nextHeaderIndex;
            }
            resultLastIndex++;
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
               if(i != nextHeaderIndex)
               {
                  result.insertAt(0,i);
               }
               i--;
            }
         }
         resultLength = int(result.length);
         visibleItemCountDifference = maxVisibleTypicalItemCount - resultLength;
         resultLastIndex = resultLength;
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
               if(i != nextHeaderIndex)
               {
                  result[resultLastIndex] = i;
                  resultLastIndex++;
               }
               i++;
            }
         }
         return result;
      }
      
      public function getNearestScrollPositionForIndex(index:int, scrollX:Number, scrollY:Number, items:Vector.<DisplayObject>, x:Number, y:Number, width:Number, height:Number, result:Point = null) : Point
      {
         var itemHeight:Number = NaN;
         var topDifference:Number = NaN;
         var bottomDifference:Number = NaN;
         var point:Point = Pool.getPoint();
         this.calculateScrollRangeOfIndex(index,items,x,y,width,height,point);
         var minScrollY:Number = point.x;
         var maxScrollY:Number = point.y;
         var scrollRange:Number = maxScrollY - minScrollY;
         Pool.putPoint(point);
         if(this._useVirtualLayout)
         {
            if(this._hasVariableItemDimensions)
            {
               itemHeight = Number(this._virtualCache[index]);
               if(itemHeight !== itemHeight)
               {
                  itemHeight = this._typicalItem.height;
               }
            }
            else
            {
               itemHeight = this._typicalItem.height;
            }
         }
         else
         {
            itemHeight = items[index].height;
         }
         if(!result)
         {
            result = new Point();
         }
         result.x = 0;
         var bottomPosition:Number = maxScrollY - (scrollRange - itemHeight);
         if(scrollY >= bottomPosition && scrollY <= maxScrollY)
         {
            result.y = scrollY;
         }
         else
         {
            topDifference = Math.abs(maxScrollY - scrollY);
            bottomDifference = Math.abs(bottomPosition - scrollY);
            if(bottomDifference < topDifference)
            {
               result.y = bottomPosition;
            }
            else
            {
               result.y = maxScrollY;
            }
         }
         return result;
      }
      
      public function calculateNavigationDestination(items:Vector.<DisplayObject>, index:int, keyCode:uint, bounds:LayoutBoundsResult) : int
      {
         var calculatedTypicalItemHeight:Number = NaN;
         var indexOffset:int = 0;
         var yPosition:Number = NaN;
         var i:int = 0;
         var iNormalized:int = 0;
         var cachedHeight:Number = NaN;
         var item:DisplayObject = null;
         var itemArrayCount:int = int(items.length);
         var itemCount:int = itemArrayCount + this._beforeVirtualizedItemCount + this._afterVirtualizedItemCount;
         if(this._useVirtualLayout)
         {
            this.prepareTypicalItem(bounds.viewPortWidth - this._paddingLeft - this._paddingRight);
            calculatedTypicalItemHeight = this._typicalItem ? this._typicalItem.height : 0;
         }
         var backwards:Boolean = false;
         var result:* = index;
         if(keyCode == 36)
         {
            backwards = true;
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
            backwards = true;
            indexOffset = 0;
            if(this._useVirtualLayout && this._hasVariableItemDimensions)
            {
               indexOffset = -this._beforeVirtualizedItemCount;
            }
            yPosition = 0;
            for(i = index; i >= 0; )
            {
               iNormalized = i + indexOffset;
               if(this._useVirtualLayout && this._hasVariableItemDimensions)
               {
                  cachedHeight = Number(this._virtualCache[i]);
               }
               if(iNormalized < 0 || iNormalized >= itemArrayCount)
               {
                  if(cachedHeight === cachedHeight)
                  {
                     yPosition += cachedHeight;
                  }
                  else
                  {
                     yPosition += calculatedTypicalItemHeight;
                  }
               }
               else
               {
                  item = items[iNormalized];
                  if(item === null)
                  {
                     if(cachedHeight === cachedHeight)
                     {
                        yPosition += cachedHeight;
                     }
                     else
                     {
                        yPosition += calculatedTypicalItemHeight;
                     }
                  }
                  else
                  {
                     yPosition += item.height;
                  }
               }
               if(yPosition > bounds.viewPortHeight)
               {
                  break;
               }
               yPosition += this._gap;
               result = i;
               i--;
            }
         }
         else if(keyCode == 34)
         {
            yPosition = 0;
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
                  cachedHeight = Number(this._virtualCache[i]);
               }
               if(iNormalized < 0 || iNormalized >= itemArrayCount)
               {
                  if(cachedHeight === cachedHeight)
                  {
                     yPosition += cachedHeight;
                  }
                  else
                  {
                     yPosition += calculatedTypicalItemHeight;
                  }
               }
               else
               {
                  item = items[iNormalized];
                  if(item === null)
                  {
                     if(cachedHeight === cachedHeight)
                     {
                        yPosition += cachedHeight;
                     }
                     else
                     {
                        yPosition += calculatedTypicalItemHeight;
                     }
                  }
                  else
                  {
                     yPosition += item.height;
                  }
               }
               if(yPosition > bounds.viewPortHeight)
               {
                  break;
               }
               yPosition += this._gap;
               result = i;
               i++;
            }
         }
         else if(keyCode == 38)
         {
            backwards = true;
            result--;
         }
         else if(keyCode == 40)
         {
            result++;
         }
         if(result < 0)
         {
            result = 0;
         }
         if(result >= itemCount)
         {
            result = int(itemCount - 1);
         }
         while(this._headerIndices !== null && this._headerIndices.indexOf(result) != -1)
         {
            if(backwards)
            {
               if(result == 0)
               {
                  backwards = false;
                  result++;
               }
               else
               {
                  result--;
               }
            }
            else
            {
               result++;
            }
         }
         return result;
      }
      
      public function getScrollPositionForIndex(index:int, items:Vector.<DisplayObject>, x:Number, y:Number, width:Number, height:Number, result:Point = null) : Point
      {
         var itemHeight:Number = NaN;
         var point:Point = Pool.getPoint();
         this.calculateScrollRangeOfIndex(index,items,x,y,width,height,point);
         var minScrollY:Number = point.x;
         var maxScrollY:Number = point.y;
         var scrollRange:Number = maxScrollY - minScrollY;
         Pool.putPoint(point);
         if(this._useVirtualLayout)
         {
            if(this._hasVariableItemDimensions)
            {
               itemHeight = Number(this._virtualCache[index]);
               if(itemHeight !== itemHeight)
               {
                  itemHeight = this._typicalItem.height;
               }
            }
            else
            {
               itemHeight = this._typicalItem.height;
            }
         }
         else
         {
            itemHeight = items[index].height;
         }
         if(!result)
         {
            result = new Point();
         }
         result.x = 0;
         var verticalAlign:String = this._scrollPositionVerticalAlign;
         if(this._headerIndices !== null && this._headerIndices.indexOf(index) != -1)
         {
            verticalAlign = this._headerScrollPositionVerticalAlign;
         }
         if(verticalAlign === "middle")
         {
            maxScrollY -= Math.round((scrollRange - itemHeight) / 2);
         }
         else if(verticalAlign === "bottom")
         {
            maxScrollY -= scrollRange - itemHeight;
         }
         result.y = maxScrollY;
         return result;
      }
      
      protected function validateItems(items:Vector.<DisplayObject>, explicitWidth:Number, minWidth:Number, maxWidth:Number, explicitHeight:Number, minHeight:Number, maxHeight:Number, distributedHeight:Number) : void
      {
         var i:int = 0;
         var item:DisplayObject = null;
         var feathersItem:IFeathersControl = null;
         var layoutItem:ILayoutDisplayObject = null;
         var layoutData:VerticalLayoutData = null;
         var percentWidth:Number = NaN;
         var percentHeight:Number = NaN;
         var itemWidth:Number = NaN;
         var measureItem:IMeasureDisplayObject = null;
         var itemExplicitMinWidth:Number = NaN;
         var itemHeight:Number = NaN;
         var itemExplicitMinHeight:Number = NaN;
         var needsHeight:Boolean = explicitHeight !== explicitHeight;
         var containerHeight:Number = explicitHeight;
         if(needsHeight)
         {
            containerHeight = minHeight;
         }
         var isJustified:Boolean = this._horizontalAlign == "justify";
         var itemCount:int = int(items.length);
         for(i = 0; i < itemCount; )
         {
            item = items[i];
            if(!(!item || item is ILayoutDisplayObject && !ILayoutDisplayObject(item).includeInLayout))
            {
               if(isJustified)
               {
                  item.width = explicitWidth;
                  if(item is IFeathersControl)
                  {
                     feathersItem = IFeathersControl(item);
                     feathersItem.minWidth = minWidth;
                     feathersItem.maxWidth = maxWidth;
                  }
               }
               else if(item is ILayoutDisplayObject)
               {
                  layoutItem = ILayoutDisplayObject(item);
                  layoutData = layoutItem.layoutData as VerticalLayoutData;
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
                        itemWidth = explicitWidth * percentWidth / 100;
                        measureItem = IMeasureDisplayObject(item);
                        itemExplicitMinWidth = measureItem.explicitMinWidth;
                        if(measureItem.explicitMinWidth === measureItem.explicitMinWidth && itemWidth < itemExplicitMinWidth)
                        {
                           itemWidth = itemExplicitMinWidth;
                        }
                        if(itemWidth > maxWidth)
                        {
                           itemWidth = maxWidth;
                        }
                        item.width = itemWidth;
                        if(measureItem.explicitWidth !== measureItem.explicitWidth && measureItem.maxWidth > maxWidth)
                        {
                           measureItem.maxWidth = maxWidth;
                        }
                     }
                     if(percentHeight === percentHeight)
                     {
                        itemHeight = containerHeight * percentHeight / 100;
                        measureItem = IMeasureDisplayObject(item);
                        itemExplicitMinHeight = measureItem.explicitMinHeight;
                        if(measureItem.explicitMinHeight === measureItem.explicitMinHeight && itemHeight < itemExplicitMinHeight)
                        {
                           itemHeight = itemExplicitMinHeight;
                        }
                        measureItem.maxHeight = itemHeight;
                        item.height = NaN;
                     }
                  }
               }
               if(this._distributeHeights)
               {
                  item.height = distributedHeight;
               }
               if(item is IValidating)
               {
                  IValidating(item).validate();
               }
            }
            i++;
         }
      }
      
      protected function prepareTypicalItem(justifyWidth:Number) : void
      {
         var layoutItem:ILayoutDisplayObject = null;
         var layoutData:VerticalLayoutData = null;
         var percentWidth:Number = NaN;
         if(!this._typicalItem)
         {
            return;
         }
         var hasSetWidth:Boolean = false;
         if(this._horizontalAlign == "justify" && justifyWidth === justifyWidth)
         {
            hasSetWidth = true;
            this._typicalItem.width = justifyWidth;
         }
         else if(this._typicalItem is ILayoutDisplayObject)
         {
            layoutItem = ILayoutDisplayObject(this._typicalItem);
            layoutData = layoutItem.layoutData as VerticalLayoutData;
            if(layoutData !== null)
            {
               percentWidth = layoutData.percentWidth;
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
                  hasSetWidth = true;
                  this._typicalItem.width = justifyWidth * percentWidth / 100;
               }
            }
         }
         if(!hasSetWidth && this._resetTypicalItemDimensionsOnMeasure)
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
      
      protected function calculateDistributedHeight(items:Vector.<DisplayObject>, explicitHeight:Number, minHeight:Number, maxHeight:Number, measureItems:Boolean) : Number
      {
         var i:int = 0;
         var item:DisplayObject = null;
         var itemHeight:Number = NaN;
         var needsRecalculation:Boolean = false;
         var needsHeight:Boolean = explicitHeight !== explicitHeight;
         var includedItemCount:int = 0;
         var maxItemHeight:Number = 0;
         var itemCount:int = int(items.length);
         for(i = 0; i < itemCount; )
         {
            item = items[i];
            if(!(item is ILayoutDisplayObject && !ILayoutDisplayObject(item).includeInLayout))
            {
               includedItemCount++;
               itemHeight = item.height;
               if(itemHeight > maxItemHeight)
               {
                  maxItemHeight = itemHeight;
               }
            }
            i++;
         }
         if(measureItems && needsHeight)
         {
            explicitHeight = maxItemHeight * includedItemCount + this._paddingTop + this._paddingBottom + this._gap * (includedItemCount - 1);
            needsRecalculation = false;
            if(explicitHeight > maxHeight)
            {
               explicitHeight = maxHeight;
               needsRecalculation = true;
            }
            else if(explicitHeight < minHeight)
            {
               explicitHeight = minHeight;
               needsRecalculation = true;
            }
            if(!needsRecalculation)
            {
               return maxItemHeight;
            }
         }
         var availableSpace:Number = explicitHeight;
         if(needsHeight && maxHeight < Infinity)
         {
            availableSpace = maxHeight;
         }
         availableSpace = availableSpace - this._paddingTop - this._paddingBottom - this._gap * (includedItemCount - 1);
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
      
      protected function applyPercentHeights(items:Vector.<DisplayObject>, explicitHeight:Number, minHeight:Number, maxHeight:Number) : void
      {
         var i:int = 0;
         var item:DisplayObject = null;
         var layoutItem:ILayoutDisplayObject = null;
         var layoutData:VerticalLayoutData = null;
         var percentHeight:Number = NaN;
         var feathersItem:IFeathersControl = null;
         var needsAnotherPass:Boolean = false;
         var percentToPixels:Number = NaN;
         var itemHeight:Number = NaN;
         var itemMinHeight:Number = NaN;
         var remainingHeight:Number = explicitHeight;
         this._discoveredItemsCache.length = 0;
         var totalExplicitHeight:Number = 0;
         var totalMinHeight:Number = 0;
         var totalPercentHeight:Number = 0;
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
               layoutData = layoutItem.layoutData as VerticalLayoutData;
               if(layoutData)
               {
                  percentHeight = layoutData.percentHeight;
                  if(percentHeight === percentHeight)
                  {
                     if(percentHeight < 0)
                     {
                        percentHeight = 0;
                     }
                     if(layoutItem is IFeathersControl)
                     {
                        feathersItem = IFeathersControl(layoutItem);
                        totalMinHeight += feathersItem.minHeight;
                     }
                     totalPercentHeight += percentHeight;
                     totalExplicitHeight += this._gap;
                     this._discoveredItemsCache[pushIndex] = item;
                     pushIndex++;
                     continue;
                  }
               }
            }
            totalExplicitHeight += item.height + this._gap;
         }
         totalExplicitHeight -= this._gap;
         if(this._firstGap === this._firstGap && itemCount > 1)
         {
            totalExplicitHeight += this._firstGap - this._gap;
         }
         else if(this._lastGap === this._lastGap && itemCount > 2)
         {
            totalExplicitHeight += this._lastGap - this._gap;
         }
         totalExplicitHeight += this._paddingTop + this._paddingBottom;
         if(totalPercentHeight < 100)
         {
            totalPercentHeight = 100;
         }
         if(remainingHeight !== remainingHeight)
         {
            remainingHeight = totalExplicitHeight + totalMinHeight;
            if(remainingHeight < minHeight)
            {
               remainingHeight = minHeight;
            }
            else if(remainingHeight > maxHeight)
            {
               remainingHeight = maxHeight;
            }
         }
         remainingHeight -= totalExplicitHeight;
         if(remainingHeight < 0)
         {
            remainingHeight = 0;
         }
         do
         {
            needsAnotherPass = false;
            percentToPixels = remainingHeight / totalPercentHeight;
            for(i = 0; i < pushIndex; )
            {
               layoutItem = ILayoutDisplayObject(this._discoveredItemsCache[i]);
               if(layoutItem)
               {
                  layoutData = VerticalLayoutData(layoutItem.layoutData);
                  percentHeight = layoutData.percentHeight;
                  if(percentHeight < 0)
                  {
                     percentHeight = 0;
                  }
                  itemHeight = percentToPixels * percentHeight;
                  if(layoutItem is IFeathersControl)
                  {
                     feathersItem = IFeathersControl(layoutItem);
                     itemMinHeight = Number(feathersItem.explicitMinHeight);
                     if(itemMinHeight > remainingHeight)
                     {
                        itemMinHeight = remainingHeight;
                     }
                     if(itemHeight < itemMinHeight)
                     {
                        itemHeight = itemMinHeight;
                        remainingHeight -= itemHeight;
                        totalPercentHeight -= percentHeight;
                        this._discoveredItemsCache[i] = null;
                        needsAnotherPass = true;
                     }
                  }
                  layoutItem.height = itemHeight;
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
      
      protected function calculateScrollRangeOfIndex(index:int, items:Vector.<DisplayObject>, x:Number, y:Number, width:Number, height:Number, result:Point) : void
      {
         var calculatedTypicalItemWidth:Number = NaN;
         var calculatedTypicalItemHeight:Number = NaN;
         var i:int = 0;
         var item:DisplayObject = null;
         var iNormalized:int = 0;
         var cachedHeight:Number = NaN;
         var itemHeight:Number = NaN;
         if(this._useVirtualLayout)
         {
            this.prepareTypicalItem(width - this._paddingLeft - this._paddingRight);
            calculatedTypicalItemWidth = this._typicalItem ? this._typicalItem.width : 0;
            calculatedTypicalItemHeight = this._typicalItem ? this._typicalItem.height : 0;
         }
         var headerIndicesIndex:int = -1;
         var nextHeaderIndex:int = -1;
         var headerCount:int = 0;
         var lastHeaderHeight:Number = 0;
         if(this._headerIndices && this._stickyHeader)
         {
            headerCount = int(this._headerIndices.length);
            if(headerCount > 0)
            {
               headerIndicesIndex = 0;
               nextHeaderIndex = this._headerIndices[headerIndicesIndex];
            }
         }
         var hasFirstGap:Boolean = this._firstGap === this._firstGap;
         var hasLastGap:Boolean = this._lastGap === this._lastGap;
         var positionY:Number = y + this._paddingTop;
         var lastHeight:Number = 0;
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
               lastHeight = calculatedTypicalItemHeight;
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
               positionY += endIndexOffset * (calculatedTypicalItemHeight + this._gap);
            }
            positionY += startIndexOffset * (calculatedTypicalItemHeight + this._gap);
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
               cachedHeight = Number(this._virtualCache[iNormalized]);
            }
            if(this._useVirtualLayout && !item)
            {
               if(!this._hasVariableItemDimensions || cachedHeight !== cachedHeight)
               {
                  lastHeight = calculatedTypicalItemHeight;
               }
               else
               {
                  lastHeight = cachedHeight;
               }
            }
            else
            {
               itemHeight = item.height;
               if(this._useVirtualLayout)
               {
                  if(this._hasVariableItemDimensions)
                  {
                     if(itemHeight != cachedHeight)
                     {
                        this._virtualCache[iNormalized] = itemHeight;
                        this.dispatchEventWith("change");
                     }
                  }
                  else if(calculatedTypicalItemHeight >= 0)
                  {
                     item.height = itemHeight = calculatedTypicalItemHeight;
                  }
               }
               lastHeight = itemHeight;
            }
            positionY += lastHeight + gap;
            if(nextHeaderIndex == iNormalized)
            {
               lastHeaderHeight = lastHeight;
               if(++headerIndicesIndex < headerCount)
               {
                  nextHeaderIndex = this._headerIndices[headerIndicesIndex];
               }
            }
            i++;
         }
         positionY -= lastHeight + gap;
         result.x = positionY - height;
         if(this._stickyHeader && this._headerIndices !== null && this._headerIndices.indexOf(index) == -1)
         {
            positionY -= lastHeaderHeight;
         }
         result.y = positionY;
      }
      
      protected function positionStickyHeader(header:DisplayObject, scrollY:Number, maxY:Number) : void
      {
         if(!header || header.y >= scrollY)
         {
            return;
         }
         if(header is IValidating)
         {
            IValidating(header).validate();
         }
         maxY -= header.height;
         if(maxY > scrollY)
         {
            maxY = scrollY;
         }
         header.y = maxY;
         var headerParent:DisplayObjectContainer = header.parent;
         if(headerParent)
         {
            headerParent.setChildIndex(header,headerParent.numChildren - 1);
         }
      }
   }
}

