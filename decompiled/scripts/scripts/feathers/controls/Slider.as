package feathers.controls
{
   import feathers.core.FeathersControl;
   import feathers.core.IFeathersControl;
   import feathers.core.IFocusDisplayObject;
   import feathers.core.IMeasureDisplayObject;
   import feathers.core.IValidating;
   import feathers.core.PropertyProxy;
   import feathers.events.ExclusiveTouch;
   import feathers.skins.IStyleProvider;
   import feathers.utils.math.clamp;
   import feathers.utils.math.roundDownToNearest;
   import feathers.utils.math.roundToNearest;
   import feathers.utils.math.roundUpToNearest;
   import flash.events.TimerEvent;
   import flash.geom.Point;
   import flash.utils.Timer;
   import starling.display.DisplayObject;
   import starling.events.Event;
   import starling.events.KeyboardEvent;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   import starling.utils.Pool;
   
   public class Slider extends FeathersControl implements IDirectionalScrollBar, IFocusDisplayObject
   {
      
      protected static const INVALIDATION_FLAG_THUMB_FACTORY:String = "thumbFactory";
      
      protected static const INVALIDATION_FLAG_MINIMUM_TRACK_FACTORY:String = "minimumTrackFactory";
      
      protected static const INVALIDATION_FLAG_MAXIMUM_TRACK_FACTORY:String = "maximumTrackFactory";
      
      public static const DIRECTION_HORIZONTAL:String = "horizontal";
      
      public static const DIRECTION_VERTICAL:String = "vertical";
      
      public static const TRACK_LAYOUT_MODE_SINGLE:String = "single";
      
      public static const TRACK_LAYOUT_MODE_MIN_MAX:String = "minMax";
      
      public static const TRACK_SCALE_MODE_EXACT_FIT:String = "exactFit";
      
      public static const TRACK_SCALE_MODE_DIRECTIONAL:String = "directional";
      
      public static const TRACK_INTERACTION_MODE_TO_VALUE:String = "toValue";
      
      public static const TRACK_INTERACTION_MODE_BY_PAGE:String = "byPage";
      
      public static const DEFAULT_CHILD_STYLE_NAME_MINIMUM_TRACK:String = "feathers-slider-minimum-track";
      
      public static const DEFAULT_CHILD_STYLE_NAME_MAXIMUM_TRACK:String = "feathers-slider-maximum-track";
      
      public static const DEFAULT_CHILD_STYLE_NAME_THUMB:String = "feathers-slider-thumb";
      
      public static var globalStyleProvider:IStyleProvider;
      
      protected var minimumTrackStyleName:String = "feathers-slider-minimum-track";
      
      protected var maximumTrackStyleName:String = "feathers-slider-maximum-track";
      
      protected var thumbStyleName:String = "feathers-slider-thumb";
      
      protected var thumb:DisplayObject;
      
      protected var minimumTrack:DisplayObject;
      
      protected var maximumTrack:DisplayObject;
      
      protected var _minimumTrackSkinExplicitWidth:Number;
      
      protected var _minimumTrackSkinExplicitHeight:Number;
      
      protected var _minimumTrackSkinExplicitMinWidth:Number;
      
      protected var _minimumTrackSkinExplicitMinHeight:Number;
      
      protected var _maximumTrackSkinExplicitWidth:Number;
      
      protected var _maximumTrackSkinExplicitHeight:Number;
      
      protected var _maximumTrackSkinExplicitMinWidth:Number;
      
      protected var _maximumTrackSkinExplicitMinHeight:Number;
      
      protected var _direction:String = "horizontal";
      
      protected var _value:Number = 0;
      
      protected var _minimum:Number = 0;
      
      protected var _maximum:Number = 0;
      
      protected var _step:Number = 0;
      
      protected var _page:Number = NaN;
      
      protected var isDragging:Boolean = false;
      
      public var liveDragging:Boolean = true;
      
      protected var _showThumb:Boolean = true;
      
      protected var _thumbOffset:Number = 0;
      
      protected var _minimumPadding:Number = 0;
      
      protected var _maximumPadding:Number = 0;
      
      protected var _trackLayoutMode:String = "single";
      
      protected var _trackScaleMode:String = "directional";
      
      protected var _trackInteractionMode:String = "toValue";
      
      protected var currentRepeatAction:Function;
      
      protected var _repeatTimer:Timer;
      
      protected var _repeatDelay:Number = 0.05;
      
      protected var _minimumTrackFactory:Function;
      
      protected var _customMinimumTrackStyleName:String;
      
      protected var _minimumTrackProperties:PropertyProxy;
      
      protected var _maximumTrackFactory:Function;
      
      protected var _customMaximumTrackStyleName:String;
      
      protected var _maximumTrackProperties:PropertyProxy;
      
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
      
      public function Slider()
      {
         super();
         this.addEventListener("removedFromStage",slider_removedFromStageHandler);
      }
      
      protected static function defaultThumbFactory() : BasicButton
      {
         return new Button();
      }
      
      protected static function defaultMinimumTrackFactory() : BasicButton
      {
         return new Button();
      }
      
      protected static function defaultMaximumTrackFactory() : BasicButton
      {
         return new Button();
      }
      
      override protected function get defaultStyleProvider() : IStyleProvider
      {
         return Slider.globalStyleProvider;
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
         this.invalidate("minimumTrackFactory");
         this.invalidate("maximumTrackFactory");
         this.invalidate("thumbFactory");
      }
      
      public function get value() : Number
      {
         return this._value;
      }
      
      public function set value(newValue:Number) : void
      {
         if(this._step != 0 && newValue != this._maximum && newValue != this._minimum)
         {
            newValue = roundToNearest(newValue - this._minimum,this._step) + this._minimum;
         }
         newValue = clamp(newValue,this._minimum,this._maximum);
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
         if(this._step == value)
         {
            return;
         }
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
      }
      
      public function get showThumb() : Boolean
      {
         return this._showThumb;
      }
      
      public function set showThumb(value:Boolean) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._showThumb === value)
         {
            return;
         }
         this._showThumb = value;
         this.invalidate("styles");
      }
      
      public function get thumbOffset() : Number
      {
         return this._thumbOffset;
      }
      
      public function set thumbOffset(value:Number) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._thumbOffset == value)
         {
            return;
         }
         this._thumbOffset = value;
         this.invalidate("styles");
      }
      
      public function get minimumPadding() : Number
      {
         return this._minimumPadding;
      }
      
      public function set minimumPadding(value:Number) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._minimumPadding == value)
         {
            return;
         }
         this._minimumPadding = value;
         this.invalidate("styles");
      }
      
      public function get maximumPadding() : Number
      {
         return this._maximumPadding;
      }
      
      public function set maximumPadding(value:Number) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._maximumPadding == value)
         {
            return;
         }
         this._maximumPadding = value;
         this.invalidate("styles");
      }
      
      public function get trackLayoutMode() : String
      {
         return this._trackLayoutMode;
      }
      
      public function set trackLayoutMode(value:String) : void
      {
         if(value === "minMax")
         {
            value = "split";
         }
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._trackLayoutMode === value)
         {
            return;
         }
         this._trackLayoutMode = value;
         this.invalidate("styles");
      }
      
      public function get trackScaleMode() : String
      {
         return this._trackScaleMode;
      }
      
      public function set trackScaleMode(value:String) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._trackScaleMode === value)
         {
            return;
         }
         this._trackScaleMode = value;
         this.invalidate("styles");
      }
      
      public function get trackInteractionMode() : String
      {
         return this._trackInteractionMode;
      }
      
      public function set trackInteractionMode(value:String) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         this._trackInteractionMode = value;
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
      
      public function get minimumTrackFactory() : Function
      {
         return this._minimumTrackFactory;
      }
      
      public function set minimumTrackFactory(value:Function) : void
      {
         if(this._minimumTrackFactory == value)
         {
            return;
         }
         this._minimumTrackFactory = value;
         this.invalidate("minimumTrackFactory");
      }
      
      public function get customMinimumTrackStyleName() : String
      {
         return this._customMinimumTrackStyleName;
      }
      
      public function set customMinimumTrackStyleName(value:String) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._customMinimumTrackStyleName === value)
         {
            return;
         }
         this._customMinimumTrackStyleName = value;
         this.invalidate("minimumTrackFactory");
      }
      
      public function get minimumTrackProperties() : Object
      {
         if(!this._minimumTrackProperties)
         {
            this._minimumTrackProperties = new PropertyProxy(childProperties_onChange);
         }
         return this._minimumTrackProperties;
      }
      
      public function set minimumTrackProperties(value:Object) : void
      {
         var newValue:PropertyProxy = null;
         if(this._minimumTrackProperties == value)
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
         if(this._minimumTrackProperties)
         {
            this._minimumTrackProperties.removeOnChangeCallback(childProperties_onChange);
         }
         this._minimumTrackProperties = PropertyProxy(value);
         if(this._minimumTrackProperties)
         {
            this._minimumTrackProperties.addOnChangeCallback(childProperties_onChange);
         }
         this.invalidate("styles");
      }
      
      public function get maximumTrackFactory() : Function
      {
         return this._maximumTrackFactory;
      }
      
      public function set maximumTrackFactory(value:Function) : void
      {
         if(this._maximumTrackFactory == value)
         {
            return;
         }
         this._maximumTrackFactory = value;
         this.invalidate("maximumTrackFactory");
      }
      
      public function get customMaximumTrackStyleName() : String
      {
         return this._customMaximumTrackStyleName;
      }
      
      public function set customMaximumTrackStyleName(value:String) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._customMaximumTrackStyleName === value)
         {
            return;
         }
         this._customMaximumTrackStyleName = value;
         this.invalidate("maximumTrackFactory");
      }
      
      public function get maximumTrackProperties() : Object
      {
         if(!this._maximumTrackProperties)
         {
            this._maximumTrackProperties = new PropertyProxy(childProperties_onChange);
         }
         return this._maximumTrackProperties;
      }
      
      public function set maximumTrackProperties(value:Object) : void
      {
         var newValue:PropertyProxy = null;
         if(this._maximumTrackProperties == value)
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
         if(this._maximumTrackProperties)
         {
            this._maximumTrackProperties.removeOnChangeCallback(childProperties_onChange);
         }
         this._maximumTrackProperties = PropertyProxy(value);
         if(this._maximumTrackProperties)
         {
            this._maximumTrackProperties.addOnChangeCallback(childProperties_onChange);
         }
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
            this._thumbProperties = new PropertyProxy(childProperties_onChange);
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
            this._thumbProperties.removeOnChangeCallback(childProperties_onChange);
         }
         this._thumbProperties = PropertyProxy(value);
         if(this._thumbProperties)
         {
            this._thumbProperties.addOnChangeCallback(childProperties_onChange);
         }
         this.invalidate("styles");
      }
      
      override public function hitTest(local:Point) : DisplayObject
      {
         var result:DisplayObject = super.hitTest(local);
         if(result !== null && this._trackInteractionMode === "toValue")
         {
            return this.thumb;
         }
         return result;
      }
      
      override protected function initialize() : void
      {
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
         var stylesInvalid:Boolean = this.isInvalid("styles");
         var sizeInvalid:Boolean = this.isInvalid("size");
         var stateInvalid:Boolean = this.isInvalid("state");
         var focusInvalid:Boolean = this.isInvalid("focus");
         var layoutInvalid:Boolean = this.isInvalid("layout");
         var thumbFactoryInvalid:Boolean = this.isInvalid("thumbFactory");
         var minimumTrackFactoryInvalid:Boolean = this.isInvalid("minimumTrackFactory");
         var maximumTrackFactoryInvalid:Boolean = this.isInvalid("maximumTrackFactory");
         if(thumbFactoryInvalid)
         {
            this.createThumb();
         }
         if(minimumTrackFactoryInvalid)
         {
            this.createMinimumTrack();
         }
         if(maximumTrackFactoryInvalid || layoutInvalid)
         {
            this.createMaximumTrack();
         }
         if(thumbFactoryInvalid || stylesInvalid)
         {
            this.refreshThumbStyles();
         }
         if(minimumTrackFactoryInvalid || stylesInvalid)
         {
            this.refreshMinimumTrackStyles();
         }
         if((maximumTrackFactoryInvalid || layoutInvalid || stylesInvalid) && this.maximumTrack)
         {
            this.refreshMaximumTrackStyles();
         }
         if(stateInvalid || thumbFactoryInvalid || minimumTrackFactoryInvalid || maximumTrackFactoryInvalid)
         {
            this.refreshEnabled();
         }
         sizeInvalid = this.autoSizeIfNeeded() || sizeInvalid;
         this.layoutChildren();
         if(sizeInvalid || focusInvalid)
         {
            this.refreshFocusIndicator();
         }
      }
      
      protected function autoSizeIfNeeded() : Boolean
      {
         if(this._direction === "vertical")
         {
            return this.measureVertical();
         }
         return this.measureHorizontal();
      }
      
      protected function measureVertical() : Boolean
      {
         var measureMinTrack:IMeasureDisplayObject = null;
         var minTrackMinHeight:Number = NaN;
         var measureMaxTrack:IMeasureDisplayObject = null;
         var measureThumb:IMeasureDisplayObject = null;
         var needsWidth:Boolean = this._explicitWidth !== this._explicitWidth;
         var needsHeight:Boolean = this._explicitHeight !== this._explicitHeight;
         var needsMinWidth:Boolean = this._explicitMinWidth !== this._explicitMinWidth;
         var needsMinHeight:Boolean = this._explicitMinHeight !== this._explicitMinHeight;
         if(!needsWidth && !needsHeight && !needsMinWidth && !needsMinHeight)
         {
            return false;
         }
         var isSingle:Boolean = this._trackLayoutMode === "single";
         if(needsHeight)
         {
            this.minimumTrack.height = this._minimumTrackSkinExplicitHeight;
         }
         else if(isSingle)
         {
            this.minimumTrack.height = this._explicitHeight;
         }
         if(this.minimumTrack is IMeasureDisplayObject)
         {
            measureMinTrack = IMeasureDisplayObject(this.minimumTrack);
            if(needsMinHeight)
            {
               measureMinTrack.minHeight = this._minimumTrackSkinExplicitMinHeight;
            }
            else if(isSingle)
            {
               minTrackMinHeight = this._explicitMinHeight;
               if(this._minimumTrackSkinExplicitMinHeight > minTrackMinHeight)
               {
                  minTrackMinHeight = this._minimumTrackSkinExplicitMinHeight;
               }
               measureMinTrack.minHeight = minTrackMinHeight;
            }
         }
         if(!isSingle)
         {
            if(needsHeight)
            {
               this.maximumTrack.height = this._maximumTrackSkinExplicitHeight;
            }
            if(this.maximumTrack is IMeasureDisplayObject)
            {
               measureMaxTrack = IMeasureDisplayObject(this.maximumTrack);
               if(needsMinHeight)
               {
                  measureMaxTrack.minHeight = this._maximumTrackSkinExplicitMinHeight;
               }
            }
         }
         if(this.minimumTrack is IValidating)
         {
            IValidating(this.minimumTrack).validate();
         }
         if(this.maximumTrack is IValidating)
         {
            IValidating(this.maximumTrack).validate();
         }
         if(this.thumb is IValidating)
         {
            IValidating(this.thumb).validate();
         }
         var newWidth:Number = this._explicitWidth;
         var newHeight:Number = this._explicitHeight;
         var newMinWidth:Number = this._explicitMinWidth;
         var newMinHeight:Number = this._explicitMinHeight;
         if(needsWidth)
         {
            newWidth = this.minimumTrack.width;
            if(!isSingle && this.maximumTrack.width > newWidth)
            {
               newWidth = this.maximumTrack.width;
            }
            if(this.thumb.width > newWidth)
            {
               newWidth = this.thumb.width;
            }
         }
         if(needsHeight)
         {
            newHeight = this.minimumTrack.height;
            if(!isSingle)
            {
               if(this.maximumTrack.height > newHeight)
               {
                  newHeight = this.maximumTrack.height;
               }
               newHeight += this.thumb.height / 2;
            }
         }
         if(needsMinWidth)
         {
            if(measureMinTrack !== null)
            {
               newMinWidth = measureMinTrack.minWidth;
            }
            else
            {
               newMinWidth = this.minimumTrack.width;
            }
            if(!isSingle)
            {
               if(measureMaxTrack !== null)
               {
                  if(measureMaxTrack.minWidth > newMinWidth)
                  {
                     newMinWidth = measureMaxTrack.minWidth;
                  }
               }
               else if(this.maximumTrack.width > newMinWidth)
               {
                  newMinWidth = this.maximumTrack.width;
               }
            }
            if(this.thumb is IMeasureDisplayObject)
            {
               measureThumb = IMeasureDisplayObject(this.thumb);
               if(measureThumb.minWidth > newMinWidth)
               {
                  newMinWidth = measureThumb.minWidth;
               }
            }
            else if(this.thumb.width > newMinWidth)
            {
               newMinWidth = this.thumb.width;
            }
         }
         if(needsMinHeight)
         {
            if(measureMinTrack !== null)
            {
               newMinHeight = measureMinTrack.minHeight;
            }
            else
            {
               newMinHeight = this.minimumTrack.height;
            }
            if(!isSingle)
            {
               if(measureMaxTrack !== null)
               {
                  if(measureMaxTrack.minHeight > newMinHeight)
                  {
                     newMinHeight = measureMaxTrack.minHeight;
                  }
               }
               else
               {
                  newMinHeight = this.maximumTrack.height;
               }
               if(this.thumb is IMeasureDisplayObject)
               {
                  newMinHeight += IMeasureDisplayObject(this.thumb).minHeight / 2;
               }
               else
               {
                  newMinHeight += this.thumb.height / 2;
               }
            }
         }
         return this.saveMeasurements(newWidth,newHeight,newMinWidth,newMinHeight);
      }
      
      protected function measureHorizontal() : Boolean
      {
         var measureMinTrack:IMeasureDisplayObject = null;
         var minTrackMinWidth:Number = NaN;
         var measureMaxTrack:IMeasureDisplayObject = null;
         var measureThumb:IMeasureDisplayObject = null;
         var needsWidth:Boolean = this._explicitWidth !== this._explicitWidth;
         var needsHeight:Boolean = this._explicitHeight !== this._explicitHeight;
         var needsMinWidth:Boolean = this._explicitMinWidth !== this._explicitMinWidth;
         var needsMinHeight:Boolean = this._explicitMinHeight !== this._explicitMinHeight;
         if(!needsWidth && !needsHeight && !needsMinWidth && !needsMinHeight)
         {
            return false;
         }
         var isSingle:Boolean = this._trackLayoutMode === "single";
         if(needsWidth)
         {
            this.minimumTrack.width = this._minimumTrackSkinExplicitWidth;
         }
         else if(isSingle)
         {
            this.minimumTrack.width = this._explicitWidth;
         }
         if(this.minimumTrack is IMeasureDisplayObject)
         {
            measureMinTrack = IMeasureDisplayObject(this.minimumTrack);
            if(needsMinWidth)
            {
               measureMinTrack.minWidth = this._minimumTrackSkinExplicitMinWidth;
            }
            else if(isSingle)
            {
               minTrackMinWidth = this._explicitMinWidth;
               if(this._minimumTrackSkinExplicitMinWidth > minTrackMinWidth)
               {
                  minTrackMinWidth = this._minimumTrackSkinExplicitMinWidth;
               }
               measureMinTrack.minWidth = minTrackMinWidth;
            }
         }
         if(!isSingle)
         {
            if(needsWidth)
            {
               this.maximumTrack.width = this._maximumTrackSkinExplicitWidth;
            }
            if(this.maximumTrack is IMeasureDisplayObject)
            {
               measureMaxTrack = IMeasureDisplayObject(this.maximumTrack);
               if(needsMinWidth)
               {
                  measureMaxTrack.minWidth = this._maximumTrackSkinExplicitMinWidth;
               }
            }
         }
         if(this.minimumTrack is IValidating)
         {
            IValidating(this.minimumTrack).validate();
         }
         if(this.maximumTrack is IValidating)
         {
            IValidating(this.maximumTrack).validate();
         }
         if(this.thumb is IValidating)
         {
            IValidating(this.thumb).validate();
         }
         var newWidth:Number = this._explicitWidth;
         var newHeight:Number = this._explicitHeight;
         var newMinWidth:Number = this._explicitMinWidth;
         var newMinHeight:Number = this._explicitMinHeight;
         if(needsWidth)
         {
            newWidth = this.minimumTrack.width;
            if(!isSingle)
            {
               if(this.maximumTrack.width > newWidth)
               {
                  newWidth = this.maximumTrack.width;
               }
               newWidth += this.thumb.width / 2;
            }
         }
         if(needsHeight)
         {
            newHeight = this.minimumTrack.height;
            if(!isSingle && this.maximumTrack.height > newHeight)
            {
               newHeight = this.maximumTrack.height;
            }
            if(this.thumb.height > newHeight)
            {
               newHeight = this.thumb.height;
            }
         }
         if(needsMinWidth)
         {
            if(measureMinTrack !== null)
            {
               newMinWidth = measureMinTrack.minWidth;
            }
            else
            {
               newMinWidth = this.minimumTrack.width;
            }
            if(!isSingle)
            {
               if(measureMaxTrack !== null)
               {
                  if(measureMaxTrack.minWidth > newMinWidth)
                  {
                     newMinWidth = measureMaxTrack.minWidth;
                  }
               }
               else if(this.maximumTrack.width > newMinWidth)
               {
                  newMinWidth = this.maximumTrack.width;
               }
               if(this.thumb is IMeasureDisplayObject)
               {
                  newMinWidth += IMeasureDisplayObject(this.thumb).minWidth / 2;
               }
               else
               {
                  newMinWidth += this.thumb.width / 2;
               }
            }
         }
         if(needsMinHeight)
         {
            if(measureMinTrack !== null)
            {
               newMinHeight = measureMinTrack.minHeight;
            }
            else
            {
               newMinHeight = this.minimumTrack.height;
            }
            if(!isSingle)
            {
               if(measureMaxTrack !== null)
               {
                  if(measureMaxTrack.minHeight > newMinHeight)
                  {
                     newMinHeight = measureMaxTrack.minHeight;
                  }
               }
               else if(this.maximumTrack.height > newMinHeight)
               {
                  newMinHeight = this.maximumTrack.height;
               }
            }
            if(this.thumb is IMeasureDisplayObject)
            {
               measureThumb = IMeasureDisplayObject(this.thumb);
               if(measureThumb.minHeight > newMinHeight)
               {
                  newMinHeight = measureThumb.minHeight;
               }
            }
            else if(this.thumb.height > newMinHeight)
            {
               newMinHeight = this.thumb.height;
            }
         }
         return this.saveMeasurements(newWidth,newHeight,newMinWidth,newMinHeight);
      }
      
      protected function createThumb() : void
      {
         if(this.thumb)
         {
            this.thumb.removeFromParent(true);
            this.thumb = null;
         }
         var factory:Function = this._thumbFactory ?? defaultThumbFactory;
         var thumbStyleName:String = this._customThumbStyleName ?? this.thumbStyleName;
         var thumb:BasicButton = BasicButton(factory());
         thumb.styleNameList.add(thumbStyleName);
         thumb.keepDownStateOnRollOut = true;
         thumb.addEventListener("touch",thumb_touchHandler);
         this.addChild(thumb);
         this.thumb = thumb;
      }
      
      protected function createMinimumTrack() : void
      {
         var measureMinTrack:IMeasureDisplayObject = null;
         if(this.minimumTrack)
         {
            this.minimumTrack.removeFromParent(true);
            this.minimumTrack = null;
         }
         var factory:Function = this._minimumTrackFactory ?? defaultMinimumTrackFactory;
         var minimumTrackStyleName:String = this._customMinimumTrackStyleName ?? this.minimumTrackStyleName;
         var minimumTrack:BasicButton = BasicButton(factory());
         minimumTrack.styleNameList.add(minimumTrackStyleName);
         minimumTrack.keepDownStateOnRollOut = true;
         minimumTrack.addEventListener("touch",track_touchHandler);
         this.addChildAt(minimumTrack,0);
         this.minimumTrack = minimumTrack;
         if(this.minimumTrack is IFeathersControl)
         {
            IFeathersControl(this.minimumTrack).initializeNow();
         }
         if(this.minimumTrack is IMeasureDisplayObject)
         {
            measureMinTrack = IMeasureDisplayObject(this.minimumTrack);
            this._minimumTrackSkinExplicitWidth = measureMinTrack.explicitWidth;
            this._minimumTrackSkinExplicitHeight = measureMinTrack.explicitHeight;
            this._minimumTrackSkinExplicitMinWidth = measureMinTrack.explicitMinWidth;
            this._minimumTrackSkinExplicitMinHeight = measureMinTrack.explicitMinHeight;
         }
         else
         {
            this._minimumTrackSkinExplicitWidth = this.minimumTrack.width;
            this._minimumTrackSkinExplicitHeight = this.minimumTrack.height;
            this._minimumTrackSkinExplicitMinWidth = this._minimumTrackSkinExplicitWidth;
            this._minimumTrackSkinExplicitMinHeight = this._minimumTrackSkinExplicitHeight;
         }
      }
      
      protected function createMaximumTrack() : void
      {
         var measureMaxTrack:IMeasureDisplayObject = null;
         if(this.maximumTrack !== null)
         {
            this.maximumTrack.removeFromParent(true);
            this.maximumTrack = null;
         }
         if(this._trackLayoutMode === "single")
         {
            return;
         }
         var factory:Function = this._maximumTrackFactory ?? defaultMaximumTrackFactory;
         var maximumTrackStyleName:String = this._customMaximumTrackStyleName ?? this.maximumTrackStyleName;
         var maximumTrack:BasicButton = BasicButton(factory());
         maximumTrack.styleNameList.add(maximumTrackStyleName);
         maximumTrack.keepDownStateOnRollOut = true;
         maximumTrack.addEventListener("touch",track_touchHandler);
         this.addChildAt(maximumTrack,1);
         this.maximumTrack = maximumTrack;
         if(this.maximumTrack is IFeathersControl)
         {
            IFeathersControl(this.maximumTrack).initializeNow();
         }
         if(this.maximumTrack is IMeasureDisplayObject)
         {
            measureMaxTrack = IMeasureDisplayObject(this.maximumTrack);
            this._maximumTrackSkinExplicitWidth = measureMaxTrack.explicitWidth;
            this._maximumTrackSkinExplicitHeight = measureMaxTrack.explicitHeight;
            this._maximumTrackSkinExplicitMinWidth = measureMaxTrack.explicitMinWidth;
            this._maximumTrackSkinExplicitMinHeight = measureMaxTrack.explicitMinHeight;
         }
         else
         {
            this._maximumTrackSkinExplicitWidth = this.maximumTrack.width;
            this._maximumTrackSkinExplicitHeight = this.maximumTrack.height;
            this._maximumTrackSkinExplicitMinWidth = this._maximumTrackSkinExplicitWidth;
            this._maximumTrackSkinExplicitMinHeight = this._maximumTrackSkinExplicitHeight;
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
         this.thumb.visible = this._showThumb;
      }
      
      protected function refreshMinimumTrackStyles() : void
      {
         var propertyValue:Object = null;
         for(var propertyName:String in this._minimumTrackProperties)
         {
            propertyValue = this._minimumTrackProperties[propertyName];
            this.minimumTrack[propertyName] = propertyValue;
         }
      }
      
      protected function refreshMaximumTrackStyles() : void
      {
         var propertyValue:Object = null;
         if(!this.maximumTrack)
         {
            return;
         }
         for(var propertyName:String in this._maximumTrackProperties)
         {
            propertyValue = this._maximumTrackProperties[propertyName];
            this.maximumTrack[propertyName] = propertyValue;
         }
      }
      
      protected function refreshEnabled() : void
      {
         if(this.thumb is IFeathersControl)
         {
            IFeathersControl(this.thumb).isEnabled = this._isEnabled;
         }
         if(this.minimumTrack is IFeathersControl)
         {
            IFeathersControl(this.minimumTrack).isEnabled = this._isEnabled;
         }
         if(this.maximumTrack is IFeathersControl)
         {
            IFeathersControl(this.maximumTrack).isEnabled = this._isEnabled;
         }
      }
      
      protected function layoutChildren() : void
      {
         this.layoutThumb();
         if(this._trackLayoutMode == "split")
         {
            this.layoutTrackWithMinMax();
         }
         else
         {
            this.layoutTrackWithSingle();
         }
      }
      
      protected function layoutThumb() : void
      {
         var percentage:Number = NaN;
         var trackScrollableHeight:Number = NaN;
         var trackScrollableWidth:Number = NaN;
         if(this.thumb is IValidating)
         {
            IValidating(this.thumb).validate();
         }
         if(this._minimum == this._maximum)
         {
            percentage = 1;
         }
         else
         {
            percentage = (this._value - this._minimum) / (this._maximum - this._minimum);
            if(percentage < 0)
            {
               percentage = 0;
            }
            else if(percentage > 1)
            {
               percentage = 1;
            }
         }
         if(this._direction == "vertical")
         {
            trackScrollableHeight = this.actualHeight - this.thumb.height - this._minimumPadding - this._maximumPadding;
            this.thumb.x = Math.round((this.actualWidth - this.thumb.width) / 2) + this._thumbOffset;
            this.thumb.y = Math.round(this._maximumPadding + trackScrollableHeight * (1 - percentage));
         }
         else
         {
            trackScrollableWidth = this.actualWidth - this.thumb.width - this._minimumPadding - this._maximumPadding;
            this.thumb.x = Math.round(this._minimumPadding + trackScrollableWidth * percentage);
            this.thumb.y = Math.round((this.actualHeight - this.thumb.height) / 2) + this._thumbOffset;
         }
      }
      
      protected function layoutTrackWithMinMax() : void
      {
         var maximumTrackHeight:Number = NaN;
         var minimumTrackWidth:Number = NaN;
         if(this._direction === "vertical")
         {
            maximumTrackHeight = Math.round(this.thumb.y + this.thumb.height / 2);
            this.maximumTrack.y = 0;
            this.maximumTrack.height = maximumTrackHeight;
            this.minimumTrack.y = maximumTrackHeight;
            this.minimumTrack.height = this.actualHeight - maximumTrackHeight;
            if(this._trackScaleMode === "exactFit")
            {
               this.maximumTrack.x = 0;
               this.maximumTrack.width = this.actualWidth;
               this.minimumTrack.x = 0;
               this.minimumTrack.width = this.actualWidth;
            }
            else
            {
               this.maximumTrack.width = this._maximumTrackSkinExplicitWidth;
               this.minimumTrack.width = this._minimumTrackSkinExplicitWidth;
            }
            if(this.minimumTrack is IValidating)
            {
               IValidating(this.minimumTrack).validate();
            }
            if(this.maximumTrack is IValidating)
            {
               IValidating(this.maximumTrack).validate();
            }
            if(this._trackScaleMode === "directional")
            {
               this.maximumTrack.x = Math.round((this.actualWidth - this.maximumTrack.width) / 2);
               this.minimumTrack.x = Math.round((this.actualWidth - this.minimumTrack.width) / 2);
            }
         }
         else
         {
            minimumTrackWidth = Math.round(this.thumb.x + this.thumb.width / 2);
            this.minimumTrack.x = 0;
            this.minimumTrack.width = minimumTrackWidth;
            this.maximumTrack.x = minimumTrackWidth;
            this.maximumTrack.width = this.actualWidth - minimumTrackWidth;
            if(this._trackScaleMode === "exactFit")
            {
               this.minimumTrack.y = 0;
               this.minimumTrack.height = this.actualHeight;
               this.maximumTrack.y = 0;
               this.maximumTrack.height = this.actualHeight;
            }
            else
            {
               this.minimumTrack.height = this._minimumTrackSkinExplicitHeight;
               this.maximumTrack.height = this._maximumTrackSkinExplicitHeight;
            }
            if(this.minimumTrack is IValidating)
            {
               IValidating(this.minimumTrack).validate();
            }
            if(this.maximumTrack is IValidating)
            {
               IValidating(this.maximumTrack).validate();
            }
            if(this._trackScaleMode === "directional")
            {
               this.minimumTrack.y = Math.round((this.actualHeight - this.minimumTrack.height) / 2);
               this.maximumTrack.y = Math.round((this.actualHeight - this.maximumTrack.height) / 2);
            }
         }
      }
      
      protected function layoutTrackWithSingle() : void
      {
         if(this._direction === "vertical")
         {
            this.minimumTrack.y = 0;
            this.minimumTrack.height = this.actualHeight;
            if(this._trackScaleMode === "exactFit")
            {
               this.minimumTrack.x = 0;
               this.minimumTrack.width = this.actualWidth;
            }
            else
            {
               this.minimumTrack.width = this._minimumTrackSkinExplicitWidth;
            }
            if(this.minimumTrack is IValidating)
            {
               IValidating(this.minimumTrack).validate();
            }
            if(this._trackScaleMode === "directional")
            {
               this.minimumTrack.x = Math.round((this.actualWidth - this.minimumTrack.width) / 2);
            }
         }
         else
         {
            this.minimumTrack.x = 0;
            this.minimumTrack.width = this.actualWidth;
            if(this._trackScaleMode === "exactFit")
            {
               this.minimumTrack.y = 0;
               this.minimumTrack.height = this.actualHeight;
            }
            else
            {
               this.minimumTrack.height = this._minimumTrackSkinExplicitHeight;
            }
            if(this.minimumTrack is IValidating)
            {
               IValidating(this.minimumTrack).validate();
            }
            if(this._trackScaleMode === "directional")
            {
               this.minimumTrack.y = Math.round((this.actualHeight - this.minimumTrack.height) / 2);
            }
         }
      }
      
      protected function locationToValue(location:Point) : Number
      {
         var percentage:Number = NaN;
         var trackScrollableHeight:Number = NaN;
         var yOffset:Number = NaN;
         var yPosition:Number = NaN;
         var trackScrollableWidth:Number = NaN;
         var xOffset:Number = NaN;
         var xPosition:Number = NaN;
         if(this._direction == "vertical")
         {
            trackScrollableHeight = this.actualHeight - this.thumb.height - this._minimumPadding - this._maximumPadding;
            yOffset = location.y - this._touchStartY - this._maximumPadding;
            yPosition = Math.min(Math.max(0,this._thumbStartY + yOffset),trackScrollableHeight);
            percentage = 1 - yPosition / trackScrollableHeight;
         }
         else
         {
            trackScrollableWidth = this.actualWidth - this.thumb.width - this._minimumPadding - this._maximumPadding;
            xOffset = location.x - this._touchStartX - this._minimumPadding;
            xPosition = Math.min(Math.max(0,this._thumbStartX + xOffset),trackScrollableWidth);
            percentage = xPosition / trackScrollableWidth;
         }
         return this._minimum + percentage * (this._maximum - this._minimum);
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
      
      protected function adjustPage() : void
      {
         var newValue:Number = NaN;
         var page:Number = this._page;
         if(page !== page)
         {
            page = this._step;
         }
         if(this._touchValue < this._pageStartValue)
         {
            newValue = Math.max(this._touchValue,this._value - page);
            if(this._step != 0 && newValue != this._maximum && newValue != this._minimum)
            {
               newValue = roundDownToNearest(newValue,this._step);
            }
            this.value = newValue;
         }
         else if(this._touchValue > this._pageStartValue)
         {
            newValue = Math.min(this._touchValue,this._value + page);
            if(this._step != 0 && newValue != this._maximum && newValue != this._minimum)
            {
               newValue = roundUpToNearest(newValue,this._step);
            }
            this.value = newValue;
         }
      }
      
      protected function childProperties_onChange(proxy:PropertyProxy, name:Object) : void
      {
         this.invalidate("styles");
      }
      
      protected function slider_removedFromStageHandler(event:Event) : void
      {
         this._touchPointID = -1;
         var wasDragging:Boolean = this.isDragging;
         this.isDragging = false;
         if(wasDragging && !this.liveDragging)
         {
            this.dispatchEventWith("change");
         }
      }
      
      override protected function focusInHandler(event:Event) : void
      {
         super.focusInHandler(event);
         this.stage.addEventListener("keyDown",stage_keyDownHandler);
      }
      
      override protected function focusOutHandler(event:Event) : void
      {
         super.focusOutHandler(event);
         this.stage.removeEventListener("keyDown",stage_keyDownHandler);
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
         var track:DisplayObject = DisplayObject(event.currentTarget);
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
               if(!this._showThumb || this._trackInteractionMode !== "byPage")
               {
                  this.value = this._touchValue;
               }
            }
            else if(touch.phase === "ended")
            {
               if(this._repeatTimer !== null)
               {
                  this._repeatTimer.stop();
               }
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
            touch = event.getTouch(track,"began");
            if(touch === null)
            {
               return;
            }
            location = touch.getLocation(this,Pool.getPoint());
            this._touchPointID = touch.id;
            if(this._direction == "vertical")
            {
               this._thumbStartX = location.x;
               this._thumbStartY = Math.min(this.actualHeight - this.thumb.height,Math.max(0,location.y - this.thumb.height / 2));
            }
            else
            {
               this._thumbStartX = Math.min(this.actualWidth - this.thumb.width,Math.max(0,location.x - this.thumb.width / 2));
               this._thumbStartY = location.y;
            }
            this._touchStartX = location.x;
            this._touchStartY = location.y;
            this._touchValue = this.locationToValue(location);
            Pool.putPoint(location);
            this._pageStartValue = this._value;
            this.isDragging = true;
            this.dispatchEventWith("beginInteraction");
            if(this._showThumb && this._trackInteractionMode === "byPage")
            {
               this.adjustPage();
               this.startRepeatTimer(this.adjustPage);
            }
            else
            {
               this.value = this._touchValue;
            }
         }
      }
      
      protected function thumb_touchHandler(event:TouchEvent) : void
      {
         var touch:Touch = null;
         var location:Point = null;
         var exclusiveTouch:ExclusiveTouch = null;
         var claim:DisplayObject = null;
         if(!this._isEnabled)
         {
            this._touchPointID = -1;
            return;
         }
         if(this._trackInteractionMode === "toValue")
         {
            touch = event.getTouch(this.thumb,null,this._touchPointID);
            if(touch !== null)
            {
               location = touch.getLocation(this.thumb,Pool.getPoint());
               if(this.thumb.hitTest(location) === null)
               {
                  Pool.putPoint(location);
                  this.track_touchHandler(event);
                  return;
               }
               Pool.putPoint(location);
            }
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
               exclusiveTouch = ExclusiveTouch.forStage(this.stage);
               claim = exclusiveTouch.getClaim(this._touchPointID);
               if(claim != this)
               {
                  if(claim)
                  {
                     return;
                  }
                  exclusiveTouch.claimTouch(this._touchPointID,this);
               }
               location = touch.getLocation(this,Pool.getPoint());
               this.value = this.locationToValue(location);
               Pool.putPoint(location);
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
      
      protected function stage_keyDownHandler(event:KeyboardEvent) : void
      {
         if(event.keyCode == 36)
         {
            event.preventDefault();
            this.value = this._minimum;
            return;
         }
         if(event.keyCode == 35)
         {
            event.preventDefault();
            this.value = this._maximum;
            return;
         }
         var page:Number = this._page;
         if(page !== page)
         {
            page = this._step;
         }
         if(this._direction == "vertical")
         {
            if(event.keyCode == 38)
            {
               event.preventDefault();
               if(event.shiftKey)
               {
                  this.value += page;
               }
               else
               {
                  this.value += this._step;
               }
            }
            else if(event.keyCode == 40)
            {
               event.preventDefault();
               if(event.shiftKey)
               {
                  this.value -= page;
               }
               else
               {
                  this.value -= this._step;
               }
            }
         }
         else if(event.keyCode == 37)
         {
            event.preventDefault();
            if(event.shiftKey)
            {
               this.value -= page;
            }
            else
            {
               this.value -= this._step;
            }
         }
         else if(event.keyCode == 39)
         {
            event.preventDefault();
            if(event.shiftKey)
            {
               this.value += page;
            }
            else
            {
               this.value += this._step;
            }
         }
      }
      
      protected function repeatTimer_timerHandler(event:TimerEvent) : void
      {
         var exclusiveTouch:ExclusiveTouch = ExclusiveTouch.forStage(this.stage);
         var claim:DisplayObject = exclusiveTouch.getClaim(this._touchPointID);
         if(claim && claim != this)
         {
            return;
         }
         if(this._repeatTimer.currentCount < 5)
         {
            return;
         }
         this.currentRepeatAction();
      }
   }
}

