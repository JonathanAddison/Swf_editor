package feathers.controls
{
   import feathers.controls.supportClasses.IViewPort;
   import feathers.core.FeathersControl;
   import feathers.core.IFeathersControl;
   import feathers.core.IFocusDisplayObject;
   import feathers.core.IMeasureDisplayObject;
   import feathers.core.IValidating;
   import feathers.core.PropertyProxy;
   import feathers.events.ExclusiveTouch;
   import feathers.system.DeviceCapabilities;
   import feathers.utils.display.getDisplayObjectDepthFromStage;
   import feathers.utils.math.roundDownToNearest;
   import feathers.utils.math.roundToNearest;
   import feathers.utils.math.roundUpToNearest;
   import feathers.utils.skins.resetFluidChildDimensionsForMeasurement;
   import flash.errors.IllegalOperationError;
   import flash.events.Event;
   import flash.events.KeyboardEvent;
   import flash.events.MouseEvent;
   import flash.events.TransformGestureEvent;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.utils.getQualifiedClassName;
   import flash.utils.getTimer;
   import starling.animation.Tween;
   import starling.core.Starling;
   import starling.display.DisplayObject;
   import starling.display.DisplayObjectContainer;
   import starling.display.Quad;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   import starling.utils.MathUtil;
   import starling.utils.Pool;
   
   public class Scroller extends FeathersControl implements IFocusDisplayObject
   {
      
      protected static const INVALIDATION_FLAG_SCROLL_BAR_RENDERER:String = "scrollBarRenderer";
      
      protected static const INVALIDATION_FLAG_PENDING_SCROLL:String = "pendingScroll";
      
      protected static const INVALIDATION_FLAG_PENDING_REVEAL_SCROLL_BARS:String = "pendingRevealScrollBars";
      
      protected static const INVALIDATION_FLAG_PENDING_PULL_VIEW:String = "pendingPullView";
      
      public static const SCROLL_POLICY_AUTO:String = "auto";
      
      public static const SCROLL_POLICY_ON:String = "on";
      
      public static const SCROLL_POLICY_OFF:String = "off";
      
      public static const SCROLL_BAR_DISPLAY_MODE_FLOAT:String = "float";
      
      public static const SCROLL_BAR_DISPLAY_MODE_FIXED:String = "fixed";
      
      public static const SCROLL_BAR_DISPLAY_MODE_FIXED_FLOAT:String = "fixedFloat";
      
      public static const SCROLL_BAR_DISPLAY_MODE_NONE:String = "none";
      
      public static const VERTICAL_SCROLL_BAR_POSITION_RIGHT:String = "right";
      
      public static const VERTICAL_SCROLL_BAR_POSITION_LEFT:String = "left";
      
      public static const INTERACTION_MODE_TOUCH:String = "touch";
      
      public static const INTERACTION_MODE_MOUSE:String = "mouse";
      
      public static const INTERACTION_MODE_TOUCH_AND_SCROLL_BARS:String = "touchAndScrollBars";
      
      public static const MOUSE_WHEEL_SCROLL_DIRECTION_VERTICAL:String = "vertical";
      
      public static const MOUSE_WHEEL_SCROLL_DIRECTION_HORIZONTAL:String = "horizontal";
      
      protected static const INVALIDATION_FLAG_CLIPPING:String = "clipping";
      
      private static const MINIMUM_VELOCITY:Number = 0.02;
      
      private static const CURRENT_VELOCITY_WEIGHT:Number = 2.33;
      
      private static const MAXIMUM_SAVED_VELOCITY_COUNT:int = 4;
      
      public static const DECELERATION_RATE_NORMAL:Number = 0.998;
      
      public static const DECELERATION_RATE_FAST:Number = 0.99;
      
      public static const DEFAULT_CHILD_STYLE_NAME_HORIZONTAL_SCROLL_BAR:String = "feathers-scroller-horizontal-scroll-bar";
      
      public static const DEFAULT_CHILD_STYLE_NAME_VERTICAL_SCROLL_BAR:String = "feathers-scroller-vertical-scroll-bar";
      
      protected static const PAGE_INDEX_EPSILON:Number = 0.01;
      
      private static const VELOCITY_WEIGHTS:Vector.<Number> = new <Number>[1,1.33,1.66,2];
      
      protected var horizontalScrollBarStyleName:String = "feathers-scroller-horizontal-scroll-bar";
      
      protected var verticalScrollBarStyleName:String = "feathers-scroller-vertical-scroll-bar";
      
      protected var horizontalScrollBar:IScrollBar;
      
      protected var verticalScrollBar:IScrollBar;
      
      protected var _topViewPortOffset:Number;
      
      protected var _rightViewPortOffset:Number;
      
      protected var _bottomViewPortOffset:Number;
      
      protected var _leftViewPortOffset:Number;
      
      protected var _hasHorizontalScrollBar:Boolean = false;
      
      protected var _hasVerticalScrollBar:Boolean = false;
      
      protected var _horizontalScrollBarTouchPointID:int = -1;
      
      protected var _verticalScrollBarTouchPointID:int = -1;
      
      protected var _touchPointID:int = -1;
      
      protected var _startTouchX:Number;
      
      protected var _startTouchY:Number;
      
      protected var _startHorizontalScrollPosition:Number;
      
      protected var _startVerticalScrollPosition:Number;
      
      protected var _currentTouchX:Number;
      
      protected var _currentTouchY:Number;
      
      protected var _previousTouchTime:int;
      
      protected var _previousTouchX:Number;
      
      protected var _previousTouchY:Number;
      
      protected var _velocityX:Number = 0;
      
      protected var _velocityY:Number = 0;
      
      protected var _previousVelocityX:Vector.<Number> = new Vector.<Number>(0);
      
      protected var _previousVelocityY:Vector.<Number> = new Vector.<Number>(0);
      
      protected var _pendingVelocityChange:Boolean = false;
      
      protected var _lastViewPortWidth:Number = 0;
      
      protected var _lastViewPortHeight:Number = 0;
      
      protected var _hasViewPortBoundsChanged:Boolean = false;
      
      protected var _horizontalAutoScrollTween:Tween;
      
      protected var _verticalAutoScrollTween:Tween;
      
      protected var _topPullTween:Tween;
      
      protected var _rightPullTween:Tween;
      
      protected var _bottomPullTween:Tween;
      
      protected var _leftPullTween:Tween;
      
      protected var _isDraggingHorizontally:Boolean = false;
      
      protected var _isDraggingVertically:Boolean = false;
      
      protected var ignoreViewPortResizing:Boolean = false;
      
      protected var _viewPort:IViewPort;
      
      protected var _explicitViewPortWidth:Number;
      
      protected var _explicitViewPortHeight:Number;
      
      protected var _explicitViewPortMinWidth:Number;
      
      protected var _explicitViewPortMinHeight:Number;
      
      protected var _measureViewPort:Boolean = true;
      
      protected var _snapToPages:Boolean = false;
      
      protected var _snapOnComplete:Boolean = false;
      
      protected var _horizontalScrollBarFactory:Function = defaultScrollBarFactory;
      
      protected var _customHorizontalScrollBarStyleName:String;
      
      protected var _horizontalScrollBarProperties:PropertyProxy;
      
      protected var _verticalScrollBarPosition:String = "right";
      
      protected var _horizontalScrollBarPosition:String = "bottom";
      
      protected var _verticalScrollBarFactory:Function = defaultScrollBarFactory;
      
      protected var _customVerticalScrollBarStyleName:String;
      
      protected var _verticalScrollBarProperties:PropertyProxy;
      
      protected var actualHorizontalScrollStep:Number = 1;
      
      protected var explicitHorizontalScrollStep:Number = NaN;
      
      protected var _targetHorizontalScrollPosition:Number;
      
      protected var _horizontalScrollPosition:Number = 0;
      
      protected var _minHorizontalScrollPosition:Number = 0;
      
      protected var _maxHorizontalScrollPosition:Number = 0;
      
      protected var _horizontalPageIndex:int = 0;
      
      protected var _minHorizontalPageIndex:int = 0;
      
      protected var _maxHorizontalPageIndex:int = 0;
      
      protected var _horizontalScrollPolicy:String = "auto";
      
      protected var actualVerticalScrollStep:Number = 1;
      
      protected var explicitVerticalScrollStep:Number = NaN;
      
      protected var _verticalMouseWheelScrollStep:Number = NaN;
      
      protected var _targetVerticalScrollPosition:Number;
      
      protected var _verticalScrollPosition:Number = 0;
      
      protected var _minVerticalScrollPosition:Number = 0;
      
      protected var _maxVerticalScrollPosition:Number = 0;
      
      protected var _verticalPageIndex:int = 0;
      
      protected var _minVerticalPageIndex:int = 0;
      
      protected var _maxVerticalPageIndex:int = 0;
      
      protected var _verticalScrollPolicy:String = "auto";
      
      protected var _clipContent:Boolean = true;
      
      protected var actualPageWidth:Number = 0;
      
      protected var explicitPageWidth:Number = NaN;
      
      protected var actualPageHeight:Number = 0;
      
      protected var explicitPageHeight:Number = NaN;
      
      protected var _hasElasticEdges:Boolean = true;
      
      protected var _elasticity:Number = 0.33;
      
      protected var _throwElasticity:Number = 0.05;
      
      protected var _scrollBarDisplayMode:String = "float";
      
      protected var _interactionMode:String = "touch";
      
      protected var _explicitBackgroundWidth:Number;
      
      protected var _explicitBackgroundHeight:Number;
      
      protected var _explicitBackgroundMinWidth:Number;
      
      protected var _explicitBackgroundMinHeight:Number;
      
      protected var _explicitBackgroundMaxWidth:Number;
      
      protected var _explicitBackgroundMaxHeight:Number;
      
      protected var currentBackgroundSkin:DisplayObject;
      
      protected var _backgroundSkin:DisplayObject;
      
      protected var _backgroundDisabledSkin:DisplayObject;
      
      protected var _autoHideBackground:Boolean = false;
      
      protected var _minimumDragDistance:Number = 0.04;
      
      protected var _minimumPageThrowVelocity:Number = 5;
      
      protected var _paddingTop:Number = 0;
      
      protected var _paddingRight:Number = 0;
      
      protected var _paddingBottom:Number = 0;
      
      protected var _paddingLeft:Number = 0;
      
      protected var _horizontalScrollBarHideTween:Tween;
      
      protected var _verticalScrollBarHideTween:Tween;
      
      protected var _hideScrollBarAnimationDuration:Number = 0.2;
      
      protected var _hideScrollBarAnimationEase:Object = "easeOut";
      
      protected var _elasticSnapDuration:Number = 0.5;
      
      protected var _logDecelerationRate:Number = -0.0020020026706730793;
      
      protected var _decelerationRate:Number = 0.998;
      
      protected var _fixedThrowDuration:Number = 2.996998998998728;
      
      protected var _useFixedThrowDuration:Boolean = true;
      
      protected var _pageThrowDuration:Number = 0.5;
      
      protected var _mouseWheelScrollDuration:Number = 0.35;
      
      protected var _verticalMouseWheelScrollDirection:String = "vertical";
      
      protected var _throwEase:Object = defaultThrowEase;
      
      protected var _snapScrollPositionsToPixels:Boolean = true;
      
      protected var _horizontalScrollBarIsScrolling:Boolean = false;
      
      protected var _verticalScrollBarIsScrolling:Boolean = false;
      
      protected var _isScrolling:Boolean = false;
      
      protected var _isScrollingStopped:Boolean = false;
      
      protected var pendingHorizontalScrollPosition:Number = NaN;
      
      protected var pendingVerticalScrollPosition:Number = NaN;
      
      protected var hasPendingHorizontalPageIndex:Boolean = false;
      
      protected var hasPendingVerticalPageIndex:Boolean = false;
      
      protected var pendingHorizontalPageIndex:int;
      
      protected var pendingVerticalPageIndex:int;
      
      protected var pendingScrollDuration:Number;
      
      protected var isScrollBarRevealPending:Boolean = false;
      
      protected var _revealScrollBarsDuration:Number = 1;
      
      protected var _isTopPullViewPending:Boolean = false;
      
      protected var _isTopPullViewActive:Boolean = false;
      
      protected var _topPullView:DisplayObject = null;
      
      protected var _topPullViewDisplayMode:String = "drag";
      
      protected var _topPullViewRatio:Number = 0;
      
      protected var _isRightPullViewPending:Boolean = false;
      
      protected var _isRightPullViewActive:Boolean = false;
      
      protected var _rightPullView:DisplayObject = null;
      
      protected var _rightPullViewDisplayMode:String = "drag";
      
      protected var _rightPullViewRatio:Number = 0;
      
      protected var _isBottomPullViewPending:Boolean = false;
      
      protected var _isBottomPullViewActive:Boolean = false;
      
      protected var _bottomPullView:DisplayObject = null;
      
      protected var _bottomPullViewDisplayMode:String = "drag";
      
      protected var _bottomPullViewRatio:Number = 0;
      
      protected var _isLeftPullViewPending:Boolean = false;
      
      protected var _isLeftPullViewActive:Boolean = false;
      
      protected var _leftPullView:DisplayObject = null;
      
      protected var _leftPullViewRatio:Number = 0;
      
      protected var _leftPullViewDisplayMode:String = "drag";
      
      protected var _horizontalAutoScrollTweenEndRatio:Number = 1;
      
      protected var _verticalAutoScrollTweenEndRatio:Number = 1;
      
      public function Scroller()
      {
         super();
         this.addEventListener("addedToStage",scroller_addedToStageHandler);
         this.addEventListener("removedFromStage",scroller_removedFromStageHandler);
      }
      
      protected static function defaultScrollBarFactory() : IScrollBar
      {
         return new SimpleScrollBar();
      }
      
      protected static function defaultThrowEase(ratio:Number) : Number
      {
         ratio -= 1;
         return 1 - ratio * ratio * ratio * ratio;
      }
      
      override public function get isFocusEnabled() : Boolean
      {
         return (this._maxVerticalScrollPosition != this._minVerticalScrollPosition || this._maxHorizontalScrollPosition != this._minHorizontalScrollPosition) && super.isFocusEnabled;
      }
      
      public function get viewPort() : IViewPort
      {
         return this._viewPort;
      }
      
      public function set viewPort(value:IViewPort) : void
      {
         if(this._viewPort == value)
         {
            return;
         }
         if(this._viewPort !== null)
         {
            this._viewPort.removeEventListener("resize",viewPort_resizeHandler);
            this.removeRawChildInternal(DisplayObject(this._viewPort));
         }
         this._viewPort = value;
         if(this._viewPort !== null)
         {
            this._viewPort.addEventListener("resize",viewPort_resizeHandler);
            this.addRawChildAtInternal(DisplayObject(this._viewPort),0);
            if(this._viewPort is IFeathersControl)
            {
               IFeathersControl(this._viewPort).initializeNow();
            }
            this._explicitViewPortWidth = this._viewPort.explicitWidth;
            this._explicitViewPortHeight = this._viewPort.explicitHeight;
            this._explicitViewPortMinWidth = this._viewPort.explicitMinWidth;
            this._explicitViewPortMinHeight = this._viewPort.explicitMinHeight;
         }
         this.invalidate("size");
      }
      
      public function get measureViewPort() : Boolean
      {
         return this._measureViewPort;
      }
      
      public function set measureViewPort(value:Boolean) : void
      {
         if(this._measureViewPort == value)
         {
            return;
         }
         this._measureViewPort = value;
         this.invalidate("size");
      }
      
      public function get snapToPages() : Boolean
      {
         return this._snapToPages;
      }
      
      public function set snapToPages(value:Boolean) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._snapToPages === value)
         {
            return;
         }
         this._snapToPages = value;
         this.invalidate("scroll");
      }
      
      public function get horizontalScrollBarFactory() : Function
      {
         return this._horizontalScrollBarFactory;
      }
      
      public function set horizontalScrollBarFactory(value:Function) : void
      {
         if(this._horizontalScrollBarFactory == value)
         {
            return;
         }
         this._horizontalScrollBarFactory = value;
         this.invalidate("scrollBarRenderer");
      }
      
      public function get customHorizontalScrollBarStyleName() : String
      {
         return this._customHorizontalScrollBarStyleName;
      }
      
      public function set customHorizontalScrollBarStyleName(value:String) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._customHorizontalScrollBarStyleName === value)
         {
            return;
         }
         this._customHorizontalScrollBarStyleName = value;
         this.invalidate("scrollBarRenderer");
      }
      
      public function get horizontalScrollBarProperties() : Object
      {
         if(!this._horizontalScrollBarProperties)
         {
            this._horizontalScrollBarProperties = new PropertyProxy(childProperties_onChange);
         }
         return this._horizontalScrollBarProperties;
      }
      
      public function set horizontalScrollBarProperties(value:Object) : void
      {
         var newValue:PropertyProxy = null;
         if(this._horizontalScrollBarProperties == value)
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
         if(this._horizontalScrollBarProperties)
         {
            this._horizontalScrollBarProperties.removeOnChangeCallback(childProperties_onChange);
         }
         this._horizontalScrollBarProperties = PropertyProxy(value);
         if(this._horizontalScrollBarProperties)
         {
            this._horizontalScrollBarProperties.addOnChangeCallback(childProperties_onChange);
         }
         this.invalidate("styles");
      }
      
      public function get verticalScrollBarPosition() : String
      {
         return this._verticalScrollBarPosition;
      }
      
      public function set verticalScrollBarPosition(value:String) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._verticalScrollBarPosition === value)
         {
            return;
         }
         this._verticalScrollBarPosition = value;
         this.invalidate("styles");
      }
      
      public function get horizontalScrollBarPosition() : String
      {
         return this._horizontalScrollBarPosition;
      }
      
      public function set horizontalScrollBarPosition(value:String) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._horizontalScrollBarPosition === value)
         {
            return;
         }
         this._horizontalScrollBarPosition = value;
         this.invalidate("styles");
      }
      
      public function get verticalScrollBarFactory() : Function
      {
         return this._verticalScrollBarFactory;
      }
      
      public function set verticalScrollBarFactory(value:Function) : void
      {
         if(this._verticalScrollBarFactory == value)
         {
            return;
         }
         this._verticalScrollBarFactory = value;
         this.invalidate("scrollBarRenderer");
      }
      
      public function get customVerticalScrollBarStyleName() : String
      {
         return this._customVerticalScrollBarStyleName;
      }
      
      public function set customVerticalScrollBarStyleName(value:String) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._customVerticalScrollBarStyleName === value)
         {
            return;
         }
         this._customVerticalScrollBarStyleName = value;
         this.invalidate("scrollBarRenderer");
      }
      
      public function get verticalScrollBarProperties() : Object
      {
         if(!this._verticalScrollBarProperties)
         {
            this._verticalScrollBarProperties = new PropertyProxy(childProperties_onChange);
         }
         return this._verticalScrollBarProperties;
      }
      
      public function set verticalScrollBarProperties(value:Object) : void
      {
         var newValue:PropertyProxy = null;
         if(this._horizontalScrollBarProperties == value)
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
         if(this._verticalScrollBarProperties)
         {
            this._verticalScrollBarProperties.removeOnChangeCallback(childProperties_onChange);
         }
         this._verticalScrollBarProperties = PropertyProxy(value);
         if(this._verticalScrollBarProperties)
         {
            this._verticalScrollBarProperties.addOnChangeCallback(childProperties_onChange);
         }
         this.invalidate("styles");
      }
      
      public function get horizontalScrollStep() : Number
      {
         return this.actualHorizontalScrollStep;
      }
      
      public function set horizontalScrollStep(value:Number) : void
      {
         if(this.explicitHorizontalScrollStep == value)
         {
            return;
         }
         this.explicitHorizontalScrollStep = value;
         this.invalidate("scroll");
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
         if(value !== value)
         {
            throw new ArgumentError("horizontalScrollPosition cannot be NaN.");
         }
         this._horizontalScrollPosition = value;
         this.invalidate("scroll");
      }
      
      public function get minHorizontalScrollPosition() : Number
      {
         return this._minHorizontalScrollPosition;
      }
      
      public function get maxHorizontalScrollPosition() : Number
      {
         return this._maxHorizontalScrollPosition;
      }
      
      public function get horizontalPageIndex() : int
      {
         if(this.hasPendingHorizontalPageIndex)
         {
            return this.pendingHorizontalPageIndex;
         }
         return this._horizontalPageIndex;
      }
      
      public function set horizontalPageIndex(value:int) : void
      {
         if(!this._snapToPages)
         {
            throw new IllegalOperationError("The horizontalPageIndex may not be set if snapToPages is false.");
         }
         this.hasPendingHorizontalPageIndex = false;
         this.pendingHorizontalScrollPosition = NaN;
         if(this._horizontalPageIndex == value)
         {
            return;
         }
         if(!this.isInvalid())
         {
            if(value < this._minHorizontalPageIndex)
            {
               value = this._minHorizontalPageIndex;
            }
            else if(value > this._maxHorizontalPageIndex)
            {
               value = this._maxHorizontalPageIndex;
            }
            this._horizontalScrollPosition = this.actualPageWidth * value;
         }
         else
         {
            this.hasPendingHorizontalPageIndex = true;
            this.pendingHorizontalPageIndex = value;
            this.pendingScrollDuration = 0;
         }
         this.invalidate("scroll");
      }
      
      public function get minHorizontalPageIndex() : int
      {
         return this._minHorizontalPageIndex;
      }
      
      public function get maxHorizontalPageIndex() : int
      {
         return this._maxHorizontalPageIndex;
      }
      
      public function get horizontalPageCount() : int
      {
         if(this._maxHorizontalPageIndex == 2147483647 || this._minHorizontalPageIndex == -2147483648)
         {
            return 2147483647;
         }
         return this._maxHorizontalPageIndex - this._minHorizontalPageIndex + 1;
      }
      
      public function get horizontalScrollPolicy() : String
      {
         return this._horizontalScrollPolicy;
      }
      
      public function set horizontalScrollPolicy(value:String) : void
      {
         if(this._horizontalScrollPolicy == value)
         {
            return;
         }
         this._horizontalScrollPolicy = value;
         this.invalidate("scroll");
         this.invalidate("scrollBarRenderer");
      }
      
      public function get verticalScrollStep() : Number
      {
         return this.actualVerticalScrollStep;
      }
      
      public function set verticalScrollStep(value:Number) : void
      {
         if(this.explicitVerticalScrollStep == value)
         {
            return;
         }
         this.explicitVerticalScrollStep = value;
         this.invalidate("scroll");
      }
      
      public function get verticalMouseWheelScrollStep() : Number
      {
         return this._verticalMouseWheelScrollStep;
      }
      
      public function set verticalMouseWheelScrollStep(value:Number) : void
      {
         if(this._verticalMouseWheelScrollStep == value)
         {
            return;
         }
         this._verticalMouseWheelScrollStep = value;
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
         if(value !== value)
         {
            throw new ArgumentError("verticalScrollPosition cannot be NaN.");
         }
         this._verticalScrollPosition = value;
         this.invalidate("scroll");
      }
      
      public function get minVerticalScrollPosition() : Number
      {
         return this._minVerticalScrollPosition;
      }
      
      public function get maxVerticalScrollPosition() : Number
      {
         return this._maxVerticalScrollPosition;
      }
      
      public function get verticalPageIndex() : int
      {
         if(this.hasPendingVerticalPageIndex)
         {
            return this.pendingVerticalPageIndex;
         }
         return this._verticalPageIndex;
      }
      
      public function set verticalPageIndex(value:int) : void
      {
         if(!this._snapToPages)
         {
            throw new IllegalOperationError("The verticalPageIndex may not be set if snapToPages is false.");
         }
         this.hasPendingVerticalPageIndex = false;
         this.pendingVerticalScrollPosition = NaN;
         if(this._verticalPageIndex == value)
         {
            return;
         }
         if(!this.isInvalid())
         {
            if(value < this._minVerticalPageIndex)
            {
               value = this._minVerticalPageIndex;
            }
            else if(value > this._maxVerticalPageIndex)
            {
               value = this._maxVerticalPageIndex;
            }
            this._verticalScrollPosition = this.actualPageHeight * value;
         }
         else
         {
            this.hasPendingVerticalPageIndex = true;
            this.pendingVerticalPageIndex = value;
            this.pendingScrollDuration = 0;
         }
         this.invalidate("scroll");
      }
      
      public function get minVerticalPageIndex() : int
      {
         return this._minVerticalPageIndex;
      }
      
      public function get maxVerticalPageIndex() : int
      {
         return this._maxVerticalPageIndex;
      }
      
      public function get verticalPageCount() : int
      {
         if(this._maxVerticalPageIndex == 2147483647 || this._minVerticalPageIndex == -2147483648)
         {
            return 2147483647;
         }
         return this._maxVerticalPageIndex - this._minVerticalPageIndex + 1;
      }
      
      public function get verticalScrollPolicy() : String
      {
         return this._verticalScrollPolicy;
      }
      
      public function set verticalScrollPolicy(value:String) : void
      {
         if(this._verticalScrollPolicy == value)
         {
            return;
         }
         this._verticalScrollPolicy = value;
         this.invalidate("scroll");
         this.invalidate("scrollBarRenderer");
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
         if(!value && this._viewPort)
         {
            this._viewPort.mask = null;
         }
         this.invalidate("clipping");
      }
      
      public function get pageWidth() : Number
      {
         return this.actualPageWidth;
      }
      
      public function set pageWidth(value:Number) : void
      {
         if(this.explicitPageWidth == value)
         {
            return;
         }
         var valueIsNaN:Boolean = value !== value;
         if(valueIsNaN && this.explicitPageWidth !== this.explicitPageWidth)
         {
            return;
         }
         this.explicitPageWidth = value;
         if(valueIsNaN)
         {
            this.actualPageWidth = 0;
         }
         else
         {
            this.actualPageWidth = this.explicitPageWidth;
         }
      }
      
      public function get pageHeight() : Number
      {
         return this.actualPageHeight;
      }
      
      public function set pageHeight(value:Number) : void
      {
         if(this.explicitPageHeight == value)
         {
            return;
         }
         var valueIsNaN:Boolean = value !== value;
         if(valueIsNaN && this.explicitPageHeight !== this.explicitPageHeight)
         {
            return;
         }
         this.explicitPageHeight = value;
         if(valueIsNaN)
         {
            this.actualPageHeight = 0;
         }
         else
         {
            this.actualPageHeight = this.explicitPageHeight;
         }
      }
      
      public function get hasElasticEdges() : Boolean
      {
         return this._hasElasticEdges;
      }
      
      public function set hasElasticEdges(value:Boolean) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         this._hasElasticEdges = value;
      }
      
      public function get elasticity() : Number
      {
         return this._elasticity;
      }
      
      public function set elasticity(value:Number) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         this._elasticity = value;
      }
      
      public function get throwElasticity() : Number
      {
         return this._throwElasticity;
      }
      
      public function set throwElasticity(value:Number) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         this._throwElasticity = value;
      }
      
      public function get scrollBarDisplayMode() : String
      {
         return this._scrollBarDisplayMode;
      }
      
      public function set scrollBarDisplayMode(value:String) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._scrollBarDisplayMode === value)
         {
            return;
         }
         this._scrollBarDisplayMode = value;
         this.invalidate("styles");
      }
      
      public function get interactionMode() : String
      {
         return this._interactionMode;
      }
      
      public function set interactionMode(value:String) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._interactionMode === value)
         {
            return;
         }
         this._interactionMode = value;
         this.invalidate("styles");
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
         this.invalidate("styles");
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
         this.invalidate("styles");
      }
      
      public function get autoHideBackground() : Boolean
      {
         return this._autoHideBackground;
      }
      
      public function set autoHideBackground(value:Boolean) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._autoHideBackground === value)
         {
            return;
         }
         this._autoHideBackground = value;
         this.invalidate("styles");
      }
      
      public function get minimumDragDistance() : Number
      {
         return this._minimumDragDistance;
      }
      
      public function set minimumDragDistance(value:Number) : void
      {
         this._minimumDragDistance = value;
      }
      
      public function get minimumPageThrowVelocity() : Number
      {
         return this._minimumPageThrowVelocity;
      }
      
      public function set minimumPageThrowVelocity(value:Number) : void
      {
         this._minimumPageThrowVelocity = value;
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
      
      public function get hideScrollBarAnimationDuration() : Number
      {
         return this._hideScrollBarAnimationDuration;
      }
      
      public function set hideScrollBarAnimationDuration(value:Number) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         this._hideScrollBarAnimationDuration = value;
      }
      
      public function get hideScrollBarAnimationEase() : Object
      {
         return this._hideScrollBarAnimationEase;
      }
      
      public function set hideScrollBarAnimationEase(value:Object) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         this._hideScrollBarAnimationEase = value;
      }
      
      public function get elasticSnapDuration() : Number
      {
         return this._elasticSnapDuration;
      }
      
      public function set elasticSnapDuration(value:Number) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         this._elasticSnapDuration = value;
      }
      
      public function get decelerationRate() : Number
      {
         return this._decelerationRate;
      }
      
      public function set decelerationRate(value:Number) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._decelerationRate == value)
         {
            return;
         }
         this._decelerationRate = value;
         this._logDecelerationRate = Math.log(this._decelerationRate);
         this._fixedThrowDuration = -0.1 / Math.log(Math.pow(this._decelerationRate,16.666666666666668));
      }
      
      public function get useFixedThrowDuration() : Boolean
      {
         return this._useFixedThrowDuration;
      }
      
      public function set useFixedThrowDuration(value:Boolean) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         this._useFixedThrowDuration = value;
      }
      
      public function get pageThrowDuration() : Number
      {
         return this._pageThrowDuration;
      }
      
      public function set pageThrowDuration(value:Number) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         this._pageThrowDuration = value;
      }
      
      public function get mouseWheelScrollDuration() : Number
      {
         return this._mouseWheelScrollDuration;
      }
      
      public function set mouseWheelScrollDuration(value:Number) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         this._mouseWheelScrollDuration = value;
      }
      
      public function get verticalMouseWheelScrollDirection() : String
      {
         return this._verticalMouseWheelScrollDirection;
      }
      
      public function set verticalMouseWheelScrollDirection(value:String) : void
      {
         this._verticalMouseWheelScrollDirection = value;
      }
      
      public function get throwEase() : Object
      {
         return this._throwEase;
      }
      
      public function set throwEase(value:Object) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(value == null)
         {
            value = defaultThrowEase;
         }
         this._throwEase = value;
      }
      
      public function get snapScrollPositionsToPixels() : Boolean
      {
         return this._snapScrollPositionsToPixels;
      }
      
      public function set snapScrollPositionsToPixels(value:Boolean) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._snapScrollPositionsToPixels === value)
         {
            return;
         }
         this._snapScrollPositionsToPixels = value;
         this.invalidate("scroll");
      }
      
      public function get isScrolling() : Boolean
      {
         return this._isScrolling;
      }
      
      public function get revealScrollBarsDuration() : Number
      {
         return this._revealScrollBarsDuration;
      }
      
      public function set revealScrollBarsDuration(value:Number) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         this._revealScrollBarsDuration = value;
      }
      
      public function get isTopPullViewActive() : Boolean
      {
         return this._isTopPullViewActive;
      }
      
      public function set isTopPullViewActive(value:Boolean) : void
      {
         if(this._isTopPullViewActive === value)
         {
            return;
         }
         if(this._topPullView === null)
         {
            return;
         }
         this._isTopPullViewActive = value;
         this._isTopPullViewPending = true;
         this.invalidate("pendingPullView");
      }
      
      public function get topPullView() : DisplayObject
      {
         return this._topPullView;
      }
      
      public function set topPullView(value:DisplayObject) : void
      {
         if(this._topPullView !== null)
         {
            this._topPullView.mask.dispose();
            this._leftPullView.mask = null;
            if(this._topPullView.parent === this)
            {
               this.removeRawChildInternal(this._topPullView,false);
            }
         }
         this._topPullView = value;
         if(this._topPullView !== null)
         {
            this._topPullView.mask = new Quad(1,1,16711935);
            this._topPullView.visible = false;
            this.addRawChildInternal(this._topPullView);
         }
         else
         {
            this.isTopPullViewActive = false;
         }
      }
      
      public function get topPullViewDisplayMode() : String
      {
         return this._topPullViewDisplayMode;
      }
      
      public function set topPullViewDisplayMode(value:String) : void
      {
         if(this._topPullViewDisplayMode === value)
         {
            return;
         }
         this._topPullViewDisplayMode = value;
         this.invalidate("styles");
      }
      
      protected function get topPullViewRatio() : Number
      {
         return this._topPullViewRatio;
      }
      
      protected function set topPullViewRatio(value:Number) : void
      {
         if(this._topPullViewRatio == value)
         {
            return;
         }
         this._topPullViewRatio = value;
         if(!this._isTopPullViewActive && this._topPullView !== null)
         {
            this._topPullView.dispatchEventWith("pulling",false,value);
         }
      }
      
      public function get isRightPullViewActive() : Boolean
      {
         return this._isRightPullViewActive;
      }
      
      public function set isRightPullViewActive(value:Boolean) : void
      {
         if(this._isRightPullViewActive === value)
         {
            return;
         }
         if(this._rightPullView === null)
         {
            return;
         }
         this._isRightPullViewActive = value;
         this._isRightPullViewPending = true;
         this.invalidate("pendingPullView");
      }
      
      public function get rightPullView() : DisplayObject
      {
         return this._rightPullView;
      }
      
      public function set rightPullView(value:DisplayObject) : void
      {
         if(this._rightPullView !== null)
         {
            this._rightPullView.mask.dispose();
            this._rightPullView.mask = null;
            if(this._rightPullView.parent === this)
            {
               this.removeRawChildInternal(this._rightPullView,false);
            }
         }
         this._rightPullView = value;
         if(this._rightPullView !== null)
         {
            this._rightPullView.mask = new Quad(1,1,16711935);
            this._rightPullView.visible = false;
            this.addRawChildInternal(this._rightPullView);
         }
         else
         {
            this.isRightPullViewActive = false;
         }
      }
      
      public function get rightPullViewDisplayMode() : String
      {
         return this._rightPullViewDisplayMode;
      }
      
      public function set rightPullViewDisplayMode(value:String) : void
      {
         if(this._rightPullViewDisplayMode === value)
         {
            return;
         }
         this._rightPullViewDisplayMode = value;
         this.invalidate("styles");
      }
      
      protected function get rightPullViewRatio() : Number
      {
         return this._rightPullViewRatio;
      }
      
      protected function set rightPullViewRatio(value:Number) : void
      {
         if(this._rightPullViewRatio == value)
         {
            return;
         }
         this._rightPullViewRatio = value;
         if(!this._isRightPullViewActive && this._rightPullView !== null)
         {
            this._rightPullView.dispatchEventWith("pulling",false,value);
         }
      }
      
      public function get isBottomPullViewActive() : Boolean
      {
         return this._isBottomPullViewActive;
      }
      
      public function set isBottomPullViewActive(value:Boolean) : void
      {
         if(this._isBottomPullViewActive === value)
         {
            return;
         }
         if(this._bottomPullView === null)
         {
            return;
         }
         this._isBottomPullViewActive = value;
         this._isBottomPullViewPending = true;
         this.invalidate("pendingPullView");
      }
      
      public function get bottomPullView() : DisplayObject
      {
         return this._bottomPullView;
      }
      
      public function set bottomPullView(value:DisplayObject) : void
      {
         if(this._bottomPullView !== null)
         {
            this._bottomPullView.mask.dispose();
            this._bottomPullView.mask = null;
            if(this._bottomPullView.parent === this)
            {
               this.removeRawChildInternal(this._bottomPullView,false);
            }
         }
         this._bottomPullView = value;
         if(this._bottomPullView !== null)
         {
            this._bottomPullView.mask = new Quad(1,1,16711935);
            this._bottomPullView.visible = false;
            this.addRawChildInternal(this._bottomPullView);
         }
         else
         {
            this.isBottomPullViewActive = false;
         }
      }
      
      public function get bottomPullViewDisplayMode() : String
      {
         return this._bottomPullViewDisplayMode;
      }
      
      public function set bottomPullViewDisplayMode(value:String) : void
      {
         if(this._bottomPullViewDisplayMode === value)
         {
            return;
         }
         this._bottomPullViewDisplayMode = value;
         this.invalidate("styles");
      }
      
      protected function get bottomPullViewRatio() : Number
      {
         return this._bottomPullViewRatio;
      }
      
      protected function set bottomPullViewRatio(value:Number) : void
      {
         if(this._bottomPullViewRatio == value)
         {
            return;
         }
         this._bottomPullViewRatio = value;
         if(!this._isBottomPullViewActive && this._bottomPullView !== null)
         {
            this._bottomPullView.dispatchEventWith("pulling",false,value);
         }
      }
      
      public function get isLeftPullViewActive() : Boolean
      {
         return this._isLeftPullViewActive;
      }
      
      public function set isLeftPullViewActive(value:Boolean) : void
      {
         if(this._isLeftPullViewActive === value)
         {
            return;
         }
         if(this._leftPullView === null)
         {
            return;
         }
         this._isLeftPullViewActive = value;
         this._isLeftPullViewPending = true;
         this.invalidate("pendingPullView");
      }
      
      public function get leftPullView() : DisplayObject
      {
         return this._leftPullView;
      }
      
      public function set leftPullView(value:DisplayObject) : void
      {
         if(this._leftPullView !== null)
         {
            this._leftPullView.mask.dispose();
            this._leftPullView.mask = null;
            if(this._leftPullView.parent === this)
            {
               this.removeRawChildInternal(this._leftPullView,false);
            }
         }
         this._leftPullView = value;
         if(this._leftPullView !== null)
         {
            this._leftPullView.mask = new Quad(1,1,16711935);
            this._leftPullView.visible = false;
            this.addRawChildInternal(this._leftPullView);
         }
         else
         {
            this.isLeftPullViewActive = false;
         }
      }
      
      protected function get leftPullViewRatio() : Number
      {
         return this._leftPullViewRatio;
      }
      
      protected function set leftPullViewRatio(value:Number) : void
      {
         if(this._leftPullViewRatio == value)
         {
            return;
         }
         this._leftPullViewRatio = value;
         if(!this._isLeftPullViewActive && this._leftPullView !== null)
         {
            this._leftPullView.dispatchEventWith("pulling",false,value);
         }
      }
      
      public function get leftPullViewDisplayMode() : String
      {
         return this._leftPullViewDisplayMode;
      }
      
      public function set leftPullViewDisplayMode(value:String) : void
      {
         if(this._leftPullViewDisplayMode === value)
         {
            return;
         }
         this._leftPullViewDisplayMode = value;
         this.invalidate("styles");
      }
      
      override public function dispose() : void
      {
         var starling:Starling = this.stage !== null ? this.stage.starling : Starling.current;
         starling.nativeStage.removeEventListener("mouseWheel",nativeStage_mouseWheelHandler);
         starling.nativeStage.removeEventListener("orientationChange",nativeStage_orientationChangeHandler);
         if(this._backgroundSkin !== null && this._backgroundSkin.parent !== this)
         {
            this._backgroundSkin.dispose();
         }
         if(this._backgroundDisabledSkin !== null && this._backgroundDisabledSkin.parent !== this)
         {
            this._backgroundDisabledSkin.dispose();
         }
         super.dispose();
      }
      
      public function stopScrolling() : void
      {
         if(this._horizontalAutoScrollTween)
         {
            Starling.juggler.remove(this._horizontalAutoScrollTween);
            this._horizontalAutoScrollTween = null;
         }
         if(this._verticalAutoScrollTween)
         {
            Starling.juggler.remove(this._verticalAutoScrollTween);
            this._verticalAutoScrollTween = null;
         }
         this._isScrollingStopped = true;
         this._velocityX = 0;
         this._velocityY = 0;
         this._previousVelocityX.length = 0;
         this._previousVelocityY.length = 0;
         this.hideHorizontalScrollBar();
         this.hideVerticalScrollBar();
      }
      
      public function scrollToPosition(horizontalScrollPosition:Number, verticalScrollPosition:Number, animationDuration:Number = NaN) : void
      {
         var point:Point = null;
         if(animationDuration !== animationDuration)
         {
            if(this._useFixedThrowDuration)
            {
               animationDuration = this._fixedThrowDuration;
            }
            else
            {
               point = Pool.getPoint(horizontalScrollPosition - this._horizontalScrollPosition,verticalScrollPosition - this._verticalScrollPosition);
               animationDuration = this.calculateDynamicThrowDuration(point.length * this._logDecelerationRate + 0.02);
               Pool.putPoint(point);
            }
         }
         this.hasPendingHorizontalPageIndex = false;
         this.hasPendingVerticalPageIndex = false;
         if(this.pendingHorizontalScrollPosition == horizontalScrollPosition && this.pendingVerticalScrollPosition == verticalScrollPosition && this.pendingScrollDuration == animationDuration)
         {
            return;
         }
         this.pendingHorizontalScrollPosition = horizontalScrollPosition;
         this.pendingVerticalScrollPosition = verticalScrollPosition;
         this.pendingScrollDuration = animationDuration;
         this.invalidate("pendingScroll");
      }
      
      public function scrollToPageIndex(horizontalPageIndex:int, verticalPageIndex:int, animationDuration:Number = NaN) : void
      {
         if(animationDuration !== animationDuration)
         {
            animationDuration = this._pageThrowDuration;
         }
         this.pendingHorizontalScrollPosition = NaN;
         this.pendingVerticalScrollPosition = NaN;
         this.hasPendingHorizontalPageIndex = this._horizontalPageIndex !== horizontalPageIndex;
         this.hasPendingVerticalPageIndex = this._verticalPageIndex !== verticalPageIndex;
         if(!this.hasPendingHorizontalPageIndex && !this.hasPendingVerticalPageIndex)
         {
            return;
         }
         this.pendingHorizontalPageIndex = horizontalPageIndex;
         this.pendingVerticalPageIndex = verticalPageIndex;
         this.pendingScrollDuration = animationDuration;
         this.invalidate("pendingScroll");
      }
      
      public function revealScrollBars() : void
      {
         this.isScrollBarRevealPending = true;
         this.invalidate("pendingRevealScrollBars");
      }
      
      override public function hitTest(localPoint:Point) : DisplayObject
      {
         var localX:Number = localPoint.x;
         var localY:Number = localPoint.y;
         var result:DisplayObject = super.hitTest(localPoint);
         if((this._isDraggingHorizontally || this._isDraggingVertically) && this.viewPort is DisplayObjectContainer && Boolean(DisplayObjectContainer(this.viewPort).contains(result)))
         {
            result = DisplayObject(this.viewPort);
         }
         if(result === null)
         {
            if(!this.visible || !this.touchable)
            {
               return null;
            }
            return this._hitArea.contains(localX,localY) ? this : null;
         }
         return result;
      }
      
      override protected function draw() : void
      {
         var sizeInvalid:Boolean = this.isInvalid("size");
         var dataInvalid:Boolean = this.isInvalid("data");
         var layoutInvalid:Boolean = this.isInvalid("layout");
         var scrollInvalid:Boolean = this.isInvalid("scroll");
         var clippingInvalid:Boolean = this.isInvalid("clipping");
         var stylesInvalid:Boolean = this.isInvalid("styles");
         var stateInvalid:Boolean = this.isInvalid("state");
         var scrollBarInvalid:Boolean = this.isInvalid("scrollBarRenderer");
         var pendingScrollInvalid:Boolean = this.isInvalid("pendingScroll");
         var pendingRevealScrollBarsInvalid:Boolean = this.isInvalid("pendingRevealScrollBars");
         var pendingPullViewInvalid:Boolean = this.isInvalid("pendingPullView");
         if(scrollBarInvalid)
         {
            this.createScrollBars();
         }
         if(sizeInvalid || stylesInvalid || stateInvalid)
         {
            this.refreshBackgroundSkin();
         }
         if(scrollBarInvalid || stylesInvalid)
         {
            this.refreshScrollBarStyles();
            this.refreshInteractionModeEvents();
         }
         if(scrollBarInvalid || stateInvalid)
         {
            this.refreshEnabled();
         }
         if(this.horizontalScrollBar)
         {
            this.horizontalScrollBar.validate();
         }
         if(this.verticalScrollBar)
         {
            this.verticalScrollBar.validate();
         }
         var oldMaxHorizontalScrollPosition:Number = this._maxHorizontalScrollPosition;
         var oldMaxVerticalScrollPosition:Number = this._maxVerticalScrollPosition;
         var needsMeasurement:Boolean = scrollInvalid && this._viewPort.requiresMeasurementOnScroll || dataInvalid || sizeInvalid || stylesInvalid || scrollBarInvalid || stateInvalid || layoutInvalid;
         this.refreshViewPort(needsMeasurement);
         if(oldMaxHorizontalScrollPosition != this._maxHorizontalScrollPosition)
         {
            this.refreshHorizontalAutoScrollTweenEndRatio();
            scrollInvalid = true;
         }
         if(oldMaxVerticalScrollPosition != this._maxVerticalScrollPosition)
         {
            this.refreshVerticalAutoScrollTweenEndRatio();
            scrollInvalid = true;
         }
         if(scrollInvalid)
         {
            this.dispatchEventWith("scroll");
         }
         this.showOrHideChildren();
         this.layoutChildren();
         if(scrollInvalid || sizeInvalid || stylesInvalid || scrollBarInvalid)
         {
            this.refreshScrollBarValues();
         }
         if(needsMeasurement || scrollInvalid || clippingInvalid)
         {
            this.refreshMask();
         }
         this.refreshFocusIndicator();
         if(pendingScrollInvalid)
         {
            this.handlePendingScroll();
         }
         if(pendingRevealScrollBarsInvalid)
         {
            this.handlePendingRevealScrollBars();
         }
         if(pendingPullViewInvalid)
         {
            this.handlePendingPullView();
         }
      }
      
      protected function refreshViewPort(measure:Boolean) : void
      {
         var starling:Starling = null;
         var pixelSize:Number = NaN;
         if(this._snapScrollPositionsToPixels)
         {
            starling = this.stage !== null ? this.stage.starling : Starling.current;
            pixelSize = 1 / starling.contentScaleFactor;
            this._viewPort.horizontalScrollPosition = Math.round(this._horizontalScrollPosition / pixelSize) * pixelSize;
            this._viewPort.verticalScrollPosition = Math.round(this._verticalScrollPosition / pixelSize) * pixelSize;
         }
         else
         {
            this._viewPort.horizontalScrollPosition = this._horizontalScrollPosition;
            this._viewPort.verticalScrollPosition = this._verticalScrollPosition;
         }
         if(!measure)
         {
            this._viewPort.validate();
            this.refreshScrollValues();
            return;
         }
         var loopCount:int = 0;
         while(true)
         {
            this._hasViewPortBoundsChanged = false;
            if(this._measureViewPort)
            {
               this.calculateViewPortOffsets(true,false);
               this.refreshViewPortBoundsForMeasurement();
            }
            this.calculateViewPortOffsets(false,false);
            this.autoSizeIfNeeded();
            this.calculateViewPortOffsets(false,true);
            this.refreshViewPortBoundsForLayout();
            this.refreshScrollValues();
            if(++loopCount >= 10)
            {
               break;
            }
            if(!this._hasViewPortBoundsChanged)
            {
               this._lastViewPortWidth = this._viewPort.width;
               this._lastViewPortHeight = this._viewPort.height;
               return;
            }
         }
         throw new Error(getQualifiedClassName(this) + " stuck in an infinite loop during measurement and validation. This may be an issue with the layout or children, such as custom item renderers.");
      }
      
      protected function autoSizeIfNeeded() : Boolean
      {
         var needsWidth:Boolean = this._explicitWidth !== this._explicitWidth;
         var needsHeight:Boolean = this._explicitHeight !== this._explicitHeight;
         var needsMinWidth:Boolean = this._explicitMinWidth !== this._explicitMinWidth;
         var needsMinHeight:Boolean = this._explicitMinHeight !== this._explicitMinHeight;
         if(!needsWidth && !needsHeight && !needsMinWidth && !needsMinHeight)
         {
            return false;
         }
         resetFluidChildDimensionsForMeasurement(this.currentBackgroundSkin,this._explicitWidth,this._explicitHeight,this._explicitMinWidth,this._explicitMinHeight,this._explicitMaxWidth,this._explicitMaxHeight,this._explicitBackgroundWidth,this._explicitBackgroundHeight,this._explicitBackgroundMinWidth,this._explicitBackgroundMinHeight,this._explicitBackgroundMaxWidth,this._explicitBackgroundMaxHeight);
         var measureBackground:IMeasureDisplayObject = this.currentBackgroundSkin as IMeasureDisplayObject;
         if(this.currentBackgroundSkin is IValidating)
         {
            IValidating(this.currentBackgroundSkin).validate();
         }
         var newWidth:Number = this._explicitWidth;
         var newHeight:Number = this._explicitHeight;
         var newMinWidth:Number = this._explicitMinWidth;
         var newMinHeight:Number = this._explicitMinHeight;
         if(needsWidth)
         {
            if(this._measureViewPort)
            {
               newWidth = this._viewPort.visibleWidth;
            }
            else
            {
               newWidth = 0;
            }
            newWidth += this._rightViewPortOffset + this._leftViewPortOffset;
            if(this.currentBackgroundSkin !== null && this.currentBackgroundSkin.width > newWidth)
            {
               newWidth = this.currentBackgroundSkin.width;
            }
         }
         if(needsHeight)
         {
            if(this._measureViewPort)
            {
               newHeight = this._viewPort.visibleHeight;
            }
            else
            {
               newHeight = 0;
            }
            newHeight += this._bottomViewPortOffset + this._topViewPortOffset;
            if(this.currentBackgroundSkin !== null && this.currentBackgroundSkin.height > newHeight)
            {
               newHeight = this.currentBackgroundSkin.height;
            }
         }
         if(needsMinWidth)
         {
            if(this._measureViewPort)
            {
               newMinWidth = this._viewPort.minVisibleWidth;
            }
            else
            {
               newMinWidth = 0;
            }
            newMinWidth += this._rightViewPortOffset + this._leftViewPortOffset;
            if(this.currentBackgroundSkin !== null)
            {
               if(measureBackground !== null)
               {
                  if(measureBackground.minWidth > newMinWidth)
                  {
                     newMinWidth = measureBackground.minWidth;
                  }
               }
               else if(this._explicitBackgroundMinWidth > newMinWidth)
               {
                  newMinWidth = this._explicitBackgroundMinWidth;
               }
            }
         }
         if(needsMinHeight)
         {
            if(this._measureViewPort)
            {
               newMinHeight = this._viewPort.minVisibleHeight;
            }
            else
            {
               newMinHeight = 0;
            }
            newMinHeight += this._bottomViewPortOffset + this._topViewPortOffset;
            if(this.currentBackgroundSkin !== null)
            {
               if(measureBackground !== null)
               {
                  if(measureBackground.minHeight > newMinHeight)
                  {
                     newMinHeight = measureBackground.minHeight;
                  }
               }
               else if(this._explicitBackgroundMinHeight > newMinHeight)
               {
                  newMinHeight = this._explicitBackgroundMinHeight;
               }
            }
         }
         return this.saveMeasurements(newWidth,newHeight,newMinWidth,newMinHeight);
      }
      
      protected function createScrollBars() : void
      {
         var horizontalScrollBarStyleName:String = null;
         var verticalScrollBarStyleName:String = null;
         if(this.horizontalScrollBar)
         {
            this.horizontalScrollBar.removeEventListener("beginInteraction",horizontalScrollBar_beginInteractionHandler);
            this.horizontalScrollBar.removeEventListener("endInteraction",horizontalScrollBar_endInteractionHandler);
            this.horizontalScrollBar.removeEventListener("change",horizontalScrollBar_changeHandler);
            this.removeRawChildInternal(DisplayObject(this.horizontalScrollBar),true);
            this.horizontalScrollBar = null;
         }
         if(this.verticalScrollBar)
         {
            this.verticalScrollBar.removeEventListener("beginInteraction",verticalScrollBar_beginInteractionHandler);
            this.verticalScrollBar.removeEventListener("endInteraction",verticalScrollBar_endInteractionHandler);
            this.verticalScrollBar.removeEventListener("change",verticalScrollBar_changeHandler);
            this.removeRawChildInternal(DisplayObject(this.verticalScrollBar),true);
            this.verticalScrollBar = null;
         }
         if(this._scrollBarDisplayMode != "none" && this._horizontalScrollPolicy != "off" && this._horizontalScrollBarFactory != null)
         {
            this.horizontalScrollBar = IScrollBar(this._horizontalScrollBarFactory());
            if(this.horizontalScrollBar is IDirectionalScrollBar)
            {
               IDirectionalScrollBar(this.horizontalScrollBar).direction = "horizontal";
            }
            horizontalScrollBarStyleName = this._customHorizontalScrollBarStyleName ?? this.horizontalScrollBarStyleName;
            this.horizontalScrollBar.styleNameList.add(horizontalScrollBarStyleName);
            this.horizontalScrollBar.addEventListener("change",horizontalScrollBar_changeHandler);
            this.horizontalScrollBar.addEventListener("beginInteraction",horizontalScrollBar_beginInteractionHandler);
            this.horizontalScrollBar.addEventListener("endInteraction",horizontalScrollBar_endInteractionHandler);
            this.addRawChildInternal(DisplayObject(this.horizontalScrollBar));
         }
         if(this._scrollBarDisplayMode != "none" && this._verticalScrollPolicy != "off" && this._verticalScrollBarFactory != null)
         {
            this.verticalScrollBar = IScrollBar(this._verticalScrollBarFactory());
            if(this.verticalScrollBar is IDirectionalScrollBar)
            {
               IDirectionalScrollBar(this.verticalScrollBar).direction = "vertical";
            }
            verticalScrollBarStyleName = this._customVerticalScrollBarStyleName ?? this.verticalScrollBarStyleName;
            this.verticalScrollBar.styleNameList.add(verticalScrollBarStyleName);
            this.verticalScrollBar.addEventListener("change",verticalScrollBar_changeHandler);
            this.verticalScrollBar.addEventListener("beginInteraction",verticalScrollBar_beginInteractionHandler);
            this.verticalScrollBar.addEventListener("endInteraction",verticalScrollBar_endInteractionHandler);
            this.addRawChildInternal(DisplayObject(this.verticalScrollBar));
         }
      }
      
      protected function refreshBackgroundSkin() : void
      {
         var measureSkin:IMeasureDisplayObject = null;
         var newCurrentBackgroundSkin:DisplayObject = this.getCurrentBackgroundSkin();
         if(this.currentBackgroundSkin !== newCurrentBackgroundSkin)
         {
            this.removeCurrentBackgroundSkin(this.currentBackgroundSkin);
            this.currentBackgroundSkin = newCurrentBackgroundSkin;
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
               this.addRawChildAtInternal(this.currentBackgroundSkin,0);
            }
         }
      }
      
      protected function getCurrentBackgroundSkin() : DisplayObject
      {
         var newCurrentBackgroundSkin:DisplayObject = this._backgroundSkin;
         if(!this._isEnabled && this._backgroundDisabledSkin !== null)
         {
            newCurrentBackgroundSkin = this._backgroundDisabledSkin;
         }
         return newCurrentBackgroundSkin;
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
            this.removeRawChildInternal(skin);
         }
      }
      
      protected function refreshScrollBarStyles() : void
      {
         var propertyValue:Object = null;
         if(this.horizontalScrollBar)
         {
            for(var propertyName:String in this._horizontalScrollBarProperties)
            {
               propertyValue = this._horizontalScrollBarProperties[propertyName];
               this.horizontalScrollBar[propertyName] = propertyValue;
            }
            if(this._horizontalScrollBarHideTween)
            {
               Starling.juggler.remove(this._horizontalScrollBarHideTween);
               this._horizontalScrollBarHideTween = null;
            }
            this.horizontalScrollBar.alpha = this._scrollBarDisplayMode == "float" ? 0 : 1;
         }
         if(this.verticalScrollBar)
         {
            for(propertyName in this._verticalScrollBarProperties)
            {
               propertyValue = this._verticalScrollBarProperties[propertyName];
               this.verticalScrollBar[propertyName] = propertyValue;
            }
            if(this._verticalScrollBarHideTween)
            {
               Starling.juggler.remove(this._verticalScrollBarHideTween);
               this._verticalScrollBarHideTween = null;
            }
            this.verticalScrollBar.alpha = this._scrollBarDisplayMode == "float" ? 0 : 1;
         }
      }
      
      protected function refreshEnabled() : void
      {
         if(this._viewPort)
         {
            this._viewPort.isEnabled = this._isEnabled;
         }
         if(this.horizontalScrollBar)
         {
            this.horizontalScrollBar.isEnabled = this._isEnabled;
         }
         if(this.verticalScrollBar)
         {
            this.verticalScrollBar.isEnabled = this._isEnabled;
         }
      }
      
      override protected function refreshFocusIndicator() : void
      {
         if(this._focusIndicatorSkin)
         {
            if(this._hasFocus && this._showFocus)
            {
               if(this._focusIndicatorSkin.parent != this)
               {
                  this.addRawChildInternal(this._focusIndicatorSkin);
               }
               else
               {
                  this.setRawChildIndexInternal(this._focusIndicatorSkin,this.numRawChildrenInternal - 1);
               }
            }
            else if(this._focusIndicatorSkin.parent == this)
            {
               this.removeRawChildInternal(this._focusIndicatorSkin,false);
            }
            this._focusIndicatorSkin.x = this._focusPaddingLeft;
            this._focusIndicatorSkin.y = this._focusPaddingTop;
            this._focusIndicatorSkin.width = this.actualWidth - this._focusPaddingLeft - this._focusPaddingRight;
            this._focusIndicatorSkin.height = this.actualHeight - this._focusPaddingTop - this._focusPaddingBottom;
         }
      }
      
      protected function refreshViewPortBoundsForMeasurement() : void
      {
         var backgroundMinWidth:Number = NaN;
         var backgroundMinHeight:Number = NaN;
         var horizontalWidthOffset:Number = this._leftViewPortOffset + this._rightViewPortOffset;
         var verticalHeightOffset:Number = this._topViewPortOffset + this._bottomViewPortOffset;
         resetFluidChildDimensionsForMeasurement(this.currentBackgroundSkin,this._explicitWidth,this._explicitHeight,this._explicitMinWidth,this._explicitMinHeight,this._explicitMaxWidth,this._explicitMaxHeight,this._explicitBackgroundWidth,this._explicitBackgroundHeight,this._explicitBackgroundMinWidth,this._explicitBackgroundMinHeight,this._explicitBackgroundMaxWidth,this._explicitBackgroundMaxHeight);
         var measureBackground:IMeasureDisplayObject = this.currentBackgroundSkin as IMeasureDisplayObject;
         if(this.currentBackgroundSkin is IValidating)
         {
            IValidating(this.currentBackgroundSkin).validate();
         }
         var viewPortMinWidth:Number = this._explicitMinWidth;
         if(viewPortMinWidth !== viewPortMinWidth || this._explicitViewPortMinWidth > viewPortMinWidth)
         {
            viewPortMinWidth = this._explicitViewPortMinWidth;
         }
         if(viewPortMinWidth !== viewPortMinWidth || this._explicitWidth > viewPortMinWidth)
         {
            viewPortMinWidth = this._explicitWidth;
         }
         if(this.currentBackgroundSkin !== null)
         {
            backgroundMinWidth = this.currentBackgroundSkin.width;
            if(measureBackground !== null)
            {
               backgroundMinWidth = measureBackground.minWidth;
            }
            if(viewPortMinWidth !== viewPortMinWidth || backgroundMinWidth > viewPortMinWidth)
            {
               viewPortMinWidth = backgroundMinWidth;
            }
         }
         viewPortMinWidth -= horizontalWidthOffset;
         var viewPortMinHeight:Number = this._explicitMinHeight;
         if(viewPortMinHeight !== viewPortMinHeight || this._explicitViewPortMinHeight > viewPortMinHeight)
         {
            viewPortMinHeight = this._explicitViewPortMinHeight;
         }
         if(viewPortMinHeight !== viewPortMinHeight || this._explicitHeight > viewPortMinHeight)
         {
            viewPortMinHeight = this._explicitHeight;
         }
         if(this.currentBackgroundSkin !== null)
         {
            backgroundMinHeight = this.currentBackgroundSkin.height;
            if(measureBackground !== null)
            {
               backgroundMinHeight = measureBackground.minHeight;
            }
            if(viewPortMinHeight !== viewPortMinHeight || backgroundMinHeight > viewPortMinHeight)
            {
               viewPortMinHeight = backgroundMinHeight;
            }
         }
         viewPortMinHeight -= verticalHeightOffset;
         var oldIgnoreViewPortResizing:Boolean = this.ignoreViewPortResizing;
         this.ignoreViewPortResizing = true;
         this._viewPort.visibleWidth = this._explicitWidth - horizontalWidthOffset;
         this._viewPort.minVisibleWidth = this._explicitMinWidth - horizontalWidthOffset;
         this._viewPort.maxVisibleWidth = this._explicitMaxWidth - horizontalWidthOffset;
         this._viewPort.minWidth = viewPortMinWidth;
         this._viewPort.visibleHeight = this._explicitHeight - verticalHeightOffset;
         this._viewPort.minVisibleHeight = this._explicitMinHeight - verticalHeightOffset;
         this._viewPort.maxVisibleHeight = this._explicitMaxHeight - verticalHeightOffset;
         this._viewPort.minHeight = viewPortMinHeight;
         this._viewPort.validate();
         this.ignoreViewPortResizing = oldIgnoreViewPortResizing;
      }
      
      protected function refreshViewPortBoundsForLayout() : void
      {
         var horizontalWidthOffset:Number = this._leftViewPortOffset + this._rightViewPortOffset;
         var verticalHeightOffset:Number = this._topViewPortOffset + this._bottomViewPortOffset;
         var oldIgnoreViewPortResizing:Boolean = this.ignoreViewPortResizing;
         this.ignoreViewPortResizing = true;
         var visibleWidth:Number = this.actualWidth - horizontalWidthOffset;
         if(this._viewPort.visibleWidth != visibleWidth)
         {
            this._viewPort.visibleWidth = visibleWidth;
         }
         this._viewPort.minVisibleWidth = this.actualWidth - horizontalWidthOffset;
         this._viewPort.maxVisibleWidth = this._explicitMaxWidth - horizontalWidthOffset;
         this._viewPort.minWidth = visibleWidth;
         var visibleHeight:Number = this.actualHeight - verticalHeightOffset;
         if(this._viewPort.visibleHeight != visibleHeight)
         {
            this._viewPort.visibleHeight = visibleHeight;
         }
         this._viewPort.minVisibleHeight = this.actualMinHeight - verticalHeightOffset;
         this._viewPort.maxVisibleHeight = this._explicitMaxHeight - verticalHeightOffset;
         this._viewPort.minHeight = visibleHeight;
         this.ignoreViewPortResizing = oldIgnoreViewPortResizing;
         this._viewPort.validate();
      }
      
      protected function refreshScrollValues() : void
      {
         this.refreshScrollSteps();
         var oldMaxHSP:Number = this._maxHorizontalScrollPosition;
         var oldMaxVSP:Number = this._maxVerticalScrollPosition;
         this.refreshMinAndMaxScrollPositions();
         var maximumPositionsChanged:Boolean = this._maxHorizontalScrollPosition != oldMaxHSP || this._maxVerticalScrollPosition != oldMaxVSP;
         if(maximumPositionsChanged && this._touchPointID < 0)
         {
            this.clampScrollPositions();
         }
         this.refreshPageCount();
         this.refreshPageIndices();
      }
      
      protected function clampScrollPositions() : void
      {
         var targetHorizontalScrollPosition:Number = NaN;
         var targetVerticalScrollPosition:Number = NaN;
         if(!this._horizontalAutoScrollTween)
         {
            if(this._snapToPages)
            {
               this._horizontalScrollPosition = roundToNearest(this._horizontalScrollPosition,this.actualPageWidth);
            }
            targetHorizontalScrollPosition = this._horizontalScrollPosition;
            if(targetHorizontalScrollPosition < this._minHorizontalScrollPosition)
            {
               targetHorizontalScrollPosition = this._minHorizontalScrollPosition;
            }
            else if(targetHorizontalScrollPosition > this._maxHorizontalScrollPosition)
            {
               targetHorizontalScrollPosition = this._maxHorizontalScrollPosition;
            }
            this.horizontalScrollPosition = targetHorizontalScrollPosition;
         }
         if(!this._verticalAutoScrollTween)
         {
            if(this._snapToPages)
            {
               this._verticalScrollPosition = roundToNearest(this._verticalScrollPosition,this.actualPageHeight);
            }
            targetVerticalScrollPosition = this._verticalScrollPosition;
            if(targetVerticalScrollPosition < this._minVerticalScrollPosition)
            {
               targetVerticalScrollPosition = this._minVerticalScrollPosition;
            }
            else if(targetVerticalScrollPosition > this._maxVerticalScrollPosition)
            {
               targetVerticalScrollPosition = this._maxVerticalScrollPosition;
            }
            this.verticalScrollPosition = targetVerticalScrollPosition;
         }
      }
      
      protected function refreshScrollSteps() : void
      {
         if(this.explicitHorizontalScrollStep !== this.explicitHorizontalScrollStep)
         {
            if(this._viewPort)
            {
               this.actualHorizontalScrollStep = this._viewPort.horizontalScrollStep;
            }
            else
            {
               this.actualHorizontalScrollStep = 1;
            }
         }
         else
         {
            this.actualHorizontalScrollStep = this.explicitHorizontalScrollStep;
         }
         if(this.explicitVerticalScrollStep !== this.explicitVerticalScrollStep)
         {
            if(this._viewPort)
            {
               this.actualVerticalScrollStep = this._viewPort.verticalScrollStep;
            }
            else
            {
               this.actualVerticalScrollStep = 1;
            }
         }
         else
         {
            this.actualVerticalScrollStep = this.explicitVerticalScrollStep;
         }
      }
      
      protected function refreshMinAndMaxScrollPositions() : void
      {
         var visibleViewPortWidth:Number = this.actualWidth - (this._leftViewPortOffset + this._rightViewPortOffset);
         var visibleViewPortHeight:Number = this.actualHeight - (this._topViewPortOffset + this._bottomViewPortOffset);
         if(this.explicitPageWidth !== this.explicitPageWidth)
         {
            this.actualPageWidth = visibleViewPortWidth;
         }
         if(this.explicitPageHeight !== this.explicitPageHeight)
         {
            this.actualPageHeight = visibleViewPortHeight;
         }
         if(this._viewPort)
         {
            this._minHorizontalScrollPosition = this._viewPort.contentX;
            if(this._viewPort.width == Infinity)
            {
               this._maxHorizontalScrollPosition = Infinity;
            }
            else
            {
               this._maxHorizontalScrollPosition = this._minHorizontalScrollPosition + this._viewPort.width - visibleViewPortWidth;
            }
            if(this._maxHorizontalScrollPosition < this._minHorizontalScrollPosition)
            {
               this._maxHorizontalScrollPosition = this._minHorizontalScrollPosition;
            }
            this._minVerticalScrollPosition = this._viewPort.contentY;
            if(this._viewPort.height == Infinity)
            {
               this._maxVerticalScrollPosition = Infinity;
            }
            else
            {
               this._maxVerticalScrollPosition = this._minVerticalScrollPosition + this._viewPort.height - visibleViewPortHeight;
            }
            if(this._maxVerticalScrollPosition < this._minVerticalScrollPosition)
            {
               this._maxVerticalScrollPosition = this._minVerticalScrollPosition;
            }
         }
         else
         {
            this._minHorizontalScrollPosition = 0;
            this._minVerticalScrollPosition = 0;
            this._maxHorizontalScrollPosition = 0;
            this._maxVerticalScrollPosition = 0;
         }
      }
      
      protected function refreshPageCount() : void
      {
         var horizontalScrollRange:Number = NaN;
         var unroundedPageIndex:Number = NaN;
         var nearestPageIndex:int = 0;
         var verticalScrollRange:Number = NaN;
         if(this._snapToPages)
         {
            horizontalScrollRange = this._maxHorizontalScrollPosition - this._minHorizontalScrollPosition;
            if(horizontalScrollRange == Infinity)
            {
               if(this._minHorizontalScrollPosition == -Infinity)
               {
                  this._minHorizontalPageIndex = -2147483648;
               }
               else
               {
                  this._minHorizontalPageIndex = 0;
               }
               this._maxHorizontalPageIndex = 2147483647;
            }
            else
            {
               this._minHorizontalPageIndex = 0;
               unroundedPageIndex = horizontalScrollRange / this.actualPageWidth;
               nearestPageIndex = Math.round(unroundedPageIndex);
               if(MathUtil.isEquivalent(unroundedPageIndex,nearestPageIndex,0.01))
               {
                  this._maxHorizontalPageIndex = nearestPageIndex;
               }
               else
               {
                  this._maxHorizontalPageIndex = Math.ceil(unroundedPageIndex);
               }
            }
            verticalScrollRange = this._maxVerticalScrollPosition - this._minVerticalScrollPosition;
            if(verticalScrollRange == Infinity)
            {
               if(this._minVerticalScrollPosition == -Infinity)
               {
                  this._minVerticalPageIndex = -2147483648;
               }
               else
               {
                  this._minVerticalPageIndex = 0;
               }
               this._maxVerticalPageIndex = 2147483647;
            }
            else
            {
               this._minVerticalPageIndex = 0;
               unroundedPageIndex = verticalScrollRange / this.actualPageHeight;
               nearestPageIndex = Math.round(unroundedPageIndex);
               if(MathUtil.isEquivalent(unroundedPageIndex,nearestPageIndex,0.01))
               {
                  this._maxVerticalPageIndex = nearestPageIndex;
               }
               else
               {
                  this._maxVerticalPageIndex = Math.ceil(unroundedPageIndex);
               }
            }
         }
         else
         {
            this._maxHorizontalPageIndex = 0;
            this._maxHorizontalPageIndex = 0;
            this._minVerticalPageIndex = 0;
            this._maxVerticalPageIndex = 0;
         }
      }
      
      protected function refreshPageIndices() : void
      {
         var unroundedPageIndex:Number = NaN;
         var adjustedHorizontalScrollPosition:Number = NaN;
         var nearestPageIndex:int = 0;
         var adjustedVerticalScrollPosition:Number = NaN;
         if(!this._horizontalAutoScrollTween && !this.hasPendingHorizontalPageIndex)
         {
            if(this._snapToPages)
            {
               if(this._horizontalScrollPosition == this._maxHorizontalScrollPosition)
               {
                  this._horizontalPageIndex = this._maxHorizontalPageIndex;
               }
               else if(this._horizontalScrollPosition == this._minHorizontalScrollPosition)
               {
                  this._horizontalPageIndex = this._minHorizontalPageIndex;
               }
               else
               {
                  if(this._minHorizontalScrollPosition == -Infinity && this._horizontalScrollPosition < 0)
                  {
                     unroundedPageIndex = this._horizontalScrollPosition / this.actualPageWidth;
                  }
                  else if(this._maxHorizontalScrollPosition == Infinity && this._horizontalScrollPosition >= 0)
                  {
                     unroundedPageIndex = this._horizontalScrollPosition / this.actualPageWidth;
                  }
                  else
                  {
                     adjustedHorizontalScrollPosition = this._horizontalScrollPosition - this._minHorizontalScrollPosition;
                     unroundedPageIndex = adjustedHorizontalScrollPosition / this.actualPageWidth;
                  }
                  nearestPageIndex = Math.round(unroundedPageIndex);
                  if(unroundedPageIndex != nearestPageIndex && MathUtil.isEquivalent(unroundedPageIndex,nearestPageIndex,0.01))
                  {
                     this._horizontalPageIndex = nearestPageIndex;
                  }
                  else
                  {
                     this._horizontalPageIndex = Math.floor(unroundedPageIndex);
                  }
               }
            }
            else
            {
               this._horizontalPageIndex = this._minHorizontalPageIndex;
            }
            if(this._horizontalPageIndex < this._minHorizontalPageIndex)
            {
               this._horizontalPageIndex = this._minHorizontalPageIndex;
            }
            if(this._horizontalPageIndex > this._maxHorizontalPageIndex)
            {
               this._horizontalPageIndex = this._maxHorizontalPageIndex;
            }
         }
         if(!this._verticalAutoScrollTween && !this.hasPendingVerticalPageIndex)
         {
            if(this._snapToPages)
            {
               if(this._verticalScrollPosition == this._maxVerticalScrollPosition)
               {
                  this._verticalPageIndex = this._maxVerticalPageIndex;
               }
               else if(this._verticalScrollPosition == this._minVerticalScrollPosition)
               {
                  this._verticalPageIndex = this._minVerticalPageIndex;
               }
               else
               {
                  if(this._minVerticalScrollPosition == -Infinity && this._verticalScrollPosition < 0)
                  {
                     unroundedPageIndex = this._verticalScrollPosition / this.actualPageHeight;
                  }
                  else if(this._maxVerticalScrollPosition == Infinity && this._verticalScrollPosition >= 0)
                  {
                     unroundedPageIndex = this._verticalScrollPosition / this.actualPageHeight;
                  }
                  else
                  {
                     adjustedVerticalScrollPosition = this._verticalScrollPosition - this._minVerticalScrollPosition;
                     unroundedPageIndex = adjustedVerticalScrollPosition / this.actualPageHeight;
                  }
                  nearestPageIndex = Math.round(unroundedPageIndex);
                  if(unroundedPageIndex != nearestPageIndex && MathUtil.isEquivalent(unroundedPageIndex,nearestPageIndex,0.01))
                  {
                     this._verticalPageIndex = nearestPageIndex;
                  }
                  else
                  {
                     this._verticalPageIndex = Math.floor(unroundedPageIndex);
                  }
               }
            }
            else
            {
               this._verticalPageIndex = this._minVerticalScrollPosition;
            }
            if(this._verticalPageIndex < this._minVerticalScrollPosition)
            {
               this._verticalPageIndex = this._minVerticalScrollPosition;
            }
            if(this._verticalPageIndex > this._maxVerticalPageIndex)
            {
               this._verticalPageIndex = this._maxVerticalPageIndex;
            }
         }
      }
      
      protected function refreshScrollBarValues() : void
      {
         if(this.horizontalScrollBar)
         {
            this.horizontalScrollBar.minimum = this._minHorizontalScrollPosition;
            this.horizontalScrollBar.maximum = this._maxHorizontalScrollPosition;
            this.horizontalScrollBar.value = this._horizontalScrollPosition;
            this.horizontalScrollBar.page = (this._maxHorizontalScrollPosition - this._minHorizontalScrollPosition) * this.actualPageWidth / this._viewPort.width;
            this.horizontalScrollBar.step = this.actualHorizontalScrollStep;
         }
         if(this.verticalScrollBar)
         {
            this.verticalScrollBar.minimum = this._minVerticalScrollPosition;
            this.verticalScrollBar.maximum = this._maxVerticalScrollPosition;
            this.verticalScrollBar.value = this._verticalScrollPosition;
            this.verticalScrollBar.page = (this._maxVerticalScrollPosition - this._minVerticalScrollPosition) * this.actualPageHeight / this._viewPort.height;
            this.verticalScrollBar.step = this.actualVerticalScrollStep;
         }
      }
      
      protected function showOrHideChildren() : void
      {
         var childCount:int = this.numRawChildrenInternal;
         if(this.verticalScrollBar)
         {
            this.verticalScrollBar.visible = this._hasVerticalScrollBar;
            this.verticalScrollBar.touchable = this._hasVerticalScrollBar && this._interactionMode != "touch";
            this.setRawChildIndexInternal(DisplayObject(this.verticalScrollBar),childCount - 1);
         }
         if(this.horizontalScrollBar)
         {
            this.horizontalScrollBar.visible = this._hasHorizontalScrollBar;
            this.horizontalScrollBar.touchable = this._hasHorizontalScrollBar && this._interactionMode != "touch";
            if(this.verticalScrollBar)
            {
               this.setRawChildIndexInternal(DisplayObject(this.horizontalScrollBar),childCount - 2);
            }
            else
            {
               this.setRawChildIndexInternal(DisplayObject(this.horizontalScrollBar),childCount - 1);
            }
         }
         if(this.currentBackgroundSkin)
         {
            if(this._autoHideBackground)
            {
               this.currentBackgroundSkin.visible = this._viewPort.width <= this.actualWidth || this._viewPort.height <= this.actualHeight || this._horizontalScrollPosition < 0 || this._horizontalScrollPosition > this._maxHorizontalScrollPosition || this._verticalScrollPosition < 0 || this._verticalScrollPosition > this._maxVerticalScrollPosition;
            }
            else
            {
               this.currentBackgroundSkin.visible = true;
            }
         }
      }
      
      protected function calculateViewPortOffsetsForFixedHorizontalScrollBar(forceScrollBars:Boolean = false, useActualBounds:Boolean = false) : void
      {
         var scrollerWidth:Number = NaN;
         var totalWidth:Number = NaN;
         if(this.horizontalScrollBar && (this._measureViewPort || useActualBounds))
         {
            scrollerWidth = useActualBounds ? this.actualWidth : this._explicitWidth;
            if(!useActualBounds && !forceScrollBars && scrollerWidth !== scrollerWidth)
            {
               scrollerWidth = this._viewPort.visibleWidth + this._leftViewPortOffset + this._rightViewPortOffset;
            }
            totalWidth = this._viewPort.width + this._leftViewPortOffset + this._rightViewPortOffset;
            if(forceScrollBars || this._horizontalScrollPolicy === "on" || (totalWidth > scrollerWidth || totalWidth > this._explicitMaxWidth) && this._horizontalScrollPolicy !== "off")
            {
               this._hasHorizontalScrollBar = true;
               if(this._scrollBarDisplayMode === "fixed")
               {
                  if(this._horizontalScrollBarPosition === "top")
                  {
                     this._topViewPortOffset += this.horizontalScrollBar.height;
                  }
                  else
                  {
                     this._bottomViewPortOffset += this.horizontalScrollBar.height;
                  }
               }
            }
            else
            {
               this._hasHorizontalScrollBar = false;
            }
         }
         else
         {
            this._hasHorizontalScrollBar = false;
         }
      }
      
      protected function calculateViewPortOffsetsForFixedVerticalScrollBar(forceScrollBars:Boolean = false, useActualBounds:Boolean = false) : void
      {
         var scrollerHeight:Number = NaN;
         var totalHeight:Number = NaN;
         if(this.verticalScrollBar && (this._measureViewPort || useActualBounds))
         {
            scrollerHeight = useActualBounds ? this.actualHeight : this._explicitHeight;
            if(!useActualBounds && !forceScrollBars && scrollerHeight !== scrollerHeight)
            {
               scrollerHeight = this._viewPort.visibleHeight + this._topViewPortOffset + this._bottomViewPortOffset;
            }
            totalHeight = this._viewPort.height + this._topViewPortOffset + this._bottomViewPortOffset;
            if(forceScrollBars || this._verticalScrollPolicy === "on" || (totalHeight > scrollerHeight || totalHeight > this._explicitMaxHeight) && this._verticalScrollPolicy !== "off")
            {
               this._hasVerticalScrollBar = true;
               if(this._scrollBarDisplayMode === "fixed")
               {
                  if(this._verticalScrollBarPosition === "left")
                  {
                     this._leftViewPortOffset += this.verticalScrollBar.width;
                  }
                  else
                  {
                     this._rightViewPortOffset += this.verticalScrollBar.width;
                  }
               }
            }
            else
            {
               this._hasVerticalScrollBar = false;
            }
         }
         else
         {
            this._hasVerticalScrollBar = false;
         }
      }
      
      protected function calculateViewPortOffsets(forceScrollBars:Boolean = false, useActualBounds:Boolean = false) : void
      {
         this._topViewPortOffset = this._paddingTop;
         this._rightViewPortOffset = this._paddingRight;
         this._bottomViewPortOffset = this._paddingBottom;
         this._leftViewPortOffset = this._paddingLeft;
         this.calculateViewPortOffsetsForFixedHorizontalScrollBar(forceScrollBars,useActualBounds);
         this.calculateViewPortOffsetsForFixedVerticalScrollBar(forceScrollBars,useActualBounds);
         if(this._scrollBarDisplayMode == "fixed" && this._hasVerticalScrollBar && !this._hasHorizontalScrollBar)
         {
            this.calculateViewPortOffsetsForFixedHorizontalScrollBar(forceScrollBars,useActualBounds);
         }
      }
      
      protected function refreshInteractionModeEvents() : void
      {
         if(this._interactionMode == "touch" || this._interactionMode == "touchAndScrollBars")
         {
            this.addEventListener("touch",scroller_touchHandler);
         }
         else
         {
            this.removeEventListener("touch",scroller_touchHandler);
         }
         if((this._interactionMode == "mouse" || this._interactionMode == "touchAndScrollBars") && this._scrollBarDisplayMode == "float")
         {
            if(this.horizontalScrollBar)
            {
               this.horizontalScrollBar.addEventListener("touch",horizontalScrollBar_touchHandler);
            }
            if(this.verticalScrollBar)
            {
               this.verticalScrollBar.addEventListener("touch",verticalScrollBar_touchHandler);
            }
         }
         else
         {
            if(this.horizontalScrollBar)
            {
               this.horizontalScrollBar.removeEventListener("touch",horizontalScrollBar_touchHandler);
            }
            if(this.verticalScrollBar)
            {
               this.verticalScrollBar.removeEventListener("touch",verticalScrollBar_touchHandler);
            }
         }
      }
      
      protected function layoutChildren() : void
      {
         var starling:Starling = null;
         var pixelSize:Number = NaN;
         var visibleWidth:Number = this.actualWidth - this._leftViewPortOffset - this._rightViewPortOffset;
         var visibleHeight:Number = this.actualHeight - this._topViewPortOffset - this._bottomViewPortOffset;
         if(this.currentBackgroundSkin !== null)
         {
            this.currentBackgroundSkin.width = this.actualWidth;
            this.currentBackgroundSkin.height = this.actualHeight;
         }
         if(this._snapScrollPositionsToPixels)
         {
            starling = this.stage !== null ? this.stage.starling : Starling.current;
            pixelSize = 1 / starling.contentScaleFactor;
            this._viewPort.x = Math.round((this._leftViewPortOffset - this._horizontalScrollPosition) / pixelSize) * pixelSize;
            this._viewPort.y = Math.round((this._topViewPortOffset - this._verticalScrollPosition) / pixelSize) * pixelSize;
         }
         else
         {
            this._viewPort.x = this._leftViewPortOffset - this._horizontalScrollPosition;
            this._viewPort.y = this._topViewPortOffset - this._verticalScrollPosition;
         }
         this.layoutPullViews();
         this.layoutScrollBars();
      }
      
      protected function layoutScrollBars() : void
      {
         var visibleWidth:Number = this.actualWidth - this._leftViewPortOffset - this._rightViewPortOffset;
         var visibleHeight:Number = this.actualHeight - this._topViewPortOffset - this._bottomViewPortOffset;
         if(this.horizontalScrollBar !== null)
         {
            this.horizontalScrollBar.validate();
         }
         if(this.verticalScrollBar !== null)
         {
            this.verticalScrollBar.validate();
         }
         if(this.horizontalScrollBar !== null)
         {
            if(this._horizontalScrollBarPosition === "top")
            {
               this.horizontalScrollBar.y = this._paddingTop;
            }
            else
            {
               this.horizontalScrollBar.y = this._topViewPortOffset + visibleHeight;
            }
            this.horizontalScrollBar.x = this._leftViewPortOffset;
            if(this._scrollBarDisplayMode !== "fixed")
            {
               this.horizontalScrollBar.y -= this.horizontalScrollBar.height;
               if((this._hasVerticalScrollBar || this._verticalScrollBarHideTween) && this.verticalScrollBar)
               {
                  this.horizontalScrollBar.width = visibleWidth - this.verticalScrollBar.width;
               }
               else
               {
                  this.horizontalScrollBar.width = visibleWidth;
               }
            }
            else
            {
               this.horizontalScrollBar.width = visibleWidth;
            }
         }
         if(this.verticalScrollBar !== null)
         {
            if(this._verticalScrollBarPosition === "left")
            {
               this.verticalScrollBar.x = this._paddingLeft;
            }
            else
            {
               this.verticalScrollBar.x = this._leftViewPortOffset + visibleWidth;
            }
            this.verticalScrollBar.y = this._topViewPortOffset;
            if(this._scrollBarDisplayMode !== "fixed")
            {
               this.verticalScrollBar.x -= this.verticalScrollBar.width;
               if((this._hasHorizontalScrollBar || this._horizontalScrollBarHideTween) && this.horizontalScrollBar)
               {
                  this.verticalScrollBar.height = visibleHeight - this.horizontalScrollBar.height;
               }
               else
               {
                  this.verticalScrollBar.height = visibleHeight;
               }
            }
            else
            {
               this.verticalScrollBar.height = visibleHeight;
            }
         }
      }
      
      protected function layoutPullViews() : void
      {
         var pullViewSize:Number = NaN;
         var finalRatio:Number = NaN;
         var scrollRatio:Number = NaN;
         var pullViewIndex:int = 0;
         var viewPortIndex:int = this.getRawChildIndexInternal(DisplayObject(this._viewPort));
         if(this._topPullView !== null)
         {
            if(this._topPullView is IValidating)
            {
               IValidating(this._topPullView).validate();
            }
            this._topPullView.x = this._topPullView.pivotX * this._topPullView.scaleX + (this.actualWidth - this._topPullView.width) / 2;
            if(this._topPullTween === null)
            {
               pullViewSize = this._topPullView.height;
               finalRatio = this._topPullViewRatio;
               if(this._verticalScrollPosition < this._minVerticalScrollPosition)
               {
                  scrollRatio = (this._minVerticalScrollPosition - this._verticalScrollPosition) / pullViewSize;
                  if(scrollRatio > finalRatio)
                  {
                     finalRatio = scrollRatio;
                  }
               }
               if(this._isTopPullViewActive && finalRatio < 1)
               {
                  finalRatio = 1;
               }
               if(finalRatio > 0)
               {
                  if(this._topPullViewDisplayMode === "fixed")
                  {
                     this._topPullView.y = this._topViewPortOffset + this._topPullView.pivotY * this._topPullView.scaleY;
                  }
                  else
                  {
                     this._topPullView.y = this._topViewPortOffset + this._topPullView.pivotY * this._topPullView.scaleY + finalRatio * pullViewSize - pullViewSize;
                  }
                  this._topPullView.visible = true;
                  this.refreshTopPullViewMask();
               }
               else
               {
                  this._topPullView.visible = false;
               }
            }
            pullViewIndex = this.getRawChildIndexInternal(this._topPullView);
            if(this._topPullViewDisplayMode === "fixed" && this._hasElasticEdges)
            {
               if(viewPortIndex < pullViewIndex)
               {
                  this.setRawChildIndexInternal(this._topPullView,viewPortIndex);
                  viewPortIndex++;
               }
            }
            else if(viewPortIndex > pullViewIndex)
            {
               this.removeRawChildInternal(this._topPullView);
               this.addRawChildAtInternal(this._topPullView,viewPortIndex);
               viewPortIndex--;
            }
         }
         if(this._rightPullView !== null)
         {
            if(this._rightPullView is IValidating)
            {
               IValidating(this._rightPullView).validate();
            }
            this._rightPullView.y = this._rightPullView.pivotY * this._rightPullView.scaleY + (this.actualHeight - this._rightPullView.height) / 2;
            if(this._rightPullTween === null)
            {
               pullViewSize = this._rightPullView.width;
               finalRatio = this._rightPullViewRatio;
               if(this._horizontalScrollPosition > this._maxHorizontalScrollPosition)
               {
                  scrollRatio = (this._horizontalScrollPosition - this._maxHorizontalScrollPosition) / pullViewSize;
                  if(scrollRatio > finalRatio)
                  {
                     finalRatio = scrollRatio;
                  }
               }
               if(this._isRightPullViewActive && finalRatio < 1)
               {
                  finalRatio = 1;
               }
               if(finalRatio > 0)
               {
                  if(this._rightPullViewDisplayMode === "fixed")
                  {
                     this._rightPullView.x = this._rightPullView.pivotX * this._rightPullView.scaleX + this.actualWidth - this._rightViewPortOffset - pullViewSize;
                  }
                  else
                  {
                     this._rightPullView.x = this._rightPullView.pivotX * this._rightPullView.scaleX + this.actualWidth - this._rightViewPortOffset - finalRatio * pullViewSize;
                  }
                  this._rightPullView.visible = true;
                  this.refreshRightPullViewMask();
               }
               else
               {
                  this._rightPullView.visible = false;
               }
            }
            pullViewIndex = this.getRawChildIndexInternal(this._rightPullView);
            if(this._rightPullViewDisplayMode === "fixed" && this._hasElasticEdges)
            {
               if(viewPortIndex < pullViewIndex)
               {
                  this.setRawChildIndexInternal(this._rightPullView,viewPortIndex);
                  viewPortIndex++;
               }
            }
            else if(viewPortIndex > pullViewIndex)
            {
               this.removeRawChildInternal(this._rightPullView);
               this.addRawChildAtInternal(this._rightPullView,viewPortIndex);
               viewPortIndex--;
            }
         }
         if(this._bottomPullView !== null)
         {
            if(this._bottomPullView is IValidating)
            {
               IValidating(this._bottomPullView).validate();
            }
            this._bottomPullView.x = this._bottomPullView.pivotX * this._bottomPullView.scaleX + (this.actualWidth - this._bottomPullView.width) / 2;
            if(this._bottomPullTween === null)
            {
               pullViewSize = this._bottomPullView.height;
               finalRatio = this._bottomPullViewRatio;
               if(this._verticalScrollPosition > this._maxVerticalScrollPosition)
               {
                  scrollRatio = (this._verticalScrollPosition - this._maxVerticalScrollPosition) / pullViewSize;
                  if(scrollRatio > finalRatio)
                  {
                     finalRatio = scrollRatio;
                  }
               }
               if(this._isBottomPullViewActive && finalRatio < 1)
               {
                  finalRatio = 1;
               }
               if(finalRatio > 0)
               {
                  if(this._bottomPullViewDisplayMode === "fixed")
                  {
                     this._bottomPullView.y = this._bottomPullView.pivotY * this._bottomPullView.scaleY + this.actualHeight - this._bottomViewPortOffset - pullViewSize;
                  }
                  else
                  {
                     this._bottomPullView.y = this._bottomPullView.pivotY * this._bottomPullView.scaleY + this.actualHeight - this._bottomViewPortOffset - finalRatio * pullViewSize;
                  }
                  this._bottomPullView.visible = true;
                  this.refreshBottomPullViewMask();
               }
               else
               {
                  this._bottomPullView.visible = false;
               }
            }
            pullViewIndex = this.getRawChildIndexInternal(this._bottomPullView);
            if(this._bottomPullViewDisplayMode === "fixed" && this._hasElasticEdges)
            {
               if(viewPortIndex < pullViewIndex)
               {
                  this.setRawChildIndexInternal(this._bottomPullView,viewPortIndex);
                  viewPortIndex++;
               }
            }
            else if(viewPortIndex > pullViewIndex)
            {
               this.removeRawChildInternal(this._bottomPullView);
               this.addRawChildAtInternal(this._bottomPullView,viewPortIndex);
               viewPortIndex--;
            }
         }
         if(this._leftPullView !== null)
         {
            if(this._leftPullView is IValidating)
            {
               IValidating(this._leftPullView).validate();
            }
            this._leftPullView.y = this._leftPullView.pivotY * this._leftPullView.scaleY + (this.actualHeight - this._leftPullView.height) / 2;
            if(this._leftPullTween === null)
            {
               pullViewSize = this._leftPullView.width;
               finalRatio = this._leftPullViewRatio;
               if(this._horizontalScrollPosition < this._minHorizontalScrollPosition)
               {
                  scrollRatio = (this._minHorizontalScrollPosition - this._horizontalScrollPosition) / pullViewSize;
                  if(scrollRatio > finalRatio)
                  {
                     finalRatio = scrollRatio;
                  }
               }
               if(this._isLeftPullViewActive && finalRatio < 1)
               {
                  finalRatio = 1;
               }
               if(finalRatio > 0)
               {
                  if(this._leftPullViewDisplayMode === "fixed")
                  {
                     this._leftPullView.x = this._leftViewPortOffset + this._leftPullView.pivotX * this._leftPullView.scaleX;
                  }
                  else
                  {
                     this._leftPullView.x = this._leftViewPortOffset + this._leftPullView.pivotX * this._leftPullView.scaleX + finalRatio * pullViewSize - pullViewSize;
                  }
                  this._leftPullView.visible = true;
                  this.refreshLeftPullViewMask();
               }
               else
               {
                  this._leftPullView.visible = false;
               }
            }
            pullViewIndex = this.getRawChildIndexInternal(this._leftPullView);
            if(this._leftPullViewDisplayMode === "fixed" && this._hasElasticEdges)
            {
               if(viewPortIndex < pullViewIndex)
               {
                  this.setRawChildIndexInternal(this._leftPullView,viewPortIndex);
               }
            }
            else if(viewPortIndex > pullViewIndex)
            {
               this.removeRawChildInternal(this._leftPullView);
               this.addRawChildAtInternal(this._leftPullView,viewPortIndex);
            }
         }
      }
      
      protected function refreshTopPullViewMask() : void
      {
         var pullViewHeight:Number = this._topPullView.height / this._topPullView.scaleY;
         var mask:DisplayObject = this._topPullView.mask;
         var maskHeight:Number = pullViewHeight + (this._topPullView.y - this._topPullView.pivotY * this._topPullView.scaleY - this._paddingTop) / this._topPullView.scaleY;
         if(maskHeight < 0)
         {
            maskHeight = 0;
         }
         else if(maskHeight > pullViewHeight)
         {
            maskHeight = pullViewHeight;
         }
         mask.width = this._topPullView.width / this._topPullView.scaleX;
         mask.height = maskHeight;
         mask.x = 0;
         mask.y = pullViewHeight - maskHeight;
      }
      
      protected function refreshRightPullViewMask() : void
      {
         var pullViewWidth:Number = this._rightPullView.width / this._rightPullView.scaleX;
         var mask:DisplayObject = this._rightPullView.mask;
         var maskWidth:Number = this.actualWidth - this._rightViewPortOffset - (this._rightPullView.x - this._rightPullView.pivotX / this._rightPullView.scaleX) / this._rightPullView.scaleX;
         if(maskWidth < 0)
         {
            maskWidth = 0;
         }
         else if(maskWidth > pullViewWidth)
         {
            maskWidth = pullViewWidth;
         }
         mask.width = maskWidth;
         mask.height = this._rightPullView.height / this._rightPullView.scaleY;
         mask.x = 0;
         mask.y = 0;
      }
      
      protected function refreshBottomPullViewMask() : void
      {
         var pullViewHeight:Number = this._bottomPullView.height / this._bottomPullView.scaleY;
         var mask:DisplayObject = this._bottomPullView.mask;
         var maskHeight:Number = this.actualHeight - this._bottomViewPortOffset - (this._bottomPullView.y - this._bottomPullView.pivotY / this._bottomPullView.scaleY) / this._bottomPullView.scaleY;
         if(maskHeight < 0)
         {
            maskHeight = 0;
         }
         else if(maskHeight > pullViewHeight)
         {
            maskHeight = pullViewHeight;
         }
         mask.width = this._bottomPullView.width / this._bottomPullView.scaleX;
         mask.height = maskHeight;
         mask.x = 0;
         mask.y = 0;
      }
      
      protected function refreshLeftPullViewMask() : void
      {
         var pullViewWidth:Number = this._leftPullView.width / this._leftPullView.scaleX;
         var mask:DisplayObject = this._leftPullView.mask;
         var maskWidth:Number = pullViewWidth + (this._leftPullView.x - this._leftPullView.pivotX * this._leftPullView.scaleX - this._paddingLeft) / this._leftPullView.scaleX;
         if(maskWidth < 0)
         {
            maskWidth = 0;
         }
         else if(maskWidth > pullViewWidth)
         {
            maskWidth = pullViewWidth;
         }
         mask.width = maskWidth;
         mask.height = this._leftPullView.height / this._leftPullView.scaleY;
         mask.x = pullViewWidth - maskWidth;
         mask.y = 0;
      }
      
      protected function refreshMask() : void
      {
         if(!this._clipContent)
         {
            return;
         }
         var clipWidth:Number = this.actualWidth - this._leftViewPortOffset - this._rightViewPortOffset;
         if(clipWidth < 0)
         {
            clipWidth = 0;
         }
         var clipHeight:Number = this.actualHeight - this._topViewPortOffset - this._bottomViewPortOffset;
         if(clipHeight < 0)
         {
            clipHeight = 0;
         }
         var mask:Quad = this._viewPort.mask as Quad;
         if(!mask)
         {
            mask = new Quad(1,1,1044735);
            this._viewPort.mask = mask;
         }
         mask.x = this._horizontalScrollPosition;
         mask.y = this._verticalScrollPosition;
         mask.width = clipWidth;
         mask.height = clipHeight;
      }
      
      protected function get numRawChildrenInternal() : int
      {
         if(this is IScrollContainer)
         {
            return IScrollContainer(this).numRawChildren;
         }
         return this.numChildren;
      }
      
      protected function addRawChildInternal(child:DisplayObject) : DisplayObject
      {
         if(this is IScrollContainer)
         {
            return IScrollContainer(this).addRawChild(child);
         }
         return this.addChild(child);
      }
      
      protected function addRawChildAtInternal(child:DisplayObject, index:int) : DisplayObject
      {
         if(this is IScrollContainer)
         {
            return IScrollContainer(this).addRawChildAt(child,index);
         }
         return this.addChildAt(child,index);
      }
      
      protected function removeRawChildInternal(child:DisplayObject, dispose:Boolean = false) : DisplayObject
      {
         if(this is IScrollContainer)
         {
            return IScrollContainer(this).removeRawChild(child,dispose);
         }
         return this.removeChild(child,dispose);
      }
      
      protected function removeRawChildAtInternal(index:int, dispose:Boolean = false) : DisplayObject
      {
         if(this is IScrollContainer)
         {
            return IScrollContainer(this).removeRawChildAt(index,dispose);
         }
         return this.removeChildAt(index,dispose);
      }
      
      protected function getRawChildIndexInternal(child:DisplayObject) : int
      {
         if(this is IScrollContainer)
         {
            return IScrollContainer(this).getRawChildIndex(child);
         }
         return this.getChildIndex(child);
      }
      
      protected function setRawChildIndexInternal(child:DisplayObject, index:int) : void
      {
         if(this is IScrollContainer)
         {
            IScrollContainer(this).setRawChildIndex(child,index);
            return;
         }
         this.setChildIndex(child,index);
      }
      
      protected function updateHorizontalScrollFromTouchPosition(touchX:Number) : void
      {
         var offset:Number = this._startTouchX - touchX;
         var position:Number = this._startHorizontalScrollPosition + offset;
         var adjustedMinScrollPosition:Number = this._minHorizontalScrollPosition;
         if(this._isLeftPullViewActive && this._hasElasticEdges)
         {
            adjustedMinScrollPosition -= this._leftPullView.width;
         }
         var adjustedMaxScrollPosition:Number = this._maxHorizontalScrollPosition;
         if(this._isRightPullViewActive && this._hasElasticEdges)
         {
            adjustedMaxScrollPosition += this._rightPullView.width;
         }
         if(position < adjustedMinScrollPosition)
         {
            position -= (position - adjustedMinScrollPosition) * (1 - this._elasticity);
            if(this._leftPullView !== null && position < adjustedMinScrollPosition)
            {
               if(this._isLeftPullViewActive)
               {
                  this.leftPullViewRatio = 1;
               }
               else
               {
                  this.leftPullViewRatio = (adjustedMinScrollPosition - position) / this._leftPullView.width;
               }
            }
            if(this._rightPullView !== null && !this._isRightPullViewActive)
            {
               this.rightPullViewRatio = 0;
            }
            if(!this._hasElasticEdges || this._isRightPullViewActive && this._minHorizontalScrollPosition == this._maxHorizontalScrollPosition)
            {
               position = adjustedMinScrollPosition;
            }
         }
         else if(position > adjustedMaxScrollPosition)
         {
            position -= (position - adjustedMaxScrollPosition) * (1 - this._elasticity);
            if(this._rightPullView !== null && position > adjustedMaxScrollPosition)
            {
               if(this._isRightPullViewActive)
               {
                  this.rightPullViewRatio = 1;
               }
               else
               {
                  this.rightPullViewRatio = (position - adjustedMaxScrollPosition) / this._rightPullView.width;
               }
            }
            if(this._leftPullView !== null && !this._isLeftPullViewActive)
            {
               this.leftPullViewRatio = 0;
            }
            if(!this._hasElasticEdges || this._isLeftPullViewActive && this._minHorizontalScrollPosition == this._maxHorizontalScrollPosition)
            {
               position = adjustedMaxScrollPosition;
            }
         }
         else
         {
            if(this._leftPullView !== null && !this._isLeftPullViewActive)
            {
               this.leftPullViewRatio = 0;
            }
            if(this._rightPullView !== null && !this._isRightPullViewActive)
            {
               this.rightPullViewRatio = 0;
            }
         }
         if(this._leftPullViewRatio > 0)
         {
            if(this._leftPullTween !== null)
            {
               this._leftPullTween.dispatchEventWith("removeFromJuggler");
               this._leftPullTween = null;
            }
            this.invalidate("scroll");
         }
         if(this._rightPullViewRatio > 0)
         {
            if(this._rightPullTween !== null)
            {
               this._rightPullTween.dispatchEventWith("removeFromJuggler");
               this._rightPullTween = null;
            }
            this.invalidate("scroll");
         }
         this.horizontalScrollPosition = position;
      }
      
      protected function updateVerticalScrollFromTouchPosition(touchY:Number) : void
      {
         var offset:Number = this._startTouchY - touchY;
         var position:Number = this._startVerticalScrollPosition + offset;
         var adjustedMinScrollPosition:Number = this._minVerticalScrollPosition;
         if(this._isTopPullViewActive && this._hasElasticEdges)
         {
            adjustedMinScrollPosition -= this._topPullView.height;
         }
         var adjustedMaxScrollPosition:Number = this._maxVerticalScrollPosition;
         if(this._isBottomPullViewActive && this._hasElasticEdges)
         {
            adjustedMaxScrollPosition += this._bottomPullView.height;
         }
         if(position < adjustedMinScrollPosition)
         {
            position -= (position - adjustedMinScrollPosition) * (1 - this._elasticity);
            if(this._topPullView !== null && position < adjustedMinScrollPosition)
            {
               if(this._isTopPullViewActive)
               {
                  this.topPullViewRatio = 1;
               }
               else
               {
                  this.topPullViewRatio = (adjustedMinScrollPosition - position) / this._topPullView.height;
               }
            }
            if(this._bottomPullView !== null && !this._isBottomPullViewActive)
            {
               this.bottomPullViewRatio = 0;
            }
            if(!this._hasElasticEdges || this._isBottomPullViewActive && this._minVerticalScrollPosition == this._maxVerticalScrollPosition)
            {
               position = adjustedMinScrollPosition;
            }
         }
         else if(position > adjustedMaxScrollPosition)
         {
            position -= (position - adjustedMaxScrollPosition) * (1 - this._elasticity);
            if(this._bottomPullView !== null && position > adjustedMaxScrollPosition)
            {
               if(this._isBottomPullViewActive)
               {
                  this.bottomPullViewRatio = 1;
               }
               else
               {
                  this.bottomPullViewRatio = (position - adjustedMaxScrollPosition) / this._bottomPullView.height;
               }
            }
            if(this._topPullView !== null && !this._isTopPullViewActive)
            {
               this.topPullViewRatio = 0;
            }
            if(!this._hasElasticEdges || this._isTopPullViewActive && this._minVerticalScrollPosition == this._maxVerticalScrollPosition)
            {
               position = adjustedMaxScrollPosition;
            }
         }
         else
         {
            if(this._topPullView !== null && !this._isTopPullViewActive)
            {
               this.topPullViewRatio = 0;
            }
            if(this._bottomPullView !== null && !this._isBottomPullViewActive)
            {
               this.bottomPullViewRatio = 0;
            }
         }
         if(this._topPullViewRatio > 0)
         {
            if(this._topPullTween !== null)
            {
               this._topPullTween.dispatchEventWith("removeFromJuggler");
               this._topPullTween = null;
            }
            this.invalidate("scroll");
         }
         if(this._bottomPullViewRatio > 0)
         {
            if(this._bottomPullTween !== null)
            {
               this._bottomPullTween.dispatchEventWith("removeFromJuggler");
               this._bottomPullTween = null;
            }
            this.invalidate("scroll");
         }
         this.verticalScrollPosition = position;
      }
      
      protected function throwTo(targetHorizontalScrollPosition:Number = NaN, targetVerticalScrollPosition:Number = NaN, duration:Number = 0.5) : void
      {
         var changedPosition:Boolean = false;
         if(targetHorizontalScrollPosition === targetHorizontalScrollPosition)
         {
            if(this._snapToPages && targetHorizontalScrollPosition > this._minHorizontalScrollPosition && targetHorizontalScrollPosition < this._maxHorizontalScrollPosition)
            {
               targetHorizontalScrollPosition = roundToNearest(targetHorizontalScrollPosition,this.actualPageWidth);
            }
            if(this._horizontalAutoScrollTween)
            {
               Starling.juggler.remove(this._horizontalAutoScrollTween);
               this._horizontalAutoScrollTween = null;
            }
            if(this._horizontalScrollPosition != targetHorizontalScrollPosition)
            {
               changedPosition = true;
               this.revealHorizontalScrollBar();
               this.startScroll();
               if(duration == 0)
               {
                  this.horizontalScrollPosition = targetHorizontalScrollPosition;
               }
               else
               {
                  this._startHorizontalScrollPosition = this._horizontalScrollPosition;
                  this._targetHorizontalScrollPosition = targetHorizontalScrollPosition;
                  this._horizontalAutoScrollTween = new Tween(this,duration,this._throwEase);
                  this._horizontalAutoScrollTween.animate("horizontalScrollPosition",targetHorizontalScrollPosition);
                  if(this._snapScrollPositionsToPixels)
                  {
                     this._horizontalAutoScrollTween.onUpdate = this.horizontalAutoScrollTween_onUpdate;
                  }
                  this._horizontalAutoScrollTween.onComplete = this.horizontalAutoScrollTween_onComplete;
                  Starling.juggler.add(this._horizontalAutoScrollTween);
                  this.refreshHorizontalAutoScrollTweenEndRatio();
               }
            }
            else
            {
               this.finishScrollingHorizontally();
            }
         }
         if(targetVerticalScrollPosition === targetVerticalScrollPosition)
         {
            if(this._snapToPages && targetVerticalScrollPosition > this._minVerticalScrollPosition && targetVerticalScrollPosition < this._maxVerticalScrollPosition)
            {
               targetVerticalScrollPosition = roundToNearest(targetVerticalScrollPosition,this.actualPageHeight);
            }
            if(this._verticalAutoScrollTween)
            {
               Starling.juggler.remove(this._verticalAutoScrollTween);
               this._verticalAutoScrollTween = null;
            }
            if(this._verticalScrollPosition != targetVerticalScrollPosition)
            {
               changedPosition = true;
               this.revealVerticalScrollBar();
               this.startScroll();
               if(duration == 0)
               {
                  this.verticalScrollPosition = targetVerticalScrollPosition;
               }
               else
               {
                  this._startVerticalScrollPosition = this._verticalScrollPosition;
                  this._targetVerticalScrollPosition = targetVerticalScrollPosition;
                  this._verticalAutoScrollTween = new Tween(this,duration,this._throwEase);
                  this._verticalAutoScrollTween.animate("verticalScrollPosition",targetVerticalScrollPosition);
                  if(this._snapScrollPositionsToPixels)
                  {
                     this._verticalAutoScrollTween.onUpdate = this.verticalAutoScrollTween_onUpdate;
                  }
                  this._verticalAutoScrollTween.onComplete = this.verticalAutoScrollTween_onComplete;
                  Starling.juggler.add(this._verticalAutoScrollTween);
                  this.refreshVerticalAutoScrollTweenEndRatio();
               }
            }
            else
            {
               this.finishScrollingVertically();
            }
         }
         if(changedPosition && duration == 0)
         {
            this.completeScroll();
         }
      }
      
      protected function throwToPage(targetHorizontalPageIndex:int, targetVerticalPageIndex:int, duration:Number = 0.5) : void
      {
         var targetHorizontalScrollPosition:Number = this._horizontalScrollPosition;
         if(targetHorizontalPageIndex >= this._minHorizontalPageIndex)
         {
            targetHorizontalScrollPosition = this.actualPageWidth * targetHorizontalPageIndex;
         }
         if(targetHorizontalScrollPosition < this._minHorizontalScrollPosition)
         {
            targetHorizontalScrollPosition = this._minHorizontalScrollPosition;
         }
         if(targetHorizontalScrollPosition > this._maxHorizontalScrollPosition)
         {
            targetHorizontalScrollPosition = this._maxHorizontalScrollPosition;
         }
         var targetVerticalScrollPosition:Number = this._verticalScrollPosition;
         if(targetVerticalPageIndex >= this._minVerticalPageIndex)
         {
            targetVerticalScrollPosition = this.actualPageHeight * targetVerticalPageIndex;
         }
         if(targetVerticalScrollPosition < this._minVerticalScrollPosition)
         {
            targetVerticalScrollPosition = this._minVerticalScrollPosition;
         }
         if(targetVerticalScrollPosition > this._maxVerticalScrollPosition)
         {
            targetVerticalScrollPosition = this._maxVerticalScrollPosition;
         }
         if(targetHorizontalPageIndex >= this._minHorizontalPageIndex)
         {
            this._horizontalPageIndex = targetHorizontalPageIndex;
         }
         if(targetVerticalPageIndex >= this._minVerticalPageIndex)
         {
            this._verticalPageIndex = targetVerticalPageIndex;
         }
         this.throwTo(targetHorizontalScrollPosition,targetVerticalScrollPosition,duration);
      }
      
      protected function calculateDynamicThrowDuration(pixelsPerMS:Number) : Number
      {
         return Math.log(0.02 / Math.abs(pixelsPerMS)) / this._logDecelerationRate / 1000;
      }
      
      protected function calculateThrowDistance(pixelsPerMS:Number) : Number
      {
         return (pixelsPerMS - 0.02) / this._logDecelerationRate;
      }
      
      protected function finishScrollingHorizontally() : void
      {
         var adjustedMinScrollPosition:Number = this._minHorizontalScrollPosition;
         if(this._isLeftPullViewActive && this._hasElasticEdges)
         {
            adjustedMinScrollPosition -= this._leftPullView.width;
         }
         var adjustedMaxScrollPosition:Number = this._maxHorizontalScrollPosition;
         if(this._isRightPullViewActive && this._hasElasticEdges)
         {
            adjustedMaxScrollPosition += this._rightPullView.width;
         }
         var targetHorizontalScrollPosition:Number = NaN;
         if(this._horizontalScrollPosition < adjustedMinScrollPosition)
         {
            targetHorizontalScrollPosition = adjustedMinScrollPosition;
         }
         else if(this._horizontalScrollPosition > adjustedMaxScrollPosition)
         {
            targetHorizontalScrollPosition = adjustedMaxScrollPosition;
         }
         this._isDraggingHorizontally = false;
         if(targetHorizontalScrollPosition !== targetHorizontalScrollPosition)
         {
            this.completeScroll();
         }
         else if(Math.abs(targetHorizontalScrollPosition - this._horizontalScrollPosition) < 1)
         {
            this.horizontalScrollPosition = targetHorizontalScrollPosition;
            this.completeScroll();
         }
         else
         {
            this.throwTo(targetHorizontalScrollPosition,NaN,this._elasticSnapDuration);
         }
         this.restoreHorizontalPullViews();
      }
      
      protected function finishScrollingVertically() : void
      {
         var adjustedMinScrollPosition:Number = this._minVerticalScrollPosition;
         if(this._isTopPullViewActive && this._hasElasticEdges)
         {
            adjustedMinScrollPosition -= this._topPullView.height;
         }
         var adjustedMaxScrollPosition:Number = this._maxVerticalScrollPosition;
         if(this._isBottomPullViewActive && this._hasElasticEdges)
         {
            adjustedMaxScrollPosition += this._bottomPullView.height;
         }
         var targetVerticalScrollPosition:Number = NaN;
         if(this._verticalScrollPosition < adjustedMinScrollPosition)
         {
            targetVerticalScrollPosition = adjustedMinScrollPosition;
         }
         else if(this._verticalScrollPosition > adjustedMaxScrollPosition)
         {
            targetVerticalScrollPosition = adjustedMaxScrollPosition;
         }
         this._isDraggingVertically = false;
         if(targetVerticalScrollPosition !== targetVerticalScrollPosition)
         {
            this.completeScroll();
         }
         else if(Math.abs(targetVerticalScrollPosition - this._verticalScrollPosition) < 1)
         {
            this.verticalScrollPosition = targetVerticalScrollPosition;
            this.completeScroll();
         }
         else
         {
            this.throwTo(NaN,targetVerticalScrollPosition,this._elasticSnapDuration);
         }
         this.restoreVerticalPullViews();
      }
      
      protected function restoreVerticalPullViews() : void
      {
         var yPosition:Number = NaN;
         if(this._topPullView !== null && this._topPullViewRatio > 0)
         {
            if(this._topPullTween !== null)
            {
               this._topPullTween.dispatchEventWith("removeFromJuggler");
               this._topPullTween = null;
            }
            if(this._topPullViewDisplayMode === "drag")
            {
               yPosition = this._topViewPortOffset + this._topPullView.pivotY * this._topPullView.scaleY;
               if(!this._isTopPullViewActive)
               {
                  yPosition -= this._topPullView.height;
               }
               if(this._topPullView.y != yPosition)
               {
                  this._topPullTween = new Tween(this._topPullView,this._elasticSnapDuration,this._throwEase);
                  this._topPullTween.animate("y",yPosition);
                  this._topPullTween.onUpdate = this.refreshTopPullViewMask;
                  this._topPullTween.onComplete = this.topPullTween_onComplete;
                  Starling.juggler.add(this._topPullTween);
               }
            }
            else
            {
               this.topPullTween_onComplete();
            }
         }
         if(this._bottomPullView !== null && this._bottomPullViewRatio > 0)
         {
            if(this._bottomPullTween !== null)
            {
               this._bottomPullTween.dispatchEventWith("removeFromJuggler");
               this._bottomPullTween = null;
            }
            if(this._bottomPullViewDisplayMode === "drag")
            {
               yPosition = this.actualHeight - this._bottomViewPortOffset + this._bottomPullView.pivotY * this._bottomPullView.scaleY;
               if(this._isBottomPullViewActive)
               {
                  yPosition -= this._bottomPullView.height;
               }
               if(this._bottomPullView.y != yPosition)
               {
                  this._bottomPullTween = new Tween(this._bottomPullView,this._elasticSnapDuration,this._throwEase);
                  this._bottomPullTween.animate("y",yPosition);
                  this._bottomPullTween.onUpdate = this.refreshBottomPullViewMask;
                  this._bottomPullTween.onComplete = this.bottomPullTween_onComplete;
                  Starling.juggler.add(this._bottomPullTween);
               }
            }
            else
            {
               this.bottomPullTween_onComplete();
            }
         }
      }
      
      protected function restoreHorizontalPullViews() : void
      {
         var xPosition:Number = NaN;
         if(this._leftPullView !== null && this._leftPullViewRatio > 0)
         {
            if(this._leftPullTween !== null)
            {
               this._leftPullTween.dispatchEventWith("removeFromJuggler");
               this._leftPullTween = null;
            }
            if(this._leftPullViewDisplayMode === "drag")
            {
               xPosition = this._leftViewPortOffset + this._leftPullView.pivotX * this._leftPullView.scaleX;
               if(!this._isLeftPullViewActive)
               {
                  xPosition -= this._leftPullView.width;
               }
               if(this._leftPullView.x != xPosition)
               {
                  this._leftPullTween = new Tween(this._leftPullView,this._elasticSnapDuration,this._throwEase);
                  this._leftPullTween.animate("x",xPosition);
                  this._leftPullTween.onUpdate = this.refreshLeftPullViewMask;
                  this._leftPullTween.onComplete = this.leftPullTween_onComplete;
                  Starling.juggler.add(this._leftPullTween);
               }
            }
            else
            {
               this.leftPullTween_onComplete();
            }
         }
         if(this._rightPullView !== null && this._rightPullViewRatio > 0)
         {
            if(this._rightPullTween !== null)
            {
               this._rightPullTween.dispatchEventWith("removeFromJuggler");
               this._rightPullTween = null;
            }
            if(this._rightPullViewDisplayMode === "drag")
            {
               xPosition = this.actualWidth - this._rightViewPortOffset + this._rightPullView.pivotX * this._rightPullView.scaleX;
               if(this._isRightPullViewActive)
               {
                  xPosition -= this._rightPullView.width;
               }
               if(this._rightPullView.x != xPosition)
               {
                  this._rightPullTween = new Tween(this._rightPullView,this._elasticSnapDuration,this._throwEase);
                  this._rightPullTween.animate("x",xPosition);
                  this._rightPullTween.onUpdate = this.refreshRightPullViewMask;
                  this._rightPullTween.onComplete = this.rightPullTween_onComplete;
                  Starling.juggler.add(this._rightPullTween);
               }
            }
            else
            {
               this.rightPullTween_onComplete();
            }
         }
      }
      
      protected function throwHorizontally(pixelsPerMS:Number) : void
      {
         var starling:Starling = null;
         var inchesPerSecond:Number = NaN;
         var snappedPageHorizontalScrollPosition:Number = NaN;
         var lastPageWidth:Number = NaN;
         var startOfLastPage:Number = NaN;
         var lastPagePosition:Number = NaN;
         var targetHorizontalPageIndex:int = 0;
         if(this._snapToPages && !this._snapOnComplete)
         {
            starling = this.stage !== null ? this.stage.starling : Starling.current;
            inchesPerSecond = 1000 * pixelsPerMS / (DeviceCapabilities.dpi / starling.contentScaleFactor);
            if(inchesPerSecond > this._minimumPageThrowVelocity)
            {
               snappedPageHorizontalScrollPosition = roundDownToNearest(this._horizontalScrollPosition,this.actualPageWidth);
            }
            else if(inchesPerSecond < -this._minimumPageThrowVelocity)
            {
               snappedPageHorizontalScrollPosition = roundUpToNearest(this._horizontalScrollPosition,this.actualPageWidth);
            }
            else
            {
               lastPageWidth = this._maxHorizontalScrollPosition % this.actualPageWidth;
               startOfLastPage = this._maxHorizontalScrollPosition - lastPageWidth;
               if(lastPageWidth < this.actualPageWidth && this._horizontalScrollPosition >= startOfLastPage)
               {
                  lastPagePosition = this._horizontalScrollPosition - startOfLastPage;
                  if(inchesPerSecond > this._minimumPageThrowVelocity)
                  {
                     snappedPageHorizontalScrollPosition = startOfLastPage + roundDownToNearest(lastPagePosition,lastPageWidth);
                  }
                  else if(inchesPerSecond < -this._minimumPageThrowVelocity)
                  {
                     snappedPageHorizontalScrollPosition = startOfLastPage + roundUpToNearest(lastPagePosition,lastPageWidth);
                  }
                  else
                  {
                     snappedPageHorizontalScrollPosition = startOfLastPage + roundToNearest(lastPagePosition,lastPageWidth);
                  }
               }
               else
               {
                  snappedPageHorizontalScrollPosition = roundToNearest(this._horizontalScrollPosition,this.actualPageWidth);
               }
            }
            if(snappedPageHorizontalScrollPosition < this._minHorizontalScrollPosition)
            {
               snappedPageHorizontalScrollPosition = this._minHorizontalScrollPosition;
            }
            else if(snappedPageHorizontalScrollPosition > this._maxHorizontalScrollPosition)
            {
               snappedPageHorizontalScrollPosition = this._maxHorizontalScrollPosition;
            }
            if(snappedPageHorizontalScrollPosition == this._maxHorizontalScrollPosition)
            {
               targetHorizontalPageIndex = this._maxHorizontalPageIndex;
            }
            else if(this._minHorizontalScrollPosition == -Infinity)
            {
               targetHorizontalPageIndex = Math.round(snappedPageHorizontalScrollPosition / this.actualPageWidth);
            }
            else
            {
               targetHorizontalPageIndex = Math.round((snappedPageHorizontalScrollPosition - this._minHorizontalScrollPosition) / this.actualPageWidth);
            }
            this.throwToPage(targetHorizontalPageIndex,-1,this._pageThrowDuration);
            return;
         }
         var absPixelsPerMS:Number = Math.abs(pixelsPerMS);
         if(!this._snapToPages && absPixelsPerMS <= 0.02)
         {
            this.finishScrollingHorizontally();
            return;
         }
         var duration:Number = this._fixedThrowDuration;
         if(!this._useFixedThrowDuration)
         {
            duration = this.calculateDynamicThrowDuration(pixelsPerMS);
         }
         this.throwTo(this._horizontalScrollPosition + this.calculateThrowDistance(pixelsPerMS),NaN,duration);
      }
      
      protected function throwVertically(pixelsPerMS:Number) : void
      {
         var starling:Starling = null;
         var inchesPerSecond:Number = NaN;
         var snappedPageVerticalScrollPosition:Number = NaN;
         var lastPageHeight:Number = NaN;
         var startOfLastPage:Number = NaN;
         var lastPagePosition:Number = NaN;
         var targetVerticalPageIndex:int = 0;
         if(this._snapToPages && !this._snapOnComplete)
         {
            starling = this.stage !== null ? this.stage.starling : Starling.current;
            inchesPerSecond = 1000 * pixelsPerMS / (DeviceCapabilities.dpi / starling.contentScaleFactor);
            if(inchesPerSecond > this._minimumPageThrowVelocity)
            {
               snappedPageVerticalScrollPosition = roundDownToNearest(this._verticalScrollPosition,this.actualPageHeight);
            }
            else if(inchesPerSecond < -this._minimumPageThrowVelocity)
            {
               snappedPageVerticalScrollPosition = roundUpToNearest(this._verticalScrollPosition,this.actualPageHeight);
            }
            else
            {
               lastPageHeight = this._maxVerticalScrollPosition % this.actualPageHeight;
               startOfLastPage = this._maxVerticalScrollPosition - lastPageHeight;
               if(lastPageHeight < this.actualPageHeight && this._verticalScrollPosition >= startOfLastPage)
               {
                  lastPagePosition = this._verticalScrollPosition - startOfLastPage;
                  if(inchesPerSecond > this._minimumPageThrowVelocity)
                  {
                     snappedPageVerticalScrollPosition = startOfLastPage + roundDownToNearest(lastPagePosition,lastPageHeight);
                  }
                  else if(inchesPerSecond < -this._minimumPageThrowVelocity)
                  {
                     snappedPageVerticalScrollPosition = startOfLastPage + roundUpToNearest(lastPagePosition,lastPageHeight);
                  }
                  else
                  {
                     snappedPageVerticalScrollPosition = startOfLastPage + roundToNearest(lastPagePosition,lastPageHeight);
                  }
               }
               else
               {
                  snappedPageVerticalScrollPosition = roundToNearest(this._verticalScrollPosition,this.actualPageHeight);
               }
            }
            if(snappedPageVerticalScrollPosition < this._minVerticalScrollPosition)
            {
               snappedPageVerticalScrollPosition = this._minVerticalScrollPosition;
            }
            else if(snappedPageVerticalScrollPosition > this._maxVerticalScrollPosition)
            {
               snappedPageVerticalScrollPosition = this._maxVerticalScrollPosition;
            }
            if(snappedPageVerticalScrollPosition == this._maxVerticalScrollPosition)
            {
               targetVerticalPageIndex = this._maxVerticalPageIndex;
            }
            else if(this._minVerticalScrollPosition == -Infinity)
            {
               targetVerticalPageIndex = Math.round(snappedPageVerticalScrollPosition / this.actualPageHeight);
            }
            else
            {
               targetVerticalPageIndex = Math.round((snappedPageVerticalScrollPosition - this._minVerticalScrollPosition) / this.actualPageHeight);
            }
            this.throwToPage(-1,targetVerticalPageIndex,this._pageThrowDuration);
            return;
         }
         var absPixelsPerMS:Number = Math.abs(pixelsPerMS);
         if(!this._snapToPages && absPixelsPerMS <= 0.02)
         {
            this.finishScrollingVertically();
            return;
         }
         var duration:Number = this._fixedThrowDuration;
         if(!this._useFixedThrowDuration)
         {
            duration = this.calculateDynamicThrowDuration(pixelsPerMS);
         }
         this.throwTo(NaN,this._verticalScrollPosition + this.calculateThrowDistance(pixelsPerMS),duration);
      }
      
      protected function horizontalAutoScrollTween_onUpdateWithEndRatio() : void
      {
         var ratio:Number = this._horizontalAutoScrollTween.transitionFunc(this._horizontalAutoScrollTween.currentTime / this._horizontalAutoScrollTween.totalTime);
         if(ratio >= this._horizontalAutoScrollTweenEndRatio && this._horizontalAutoScrollTween.currentTime < this._horizontalAutoScrollTween.totalTime)
         {
            if(!this._hasElasticEdges)
            {
               if(this._horizontalScrollPosition < this._minHorizontalScrollPosition)
               {
                  this._horizontalScrollPosition = this._minHorizontalScrollPosition;
               }
               else if(this._horizontalScrollPosition > this._maxHorizontalScrollPosition)
               {
                  this._horizontalScrollPosition = this._maxHorizontalScrollPosition;
               }
            }
            Starling.juggler.remove(this._horizontalAutoScrollTween);
            this._horizontalAutoScrollTween = null;
            this.finishScrollingHorizontally();
            return;
         }
         if(this._snapScrollPositionsToPixels)
         {
            this.horizontalAutoScrollTween_onUpdate();
         }
      }
      
      protected function verticalAutoScrollTween_onUpdateWithEndRatio() : void
      {
         var ratio:Number = this._verticalAutoScrollTween.transitionFunc(this._verticalAutoScrollTween.currentTime / this._verticalAutoScrollTween.totalTime);
         if(ratio >= this._verticalAutoScrollTweenEndRatio && this._verticalAutoScrollTween.currentTime < this._verticalAutoScrollTween.totalTime)
         {
            if(!this._hasElasticEdges)
            {
               if(this._verticalScrollPosition < this._minVerticalScrollPosition)
               {
                  this._verticalScrollPosition = this._minVerticalScrollPosition;
               }
               else if(this._verticalScrollPosition > this._maxVerticalScrollPosition)
               {
                  this._verticalScrollPosition = this._maxVerticalScrollPosition;
               }
            }
            Starling.juggler.remove(this._verticalAutoScrollTween);
            this._verticalAutoScrollTween = null;
            this.finishScrollingVertically();
            return;
         }
         if(this._snapScrollPositionsToPixels)
         {
            this.verticalAutoScrollTween_onUpdate();
         }
      }
      
      protected function refreshHorizontalAutoScrollTweenEndRatio() : void
      {
         var adjustedMinVerticalScrollPosition:Number = this._minHorizontalScrollPosition;
         if(this._isLeftPullViewActive && this._hasElasticEdges)
         {
            adjustedMinVerticalScrollPosition -= this._leftPullView.width;
         }
         var adjustedMaxScrollPosition:Number = this._maxHorizontalScrollPosition;
         if(this._isRightPullViewActive && this._hasElasticEdges)
         {
            adjustedMaxScrollPosition += this._rightPullView.width;
         }
         var distance:Number = Math.abs(this._targetHorizontalScrollPosition - this._startHorizontalScrollPosition);
         var ratioOutOfBounds:Number = 0;
         if(this._targetHorizontalScrollPosition > adjustedMaxScrollPosition)
         {
            ratioOutOfBounds = (this._targetHorizontalScrollPosition - adjustedMaxScrollPosition) / distance;
         }
         else if(this._targetHorizontalScrollPosition < adjustedMinVerticalScrollPosition)
         {
            ratioOutOfBounds = (adjustedMinVerticalScrollPosition - this._targetHorizontalScrollPosition) / distance;
         }
         if(ratioOutOfBounds > 0)
         {
            if(this._hasElasticEdges)
            {
               this._horizontalAutoScrollTweenEndRatio = 1 - ratioOutOfBounds + ratioOutOfBounds * this._throwElasticity;
            }
            else
            {
               this._horizontalAutoScrollTweenEndRatio = 1 - ratioOutOfBounds;
            }
         }
         else
         {
            this._horizontalAutoScrollTweenEndRatio = 1;
         }
         if(this._horizontalAutoScrollTween)
         {
            if(this._horizontalAutoScrollTweenEndRatio < 1)
            {
               this._horizontalAutoScrollTween.onUpdate = this.horizontalAutoScrollTween_onUpdateWithEndRatio;
            }
            else if(this._snapScrollPositionsToPixels)
            {
               this._horizontalAutoScrollTween.onUpdate = this.horizontalAutoScrollTween_onUpdate;
            }
         }
      }
      
      protected function refreshVerticalAutoScrollTweenEndRatio() : void
      {
         var adjustedMinVerticalScrollPosition:Number = this._minVerticalScrollPosition;
         if(this._isTopPullViewActive && this._hasElasticEdges)
         {
            adjustedMinVerticalScrollPosition -= this._topPullView.height;
         }
         var adjustedMaxScrollPosition:Number = this._maxVerticalScrollPosition;
         if(this._isBottomPullViewActive && this._hasElasticEdges)
         {
            adjustedMaxScrollPosition += this._bottomPullView.height;
         }
         var distance:Number = Math.abs(this._targetVerticalScrollPosition - this._startVerticalScrollPosition);
         var ratioOutOfBounds:Number = 0;
         if(this._targetVerticalScrollPosition > adjustedMaxScrollPosition)
         {
            ratioOutOfBounds = (this._targetVerticalScrollPosition - adjustedMaxScrollPosition) / distance;
         }
         else if(this._targetVerticalScrollPosition < adjustedMinVerticalScrollPosition)
         {
            ratioOutOfBounds = (adjustedMinVerticalScrollPosition - this._targetVerticalScrollPosition) / distance;
         }
         if(ratioOutOfBounds > 0)
         {
            if(this._hasElasticEdges)
            {
               this._verticalAutoScrollTweenEndRatio = 1 - ratioOutOfBounds + ratioOutOfBounds * this._throwElasticity;
            }
            else
            {
               this._verticalAutoScrollTweenEndRatio = 1 - ratioOutOfBounds;
            }
         }
         else
         {
            this._verticalAutoScrollTweenEndRatio = 1;
         }
         if(this._verticalAutoScrollTween)
         {
            if(this._verticalAutoScrollTweenEndRatio < 1)
            {
               this._verticalAutoScrollTween.onUpdate = this.verticalAutoScrollTween_onUpdateWithEndRatio;
            }
            else if(this._snapScrollPositionsToPixels)
            {
               this._verticalAutoScrollTween.onUpdate = this.verticalAutoScrollTween_onUpdate;
            }
         }
      }
      
      protected function hideHorizontalScrollBar(delay:Number = 0) : void
      {
         if(!this.horizontalScrollBar || this._scrollBarDisplayMode != "float" || this._horizontalScrollBarHideTween)
         {
            return;
         }
         if(this.horizontalScrollBar.alpha == 0)
         {
            return;
         }
         if(this._hideScrollBarAnimationDuration == 0 && delay == 0)
         {
            this.horizontalScrollBar.alpha = 0;
         }
         else
         {
            this._horizontalScrollBarHideTween = new Tween(this.horizontalScrollBar,this._hideScrollBarAnimationDuration,this._hideScrollBarAnimationEase);
            this._horizontalScrollBarHideTween.fadeTo(0);
            this._horizontalScrollBarHideTween.delay = delay;
            this._horizontalScrollBarHideTween.onComplete = horizontalScrollBarHideTween_onComplete;
            Starling.juggler.add(this._horizontalScrollBarHideTween);
         }
      }
      
      protected function hideVerticalScrollBar(delay:Number = 0) : void
      {
         if(!this.verticalScrollBar || this._scrollBarDisplayMode != "float" || this._verticalScrollBarHideTween)
         {
            return;
         }
         if(this.verticalScrollBar.alpha == 0)
         {
            return;
         }
         if(this._hideScrollBarAnimationDuration == 0 && delay == 0)
         {
            this.verticalScrollBar.alpha = 0;
         }
         else
         {
            this._verticalScrollBarHideTween = new Tween(this.verticalScrollBar,this._hideScrollBarAnimationDuration,this._hideScrollBarAnimationEase);
            this._verticalScrollBarHideTween.fadeTo(0);
            this._verticalScrollBarHideTween.delay = delay;
            this._verticalScrollBarHideTween.onComplete = verticalScrollBarHideTween_onComplete;
            Starling.juggler.add(this._verticalScrollBarHideTween);
         }
      }
      
      protected function revealHorizontalScrollBar() : void
      {
         if(!this.horizontalScrollBar || this._scrollBarDisplayMode != "float")
         {
            return;
         }
         if(this._horizontalScrollBarHideTween)
         {
            Starling.juggler.remove(this._horizontalScrollBarHideTween);
            this._horizontalScrollBarHideTween = null;
         }
         this.horizontalScrollBar.alpha = 1;
      }
      
      protected function revealVerticalScrollBar() : void
      {
         if(!this.verticalScrollBar || this._scrollBarDisplayMode != "float")
         {
            return;
         }
         if(this._verticalScrollBarHideTween)
         {
            Starling.juggler.remove(this._verticalScrollBarHideTween);
            this._verticalScrollBarHideTween = null;
         }
         this.verticalScrollBar.alpha = 1;
      }
      
      protected function startScroll() : void
      {
         if(this._isScrolling)
         {
            return;
         }
         this._isScrolling = true;
         this.dispatchEventWith("scrollStart");
      }
      
      protected function completeScroll() : void
      {
         if(!this._isScrolling || this._verticalAutoScrollTween || this._horizontalAutoScrollTween || this._isDraggingHorizontally || this._isDraggingVertically || this._horizontalScrollBarIsScrolling || this._verticalScrollBarIsScrolling)
         {
            return;
         }
         this._isScrolling = false;
         this.hideHorizontalScrollBar();
         this.hideVerticalScrollBar();
         this.validate();
         this.dispatchEventWith("scrollComplete");
      }
      
      protected function handlePendingScroll() : void
      {
         if(this.pendingHorizontalScrollPosition === this.pendingHorizontalScrollPosition || this.pendingVerticalScrollPosition === this.pendingVerticalScrollPosition)
         {
            this.throwTo(this.pendingHorizontalScrollPosition,this.pendingVerticalScrollPosition,this.pendingScrollDuration);
            this.pendingHorizontalScrollPosition = NaN;
            this.pendingVerticalScrollPosition = NaN;
         }
         if(this.hasPendingHorizontalPageIndex && this.hasPendingVerticalPageIndex)
         {
            this.throwToPage(this.pendingHorizontalPageIndex,this.pendingVerticalPageIndex,this.pendingScrollDuration);
         }
         else if(this.hasPendingHorizontalPageIndex)
         {
            this.throwToPage(this.pendingHorizontalPageIndex,this._verticalPageIndex,this.pendingScrollDuration);
         }
         else if(this.hasPendingVerticalPageIndex)
         {
            this.throwToPage(this._horizontalPageIndex,this.pendingVerticalPageIndex,this.pendingScrollDuration);
         }
         this.hasPendingHorizontalPageIndex = false;
         this.hasPendingVerticalPageIndex = false;
      }
      
      protected function handlePendingRevealScrollBars() : void
      {
         if(!this.isScrollBarRevealPending)
         {
            return;
         }
         this.isScrollBarRevealPending = false;
         if(this._scrollBarDisplayMode != "float")
         {
            return;
         }
         this.revealHorizontalScrollBar();
         this.revealVerticalScrollBar();
         this.hideHorizontalScrollBar(this._revealScrollBarsDuration);
         this.hideVerticalScrollBar(this._revealScrollBarsDuration);
      }
      
      protected function handlePendingPullView() : void
      {
         var targetY:Number = NaN;
         var targetX:Number = NaN;
         if(this._isTopPullViewPending)
         {
            this._isTopPullViewPending = false;
            if(this._isTopPullViewActive)
            {
               if(this._topPullTween !== null)
               {
                  this._topPullTween.dispatchEventWith("removeFromJuggler");
                  this._topPullTween = null;
               }
               if(this._topPullView is IValidating)
               {
                  IValidating(this._topPullView).validate();
               }
               this._topPullView.visible = true;
               this._topPullViewRatio = 1;
               if(this._topPullViewDisplayMode === "drag")
               {
                  targetY = this._topViewPortOffset + this._topPullView.pivotY * this._topPullView.scaleY;
                  if(this.isCreated)
                  {
                     this._topPullView.y = targetY - this._topPullView.height;
                     this._topPullTween = new Tween(this._topPullView,this._elasticSnapDuration,this._throwEase);
                     this._topPullTween.animate("y",targetY);
                     this._topPullTween.onUpdate = this.refreshTopPullViewMask;
                     this._topPullTween.onComplete = this.topPullTween_onComplete;
                     Starling.juggler.add(this._topPullTween);
                  }
                  else
                  {
                     this._topPullView.y = targetY;
                  }
               }
            }
            else if(this._isScrolling)
            {
               this.restoreVerticalPullViews();
            }
            else
            {
               this.finishScrollingVertically();
            }
         }
         if(this._isRightPullViewPending)
         {
            this._isRightPullViewPending = false;
            if(this._isRightPullViewActive)
            {
               if(this._rightPullTween !== null)
               {
                  this._rightPullTween.dispatchEventWith("removeFromJuggler");
                  this._rightPullTween = null;
               }
               if(this._rightPullView is IValidating)
               {
                  IValidating(this._rightPullView).validate();
               }
               this._rightPullView.visible = true;
               this._rightPullViewRatio = 1;
               if(this._rightPullViewDisplayMode === "drag")
               {
                  targetX = this.actualWidth - this._rightViewPortOffset + this._rightPullView.pivotX * this._rightPullView.scaleX - this._rightPullView.width;
                  if(this.isCreated)
                  {
                     this._rightPullView.x = targetX + this._rightPullView.width;
                     this._rightPullTween = new Tween(this._rightPullView,this._elasticSnapDuration,this._throwEase);
                     this._rightPullTween.animate("x",targetX);
                     this._rightPullTween.onUpdate = this.refreshRightPullViewMask;
                     this._rightPullTween.onComplete = this.rightPullTween_onComplete;
                     Starling.juggler.add(this._rightPullTween);
                  }
                  else
                  {
                     this._rightPullView.x = targetX;
                  }
               }
            }
            else if(this._isScrolling)
            {
               this.restoreHorizontalPullViews();
            }
            else
            {
               this.finishScrollingHorizontally();
            }
         }
         if(this._isBottomPullViewPending)
         {
            this._isBottomPullViewPending = false;
            if(this._isBottomPullViewActive)
            {
               if(this._bottomPullTween !== null)
               {
                  this._bottomPullTween.dispatchEventWith("removeFromJuggler");
                  this._bottomPullTween = null;
               }
               if(this._bottomPullView is IValidating)
               {
                  IValidating(this._bottomPullView).validate();
               }
               this._bottomPullView.visible = true;
               this._bottomPullViewRatio = 1;
               if(this._bottomPullViewDisplayMode === "drag")
               {
                  targetY = this.actualHeight - this._bottomViewPortOffset + this._bottomPullView.pivotY * this._bottomPullView.scaleY - this._bottomPullView.height;
                  if(this.isCreated)
                  {
                     this._bottomPullView.y = targetY + this._bottomPullView.height;
                     this._bottomPullTween = new Tween(this._bottomPullView,this._elasticSnapDuration,this._throwEase);
                     this._bottomPullTween.animate("y",targetY);
                     this._bottomPullTween.onUpdate = this.refreshBottomPullViewMask;
                     this._bottomPullTween.onComplete = this.bottomPullTween_onComplete;
                     Starling.juggler.add(this._bottomPullTween);
                  }
                  else
                  {
                     this._bottomPullView.y = targetY;
                  }
               }
            }
            else if(this._isScrolling)
            {
               this.restoreVerticalPullViews();
            }
            else
            {
               this.finishScrollingVertically();
            }
         }
         if(this._isLeftPullViewPending)
         {
            this._isLeftPullViewPending = false;
            if(this._isLeftPullViewActive)
            {
               if(this._leftPullTween !== null)
               {
                  this._leftPullTween.dispatchEventWith("removeFromJuggler");
                  this._leftPullTween = null;
               }
               if(this._leftPullView is IValidating)
               {
                  IValidating(this._leftPullView).validate();
               }
               this._leftPullView.visible = true;
               this._leftPullViewRatio = 1;
               if(this._leftPullViewDisplayMode === "drag")
               {
                  targetX = this._leftViewPortOffset + this._leftPullView.pivotX * this._leftPullView.scaleX;
                  if(this.isCreated)
                  {
                     this._leftPullView.x = targetX - this._leftPullView.width;
                     this._leftPullTween = new Tween(this._leftPullView,this._elasticSnapDuration,this._throwEase);
                     this._leftPullTween.animate("x",targetX);
                     this._leftPullTween.onUpdate = this.refreshLeftPullViewMask;
                     this._leftPullTween.onComplete = this.leftPullTween_onComplete;
                     Starling.juggler.add(this._leftPullTween);
                  }
                  else
                  {
                     this._leftPullView.x = targetX;
                  }
               }
            }
            else if(this._isScrolling)
            {
               this.restoreHorizontalPullViews();
            }
            else
            {
               this.finishScrollingHorizontally();
            }
         }
      }
      
      protected function checkForDrag() : void
      {
         var exclusiveTouch:ExclusiveTouch = null;
         if(this._isScrollingStopped)
         {
            return;
         }
         var starling:Starling = this.stage !== null ? this.stage.starling : Starling.current;
         var horizontalInchesMoved:Number = (this._currentTouchX - this._startTouchX) / (DeviceCapabilities.dpi / starling.contentScaleFactor);
         var verticalInchesMoved:Number = (this._currentTouchY - this._startTouchY) / (DeviceCapabilities.dpi / starling.contentScaleFactor);
         if(!this._isDraggingHorizontally && (this._horizontalScrollPolicy === "on" || this._horizontalScrollPolicy === "auto" && this._minHorizontalScrollPosition != this._maxHorizontalScrollPosition || this._leftPullView !== null && (this._currentTouchX > this._startTouchX || this._horizontalScrollPosition < this._minHorizontalScrollPosition) || this._rightPullView !== null && (this._currentTouchX < this._startTouchX || this._horizontalScrollPosition > this._minHorizontalScrollPosition)) && (horizontalInchesMoved <= -this._minimumDragDistance && (this._hasElasticEdges || this._horizontalScrollPosition < this._maxHorizontalScrollPosition || this._rightPullView !== null) || horizontalInchesMoved >= this._minimumDragDistance && (this._hasElasticEdges || this._horizontalScrollPosition > this._minHorizontalScrollPosition || this._leftPullView !== null)))
         {
            if(this.horizontalScrollBar)
            {
               this.revealHorizontalScrollBar();
            }
            this._startTouchX = this._currentTouchX;
            this._startHorizontalScrollPosition = this._horizontalScrollPosition;
            this._isDraggingHorizontally = true;
            if(!this._isDraggingVertically)
            {
               this.dispatchEventWith("beginInteraction");
               exclusiveTouch = ExclusiveTouch.forStage(this.stage);
               exclusiveTouch.removeEventListener("change",exclusiveTouch_changeHandler);
               exclusiveTouch.claimTouch(this._touchPointID,this);
               this.startScroll();
            }
         }
         if(!this._isDraggingVertically && (this._verticalScrollPolicy == "on" || this._verticalScrollPolicy == "auto" && this._minVerticalScrollPosition != this._maxVerticalScrollPosition || this._topPullView !== null && (this._currentTouchY > this._startTouchY || this._verticalScrollPosition < this._minVerticalScrollPosition) || this._bottomPullView !== null && (this._currentTouchY < this._startTouchY || this._verticalScrollPosition > this._minVerticalScrollPosition)) && (verticalInchesMoved <= -this._minimumDragDistance && (this._hasElasticEdges || this._verticalScrollPosition < this._maxVerticalScrollPosition || this._bottomPullView !== null) || verticalInchesMoved >= this._minimumDragDistance && (this._hasElasticEdges || this._verticalScrollPosition > this._minVerticalScrollPosition || this._topPullView !== null)))
         {
            if(this.verticalScrollBar)
            {
               this.revealVerticalScrollBar();
            }
            this._startTouchY = this._currentTouchY;
            this._startVerticalScrollPosition = this._verticalScrollPosition;
            this._isDraggingVertically = true;
            if(!this._isDraggingHorizontally)
            {
               exclusiveTouch = ExclusiveTouch.forStage(this.stage);
               exclusiveTouch.removeEventListener("change",exclusiveTouch_changeHandler);
               exclusiveTouch.claimTouch(this._touchPointID,this);
               this.dispatchEventWith("beginInteraction");
               this.startScroll();
            }
         }
         if(this._isDraggingHorizontally && !this._horizontalAutoScrollTween)
         {
            this.updateHorizontalScrollFromTouchPosition(this._currentTouchX);
         }
         if(this._isDraggingVertically && !this._verticalAutoScrollTween)
         {
            this.updateVerticalScrollFromTouchPosition(this._currentTouchY);
         }
      }
      
      protected function saveVelocity() : void
      {
         this._pendingVelocityChange = false;
         if(this._isScrollingStopped)
         {
            return;
         }
         var now:int = getTimer();
         var timeOffset:int = now - this._previousTouchTime;
         if(timeOffset > 0)
         {
            this._previousVelocityX[this._previousVelocityX.length] = this._velocityX;
            if(this._previousVelocityX.length > 4)
            {
               this._previousVelocityX.shift();
            }
            this._previousVelocityY[this._previousVelocityY.length] = this._velocityY;
            if(this._previousVelocityY.length > 4)
            {
               this._previousVelocityY.shift();
            }
            this._velocityX = (this._currentTouchX - this._previousTouchX) / timeOffset;
            this._velocityY = (this._currentTouchY - this._previousTouchY) / timeOffset;
            this._previousTouchTime = now;
            this._previousTouchX = this._currentTouchX;
            this._previousTouchY = this._currentTouchY;
         }
      }
      
      protected function viewPort_resizeHandler(event:starling.events.Event) : void
      {
         if(this.ignoreViewPortResizing || this._viewPort.width == this._lastViewPortWidth && this._viewPort.height == this._lastViewPortHeight)
         {
            return;
         }
         this._lastViewPortWidth = this._viewPort.width;
         this._lastViewPortHeight = this._viewPort.height;
         if(this._isValidating)
         {
            this._hasViewPortBoundsChanged = true;
         }
         else
         {
            this.invalidate("size");
         }
      }
      
      protected function childProperties_onChange(proxy:PropertyProxy, name:String) : void
      {
         this.invalidate("styles");
      }
      
      protected function verticalScrollBar_changeHandler(event:starling.events.Event) : void
      {
         this.verticalScrollPosition = this.verticalScrollBar.value;
      }
      
      protected function horizontalScrollBar_changeHandler(event:starling.events.Event) : void
      {
         this.horizontalScrollPosition = this.horizontalScrollBar.value;
      }
      
      protected function horizontalScrollBar_beginInteractionHandler(event:starling.events.Event) : void
      {
         if(this._horizontalAutoScrollTween)
         {
            Starling.juggler.remove(this._horizontalAutoScrollTween);
            this._horizontalAutoScrollTween = null;
         }
         this._isDraggingHorizontally = false;
         this._horizontalScrollBarIsScrolling = true;
         this.dispatchEventWith("beginInteraction");
         if(!this._isScrolling)
         {
            this.startScroll();
         }
      }
      
      protected function horizontalScrollBar_endInteractionHandler(event:starling.events.Event) : void
      {
         this._horizontalScrollBarIsScrolling = false;
         this.dispatchEventWith("endInteraction");
         this.completeScroll();
      }
      
      protected function verticalScrollBar_beginInteractionHandler(event:starling.events.Event) : void
      {
         if(this._verticalAutoScrollTween)
         {
            Starling.juggler.remove(this._verticalAutoScrollTween);
            this._verticalAutoScrollTween = null;
         }
         this._isDraggingVertically = false;
         this._verticalScrollBarIsScrolling = true;
         this.dispatchEventWith("beginInteraction");
         if(!this._isScrolling)
         {
            this.startScroll();
         }
      }
      
      protected function verticalScrollBar_endInteractionHandler(event:starling.events.Event) : void
      {
         this._verticalScrollBarIsScrolling = false;
         this.dispatchEventWith("endInteraction");
         this.completeScroll();
      }
      
      protected function horizontalAutoScrollTween_onUpdate() : void
      {
         var starling:Starling = this.stage !== null ? this.stage.starling : Starling.current;
         var pixelSize:Number = 1 / starling.contentScaleFactor;
         var viewPortX:Number = Math.round((this._leftViewPortOffset - this._horizontalScrollPosition) / pixelSize) * pixelSize;
         var targetViewPortX:Number = Math.round((this._leftViewPortOffset - this._targetHorizontalScrollPosition) / pixelSize) * pixelSize;
         if(viewPortX == targetViewPortX)
         {
            this._horizontalAutoScrollTween.advanceTime(this._horizontalAutoScrollTween.totalTime);
         }
      }
      
      protected function horizontalAutoScrollTween_onComplete() : void
      {
         if(this._horizontalAutoScrollTween !== null)
         {
            this._horizontalAutoScrollTween.onUpdate = null;
            this._horizontalAutoScrollTween.onComplete = null;
            this._horizontalAutoScrollTween = null;
         }
         this.invalidate("scroll");
         this.finishScrollingHorizontally();
      }
      
      protected function verticalAutoScrollTween_onUpdate() : void
      {
         var starling:Starling = this.stage !== null ? this.stage.starling : Starling.current;
         var pixelSize:Number = 1 / starling.contentScaleFactor;
         var viewPortY:Number = Math.round((this._topViewPortOffset - this._verticalScrollPosition) / pixelSize) * pixelSize;
         var targetViewPortY:Number = Math.round((this._topViewPortOffset - this._targetVerticalScrollPosition) / pixelSize) * pixelSize;
         if(viewPortY == targetViewPortY)
         {
            this._verticalAutoScrollTween.advanceTime(this._verticalAutoScrollTween.totalTime);
         }
      }
      
      protected function verticalAutoScrollTween_onComplete() : void
      {
         if(this._verticalAutoScrollTween !== null)
         {
            this._verticalAutoScrollTween.onUpdate = null;
            this._verticalAutoScrollTween.onComplete = null;
            this._verticalAutoScrollTween = null;
         }
         this.invalidate("scroll");
         this.finishScrollingVertically();
      }
      
      protected function topPullTween_onComplete() : void
      {
         this._topPullTween = null;
         if(this._isTopPullViewActive)
         {
            this._topPullViewRatio = 1;
         }
         else
         {
            this._topPullViewRatio = 0;
         }
         this.invalidate("scroll");
      }
      
      protected function rightPullTween_onComplete() : void
      {
         this._rightPullTween = null;
         if(this._isRightPullViewActive)
         {
            this._rightPullViewRatio = 1;
         }
         else
         {
            this._rightPullViewRatio = 0;
         }
         this.invalidate("scroll");
      }
      
      protected function bottomPullTween_onComplete() : void
      {
         this._bottomPullTween = null;
         if(this._isBottomPullViewActive)
         {
            this._bottomPullViewRatio = 1;
         }
         else
         {
            this._bottomPullViewRatio = 0;
         }
         this.invalidate("scroll");
      }
      
      protected function leftPullTween_onComplete() : void
      {
         this._leftPullTween = null;
         if(this._isLeftPullViewActive)
         {
            this._leftPullViewRatio = 1;
         }
         else
         {
            this._leftPullViewRatio = 0;
         }
         this.invalidate("scroll");
      }
      
      protected function horizontalScrollBarHideTween_onComplete() : void
      {
         this._horizontalScrollBarHideTween = null;
      }
      
      protected function verticalScrollBarHideTween_onComplete() : void
      {
         this._verticalScrollBarHideTween = null;
      }
      
      protected function scroller_touchHandler(event:TouchEvent) : void
      {
         if(!this._isEnabled || this.stage === null)
         {
            this._touchPointID = -1;
            return;
         }
         if(this._touchPointID != -1)
         {
            return;
         }
         var touch:Touch = event.getTouch(this,"began");
         if(touch === null)
         {
            return;
         }
         if(this._interactionMode == "touchAndScrollBars" && (event.interactsWith(DisplayObject(this.horizontalScrollBar)) || event.interactsWith(DisplayObject(this.verticalScrollBar))))
         {
            return;
         }
         var touchPosition:Point = touch.getLocation(this,Pool.getPoint());
         var touchX:Number = touchPosition.x;
         var touchY:Number = touchPosition.y;
         Pool.putPoint(touchPosition);
         if(touchX < this._leftViewPortOffset || touchY < this._topViewPortOffset || touchX >= this.actualWidth - this._rightViewPortOffset || touchY >= this.actualHeight - this._bottomViewPortOffset)
         {
            return;
         }
         var exclusiveTouch:ExclusiveTouch = ExclusiveTouch.forStage(this.stage);
         if(exclusiveTouch.getClaim(touch.id))
         {
            return;
         }
         if(this._horizontalAutoScrollTween !== null && this._horizontalScrollPolicy !== "off")
         {
            Starling.juggler.remove(this._horizontalAutoScrollTween);
            this._horizontalAutoScrollTween = null;
         }
         if(this._verticalAutoScrollTween !== null && this._verticalScrollPolicy !== "off")
         {
            Starling.juggler.remove(this._verticalAutoScrollTween);
            this._verticalAutoScrollTween = null;
         }
         this._touchPointID = touch.id;
         this._velocityX = 0;
         this._velocityY = 0;
         this._previousVelocityX.length = 0;
         this._previousVelocityY.length = 0;
         this._previousTouchTime = getTimer();
         this._previousTouchX = this._startTouchX = this._currentTouchX = touchX;
         this._previousTouchY = this._startTouchY = this._currentTouchY = touchY;
         this._startHorizontalScrollPosition = this._horizontalScrollPosition;
         this._startVerticalScrollPosition = this._verticalScrollPosition;
         this._isScrollingStopped = false;
         this._isDraggingVertically = false;
         this._isDraggingHorizontally = false;
         if(this._isScrolling)
         {
            this.completeScroll();
         }
         this.addEventListener("enterFrame",scroller_enterFrameHandler);
         this.stage.addEventListener("touch",stage_touchHandler);
         exclusiveTouch.addEventListener("change",exclusiveTouch_changeHandler);
      }
      
      protected function scroller_enterFrameHandler(event:starling.events.Event) : void
      {
         this.saveVelocity();
      }
      
      protected function stage_touchHandler(event:TouchEvent) : void
      {
         var touchPosition:Point = null;
         var isFinishingHorizontally:Boolean = false;
         var adjustedMinHorizontalScrollPosition:Number = NaN;
         var adjustedMaxHorizontalScrollPosition:Number = NaN;
         var isFinishingVertically:Boolean = false;
         var adjustedMinVerticalScrollPosition:Number = NaN;
         var adjustedMaxVerticalScrollPosition:Number = NaN;
         var sum:Number = NaN;
         var velocityCount:int = 0;
         var totalWeight:Number = NaN;
         var i:int = 0;
         var weight:Number = NaN;
         if(this._touchPointID < 0)
         {
            return;
         }
         var touch:Touch = event.getTouch(this.stage,null,this._touchPointID);
         if(touch === null)
         {
            return;
         }
         if(touch.phase === "moved")
         {
            touchPosition = touch.getLocation(this,Pool.getPoint());
            this._currentTouchX = touchPosition.x;
            this._currentTouchY = touchPosition.y;
            Pool.putPoint(touchPosition);
            this.checkForDrag();
            this._pendingVelocityChange = true;
         }
         else if(touch.phase === "ended")
         {
            if(this._pendingVelocityChange)
            {
               this.saveVelocity();
            }
            if(!this._isDraggingHorizontally && !this._isDraggingVertically)
            {
               ExclusiveTouch.forStage(this.stage).removeEventListener("change",exclusiveTouch_changeHandler);
            }
            this.removeEventListener("enterFrame",scroller_enterFrameHandler);
            this.stage.removeEventListener("touch",stage_touchHandler);
            this._touchPointID = -1;
            this.dispatchEventWith("endInteraction");
            if(!this._isTopPullViewActive && this._isDraggingVertically && this._topPullView !== null && this._topPullViewRatio >= 1)
            {
               this._isTopPullViewActive = true;
               this._topPullView.dispatchEventWith("update");
               this.dispatchEventWith("update",false,this._topPullView);
            }
            if(!this._isRightPullViewActive && this._isDraggingHorizontally && this._rightPullView !== null && this._rightPullViewRatio >= 1)
            {
               this._isRightPullViewActive = true;
               this._rightPullView.dispatchEventWith("update");
               this.dispatchEventWith("update",false,this._rightPullView);
            }
            if(!this._isBottomPullViewActive && this._isDraggingVertically && this._bottomPullView !== null && this._bottomPullViewRatio >= 1)
            {
               this._isBottomPullViewActive = true;
               this._bottomPullView.dispatchEventWith("update");
               this.dispatchEventWith("update",false,this._bottomPullView);
            }
            if(!this._isLeftPullViewActive && this._isDraggingHorizontally && this._leftPullView !== null && this._leftPullViewRatio >= 1)
            {
               this._isLeftPullViewActive = true;
               this._leftPullView.dispatchEventWith("update");
               this.dispatchEventWith("update",false,this._leftPullView);
            }
            isFinishingHorizontally = false;
            adjustedMinHorizontalScrollPosition = this._minHorizontalScrollPosition;
            if(this._isLeftPullViewActive && this._hasElasticEdges)
            {
               adjustedMinHorizontalScrollPosition -= this._leftPullView.width;
            }
            adjustedMaxHorizontalScrollPosition = this._maxHorizontalScrollPosition;
            if(this._isRightPullViewActive && this._hasElasticEdges)
            {
               adjustedMaxHorizontalScrollPosition += this._rightPullView.width;
            }
            if(this._horizontalScrollPosition < adjustedMinHorizontalScrollPosition || this._horizontalScrollPosition > adjustedMaxHorizontalScrollPosition)
            {
               isFinishingHorizontally = true;
               this.finishScrollingHorizontally();
            }
            isFinishingVertically = false;
            adjustedMinVerticalScrollPosition = this._minVerticalScrollPosition;
            if(this._isTopPullViewActive && this._hasElasticEdges)
            {
               adjustedMinVerticalScrollPosition -= this._topPullView.height;
            }
            adjustedMaxVerticalScrollPosition = this._maxVerticalScrollPosition;
            if(this._isBottomPullViewActive && this._hasElasticEdges)
            {
               adjustedMaxVerticalScrollPosition += this._bottomPullView.height;
            }
            if(this._verticalScrollPosition < adjustedMinVerticalScrollPosition || this._verticalScrollPosition > adjustedMaxVerticalScrollPosition)
            {
               isFinishingVertically = true;
               this.finishScrollingVertically();
            }
            if(isFinishingHorizontally && isFinishingVertically)
            {
               return;
            }
            if(!isFinishingHorizontally)
            {
               if(this._isDraggingHorizontally)
               {
                  sum = this._velocityX * 2.33;
                  velocityCount = int(this._previousVelocityX.length);
                  totalWeight = 2.33;
                  for(i = 0; i < velocityCount; )
                  {
                     weight = VELOCITY_WEIGHTS[i];
                     sum += this._previousVelocityX.shift() * weight;
                     totalWeight += weight;
                     i++;
                  }
                  this.throwHorizontally(sum / totalWeight);
               }
               else
               {
                  this.hideHorizontalScrollBar();
               }
            }
            if(!isFinishingVertically)
            {
               if(this._isDraggingVertically)
               {
                  sum = this._velocityY * 2.33;
                  velocityCount = int(this._previousVelocityY.length);
                  totalWeight = 2.33;
                  for(i = 0; i < velocityCount; )
                  {
                     weight = VELOCITY_WEIGHTS[i];
                     sum += this._previousVelocityY.shift() * weight;
                     totalWeight += weight;
                     i++;
                  }
                  this.throwVertically(sum / totalWeight);
               }
               else
               {
                  this.hideVerticalScrollBar();
               }
            }
         }
      }
      
      protected function exclusiveTouch_changeHandler(event:starling.events.Event, touchID:int) : void
      {
         if(this._touchPointID < 0 || this._touchPointID != touchID || this._isDraggingHorizontally || this._isDraggingVertically)
         {
            return;
         }
         var exclusiveTouch:ExclusiveTouch = ExclusiveTouch.forStage(this.stage);
         if(exclusiveTouch.getClaim(touchID) == this)
         {
            return;
         }
         this._touchPointID = -1;
         this.removeEventListener("enterFrame",scroller_enterFrameHandler);
         this.stage.removeEventListener("touch",stage_touchHandler);
         exclusiveTouch.removeEventListener("change",exclusiveTouch_changeHandler);
         this.dispatchEventWith("endInteraction");
      }
      
      protected function nativeStage_mouseWheelHandler(event:MouseEvent) : void
      {
         var localMouseX:Number = NaN;
         var localMouseY:Number = NaN;
         var targetHorizontalScrollPosition:Number = NaN;
         var targetVerticalScrollPosition:Number = NaN;
         var scrollStep:Number = NaN;
         if(!this._isEnabled)
         {
            this._touchPointID = -1;
            return;
         }
         if(this._verticalMouseWheelScrollDirection === "vertical" && (this._maxVerticalScrollPosition == this._minVerticalScrollPosition || this._verticalScrollPolicy == "off") || this._verticalMouseWheelScrollDirection === "horizontal" && (this._maxHorizontalScrollPosition == this._minHorizontalScrollPosition || this._horizontalScrollPolicy == "off"))
         {
            return;
         }
         var starling:Starling = this.stage !== null ? this.stage.starling : Starling.current;
         var nativeScaleFactor:Number = 1;
         if(starling.supportHighResolutions)
         {
            nativeScaleFactor = starling.nativeStage.contentsScaleFactor;
         }
         var starlingViewPort:Rectangle = starling.viewPort;
         var scaleFactor:Number = nativeScaleFactor / starling.contentScaleFactor;
         var point:Point = Pool.getPoint((event.stageX - starlingViewPort.x) * scaleFactor,(event.stageY - starlingViewPort.y) * scaleFactor);
         var isContained:Boolean = this.contains(this.stage.hitTest(point));
         if(!isContained)
         {
            Pool.putPoint(point);
         }
         else
         {
            this.globalToLocal(point,point);
            localMouseX = point.x;
            localMouseY = point.y;
            Pool.putPoint(point);
            if(localMouseX < this._leftViewPortOffset || localMouseY < this._topViewPortOffset || localMouseX >= this.actualWidth - this._rightViewPortOffset || localMouseY >= this.actualHeight - this._bottomViewPortOffset)
            {
               return;
            }
            targetHorizontalScrollPosition = this._horizontalScrollPosition;
            targetVerticalScrollPosition = this._verticalScrollPosition;
            scrollStep = this._verticalMouseWheelScrollStep;
            if(this._verticalMouseWheelScrollDirection == "horizontal")
            {
               if(scrollStep !== scrollStep)
               {
                  scrollStep = this.actualHorizontalScrollStep;
               }
               targetHorizontalScrollPosition -= event.delta * scrollStep;
               if(targetHorizontalScrollPosition < this._minHorizontalScrollPosition)
               {
                  targetHorizontalScrollPosition = this._minHorizontalScrollPosition;
               }
               else if(targetHorizontalScrollPosition > this._maxHorizontalScrollPosition)
               {
                  targetHorizontalScrollPosition = this._maxHorizontalScrollPosition;
               }
            }
            else
            {
               if(scrollStep !== scrollStep)
               {
                  scrollStep = this.actualVerticalScrollStep;
               }
               targetVerticalScrollPosition -= event.delta * scrollStep;
               if(targetVerticalScrollPosition < this._minVerticalScrollPosition)
               {
                  targetVerticalScrollPosition = this._minVerticalScrollPosition;
               }
               else if(targetVerticalScrollPosition > this._maxVerticalScrollPosition)
               {
                  targetVerticalScrollPosition = this._maxVerticalScrollPosition;
               }
            }
            this.throwTo(targetHorizontalScrollPosition,targetVerticalScrollPosition,this._mouseWheelScrollDuration);
         }
      }
      
      protected function nativeStage_orientationChangeHandler(event:flash.events.Event) : void
      {
         if(this._touchPointID < 0)
         {
            return;
         }
         this._startTouchX = this._previousTouchX = this._currentTouchX;
         this._startTouchY = this._previousTouchY = this._currentTouchY;
         this._startHorizontalScrollPosition = this._horizontalScrollPosition;
         this._startVerticalScrollPosition = this._verticalScrollPosition;
      }
      
      protected function horizontalScrollBar_touchHandler(event:TouchEvent) : void
      {
         var touch:Touch = null;
         var touchPosition:Point = null;
         var isInBounds:Boolean = false;
         if(!this._isEnabled)
         {
            this._horizontalScrollBarTouchPointID = -1;
            return;
         }
         var displayHorizontalScrollBar:DisplayObject = DisplayObject(event.currentTarget);
         if(this._horizontalScrollBarTouchPointID >= 0)
         {
            touch = event.getTouch(displayHorizontalScrollBar,"ended",this._horizontalScrollBarTouchPointID);
            if(!touch)
            {
               return;
            }
            this._horizontalScrollBarTouchPointID = -1;
            touchPosition = touch.getLocation(displayHorizontalScrollBar,Pool.getPoint());
            isInBounds = this.horizontalScrollBar.hitTest(touchPosition) !== null;
            Pool.putPoint(touchPosition);
            if(!isInBounds)
            {
               this.hideHorizontalScrollBar();
            }
         }
         else
         {
            touch = event.getTouch(displayHorizontalScrollBar,"began");
            if(touch)
            {
               this._horizontalScrollBarTouchPointID = touch.id;
               return;
            }
            if(this._isScrolling)
            {
               return;
            }
            touch = event.getTouch(displayHorizontalScrollBar,"hover");
            if(touch)
            {
               this.revealHorizontalScrollBar();
               return;
            }
            this.hideHorizontalScrollBar();
         }
      }
      
      protected function verticalScrollBar_touchHandler(event:TouchEvent) : void
      {
         var touch:Touch = null;
         var touchPosition:Point = null;
         var isInBounds:Boolean = false;
         if(!this._isEnabled)
         {
            this._verticalScrollBarTouchPointID = -1;
            return;
         }
         var displayVerticalScrollBar:DisplayObject = DisplayObject(event.currentTarget);
         if(this._verticalScrollBarTouchPointID >= 0)
         {
            touch = event.getTouch(displayVerticalScrollBar,"ended",this._verticalScrollBarTouchPointID);
            if(!touch)
            {
               return;
            }
            this._verticalScrollBarTouchPointID = -1;
            touchPosition = touch.getLocation(displayVerticalScrollBar,Pool.getPoint());
            isInBounds = this.verticalScrollBar.hitTest(touchPosition) !== null;
            Pool.putPoint(touchPosition);
            if(!isInBounds)
            {
               this.hideVerticalScrollBar();
            }
         }
         else
         {
            touch = event.getTouch(displayVerticalScrollBar,"began");
            if(touch)
            {
               this._verticalScrollBarTouchPointID = touch.id;
               return;
            }
            if(this._isScrolling)
            {
               return;
            }
            touch = event.getTouch(displayVerticalScrollBar,"hover");
            if(touch)
            {
               this.revealVerticalScrollBar();
               return;
            }
            this.hideVerticalScrollBar();
         }
      }
      
      protected function scroller_addedToStageHandler(event:starling.events.Event) : void
      {
         var starling:Starling = this.stage !== null ? this.stage.starling : Starling.current;
         starling.nativeStage.addEventListener("mouseWheel",nativeStage_mouseWheelHandler,false,0,true);
         starling.nativeStage.addEventListener("orientationChange",nativeStage_orientationChangeHandler,false,0,true);
      }
      
      protected function scroller_removedFromStageHandler(event:starling.events.Event) : void
      {
         var exclusiveTouch:ExclusiveTouch = null;
         var starling:Starling = this.stage !== null ? this.stage.starling : Starling.current;
         starling.nativeStage.removeEventListener("mouseWheel",nativeStage_mouseWheelHandler);
         starling.nativeStage.removeEventListener("orientationChange",nativeStage_orientationChangeHandler);
         if(this._touchPointID >= 0)
         {
            exclusiveTouch = ExclusiveTouch.forStage(this.stage);
            exclusiveTouch.removeEventListener("change",exclusiveTouch_changeHandler);
         }
         this._touchPointID = -1;
         this._horizontalScrollBarTouchPointID = -1;
         this._verticalScrollBarTouchPointID = -1;
         this._isDraggingHorizontally = false;
         this._isDraggingVertically = false;
         this._velocityX = 0;
         this._velocityY = 0;
         this._previousVelocityX.length = 0;
         this._previousVelocityY.length = 0;
         this._horizontalScrollBarIsScrolling = false;
         this._verticalScrollBarIsScrolling = false;
         this.removeEventListener("enterFrame",scroller_enterFrameHandler);
         this.stage.removeEventListener("touch",stage_touchHandler);
         if(this._verticalAutoScrollTween)
         {
            Starling.juggler.remove(this._verticalAutoScrollTween);
            this._verticalAutoScrollTween = null;
         }
         if(this._horizontalAutoScrollTween)
         {
            Starling.juggler.remove(this._horizontalAutoScrollTween);
            this._horizontalAutoScrollTween = null;
         }
         if(this._topPullTween)
         {
            this._topPullTween.dispatchEventWith("removeFromJuggler");
            this._topPullTween = null;
         }
         if(this._rightPullTween)
         {
            this._rightPullTween.dispatchEventWith("removeFromJuggler");
            this._rightPullTween = null;
         }
         if(this._bottomPullTween)
         {
            this._bottomPullTween.dispatchEventWith("removeFromJuggler");
            this._bottomPullTween = null;
         }
         if(this._leftPullTween)
         {
            this._leftPullTween.dispatchEventWith("removeFromJuggler");
            this._leftPullTween = null;
         }
         var oldHorizontalScrollPosition:Number = this._horizontalScrollPosition;
         var oldVerticalScrollPosition:Number = this._verticalScrollPosition;
         if(this._horizontalScrollPosition < this._minHorizontalScrollPosition)
         {
            this._horizontalScrollPosition = this._minHorizontalScrollPosition;
         }
         else if(this._horizontalScrollPosition > this._maxHorizontalScrollPosition)
         {
            this._horizontalScrollPosition = this._maxHorizontalScrollPosition;
         }
         if(this._verticalScrollPosition < this._minVerticalScrollPosition)
         {
            this._verticalScrollPosition = this._minVerticalScrollPosition;
         }
         else if(this._verticalScrollPosition > this._maxVerticalScrollPosition)
         {
            this._verticalScrollPosition = this._maxVerticalScrollPosition;
         }
         if(oldHorizontalScrollPosition != this._horizontalScrollPosition || oldVerticalScrollPosition != this._verticalScrollPosition)
         {
            this.dispatchEventWith("scroll");
         }
         this.completeScroll();
      }
      
      override protected function focusInHandler(event:starling.events.Event) : void
      {
         super.focusInHandler(event);
         var priority:int = -getDisplayObjectDepthFromStage(this);
         this.stage.starling.nativeStage.addEventListener("keyDown",nativeStage_keyDownHandler,false,priority,true);
         this.stage.starling.nativeStage.addEventListener("gestureDirectionalTap",stage_gestureDirectionalTapHandler,false,priority,true);
      }
      
      override protected function focusOutHandler(event:starling.events.Event) : void
      {
         super.focusOutHandler(event);
         this.stage.starling.nativeStage.removeEventListener("keyDown",nativeStage_keyDownHandler);
         this.stage.starling.nativeStage.removeEventListener("gestureDirectionalTap",stage_gestureDirectionalTapHandler);
      }
      
      protected function nativeStage_keyDownHandler(event:KeyboardEvent) : void
      {
         if(event.isDefaultPrevented())
         {
            return;
         }
         var newHorizontalScrollPosition:Number = this._horizontalScrollPosition;
         var newVerticalScrollPosition:Number = this._verticalScrollPosition;
         if(event.keyCode == 36)
         {
            newVerticalScrollPosition = this._minVerticalScrollPosition;
         }
         else if(event.keyCode == 35)
         {
            newVerticalScrollPosition = this._maxVerticalScrollPosition;
         }
         else if(event.keyCode == 33)
         {
            newVerticalScrollPosition = Math.max(this._minVerticalScrollPosition,this._verticalScrollPosition - this.viewPort.visibleHeight);
         }
         else if(event.keyCode == 34)
         {
            newVerticalScrollPosition = Math.min(this._maxVerticalScrollPosition,this._verticalScrollPosition + this.viewPort.visibleHeight);
         }
         else if(event.keyCode == 38)
         {
            newVerticalScrollPosition = Math.max(this._minVerticalScrollPosition,this._verticalScrollPosition - this.verticalScrollStep);
         }
         else if(event.keyCode == 40)
         {
            newVerticalScrollPosition = Math.min(this._maxVerticalScrollPosition,this._verticalScrollPosition + this.verticalScrollStep);
         }
         else if(event.keyCode == 37)
         {
            newHorizontalScrollPosition = Math.max(this._maxHorizontalScrollPosition,this._horizontalScrollPosition - this.horizontalScrollStep);
         }
         else if(event.keyCode == 39)
         {
            newHorizontalScrollPosition = Math.min(this._maxHorizontalScrollPosition,this._horizontalScrollPosition + this.horizontalScrollStep);
         }
         if(this._horizontalScrollPosition != newHorizontalScrollPosition)
         {
            event.preventDefault();
            this.horizontalScrollPosition = newHorizontalScrollPosition;
         }
         if(this._verticalScrollPosition != newVerticalScrollPosition)
         {
            event.preventDefault();
            this.verticalScrollPosition = newVerticalScrollPosition;
         }
      }
      
      protected function stage_gestureDirectionalTapHandler(event:TransformGestureEvent) : void
      {
         if(event.isDefaultPrevented())
         {
            return;
         }
         var newHorizontalScrollPosition:Number = this._horizontalScrollPosition;
         var newVerticalScrollPosition:Number = this._verticalScrollPosition;
         if(event.offsetY < 0)
         {
            newVerticalScrollPosition = Math.max(this._minVerticalScrollPosition,this._verticalScrollPosition - this.verticalScrollStep);
         }
         else if(event.offsetY > 0)
         {
            newVerticalScrollPosition = Math.min(this._maxVerticalScrollPosition,this._verticalScrollPosition + this.verticalScrollStep);
         }
         else if(event.offsetX < 0)
         {
            newHorizontalScrollPosition = Math.max(this._maxHorizontalScrollPosition,this._horizontalScrollPosition - this.horizontalScrollStep);
         }
         else if(event.offsetX > 0)
         {
            newHorizontalScrollPosition = Math.min(this._maxHorizontalScrollPosition,this._horizontalScrollPosition + this.horizontalScrollStep);
         }
         if(this._horizontalScrollPosition != newHorizontalScrollPosition)
         {
            event.stopImmediatePropagation();
            this.horizontalScrollPosition = newHorizontalScrollPosition;
         }
         if(this._verticalScrollPosition != newVerticalScrollPosition)
         {
            event.stopImmediatePropagation();
            this.verticalScrollPosition = newVerticalScrollPosition;
         }
      }
   }
}

