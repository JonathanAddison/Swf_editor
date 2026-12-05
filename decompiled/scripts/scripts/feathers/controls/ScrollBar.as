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
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   import starling.utils.Pool;
   
   public class ScrollBar extends FeathersControl implements IDirectionalScrollBar
   {
      
      protected static const INVALIDATION_FLAG_THUMB_FACTORY:String = "thumbFactory";
      
      protected static const INVALIDATION_FLAG_MINIMUM_TRACK_FACTORY:String = "minimumTrackFactory";
      
      protected static const INVALIDATION_FLAG_MAXIMUM_TRACK_FACTORY:String = "maximumTrackFactory";
      
      protected static const INVALIDATION_FLAG_DECREMENT_BUTTON_FACTORY:String = "decrementButtonFactory";
      
      protected static const INVALIDATION_FLAG_INCREMENT_BUTTON_FACTORY:String = "incrementButtonFactory";
      
      public static const DIRECTION_HORIZONTAL:String = "horizontal";
      
      public static const DIRECTION_VERTICAL:String = "vertical";
      
      public static const TRACK_LAYOUT_MODE_SINGLE:String = "single";
      
      public static const TRACK_LAYOUT_MODE_MIN_MAX:String = "minMax";
      
      public static const DEFAULT_CHILD_STYLE_NAME_MINIMUM_TRACK:String = "feathers-scroll-bar-minimum-track";
      
      public static const DEFAULT_CHILD_STYLE_NAME_MAXIMUM_TRACK:String = "feathers-scroll-bar-maximum-track";
      
      public static const DEFAULT_CHILD_STYLE_NAME_THUMB:String = "feathers-scroll-bar-thumb";
      
      public static const DEFAULT_CHILD_STYLE_NAME_DECREMENT_BUTTON:String = "feathers-scroll-bar-decrement-button";
      
      public static const DEFAULT_CHILD_STYLE_NAME_INCREMENT_BUTTON:String = "feathers-scroll-bar-increment-button";
      
      public static var globalStyleProvider:IStyleProvider;
      
      protected var minimumTrackStyleName:String = "feathers-scroll-bar-minimum-track";
      
      protected var maximumTrackStyleName:String = "feathers-scroll-bar-maximum-track";
      
      protected var thumbStyleName:String = "feathers-scroll-bar-thumb";
      
      protected var decrementButtonStyleName:String = "feathers-scroll-bar-decrement-button";
      
      protected var incrementButtonStyleName:String = "feathers-scroll-bar-increment-button";
      
      protected var thumbOriginalWidth:Number = NaN;
      
      protected var thumbOriginalHeight:Number = NaN;
      
      protected var minimumTrackOriginalWidth:Number = NaN;
      
      protected var minimumTrackOriginalHeight:Number = NaN;
      
      protected var maximumTrackOriginalWidth:Number = NaN;
      
      protected var maximumTrackOriginalHeight:Number = NaN;
      
      protected var decrementButton:BasicButton;
      
      protected var incrementButton:BasicButton;
      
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
      
      protected var _trackLayoutMode:String = "single";
      
      protected var _minimumTrackFactory:Function;
      
      protected var _customMinimumTrackStyleName:String;
      
      protected var _minimumTrackProperties:PropertyProxy;
      
      protected var _maximumTrackFactory:Function;
      
      protected var _customMaximumTrackStyleName:String;
      
      protected var _maximumTrackProperties:PropertyProxy;
      
      protected var _thumbFactory:Function;
      
      protected var _customThumbStyleName:String;
      
      protected var _thumbProperties:PropertyProxy;
      
      protected var _decrementButtonFactory:Function;
      
      protected var _customDecrementButtonStyleName:String;
      
      protected var _decrementButtonProperties:PropertyProxy;
      
      protected var _incrementButtonFactory:Function;
      
      protected var _customIncrementButtonStyleName:String;
      
      protected var _incrementButtonProperties:PropertyProxy;
      
      protected var _touchPointID:int = -1;
      
      protected var _touchStartX:Number = NaN;
      
      protected var _touchStartY:Number = NaN;
      
      protected var _thumbStartX:Number = NaN;
      
      protected var _thumbStartY:Number = NaN;
      
      protected var _pageStartValue:Number;
      
      protected var _touchValue:Number;
      
      public function ScrollBar()
      {
         super();
         this.addEventListener("removedFromStage",removedFromStageHandler);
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
      
      protected static function defaultDecrementButtonFactory() : BasicButton
      {
         return new Button();
      }
      
      protected static function defaultIncrementButtonFactory() : BasicButton
      {
         return new Button();
      }
      
      override protected function get defaultStyleProvider() : IStyleProvider
      {
         return ScrollBar.globalStyleProvider;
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
         this.invalidate("decrementButtonFactory");
         this.invalidate("incrementButtonFactory");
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
         this.invalidate("layout");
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
            this._minimumTrackProperties = new PropertyProxy(minimumTrackProperties_onChange);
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
            this._minimumTrackProperties.removeOnChangeCallback(minimumTrackProperties_onChange);
         }
         this._minimumTrackProperties = PropertyProxy(value);
         if(this._minimumTrackProperties)
         {
            this._minimumTrackProperties.addOnChangeCallback(minimumTrackProperties_onChange);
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
            this._maximumTrackProperties = new PropertyProxy(maximumTrackProperties_onChange);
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
            this._maximumTrackProperties.removeOnChangeCallback(maximumTrackProperties_onChange);
         }
         this._maximumTrackProperties = PropertyProxy(value);
         if(this._maximumTrackProperties)
         {
            this._maximumTrackProperties.addOnChangeCallback(maximumTrackProperties_onChange);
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
      
      public function get decrementButtonFactory() : Function
      {
         return this._decrementButtonFactory;
      }
      
      public function set decrementButtonFactory(value:Function) : void
      {
         if(this._decrementButtonFactory == value)
         {
            return;
         }
         this._decrementButtonFactory = value;
         this.invalidate("decrementButtonFactory");
      }
      
      public function get customDecrementButtonStyleName() : String
      {
         return this._customDecrementButtonStyleName;
      }
      
      public function set customDecrementButtonStyleName(value:String) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._customDecrementButtonStyleName === value)
         {
            return;
         }
         this._customDecrementButtonStyleName = value;
         this.invalidate("decrementButtonFactory");
      }
      
      public function get decrementButtonProperties() : Object
      {
         if(!this._decrementButtonProperties)
         {
            this._decrementButtonProperties = new PropertyProxy(decrementButtonProperties_onChange);
         }
         return this._decrementButtonProperties;
      }
      
      public function set decrementButtonProperties(value:Object) : void
      {
         var newValue:PropertyProxy = null;
         if(this._decrementButtonProperties == value)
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
         if(this._decrementButtonProperties)
         {
            this._decrementButtonProperties.removeOnChangeCallback(decrementButtonProperties_onChange);
         }
         this._decrementButtonProperties = PropertyProxy(value);
         if(this._decrementButtonProperties)
         {
            this._decrementButtonProperties.addOnChangeCallback(decrementButtonProperties_onChange);
         }
         this.invalidate("styles");
      }
      
      public function get incrementButtonFactory() : Function
      {
         return this._incrementButtonFactory;
      }
      
      public function set incrementButtonFactory(value:Function) : void
      {
         if(this._incrementButtonFactory == value)
         {
            return;
         }
         this._incrementButtonFactory = value;
         this.invalidate("incrementButtonFactory");
      }
      
      public function get customIncrementButtonStyleName() : String
      {
         return this._customIncrementButtonStyleName;
      }
      
      public function set customIncrementButtonStyleName(value:String) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._customIncrementButtonStyleName === value)
         {
            return;
         }
         this._customIncrementButtonStyleName = value;
         this.invalidate("incrementButtonFactory");
      }
      
      public function get incrementButtonProperties() : Object
      {
         if(!this._incrementButtonProperties)
         {
            this._incrementButtonProperties = new PropertyProxy(incrementButtonProperties_onChange);
         }
         return this._incrementButtonProperties;
      }
      
      public function set incrementButtonProperties(value:Object) : void
      {
         var newValue:PropertyProxy = null;
         if(this._incrementButtonProperties == value)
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
         if(this._incrementButtonProperties)
         {
            this._incrementButtonProperties.removeOnChangeCallback(incrementButtonProperties_onChange);
         }
         this._incrementButtonProperties = PropertyProxy(value);
         if(this._incrementButtonProperties)
         {
            this._incrementButtonProperties.addOnChangeCallback(incrementButtonProperties_onChange);
         }
         this.invalidate("styles");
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
         var dataInvalid:Boolean = this.isInvalid("data");
         var stylesInvalid:Boolean = this.isInvalid("styles");
         var sizeInvalid:Boolean = this.isInvalid("size");
         var stateInvalid:Boolean = this.isInvalid("state");
         var layoutInvalid:Boolean = this.isInvalid("layout");
         var thumbFactoryInvalid:Boolean = this.isInvalid("thumbFactory");
         var minimumTrackFactoryInvalid:Boolean = this.isInvalid("minimumTrackFactory");
         var maximumTrackFactoryInvalid:Boolean = this.isInvalid("maximumTrackFactory");
         var incrementButtonFactoryInvalid:Boolean = this.isInvalid("incrementButtonFactory");
         var decrementButtonFactoryInvalid:Boolean = this.isInvalid("decrementButtonFactory");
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
         if(decrementButtonFactoryInvalid)
         {
            this.createDecrementButton();
         }
         if(incrementButtonFactoryInvalid)
         {
            this.createIncrementButton();
         }
         if(thumbFactoryInvalid || stylesInvalid)
         {
            this.refreshThumbStyles();
         }
         if(minimumTrackFactoryInvalid || stylesInvalid)
         {
            this.refreshMinimumTrackStyles();
         }
         if((maximumTrackFactoryInvalid || stylesInvalid || layoutInvalid) && this.maximumTrack)
         {
            this.refreshMaximumTrackStyles();
         }
         if(decrementButtonFactoryInvalid || stylesInvalid)
         {
            this.refreshDecrementButtonStyles();
         }
         if(incrementButtonFactoryInvalid || stylesInvalid)
         {
            this.refreshIncrementButtonStyles();
         }
         if(dataInvalid || stateInvalid || thumbFactoryInvalid || minimumTrackFactoryInvalid || maximumTrackFactoryInvalid || decrementButtonFactoryInvalid || incrementButtonFactoryInvalid)
         {
            this.refreshEnabled();
         }
         sizeInvalid = this.autoSizeIfNeeded() || sizeInvalid;
         this.layout();
      }
      
      protected function autoSizeIfNeeded() : Boolean
      {
         if(this._direction === "vertical")
         {
            return this.measureVertical();
         }
         return this.measureHorizontal();
      }
      
      protected function measureHorizontal() : Boolean
      {
         var measureMinTrack:IMeasureDisplayObject = null;
         var minTrackMinWidth:Number = NaN;
         var measureMaxTrack:IMeasureDisplayObject = null;
         var measureThumb:IMeasureDisplayObject = null;
         var measureDecrementButton:IMeasureDisplayObject = null;
         var measureIncrementButton:IMeasureDisplayObject = null;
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
         if(this.decrementButton is IValidating)
         {
            IValidating(this.decrementButton).validate();
         }
         if(this.incrementButton is IValidating)
         {
            IValidating(this.incrementButton).validate();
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
               newWidth += this.maximumTrack.width;
            }
            newWidth += this.decrementButton.width + this.incrementButton.width;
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
            if(this.decrementButton.height > newHeight)
            {
               newHeight = this.decrementButton.height;
            }
            if(this.incrementButton.height > newHeight)
            {
               newHeight = this.incrementButton.height;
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
                  newMinWidth += measureMaxTrack.minWidth;
               }
               else if(this.maximumTrack.width > newMinWidth)
               {
                  newMinWidth += this.maximumTrack.width;
               }
            }
            if(this.decrementButton is IMeasureDisplayObject)
            {
               newMinWidth += IMeasureDisplayObject(this.decrementButton).minWidth;
            }
            else
            {
               newMinWidth += this.decrementButton.width;
            }
            if(this.incrementButton is IMeasureDisplayObject)
            {
               newMinWidth += IMeasureDisplayObject(this.incrementButton).minWidth;
            }
            else
            {
               newMinWidth += this.incrementButton.width;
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
            if(this.decrementButton is IMeasureDisplayObject)
            {
               measureDecrementButton = IMeasureDisplayObject(this.decrementButton);
               if(measureDecrementButton.minHeight > newMinHeight)
               {
                  newMinHeight = measureDecrementButton.minHeight;
               }
            }
            else if(this.decrementButton.height > newMinHeight)
            {
               newMinHeight = this.decrementButton.height;
            }
            if(this.incrementButton is IMeasureDisplayObject)
            {
               measureIncrementButton = IMeasureDisplayObject(this.incrementButton);
               if(measureIncrementButton.minHeight > newMinHeight)
               {
                  newMinHeight = measureIncrementButton.minHeight;
               }
            }
            else if(this.incrementButton.height > newMinHeight)
            {
               newMinHeight = this.incrementButton.height;
            }
         }
         return this.saveMeasurements(newWidth,newHeight,newMinWidth,newMinHeight);
      }
      
      protected function measureVertical() : Boolean
      {
         var measureMinTrack:IMeasureDisplayObject = null;
         var minTrackMinHeight:Number = NaN;
         var measureMaxTrack:IMeasureDisplayObject = null;
         var measureThumb:IMeasureDisplayObject = null;
         var measureDecrementButton:IMeasureDisplayObject = null;
         var measureIncrementButton:IMeasureDisplayObject = null;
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
         if(this.decrementButton is IValidating)
         {
            IValidating(this.decrementButton).validate();
         }
         if(this.incrementButton is IValidating)
         {
            IValidating(this.incrementButton).validate();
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
            if(this.decrementButton.width > newWidth)
            {
               newWidth = this.decrementButton.width;
            }
            if(this.incrementButton.width > newWidth)
            {
               newWidth = this.incrementButton.width;
            }
         }
         if(needsHeight)
         {
            newHeight = this.minimumTrack.height;
            if(!isSingle)
            {
               newHeight += this.maximumTrack.height;
            }
            newHeight += this.decrementButton.height + this.incrementButton.height;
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
            if(this.decrementButton is IMeasureDisplayObject)
            {
               measureDecrementButton = IMeasureDisplayObject(this.decrementButton);
               if(measureDecrementButton.minWidth > newMinWidth)
               {
                  newMinWidth = measureDecrementButton.minWidth;
               }
            }
            else if(this.decrementButton.width > newMinWidth)
            {
               newMinWidth = this.decrementButton.width;
            }
            if(this.incrementButton is IMeasureDisplayObject)
            {
               measureIncrementButton = IMeasureDisplayObject(this.incrementButton);
               if(measureIncrementButton.minWidth > newMinWidth)
               {
                  newMinWidth = measureIncrementButton.minWidth;
               }
            }
            else if(this.incrementButton.width > newMinWidth)
            {
               newMinWidth = this.incrementButton.width;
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
                  newMinHeight += measureMaxTrack.minHeight;
               }
               else
               {
                  newMinHeight += this.maximumTrack.height;
               }
            }
            if(this.decrementButton is IMeasureDisplayObject)
            {
               newMinHeight += IMeasureDisplayObject(this.decrementButton).minHeight;
            }
            else
            {
               newMinHeight += this.decrementButton.height;
            }
            if(this.incrementButton is IMeasureDisplayObject)
            {
               newMinHeight += IMeasureDisplayObject(this.incrementButton).minHeight;
            }
            else
            {
               newMinHeight += this.incrementButton.height;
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
         if(thumb is IFocusDisplayObject)
         {
            thumb.isFocusEnabled = false;
         }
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
         if(minimumTrack is IFocusDisplayObject)
         {
            minimumTrack.isFocusEnabled = false;
         }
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
         if(this.maximumTrack)
         {
            this.maximumTrack.removeFromParent(true);
            this.maximumTrack = null;
         }
         if(this._trackLayoutMode !== "split")
         {
            return;
         }
         var factory:Function = this._maximumTrackFactory ?? defaultMaximumTrackFactory;
         var maximumTrackStyleName:String = this._customMaximumTrackStyleName ?? this.maximumTrackStyleName;
         var maximumTrack:BasicButton = BasicButton(factory());
         maximumTrack.styleNameList.add(maximumTrackStyleName);
         maximumTrack.keepDownStateOnRollOut = true;
         if(maximumTrack is IFocusDisplayObject)
         {
            maximumTrack.isFocusEnabled = false;
         }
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
      
      protected function createDecrementButton() : void
      {
         if(this.decrementButton)
         {
            this.decrementButton.removeFromParent(true);
            this.decrementButton = null;
         }
         var factory:Function = this._decrementButtonFactory ?? defaultDecrementButtonFactory;
         var decrementButtonStyleName:String = this._customDecrementButtonStyleName ?? this.decrementButtonStyleName;
         this.decrementButton = BasicButton(factory());
         this.decrementButton.styleNameList.add(decrementButtonStyleName);
         this.decrementButton.keepDownStateOnRollOut = true;
         if(this.decrementButton is IFocusDisplayObject)
         {
            this.decrementButton.isFocusEnabled = false;
         }
         this.decrementButton.addEventListener("touch",decrementButton_touchHandler);
         this.addChild(this.decrementButton);
      }
      
      protected function createIncrementButton() : void
      {
         if(this.incrementButton)
         {
            this.incrementButton.removeFromParent(true);
            this.incrementButton = null;
         }
         var factory:Function = this._incrementButtonFactory ?? defaultIncrementButtonFactory;
         var incrementButtonStyleName:String = this._customIncrementButtonStyleName ?? this.incrementButtonStyleName;
         this.incrementButton = BasicButton(factory());
         this.incrementButton.styleNameList.add(incrementButtonStyleName);
         this.incrementButton.keepDownStateOnRollOut = true;
         if(this.incrementButton is IFocusDisplayObject)
         {
            this.incrementButton.isFocusEnabled = false;
         }
         this.incrementButton.addEventListener("touch",incrementButton_touchHandler);
         this.addChild(this.incrementButton);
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
      
      protected function refreshDecrementButtonStyles() : void
      {
         var propertyValue:Object = null;
         for(var propertyName:String in this._decrementButtonProperties)
         {
            propertyValue = this._decrementButtonProperties[propertyName];
            this.decrementButton[propertyName] = propertyValue;
         }
      }
      
      protected function refreshIncrementButtonStyles() : void
      {
         var propertyValue:Object = null;
         for(var propertyName:String in this._incrementButtonProperties)
         {
            propertyValue = this._incrementButtonProperties[propertyName];
            this.incrementButton[propertyName] = propertyValue;
         }
      }
      
      protected function refreshEnabled() : void
      {
         var isEnabled:Boolean = this._isEnabled && this._maximum > this._minimum;
         if(this.thumb is IFeathersControl)
         {
            IFeathersControl(this.thumb).isEnabled = isEnabled;
         }
         if(this.minimumTrack is IFeathersControl)
         {
            IFeathersControl(this.minimumTrack).isEnabled = isEnabled;
         }
         if(this.maximumTrack is IFeathersControl)
         {
            IFeathersControl(this.maximumTrack).isEnabled = isEnabled;
         }
         this.decrementButton.isEnabled = isEnabled;
         this.incrementButton.isEnabled = isEnabled;
      }
      
      protected function layout() : void
      {
         this.layoutStepButtons();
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
      
      protected function layoutStepButtons() : void
      {
         if(this._direction == "vertical")
         {
            this.decrementButton.x = (this.actualWidth - this.decrementButton.width) / 2;
            this.decrementButton.y = 0;
            this.incrementButton.x = (this.actualWidth - this.incrementButton.width) / 2;
            this.incrementButton.y = this.actualHeight - this.incrementButton.height;
         }
         else
         {
            this.decrementButton.x = 0;
            this.decrementButton.y = (this.actualHeight - this.decrementButton.height) / 2;
            this.incrementButton.x = this.actualWidth - this.incrementButton.width;
            this.incrementButton.y = (this.actualHeight - this.incrementButton.height) / 2;
         }
         var showButtons:Boolean = this._maximum != this._minimum;
         this.decrementButton.visible = showButtons;
         this.incrementButton.visible = showButtons;
      }
      
      protected function layoutThumb() : void
      {
         var thumbMinHeight:Number = NaN;
         var trackScrollableHeight:Number = NaN;
         var thumbMinWidth:Number = NaN;
         var trackScrollableWidth:Number = NaN;
         var range:Number = this._maximum - this._minimum;
         this.thumb.visible = range > 0 && range < Infinity && this._isEnabled;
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
         if(adjustedPage > range)
         {
            adjustedPage = range;
         }
         if(this._direction == "vertical")
         {
            contentHeight -= this.decrementButton.height + this.incrementButton.height;
            thumbMinHeight = this.thumbOriginalHeight;
            if(this.thumb is IMeasureDisplayObject)
            {
               thumbMinHeight = Number(IMeasureDisplayObject(this.thumb).minHeight);
            }
            this.thumb.width = this.thumbOriginalWidth;
            this.thumb.height = Math.max(thumbMinHeight,contentHeight * adjustedPage / range);
            trackScrollableHeight = contentHeight - this.thumb.height;
            this.thumb.x = this._paddingLeft + (this.actualWidth - this._paddingLeft - this._paddingRight - this.thumb.width) / 2;
            this.thumb.y = this.decrementButton.height + this._paddingTop + Math.max(0,Math.min(trackScrollableHeight,trackScrollableHeight * (this._value - this._minimum) / range));
         }
         else
         {
            contentWidth -= this.decrementButton.width + this.decrementButton.width;
            thumbMinWidth = this.thumbOriginalWidth;
            if(this.thumb is IMeasureDisplayObject)
            {
               thumbMinWidth = Number(IMeasureDisplayObject(this.thumb).minWidth);
            }
            this.thumb.width = Math.max(thumbMinWidth,contentWidth * adjustedPage / range);
            this.thumb.height = this.thumbOriginalHeight;
            trackScrollableWidth = contentWidth - this.thumb.width;
            this.thumb.x = this.decrementButton.width + this._paddingLeft + Math.max(0,Math.min(trackScrollableWidth,trackScrollableWidth * (this._value - this._minimum) / range));
            this.thumb.y = this._paddingTop + (this.actualHeight - this._paddingTop - this._paddingBottom - this.thumb.height) / 2;
         }
      }
      
      protected function layoutTrackWithMinMax() : void
      {
         var range:Number = this._maximum - this._minimum;
         this.minimumTrack.touchable = range > 0 && range < Infinity;
         if(this.maximumTrack)
         {
            this.maximumTrack.touchable = range > 0 && range < Infinity;
         }
         var showButtons:Boolean = this._maximum != this._minimum;
         if(this._direction === "vertical")
         {
            this.minimumTrack.x = 0;
            if(showButtons)
            {
               this.minimumTrack.y = this.decrementButton.height;
            }
            else
            {
               this.minimumTrack.y = 0;
            }
            this.minimumTrack.width = this.actualWidth;
            this.minimumTrack.height = this.thumb.y + this.thumb.height / 2 - this.minimumTrack.y;
            this.maximumTrack.x = 0;
            this.maximumTrack.y = this.minimumTrack.y + this.minimumTrack.height;
            this.maximumTrack.width = this.actualWidth;
            if(showButtons)
            {
               this.maximumTrack.height = this.actualHeight - this.incrementButton.height - this.maximumTrack.y;
            }
            else
            {
               this.maximumTrack.height = this.actualHeight - this.maximumTrack.y;
            }
         }
         else
         {
            if(showButtons)
            {
               this.minimumTrack.x = this.decrementButton.width;
            }
            else
            {
               this.minimumTrack.x = 0;
            }
            this.minimumTrack.y = 0;
            this.minimumTrack.width = this.thumb.x + this.thumb.width / 2 - this.minimumTrack.x;
            this.minimumTrack.height = this.actualHeight;
            this.maximumTrack.x = this.minimumTrack.x + this.minimumTrack.width;
            this.maximumTrack.y = 0;
            if(showButtons)
            {
               this.maximumTrack.width = this.actualWidth - this.incrementButton.width - this.maximumTrack.x;
            }
            else
            {
               this.maximumTrack.width = this.actualWidth - this.maximumTrack.x;
            }
            this.maximumTrack.height = this.actualHeight;
         }
         if(this.minimumTrack is IValidating)
         {
            IValidating(this.minimumTrack).validate();
         }
         if(this.maximumTrack is IValidating)
         {
            IValidating(this.maximumTrack).validate();
         }
      }
      
      protected function layoutTrackWithSingle() : void
      {
         var range:Number = this._maximum - this._minimum;
         this.minimumTrack.touchable = range > 0 && range < Infinity;
         var showButtons:Boolean = this._maximum != this._minimum;
         if(this._direction === "vertical")
         {
            this.minimumTrack.x = 0;
            if(showButtons)
            {
               this.minimumTrack.y = this.decrementButton.height;
            }
            else
            {
               this.minimumTrack.y = 0;
            }
            this.minimumTrack.width = this.actualWidth;
            if(showButtons)
            {
               this.minimumTrack.height = this.actualHeight - this.minimumTrack.y - this.incrementButton.height;
            }
            else
            {
               this.minimumTrack.height = this.actualHeight - this.minimumTrack.y;
            }
         }
         else
         {
            if(showButtons)
            {
               this.minimumTrack.x = this.decrementButton.width;
            }
            else
            {
               this.minimumTrack.x = 0;
            }
            this.minimumTrack.y = 0;
            if(showButtons)
            {
               this.minimumTrack.width = this.actualWidth - this.minimumTrack.x - this.incrementButton.width;
            }
            else
            {
               this.minimumTrack.width = this.actualWidth - this.minimumTrack.x;
            }
            this.minimumTrack.height = this.actualHeight;
         }
         if(this.minimumTrack is IValidating)
         {
            IValidating(this.minimumTrack).validate();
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
            trackScrollableHeight = this.actualHeight - this.thumb.height - this.decrementButton.height - this.incrementButton.height - this._paddingTop - this._paddingBottom;
            if(trackScrollableHeight > 0)
            {
               yOffset = location.y - this._touchStartY - this._paddingTop;
               yPosition = Math.min(Math.max(0,this._thumbStartY + yOffset - this.decrementButton.height),trackScrollableHeight);
               percentage = yPosition / trackScrollableHeight;
            }
         }
         else
         {
            trackScrollableWidth = this.actualWidth - this.thumb.width - this.decrementButton.width - this.incrementButton.width - this._paddingLeft - this._paddingRight;
            if(trackScrollableWidth > 0)
            {
               xOffset = location.x - this._touchStartX - this._paddingLeft;
               xPosition = Math.min(Math.max(0,this._thumbStartX + xOffset - this.decrementButton.width),trackScrollableWidth);
               percentage = xPosition / trackScrollableWidth;
            }
         }
         return this._minimum + percentage * (this._maximum - this._minimum);
      }
      
      protected function decrement() : void
      {
         this.value -= this._step;
      }
      
      protected function increment() : void
      {
         this.value += this._step;
      }
      
      protected function adjustPage() : void
      {
         var newValue:Number = NaN;
         var range:Number = this._maximum - this._minimum;
         var adjustedPage:Number = this._page;
         if(this._page == 0)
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
            this.value = newValue;
         }
         else if(this._touchValue > this._pageStartValue)
         {
            newValue = Math.min(this._touchValue,this._value + adjustedPage);
            if(this._step != 0 && newValue != this._maximum && newValue != this._minimum)
            {
               newValue = roundUpToNearest(newValue,this._step);
            }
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
      
      protected function minimumTrackProperties_onChange(proxy:PropertyProxy, name:Object) : void
      {
         this.invalidate("styles");
      }
      
      protected function maximumTrackProperties_onChange(proxy:PropertyProxy, name:Object) : void
      {
         this.invalidate("styles");
      }
      
      protected function decrementButtonProperties_onChange(proxy:PropertyProxy, name:Object) : void
      {
         this.invalidate("styles");
      }
      
      protected function incrementButtonProperties_onChange(proxy:PropertyProxy, name:Object) : void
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
            }
            else if(touch.phase === "ended")
            {
               this._touchPointID = -1;
               this._repeatTimer.stop();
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
            this._touchPointID = touch.id;
            this.dispatchEventWith("beginInteraction");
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
            this._touchPointID = -1;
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
      
      protected function decrementButton_touchHandler(event:TouchEvent) : void
      {
         var touch:Touch = null;
         if(!this._isEnabled)
         {
            this._touchPointID = -1;
            return;
         }
         if(this._touchPointID >= 0)
         {
            touch = event.getTouch(this.decrementButton,"ended",this._touchPointID);
            if(touch === null)
            {
               return;
            }
            this._touchPointID = -1;
            this._repeatTimer.stop();
            this.dispatchEventWith("endInteraction");
         }
         else
         {
            touch = event.getTouch(this.decrementButton,"began");
            if(touch === null)
            {
               return;
            }
            this._touchPointID = touch.id;
            this.dispatchEventWith("beginInteraction");
            this.decrement();
            this.startRepeatTimer(this.decrement);
         }
      }
      
      protected function incrementButton_touchHandler(event:TouchEvent) : void
      {
         var touch:Touch = null;
         if(!this._isEnabled)
         {
            this._touchPointID = -1;
            return;
         }
         if(this._touchPointID >= 0)
         {
            touch = event.getTouch(this.incrementButton,"ended",this._touchPointID);
            if(touch === null)
            {
               return;
            }
            this._touchPointID = -1;
            this._repeatTimer.stop();
            this.dispatchEventWith("endInteraction");
         }
         else
         {
            touch = event.getTouch(this.incrementButton,"began");
            if(touch === null)
            {
               return;
            }
            this._touchPointID = touch.id;
            this.dispatchEventWith("beginInteraction");
            this.increment();
            this.startRepeatTimer(this.increment);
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

