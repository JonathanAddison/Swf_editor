package feathers.controls
{
   import feathers.core.FeathersControl;
   import feathers.core.IFeathersControl;
   import feathers.core.IFocusDisplayObject;
   import feathers.core.IMeasureDisplayObject;
   import feathers.core.IStateObserver;
   import feathers.core.ITextBaselineControl;
   import feathers.core.ITextRenderer;
   import feathers.core.IValidating;
   import feathers.core.PropertyProxy;
   import feathers.skins.IStyleProvider;
   import feathers.text.FontStylesSet;
   import feathers.utils.keyboard.KeyToState;
   import feathers.utils.keyboard.KeyToTrigger;
   import feathers.utils.skins.resetFluidChildDimensionsForMeasurement;
   import feathers.utils.touch.LongPress;
   import flash.geom.Matrix;
   import flash.geom.Point;
   import starling.display.DisplayObject;
   import starling.events.Event;
   import starling.rendering.Painter;
   import starling.text.TextFormat;
   import starling.utils.Pool;
   
   public class Button extends BasicButton implements IFocusDisplayObject, ITextBaselineControl
   {
      
      public static const DEFAULT_CHILD_STYLE_NAME_LABEL:String = "feathers-button-label";
      
      public static const ALTERNATE_STYLE_NAME_CALL_TO_ACTION_BUTTON:String = "feathers-call-to-action-button";
      
      public static const ALTERNATE_STYLE_NAME_QUIET_BUTTON:String = "feathers-quiet-button";
      
      public static const ALTERNATE_STYLE_NAME_DANGER_BUTTON:String = "feathers-danger-button";
      
      public static const ALTERNATE_STYLE_NAME_BACK_BUTTON:String = "feathers-back-button";
      
      public static const ALTERNATE_STYLE_NAME_FORWARD_BUTTON:String = "feathers-forward-button";
      
      public static const STATE_UP:String = "up";
      
      public static const STATE_DOWN:String = "down";
      
      public static const STATE_HOVER:String = "hover";
      
      public static const STATE_DISABLED:String = "disabled";
      
      public static const ICON_POSITION_TOP:String = "top";
      
      public static const ICON_POSITION_RIGHT:String = "right";
      
      public static const ICON_POSITION_BOTTOM:String = "bottom";
      
      public static const ICON_POSITION_LEFT:String = "left";
      
      public static const ICON_POSITION_MANUAL:String = "manual";
      
      public static const ICON_POSITION_LEFT_BASELINE:String = "leftBaseline";
      
      public static const ICON_POSITION_RIGHT_BASELINE:String = "rightBaseline";
      
      public static const HORIZONTAL_ALIGN_LEFT:String = "left";
      
      public static const HORIZONTAL_ALIGN_CENTER:String = "center";
      
      public static const HORIZONTAL_ALIGN_RIGHT:String = "right";
      
      public static const VERTICAL_ALIGN_TOP:String = "top";
      
      public static const VERTICAL_ALIGN_MIDDLE:String = "middle";
      
      public static const VERTICAL_ALIGN_BOTTOM:String = "bottom";
      
      public static var globalStyleProvider:IStyleProvider;
      
      private static const HELPER_POINT:Point = new Point();
      
      protected var labelStyleName:String = "feathers-button-label";
      
      protected var labelTextRenderer:ITextRenderer;
      
      protected var _explicitLabelWidth:Number;
      
      protected var _explicitLabelHeight:Number;
      
      protected var _explicitLabelMinWidth:Number;
      
      protected var _explicitLabelMinHeight:Number;
      
      protected var _explicitLabelMaxWidth:Number;
      
      protected var _explicitLabelMaxHeight:Number;
      
      protected var currentIcon:DisplayObject;
      
      protected var keyToTrigger:KeyToTrigger;
      
      protected var keyToState:KeyToState;
      
      protected var longPress:LongPress;
      
      protected var dpadEnterKeyToTrigger:KeyToTrigger;
      
      protected var dpadEnterKeyToState:KeyToState;
      
      protected var _label:String = null;
      
      protected var _hasLabelTextRenderer:Boolean = true;
      
      protected var _iconPosition:String = "left";
      
      protected var _gap:Number = 0;
      
      protected var _minGap:Number = 0;
      
      protected var _horizontalAlign:String = "center";
      
      protected var _verticalAlign:String = "middle";
      
      protected var _paddingTop:Number = 0;
      
      protected var _paddingRight:Number = 0;
      
      protected var _paddingBottom:Number = 0;
      
      protected var _paddingLeft:Number = 0;
      
      protected var _labelOffsetX:Number = 0;
      
      protected var _labelOffsetY:Number = 0;
      
      protected var _iconOffsetX:Number = 0;
      
      protected var _iconOffsetY:Number = 0;
      
      protected var _stateToIconFunction:Function;
      
      protected var _stateToLabelPropertiesFunction:Function;
      
      protected var _stateToSkinFunction:Function;
      
      protected var _fontStylesSet:FontStylesSet;
      
      private var _wordWrap:Boolean = false;
      
      protected var _labelFactory:Function;
      
      protected var _customLabelStyleName:String;
      
      protected var _defaultLabelProperties:PropertyProxy;
      
      protected var _stateToLabelProperties:Object = {};
      
      protected var _defaultIcon:DisplayObject;
      
      protected var _stateToIcon:Object = {};
      
      protected var _longPressDuration:Number = 0.5;
      
      protected var _isLongPressEnabled:Boolean = false;
      
      protected var _stateToScale:Object = {};
      
      protected var _ignoreIconResizes:Boolean = false;
      
      public function Button()
      {
         super();
         if(this._fontStylesSet === null)
         {
            this._fontStylesSet = new FontStylesSet();
            this._fontStylesSet.addEventListener("change",fontStyles_changeHandler);
         }
      }
      
      override protected function get defaultStyleProvider() : IStyleProvider
      {
         return Button.globalStyleProvider;
      }
      
      public function get label() : String
      {
         return this._label;
      }
      
      public function set label(value:String) : void
      {
         if(this._label == value)
         {
            return;
         }
         this._label = value;
         this.invalidate("data");
      }
      
      public function get hasLabelTextRenderer() : Boolean
      {
         return this._hasLabelTextRenderer;
      }
      
      public function set hasLabelTextRenderer(value:Boolean) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._hasLabelTextRenderer === value)
         {
            return;
         }
         this._hasLabelTextRenderer = value;
         this.invalidate("textRenderer");
      }
      
      public function get iconPosition() : String
      {
         return this._iconPosition;
      }
      
      public function set iconPosition(value:String) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._iconPosition === value)
         {
            return;
         }
         this._iconPosition = value;
         this.invalidate("styles");
      }
      
      public function get gap() : Number
      {
         return this._gap;
      }
      
      public function set gap(value:Number) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._gap == value)
         {
            return;
         }
         this._gap = value;
         this.invalidate("styles");
      }
      
      public function get minGap() : Number
      {
         return this._minGap;
      }
      
      public function set minGap(value:Number) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._minGap == value)
         {
            return;
         }
         this._minGap = value;
         this.invalidate("styles");
      }
      
      public function get horizontalAlign() : String
      {
         return this._horizontalAlign;
      }
      
      public function set horizontalAlign(value:String) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._horizontalAlign === value)
         {
            return;
         }
         this._horizontalAlign = value;
         this.invalidate("styles");
      }
      
      public function get verticalAlign() : String
      {
         return _verticalAlign;
      }
      
      public function set verticalAlign(value:String) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._verticalAlign === value)
         {
            return;
         }
         this._verticalAlign = value;
         this.invalidate("styles");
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
      
      public function get labelOffsetX() : Number
      {
         return this._labelOffsetX;
      }
      
      public function set labelOffsetX(value:Number) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._labelOffsetX == value)
         {
            return;
         }
         this._labelOffsetX = value;
         this.invalidate("styles");
      }
      
      public function get labelOffsetY() : Number
      {
         return this._labelOffsetY;
      }
      
      public function set labelOffsetY(value:Number) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._labelOffsetY == value)
         {
            return;
         }
         this._labelOffsetY = value;
         this.invalidate("styles");
      }
      
      public function get iconOffsetX() : Number
      {
         return this._iconOffsetX;
      }
      
      public function set iconOffsetX(value:Number) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._iconOffsetX == value)
         {
            return;
         }
         this._iconOffsetX = value;
         this.invalidate("styles");
      }
      
      public function get iconOffsetY() : Number
      {
         return this._iconOffsetY;
      }
      
      public function set iconOffsetY(value:Number) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._iconOffsetY == value)
         {
            return;
         }
         this._iconOffsetY = value;
         this.invalidate("styles");
      }
      
      public function get stateToIconFunction() : Function
      {
         return this._stateToIconFunction;
      }
      
      public function set stateToIconFunction(value:Function) : void
      {
         if(this._stateToIconFunction == value)
         {
            return;
         }
         this._stateToIconFunction = value;
         this.invalidate("styles");
      }
      
      public function get stateToLabelPropertiesFunction() : Function
      {
         return this._stateToLabelPropertiesFunction;
      }
      
      public function set stateToLabelPropertiesFunction(value:Function) : void
      {
         if(this._stateToLabelPropertiesFunction == value)
         {
            return;
         }
         this._stateToLabelPropertiesFunction = value;
         this.invalidate("styles");
      }
      
      public function get stateToSkinFunction() : Function
      {
         return this._stateToSkinFunction;
      }
      
      public function set stateToSkinFunction(value:Function) : void
      {
         if(this._stateToSkinFunction == value)
         {
            return;
         }
         this._stateToSkinFunction = value;
         this.invalidate("styles");
      }
      
      public function get fontStyles() : TextFormat
      {
         return this._fontStylesSet.format;
      }
      
      public function set fontStyles(value:TextFormat) : void
      {
         var savedCallee:Function;
         var changeHandler:* = function(event:Event):void
         {
            processStyleRestriction(savedCallee);
         };
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         savedCallee = arguments.callee;
         if(value !== null)
         {
            value.removeEventListener("change",changeHandler);
         }
         this._fontStylesSet.format = value;
         if(value !== null)
         {
            value.addEventListener("change",changeHandler);
         }
      }
      
      public function get disabledFontStyles() : TextFormat
      {
         return this._fontStylesSet.disabledFormat;
      }
      
      public function set disabledFontStyles(value:TextFormat) : void
      {
         var savedCallee:Function;
         var changeHandler:* = function(event:Event):void
         {
            processStyleRestriction(savedCallee);
         };
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         savedCallee = arguments.callee;
         if(value !== null)
         {
            value.removeEventListener("change",changeHandler);
         }
         this._fontStylesSet.disabledFormat = value;
         if(value !== null)
         {
            value.addEventListener("change",changeHandler);
         }
      }
      
      public function get wordWrap() : Boolean
      {
         return this._wordWrap;
      }
      
      public function set wordWrap(value:Boolean) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         this._wordWrap = value;
         this.invalidate("styles");
      }
      
      public function get labelFactory() : Function
      {
         return this._labelFactory;
      }
      
      public function set labelFactory(value:Function) : void
      {
         if(this._labelFactory == value)
         {
            return;
         }
         this._labelFactory = value;
         this.invalidate("textRenderer");
      }
      
      public function get customLabelStyleName() : String
      {
         return this._customLabelStyleName;
      }
      
      public function set customLabelStyleName(value:String) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._customLabelStyleName === value)
         {
            return;
         }
         this._customLabelStyleName = value;
         this.invalidate("textRenderer");
      }
      
      public function get defaultLabelProperties() : Object
      {
         if(this._defaultLabelProperties === null)
         {
            this._defaultLabelProperties = new PropertyProxy(childProperties_onChange);
         }
         return this._defaultLabelProperties;
      }
      
      public function set defaultLabelProperties(value:Object) : void
      {
         if(!(value is PropertyProxy))
         {
            value = PropertyProxy.fromObject(value);
         }
         if(this._defaultLabelProperties !== null)
         {
            this._defaultLabelProperties.removeOnChangeCallback(childProperties_onChange);
         }
         this._defaultLabelProperties = PropertyProxy(value);
         if(this._defaultLabelProperties !== null)
         {
            this._defaultLabelProperties.addOnChangeCallback(childProperties_onChange);
         }
         this.invalidate("styles");
      }
      
      public function get upLabelProperties() : Object
      {
         var value:PropertyProxy = PropertyProxy(this._stateToLabelProperties["up"]);
         if(!value)
         {
            value = new PropertyProxy(childProperties_onChange);
            this._stateToLabelProperties["up"] = value;
         }
         return value;
      }
      
      public function set upLabelProperties(value:Object) : void
      {
         if(!(value is PropertyProxy))
         {
            value = PropertyProxy.fromObject(value);
         }
         var oldValue:PropertyProxy = PropertyProxy(this._stateToLabelProperties["up"]);
         if(oldValue)
         {
            oldValue.removeOnChangeCallback(childProperties_onChange);
         }
         this._stateToLabelProperties["up"] = value;
         if(value)
         {
            PropertyProxy(value).addOnChangeCallback(childProperties_onChange);
         }
         this.invalidate("styles");
      }
      
      public function get downLabelProperties() : Object
      {
         var value:PropertyProxy = PropertyProxy(this._stateToLabelProperties["down"]);
         if(!value)
         {
            value = new PropertyProxy(childProperties_onChange);
            this._stateToLabelProperties["down"] = value;
         }
         return value;
      }
      
      public function set downLabelProperties(value:Object) : void
      {
         if(!(value is PropertyProxy))
         {
            value = PropertyProxy.fromObject(value);
         }
         var oldValue:PropertyProxy = PropertyProxy(this._stateToLabelProperties["down"]);
         if(oldValue)
         {
            oldValue.removeOnChangeCallback(childProperties_onChange);
         }
         this._stateToLabelProperties["down"] = value;
         if(value)
         {
            PropertyProxy(value).addOnChangeCallback(childProperties_onChange);
         }
         this.invalidate("styles");
      }
      
      public function get hoverLabelProperties() : Object
      {
         var value:PropertyProxy = PropertyProxy(this._stateToLabelProperties["hover"]);
         if(!value)
         {
            value = new PropertyProxy(childProperties_onChange);
            this._stateToLabelProperties["hover"] = value;
         }
         return value;
      }
      
      public function set hoverLabelProperties(value:Object) : void
      {
         if(!(value is PropertyProxy))
         {
            value = PropertyProxy.fromObject(value);
         }
         var oldValue:PropertyProxy = PropertyProxy(this._stateToLabelProperties["hover"]);
         if(oldValue)
         {
            oldValue.removeOnChangeCallback(childProperties_onChange);
         }
         this._stateToLabelProperties["hover"] = value;
         if(value)
         {
            PropertyProxy(value).addOnChangeCallback(childProperties_onChange);
         }
         this.invalidate("styles");
      }
      
      public function get disabledLabelProperties() : Object
      {
         var value:PropertyProxy = PropertyProxy(this._stateToLabelProperties["disabled"]);
         if(!value)
         {
            value = new PropertyProxy(childProperties_onChange);
            this._stateToLabelProperties["disabled"] = value;
         }
         return value;
      }
      
      public function set disabledLabelProperties(value:Object) : void
      {
         if(!(value is PropertyProxy))
         {
            value = PropertyProxy.fromObject(value);
         }
         var oldValue:PropertyProxy = PropertyProxy(this._stateToLabelProperties["disabled"]);
         if(oldValue)
         {
            oldValue.removeOnChangeCallback(childProperties_onChange);
         }
         this._stateToLabelProperties["disabled"] = value;
         if(value)
         {
            PropertyProxy(value).addOnChangeCallback(childProperties_onChange);
         }
         this.invalidate("styles");
      }
      
      public function get defaultIcon() : DisplayObject
      {
         return this._defaultIcon;
      }
      
      public function set defaultIcon(value:DisplayObject) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            if(value !== null)
            {
               value.dispose();
            }
            return;
         }
         if(this._defaultIcon === value)
         {
            return;
         }
         if(this._defaultIcon !== null && this.currentIcon === this._defaultIcon)
         {
            this.removeCurrentIcon(this._defaultIcon);
            this.currentIcon = null;
         }
         this._defaultIcon = value;
         this.invalidate("styles");
      }
      
      public function get upIcon() : DisplayObject
      {
         return this.getIconForState("up");
      }
      
      public function set upIcon(value:DisplayObject) : void
      {
         this.setIconForState("up",value);
      }
      
      public function get downIcon() : DisplayObject
      {
         return this.getIconForState("down");
      }
      
      public function set downIcon(value:DisplayObject) : void
      {
         this.setIconForState("down",value);
      }
      
      public function get hoverIcon() : DisplayObject
      {
         return this.getIconForState("hover");
      }
      
      public function set hoverIcon(value:DisplayObject) : void
      {
         this.setIconForState("hover",value);
      }
      
      public function get disabledIcon() : DisplayObject
      {
         return this.getIconForState("disabled");
      }
      
      public function set disabledIcon(value:DisplayObject) : void
      {
         this.setIconForState("disabled",value);
      }
      
      public function get longPressDuration() : Number
      {
         return this._longPressDuration;
      }
      
      public function set longPressDuration(value:Number) : void
      {
         if(this._longPressDuration == value)
         {
            return;
         }
         this._longPressDuration = value;
         this.invalidate("styles");
      }
      
      public function get isLongPressEnabled() : Boolean
      {
         return this._isLongPressEnabled;
      }
      
      public function set isLongPressEnabled(value:Boolean) : void
      {
         if(this._isLongPressEnabled === value)
         {
            return;
         }
         this._isLongPressEnabled = value;
         this.invalidate("styles");
      }
      
      public function get scaleWhenDown() : Number
      {
         return this.getScaleForState("down");
      }
      
      public function set scaleWhenDown(value:Number) : void
      {
         this.setScaleForState("down",value);
      }
      
      public function get scaleWhenHovering() : Number
      {
         return this.getScaleForState("hover");
      }
      
      public function set scaleWhenHovering(value:Number) : void
      {
         this.setScaleForState("hover",value);
      }
      
      public function get baseline() : Number
      {
         if(!this.labelTextRenderer)
         {
            return this.scaledActualHeight;
         }
         return this.scaleY * (this.labelTextRenderer.y + this.labelTextRenderer.baseline);
      }
      
      public function get numLines() : int
      {
         if(this.labelTextRenderer === null)
         {
            return 0;
         }
         return this.labelTextRenderer.numLines;
      }
      
      override public function render(painter:Painter) : void
      {
         var matrix:Matrix = null;
         var scale:Number = this.getCurrentScale();
         if(scale != 1)
         {
            matrix = Pool.getMatrix();
            matrix.scale(scale,scale);
            matrix.translate(Math.round((1 - scale) / 2 * this.actualWidth),Math.round((1 - scale) / 2 * this.actualHeight));
            painter.state.transformModelviewMatrix(matrix);
            Pool.putMatrix(matrix);
         }
         super.render(painter);
      }
      
      override public function dispose() : void
      {
         var icon:DisplayObject = null;
         if(this._defaultIcon !== null && this._defaultIcon.parent !== this)
         {
            this._defaultIcon.dispose();
         }
         for(var state:String in this._stateToIcon)
         {
            icon = this._stateToIcon[state] as DisplayObject;
            if(icon !== null && icon.parent !== this)
            {
               icon.dispose();
            }
         }
         if(this.keyToState !== null)
         {
            this.keyToState.target = null;
         }
         if(this.keyToTrigger !== null)
         {
            this.keyToTrigger.target = null;
         }
         if(this.dpadEnterKeyToState !== null)
         {
            this.dpadEnterKeyToState.target = null;
         }
         if(this.dpadEnterKeyToTrigger !== null)
         {
            this.dpadEnterKeyToTrigger.target = null;
         }
         if(this._fontStylesSet !== null)
         {
            this._fontStylesSet.dispose();
            this._fontStylesSet = null;
         }
         super.dispose();
      }
      
      public function getFontStylesForState(state:String) : TextFormat
      {
         if(this._fontStylesSet === null)
         {
            return null;
         }
         return this._fontStylesSet.getFormatForState(state);
      }
      
      public function setFontStylesForState(state:String, format:TextFormat) : void
      {
         var changeHandler:* = function(event:Event):void
         {
            processStyleRestriction(key);
         };
         var key:String = "setFontStylesForState--" + state;
         if(this.processStyleRestriction(key))
         {
            return;
         }
         if(format !== null)
         {
            format.removeEventListener("change",changeHandler);
         }
         this._fontStylesSet.setFormatForState(state,format);
         if(format !== null)
         {
            format.addEventListener("change",changeHandler);
         }
      }
      
      public function getIconForState(state:String) : DisplayObject
      {
         return this._stateToIcon[state] as DisplayObject;
      }
      
      public function setIconForState(state:String, icon:DisplayObject) : void
      {
         var key:String = "setIconForState--" + state;
         if(this.processStyleRestriction(key))
         {
            if(icon !== null)
            {
               icon.dispose();
            }
            return;
         }
         var oldIcon:DisplayObject = this._stateToIcon[state] as DisplayObject;
         if(oldIcon !== null && this.currentIcon === oldIcon)
         {
            this.removeCurrentIcon(oldIcon);
            this.currentIcon = null;
         }
         if(icon !== null)
         {
            this._stateToIcon[state] = icon;
         }
         else
         {
            delete this._stateToIcon[state];
         }
         this.invalidate("styles");
      }
      
      public function getScaleForState(state:String) : Number
      {
         if(state in this._stateToScale)
         {
            return this._stateToScale[state] as Number;
         }
         return NaN;
      }
      
      public function setScaleForState(state:String, scale:Number) : void
      {
         var key:String = "setScaleForState--" + state;
         if(this.processStyleRestriction(key))
         {
            return;
         }
         if(scale === scale)
         {
            this._stateToScale[state] = scale;
         }
         else
         {
            delete this._stateToScale[state];
         }
      }
      
      override protected function initialize() : void
      {
         super.initialize();
         if(this.keyToState === null)
         {
            this.keyToState = new KeyToState(this,this.changeState);
         }
         if(this.keyToTrigger === null)
         {
            this.keyToTrigger = new KeyToTrigger(this);
         }
         if(this.longPress === null)
         {
            this.longPress = new LongPress(this);
         }
         if(this.dpadEnterKeyToState === null)
         {
            this.dpadEnterKeyToState = new KeyToState(this,this.changeState);
            this.dpadEnterKeyToState.keyCode = 13;
            this.dpadEnterKeyToState.keyLocation = 4;
         }
         if(this.dpadEnterKeyToTrigger === null)
         {
            this.dpadEnterKeyToTrigger = new KeyToTrigger(this,13);
            this.dpadEnterKeyToTrigger.keyLocation = 4;
         }
         this.longPress.tapToTrigger = this.tapToTrigger;
      }
      
      override protected function draw() : void
      {
         var dataInvalid:Boolean = this.isInvalid("data");
         var stylesInvalid:Boolean = this.isInvalid("styles");
         var sizeInvalid:Boolean = this.isInvalid("size");
         var stateInvalid:Boolean = this.isInvalid("state");
         var textRendererInvalid:Boolean = this.isInvalid("textRenderer");
         var focusInvalid:Boolean = this.isInvalid("focus");
         if(textRendererInvalid)
         {
            this.createLabel();
         }
         if(textRendererInvalid || stateInvalid || dataInvalid)
         {
            this.refreshLabel();
         }
         if(stylesInvalid || stateInvalid)
         {
            this.refreshLongPressEvents();
            this.refreshIcon();
         }
         if(textRendererInvalid || stylesInvalid || stateInvalid)
         {
            this.refreshLabelStyles();
         }
         super.draw();
         if(textRendererInvalid || stylesInvalid || stateInvalid || dataInvalid || sizeInvalid)
         {
            this.layoutContent();
         }
         if(sizeInvalid || focusInvalid)
         {
            this.refreshFocusIndicator();
         }
      }
      
      override protected function autoSizeIfNeeded() : Boolean
      {
         var iconMinWidth:Number = NaN;
         var iconMinHeight:Number = NaN;
         var needsWidth:Boolean = this._explicitWidth !== this._explicitWidth;
         var needsHeight:Boolean = this._explicitHeight !== this._explicitHeight;
         var needsMinWidth:Boolean = this._explicitMinWidth !== this._explicitMinWidth;
         var needsMinHeight:Boolean = this._explicitMinHeight !== this._explicitMinHeight;
         if(!needsWidth && !needsHeight && !needsMinWidth && !needsMinHeight)
         {
            return false;
         }
         var labelRenderer:ITextRenderer = null;
         if(this._label !== null && this.labelTextRenderer)
         {
            labelRenderer = this.labelTextRenderer;
            this.refreshLabelTextRendererDimensions(true);
            this.labelTextRenderer.measureText(HELPER_POINT);
         }
         var adjustedGap:Number = this._gap;
         if(adjustedGap == Infinity)
         {
            adjustedGap = this._minGap;
         }
         resetFluidChildDimensionsForMeasurement(this.currentSkin,this._explicitWidth,this._explicitHeight,this._explicitMinWidth,this._explicitMinHeight,this._explicitMaxWidth,this._explicitMaxHeight,this._explicitSkinWidth,this._explicitSkinHeight,this._explicitSkinMinWidth,this._explicitSkinMinHeight,this._explicitSkinMaxWidth,this._explicitSkinMaxHeight);
         var measureSkin:IMeasureDisplayObject = this.currentSkin as IMeasureDisplayObject;
         if(this.currentIcon is IValidating)
         {
            IValidating(this.currentIcon).validate();
         }
         if(this.currentSkin is IValidating)
         {
            IValidating(this.currentSkin).validate();
         }
         var newMinWidth:Number = this._explicitMinWidth;
         if(needsMinWidth)
         {
            if(labelRenderer !== null)
            {
               newMinWidth = HELPER_POINT.x;
            }
            else
            {
               newMinWidth = 0;
            }
            if(this.currentIcon !== null)
            {
               if(labelRenderer !== null)
               {
                  if(this._iconPosition !== "top" && this._iconPosition !== "bottom" && this._iconPosition !== "manual")
                  {
                     newMinWidth += adjustedGap;
                     if(this.currentIcon is IFeathersControl)
                     {
                        newMinWidth += IFeathersControl(this.currentIcon).minWidth;
                     }
                     else
                     {
                        newMinWidth += this.currentIcon.width;
                     }
                  }
                  else if(this.currentIcon is IFeathersControl)
                  {
                     iconMinWidth = Number(IFeathersControl(this.currentIcon).minWidth);
                     if(iconMinWidth > newMinWidth)
                     {
                        newMinWidth = iconMinWidth;
                     }
                  }
                  else if(this.currentIcon.width > newMinWidth)
                  {
                     newMinWidth = this.currentIcon.width;
                  }
               }
               else if(this.currentIcon is IFeathersControl)
               {
                  newMinWidth = Number(IFeathersControl(this.currentIcon).minWidth);
               }
               else
               {
                  newMinWidth = this.currentIcon.width;
               }
            }
            newMinWidth += this._paddingLeft + this._paddingRight;
            if(this.currentSkin !== null)
            {
               if(measureSkin !== null)
               {
                  if(measureSkin.minWidth > newMinWidth)
                  {
                     newMinWidth = measureSkin.minWidth;
                  }
               }
               else if(this._explicitSkinMinWidth > newMinWidth)
               {
                  newMinWidth = this._explicitSkinMinWidth;
               }
            }
         }
         var newMinHeight:Number = this._explicitMinHeight;
         if(needsMinHeight)
         {
            if(labelRenderer !== null)
            {
               newMinHeight = HELPER_POINT.y;
            }
            else
            {
               newMinHeight = 0;
            }
            if(this.currentIcon !== null)
            {
               if(labelRenderer !== null)
               {
                  if(this._iconPosition === "top" || this._iconPosition === "bottom")
                  {
                     newMinHeight += adjustedGap;
                     if(this.currentIcon is IFeathersControl)
                     {
                        newMinHeight += IFeathersControl(this.currentIcon).minHeight;
                     }
                     else
                     {
                        newMinHeight += this.currentIcon.height;
                     }
                  }
                  else if(this.currentIcon is IFeathersControl)
                  {
                     iconMinHeight = Number(IFeathersControl(this.currentIcon).minHeight);
                     if(iconMinHeight > newMinHeight)
                     {
                        newMinHeight = iconMinHeight;
                     }
                  }
                  else if(this.currentIcon.height > newMinHeight)
                  {
                     newMinHeight = this.currentIcon.height;
                  }
               }
               else if(this.currentIcon is IFeathersControl)
               {
                  newMinHeight = Number(IFeathersControl(this.currentIcon).minHeight);
               }
               else
               {
                  newMinHeight = this.currentIcon.height;
               }
            }
            newMinHeight += this._paddingTop + this._paddingBottom;
            if(this.currentSkin !== null)
            {
               if(measureSkin !== null)
               {
                  if(measureSkin.minHeight > newMinHeight)
                  {
                     newMinHeight = measureSkin.minHeight;
                  }
               }
               else if(this._explicitSkinMinHeight > newMinHeight)
               {
                  newMinHeight = this._explicitSkinMinHeight;
               }
            }
         }
         var newWidth:Number = this._explicitWidth;
         if(needsWidth)
         {
            if(labelRenderer !== null)
            {
               newWidth = HELPER_POINT.x;
            }
            else
            {
               newWidth = 0;
            }
            if(this.currentIcon !== null)
            {
               if(labelRenderer !== null)
               {
                  if(this._iconPosition !== "top" && this._iconPosition !== "bottom" && this._iconPosition !== "manual")
                  {
                     newWidth += adjustedGap + this.currentIcon.width;
                  }
                  else if(this.currentIcon.width > newWidth)
                  {
                     newWidth = this.currentIcon.width;
                  }
               }
               else
               {
                  newWidth = this.currentIcon.width;
               }
            }
            newWidth += this._paddingLeft + this._paddingRight;
            if(this.currentSkin !== null && this.currentSkin.width > newWidth)
            {
               newWidth = this.currentSkin.width;
            }
         }
         var newHeight:Number = this._explicitHeight;
         if(needsHeight)
         {
            if(labelRenderer !== null)
            {
               newHeight = HELPER_POINT.y;
            }
            else
            {
               newHeight = 0;
            }
            if(this.currentIcon !== null)
            {
               if(labelRenderer !== null)
               {
                  if(this._iconPosition === "top" || this._iconPosition === "bottom")
                  {
                     newHeight += adjustedGap + this.currentIcon.height;
                  }
                  else if(this.currentIcon.height > newHeight)
                  {
                     newHeight = this.currentIcon.height;
                  }
               }
               else
               {
                  newHeight = this.currentIcon.height;
               }
            }
            newHeight += this._paddingTop + this._paddingBottom;
            if(this.currentSkin !== null && this.currentSkin.height > newHeight)
            {
               newHeight = this.currentSkin.height;
            }
         }
         return this.saveMeasurements(newWidth,newHeight,newMinWidth,newMinHeight);
      }
      
      override protected function changeState(state:String) : void
      {
         var oldState:String = this._currentState;
         if(oldState === state)
         {
            return;
         }
         super.changeState(state);
         if(this.getCurrentScale() != 1)
         {
            this.setRequiresRedraw();
         }
      }
      
      protected function createLabel() : void
      {
         var factory:Function = null;
         var labelStyleName:String = null;
         if(this.labelTextRenderer)
         {
            this.removeChild(DisplayObject(this.labelTextRenderer),true);
            this.labelTextRenderer = null;
         }
         if(this._hasLabelTextRenderer)
         {
            factory = this._labelFactory ?? FeathersControl.defaultTextRendererFactory;
            this.labelTextRenderer = ITextRenderer(factory());
            labelStyleName = this._customLabelStyleName ?? this.labelStyleName;
            this.labelTextRenderer.styleNameList.add(labelStyleName);
            if(this.labelTextRenderer is IStateObserver)
            {
               IStateObserver(this.labelTextRenderer).stateContext = this;
            }
            this.addChild(DisplayObject(this.labelTextRenderer));
            this._explicitLabelWidth = this.labelTextRenderer.explicitWidth;
            this._explicitLabelHeight = this.labelTextRenderer.explicitHeight;
            this._explicitLabelMinWidth = this.labelTextRenderer.explicitMinWidth;
            this._explicitLabelMinHeight = this.labelTextRenderer.explicitMinHeight;
            this._explicitLabelMaxWidth = this.labelTextRenderer.explicitMaxWidth;
            this._explicitLabelMaxHeight = this.labelTextRenderer.explicitMaxHeight;
         }
      }
      
      protected function refreshLabel() : void
      {
         if(!this.labelTextRenderer)
         {
            return;
         }
         this.labelTextRenderer.text = this._label;
         this.labelTextRenderer.visible = this._label !== null && this._label.length > 0;
         this.labelTextRenderer.isEnabled = this._isEnabled;
      }
      
      protected function refreshIcon() : void
      {
         var index:int = 0;
         var oldIcon:DisplayObject = this.currentIcon;
         this.currentIcon = this.getCurrentIcon();
         if(this.currentIcon is IFeathersControl)
         {
            IFeathersControl(this.currentIcon).isEnabled = this._isEnabled;
         }
         if(this.currentIcon !== oldIcon)
         {
            if(oldIcon !== null)
            {
               this.removeCurrentIcon(oldIcon);
            }
            if(this.currentIcon !== null)
            {
               if(this.currentIcon is IStateObserver)
               {
                  IStateObserver(this.currentIcon).stateContext = this;
               }
               index = this.numChildren;
               if(this.labelTextRenderer)
               {
                  index = this.getChildIndex(DisplayObject(this.labelTextRenderer));
               }
               this.addChildAt(this.currentIcon,index);
               if(this.currentIcon is IFeathersControl)
               {
                  IFeathersControl(this.currentIcon).addEventListener("resize",currentIcon_resizeHandler);
               }
            }
         }
      }
      
      protected function removeCurrentIcon(icon:DisplayObject) : void
      {
         if(icon === null)
         {
            return;
         }
         if(icon is IFeathersControl)
         {
            IFeathersControl(icon).removeEventListener("resize",currentIcon_resizeHandler);
         }
         if(icon is IStateObserver)
         {
            IStateObserver(icon).stateContext = null;
         }
         if(icon.parent === this)
         {
            this.removeChild(icon,false);
         }
      }
      
      override protected function getCurrentSkin() : DisplayObject
      {
         if(this._stateToSkinFunction !== null)
         {
            return DisplayObject(this._stateToSkinFunction(this,this._currentState,this.currentSkin));
         }
         return super.getCurrentSkin();
      }
      
      protected function getCurrentIcon() : DisplayObject
      {
         if(this._stateToIconFunction !== null)
         {
            return DisplayObject(this._stateToIconFunction(this,this._currentState,this.currentIcon));
         }
         var result:DisplayObject = this._stateToIcon[this._currentState] as DisplayObject;
         if(result !== null)
         {
            return result;
         }
         return this._defaultIcon;
      }
      
      protected function getCurrentScale() : Number
      {
         if(this._currentState in this._stateToScale)
         {
            return this._stateToScale[this._currentState];
         }
         return 1;
      }
      
      protected function refreshLabelStyles() : void
      {
         var propertyValue:Object = null;
         if(this.labelTextRenderer === null)
         {
            return;
         }
         this.labelTextRenderer.fontStyles = this._fontStylesSet;
         this.labelTextRenderer.wordWrap = this._wordWrap;
         var properties:Object = this.getCurrentLabelProperties();
         for(var propertyName:String in properties)
         {
            propertyValue = properties[propertyName];
            this.labelTextRenderer[propertyName] = propertyValue;
         }
      }
      
      protected function getCurrentLabelProperties() : Object
      {
         if(this._stateToLabelPropertiesFunction !== null)
         {
            return this._stateToLabelPropertiesFunction(this,this._currentState);
         }
         var result:Object = this._stateToLabelProperties[this._currentState];
         if(result !== null)
         {
            return result;
         }
         return this._defaultLabelProperties;
      }
      
      override protected function refreshTriggeredEvents() : void
      {
         super.refreshTriggeredEvents();
         this.keyToTrigger.isEnabled = this._isEnabled;
         this.dpadEnterKeyToTrigger.isEnabled = this._isEnabled;
      }
      
      protected function refreshLongPressEvents() : void
      {
         this.longPress.isEnabled = this._isEnabled && this._isLongPressEnabled;
         this.longPress.longPressDuration = this._longPressDuration;
      }
      
      protected function layoutContent() : void
      {
         this.refreshLabelTextRendererDimensions(false);
         var labelRenderer:DisplayObject = null;
         if(this._label !== null && this.labelTextRenderer !== null)
         {
            labelRenderer = DisplayObject(this.labelTextRenderer);
         }
         var iconIsInLayout:Boolean = this.currentIcon && this._iconPosition != "manual";
         if(labelRenderer && iconIsInLayout)
         {
            this.positionSingleChild(labelRenderer);
            this.positionLabelAndIcon();
         }
         else if(labelRenderer)
         {
            this.positionSingleChild(labelRenderer);
         }
         else if(iconIsInLayout)
         {
            this.positionSingleChild(this.currentIcon);
         }
         if(this.currentIcon)
         {
            if(this._iconPosition == "manual")
            {
               this.currentIcon.x = this._paddingLeft;
               this.currentIcon.y = this._paddingTop;
            }
            this.currentIcon.x += this._iconOffsetX;
            this.currentIcon.y += this._iconOffsetY;
         }
         if(labelRenderer)
         {
            this.labelTextRenderer.x += this._labelOffsetX;
            this.labelTextRenderer.y += this._labelOffsetY;
         }
      }
      
      protected function refreshLabelTextRendererDimensions(forMeasurement:Boolean) : void
      {
         var adjustedGap:Number = NaN;
         var oldIgnoreIconResizes:Boolean = this._ignoreIconResizes;
         this._ignoreIconResizes = true;
         if(this.currentIcon is IValidating)
         {
            IValidating(this.currentIcon).validate();
         }
         this._ignoreIconResizes = oldIgnoreIconResizes;
         if(this._label === null || this.labelTextRenderer === null)
         {
            return;
         }
         var calculatedWidth:Number = this.actualWidth;
         var calculatedHeight:Number = this.actualHeight;
         if(forMeasurement)
         {
            calculatedWidth = this._explicitWidth;
            if(calculatedWidth !== calculatedWidth)
            {
               calculatedWidth = this._explicitMaxWidth;
            }
            calculatedHeight = this._explicitHeight;
            if(calculatedHeight !== calculatedHeight)
            {
               calculatedHeight = this._explicitMaxHeight;
            }
         }
         calculatedWidth -= this._paddingLeft + this._paddingRight;
         calculatedHeight -= this._paddingTop + this._paddingBottom;
         if(this.currentIcon !== null)
         {
            adjustedGap = this._gap;
            if(adjustedGap == Infinity)
            {
               adjustedGap = this._minGap;
            }
            if(this._iconPosition === "left" || this._iconPosition === "leftBaseline" || this._iconPosition === "right" || this._iconPosition === "rightBaseline")
            {
               calculatedWidth -= this.currentIcon.width + adjustedGap;
            }
            if(this._iconPosition === "top" || this._iconPosition === "bottom")
            {
               calculatedHeight -= this.currentIcon.height + adjustedGap;
            }
         }
         if(calculatedWidth < 0)
         {
            calculatedWidth = 0;
         }
         if(calculatedHeight < 0)
         {
            calculatedHeight = 0;
         }
         if(calculatedWidth > this._explicitLabelMaxWidth)
         {
            calculatedWidth = this._explicitLabelMaxWidth;
         }
         if(calculatedHeight > this._explicitLabelMaxHeight)
         {
            calculatedHeight = this._explicitLabelMaxHeight;
         }
         this.labelTextRenderer.width = this._explicitLabelWidth;
         this.labelTextRenderer.height = this._explicitLabelHeight;
         this.labelTextRenderer.minWidth = this._explicitLabelMinWidth;
         this.labelTextRenderer.minHeight = this._explicitLabelMinHeight;
         this.labelTextRenderer.maxWidth = calculatedWidth;
         this.labelTextRenderer.maxHeight = calculatedHeight;
         this.labelTextRenderer.validate();
         if(!forMeasurement)
         {
            calculatedWidth = Number(this.labelTextRenderer.width);
            calculatedHeight = Number(this.labelTextRenderer.height);
            this.labelTextRenderer.width = calculatedWidth;
            this.labelTextRenderer.height = calculatedHeight;
            this.labelTextRenderer.minWidth = calculatedWidth;
            this.labelTextRenderer.minHeight = calculatedHeight;
         }
      }
      
      protected function positionSingleChild(displayObject:DisplayObject) : void
      {
         if(this._horizontalAlign == "left")
         {
            displayObject.x = this._paddingLeft;
         }
         else if(this._horizontalAlign == "right")
         {
            displayObject.x = this.actualWidth - this._paddingRight - displayObject.width;
         }
         else
         {
            displayObject.x = this._paddingLeft + Math.round((this.actualWidth - this._paddingLeft - this._paddingRight - displayObject.width) / 2);
         }
         if(this._verticalAlign == "top")
         {
            displayObject.y = this._paddingTop;
         }
         else if(this._verticalAlign == "bottom")
         {
            displayObject.y = this.actualHeight - this._paddingBottom - displayObject.height;
         }
         else
         {
            displayObject.y = this._paddingTop + Math.round((this.actualHeight - this._paddingTop - this._paddingBottom - displayObject.height) / 2);
         }
      }
      
      protected function positionLabelAndIcon() : void
      {
         if(this._iconPosition == "top")
         {
            if(this._gap == Infinity)
            {
               this.currentIcon.y = this._paddingTop;
               this.labelTextRenderer.y = this.actualHeight - this._paddingBottom - this.labelTextRenderer.height;
            }
            else
            {
               if(this._verticalAlign == "top")
               {
                  this.labelTextRenderer.y += this.currentIcon.height + this._gap;
               }
               else if(this._verticalAlign == "middle")
               {
                  this.labelTextRenderer.y += Math.round((this.currentIcon.height + this._gap) / 2);
               }
               this.currentIcon.y = this.labelTextRenderer.y - this.currentIcon.height - this._gap;
            }
         }
         else if(this._iconPosition == "right" || this._iconPosition == "rightBaseline")
         {
            if(this._gap == Infinity)
            {
               this.labelTextRenderer.x = this._paddingLeft;
               this.currentIcon.x = this.actualWidth - this._paddingRight - this.currentIcon.width;
            }
            else
            {
               if(this._horizontalAlign == "right")
               {
                  this.labelTextRenderer.x -= this.currentIcon.width + this._gap;
               }
               else if(this._horizontalAlign == "center")
               {
                  this.labelTextRenderer.x -= Math.round((this.currentIcon.width + this._gap) / 2);
               }
               this.currentIcon.x = this.labelTextRenderer.x + this.labelTextRenderer.width + this._gap;
            }
         }
         else if(this._iconPosition == "bottom")
         {
            if(this._gap == Infinity)
            {
               this.labelTextRenderer.y = this._paddingTop;
               this.currentIcon.y = this.actualHeight - this._paddingBottom - this.currentIcon.height;
            }
            else
            {
               if(this._verticalAlign == "bottom")
               {
                  this.labelTextRenderer.y -= this.currentIcon.height + this._gap;
               }
               else if(this._verticalAlign == "middle")
               {
                  this.labelTextRenderer.y -= Math.round((this.currentIcon.height + this._gap) / 2);
               }
               this.currentIcon.y = this.labelTextRenderer.y + this.labelTextRenderer.height + this._gap;
            }
         }
         else if(this._iconPosition == "left" || this._iconPosition == "leftBaseline")
         {
            if(this._gap == Infinity)
            {
               this.currentIcon.x = this._paddingLeft;
               this.labelTextRenderer.x = this.actualWidth - this._paddingRight - this.labelTextRenderer.width;
            }
            else
            {
               if(this._horizontalAlign == "left")
               {
                  this.labelTextRenderer.x += this._gap + this.currentIcon.width;
               }
               else if(this._horizontalAlign == "center")
               {
                  this.labelTextRenderer.x += Math.round((this._gap + this.currentIcon.width) / 2);
               }
               this.currentIcon.x = this.labelTextRenderer.x - this._gap - this.currentIcon.width;
            }
         }
         if(this._iconPosition == "left" || this._iconPosition == "right")
         {
            if(this._verticalAlign == "top")
            {
               this.currentIcon.y = this._paddingTop;
            }
            else if(this._verticalAlign == "bottom")
            {
               this.currentIcon.y = this.actualHeight - this._paddingBottom - this.currentIcon.height;
            }
            else
            {
               this.currentIcon.y = this._paddingTop + Math.round((this.actualHeight - this._paddingTop - this._paddingBottom - this.currentIcon.height) / 2);
            }
         }
         else if(this._iconPosition == "leftBaseline" || this._iconPosition == "rightBaseline")
         {
            this.currentIcon.y = this.labelTextRenderer.y + this.labelTextRenderer.baseline - this.currentIcon.height;
         }
         else if(this._horizontalAlign == "left")
         {
            this.currentIcon.x = this._paddingLeft;
         }
         else if(this._horizontalAlign == "right")
         {
            this.currentIcon.x = this.actualWidth - this._paddingRight - this.currentIcon.width;
         }
         else
         {
            this.currentIcon.x = this._paddingLeft + Math.round((this.actualWidth - this._paddingLeft - this._paddingRight - this.currentIcon.width) / 2);
         }
      }
      
      protected function childProperties_onChange(proxy:PropertyProxy, name:Object) : void
      {
         this.invalidate("styles");
      }
      
      protected function currentIcon_resizeHandler() : void
      {
         if(this._ignoreIconResizes)
         {
            return;
         }
         this.invalidate("size");
      }
      
      protected function fontStyles_changeHandler(event:Event) : void
      {
         this.invalidate("styles");
      }
   }
}

