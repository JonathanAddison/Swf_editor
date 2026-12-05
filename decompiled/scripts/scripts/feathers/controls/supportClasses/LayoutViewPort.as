package feathers.controls.supportClasses
{
   import feathers.controls.LayoutGroup;
   import feathers.core.IValidating;
   import feathers.layout.ILayoutDisplayObject;
   import starling.display.DisplayObject;
   
   public class LayoutViewPort extends LayoutGroup implements IViewPort
   {
      
      private var _actualMinVisibleWidth:Number = 0;
      
      private var _explicitMinVisibleWidth:Number;
      
      private var _maxVisibleWidth:Number = Infinity;
      
      private var _actualVisibleWidth:Number = 0;
      
      private var _explicitVisibleWidth:Number;
      
      private var _actualMinVisibleHeight:Number = 0;
      
      private var _explicitMinVisibleHeight:Number;
      
      private var _maxVisibleHeight:Number = Infinity;
      
      private var _actualVisibleHeight:Number = 0;
      
      private var _explicitVisibleHeight:Number;
      
      private var _contentX:Number = 0;
      
      private var _contentY:Number = 0;
      
      private var _horizontalScrollPosition:Number = 0;
      
      private var _verticalScrollPosition:Number = 0;
      
      public function LayoutViewPort()
      {
         super();
      }
      
      public function get minVisibleWidth() : Number
      {
         if(this._explicitMinVisibleWidth !== this._explicitMinVisibleWidth)
         {
            return this._actualMinVisibleWidth;
         }
         return this._explicitMinVisibleWidth;
      }
      
      public function set minVisibleWidth(value:Number) : void
      {
         if(this._explicitMinVisibleWidth == value)
         {
            return;
         }
         var valueIsNaN:Boolean = value !== value;
         if(valueIsNaN && this._explicitMinVisibleWidth !== this._explicitMinVisibleWidth)
         {
            return;
         }
         var oldValue:Number = this._explicitMinVisibleWidth;
         this._explicitMinVisibleWidth = value;
         if(valueIsNaN)
         {
            this._actualMinVisibleWidth = 0;
            this.invalidate("size");
         }
         else
         {
            this._actualMinVisibleWidth = value;
            if(this._explicitVisibleWidth !== this._explicitVisibleWidth && (this._actualVisibleWidth < value || this._actualVisibleWidth == oldValue))
            {
               this.invalidate("size");
            }
         }
      }
      
      public function get maxVisibleWidth() : Number
      {
         return this._maxVisibleWidth;
      }
      
      public function set maxVisibleWidth(value:Number) : void
      {
         if(this._maxVisibleWidth == value)
         {
            return;
         }
         if(value !== value)
         {
            throw new ArgumentError("maxVisibleWidth cannot be NaN");
         }
         var oldValue:Number = this._maxVisibleWidth;
         this._maxVisibleWidth = value;
         if(this._explicitVisibleWidth !== this._explicitVisibleWidth && (this._actualVisibleWidth > value || this._actualVisibleWidth == oldValue))
         {
            this.invalidate("size");
         }
      }
      
      public function get visibleWidth() : Number
      {
         if(this._explicitVisibleWidth !== this._explicitVisibleWidth)
         {
            return this._actualVisibleWidth;
         }
         return this._explicitVisibleWidth;
      }
      
      public function set visibleWidth(value:Number) : void
      {
         if(this._explicitVisibleWidth == value || value !== value && this._explicitVisibleWidth !== this._explicitVisibleWidth)
         {
            return;
         }
         this._explicitVisibleWidth = value;
         if(this._actualVisibleWidth != value)
         {
            this.invalidate("size");
         }
      }
      
      public function get minVisibleHeight() : Number
      {
         if(this._explicitMinVisibleHeight !== this._explicitMinVisibleHeight)
         {
            return this._actualMinVisibleHeight;
         }
         return this._explicitMinVisibleHeight;
      }
      
      public function set minVisibleHeight(value:Number) : void
      {
         if(this._explicitMinVisibleHeight == value)
         {
            return;
         }
         var valueIsNaN:Boolean = value !== value;
         if(valueIsNaN && this._explicitMinVisibleHeight !== this._explicitMinVisibleHeight)
         {
            return;
         }
         var oldValue:Number = this._explicitMinVisibleHeight;
         this._explicitMinVisibleHeight = value;
         if(valueIsNaN)
         {
            this._actualMinVisibleHeight = 0;
            this.invalidate("size");
         }
         else
         {
            this._actualMinVisibleHeight = value;
            if(this._explicitVisibleHeight !== this._explicitVisibleHeight && (this._actualVisibleHeight < value || this._actualVisibleHeight == oldValue))
            {
               this.invalidate("size");
            }
         }
      }
      
      public function get maxVisibleHeight() : Number
      {
         return this._maxVisibleHeight;
      }
      
      public function set maxVisibleHeight(value:Number) : void
      {
         if(this._maxVisibleHeight == value)
         {
            return;
         }
         if(value !== value)
         {
            throw new ArgumentError("maxVisibleHeight cannot be NaN");
         }
         var oldValue:Number = this._maxVisibleHeight;
         this._maxVisibleHeight = value;
         if(this._explicitVisibleHeight !== this._explicitVisibleHeight && (this._actualVisibleHeight > value || this._actualVisibleHeight == oldValue))
         {
            this.invalidate("size");
         }
      }
      
      public function get visibleHeight() : Number
      {
         if(this._explicitVisibleHeight !== this._explicitVisibleHeight)
         {
            return this._actualVisibleHeight;
         }
         return this._explicitVisibleHeight;
      }
      
      public function set visibleHeight(value:Number) : void
      {
         if(this._explicitVisibleHeight == value || value !== value && this._explicitVisibleHeight !== this._explicitVisibleHeight)
         {
            return;
         }
         this._explicitVisibleHeight = value;
         if(this._actualVisibleHeight != value)
         {
            this.invalidate("size");
         }
      }
      
      public function get contentX() : Number
      {
         return this._contentX;
      }
      
      public function get contentY() : Number
      {
         return this._contentY;
      }
      
      public function get horizontalScrollStep() : Number
      {
         if(this.actualWidth < this.actualHeight)
         {
            return this.actualWidth / 10;
         }
         return this.actualHeight / 10;
      }
      
      public function get verticalScrollStep() : Number
      {
         if(this.actualWidth < this.actualHeight)
         {
            return this.actualWidth / 10;
         }
         return this.actualHeight / 10;
      }
      
      public function get horizontalScrollPosition() : Number
      {
         return this._horizontalScrollPosition;
      }
      
      public function set horizontalScrollPosition(value:Number) : void
      {
         if(this._horizontalScrollPosition == value)
         {
            return;
         }
         this._horizontalScrollPosition = value;
         this.invalidate("scroll");
      }
      
      public function get verticalScrollPosition() : Number
      {
         return this._verticalScrollPosition;
      }
      
      public function set verticalScrollPosition(value:Number) : void
      {
         if(this._verticalScrollPosition == value)
         {
            return;
         }
         this._verticalScrollPosition = value;
         this.invalidate("scroll");
      }
      
      public function get requiresMeasurementOnScroll() : Boolean
      {
         return this._layout !== null && this._layout.requiresLayoutOnScroll && (this._explicitVisibleWidth !== this._explicitVisibleWidth || this._explicitVisibleHeight !== this._explicitVisibleHeight);
      }
      
      override public function dispose() : void
      {
         this.layout = null;
         super.dispose();
      }
      
      override protected function refreshViewPortBounds() : void
      {
         var needsWidth:Boolean = this._explicitVisibleWidth !== this._explicitVisibleWidth;
         var needsHeight:Boolean = this._explicitVisibleHeight !== this._explicitVisibleHeight;
         var needsMinWidth:Boolean = this._explicitMinVisibleWidth !== this._explicitMinVisibleWidth;
         var needsMinHeight:Boolean = this._explicitMinVisibleHeight !== this._explicitMinVisibleHeight;
         this.viewPortBounds.x = 0;
         this.viewPortBounds.y = 0;
         this.viewPortBounds.scrollX = this._horizontalScrollPosition;
         this.viewPortBounds.scrollY = this._verticalScrollPosition;
         if(this._autoSizeMode === "stage" && needsWidth)
         {
            this.viewPortBounds.explicitWidth = this.stage.stageWidth;
         }
         else
         {
            this.viewPortBounds.explicitWidth = this._explicitVisibleWidth;
         }
         if(this._autoSizeMode === "stage" && needsHeight)
         {
            this.viewPortBounds.explicitHeight = this.stage.stageHeight;
         }
         else
         {
            this.viewPortBounds.explicitHeight = this._explicitVisibleHeight;
         }
         if(needsMinWidth)
         {
            this.viewPortBounds.minWidth = 0;
         }
         else
         {
            this.viewPortBounds.minWidth = this._explicitMinVisibleWidth;
         }
         if(needsMinHeight)
         {
            this.viewPortBounds.minHeight = 0;
         }
         else
         {
            this.viewPortBounds.minHeight = this._explicitMinVisibleHeight;
         }
         this.viewPortBounds.maxWidth = this._maxVisibleWidth;
         this.viewPortBounds.maxHeight = this._maxVisibleHeight;
      }
      
      override protected function handleLayoutResult() : void
      {
         var contentWidth:Number = this._layoutResult.contentWidth;
         var contentHeight:Number = this._layoutResult.contentHeight;
         this.saveMeasurements(contentWidth,contentHeight,contentWidth,contentHeight);
         this._contentX = this._layoutResult.contentX;
         this._contentY = this._layoutResult.contentY;
         var viewPortWidth:Number = this._layoutResult.viewPortWidth;
         var viewPortHeight:Number = this._layoutResult.viewPortHeight;
         this._actualVisibleWidth = viewPortWidth;
         this._actualVisibleHeight = viewPortHeight;
         this._actualMinVisibleWidth = viewPortWidth;
         this._actualMinVisibleHeight = viewPortHeight;
      }
      
      override protected function handleManualLayout() : void
      {
         var i:int = 0;
         var item:DisplayObject = null;
         var itemX:Number = NaN;
         var itemY:Number = NaN;
         var itemMaxX:Number = NaN;
         var itemMaxY:Number = NaN;
         var minX:Number = 0;
         var minY:Number = 0;
         var explicitViewPortWidth:Number;
         var maxX:Number = explicitViewPortWidth = this.viewPortBounds.explicitWidth;
         this.doNothing();
         if(maxX !== maxX)
         {
            maxX = 0;
         }
         var explicitViewPortHeight:Number;
         var maxY:Number = explicitViewPortHeight = this.viewPortBounds.explicitHeight;
         this.doNothing();
         if(maxY !== maxY)
         {
            maxY = 0;
         }
         this._ignoreChildChanges = true;
         var itemCount:int = int(this.items.length);
         for(i = 0; i < itemCount; )
         {
            item = this.items[i];
            if(!(item is ILayoutDisplayObject && !ILayoutDisplayObject(item).includeInLayout))
            {
               if(item is IValidating)
               {
                  IValidating(item).validate();
               }
               itemX = item.x - item.pivotX * item.scaleX;
               itemY = item.y - item.pivotY * item.scaleY;
               itemMaxX = itemX + item.width;
               itemMaxY = itemY + item.height;
               if(itemX === itemX && itemX < minX)
               {
                  minX = itemX;
               }
               if(itemY === itemY && itemY < minY)
               {
                  minY = itemY;
               }
               if(itemMaxX === itemMaxX && itemMaxX > maxX)
               {
                  maxX = itemMaxX;
               }
               if(itemMaxY === itemMaxY && itemMaxY > maxY)
               {
                  maxY = itemMaxY;
               }
            }
            i++;
         }
         var minWidth:Number = this.viewPortBounds.minWidth;
         var maxWidth:Number = this.viewPortBounds.maxWidth;
         var minHeight:Number = this.viewPortBounds.minHeight;
         var maxHeight:Number = this.viewPortBounds.maxHeight;
         var calculatedWidth:Number = maxX - minX;
         if(calculatedWidth < minWidth)
         {
            calculatedWidth = minWidth;
         }
         else if(calculatedWidth > maxWidth)
         {
            calculatedWidth = maxWidth;
         }
         var calculatedHeight:Number = maxY - minY;
         if(calculatedHeight < minHeight)
         {
            calculatedHeight = minHeight;
         }
         else if(calculatedHeight > maxHeight)
         {
            calculatedHeight = maxHeight;
         }
         this._ignoreChildChanges = false;
         if(explicitViewPortWidth !== explicitViewPortWidth)
         {
            this._actualVisibleWidth = calculatedWidth;
         }
         else
         {
            this._actualVisibleWidth = explicitViewPortWidth;
         }
         if(explicitViewPortHeight !== explicitViewPortHeight)
         {
            this._actualVisibleHeight = calculatedHeight;
         }
         else
         {
            this._actualVisibleHeight = explicitViewPortHeight;
         }
         this._layoutResult.contentX = minX;
         this._layoutResult.contentY = minY;
         this._layoutResult.contentWidth = calculatedWidth;
         this._layoutResult.contentHeight = calculatedHeight;
         this._layoutResult.viewPortWidth = calculatedWidth;
         this._layoutResult.viewPortHeight = calculatedHeight;
      }
      
      protected function doNothing() : void
      {
      }
   }
}

