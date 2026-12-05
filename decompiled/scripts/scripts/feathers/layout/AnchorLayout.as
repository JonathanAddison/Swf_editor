package feathers.layout
{
   import feathers.core.IFeathersControl;
   import feathers.core.IMeasureDisplayObject;
   import feathers.core.IValidating;
   import flash.errors.IllegalOperationError;
   import flash.geom.Point;
   import starling.display.DisplayObject;
   import starling.events.EventDispatcher;
   import starling.utils.Pool;
   
   public class AnchorLayout extends EventDispatcher implements ILayout
   {
      
      protected static const CIRCULAR_REFERENCE_ERROR:String = "It is impossible to create this layout due to a circular reference in the AnchorLayoutData.";
      
      protected var _helperVector1:Vector.<DisplayObject> = new Vector.<DisplayObject>(0);
      
      protected var _helperVector2:Vector.<DisplayObject> = new Vector.<DisplayObject>(0);
      
      public function AnchorLayout()
      {
         super();
      }
      
      public function get requiresLayoutOnScroll() : Boolean
      {
         return false;
      }
      
      public function layout(items:Vector.<DisplayObject>, viewPortBounds:ViewPortBounds = null, result:LayoutBoundsResult = null) : LayoutBoundsResult
      {
         var point:Point = null;
         var boundsX:Number = viewPortBounds ? viewPortBounds.x : 0;
         var boundsY:Number = viewPortBounds ? viewPortBounds.y : 0;
         var minWidth:Number = viewPortBounds ? viewPortBounds.minWidth : 0;
         var minHeight:Number = viewPortBounds ? viewPortBounds.minHeight : 0;
         var maxWidth:Number = viewPortBounds ? viewPortBounds.maxWidth : Infinity;
         var maxHeight:Number = viewPortBounds ? viewPortBounds.maxHeight : Infinity;
         var explicitWidth:Number = viewPortBounds ? viewPortBounds.explicitWidth : NaN;
         var explicitHeight:Number = viewPortBounds ? viewPortBounds.explicitHeight : NaN;
         var viewPortWidth:Number = explicitWidth;
         var viewPortHeight:Number = explicitHeight;
         var needsWidth:Boolean = explicitWidth !== explicitWidth;
         var needsHeight:Boolean = explicitHeight !== explicitHeight;
         if(needsWidth || needsHeight)
         {
            this.validateItems(items,explicitWidth,explicitHeight,maxWidth,maxHeight,true);
            point = Pool.getPoint();
            this.measureViewPort(items,viewPortWidth,viewPortHeight,point);
            if(needsWidth)
            {
               viewPortWidth = point.x;
               if(viewPortWidth < minWidth)
               {
                  viewPortWidth = minWidth;
               }
               else if(viewPortWidth > maxWidth)
               {
                  viewPortWidth = maxWidth;
               }
            }
            if(needsHeight)
            {
               viewPortHeight = point.y;
               if(viewPortHeight < minHeight)
               {
                  viewPortHeight = minHeight;
               }
               else if(viewPortHeight > maxHeight)
               {
                  viewPortHeight = maxHeight;
               }
            }
            Pool.putPoint(point);
         }
         else
         {
            this.validateItems(items,explicitWidth,explicitHeight,maxWidth,maxHeight,false);
         }
         this.layoutWithBounds(items,boundsX,boundsY,viewPortWidth,viewPortHeight);
         point = Pool.getPoint();
         this.measureContent(items,viewPortWidth,viewPortHeight,point);
         if(!result)
         {
            result = new LayoutBoundsResult();
         }
         result.contentWidth = point.x;
         result.contentHeight = point.y;
         result.viewPortWidth = viewPortWidth;
         result.viewPortHeight = viewPortHeight;
         Pool.putPoint(point);
         return result;
      }
      
      public function calculateNavigationDestination(items:Vector.<DisplayObject>, index:int, keyCode:uint, bounds:LayoutBoundsResult) : int
      {
         return index;
      }
      
      public function getNearestScrollPositionForIndex(index:int, scrollX:Number, scrollY:Number, items:Vector.<DisplayObject>, x:Number, y:Number, width:Number, height:Number, result:Point = null) : Point
      {
         return this.getScrollPositionForIndex(index,items,x,y,width,height,result);
      }
      
      public function getScrollPositionForIndex(index:int, items:Vector.<DisplayObject>, x:Number, y:Number, width:Number, height:Number, result:Point = null) : Point
      {
         if(!result)
         {
            result = new Point();
         }
         result.x = 0;
         result.y = 0;
         return result;
      }
      
      protected function measureViewPort(items:Vector.<DisplayObject>, viewPortWidth:Number, viewPortHeight:Number, result:Point) : Point
      {
         var oldLength:Number = NaN;
         this._helperVector1.length = 0;
         this._helperVector2.length = 0;
         result.setTo(0,0);
         var mainVector:Vector.<DisplayObject> = items;
         var otherVector:Vector.<DisplayObject> = this._helperVector1;
         this.measureVector(items,otherVector,result);
         var currentLength:Number = otherVector.length;
         while(currentLength > 0)
         {
            if(otherVector == this._helperVector1)
            {
               mainVector = this._helperVector1;
               otherVector = this._helperVector2;
            }
            else
            {
               mainVector = this._helperVector2;
               otherVector = this._helperVector1;
            }
            this.measureVector(mainVector,otherVector,result);
            oldLength = currentLength;
            currentLength = otherVector.length;
            if(oldLength == currentLength)
            {
               this._helperVector1.length = 0;
               this._helperVector2.length = 0;
               throw new IllegalOperationError("It is impossible to create this layout due to a circular reference in the AnchorLayoutData.");
            }
         }
         this._helperVector1.length = 0;
         this._helperVector2.length = 0;
         return result;
      }
      
      protected function measureVector(items:Vector.<DisplayObject>, unpositionedItems:Vector.<DisplayObject>, result:Point = null) : Point
      {
         var i:int = 0;
         var item:DisplayObject = null;
         var layoutData:AnchorLayoutData = null;
         var layoutItem:ILayoutDisplayObject = null;
         var isReadyForLayout:Boolean = false;
         if(!result)
         {
            result = new Point();
         }
         unpositionedItems.length = 0;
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
               layoutData = layoutItem.layoutData as AnchorLayoutData;
            }
            isReadyForLayout = !layoutData || this.isReadyForLayout(layoutData,i,items,unpositionedItems);
            if(!isReadyForLayout)
            {
               unpositionedItems[pushIndex] = item;
               pushIndex++;
            }
            else
            {
               this.measureItem(item,result);
            }
         }
         return result;
      }
      
      protected function measureItem(item:DisplayObject, result:Point) : void
      {
         var layoutItem:ILayoutDisplayObject = null;
         var layoutData:AnchorLayoutData = null;
         var measurement:Number = NaN;
         var maxX:Number = result.x;
         var maxY:Number = result.y;
         var isAnchored:Boolean = false;
         if(item is ILayoutDisplayObject)
         {
            layoutItem = ILayoutDisplayObject(item);
            layoutData = layoutItem.layoutData as AnchorLayoutData;
            if(layoutData)
            {
               measurement = this.measureItemHorizontally(layoutItem,layoutData);
               if(measurement > maxX)
               {
                  maxX = measurement;
               }
               measurement = this.measureItemVertically(layoutItem,layoutData);
               if(measurement > maxY)
               {
                  maxY = measurement;
               }
               isAnchored = true;
            }
         }
         if(!isAnchored)
         {
            measurement = item.x - item.pivotX + item.width;
            if(measurement > maxX)
            {
               maxX = measurement;
            }
            measurement = item.y - item.pivotY + item.height;
            if(measurement > maxY)
            {
               maxY = measurement;
            }
         }
         result.x = maxX;
         result.y = maxY;
      }
      
      protected function measureItemHorizontally(item:ILayoutDisplayObject, layoutData:AnchorLayoutData) : Number
      {
         var itemWidth:Number = Number(item.width);
         var displayItem:DisplayObject = DisplayObject(item);
         var left:Number = this.getLeftOffset(displayItem);
         var right:Number = this.getRightOffset(displayItem);
         return itemWidth + left + right;
      }
      
      protected function measureItemVertically(item:ILayoutDisplayObject, layoutData:AnchorLayoutData) : Number
      {
         var percentHeight:Number = NaN;
         var itemHeight:Number = Number(item.height);
         if(layoutData && item is IFeathersControl)
         {
            percentHeight = layoutData.percentHeight;
            this.doNothing();
            if(percentHeight === percentHeight)
            {
               itemHeight = Number(IFeathersControl(item).minHeight);
            }
         }
         var displayItem:DisplayObject = DisplayObject(item);
         var top:Number = this.getTopOffset(displayItem);
         var bottom:Number = this.getBottomOffset(displayItem);
         return itemHeight + top + bottom;
      }
      
      protected function doNothing() : void
      {
      }
      
      protected function getTopOffset(item:DisplayObject) : Number
      {
         var layoutItem:ILayoutDisplayObject = null;
         var layoutData:AnchorLayoutData = null;
         var top:Number = NaN;
         var hasTopPosition:Boolean = false;
         var bottom:Number = NaN;
         var hasBottomPosition:Boolean = false;
         var verticalCenter:Number = NaN;
         var hasVerticalCenterPosition:Boolean = false;
         var topAnchorDisplayObject:DisplayObject = null;
         var bottomAnchorDisplayObject:DisplayObject = null;
         var verticalCenterAnchorDisplayObject:DisplayObject = null;
         var verticalOffset:Number = NaN;
         if(item is ILayoutDisplayObject)
         {
            layoutItem = ILayoutDisplayObject(item);
            layoutData = layoutItem.layoutData as AnchorLayoutData;
            if(layoutData)
            {
               top = layoutData.top;
               hasTopPosition = top === top;
               bottom = layoutData.bottom;
               hasBottomPosition = bottom === bottom;
               verticalCenter = layoutData.verticalCenter;
               hasVerticalCenterPosition = verticalCenter === verticalCenter;
               if(hasTopPosition)
               {
                  topAnchorDisplayObject = layoutData.topAnchorDisplayObject;
                  if(!topAnchorDisplayObject)
                  {
                     return top;
                  }
                  top += topAnchorDisplayObject.height + this.getTopOffset(topAnchorDisplayObject);
               }
               else if(!hasBottomPosition && !hasVerticalCenterPosition)
               {
                  top = item.y;
               }
               else
               {
                  top = 0;
               }
               if(hasBottomPosition)
               {
                  bottomAnchorDisplayObject = layoutData.bottomAnchorDisplayObject;
                  if(bottomAnchorDisplayObject)
                  {
                     top = Math.max(top,-bottomAnchorDisplayObject.height - bottom + this.getTopOffset(bottomAnchorDisplayObject));
                  }
               }
               if(hasVerticalCenterPosition)
               {
                  verticalCenterAnchorDisplayObject = layoutData.verticalCenterAnchorDisplayObject;
                  if(verticalCenterAnchorDisplayObject)
                  {
                     verticalOffset = verticalCenter - Math.round((item.height - verticalCenterAnchorDisplayObject.height) / 2);
                     top = Math.max(top,verticalOffset + this.getTopOffset(verticalCenterAnchorDisplayObject));
                  }
                  else if(verticalCenter > 0)
                  {
                     return verticalCenter * 2;
                  }
               }
               return top;
            }
         }
         return item.y;
      }
      
      protected function getRightOffset(item:DisplayObject) : Number
      {
         var layoutItem:ILayoutDisplayObject = null;
         var layoutData:AnchorLayoutData = null;
         var right:Number = NaN;
         var hasRightPosition:Boolean = false;
         var rightAnchorDisplayObject:DisplayObject = null;
         var left:Number = NaN;
         var hasLeftPosition:Boolean = false;
         var leftAnchorDisplayObject:DisplayObject = null;
         var horizontalCenter:Number = NaN;
         var hasHorizontalCenterPosition:Boolean = false;
         var horizontalCenterAnchorDisplayObject:DisplayObject = null;
         var horizontalOffset:Number = NaN;
         if(item is ILayoutDisplayObject)
         {
            layoutItem = ILayoutDisplayObject(item);
            layoutData = layoutItem.layoutData as AnchorLayoutData;
            if(layoutData)
            {
               right = layoutData.right;
               hasRightPosition = right === right;
               if(hasRightPosition)
               {
                  rightAnchorDisplayObject = layoutData.rightAnchorDisplayObject;
                  if(!rightAnchorDisplayObject)
                  {
                     return right;
                  }
                  right += rightAnchorDisplayObject.width + this.getRightOffset(rightAnchorDisplayObject);
               }
               else
               {
                  right = 0;
               }
               left = layoutData.left;
               hasLeftPosition = left === left;
               if(hasLeftPosition)
               {
                  leftAnchorDisplayObject = layoutData.leftAnchorDisplayObject;
                  if(leftAnchorDisplayObject)
                  {
                     right = Math.max(right,-leftAnchorDisplayObject.width - left + this.getRightOffset(leftAnchorDisplayObject));
                  }
               }
               horizontalCenter = layoutData.horizontalCenter;
               hasHorizontalCenterPosition = horizontalCenter === horizontalCenter;
               if(hasHorizontalCenterPosition)
               {
                  horizontalCenterAnchorDisplayObject = layoutData.horizontalCenterAnchorDisplayObject;
                  if(horizontalCenterAnchorDisplayObject)
                  {
                     horizontalOffset = -horizontalCenter - Math.round((item.width - horizontalCenterAnchorDisplayObject.width) / 2);
                     right = Math.max(right,horizontalOffset + this.getRightOffset(horizontalCenterAnchorDisplayObject));
                  }
                  else if(horizontalCenter < 0)
                  {
                     return -horizontalCenter * 2;
                  }
               }
               return right;
            }
         }
         return 0;
      }
      
      protected function getBottomOffset(item:DisplayObject) : Number
      {
         var layoutItem:ILayoutDisplayObject = null;
         var layoutData:AnchorLayoutData = null;
         var bottom:Number = NaN;
         var hasBottomPosition:Boolean = false;
         var bottomAnchorDisplayObject:DisplayObject = null;
         var top:Number = NaN;
         var hasTopPosition:Boolean = false;
         var topAnchorDisplayObject:DisplayObject = null;
         var verticalCenter:Number = NaN;
         var hasVerticalCenterPosition:Boolean = false;
         var verticalCenterAnchorDisplayObject:DisplayObject = null;
         var verticalOffset:Number = NaN;
         if(item is ILayoutDisplayObject)
         {
            layoutItem = ILayoutDisplayObject(item);
            layoutData = layoutItem.layoutData as AnchorLayoutData;
            if(layoutData)
            {
               bottom = layoutData.bottom;
               hasBottomPosition = bottom === bottom;
               if(hasBottomPosition)
               {
                  bottomAnchorDisplayObject = layoutData.bottomAnchorDisplayObject;
                  if(!bottomAnchorDisplayObject)
                  {
                     return bottom;
                  }
                  bottom += bottomAnchorDisplayObject.height + this.getBottomOffset(bottomAnchorDisplayObject);
               }
               else
               {
                  bottom = 0;
               }
               top = layoutData.top;
               hasTopPosition = top === top;
               if(hasTopPosition)
               {
                  topAnchorDisplayObject = layoutData.topAnchorDisplayObject;
                  if(topAnchorDisplayObject)
                  {
                     bottom = Math.max(bottom,-topAnchorDisplayObject.height - top + this.getBottomOffset(topAnchorDisplayObject));
                  }
               }
               verticalCenter = layoutData.verticalCenter;
               hasVerticalCenterPosition = verticalCenter === verticalCenter;
               if(hasVerticalCenterPosition)
               {
                  verticalCenterAnchorDisplayObject = layoutData.verticalCenterAnchorDisplayObject;
                  if(verticalCenterAnchorDisplayObject)
                  {
                     verticalOffset = -verticalCenter - Math.round((item.height - verticalCenterAnchorDisplayObject.height) / 2);
                     bottom = Math.max(bottom,verticalOffset + this.getBottomOffset(verticalCenterAnchorDisplayObject));
                  }
                  else if(verticalCenter < 0)
                  {
                     return -verticalCenter * 2;
                  }
               }
               return bottom;
            }
         }
         return 0;
      }
      
      protected function getLeftOffset(item:DisplayObject) : Number
      {
         var layoutItem:ILayoutDisplayObject = null;
         var layoutData:AnchorLayoutData = null;
         var left:Number = NaN;
         var hasLeftPosition:Boolean = false;
         var right:Number = NaN;
         var hasRightPosition:Boolean = false;
         var horizontalCenter:Number = NaN;
         var hasHorizontalCenterPosition:Boolean = false;
         var leftAnchorDisplayObject:DisplayObject = null;
         var rightAnchorDisplayObject:DisplayObject = null;
         var horizontalCenterAnchorDisplayObject:DisplayObject = null;
         var horizontalOffset:Number = NaN;
         if(item is ILayoutDisplayObject)
         {
            layoutItem = ILayoutDisplayObject(item);
            layoutData = layoutItem.layoutData as AnchorLayoutData;
            if(layoutData)
            {
               left = layoutData.left;
               hasLeftPosition = left === left;
               right = layoutData.right;
               hasRightPosition = right === right;
               horizontalCenter = layoutData.horizontalCenter;
               hasHorizontalCenterPosition = horizontalCenter === horizontalCenter;
               if(hasLeftPosition)
               {
                  leftAnchorDisplayObject = layoutData.leftAnchorDisplayObject;
                  if(!leftAnchorDisplayObject)
                  {
                     return left;
                  }
                  left += leftAnchorDisplayObject.width + this.getLeftOffset(leftAnchorDisplayObject);
               }
               else if(!hasRightPosition && !hasHorizontalCenterPosition)
               {
                  left = item.x;
               }
               else
               {
                  left = 0;
               }
               if(hasRightPosition)
               {
                  rightAnchorDisplayObject = layoutData.rightAnchorDisplayObject;
                  if(rightAnchorDisplayObject)
                  {
                     left = Math.max(left,-rightAnchorDisplayObject.width - right + this.getLeftOffset(rightAnchorDisplayObject));
                  }
               }
               if(hasHorizontalCenterPosition)
               {
                  horizontalCenterAnchorDisplayObject = layoutData.horizontalCenterAnchorDisplayObject;
                  if(horizontalCenterAnchorDisplayObject)
                  {
                     horizontalOffset = horizontalCenter - Math.round((item.width - horizontalCenterAnchorDisplayObject.width) / 2);
                     left = Math.max(left,horizontalOffset + this.getLeftOffset(horizontalCenterAnchorDisplayObject));
                  }
                  else if(horizontalCenter > 0)
                  {
                     return horizontalCenter * 2;
                  }
               }
               return left;
            }
         }
         return item.x;
      }
      
      protected function layoutWithBounds(items:Vector.<DisplayObject>, x:Number, y:Number, width:Number, height:Number) : void
      {
         var oldLength:Number = NaN;
         this._helperVector1.length = 0;
         this._helperVector2.length = 0;
         var mainVector:Vector.<DisplayObject> = items;
         var otherVector:Vector.<DisplayObject> = this._helperVector1;
         this.layoutVector(items,otherVector,x,y,width,height);
         var currentLength:Number = otherVector.length;
         while(currentLength > 0)
         {
            if(otherVector == this._helperVector1)
            {
               mainVector = this._helperVector1;
               otherVector = this._helperVector2;
            }
            else
            {
               mainVector = this._helperVector2;
               otherVector = this._helperVector1;
            }
            this.layoutVector(mainVector,otherVector,x,y,width,height);
            oldLength = currentLength;
            currentLength = otherVector.length;
            if(oldLength == currentLength)
            {
               this._helperVector1.length = 0;
               this._helperVector2.length = 0;
               throw new IllegalOperationError("It is impossible to create this layout due to a circular reference in the AnchorLayoutData.");
            }
         }
         this._helperVector1.length = 0;
         this._helperVector2.length = 0;
      }
      
      protected function layoutVector(items:Vector.<DisplayObject>, unpositionedItems:Vector.<DisplayObject>, boundsX:Number, boundsY:Number, viewPortWidth:Number, viewPortHeight:Number) : void
      {
         var i:int = 0;
         var item:DisplayObject = null;
         var layoutItem:ILayoutDisplayObject = null;
         var layoutData:AnchorLayoutData = null;
         var isReadyForLayout:Boolean = false;
         unpositionedItems.length = 0;
         var itemCount:int = int(items.length);
         var pushIndex:int = 0;
         for(i = 0; i < itemCount; )
         {
            item = items[i];
            layoutItem = item as ILayoutDisplayObject;
            if(!(!layoutItem || !layoutItem.includeInLayout))
            {
               layoutData = layoutItem.layoutData as AnchorLayoutData;
               if(layoutData)
               {
                  isReadyForLayout = this.isReadyForLayout(layoutData,i,items,unpositionedItems);
                  if(!isReadyForLayout)
                  {
                     unpositionedItems[pushIndex] = item;
                     pushIndex++;
                  }
                  else
                  {
                     this.positionHorizontally(layoutItem,layoutData,boundsX,boundsY,viewPortWidth,viewPortHeight);
                     this.positionVertically(layoutItem,layoutData,boundsX,boundsY,viewPortWidth,viewPortHeight);
                  }
               }
            }
            i++;
         }
      }
      
      protected function positionHorizontally(item:ILayoutDisplayObject, layoutData:AnchorLayoutData, boundsX:Number, boundsY:Number, viewPortWidth:Number, viewPortHeight:Number) : void
      {
         var itemWidth:Number = NaN;
         var minWidth:Number = NaN;
         var maxWidth:Number = NaN;
         var leftAnchorDisplayObject:DisplayObject = null;
         var rightAnchorDisplayObject:DisplayObject = null;
         var leftRightWidth:Number = NaN;
         var horizontalCenterAnchorDisplayObject:DisplayObject = null;
         var xPositionOfCenter:Number = NaN;
         var xPositionOfRight:Number = NaN;
         var uiItem:IFeathersControl = item as IFeathersControl;
         var percentWidth:Number = layoutData.percentWidth;
         if(percentWidth === percentWidth)
         {
            if(percentWidth < 0)
            {
               percentWidth = 0;
            }
            else if(percentWidth > 100)
            {
               percentWidth = 100;
            }
            itemWidth = percentWidth * 0.01 * viewPortWidth;
            if(uiItem !== null)
            {
               minWidth = Number(uiItem.explicitMinWidth);
               maxWidth = Number(uiItem.explicitMaxWidth);
               if(itemWidth < minWidth)
               {
                  itemWidth = minWidth;
               }
               else if(itemWidth > maxWidth)
               {
                  itemWidth = maxWidth;
               }
            }
            if(itemWidth > viewPortWidth)
            {
               itemWidth = viewPortWidth;
            }
            if(uiItem.explicitMaxWidth === uiItem.explicitMaxWidth && uiItem.explicitMaxWidth < itemWidth)
            {
               itemWidth = Number(uiItem.explicitMaxWidth);
            }
            item.width = itemWidth;
         }
         var left:Number = layoutData.left;
         var hasLeftPosition:Boolean = left === left;
         if(hasLeftPosition)
         {
            leftAnchorDisplayObject = layoutData.leftAnchorDisplayObject;
            if(leftAnchorDisplayObject)
            {
               item.x = item.pivotX + leftAnchorDisplayObject.x - leftAnchorDisplayObject.pivotX + leftAnchorDisplayObject.width + left;
            }
            else
            {
               item.x = item.pivotX + boundsX + left;
            }
         }
         var horizontalCenter:Number = layoutData.horizontalCenter;
         var hasHorizontalCenterPosition:Boolean = horizontalCenter === horizontalCenter;
         var right:Number = layoutData.right;
         var hasRightPosition:Boolean = right === right;
         if(hasRightPosition)
         {
            rightAnchorDisplayObject = layoutData.rightAnchorDisplayObject;
            if(hasLeftPosition)
            {
               leftRightWidth = viewPortWidth;
               if(rightAnchorDisplayObject)
               {
                  leftRightWidth = rightAnchorDisplayObject.x - rightAnchorDisplayObject.pivotX;
               }
               if(leftAnchorDisplayObject)
               {
                  leftRightWidth -= leftAnchorDisplayObject.x - leftAnchorDisplayObject.pivotX + leftAnchorDisplayObject.width;
               }
               itemWidth = leftRightWidth - right - left;
               if(uiItem.explicitMaxWidth === uiItem.explicitMaxWidth && uiItem.explicitMaxWidth < itemWidth)
               {
                  itemWidth = Number(uiItem.explicitMaxWidth);
               }
               item.width = itemWidth;
            }
            else if(hasHorizontalCenterPosition)
            {
               horizontalCenterAnchorDisplayObject = layoutData.horizontalCenterAnchorDisplayObject;
               if(horizontalCenterAnchorDisplayObject)
               {
                  xPositionOfCenter = horizontalCenterAnchorDisplayObject.x - horizontalCenterAnchorDisplayObject.pivotX + Math.round(horizontalCenterAnchorDisplayObject.width / 2) + horizontalCenter;
               }
               else
               {
                  xPositionOfCenter = Math.round(viewPortWidth / 2) + horizontalCenter;
               }
               if(rightAnchorDisplayObject)
               {
                  xPositionOfRight = rightAnchorDisplayObject.x - rightAnchorDisplayObject.pivotX - right;
               }
               else
               {
                  xPositionOfRight = viewPortWidth - right;
               }
               itemWidth = 2 * (xPositionOfRight - xPositionOfCenter);
               if(uiItem.explicitMaxWidth === uiItem.explicitMaxWidth && uiItem.explicitMaxWidth < itemWidth)
               {
                  itemWidth = Number(uiItem.explicitMaxWidth);
               }
               item.width = itemWidth;
               item.x = item.pivotX + viewPortWidth - right - item.width;
            }
            else if(rightAnchorDisplayObject)
            {
               item.x = item.pivotX + rightAnchorDisplayObject.x - rightAnchorDisplayObject.pivotX - item.width - right;
            }
            else
            {
               item.x = item.pivotX + boundsX + viewPortWidth - right - item.width;
            }
         }
         else if(hasHorizontalCenterPosition)
         {
            horizontalCenterAnchorDisplayObject = layoutData.horizontalCenterAnchorDisplayObject;
            if(horizontalCenterAnchorDisplayObject)
            {
               xPositionOfCenter = horizontalCenterAnchorDisplayObject.x - horizontalCenterAnchorDisplayObject.pivotX + Math.round(horizontalCenterAnchorDisplayObject.width / 2) + horizontalCenter;
            }
            else
            {
               xPositionOfCenter = Math.round(viewPortWidth / 2) + horizontalCenter;
            }
            if(hasLeftPosition)
            {
               itemWidth = 2 * (xPositionOfCenter - item.x + item.pivotX);
               if(uiItem.explicitMaxWidth === uiItem.explicitMaxWidth && uiItem.explicitMaxWidth < itemWidth)
               {
                  itemWidth = Number(uiItem.explicitMaxWidth);
               }
               item.width = itemWidth;
            }
            else
            {
               item.x = item.pivotX + xPositionOfCenter - Math.round(item.width / 2);
            }
         }
      }
      
      protected function positionVertically(item:ILayoutDisplayObject, layoutData:AnchorLayoutData, boundsX:Number, boundsY:Number, viewPortWidth:Number, viewPortHeight:Number) : void
      {
         var itemHeight:Number = NaN;
         var minHeight:Number = NaN;
         var maxHeight:Number = NaN;
         var topAnchorDisplayObject:DisplayObject = null;
         var bottomAnchorDisplayObject:DisplayObject = null;
         var topBottomHeight:Number = NaN;
         var verticalCenterAnchorDisplayObject:DisplayObject = null;
         var yPositionOfCenter:Number = NaN;
         var yPositionOfBottom:Number = NaN;
         var uiItem:IFeathersControl = item as IFeathersControl;
         var percentHeight:Number = layoutData.percentHeight;
         if(percentHeight === percentHeight)
         {
            if(percentHeight < 0)
            {
               percentHeight = 0;
            }
            else if(percentHeight > 100)
            {
               percentHeight = 100;
            }
            itemHeight = percentHeight * 0.01 * viewPortHeight;
            if(uiItem !== null)
            {
               minHeight = Number(uiItem.explicitMinHeight);
               maxHeight = Number(uiItem.explicitMaxHeight);
               if(itemHeight < minHeight)
               {
                  itemHeight = minHeight;
               }
               else if(itemHeight > maxHeight)
               {
                  itemHeight = maxHeight;
               }
            }
            if(itemHeight > viewPortHeight)
            {
               itemHeight = viewPortHeight;
            }
            if(uiItem.explicitMaxHeight === uiItem.explicitMaxHeight && uiItem.explicitMaxHeight < itemHeight)
            {
               itemHeight = Number(uiItem.explicitMaxHeight);
            }
            item.height = itemHeight;
         }
         var top:Number = layoutData.top;
         var hasTopPosition:Boolean = top === top;
         if(hasTopPosition)
         {
            topAnchorDisplayObject = layoutData.topAnchorDisplayObject;
            if(topAnchorDisplayObject)
            {
               item.y = item.pivotY + topAnchorDisplayObject.y - topAnchorDisplayObject.pivotY + topAnchorDisplayObject.height + top;
            }
            else
            {
               item.y = item.pivotY + boundsY + top;
            }
         }
         var verticalCenter:Number = layoutData.verticalCenter;
         var hasVerticalCenterPosition:Boolean = verticalCenter === verticalCenter;
         var bottom:Number = layoutData.bottom;
         var hasBottomPosition:Boolean = bottom === bottom;
         if(hasBottomPosition)
         {
            bottomAnchorDisplayObject = layoutData.bottomAnchorDisplayObject;
            if(hasTopPosition)
            {
               topBottomHeight = viewPortHeight;
               if(bottomAnchorDisplayObject)
               {
                  topBottomHeight = bottomAnchorDisplayObject.y - bottomAnchorDisplayObject.pivotY;
               }
               if(topAnchorDisplayObject)
               {
                  topBottomHeight -= topAnchorDisplayObject.y - topAnchorDisplayObject.pivotY + topAnchorDisplayObject.height;
               }
               itemHeight = topBottomHeight - bottom - top;
               if(uiItem.explicitMaxHeight === uiItem.explicitMaxHeight && uiItem.explicitMaxHeight < itemHeight)
               {
                  itemHeight = Number(uiItem.explicitMaxHeight);
               }
               item.height = itemHeight;
            }
            else if(hasVerticalCenterPosition)
            {
               verticalCenterAnchorDisplayObject = layoutData.verticalCenterAnchorDisplayObject;
               if(verticalCenterAnchorDisplayObject)
               {
                  yPositionOfCenter = verticalCenterAnchorDisplayObject.y - verticalCenterAnchorDisplayObject.pivotY + Math.round(verticalCenterAnchorDisplayObject.height / 2) + verticalCenter;
               }
               else
               {
                  yPositionOfCenter = Math.round(viewPortHeight / 2) + verticalCenter;
               }
               if(bottomAnchorDisplayObject)
               {
                  yPositionOfBottom = bottomAnchorDisplayObject.y - bottomAnchorDisplayObject.pivotY - bottom;
               }
               else
               {
                  yPositionOfBottom = viewPortHeight - bottom;
               }
               itemHeight = 2 * (yPositionOfBottom - yPositionOfCenter);
               if(uiItem.explicitMaxHeight === uiItem.explicitMaxHeight && uiItem.explicitMaxHeight < itemHeight)
               {
                  itemHeight = Number(uiItem.explicitMaxHeight);
               }
               item.height = itemHeight;
               item.y = item.pivotY + viewPortHeight - bottom - item.height;
            }
            else if(bottomAnchorDisplayObject)
            {
               item.y = item.pivotY + bottomAnchorDisplayObject.y - bottomAnchorDisplayObject.pivotY - item.height - bottom;
            }
            else
            {
               item.y = item.pivotY + boundsY + viewPortHeight - bottom - item.height;
            }
         }
         else if(hasVerticalCenterPosition)
         {
            verticalCenterAnchorDisplayObject = layoutData.verticalCenterAnchorDisplayObject;
            if(verticalCenterAnchorDisplayObject)
            {
               yPositionOfCenter = verticalCenterAnchorDisplayObject.y - verticalCenterAnchorDisplayObject.pivotY + Math.round(verticalCenterAnchorDisplayObject.height / 2) + verticalCenter;
            }
            else
            {
               yPositionOfCenter = Math.round(viewPortHeight / 2) + verticalCenter;
            }
            if(hasTopPosition)
            {
               itemHeight = 2 * (yPositionOfCenter - item.y + item.pivotY);
               if(uiItem.explicitMaxHeight === uiItem.explicitMaxHeight && uiItem.explicitMaxHeight < itemHeight)
               {
                  itemHeight = Number(uiItem.explicitMaxHeight);
               }
               item.height = itemHeight;
            }
            else
            {
               item.y = item.pivotY + yPositionOfCenter - Math.round(item.height / 2);
            }
         }
      }
      
      protected function measureContent(items:Vector.<DisplayObject>, viewPortWidth:Number, viewPortHeight:Number, result:Point = null) : Point
      {
         var i:int = 0;
         var item:DisplayObject = null;
         var itemMaxX:Number = NaN;
         var itemMaxY:Number = NaN;
         var maxX:Number = viewPortWidth;
         var maxY:Number = viewPortHeight;
         var itemCount:int = int(items.length);
         for(i = 0; i < itemCount; )
         {
            item = items[i];
            itemMaxX = item.x - item.pivotX + item.width;
            itemMaxY = item.y - item.pivotY + item.height;
            if(itemMaxX === itemMaxX && itemMaxX > maxX)
            {
               maxX = itemMaxX;
            }
            if(itemMaxY === itemMaxY && itemMaxY > maxY)
            {
               maxY = itemMaxY;
            }
            i++;
         }
         result.x = maxX;
         result.y = maxY;
         return result;
      }
      
      protected function isReadyForLayout(layoutData:AnchorLayoutData, index:int, items:Vector.<DisplayObject>, unpositionedItems:Vector.<DisplayObject>) : Boolean
      {
         var nextIndex:int = index + 1;
         var leftAnchorDisplayObject:DisplayObject = layoutData.leftAnchorDisplayObject;
         if(leftAnchorDisplayObject && (items.indexOf(leftAnchorDisplayObject,nextIndex) >= nextIndex || unpositionedItems.indexOf(leftAnchorDisplayObject) >= 0))
         {
            return false;
         }
         var rightAnchorDisplayObject:DisplayObject = layoutData.rightAnchorDisplayObject;
         if(rightAnchorDisplayObject && (items.indexOf(rightAnchorDisplayObject,nextIndex) >= nextIndex || unpositionedItems.indexOf(rightAnchorDisplayObject) >= 0))
         {
            return false;
         }
         var topAnchorDisplayObject:DisplayObject = layoutData.topAnchorDisplayObject;
         if(topAnchorDisplayObject && (items.indexOf(topAnchorDisplayObject,nextIndex) >= nextIndex || unpositionedItems.indexOf(topAnchorDisplayObject) >= 0))
         {
            return false;
         }
         var bottomAnchorDisplayObject:DisplayObject = layoutData.bottomAnchorDisplayObject;
         if(bottomAnchorDisplayObject && (items.indexOf(bottomAnchorDisplayObject,nextIndex) >= nextIndex || unpositionedItems.indexOf(bottomAnchorDisplayObject) >= 0))
         {
            return false;
         }
         var horizontalCenterAnchorDisplayObject:DisplayObject = layoutData.horizontalCenterAnchorDisplayObject;
         if(horizontalCenterAnchorDisplayObject && (items.indexOf(horizontalCenterAnchorDisplayObject,nextIndex) >= nextIndex || unpositionedItems.indexOf(horizontalCenterAnchorDisplayObject) >= 0))
         {
            return false;
         }
         var verticalCenterAnchorDisplayObject:DisplayObject = layoutData.verticalCenterAnchorDisplayObject;
         if(verticalCenterAnchorDisplayObject && (items.indexOf(verticalCenterAnchorDisplayObject,nextIndex) >= nextIndex || unpositionedItems.indexOf(verticalCenterAnchorDisplayObject) >= 0))
         {
            return false;
         }
         return true;
      }
      
      protected function isReferenced(item:DisplayObject, items:Vector.<DisplayObject>) : Boolean
      {
         var i:int = 0;
         var otherItem:ILayoutDisplayObject = null;
         var layoutData:AnchorLayoutData = null;
         var itemCount:int = int(items.length);
         for(i = 0; i < itemCount; )
         {
            otherItem = items[i] as ILayoutDisplayObject;
            if(!(!otherItem || otherItem == item))
            {
               layoutData = otherItem.layoutData as AnchorLayoutData;
               if(layoutData)
               {
                  if(layoutData.leftAnchorDisplayObject == item || layoutData.horizontalCenterAnchorDisplayObject == item || layoutData.rightAnchorDisplayObject == item || layoutData.topAnchorDisplayObject == item || layoutData.verticalCenterAnchorDisplayObject == item || layoutData.bottomAnchorDisplayObject == item)
                  {
                     return true;
                  }
               }
            }
            i++;
         }
         return false;
      }
      
      protected function validateItems(items:Vector.<DisplayObject>, explicitWidth:Number, explicitHeight:Number, maxWidth:Number, maxHeight:Number, force:Boolean) : void
      {
         var i:int = 0;
         var item:DisplayObject = null;
         var layoutItem:ILayoutDisplayObject = null;
         var layoutData:AnchorLayoutData = null;
         var left:Number = NaN;
         var hasLeftPosition:Boolean = false;
         var leftAnchor:DisplayObject = null;
         var right:Number = NaN;
         var rightAnchor:DisplayObject = null;
         var hasRightPosition:Boolean = false;
         var percentWidth:Number = NaN;
         var hasPercentWidth:Boolean = false;
         var measureItem:IMeasureDisplayObject = null;
         var itemWidth:Number = NaN;
         var horizontalCenter:Number = NaN;
         var hasHorizontalCenterPosition:Boolean = false;
         var top:Number = NaN;
         var hasTopPosition:Boolean = false;
         var topAnchor:DisplayObject = null;
         var bottom:Number = NaN;
         var hasBottomPosition:Boolean = false;
         var bottomAnchor:DisplayObject = null;
         var percentHeight:Number = NaN;
         var hasPercentHeight:Boolean = false;
         var itemHeight:Number = NaN;
         var verticalCenter:Number = NaN;
         var hasVerticalCenterPosition:Boolean = false;
         var needsWidth:Boolean = explicitWidth !== explicitWidth;
         var needsHeight:Boolean = explicitHeight !== explicitHeight;
         var containerWidth:Number = explicitWidth;
         if(needsWidth && maxWidth < Infinity)
         {
            containerWidth = maxWidth;
         }
         var containerHeight:Number = explicitHeight;
         if(needsHeight && maxHeight < Infinity)
         {
            containerHeight = maxHeight;
         }
         var itemCount:int = int(items.length);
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
               layoutData = layoutItem.layoutData as AnchorLayoutData;
               if(layoutData !== null)
               {
                  left = layoutData.left;
                  hasLeftPosition = left === left;
                  leftAnchor = layoutData.leftAnchorDisplayObject;
                  right = layoutData.right;
                  rightAnchor = layoutData.rightAnchorDisplayObject;
                  hasRightPosition = right === right;
                  percentWidth = layoutData.percentWidth;
                  hasPercentWidth = percentWidth === percentWidth;
                  measureItem = IMeasureDisplayObject(item);
                  if(needsWidth)
                  {
                     if(hasLeftPosition && leftAnchor === null && hasRightPosition && rightAnchor === null)
                     {
                        measureItem.width = NaN;
                        measureItem.maxWidth = maxWidth - left - right;
                     }
                     else if(hasPercentWidth)
                     {
                        if(percentWidth < 0)
                        {
                           percentWidth = 0;
                        }
                        else if(percentWidth > 100)
                        {
                           percentWidth = 100;
                        }
                        measureItem.width = NaN;
                        measureItem.maxWidth = percentWidth * 0.01 * maxWidth;
                     }
                  }
                  else if(hasLeftPosition && leftAnchor === null && hasRightPosition && rightAnchor === null)
                  {
                     itemWidth = containerWidth - left - right;
                     if(measureItem.explicitMaxWidth === measureItem.explicitMaxWidth && measureItem.explicitMaxWidth < itemWidth)
                     {
                        itemWidth = measureItem.explicitMaxWidth;
                     }
                     item.width = itemWidth;
                  }
                  else if(hasPercentWidth)
                  {
                     if(percentWidth < 0)
                     {
                        percentWidth = 0;
                     }
                     else if(percentWidth > 100)
                     {
                        percentWidth = 100;
                     }
                     itemWidth = percentWidth * 0.01 * containerWidth;
                     if(measureItem.explicitMaxWidth === measureItem.explicitMaxWidth && measureItem.explicitMaxWidth < itemWidth)
                     {
                        itemWidth = measureItem.explicitMaxWidth;
                     }
                     item.width = itemWidth;
                  }
                  horizontalCenter = layoutData.horizontalCenter;
                  hasHorizontalCenterPosition = horizontalCenter === horizontalCenter;
                  top = layoutData.top;
                  hasTopPosition = top === top;
                  topAnchor = layoutData.topAnchorDisplayObject;
                  bottom = layoutData.bottom;
                  hasBottomPosition = bottom === bottom;
                  bottomAnchor = layoutData.bottomAnchorDisplayObject;
                  percentHeight = layoutData.percentHeight;
                  hasPercentHeight = percentHeight === percentHeight;
                  if(!needsHeight)
                  {
                     if(hasTopPosition && topAnchor === null && hasBottomPosition && bottomAnchor === null)
                     {
                        itemHeight = containerHeight - top - bottom;
                        if(measureItem.explicitMaxHeight === measureItem.explicitMaxHeight && measureItem.explicitMaxHeight < itemHeight)
                        {
                           itemHeight = measureItem.explicitMaxHeight;
                        }
                        item.height = itemHeight;
                     }
                     else if(hasPercentHeight)
                     {
                        if(percentHeight < 0)
                        {
                           percentHeight = 0;
                        }
                        else if(percentHeight > 100)
                        {
                           percentHeight = 100;
                        }
                        itemHeight = percentHeight * 0.01 * containerHeight;
                        if(measureItem.explicitMaxHeight === measureItem.explicitMaxHeight && measureItem.explicitMaxHeight < itemHeight)
                        {
                           itemHeight = measureItem.explicitMaxHeight;
                        }
                        item.height = itemHeight;
                     }
                  }
                  verticalCenter = layoutData.verticalCenter;
                  hasVerticalCenterPosition = verticalCenter === verticalCenter;
                  if(hasRightPosition && !hasLeftPosition && !hasHorizontalCenterPosition || hasHorizontalCenterPosition)
                  {
                     if(item is IValidating)
                     {
                        IValidating(item).validate();
                     }
                     continue;
                  }
                  if(hasBottomPosition && !hasTopPosition && !hasVerticalCenterPosition || hasVerticalCenterPosition)
                  {
                     if(item is IValidating)
                     {
                        IValidating(item).validate();
                     }
                     continue;
                  }
               }
            }
            if(force || this.isReferenced(item,items))
            {
               if(item is IValidating)
               {
                  IValidating(item).validate();
               }
            }
         }
      }
   }
}

