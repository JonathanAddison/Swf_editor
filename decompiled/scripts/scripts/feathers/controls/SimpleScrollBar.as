package feathers.controls
{
   import feathers.core.FeathersControl;
   import feathers.core.IFeathersControl;
   import feathers.core.IFocusDisplayObject;
   import feathers.core.IMeasureDisplayObject;
   import feathers.core.IValidating;
   import feathers.core.PropertyProxy;
   import feathers.skins.IStyleProvider;
   import feathers.utils.math.clamp;
   import feathers.utils.math.roundDownToNearest;
   import feathers.utils.math.roundToNearest;
   import feathers.utils.math.roundUpToNearest;
   import flash.events.TimerEvent;
   import flash.geom.Point;
   import flash.utils.Timer;
   import starling.display.DisplayObject;
   import starling.display.Quad;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   import starling.utils.Pool;
   
   public class SimpleScrollBar extends FeathersControl implements IDirectionalScrollBar
   {
      
      protected static const INVALIDATION_FLAG_THUMB_FACTORY:String = "thumbFactory";
      
      public static const DIRECTION_HORIZONTAL:String = "horizontal";
      
      public static const DIRECTION_VERTICAL:String = "vertical";
      
      public static const DEFAULT_CHILD_STYLE_NAME_THUMB:String = "feathers-simple-scroll-bar-thumb";
      
      public static var globalStyleProvider:IStyleProvider;
      
      protected var thumbStyleName:String = "feathers-simple-scroll-bar-thumb";
      
      protected var _thumbExplicitWidth:Number;
      
      protected var _thumbExplicitHeight:Number;
      
      protected var _thumbExplicitMinWidth:Number;
      
      protected var _thumbExplicitMinHeight:Number;
      
      protected var thumb:DisplayObject;
      
      protected var track:Quad;
      
      protected var _direction:String = "horizontal";
      
      public var clampToRange:Boolean = false;
      
      protected var _value:Number = 0;
      
      protected var _minimum:Number = 0;
      
      protected var _maximum:Number = 0;
      
      protected var _step:Number = 0;
      
      protected var _page:Number = 0;
      
      protected var _paddingTop:Number = 0;
      
      protected var _paddingRight:Number = 0;
      
      protected var _paddingBottom:Number = 0;
      
      protected var _paddingLeft:Number = 0;
      
      protected var currentRepeatAction:Function;
      
      protected var _repeatTimer:Timer;
      
      protected var _repeatDelay:Number = 0.05;
      
      protected var isDragging:Boolean = false;
      
      public var liveDragging:Boolean = true;
      
      protected var _thumbFactory:Function;
      
      protected var _customThumbStyleName:String;
      
      protected var _thumbProperties:PropertyProxy;
      
      protected var _touchPointID:int = -1;
      
      protected var _touchStartX:Number = NaN;
      
      protected var _touchStartY:Number = NaN;
      
      protected var _thumbStartX:Number = NaN;
      
      protected var _thumbStartY:Number = NaN;
      
      protected var _touchValue:Number;
      
      protected var _pageStartValue:Number;
      
      public function SimpleScrollBar()
      {
         super();
         this.addEventListener("removedFromStage",removedFromStageHandler);
      }
      
      protected static function defaultThumbFactory() : BasicButton
      {
         return new Button();
      }
      
      override protected function get defaultStyleProvider() : IStyleProvider
      {
         return SimpleScrollBar.globalStyleProvider;
      }
      
      public function get direction() : String
      {
         return this._direction;
      }
      
      public function set direction(value:String) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._direction === value)
         {
            return;
         }
         this._direction = value;
         this.invalidate("data");
         this.invalidate("thumbFactory");
      }
      
      public function get value() : Number
      {
         return this._value;
      }
      
      public function set value(newValue:Number) : void
      {
         if(this.clampToRange)
         {
            newValue = clamp(newValue,this._minimum,this._maximum);
         }
         if(this._value == newValue)
         {
            return;
         }
         this._value = newValue;
         this.invalidate("data");
         if(this.liveDragging || !this.isDragging)
         {
            this.dispatchEventWith("change");
         }
      }
      
      public function get minimum() : Number
      {
         return this._minimum;
      }
      
      public function set minimum(value:Number) : void
      {
         if(this._minimum == value)
         {
            return;
         }
         this._minimum = value;
         this.invalidate("data");
      }
      
      public function get maximum() : Number
      {
         return this._maximum;
      }
      
      public function set maximum(value:Number) : void
      {
         if(this._maximum == value)
         {
            return;
         }
         this._maximum = value;
         this.invalidate("data");
      }
      
      public function get step() : Number
      {
         return this._step;
      }
      
      public function set step(value:Number) : void
      {
         this._step = value;
      }
      
      public function get page() : Number
      {
         return this._page;
      }
      
      public function set page(value:Number) : void
      {
         if(this._page == value)
         {
            return;
         }
         this._page = value;
         this.invalidate("data");
      }
      
      public function get padding() : Number
      {
         return this._paddingTop;
      }
      
      public function set padding(value:Number) : void
      {
         this.paddingTop = value;
         this.paddingRight = value;
         this.paddingBottom = value;
         this.paddingLeft = value;
      }
      
      public function get paddingTop() : Number
      {
         return this._paddingTop;
      }
      
      public function set paddingTop(value:Number) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._paddingTop == value)
         {
            return;
         }
         this._paddingTop = value;
         this.invalidate("styles");
      }
      
      public function get paddingRight() : Number
      {
         return this._paddingRight;
      }
      
      public function set paddingRight(value:Number) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._paddingRight == value)
         {
            return;
         }
         this._paddingRight = value;
         this.invalidate("styles");
      }
      
      public function get paddingBottom() : Number
      {
         return this._paddingBottom;
      }
      
      public function set paddingBottom(value:Number) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._paddingBottom == value)
         {
            return;
         }
         this._paddingBottom = value;
         this.invalidate("styles");
      }
      
      public function get paddingLeft() : Number
      {
         return this._paddingLeft;
      }
      
      public function set paddingLeft(value:Number) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._paddingLeft == value)
         {
            return;
         }
         this._paddingLeft = value;
         this.invalidate("styles");
      }
      
      public function get repeatDelay() : Number
      {
         return this._repeatDelay;
      }
      
      public function set repeatDelay(value:Number) : void
      {
         if(this._repeatDelay == value)
         {
            return;
         }
         this._repeatDelay = value;
         this.invalidate("styles");
      }
      
      public function get thumbFactory() : Function
      {
         return this._thumbFactory;
      }
      
      public function set thumbFactory(value:Function) : void
      {
         if(this._thumbFactory == value)
         {
            return;
         }
         this._thumbFactory = value;
         this.invalidate("thumbFactory");
      }
      
      public function get customThumbStyleName() : String
      {
         return this._customThumbStyleName;
      }
      
      public function set customThumbStyleName(value:String) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._customThumbStyleName === value)
         {
            return;
         }
         this._customThumbStyleName = value;
         this.invalidate("thumbFactory");
      }
      
      public function get thumbProperties() : Object
      {
         if(!this._thumbProperties)
         {
            this._thumbProperties = new PropertyProxy(thumbProperties_onChange);
         }
         return this._thumbProperties;
      }
      
      public function set thumbProperties(value:Object) : void
      {
         var newValue:PropertyProxy = null;
         if(this._thumbProperties == value)
         {
            return;
         }
         if(!value)
         {
            value = new PropertyProxy();
         }
         if(!(value is PropertyProxy))
         {
            newValue = new PropertyProxy();
            for(var propertyName:String in value)
            {
               newValue[propertyName] = value[propertyName];
            }
            value = newValue;
         }
         if(this._thumbProperties)
         {
            this._thumbProperties.removeOnChangeCallback(thumbProperties_onChange);
         }
         this._thumbProperties = PropertyProxy(value);
         if(this._thumbProperties)
         {
            this._thumbProperties.addOnChangeCallback(thumbProperties_onChange);
         }
         this.invalidate("styles");
      }
      
      override protected function initialize() : void
      {
         if(!this.track)
         {
            this.track = new Quad(10,10,16711935);
            this.track.alpha = 0;
            this.track.addEventListener("touch",track_touchHandler);
            this.addChild(this.track);
         }
         if(this._value < this._minimum)
         {
            this.value = this._minimum;
         }
         else if(this._value > this._maximum)
         {
            this.value = this._maximum;
         }
      }
      
      override protected function draw() : void
      {
         var dataInvalid:Boolean = this.isInvalid("data");
         var stylesInvalid:Boolean = this.isInvalid("styles");
         var sizeInvalid:Boolean = this.isInvalid("size");
         var stateInvalid:Boolean = this.isInvalid("state");
         var thumbFactoryInvalid:Boolean = this.isInvalid("thumbFactory");
         if(thumbFactoryInvalid)
         {
            this.createThumb();
         }
         if(thumbFactoryInvalid || stylesInvalid)
         {
            this.refreshThumbStyles();
         }
         if(dataInvalid || thumbFactoryInvalid || stateInvalid)
         {
            this.refreshEnabled();
         }
         sizeInvalid = this.autoSizeIfNeeded() || sizeInvalid;
         this.layout();
      }
      
      protected function autoSizeIfNeeded() : Boolean
      {
         var measureThumb:IMeasureDisplayObject = null;
         var needsWidth:Boolean = this._explicitWidth !== this._explicitWidth;
         var needsHeight:Boolean = this._explicitHeight !== this._explicitHeight;
         var needsMinWidth:Boolean = this._explicitMinWidth !== this._explicitMinWidth;
         var needsMinHeight:Boolean = this._explicitMinHeight !== this._explicitMinHeight;
         if(!needsWidth && !needsHeight && !needsMinWidth && !needsMinHeight)
         {
            return false;
         }
         this.thumb.width = this._thumbExplicitWidth;
         this.thumb.height = this._thumbExplicitHeight;
         if(this.thumb is IMeasureDisplayObject)
         {
            measureThumb = IMeasureDisplayObject(this.thumb);
            measureThumb.minWidth = this._thumbExplicitMinWidth;
            measureThumb.minHeight = this._thumbExplicitMinHeight;
         }
         if(this.thumb is IValidating)
         {
            IValidating(this.thumb).validate();
         }
         var range:Number = this._maximum - this._minimum;
         var adjustedPage:Number = this._page;
         if(adjustedPage == 0)
         {
            adjustedPage = this._step;
         }
         if(adjustedPage > range)
         {
            adjustedPage = range;
         }
         var newWidth:Number = this._explicitWidth;
         var newHeight:Number = this._explicitHeight;
         var newMinWidth:Number = this._explicitMinWidth;
         var newMinHeight:Number = this._explicitMinHeight;
         if(needsWidth)
         {
            newWidth = this.thumb.width;
            if(this._direction !== "vertical" && adjustedPage != 0)
            {
               newWidth *= range / adjustedPage;
            }
            newWidth += this._paddingLeft + this._paddingRight;
         }
         if(needsHeight)
         {
            newHeight = this.thumb.height;
            if(this._direction === "vertical" && adjustedPage != 0)
            {
               newHeight *= range / adjustedPage;
            }
            newHeight += this._paddingTop + this._paddingBottom;
         }
         if(needsMinWidth)
         {
            if(measureThumb !== null)
            {
               newMinWidth = measureThumb.minWidth;
            }
            else
            {
               newMinWidth = this.thumb.width;
            }
            if(this._direction !== "vertical" && adjustedPage != 0)
            {
               newMinWidth *= range / adjustedPage;
            }
            newMinWidth += this._paddingLeft + this._paddingRight;
         }
         if(needsMinHeight)
         {
            if(measureThumb !== null)
            {
               newMinHeight = measureThumb.minHeight;
            }
            else
            {
               newMinHeight = this.thumb.height;
            }
            if(this._direction === "vertical" && adjustedPage != 0)
            {
               newMinHeight *= range / adjustedPage;
            }
            newMinHeight += this._paddingTop + this._paddingBottom;
         }
         return this.saveMeasurements(newWidth,newHeight,newMinWidth,newMinHeight);
      }
      
      protected function createThumb() : void
      {
         var measureThumb:IMeasureDisplayObject = null;
         if(this.thumb)
         {
            this.thumb.removeFromParent(true);
            this.thumb = null;
         }
         var factory:Function = this._thumbFactory ?? defaultThumbFactory;
         var thumbStyleName:String = this._customThumbStyleName ?? this.thumbStyleName;
         var thumb:BasicButton = BasicButton(factory());
         thumb.styleNameList.add(thumbStyleName);
         if(thumb is IFocusDisplayObject)
         {
            thumb.isFocusEnabled = false;
         }
         thumb.keepDownStateOnRollOut = true;
         thumb.addEventListener("touch",thumb_touchHandler);
         this.addChild(thumb);
         this.thumb = thumb;
         if(this.thumb is IFeathersControl)
         {
            IFeathersControl(this.thumb).initializeNow();
         }
         if(this.thumb is IMeasureDisplayObject)
         {
            measureThumb = IMeasureDisplayObject(this.thumb);
            this._thumbExplicitWidth = measureThumb.explicitWidth;
            this._thumbExplicitHeight = measureThumb.explicitHeight;
            this._thumbExplicitMinWidth = measureThumb.explicitMinWidth;
            this._thumbExplicitMinHeight = measureThumb.explicitMinHeight;
         }
         else
         {
            this._thumbExplicitWidth = this.thumb.width;
            this._thumbExplicitHeight = this.thumb.height;
            this._thumbExplicitMinWidth = this._thumbExplicitWidth;
            this._thumbExplicitMinHeight = this._thumbExplicitHeight;
         }
      }
      
      protected function refreshThumbStyles() : void
      {
         var propertyValue:Object = null;
         for(var propertyName:String in this._thumbProperties)
         {
            propertyValue = this._thumbProperties[propertyName];
            this.thumb[propertyName] = propertyValue;
         }
      }
      
      protected function refreshEnabled() : void
      {
         if(this.thumb is IFeathersControl)
         {
            IFeathersControl(this.thumb).isEnabled = this._isEnabled && this._maximum > this._minimum;
         }
      }
      
      protected function layout() : void
      {
         var thumbMinHeight:Number = NaN;
         var thumbHeight:Number = NaN;
         var heightOffset:Number = NaN;
         var trackScrollableHeight:Number = NaN;
         var thumbY:Number = NaN;
         var thumbMinWidth:Number = NaN;
         var thumbWidth:Number = NaN;
         var widthOffset:Number = NaN;
         var trackScrollableWidth:Number = NaN;
         var thumbX:Number = NaN;
         this.track.width = this.actualWidth;
         this.track.height = this.actualHeight;
         var range:Number = this._maximum - this._minimum;
         this.thumb.visible = range > 0;
         if(!this.thumb.visible)
         {
            return;
         }
         if(this.thumb is IValidating)
         {
            IValidating(this.thumb).validate();
         }
         var contentWidth:Number = this.actualWidth - this._paddingLeft - this._paddingRight;
         var contentHeight:Number = this.actualHeight - this._paddingTop - this._paddingBottom;
         var adjustedPage:Number = this._page;
         if(this._page == 0)
         {
            adjustedPage = this._step;
         }
         else if(adjustedPage > range)
         {
            adjustedPage = range;
         }
         var valueOffset:Number = 0;
         if(this._value < this._minimum)
         {
            valueOffset = this._minimum - this._value;
         }
         if(this._value > this._maximum)
         {
            valueOffset = this._value - this._maximum;
         }
         if(this._direction == "vertical")
         {
            this.thumb.width = contentWidth;
            thumbMinHeight = this._thumbExplicitMinHeight;
            if(this.thumb is IMeasureDisplayObject)
            {
               thumbMinHeight = Number(IMeasureDisplayObject(this.thumb).minHeight);
            }
            thumbHeight = contentHeight * adjustedPage / range;
            heightOffset = contentHeight - thumbHeight;
            if(heightOffset > thumbHeight)
            {
               heightOffset = thumbHeight;
            }
            heightOffset *= valueOffset / (range * thumbHeight / contentHeight);
            thumbHeight -= heightOffset;
            if(thumbHeight < thumbMinHeight)
            {
               thumbHeight = thumbMinHeight;
            }
            this.thumb.height = thumbHeight;
            this.thumb.x = this._paddingLeft + (this.actualWidth - this._paddingLeft - this._paddingRight - this.thumb.width) / 2;
            trackScrollableHeight = contentHeight - this.thumb.height;
            thumbY = trackScrollableHeight * (this._value - this._minimum) / range;
            if(thumbY > trackScrollableHeight)
            {
               thumbY = trackScrollableHeight;
            }
            else if(thumbY < 0)
            {
               thumbY = 0;
            }
            this.thumb.y = this._paddingTop + thumbY;
         }
         else
         {
            thumbMinWidth = this._thumbExplicitMinWidth;
            if(this.thumb is IMeasureDisplayObject)
            {
               thumbMinWidth = Number(IMeasureDisplayObject(this.thumb).minWidth);
            }
            thumbWidth = contentWidth * adjustedPage / range;
            widthOffset = contentWidth - thumbWidth;
            if(widthOffset > thumbWidth)
            {
               widthOffset = thumbWidth;
            }
            widthOffset *= valueOffset / (range * thumbWidth / contentWidth);
            thumbWidth -= widthOffset;
            if(thumbWidth < thumbMinWidth)
            {
               thumbWidth = thumbMinWidth;
            }
            this.thumb.width = thumbWidth;
            this.thumb.height = contentHeight;
            trackScrollableWidth = contentWidth - this.thumb.width;
            thumbX = trackScrollableWidth * (this._value - this._minimum) / range;
            if(thumbX > trackScrollableWidth)
            {
               thumbX = trackScrollableWidth;
            }
            else if(thumbX < 0)
            {
               thumbX = 0;
            }
            this.thumb.x = this._paddingLeft + thumbX;
            this.thumb.y = this._paddingTop + (this.actualHeight - this._paddingTop - this._paddingBottom - this.thumb.height) / 2;
         }
         if(this.thumb is IValidating)
         {
            IValidating(this.thumb).validate();
         }
      }
      
      protected function locationToValue(location:Point) : Number
      {
         var trackScrollableHeight:Number = NaN;
         var yOffset:Number = NaN;
         var yPosition:Number = NaN;
         var trackScrollableWidth:Number = NaN;
         var xOffset:Number = NaN;
         var xPosition:Number = NaN;
         var percentage:Number = 0;
         if(this._direction == "vertical")
         {
            trackScrollableHeight = this.actualHeight - this.thumb.height - this._paddingTop - this._paddingBottom;
            if(trackScrollableHeight > 0)
            {
               yOffset = location.y - this._touchStartY - this._paddingTop;
               yPosition = Math.min(Math.max(0,this._thumbStartY + yOffset),trackScrollableHeight);
               percentage = yPosition / trackScrollableHeight;
            }
         }
         else
         {
            trackScrollableWidth = this.actualWidth - this.thumb.width - this._paddingLeft - this._paddingRight;
            if(trackScrollableWidth > 0)
            {
               xOffset = location.x - this._touchStartX - this._paddingLeft;
               xPosition = Math.min(Math.max(0,this._thumbStartX + xOffset),trackScrollableWidth);
               percentage = xPosition / trackScrollableWidth;
            }
         }
         return this._minimum + percentage * (this._maximum - this._minimum);
      }
      
      protected function adjustPage() : void
      {
         var newValue:Number = NaN;
         var range:Number = this._maximum - this._minimum;
         var adjustedPage:Number = this._page;
         if(adjustedPage == 0)
         {
            adjustedPage = this._step;
         }
         if(adjustedPage > range)
         {
            adjustedPage = range;
         }
         if(this._touchValue < this._pageStartValue)
         {
            newValue = Math.max(this._touchValue,this._value - adjustedPage);
            if(this._step != 0 && newValue != this._maximum && newValue != this._minimum)
            {
               newValue = roundDownToNearest(newValue,this._step);
            }
            newValue = clamp(newValue,this._minimum,this._maximum);
            this.value = newValue;
         }
         else if(this._touchValue > this._pageStartValue)
         {
            newValue = Math.min(this._touchValue,this._value + adjustedPage);
            if(this._step != 0 && newValue != this._maximum && newValue != this._minimum)
            {
               newValue = roundUpToNearest(newValue,this._step);
            }
            newValue = clamp(newValue,this._minimum,this._maximum);
            this.value = newValue;
         }
      }
      
      protected function startRepeatTimer(action:Function) : void
      {
         this.currentRepeatAction = action;
         if(this._repeatDelay > 0)
         {
            if(!this._repeatTimer)
            {
               this._repeatTimer = new Timer(this._repeatDelay * 1000);
               this._repeatTimer.addEventListener("timer",repeatTimer_timerHandler);
            }
            else
            {
               this._repeatTimer.reset();
               this._repeatTimer.delay = this._repeatDelay * 1000;
            }
            this._repeatTimer.start();
         }
      }
      
      protected function thumbProperties_onChange(proxy:PropertyProxy, name:Object) : void
      {
         this.invalidate("styles");
      }
      
      protected function removedFromStageHandler(event:Event) : void
      {
         this._touchPointID = -1;
         if(this._repeatTimer)
         {
            this._repeatTimer.stop();
         }
      }
      
      protected function track_touchHandler(event:TouchEvent) : void
      {
         var touch:Touch = null;
         var location:Point = null;
         if(!this._isEnabled)
         {
            this._touchPointID = -1;
            return;
         }
         if(this._touchPointID >= 0)
         {
            touch = event.getTouch(track,null,this._touchPointID);
            if(touch === null)
            {
               return;
            }
            if(touch.phase === "moved")
            {
               location = touch.getLocation(this,Pool.getPoint());
               this._touchValue = this.locationToValue(location);
               Pool.putPoint(location);
            }
            else if(touch.phase === "ended")
            {
               this._touchPointID = -1;
               this._repeatTimer.stop();
            }
         }
         else
         {
            touch = event.getTouch(this.track,"began");
            if(touch === null)
            {
               return;
            }
            this._touchPointID = touch.id;
            location = touch.getLocation(this,Pool.getPoint());
            this._touchStartX = location.x;
            this._touchStartY = location.y;
            this._thumbStartX = this._touchStartX;
            this._thumbStartY = this._touchStartY;
            this._touchValue = this.locationToValue(location);
            Pool.putPoint(location);
            this._pageStartValue = this._value;
            this.adjustPage();
            this.startRepeatTimer(this.adjustPage);
         }
      }
      
      protected function thumb_touchHandler(event:TouchEvent) : void
      {
         var touch:Touch = null;
         var location:Point = null;
         var newValue:Number = NaN;
         if(!this._isEnabled)
         {
            return;
         }
         if(this._touchPointID >= 0)
         {
            touch = event.getTouch(this.thumb,null,this._touchPointID);
            if(touch === null)
            {
               return;
            }
            if(touch.phase === "moved")
            {
               location = touch.getLocation(this,Pool.getPoint());
               newValue = this.locationToValue(location);
               Pool.putPoint(location);
               if(this._step != 0 && newValue != this._maximum && newValue != this._minimum)
               {
                  newValue = roundToNearest(newValue,this._step);
               }
               this.value = newValue;
            }
            else if(touch.phase === "ended")
            {
               this._touchPointID = -1;
               this.isDragging = false;
               if(!this.liveDragging)
               {
                  this.dispatchEventWith("change");
               }
               this.dispatchEventWith("endInteraction");
            }
         }
         else
         {
            touch = event.getTouch(this.thumb,"began");
            if(touch === null)
            {
               return;
            }
            location = touch.getLocation(this,Pool.getPoint());
            this._touchPointID = touch.id;
            this._thumbStartX = this.thumb.x;
            this._thumbStartY = this.thumb.y;
            this._touchStartX = location.x;
            this._touchStartY = location.y;
            Pool.putPoint(location);
            this.isDragging = true;
            this.dispatchEventWith("beginInteraction");
         }
      }
      
      protected function repeatTimer_timerHandler(event:TimerEvent) : void
      {
         if(this._repeatTimer.currentCount < 5)
         {
            return;
         }
         this.currentRepeatAction();
      }
   }
}

