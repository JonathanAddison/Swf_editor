package feathers.controls
{
   import feathers.core.FeathersControl;
   import feathers.core.IFeathersControl;
   import feathers.core.IMeasureDisplayObject;
   import feathers.core.IValidating;
   import feathers.layout.ILayout;
   import feathers.layout.ILayoutDisplayObject;
   import feathers.layout.IVirtualLayout;
   import feathers.layout.LayoutBoundsResult;
   import feathers.layout.ViewPortBounds;
   import feathers.skins.IStyleProvider;
   import feathers.utils.skins.resetFluidChildDimensionsForMeasurement;
   import flash.geom.Point;
   import starling.core.starling_internal;
   import starling.display.DisplayObject;
   import starling.display.Quad;
   import starling.events.Event;
   import starling.filters.FragmentFilter;
   import starling.rendering.Painter;
   
   use namespace starling_internal;
   
   public class LayoutGroup extends FeathersControl
   {
      
      protected static const INVALIDATION_FLAG_CLIPPING:String = "clipping";
      
      public static const AUTO_SIZE_MODE_STAGE:String = "stage";
      
      public static const AUTO_SIZE_MODE_CONTENT:String = "content";
      
      public static const ALTERNATE_STYLE_NAME_TOOLBAR:String = "feathers-toolbar-layout-group";
      
      public static var globalStyleProvider:IStyleProvider;
      
      protected var items:Vector.<DisplayObject> = new Vector.<DisplayObject>(0);
      
      protected var viewPortBounds:ViewPortBounds = new ViewPortBounds();
      
      protected var _layoutResult:LayoutBoundsResult = new LayoutBoundsResult();
      
      protected var _layout:ILayout;
      
      protected var _clipContent:Boolean = false;
      
      protected var _explicitBackgroundWidth:Number;
      
      protected var _explicitBackgroundHeight:Number;
      
      protected var _explicitBackgroundMinWidth:Number;
      
      protected var _explicitBackgroundMinHeight:Number;
      
      protected var _explicitBackgroundMaxWidth:Number;
      
      protected var _explicitBackgroundMaxHeight:Number;
      
      protected var currentBackgroundSkin:DisplayObject;
      
      protected var _backgroundSkin:DisplayObject;
      
      protected var _backgroundDisabledSkin:DisplayObject;
      
      protected var _autoSizeMode:String = "content";
      
      protected var _ignoreChildChanges:Boolean = false;
      
      protected var _ignoreChildChangesButSetFlags:Boolean = false;
      
      public function LayoutGroup()
      {
         super();
         this.addEventListener("addedToStage",layoutGroup_addedToStageHandler);
         this.addEventListener("removedFromStage",layoutGroup_removedFromStageHandler);
      }
      
      override protected function get defaultStyleProvider() : IStyleProvider
      {
         return LayoutGroup.globalStyleProvider;
      }
      
      public function get layout() : ILayout
      {
         return this._layout;
      }
      
      public function set layout(value:ILayout) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._layout == value)
         {
            return;
         }
         if(this._layout)
         {
            this._layout.removeEventListener("change",layout_changeHandler);
         }
         this._layout = value;
         if(this._layout)
         {
            if(this._layout is IVirtualLayout)
            {
               IVirtualLayout(this._layout).useVirtualLayout = false;
            }
            this._layout.addEventListener("change",layout_changeHandler);
            this.invalidate("layout");
         }
         this.invalidate("layout");
      }
      
      public function get clipContent() : Boolean
      {
         return this._clipContent;
      }
      
      public function set clipContent(value:Boolean) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._clipContent === value)
         {
            return;
         }
         this._clipContent = value;
         if(!value)
         {
            this.mask = null;
         }
         this.invalidate("clipping");
      }
      
      public function get backgroundSkin() : DisplayObject
      {
         return this._backgroundSkin;
      }
      
      public function set backgroundSkin(value:DisplayObject) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            if(value !== null)
            {
               value.dispose();
            }
            return;
         }
         if(this._backgroundSkin === value)
         {
            return;
         }
         if(this._backgroundSkin !== null && this.currentBackgroundSkin === this._backgroundSkin)
         {
            this.removeCurrentBackgroundSkin(this._backgroundSkin);
            this.currentBackgroundSkin = null;
         }
         this._backgroundSkin = value;
         this.invalidate("skin");
      }
      
      public function get backgroundDisabledSkin() : DisplayObject
      {
         return this._backgroundDisabledSkin;
      }
      
      public function set backgroundDisabledSkin(value:DisplayObject) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            if(value !== null)
            {
               value.dispose();
            }
            return;
         }
         if(this._backgroundDisabledSkin === value)
         {
            return;
         }
         if(this._backgroundDisabledSkin !== null && this.currentBackgroundSkin === this._backgroundDisabledSkin)
         {
            this.removeCurrentBackgroundSkin(this._backgroundDisabledSkin);
            this.currentBackgroundSkin = null;
         }
         this._backgroundDisabledSkin = value;
         this.invalidate("skin");
      }
      
      public function get autoSizeMode() : String
      {
         return this._autoSizeMode;
      }
      
      public function set autoSizeMode(value:String) : void
      {
         if(this._autoSizeMode == value)
         {
            return;
         }
         this._autoSizeMode = value;
         if(this.stage !== null)
         {
            if(this._autoSizeMode === "stage")
            {
               this.stage.addEventListener("resize",stage_resizeHandler);
            }
            else
            {
               this.stage.removeEventListener("resize",stage_resizeHandler);
            }
         }
         this.invalidate("size");
      }
      
      override public function addChildAt(child:DisplayObject, index:int) : DisplayObject
      {
         if(child is IFeathersControl)
         {
            child.addEventListener("resize",child_resizeHandler);
         }
         if(child is ILayoutDisplayObject)
         {
            child.addEventListener("layoutDataChange",child_layoutDataChangeHandler);
         }
         var oldIndex:int = this.items.indexOf(child);
         if(oldIndex == index)
         {
            return child;
         }
         if(oldIndex >= 0)
         {
            this.items.removeAt(oldIndex);
         }
         this.items.insertAt(index,child);
         this.invalidate("layout");
         return super.addChildAt(child,index);
      }
      
      override public function removeChildAt(index:int, dispose:Boolean = false) : DisplayObject
      {
         if(index >= 0 && index < this.items.length)
         {
            this.items.removeAt(index);
         }
         var child:DisplayObject = super.removeChildAt(index,dispose);
         if(child is IFeathersControl)
         {
            child.removeEventListener("resize",child_resizeHandler);
         }
         if(child is ILayoutDisplayObject)
         {
            child.removeEventListener("layoutDataChange",child_layoutDataChangeHandler);
         }
         this.invalidate("layout");
         return child;
      }
      
      override public function setChildIndex(child:DisplayObject, index:int) : void
      {
         super.setChildIndex(child,index);
         var oldIndex:int = this.items.indexOf(child);
         if(oldIndex == index)
         {
            return;
         }
         this.items.removeAt(oldIndex);
         this.items.insertAt(index,child);
         this.invalidate("layout");
      }
      
      override public function swapChildrenAt(index1:int, index2:int) : void
      {
         super.swapChildrenAt(index1,index2);
         var child1:DisplayObject = this.items[index1];
         var child2:DisplayObject = this.items[index2];
         this.items[index1] = child2;
         this.items[index2] = child1;
         this.invalidate("layout");
      }
      
      override public function sortChildren(compareFunction:Function) : void
      {
         super.sortChildren(compareFunction);
         this.items.sort(compareFunction);
         this.invalidate("layout");
      }
      
      override public function hitTest(localPoint:Point) : DisplayObject
      {
         var localX:Number = localPoint.x;
         var localY:Number = localPoint.y;
         var result:DisplayObject = super.hitTest(localPoint);
         if(result)
         {
            if(!this._isEnabled)
            {
               return this;
            }
            return result;
         }
         if(!this.visible || !this.touchable)
         {
            return null;
         }
         if(this.currentBackgroundSkin && this._hitArea.contains(localX,localY))
         {
            return this;
         }
         return null;
      }
      
      override public function render(painter:Painter) : void
      {
         var mask:DisplayObject = null;
         var filter:FragmentFilter = null;
         if(this.currentBackgroundSkin !== null && this.currentBackgroundSkin.visible && this.currentBackgroundSkin.alpha > 0)
         {
            this.currentBackgroundSkin.setRequiresRedraw();
            mask = this.currentBackgroundSkin.mask;
            filter = this.currentBackgroundSkin.filter;
            painter.pushState();
            painter.setStateTo(this.currentBackgroundSkin.transformationMatrix,this.currentBackgroundSkin.alpha,this.currentBackgroundSkin.blendMode);
            if(mask !== null)
            {
               painter.drawMask(mask);
            }
            if(filter !== null)
            {
               filter.render(painter);
            }
            else
            {
               this.currentBackgroundSkin.render(painter);
            }
            if(mask !== null)
            {
               painter.eraseMask(mask);
            }
            painter.popState();
         }
         super.render(painter);
      }
      
      override public function dispose() : void
      {
         if(this.currentBackgroundSkin !== null)
         {
            this.currentBackgroundSkin.setParent(null);
         }
         if(this._backgroundSkin !== null && this._backgroundSkin.parent !== this)
         {
            this._backgroundSkin.dispose();
         }
         if(this._backgroundDisabledSkin !== null && this._backgroundDisabledSkin.parent !== this)
         {
            this._backgroundDisabledSkin.dispose();
         }
         this.layout = null;
         super.dispose();
      }
      
      public function readjustLayout() : void
      {
         this.invalidate("layout");
      }
      
      override public function validate() : void
      {
         var oldIgnoreChildChanges:Boolean = this._ignoreChildChangesButSetFlags;
         this._ignoreChildChangesButSetFlags = true;
         super.validate();
         this._ignoreChildChangesButSetFlags = oldIgnoreChildChanges;
      }
      
      override protected function initialize() : void
      {
         if(this.stage !== null)
         {
            if(this.stage.starling.root === this)
            {
               this.autoSizeMode = "stage";
            }
         }
         super.initialize();
      }
      
      override protected function draw() : void
      {
         var oldIgnoreChildChanges:Boolean = false;
         this._ignoreChildChangesButSetFlags = false;
         var layoutInvalid:Boolean = this.isInvalid("layout");
         var sizeInvalid:Boolean = this.isInvalid("size");
         var clippingInvalid:Boolean = this.isInvalid("clipping");
         var scrollInvalid:Boolean = this.isInvalid("scroll");
         var skinInvalid:Boolean = this.isInvalid("skin");
         var stateInvalid:Boolean = this.isInvalid("state");
         if(!layoutInvalid && scrollInvalid && this._layout && this._layout.requiresLayoutOnScroll)
         {
            layoutInvalid = true;
         }
         if(skinInvalid || stateInvalid)
         {
            this.refreshBackgroundSkin();
         }
         if(sizeInvalid || layoutInvalid || skinInvalid || stateInvalid)
         {
            this.refreshViewPortBounds();
            if(this._layout)
            {
               oldIgnoreChildChanges = this._ignoreChildChanges;
               this._ignoreChildChanges = true;
               this._layout.layout(this.items,this.viewPortBounds,this._layoutResult);
               this._ignoreChildChanges = oldIgnoreChildChanges;
            }
            else
            {
               this.handleManualLayout();
            }
            this.handleLayoutResult();
            this.refreshBackgroundLayout();
            this.validateChildren();
         }
         if(sizeInvalid || clippingInvalid)
         {
            this.refreshClipRect();
         }
      }
      
      protected function refreshBackgroundSkin() : void
      {
         var measureSkin:IMeasureDisplayObject = null;
         var oldBackgroundSkin:DisplayObject = this.currentBackgroundSkin;
         this.currentBackgroundSkin = this.getCurrentBackgroundSkin();
         if(this.currentBackgroundSkin !== oldBackgroundSkin)
         {
            this.removeCurrentBackgroundSkin(oldBackgroundSkin);
            if(this.currentBackgroundSkin !== null)
            {
               if(this.currentBackgroundSkin is IFeathersControl)
               {
                  IFeathersControl(this.currentBackgroundSkin).initializeNow();
               }
               if(this.currentBackgroundSkin is IMeasureDisplayObject)
               {
                  measureSkin = IMeasureDisplayObject(this.currentBackgroundSkin);
                  this._explicitBackgroundWidth = measureSkin.explicitWidth;
                  this._explicitBackgroundHeight = measureSkin.explicitHeight;
                  this._explicitBackgroundMinWidth = measureSkin.explicitMinWidth;
                  this._explicitBackgroundMinHeight = measureSkin.explicitMinHeight;
                  this._explicitBackgroundMaxWidth = measureSkin.explicitMaxWidth;
                  this._explicitBackgroundMaxHeight = measureSkin.explicitMaxHeight;
               }
               else
               {
                  this._explicitBackgroundWidth = this.currentBackgroundSkin.width;
                  this._explicitBackgroundHeight = this.currentBackgroundSkin.height;
                  this._explicitBackgroundMinWidth = this._explicitBackgroundWidth;
                  this._explicitBackgroundMinHeight = this._explicitBackgroundHeight;
                  this._explicitBackgroundMaxWidth = this._explicitBackgroundWidth;
                  this._explicitBackgroundMaxHeight = this._explicitBackgroundHeight;
               }
               this.currentBackgroundSkin.setParent(this);
            }
         }
      }
      
      protected function removeCurrentBackgroundSkin(skin:DisplayObject) : void
      {
         var measureSkin:IMeasureDisplayObject = null;
         if(skin === null)
         {
            return;
         }
         if(skin.parent === this)
         {
            skin.width = this._explicitBackgroundWidth;
            skin.height = this._explicitBackgroundHeight;
            if(skin is IMeasureDisplayObject)
            {
               measureSkin = IMeasureDisplayObject(skin);
               measureSkin.minWidth = this._explicitBackgroundMinWidth;
               measureSkin.minHeight = this._explicitBackgroundMinHeight;
               measureSkin.maxWidth = this._explicitBackgroundMaxWidth;
               measureSkin.maxHeight = this._explicitBackgroundMaxHeight;
            }
            this.setRequiresRedraw();
            skin.setParent(null);
         }
      }
      
      protected function getCurrentBackgroundSkin() : DisplayObject
      {
         if(!this._isEnabled && this._backgroundDisabledSkin !== null)
         {
            return this._backgroundDisabledSkin;
         }
         return this._backgroundSkin;
      }
      
      protected function refreshBackgroundLayout() : void
      {
         if(this.currentBackgroundSkin === null)
         {
            return;
         }
         if(this.currentBackgroundSkin.width != this.actualWidth || this.currentBackgroundSkin.height != this.actualHeight)
         {
            this.currentBackgroundSkin.width = this.actualWidth;
            this.currentBackgroundSkin.height = this.actualHeight;
         }
      }
      
      protected function refreshViewPortBounds() : void
      {
         var needsWidth:Boolean = this._explicitWidth !== this._explicitWidth;
         var needsHeight:Boolean = this._explicitHeight !== this._explicitHeight;
         var needsMinWidth:Boolean = this._explicitMinWidth !== this._explicitMinWidth;
         var needsMinHeight:Boolean = this._explicitMinHeight !== this._explicitMinHeight;
         resetFluidChildDimensionsForMeasurement(this.currentBackgroundSkin,this._explicitWidth,this._explicitHeight,this._explicitMinWidth,this._explicitMinHeight,this._explicitMaxWidth,this._explicitMaxHeight,this._explicitBackgroundWidth,this._explicitBackgroundHeight,this._explicitBackgroundMinWidth,this._explicitBackgroundMinHeight,this._explicitBackgroundMaxWidth,this._explicitBackgroundMaxHeight);
         this.viewPortBounds.x = 0;
         this.viewPortBounds.y = 0;
         this.viewPortBounds.scrollX = 0;
         this.viewPortBounds.scrollY = 0;
         if(needsWidth && this._autoSizeMode === "stage" && this.stage !== null)
         {
            this.viewPortBounds.explicitWidth = this.stage.stageWidth;
         }
         else
         {
            this.viewPortBounds.explicitWidth = this._explicitWidth;
         }
         if(needsHeight && this._autoSizeMode === "stage" && this.stage !== null)
         {
            this.viewPortBounds.explicitHeight = this.stage.stageHeight;
         }
         else
         {
            this.viewPortBounds.explicitHeight = this._explicitHeight;
         }
         var viewPortMinWidth:Number = this._explicitMinWidth;
         if(needsMinWidth)
         {
            viewPortMinWidth = 0;
         }
         var viewPortMinHeight:Number = this._explicitMinHeight;
         if(needsMinHeight)
         {
            viewPortMinHeight = 0;
         }
         if(this.currentBackgroundSkin !== null)
         {
            if(this.currentBackgroundSkin.width > viewPortMinWidth)
            {
               viewPortMinWidth = this.currentBackgroundSkin.width;
            }
            if(this.currentBackgroundSkin.height > viewPortMinHeight)
            {
               viewPortMinHeight = this.currentBackgroundSkin.height;
            }
         }
         this.viewPortBounds.minWidth = viewPortMinWidth;
         this.viewPortBounds.minHeight = viewPortMinHeight;
         this.viewPortBounds.maxWidth = this._explicitMaxWidth;
         this.viewPortBounds.maxHeight = this._explicitMaxHeight;
      }
      
      protected function handleLayoutResult() : void
      {
         var viewPortWidth:Number = this._layoutResult.viewPortWidth;
         var viewPortHeight:Number = this._layoutResult.viewPortHeight;
         this.saveMeasurements(viewPortWidth,viewPortHeight,viewPortWidth,viewPortHeight);
      }
      
      protected function handleManualLayout() : void
      {
         var i:int = 0;
         var item:DisplayObject = null;
         var itemMaxX:Number = NaN;
         var itemMaxY:Number = NaN;
         var viewPortMinWidth:Number = NaN;
         var viewPortMaxWidth:Number = NaN;
         var viewPortMinHeight:Number = NaN;
         var viewPortMaxHeight:Number = NaN;
         var maxX:Number = this.viewPortBounds.explicitWidth;
         if(maxX !== maxX)
         {
            maxX = 0;
         }
         var maxY:Number = this.viewPortBounds.explicitHeight;
         if(maxY !== maxY)
         {
            maxY = 0;
         }
         var oldIgnoreChildChanges:Boolean = this._ignoreChildChanges;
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
            }
            i++;
         }
         this._ignoreChildChanges = oldIgnoreChildChanges;
         this._layoutResult.contentX = 0;
         this._layoutResult.contentY = 0;
         this._layoutResult.contentWidth = maxX;
         this._layoutResult.contentHeight = maxY;
         if(this.viewPortBounds.explicitWidth === this.viewPortBounds.explicitWidth)
         {
            this._layoutResult.viewPortWidth = this.viewPortBounds.explicitWidth;
         }
         else
         {
            viewPortMinWidth = this.viewPortBounds.minWidth;
            if(maxX < viewPortMinWidth)
            {
               maxX = viewPortMinWidth;
            }
            viewPortMaxWidth = this.viewPortBounds.maxWidth;
            if(maxX > viewPortMaxWidth)
            {
               maxX = viewPortMaxWidth;
            }
            this._layoutResult.viewPortWidth = maxX;
         }
         if(this.viewPortBounds.explicitHeight === this.viewPortBounds.explicitHeight)
         {
            this._layoutResult.viewPortHeight = this.viewPortBounds.explicitHeight;
         }
         else
         {
            viewPortMinHeight = this.viewPortBounds.minHeight;
            if(maxY < viewPortMinHeight)
            {
               maxY = viewPortMinHeight;
            }
            viewPortMaxHeight = this.viewPortBounds.maxHeight;
            if(maxY > viewPortMaxHeight)
            {
               maxY = viewPortMaxHeight;
            }
            this._layoutResult.viewPortHeight = maxY;
         }
      }
      
      protected function validateChildren() : void
      {
         var i:int = 0;
         var item:DisplayObject = null;
         if(this.currentBackgroundSkin is IValidating)
         {
            IValidating(this.currentBackgroundSkin).validate();
         }
         var itemCount:int = int(this.items.length);
         for(i = 0; i < itemCount; )
         {
            item = this.items[i];
            if(item is IValidating)
            {
               IValidating(item).validate();
            }
            i++;
         }
      }
      
      protected function refreshClipRect() : void
      {
         if(!this._clipContent)
         {
            return;
         }
         var mask:Quad = this.mask as Quad;
         if(mask)
         {
            mask.x = 0;
            mask.y = 0;
            mask.width = this.actualWidth;
            mask.height = this.actualHeight;
         }
         else
         {
            mask = new Quad(1,1,16711935);
            mask.width = this.actualWidth;
            mask.height = this.actualHeight;
            this.mask = mask;
         }
      }
      
      protected function layoutGroup_addedToStageHandler(event:Event) : void
      {
         if(this._autoSizeMode === "stage")
         {
            this.invalidate("size");
            this.stage.addEventListener("resize",stage_resizeHandler);
         }
      }
      
      protected function layoutGroup_removedFromStageHandler(event:Event) : void
      {
         this.stage.removeEventListener("resize",stage_resizeHandler);
      }
      
      protected function layout_changeHandler(event:Event) : void
      {
         this.invalidate("layout");
      }
      
      protected function child_resizeHandler(event:Event) : void
      {
         if(this._ignoreChildChanges)
         {
            return;
         }
         if(this._ignoreChildChangesButSetFlags)
         {
            this.setInvalidationFlag("layout");
            return;
         }
         this.invalidate("layout");
      }
      
      protected function child_layoutDataChangeHandler(event:Event) : void
      {
         if(this._ignoreChildChanges)
         {
            return;
         }
         if(this._ignoreChildChangesButSetFlags)
         {
            this.setInvalidationFlag("layout");
            return;
         }
         this.invalidate("layout");
      }
      
      protected function stage_resizeHandler(event:Event) : void
      {
         this.invalidate("layout");
      }
   }
}

