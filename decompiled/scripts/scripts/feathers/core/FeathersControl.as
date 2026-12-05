package feathers.core
{
   import feathers.controls.text.BitmapFontTextRenderer;
   import feathers.controls.text.StageTextTextEditor;
   import feathers.layout.ILayoutData;
   import feathers.layout.ILayoutDisplayObject;
   import feathers.motion.effectClasses.IEffectContext;
   import feathers.motion.effectClasses.IMoveEffectContext;
   import feathers.motion.effectClasses.IResizeEffectContext;
   import feathers.skins.IStyleProvider;
   import feathers.utils.display.getDisplayObjectDepthFromStage;
   import flash.errors.IllegalOperationError;
   import flash.geom.Matrix;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.utils.Dictionary;
   import flash.utils.getQualifiedClassName;
   import starling.display.DisplayObject;
   import starling.display.Sprite;
   import starling.events.Event;
   import starling.events.EventDispatcher;
   import starling.utils.MatrixUtil;
   import starling.utils.Pool;
   
   public class FeathersControl extends Sprite implements IFeathersControl, ILayoutDisplayObject
   {
      
      public static const INVALIDATION_FLAG_ALL:String = "all";
      
      public static const INVALIDATION_FLAG_STATE:String = "state";
      
      public static const INVALIDATION_FLAG_SIZE:String = "size";
      
      public static const INVALIDATION_FLAG_STYLES:String = "styles";
      
      public static const INVALIDATION_FLAG_SKIN:String = "skin";
      
      public static const INVALIDATION_FLAG_LAYOUT:String = "layout";
      
      public static const INVALIDATION_FLAG_DATA:String = "data";
      
      public static const INVALIDATION_FLAG_SCROLL:String = "scroll";
      
      public static const INVALIDATION_FLAG_SELECTED:String = "selected";
      
      public static const INVALIDATION_FLAG_FOCUS:String = "focus";
      
      protected static const INVALIDATION_FLAG_TEXT_RENDERER:String = "textRenderer";
      
      protected static const INVALIDATION_FLAG_TEXT_EDITOR:String = "textEditor";
      
      protected static const ILLEGAL_WIDTH_ERROR:String = "A component\'s width cannot be NaN.";
      
      protected static const ILLEGAL_HEIGHT_ERROR:String = "A component\'s height cannot be NaN.";
      
      protected static const ABSTRACT_CLASS_ERROR:String = "FeathersControl is an abstract class. For a lightweight Feathers wrapper, use feathers.controls.LayoutGroup.";
      
      private static const HELPER_POINT:Point = new Point();
      
      public static var defaultTextRendererFactory:Function = function():ITextRenderer
      {
         return new BitmapFontTextRenderer();
      };
      
      public static var defaultTextEditorFactory:Function = function():ITextEditor
      {
         return new StageTextTextEditor();
      };
      
      protected var _showEffectContext:IEffectContext = null;
      
      protected var _showEffect:Function = null;
      
      protected var _hideEffectContext:IEffectContext = null;
      
      protected var _hideEffect:Function = null;
      
      protected var _focusInEffectContext:IEffectContext = null;
      
      protected var _focusInEffect:Function = null;
      
      protected var _focusOutEffectContext:IEffectContext = null;
      
      protected var _focusOutEffect:Function = null;
      
      protected var _addedEffectContext:IEffectContext = null;
      
      protected var _addedEffect:Function = null;
      
      protected var _removedEffectContext:IEffectContext = null;
      
      protected var _disposeAfterRemovedEffect:Boolean = false;
      
      protected var _validationQueue:ValidationQueue;
      
      protected var _styleNameList:TokenList = new TokenList();
      
      protected var _styleProvider:IStyleProvider;
      
      protected var _isQuickHitAreaEnabled:Boolean = false;
      
      protected var _hitArea:Rectangle = new Rectangle();
      
      protected var _isInitializing:Boolean = false;
      
      protected var _isInitialized:Boolean = false;
      
      protected var _applyingStyles:Boolean = false;
      
      protected var _restrictedStyles:Dictionary;
      
      protected var _isAllInvalid:Boolean = false;
      
      protected var _invalidationFlags:Object = {};
      
      protected var _delayedInvalidationFlags:Object = {};
      
      protected var _isEnabled:Boolean = true;
      
      protected var _explicitWidth:Number = NaN;
      
      protected var _resizeEffectContext:IEffectContext = null;
      
      protected var _resizeEffect:Function = null;
      
      protected var _moveEffectContext:IEffectContext = null;
      
      protected var _moveEffect:Function = null;
      
      protected var actualWidth:Number = 0;
      
      protected var scaledActualWidth:Number = 0;
      
      protected var _explicitHeight:Number = NaN;
      
      protected var actualHeight:Number = 0;
      
      protected var scaledActualHeight:Number = 0;
      
      protected var _minTouchWidth:Number = 0;
      
      protected var _minTouchHeight:Number = 0;
      
      protected var _explicitMinWidth:Number = NaN;
      
      protected var actualMinWidth:Number = 0;
      
      protected var scaledActualMinWidth:Number = 0;
      
      protected var _explicitMinHeight:Number = NaN;
      
      protected var actualMinHeight:Number = 0;
      
      protected var scaledActualMinHeight:Number = 0;
      
      protected var _explicitMaxWidth:Number = Infinity;
      
      protected var _explicitMaxHeight:Number = Infinity;
      
      protected var _includeInLayout:Boolean = true;
      
      protected var _layoutData:ILayoutData;
      
      protected var _toolTip:String;
      
      protected var _focusManager:IFocusManager;
      
      protected var _focusOwner:IFocusDisplayObject;
      
      protected var _isFocusEnabled:Boolean = true;
      
      protected var _nextTabFocus:IFocusDisplayObject = null;
      
      protected var _previousTabFocus:IFocusDisplayObject = null;
      
      protected var _nextUpFocus:IFocusDisplayObject = null;
      
      protected var _nextRightFocus:IFocusDisplayObject = null;
      
      protected var _nextDownFocus:IFocusDisplayObject = null;
      
      protected var _nextLeftFocus:IFocusDisplayObject = null;
      
      protected var _focusIndicatorSkin:DisplayObject;
      
      protected var _focusPaddingTop:Number = 0;
      
      protected var _focusPaddingRight:Number = 0;
      
      protected var _focusPaddingBottom:Number = 0;
      
      protected var _focusPaddingLeft:Number = 0;
      
      protected var _hasFocus:Boolean = false;
      
      protected var _showFocus:Boolean = false;
      
      protected var _isValidating:Boolean = false;
      
      protected var _hasValidated:Boolean = false;
      
      protected var _depth:int = -1;
      
      protected var _suspendEffectsCount:int = 0;
      
      protected var _ignoreNextStyleRestriction:Boolean = false;
      
      protected var _invalidateCount:int = 0;
      
      protected var _isDisposed:Boolean = false;
      
      public function FeathersControl()
      {
         super();
         if(Object(this).constructor == FeathersControl)
         {
            throw new Error("FeathersControl is an abstract class. For a lightweight Feathers wrapper, use feathers.controls.LayoutGroup.");
         }
         this.styleProvider = this.defaultStyleProvider;
         this.addEventListener("addedToStage",feathersControl_addedToStageHandler);
         this.addEventListener("removedFromStage",feathersControl_removedFromStageHandler);
         if(this is IFocusDisplayObject)
         {
            this.addEventListener("focusIn",focusInHandler);
            this.addEventListener("focusOut",focusOutHandler);
         }
      }
      
      public function get showEffect() : Function
      {
         return this._showEffect;
      }
      
      public function set showEffect(value:Function) : void
      {
         this._showEffect = value;
      }
      
      public function get hideEffect() : Function
      {
         return this._hideEffect;
      }
      
      public function set hideEffect(value:Function) : void
      {
         this._hideEffect = value;
      }
      
      override public function set visible(value:Boolean) : void
      {
         if(this._suspendEffectsCount == 0 && this._hideEffectContext !== null)
         {
            this._hideEffectContext.interrupt();
            this._hideEffectContext = null;
         }
         if(this._suspendEffectsCount == 0 && this._showEffectContext !== null)
         {
            this._showEffectContext.interrupt();
            this._showEffectContext = null;
         }
         if(value)
         {
            super.visible = value;
            if(this.isCreated && this._suspendEffectsCount == 0 && this._showEffect !== null && this.stage !== null)
            {
               this._showEffectContext = IEffectContext(this._showEffect(this));
               this._showEffectContext.addEventListener("complete",showEffectContext_completeHandler);
               this._showEffectContext.play();
            }
         }
         else if(!this.isCreated || this._suspendEffectsCount > 0 || this._hideEffect === null || this.stage === null)
         {
            super.visible = value;
         }
         else
         {
            this._hideEffectContext = IEffectContext(this._hideEffect(this));
            this._hideEffectContext.addEventListener("complete",hideEffectContext_completeHandler);
            this._hideEffectContext.play();
         }
      }
      
      public function get focusInEffect() : Function
      {
         return this._focusInEffect;
      }
      
      public function set focusInEffect(value:Function) : void
      {
         this._focusInEffect = value;
      }
      
      public function get focusOutEffect() : Function
      {
         return this._focusOutEffect;
      }
      
      public function set focusOutEffect(value:Function) : void
      {
         this._focusOutEffect = value;
      }
      
      public function get addedEffect() : Function
      {
         return this._addedEffect;
      }
      
      public function set addedEffect(value:Function) : void
      {
         this._addedEffect = value;
      }
      
      public function get styleName() : String
      {
         return this._styleNameList.value;
      }
      
      public function set styleName(value:String) : void
      {
         this._styleNameList.value = value;
      }
      
      public function get styleNameList() : TokenList
      {
         return this._styleNameList;
      }
      
      public function get styleProvider() : IStyleProvider
      {
         return this._styleProvider;
      }
      
      public function set styleProvider(value:IStyleProvider) : void
      {
         if(this._styleProvider === value)
         {
            return;
         }
         if(this._applyingStyles)
         {
            throw new IllegalOperationError("Cannot change styleProvider while the current style provider is applying styles.");
         }
         if(this._styleProvider !== null && this._styleProvider is EventDispatcher)
         {
            EventDispatcher(this._styleProvider).removeEventListener("change",styleProvider_changeHandler);
         }
         this._styleProvider = value;
         if(this._styleProvider !== null)
         {
            if(this.isInitialized)
            {
               this._applyingStyles = true;
               this._styleProvider.applyStyles(this);
               this._applyingStyles = false;
            }
            if(this._styleProvider is EventDispatcher)
            {
               EventDispatcher(this._styleProvider).addEventListener("change",styleProvider_changeHandler);
            }
         }
      }
      
      protected function get defaultStyleProvider() : IStyleProvider
      {
         return null;
      }
      
      public function get isQuickHitAreaEnabled() : Boolean
      {
         return this._isQuickHitAreaEnabled;
      }
      
      public function set isQuickHitAreaEnabled(value:Boolean) : void
      {
         this._isQuickHitAreaEnabled = value;
      }
      
      public function get isInitialized() : Boolean
      {
         return this._isInitialized;
      }
      
      public function get isEnabled() : Boolean
      {
         return _isEnabled;
      }
      
      public function set isEnabled(value:Boolean) : void
      {
         if(this._isEnabled == value)
         {
            return;
         }
         this._isEnabled = value;
         this.invalidate("state");
      }
      
      public function get explicitWidth() : Number
      {
         return this._explicitWidth;
      }
      
      public function get resizeEffect() : Function
      {
         return this._resizeEffect;
      }
      
      public function set resizeEffect(value:Function) : void
      {
         this._resizeEffect = value;
      }
      
      public function get moveEffect() : Function
      {
         return this._moveEffect;
      }
      
      public function set moveEffect(value:Function) : void
      {
         this._moveEffect = value;
      }
      
      override public function set x(value:Number) : void
      {
         var moveEffectContext:IMoveEffectContext = null;
         var newY:Number = this.y;
         if(this._suspendEffectsCount == 0 && this._moveEffectContext !== null)
         {
            if(this._moveEffectContext is IMoveEffectContext)
            {
               moveEffectContext = IMoveEffectContext(this._moveEffectContext);
               newY = moveEffectContext.newY;
            }
            this._moveEffectContext.interrupt();
            this._moveEffectContext = null;
         }
         if(this.isCreated && this._suspendEffectsCount == 0 && this._moveEffect !== null)
         {
            this._moveEffectContext = IEffectContext(this._moveEffect(this));
            this._moveEffectContext.addEventListener("complete",moveEffectContext_completeHandler);
            if(this._moveEffectContext is IMoveEffectContext)
            {
               moveEffectContext = IMoveEffectContext(this._moveEffectContext);
               moveEffectContext.oldX = this.x;
               moveEffectContext.oldY = this.y;
               moveEffectContext.newX = value;
               moveEffectContext.newY = newY;
            }
            else
            {
               super.x = value;
            }
            this._moveEffectContext.play();
         }
         else
         {
            super.x = value;
         }
      }
      
      override public function set y(value:Number) : void
      {
         var moveEffectContext:IMoveEffectContext = null;
         var newX:Number = this.x;
         if(this._suspendEffectsCount == 0 && this._moveEffectContext !== null)
         {
            if(this._moveEffectContext is IMoveEffectContext)
            {
               moveEffectContext = IMoveEffectContext(this._moveEffectContext);
               newX = moveEffectContext.newX;
            }
            this._moveEffectContext.interrupt();
            this._moveEffectContext = null;
         }
         if(this.isCreated && this._suspendEffectsCount == 0 && this._moveEffect !== null)
         {
            this._moveEffectContext = IEffectContext(this._moveEffect(this));
            this._moveEffectContext.addEventListener("complete",moveEffectContext_completeHandler);
            if(this._moveEffectContext is IMoveEffectContext)
            {
               moveEffectContext = IMoveEffectContext(this._moveEffectContext);
               moveEffectContext.oldX = this.x;
               moveEffectContext.oldY = this.y;
               moveEffectContext.newX = newX;
               moveEffectContext.newY = value;
            }
            else
            {
               super.y = value;
            }
            this._moveEffectContext.play();
         }
         else
         {
            super.y = value;
         }
      }
      
      override public function get width() : Number
      {
         return this.scaledActualWidth;
      }
      
      override public function set width(value:Number) : void
      {
         var resizeEffectContext:IResizeEffectContext = null;
         var result:Boolean = false;
         var valueIsNaN:Boolean = value !== value;
         if(valueIsNaN && this._explicitWidth !== this._explicitWidth)
         {
            return;
         }
         if(this.scaleX != 1)
         {
            value /= this.scaleX;
         }
         if(this._explicitWidth == value)
         {
            return;
         }
         var hasSetExplicitWidth:Boolean = false;
         var newHeight:Number = this.actualHeight;
         if(this._suspendEffectsCount == 0 && this._resizeEffectContext !== null)
         {
            if(this._resizeEffectContext is IResizeEffectContext)
            {
               resizeEffectContext = IResizeEffectContext(this._resizeEffectContext);
               newHeight = resizeEffectContext.newHeight;
            }
            this._resizeEffectContext.interrupt();
            this._resizeEffectContext = null;
         }
         if(!valueIsNaN && this.isCreated && this._suspendEffectsCount == 0 && this._resizeEffect !== null)
         {
            this._resizeEffectContext = IEffectContext(this._resizeEffect(this));
            this._resizeEffectContext.addEventListener("complete",resizeEffectContext_completeHandler);
            if(this._resizeEffectContext is IResizeEffectContext)
            {
               resizeEffectContext = IResizeEffectContext(this._resizeEffectContext);
               resizeEffectContext.oldWidth = this.actualWidth;
               resizeEffectContext.oldHeight = this.actualHeight;
               resizeEffectContext.newWidth = value;
               resizeEffectContext.newHeight = newHeight;
            }
            else
            {
               this._explicitWidth = value;
               hasSetExplicitWidth = true;
            }
            this._resizeEffectContext.play();
         }
         else
         {
            this._explicitWidth = value;
            hasSetExplicitWidth = true;
         }
         if(hasSetExplicitWidth)
         {
            if(valueIsNaN)
            {
               this.actualWidth = this.scaledActualWidth = 0;
               this.invalidate("size");
            }
            else
            {
               result = this.saveMeasurements(value,this.actualHeight,this.actualMinWidth,this.actualMinHeight);
               if(result)
               {
                  this.invalidate("size");
               }
            }
         }
      }
      
      public function get explicitHeight() : Number
      {
         return this._explicitHeight;
      }
      
      override public function get height() : Number
      {
         return this.scaledActualHeight;
      }
      
      override public function set height(value:Number) : void
      {
         var resizeEffectContext:IResizeEffectContext = null;
         var result:Boolean = false;
         var valueIsNaN:Boolean = value !== value;
         if(valueIsNaN && this._explicitHeight !== this._explicitHeight)
         {
            return;
         }
         if(this.scaleY != 1)
         {
            value /= this.scaleY;
         }
         if(this._explicitHeight == value)
         {
            return;
         }
         var hasSetExplicitHeight:Boolean = false;
         var newWidth:Number = this.actualWidth;
         if(this._suspendEffectsCount == 0 && this._resizeEffectContext !== null)
         {
            if(this._resizeEffectContext is IResizeEffectContext)
            {
               resizeEffectContext = IResizeEffectContext(this._resizeEffectContext);
               newWidth = resizeEffectContext.newWidth;
            }
            this._resizeEffectContext.interrupt();
            this._resizeEffectContext = null;
         }
         if(!valueIsNaN && this.isCreated && this._suspendEffectsCount == 0 && this._resizeEffect !== null)
         {
            this._resizeEffectContext = IEffectContext(this._resizeEffect(this));
            this._resizeEffectContext.addEventListener("complete",resizeEffectContext_completeHandler);
            if(this._resizeEffectContext is IResizeEffectContext)
            {
               resizeEffectContext = IResizeEffectContext(this._resizeEffectContext);
               resizeEffectContext.oldWidth = this.actualWidth;
               resizeEffectContext.oldHeight = this.actualHeight;
               resizeEffectContext.newWidth = newWidth;
               resizeEffectContext.newHeight = value;
            }
            else
            {
               this._explicitHeight = value;
               hasSetExplicitHeight = true;
            }
            this._resizeEffectContext.play();
         }
         else
         {
            this._explicitHeight = value;
            hasSetExplicitHeight = true;
         }
         if(hasSetExplicitHeight)
         {
            if(valueIsNaN)
            {
               this.actualHeight = this.scaledActualHeight = 0;
               this.invalidate("size");
            }
            else
            {
               result = this.saveMeasurements(this.actualWidth,value,this.actualMinWidth,this.actualMinHeight);
               if(result)
               {
                  this.invalidate("size");
               }
            }
         }
      }
      
      public function get minTouchWidth() : Number
      {
         return this._minTouchWidth;
      }
      
      public function set minTouchWidth(value:Number) : void
      {
         if(this._minTouchWidth == value)
         {
            return;
         }
         this._minTouchWidth = value;
         this.refreshHitAreaX();
      }
      
      public function get minTouchHeight() : Number
      {
         return this._minTouchHeight;
      }
      
      public function set minTouchHeight(value:Number) : void
      {
         if(this._minTouchHeight == value)
         {
            return;
         }
         this._minTouchHeight = value;
         this.refreshHitAreaY();
      }
      
      public function get explicitMinWidth() : Number
      {
         return this._explicitMinWidth;
      }
      
      public function get minWidth() : Number
      {
         return this.scaledActualMinWidth;
      }
      
      public function set minWidth(value:Number) : void
      {
         var actualWidth:Number = NaN;
         var valueIsNaN:Boolean = value !== value;
         if(valueIsNaN && this._explicitMinWidth !== this._explicitMinWidth)
         {
            return;
         }
         if(this.scaleX != 1)
         {
            value /= this.scaleX;
         }
         if(this._explicitMinWidth == value)
         {
            return;
         }
         var oldValue:Number = this._explicitMinWidth;
         this._explicitMinWidth = value;
         if(valueIsNaN)
         {
            this.actualMinWidth = this.scaledActualMinWidth = 0;
            this.invalidate("size");
         }
         else
         {
            actualWidth = this.actualWidth;
            this.saveMeasurements(actualWidth,this.actualHeight,value,this.actualMinHeight);
            if(this._explicitWidth !== this._explicitWidth && (actualWidth < value || actualWidth == oldValue))
            {
               this.invalidate("size");
            }
         }
      }
      
      public function get explicitMinHeight() : Number
      {
         return this._explicitMinHeight;
      }
      
      public function get minHeight() : Number
      {
         return this.scaledActualMinHeight;
      }
      
      public function set minHeight(value:Number) : void
      {
         var actualHeight:Number = NaN;
         var valueIsNaN:Boolean = value !== value;
         if(valueIsNaN && this._explicitMinHeight !== this._explicitMinHeight)
         {
            return;
         }
         if(this.scaleY != 1)
         {
            value /= this.scaleY;
         }
         if(this._explicitMinHeight == value)
         {
            return;
         }
         var oldValue:Number = this._explicitMinHeight;
         this._explicitMinHeight = value;
         if(valueIsNaN)
         {
            this.actualMinHeight = this.scaledActualMinHeight = 0;
            this.invalidate("size");
         }
         else
         {
            actualHeight = this.actualHeight;
            this.saveMeasurements(this.actualWidth,actualHeight,this.actualMinWidth,value);
            if(this._explicitHeight !== this._explicitHeight && (actualHeight < value || actualHeight == oldValue))
            {
               this.invalidate("size");
            }
         }
      }
      
      public function get explicitMaxWidth() : Number
      {
         return this._explicitMaxWidth;
      }
      
      public function get maxWidth() : Number
      {
         return this._explicitMaxWidth;
      }
      
      public function set maxWidth(value:Number) : void
      {
         if(value < 0)
         {
            value = 0;
         }
         if(this._explicitMaxWidth == value)
         {
            return;
         }
         if(value !== value)
         {
            throw new ArgumentError("maxWidth cannot be NaN");
         }
         var oldValue:Number = this._explicitMaxWidth;
         this._explicitMaxWidth = value;
         if(this._explicitWidth !== this._explicitWidth && (this.actualWidth > value || this.actualWidth == oldValue))
         {
            this.invalidate("size");
         }
      }
      
      public function get explicitMaxHeight() : Number
      {
         return this._explicitMaxHeight;
      }
      
      public function get maxHeight() : Number
      {
         return this._explicitMaxHeight;
      }
      
      public function set maxHeight(value:Number) : void
      {
         if(value < 0)
         {
            value = 0;
         }
         if(this._explicitMaxHeight == value)
         {
            return;
         }
         if(value !== value)
         {
            throw new ArgumentError("maxHeight cannot be NaN");
         }
         var oldValue:Number = this._explicitMaxHeight;
         this._explicitMaxHeight = value;
         if(this._explicitHeight !== this._explicitHeight && (this.actualHeight > value || this.actualHeight == oldValue))
         {
            this.invalidate("size");
         }
      }
      
      override public function set scaleX(value:Number) : void
      {
         super.scaleX = value;
         this.saveMeasurements(this.actualWidth,this.actualHeight,this.actualMinWidth,this.actualMinHeight);
      }
      
      override public function set scaleY(value:Number) : void
      {
         super.scaleY = value;
         this.saveMeasurements(this.actualWidth,this.actualHeight,this.actualMinWidth,this.actualMinHeight);
      }
      
      public function get includeInLayout() : Boolean
      {
         return this._includeInLayout;
      }
      
      public function set includeInLayout(value:Boolean) : void
      {
         if(this._includeInLayout == value)
         {
            return;
         }
         this._includeInLayout = value;
         this.dispatchEventWith("layoutDataChange");
      }
      
      public function get layoutData() : ILayoutData
      {
         return this._layoutData;
      }
      
      public function set layoutData(value:ILayoutData) : void
      {
         if(this._layoutData == value)
         {
            return;
         }
         if(this._layoutData)
         {
            this._layoutData.removeEventListener("change",layoutData_changeHandler);
         }
         this._layoutData = value;
         if(this._layoutData)
         {
            this._layoutData.addEventListener("change",layoutData_changeHandler);
         }
         this.dispatchEventWith("layoutDataChange");
      }
      
      public function get toolTip() : String
      {
         return this._toolTip;
      }
      
      public function set toolTip(value:String) : void
      {
         this._toolTip = value;
      }
      
      public function get focusManager() : IFocusManager
      {
         return this._focusManager;
      }
      
      public function set focusManager(value:IFocusManager) : void
      {
         if(!(this is IFocusDisplayObject))
         {
            throw new IllegalOperationError("Cannot pass a focus manager to a component that does not implement feathers.core.IFocusDisplayObject");
         }
         if(this._focusManager == value)
         {
            return;
         }
         this._focusManager = value;
      }
      
      public function get focusOwner() : IFocusDisplayObject
      {
         return this._focusOwner;
      }
      
      public function set focusOwner(value:IFocusDisplayObject) : void
      {
         this._focusOwner = value;
      }
      
      public function get isFocusEnabled() : Boolean
      {
         return this._isEnabled && this._isFocusEnabled;
      }
      
      public function set isFocusEnabled(value:Boolean) : void
      {
         if(!(this is IFocusDisplayObject))
         {
            throw new IllegalOperationError("Cannot enable focus on a component that does not implement feathers.core.IFocusDisplayObject");
         }
         if(this._isFocusEnabled == value)
         {
            return;
         }
         this._isFocusEnabled = value;
      }
      
      public function get isShowingFocus() : Boolean
      {
         return this._showFocus;
      }
      
      public function get maintainTouchFocus() : Boolean
      {
         return false;
      }
      
      public function get nextTabFocus() : IFocusDisplayObject
      {
         return this._nextTabFocus;
      }
      
      public function set nextTabFocus(value:IFocusDisplayObject) : void
      {
         if(!(this is IFocusDisplayObject))
         {
            throw new IllegalOperationError("Cannot set nextTabFocus on a component that does not implement feathers.core.IFocusDisplayObject");
         }
         this._nextTabFocus = value;
      }
      
      public function get previousTabFocus() : IFocusDisplayObject
      {
         return this._previousTabFocus;
      }
      
      public function set previousTabFocus(value:IFocusDisplayObject) : void
      {
         if(!(this is IFocusDisplayObject))
         {
            throw new IllegalOperationError("Cannot set previousTabFocus on a component that does not implement feathers.core.IFocusDisplayObject");
         }
         this._previousTabFocus = value;
      }
      
      public function get nextUpFocus() : IFocusDisplayObject
      {
         return this._nextUpFocus;
      }
      
      public function set nextUpFocus(value:IFocusDisplayObject) : void
      {
         if(!(this is IFocusDisplayObject))
         {
            throw new IllegalOperationError("Cannot set nextUpFocus on a component that does not implement feathers.core.IFocusDisplayObject");
         }
         this._nextUpFocus = value;
      }
      
      public function get nextRightFocus() : IFocusDisplayObject
      {
         return this._nextRightFocus;
      }
      
      public function set nextRightFocus(value:IFocusDisplayObject) : void
      {
         if(!(this is IFocusDisplayObject))
         {
            throw new IllegalOperationError("Cannot set nextRightFocus on a component that does not implement feathers.core.IFocusDisplayObject");
         }
         this._nextRightFocus = value;
      }
      
      public function get nextDownFocus() : IFocusDisplayObject
      {
         return this._nextDownFocus;
      }
      
      public function set nextDownFocus(value:IFocusDisplayObject) : void
      {
         if(!(this is IFocusDisplayObject))
         {
            throw new IllegalOperationError("Cannot set nextDownFocus on a component that does not implement feathers.core.IFocusDisplayObject");
         }
         this._nextDownFocus = value;
      }
      
      public function get nextLeftFocus() : IFocusDisplayObject
      {
         return this._nextLeftFocus;
      }
      
      public function set nextLeftFocus(value:IFocusDisplayObject) : void
      {
         if(!(this is IFocusDisplayObject))
         {
            throw new IllegalOperationError("Cannot set nextLeftFocus on a component that does not implement feathers.core.IFocusDisplayObject");
         }
         this._nextLeftFocus = value;
      }
      
      public function get focusIndicatorSkin() : DisplayObject
      {
         return this._focusIndicatorSkin;
      }
      
      public function set focusIndicatorSkin(value:DisplayObject) : void
      {
         if(!(this is IFocusDisplayObject))
         {
            throw new IllegalOperationError("Cannot set focus indicator skin on a component that does not implement feathers.core.IFocusDisplayObject");
         }
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._focusIndicatorSkin === value)
         {
            return;
         }
         if(this._focusIndicatorSkin)
         {
            if(this._focusIndicatorSkin.parent == this)
            {
               this._focusIndicatorSkin.removeFromParent(false);
            }
            if(this._focusIndicatorSkin is IStateObserver && this is IStateContext)
            {
               IStateObserver(this._focusIndicatorSkin).stateContext = null;
            }
         }
         this._focusIndicatorSkin = value;
         if(this._focusIndicatorSkin)
         {
            this._focusIndicatorSkin.touchable = false;
         }
         if(this._focusIndicatorSkin is IStateObserver && this is IStateContext)
         {
            IStateObserver(this._focusIndicatorSkin).stateContext = IStateContext(this);
         }
         if(this._focusManager && this._focusManager.focus == this)
         {
            this.invalidate("styles");
         }
      }
      
      public function get focusPadding() : Number
      {
         return this._focusPaddingTop;
      }
      
      public function set focusPadding(value:Number) : void
      {
         this.focusPaddingTop = value;
         this.focusPaddingRight = value;
         this.focusPaddingBottom = value;
         this.focusPaddingLeft = value;
      }
      
      public function get focusPaddingTop() : Number
      {
         return this._focusPaddingTop;
      }
      
      public function set focusPaddingTop(value:Number) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._focusPaddingTop == value)
         {
            return;
         }
         this._focusPaddingTop = value;
         this.invalidate("focus");
      }
      
      public function get focusPaddingRight() : Number
      {
         return this._focusPaddingRight;
      }
      
      public function set focusPaddingRight(value:Number) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._focusPaddingRight == value)
         {
            return;
         }
         this._focusPaddingRight = value;
         this.invalidate("focus");
      }
      
      public function get focusPaddingBottom() : Number
      {
         return this._focusPaddingBottom;
      }
      
      public function set focusPaddingBottom(value:Number) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._focusPaddingBottom == value)
         {
            return;
         }
         this._focusPaddingBottom = value;
         this.invalidate("focus");
      }
      
      public function get focusPaddingLeft() : Number
      {
         return this._focusPaddingLeft;
      }
      
      public function set focusPaddingLeft(value:Number) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._focusPaddingLeft == value)
         {
            return;
         }
         this._focusPaddingLeft = value;
         this.invalidate("focus");
      }
      
      public function get effectsSuspended() : Boolean
      {
         return this._suspendEffectsCount > 0;
      }
      
      public function get isCreated() : Boolean
      {
         return this._hasValidated;
      }
      
      public function get depth() : int
      {
         return this._depth;
      }
      
      override public function getBounds(targetSpace:DisplayObject, resultRect:Rectangle = null) : Rectangle
      {
         var matrix:Matrix = null;
         if(!resultRect)
         {
            resultRect = new Rectangle();
         }
         var minX:Number = 1.7976931348623157e+308;
         var maxX:Number = -1.7976931348623157e+308;
         var minY:Number = 1.7976931348623157e+308;
         var maxY:Number = -1.7976931348623157e+308;
         if(targetSpace == this)
         {
            minX = 0;
            minY = 0;
            maxX = this.actualWidth;
            maxY = this.actualHeight;
         }
         else
         {
            matrix = Pool.getMatrix();
            this.getTransformationMatrix(targetSpace,matrix);
            MatrixUtil.transformCoords(matrix,0,0,HELPER_POINT);
            minX = minX < HELPER_POINT.x ? minX : HELPER_POINT.x;
            maxX = maxX > HELPER_POINT.x ? maxX : HELPER_POINT.x;
            minY = minY < HELPER_POINT.y ? minY : HELPER_POINT.y;
            maxY = maxY > HELPER_POINT.y ? maxY : HELPER_POINT.y;
            MatrixUtil.transformCoords(matrix,0,this.actualHeight,HELPER_POINT);
            minX = minX < HELPER_POINT.x ? minX : HELPER_POINT.x;
            maxX = maxX > HELPER_POINT.x ? maxX : HELPER_POINT.x;
            minY = minY < HELPER_POINT.y ? minY : HELPER_POINT.y;
            maxY = maxY > HELPER_POINT.y ? maxY : HELPER_POINT.y;
            MatrixUtil.transformCoords(matrix,this.actualWidth,0,HELPER_POINT);
            minX = minX < HELPER_POINT.x ? minX : HELPER_POINT.x;
            maxX = maxX > HELPER_POINT.x ? maxX : HELPER_POINT.x;
            minY = minY < HELPER_POINT.y ? minY : HELPER_POINT.y;
            maxY = maxY > HELPER_POINT.y ? maxY : HELPER_POINT.y;
            MatrixUtil.transformCoords(matrix,this.actualWidth,this.actualHeight,HELPER_POINT);
            minX = minX < HELPER_POINT.x ? minX : HELPER_POINT.x;
            maxX = maxX > HELPER_POINT.x ? maxX : HELPER_POINT.x;
            minY = minY < HELPER_POINT.y ? minY : HELPER_POINT.y;
            maxY = maxY > HELPER_POINT.y ? maxY : HELPER_POINT.y;
            Pool.putMatrix(matrix);
         }
         resultRect.x = minX;
         resultRect.y = minY;
         resultRect.width = maxX - minX;
         resultRect.height = maxY - minY;
         return resultRect;
      }
      
      override public function hitTest(localPoint:Point) : DisplayObject
      {
         if(this._isQuickHitAreaEnabled)
         {
            if(!this.visible || !this.touchable)
            {
               return null;
            }
            if(this.mask && !this.hitTestMask(localPoint))
            {
               return null;
            }
            return this._hitArea.containsPoint(localPoint) ? this : null;
         }
         return super.hitTest(localPoint);
      }
      
      override public function dispose() : void
      {
         if(this._focusIndicatorSkin !== null && this._focusIndicatorSkin.parent !== this)
         {
            this._focusIndicatorSkin.dispose();
         }
         this._isDisposed = true;
         this._validationQueue = null;
         this.layoutData = null;
         this._styleNameList.removeEventListeners();
         super.dispose();
      }
      
      public function invalidate(flag:String = "all") : void
      {
         var isAlreadyInvalid:Boolean = this.isInvalid();
         var isAlreadyDelayedInvalid:Boolean = false;
         if(this._isValidating)
         {
            var _loc6_:int = 0;
            var _loc5_:Object = this._delayedInvalidationFlags;
            for(var otherFlag:String in _loc5_)
            {
               isAlreadyDelayedInvalid = true;
            }
         }
         if(!flag || flag == "all")
         {
            if(this._isValidating)
            {
               this._delayedInvalidationFlags["all"] = true;
            }
            else
            {
               this._isAllInvalid = true;
            }
         }
         else if(this._isValidating)
         {
            this._delayedInvalidationFlags[flag] = true;
         }
         else if(flag != "all" && !this._invalidationFlags.hasOwnProperty(flag))
         {
            this._invalidationFlags[flag] = true;
         }
         if(this._validationQueue === null || !this._isInitialized)
         {
            return;
         }
         if(this._isValidating)
         {
            if(isAlreadyDelayedInvalid)
            {
               return;
            }
            this._invalidateCount++;
            if(this._invalidateCount >= 10)
            {
               throw new Error(getQualifiedClassName(this) + " returned to validation queue too many times during validation. This may be an infinite loop. Try to avoid doing anything that calls invalidate() during validation.");
            }
            this._validationQueue.addControl(this);
            return;
         }
         if(isAlreadyInvalid)
         {
            return;
         }
         this._invalidateCount = 0;
         this._validationQueue.addControl(this);
      }
      
      public function validate() : void
      {
         if(this._isDisposed)
         {
            return;
         }
         if(!this._isInitialized)
         {
            if(this._isInitializing)
            {
               throw new IllegalOperationError("A component cannot validate until after it has finished initializing.");
            }
            this.initializeNow();
         }
         if(!this.isInvalid())
         {
            return;
         }
         if(this._isValidating)
         {
            return;
         }
         this._isValidating = true;
         this.draw();
         for(var flag:String in this._invalidationFlags)
         {
            delete this._invalidationFlags[flag];
         }
         this._isAllInvalid = false;
         for(flag in this._delayedInvalidationFlags)
         {
            if(flag == "all")
            {
               this._isAllInvalid = true;
            }
            else
            {
               this._invalidationFlags[flag] = true;
            }
            delete this._delayedInvalidationFlags[flag];
         }
         this._isValidating = false;
         if(!this._hasValidated)
         {
            this._hasValidated = true;
            this.dispatchEventWith("creationComplete");
            if(this._suspendEffectsCount == 0 && this.stage !== null && this._addedEffect !== null)
            {
               this._addedEffectContext = IEffectContext(this._addedEffect(this));
               this._addedEffectContext.addEventListener("complete",addedEffectContext_completeHandler);
               this._addedEffectContext.play();
            }
         }
      }
      
      public function isInvalid(flag:String = null) : Boolean
      {
         if(this._isAllInvalid)
         {
            return true;
         }
         if(!flag)
         {
            var _loc3_:int = 0;
            var _loc2_:Object = this._invalidationFlags;
            for(flag in _loc2_)
            {
               return true;
            }
            return false;
         }
         return this._invalidationFlags[flag];
      }
      
      public function setSize(width:Number, height:Number) : void
      {
         var resizeEffectContext:IResizeEffectContext = null;
         var result:Boolean = false;
         var hasSetExplicitSize:Boolean = false;
         if(this._suspendEffectsCount == 0 && this._resizeEffectContext !== null)
         {
            this._resizeEffectContext.interrupt();
            this._resizeEffectContext = null;
         }
         var widthIsNaN:Boolean = width !== width;
         var heightIsNaN:Boolean = height !== height;
         if((!widthIsNaN || !heightIsNaN) && this.isCreated && this._suspendEffectsCount == 0 && this._resizeEffect !== null)
         {
            this._resizeEffectContext = IEffectContext(this._resizeEffect(this));
            this._resizeEffectContext.addEventListener("complete",resizeEffectContext_completeHandler);
            if(this._resizeEffectContext is IResizeEffectContext)
            {
               resizeEffectContext = IResizeEffectContext(this._resizeEffectContext);
               resizeEffectContext.oldWidth = this.actualWidth;
               resizeEffectContext.oldHeight = this.actualHeight;
               if(widthIsNaN)
               {
                  resizeEffectContext.newWidth = this.actualWidth;
               }
               else
               {
                  resizeEffectContext.newWidth = width;
               }
               if(heightIsNaN)
               {
                  resizeEffectContext.newHeight = this.actualHeight;
               }
               else
               {
                  resizeEffectContext.newHeight = height;
               }
            }
            else
            {
               this._explicitWidth = width;
               this._explicitHeight = height;
               hasSetExplicitSize = true;
            }
            this._resizeEffectContext.play();
         }
         else
         {
            this._explicitWidth = width;
            this._explicitHeight = height;
            hasSetExplicitSize = true;
         }
         if(hasSetExplicitSize)
         {
            if(widthIsNaN)
            {
               this.actualWidth = this.scaledActualWidth = 0;
            }
            if(heightIsNaN)
            {
               this.actualHeight = this.scaledActualHeight = 0;
            }
            if(widthIsNaN || heightIsNaN)
            {
               this.invalidate("size");
            }
            else
            {
               result = this.saveMeasurements(width,height,this.actualMinWidth,this.actualMinHeight);
               if(result)
               {
                  this.invalidate("size");
               }
            }
         }
      }
      
      public function move(x:Number, y:Number) : void
      {
         var moveEffectContext:IMoveEffectContext = null;
         if(this._suspendEffectsCount == 0 && this._moveEffectContext !== null)
         {
            this._moveEffectContext.interrupt();
            this._moveEffectContext = null;
         }
         if(this.isCreated && this._suspendEffectsCount == 0 && this._moveEffect !== null)
         {
            this._moveEffectContext = IEffectContext(this._moveEffect(this));
            this._moveEffectContext.addEventListener("complete",moveEffectContext_completeHandler);
            if(this._moveEffectContext is IMoveEffectContext)
            {
               moveEffectContext = IMoveEffectContext(this._moveEffectContext);
               moveEffectContext.oldX = this.x;
               moveEffectContext.oldY = this.y;
               moveEffectContext.newX = x;
               moveEffectContext.newY = y;
            }
            else
            {
               super.x = x;
               super.y = y;
            }
            this._moveEffectContext.play();
         }
         else
         {
            super.x = x;
            super.y = y;
         }
      }
      
      public function removeFromParentWithEffect(effect:Function, dispose:Boolean = false) : void
      {
         if(this.isCreated && this._suspendEffectsCount == 0)
         {
            this._disposeAfterRemovedEffect = dispose;
            this._removedEffectContext = IEffectContext(effect(this));
            this._removedEffectContext.addEventListener("complete",removedEffectContext_completeHandler);
            this._removedEffectContext.play();
         }
         else
         {
            this.removeFromParent(dispose);
         }
      }
      
      public function resetStyleProvider() : void
      {
         this.styleProvider = this.defaultStyleProvider;
      }
      
      public function suspendEffects() : void
      {
         this._suspendEffectsCount++;
      }
      
      public function resumeEffects() : void
      {
         this._suspendEffectsCount--;
      }
      
      public function showFocus() : void
      {
         if(!this._hasFocus || !this._focusIndicatorSkin)
         {
            return;
         }
         this._showFocus = true;
         this.invalidate("focus");
      }
      
      public function hideFocus() : void
      {
         if(!this._hasFocus || !this._focusIndicatorSkin)
         {
            return;
         }
         this._showFocus = false;
         this.invalidate("focus");
      }
      
      public function initializeNow() : void
      {
         if(this._isInitialized || this._isInitializing)
         {
            return;
         }
         this._isInitializing = true;
         this.initialize();
         this.invalidate();
         this._isInitializing = false;
         this._isInitialized = true;
         this.dispatchEventWith("initialize");
         if(this._styleProvider !== null)
         {
            this._applyingStyles = true;
            this._styleProvider.applyStyles(this);
            this._applyingStyles = false;
         }
         this._styleNameList.addEventListener("change",styleNameList_changeHandler);
      }
      
      protected function setSizeInternal(width:Number, height:Number, canInvalidate:Boolean) : Boolean
      {
         var changed:Boolean = this.saveMeasurements(width,height,this.actualMinWidth,this.actualMinHeight);
         if(canInvalidate && changed)
         {
            this.invalidate("size");
         }
         return changed;
      }
      
      protected function saveMeasurements(width:Number, height:Number, minWidth:Number = 0, minHeight:Number = 0) : Boolean
      {
         if(this._explicitMinWidth === this._explicitMinWidth)
         {
            minWidth = this._explicitMinWidth;
         }
         else if(minWidth > this._explicitMaxWidth)
         {
            minWidth = this._explicitMaxWidth;
         }
         if(this._explicitMinHeight === this._explicitMinHeight)
         {
            minHeight = this._explicitMinHeight;
         }
         else if(minHeight > this._explicitMaxHeight)
         {
            minHeight = this._explicitMaxHeight;
         }
         if(this._explicitWidth === this._explicitWidth)
         {
            width = this._explicitWidth;
         }
         else if(width < minWidth)
         {
            width = minWidth;
         }
         else if(width > this._explicitMaxWidth)
         {
            width = this._explicitMaxWidth;
         }
         if(this._explicitHeight === this._explicitHeight)
         {
            height = this._explicitHeight;
         }
         else if(height < minHeight)
         {
            height = minHeight;
         }
         else if(height > this._explicitMaxHeight)
         {
            height = this._explicitMaxHeight;
         }
         if(width !== width)
         {
            throw new ArgumentError("A component\'s width cannot be NaN.");
         }
         if(height !== height)
         {
            throw new ArgumentError("A component\'s height cannot be NaN.");
         }
         var scaleX:Number = this.scaleX;
         if(scaleX < 0)
         {
            scaleX = -scaleX;
         }
         var scaleY:Number = this.scaleY;
         if(scaleY < 0)
         {
            scaleY = -scaleY;
         }
         var resized:Boolean = false;
         if(this.actualWidth != width)
         {
            this.actualWidth = width;
            this.refreshHitAreaX();
            resized = true;
         }
         if(this.actualHeight != height)
         {
            this.actualHeight = height;
            this.refreshHitAreaY();
            resized = true;
         }
         if(this.actualMinWidth != minWidth)
         {
            this.actualMinWidth = minWidth;
            resized = true;
         }
         if(this.actualMinHeight != minHeight)
         {
            this.actualMinHeight = minHeight;
            resized = true;
         }
         width = this.scaledActualWidth;
         height = this.scaledActualHeight;
         this.scaledActualWidth = this.actualWidth * scaleX;
         this.scaledActualHeight = this.actualHeight * scaleY;
         this.scaledActualMinWidth = this.actualMinWidth * scaleX;
         this.scaledActualMinHeight = this.actualMinHeight * scaleY;
         if(width != this.scaledActualWidth || height != this.scaledActualHeight)
         {
            resized = true;
            this.dispatchEventWith("resize");
         }
         return resized;
      }
      
      protected function initialize() : void
      {
      }
      
      protected function draw() : void
      {
      }
      
      protected function setInvalidationFlag(flag:String) : void
      {
         if(this._invalidationFlags.hasOwnProperty(flag))
         {
            return;
         }
         this._invalidationFlags[flag] = true;
      }
      
      protected function clearInvalidationFlag(flag:String) : void
      {
         delete this._invalidationFlags[flag];
      }
      
      protected function processStyleRestriction(key:Object) : Boolean
      {
         var ignore:Boolean = this._ignoreNextStyleRestriction;
         this._ignoreNextStyleRestriction = false;
         if(this._applyingStyles)
         {
            return this._restrictedStyles !== null && key in this._restrictedStyles;
         }
         if(ignore)
         {
            return false;
         }
         if(this._restrictedStyles === null)
         {
            this._restrictedStyles = new Dictionary();
         }
         this._restrictedStyles[key] = true;
         return false;
      }
      
      protected function ignoreNextStyleRestriction() : void
      {
         this._ignoreNextStyleRestriction = true;
      }
      
      protected function refreshFocusIndicator() : void
      {
         if(this._focusIndicatorSkin)
         {
            if(this._hasFocus && this._showFocus)
            {
               if(this._focusIndicatorSkin.parent != this)
               {
                  this.addChild(this._focusIndicatorSkin);
               }
               else
               {
                  this.setChildIndex(this._focusIndicatorSkin,this.numChildren - 1);
               }
            }
            else if(this._focusIndicatorSkin.parent)
            {
               this._focusIndicatorSkin.removeFromParent(false);
            }
            this._focusIndicatorSkin.x = this._focusPaddingLeft;
            this._focusIndicatorSkin.y = this._focusPaddingTop;
            this._focusIndicatorSkin.width = this.actualWidth - this._focusPaddingLeft - this._focusPaddingRight;
            this._focusIndicatorSkin.height = this.actualHeight - this._focusPaddingTop - this._focusPaddingBottom;
         }
      }
      
      protected function refreshHitAreaX() : void
      {
         if(this.actualWidth < this._minTouchWidth)
         {
            this._hitArea.width = this._minTouchWidth;
         }
         else
         {
            this._hitArea.width = this.actualWidth;
         }
         var hitAreaX:Number = (this.actualWidth - this._hitArea.width) / 2;
         if(hitAreaX !== hitAreaX)
         {
            this._hitArea.x = 0;
         }
         else
         {
            this._hitArea.x = hitAreaX;
         }
      }
      
      protected function refreshHitAreaY() : void
      {
         if(this.actualHeight < this._minTouchHeight)
         {
            this._hitArea.height = this._minTouchHeight;
         }
         else
         {
            this._hitArea.height = this.actualHeight;
         }
         var hitAreaY:Number = (this.actualHeight - this._hitArea.height) / 2;
         if(hitAreaY !== hitAreaY)
         {
            this._hitArea.y = 0;
         }
         else
         {
            this._hitArea.y = hitAreaY;
         }
      }
      
      protected function focusInHandler(event:Event) : void
      {
         this._hasFocus = true;
         this.invalidate("focus");
         if(this._focusOutEffectContext !== null)
         {
            this._focusOutEffectContext.interrupt();
            this._focusOutEffectContext = null;
         }
         if(this._suspendEffectsCount == 0 && this._focusInEffect !== null)
         {
            this._focusInEffectContext = IEffectContext(this._focusInEffect(this));
            this._focusInEffectContext.addEventListener("complete",focusInEffectContext_completeHandler);
            this._focusInEffectContext.play();
         }
      }
      
      protected function focusOutHandler(event:Event) : void
      {
         this._hasFocus = false;
         this._showFocus = false;
         this.invalidate("focus");
         if(this._focusInEffectContext !== null)
         {
            this._focusInEffectContext.interrupt();
            this._focusInEffectContext = null;
         }
         if(this._suspendEffectsCount == 0 && this._focusOutEffect !== null)
         {
            this._focusOutEffectContext = IEffectContext(this._focusOutEffect(this));
            this._focusOutEffectContext.addEventListener("complete",focusOutEffectContext_completeHandler);
            this._focusOutEffectContext.play();
         }
      }
      
      protected function feathersControl_addedToStageHandler(event:Event) : void
      {
         if(!this._isInitialized)
         {
            this.initializeNow();
         }
         this._depth = getDisplayObjectDepthFromStage(this);
         this._validationQueue = ValidationQueue.forStarling(this.stage.starling);
         if(this.isInvalid())
         {
            this._invalidateCount = 0;
            this._validationQueue.addControl(this);
         }
         if(this._removedEffectContext !== null)
         {
            this._removedEffectContext.interrupt();
         }
         if(this.isCreated && this._suspendEffectsCount == 0 && this._addedEffect !== null)
         {
            this._addedEffectContext = IEffectContext(this._addedEffect(this));
            this._addedEffectContext.addEventListener("complete",addedEffectContext_completeHandler);
            this._addedEffectContext.play();
         }
      }
      
      protected function feathersControl_removedFromStageHandler(event:Event) : void
      {
         if(this._addedEffectContext !== null)
         {
            this._addedEffectContext.interrupt();
         }
         this._depth = -1;
         this._validationQueue = null;
      }
      
      protected function addedEffectContext_completeHandler(event:Event) : void
      {
         this._addedEffectContext = null;
      }
      
      protected function removedEffectContext_completeHandler(event:Event, stopped:Boolean) : void
      {
         this._removedEffectContext = null;
         if(!stopped)
         {
            this.removeFromParent(this._disposeAfterRemovedEffect);
         }
      }
      
      protected function showEffectContext_completeHandler(event:Event) : void
      {
         this._showEffectContext.removeEventListener("complete",showEffectContext_completeHandler);
         this._showEffectContext = null;
      }
      
      protected function hideEffectContext_completeHandler(event:Event, stopped:Boolean) : void
      {
         this._hideEffectContext.removeEventListener("complete",hideEffectContext_completeHandler);
         this._hideEffectContext = null;
         if(!stopped)
         {
            this.suspendEffects();
            this.visible = false;
            this.resumeEffects();
         }
      }
      
      private function focusInEffectContext_completeHandler(event:Event) : void
      {
         this._focusInEffectContext.removeEventListener("complete",focusInEffectContext_completeHandler);
         this._focusInEffectContext = null;
      }
      
      private function focusOutEffectContext_completeHandler(event:Event) : void
      {
         this._focusOutEffectContext.removeEventListener("complete",focusOutEffectContext_completeHandler);
         this._focusOutEffectContext = null;
      }
      
      protected function moveEffectContext_completeHandler(event:Event) : void
      {
         this._moveEffectContext.removeEventListener("complete",moveEffectContext_completeHandler);
         this._moveEffectContext = null;
      }
      
      protected function resizeEffectContext_completeHandler(event:Event) : void
      {
         this._resizeEffectContext.removeEventListener("complete",resizeEffectContext_completeHandler);
         this._resizeEffectContext = null;
      }
      
      protected function layoutData_changeHandler(event:Event) : void
      {
         this.dispatchEventWith("layoutDataChange");
      }
      
      protected function styleNameList_changeHandler(event:Event) : void
      {
         if(this._styleProvider === null)
         {
            return;
         }
         if(this._applyingStyles)
         {
            throw new IllegalOperationError("Cannot change styleNameList while the style provider is applying styles.");
         }
         this._applyingStyles = true;
         this._styleProvider.applyStyles(this);
         this._applyingStyles = false;
      }
      
      protected function styleProvider_changeHandler(event:Event) : void
      {
         if(!this._isInitialized)
         {
            return;
         }
         if(this._applyingStyles)
         {
            throw new IllegalOperationError("Cannot change style provider while it is applying styles.");
         }
         this._applyingStyles = true;
         this._styleProvider.applyStyles(this);
         this._applyingStyles = false;
      }
   }
}

