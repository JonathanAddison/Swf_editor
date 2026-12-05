package feathers.controls
{
   import feathers.core.FeathersControl;
   import feathers.core.IAdvancedNativeFocusOwner;
   import feathers.core.IFeathersControl;
   import feathers.core.IFocusDisplayObject;
   import feathers.core.IMeasureDisplayObject;
   import feathers.core.IMultilineTextEditor;
   import feathers.core.INativeFocusOwner;
   import feathers.core.IStateContext;
   import feathers.core.IStateObserver;
   import feathers.core.ITextBaselineControl;
   import feathers.core.ITextEditor;
   import feathers.core.ITextRenderer;
   import feathers.core.IValidating;
   import feathers.core.PopUpManager;
   import feathers.core.PropertyProxy;
   import feathers.skins.IStyleProvider;
   import feathers.text.FontStylesSet;
   import feathers.utils.skins.resetFluidChildDimensionsForMeasurement;
   import flash.geom.Point;
   import flash.ui.Mouse;
   import starling.display.DisplayObject;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   import starling.text.TextFormat;
   import starling.utils.Pool;
   
   public class TextInput extends FeathersControl implements ITextBaselineControl, IAdvancedNativeFocusOwner, IStateContext
   {
      
      protected static const INVALIDATION_FLAG_PROMPT_FACTORY:String = "promptFactory";
      
      protected static const INVALIDATION_FLAG_ERROR_CALLOUT_FACTORY:String = "errorCalloutFactory";
      
      public static const STATE_ENABLED:String = "enabled";
      
      public static const STATE_DISABLED:String = "disabled";
      
      public static const STATE_FOCUSED:String = "focused";
      
      public static const DEFAULT_CHILD_STYLE_NAME_TEXT_EDITOR:String = "feathers-text-input-text-editor";
      
      public static const DEFAULT_CHILD_STYLE_NAME_PROMPT:String = "feathers-text-input-prompt";
      
      public static const DEFAULT_CHILD_STYLE_NAME_ERROR_CALLOUT:String = "feathers-text-input-error-callout";
      
      public static const ALTERNATE_STYLE_NAME_SEARCH_TEXT_INPUT:String = "feathers-search-text-input";
      
      public static const VERTICAL_ALIGN_TOP:String = "top";
      
      public static const VERTICAL_ALIGN_MIDDLE:String = "middle";
      
      public static const VERTICAL_ALIGN_BOTTOM:String = "bottom";
      
      public static const VERTICAL_ALIGN_JUSTIFY:String = "justify";
      
      public static var globalStyleProvider:IStyleProvider;
      
      protected var textEditor:ITextEditor;
      
      protected var promptTextRenderer:ITextRenderer;
      
      protected var currentBackground:DisplayObject;
      
      protected var currentIcon:DisplayObject;
      
      protected var callout:TextCallout;
      
      protected var textEditorStyleName:String = "feathers-text-input-text-editor";
      
      protected var promptStyleName:String = "feathers-text-input-prompt";
      
      protected var errorCalloutStyleName:String = "feathers-text-input-error-callout";
      
      protected var _textEditorHasFocus:Boolean = false;
      
      protected var _ignoreTextChanges:Boolean = false;
      
      protected var _touchPointID:int = -1;
      
      protected var _currentState:String = "enabled";
      
      protected var _text:String = "";
      
      protected var _prompt:String = null;
      
      protected var _typicalText:String = null;
      
      protected var _maxChars:int = 0;
      
      protected var _restrict:String;
      
      protected var _displayAsPassword:Boolean = false;
      
      protected var _isEditable:Boolean = true;
      
      protected var _isSelectable:Boolean = true;
      
      protected var _errorString:String = null;
      
      protected var _fontStylesSet:FontStylesSet;
      
      protected var _textEditorFactory:Function;
      
      protected var _customTextEditorStyleName:String;
      
      protected var _promptFontStylesSet:FontStylesSet;
      
      protected var _promptFactory:Function;
      
      protected var _customPromptStyleName:String;
      
      protected var _promptProperties:PropertyProxy;
      
      protected var _customErrorCalloutStyleName:String;
      
      protected var _explicitBackgroundWidth:Number;
      
      protected var _explicitBackgroundHeight:Number;
      
      protected var _explicitBackgroundMinWidth:Number;
      
      protected var _explicitBackgroundMinHeight:Number;
      
      protected var _explicitBackgroundMaxWidth:Number;
      
      protected var _explicitBackgroundMaxHeight:Number;
      
      protected var _backgroundSkin:DisplayObject;
      
      protected var _stateToSkin:Object = {};
      
      protected var _stateToSkinFunction:Function;
      
      protected var _originalIconWidth:Number = NaN;
      
      protected var _originalIconHeight:Number = NaN;
      
      protected var _defaultIcon:DisplayObject;
      
      protected var _stateToIcon:Object = {};
      
      protected var _stateToIconFunction:Function;
      
      protected var _iconPosition:String = "left";
      
      protected var _gap:Number = 0;
      
      protected var _paddingTop:Number = 0;
      
      protected var _paddingRight:Number = 0;
      
      protected var _paddingBottom:Number = 0;
      
      protected var _paddingLeft:Number = 0;
      
      protected var _verticalAlign:String = "middle";
      
      protected var _isWaitingToSetFocus:Boolean = false;
      
      protected var _pendingSelectionBeginIndex:int = -1;
      
      protected var _pendingSelectionEndIndex:int = -1;
      
      protected var _oldMouseCursor:String = null;
      
      protected var _textEditorProperties:PropertyProxy;
      
      public function TextInput()
      {
         super();
         if(this._fontStylesSet === null)
         {
            this._fontStylesSet = new FontStylesSet();
            this._fontStylesSet.addEventListener("change",fontStyles_changeHandler);
         }
         if(this._promptFontStylesSet === null)
         {
            this._promptFontStylesSet = new FontStylesSet();
            this._promptFontStylesSet.addEventListener("change",fontStyles_changeHandler);
         }
         this.addEventListener("touch",textInput_touchHandler);
         this.addEventListener("removedFromStage",textInput_removedFromStageHandler);
      }
      
      public function get nativeFocus() : Object
      {
         if(this.textEditor is INativeFocusOwner)
         {
            return INativeFocusOwner(this.textEditor).nativeFocus;
         }
         return null;
      }
      
      override public function get maintainTouchFocus() : Boolean
      {
         if(this.textEditor is IFocusDisplayObject)
         {
            return IFocusDisplayObject(this.textEditor).maintainTouchFocus;
         }
         return super.maintainTouchFocus;
      }
      
      override protected function get defaultStyleProvider() : IStyleProvider
      {
         return TextInput.globalStyleProvider;
      }
      
      public function get hasFocus() : Boolean
      {
         return this._textEditorHasFocus;
      }
      
      override public function set isEnabled(value:Boolean) : void
      {
         super.isEnabled = value;
         this.refreshState();
      }
      
      public function get currentState() : String
      {
         return this._currentState;
      }
      
      public function get text() : String
      {
         return this._text;
      }
      
      public function set text(value:String) : void
      {
         if(!value)
         {
            value = "";
         }
         if(this._text == value)
         {
            return;
         }
         this._text = value;
         this.invalidate("data");
         this.dispatchEventWith("change");
      }
      
      public function get baseline() : Number
      {
         if(!this.textEditor)
         {
            return 0;
         }
         return this.textEditor.y + this.textEditor.baseline;
      }
      
      public function get prompt() : String
      {
         return this._prompt;
      }
      
      public function set prompt(value:String) : void
      {
         if(this._prompt == value)
         {
            return;
         }
         this._prompt = value;
         this.invalidate("styles");
      }
      
      public function get typicalText() : String
      {
         return this._typicalText;
      }
      
      public function set typicalText(value:String) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._typicalText === value)
         {
            return;
         }
         this._typicalText = value;
         this.invalidate("data");
      }
      
      public function get maxChars() : int
      {
         return this._maxChars;
      }
      
      public function set maxChars(value:int) : void
      {
         if(this._maxChars == value)
         {
            return;
         }
         this._maxChars = value;
         this.invalidate("styles");
      }
      
      public function get restrict() : String
      {
         return this._restrict;
      }
      
      public function set restrict(value:String) : void
      {
         if(this._restrict == value)
         {
            return;
         }
         this._restrict = value;
         this.invalidate("styles");
      }
      
      public function get displayAsPassword() : Boolean
      {
         return this._displayAsPassword;
      }
      
      public function set displayAsPassword(value:Boolean) : void
      {
         if(this._displayAsPassword == value)
         {
            return;
         }
         this._displayAsPassword = value;
         this.invalidate("styles");
      }
      
      public function get isEditable() : Boolean
      {
         return this._isEditable;
      }
      
      public function set isEditable(value:Boolean) : void
      {
         if(this._isEditable == value)
         {
            return;
         }
         this._isEditable = value;
         this.invalidate("styles");
      }
      
      public function get isSelectable() : Boolean
      {
         return this._isSelectable;
      }
      
      public function set isSelectable(value:Boolean) : void
      {
         if(this._isSelectable == value)
         {
            return;
         }
         this._isSelectable = value;
         this.invalidate("styles");
      }
      
      public function get errorString() : String
      {
         return this._errorString;
      }
      
      public function set errorString(value:String) : void
      {
         if(this._errorString === value)
         {
            return;
         }
         this._errorString = value;
         this.refreshState();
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
      
      public function get textEditorFactory() : Function
      {
         return this._textEditorFactory;
      }
      
      public function set textEditorFactory(value:Function) : void
      {
         if(this._textEditorFactory == value)
         {
            return;
         }
         this._textEditorFactory = value;
         this.invalidate("textEditor");
      }
      
      public function get customTextEditorStyleName() : String
      {
         return this._customTextEditorStyleName;
      }
      
      public function set customTextEditorStyleName(value:String) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._customTextEditorStyleName === value)
         {
            return;
         }
         this._customTextEditorStyleName = value;
         this.invalidate("textRenderer");
      }
      
      public function get promptFontStyles() : TextFormat
      {
         return this._promptFontStylesSet.format;
      }
      
      public function set promptFontStyles(value:TextFormat) : void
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
         this._promptFontStylesSet.format = value;
         if(value !== null)
         {
            value.addEventListener("change",changeHandler);
         }
      }
      
      public function get promptDisabledFontStyles() : TextFormat
      {
         return this._promptFontStylesSet.disabledFormat;
      }
      
      public function set promptDisabledFontStyles(value:TextFormat) : void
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
         this._promptFontStylesSet.disabledFormat = value;
         if(value !== null)
         {
            value.addEventListener("change",changeHandler);
         }
      }
      
      public function get promptFactory() : Function
      {
         return this._promptFactory;
      }
      
      public function set promptFactory(value:Function) : void
      {
         if(this._promptFactory == value)
         {
            return;
         }
         this._promptFactory = value;
         this.invalidate("promptFactory");
      }
      
      public function get customPromptStyleName() : String
      {
         return this._customPromptStyleName;
      }
      
      public function set customPromptStyleName(value:String) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._customPromptStyleName === value)
         {
            return;
         }
         this._customPromptStyleName = value;
         this.invalidate("textRenderer");
      }
      
      public function get promptProperties() : Object
      {
         if(!this._promptProperties)
         {
            this._promptProperties = new PropertyProxy(childProperties_onChange);
         }
         return this._promptProperties;
      }
      
      public function set promptProperties(value:Object) : void
      {
         var newValue:PropertyProxy = null;
         if(this._promptProperties == value)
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
         if(this._promptProperties)
         {
            this._promptProperties.removeOnChangeCallback(childProperties_onChange);
         }
         this._promptProperties = PropertyProxy(value);
         if(this._promptProperties)
         {
            this._promptProperties.addOnChangeCallback(childProperties_onChange);
         }
         this.invalidate("styles");
      }
      
      public function get customErrorCalloutStyleName() : String
      {
         return this._customErrorCalloutStyleName;
      }
      
      public function set customErrorCalloutStyleName(value:String) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._customErrorCalloutStyleName === value)
         {
            return;
         }
         this._customErrorCalloutStyleName = value;
         this.invalidate("errorCalloutFactory");
      }
      
      public function get backgroundSkin() : DisplayObject
      {
         return this._backgroundSkin;
      }
      
      public function set backgroundSkin(value:DisplayObject) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._backgroundSkin === value)
         {
            return;
         }
         if(this._backgroundSkin !== null && this.currentBackground === this._backgroundSkin)
         {
            this.removeCurrentBackground(this._backgroundSkin);
            this.currentBackground = null;
         }
         this._backgroundSkin = value;
         this.invalidate("skin");
      }
      
      public function get backgroundEnabledSkin() : DisplayObject
      {
         return this.getSkinForState("enabled");
      }
      
      public function set backgroundEnabledSkin(value:DisplayObject) : void
      {
         this.setSkinForState("enabled",value);
      }
      
      public function get backgroundFocusedSkin() : DisplayObject
      {
         return this.getSkinForState("focused");
      }
      
      public function set backgroundFocusedSkin(value:DisplayObject) : void
      {
         this.setSkinForState("focused",value);
      }
      
      public function get backgroundErrorSkin() : DisplayObject
      {
         return this.getSkinForState("error");
      }
      
      public function set backgroundErrorSkin(value:DisplayObject) : void
      {
         this.setSkinForState("error",value);
      }
      
      public function get backgroundDisabledSkin() : DisplayObject
      {
         return this.getSkinForState("disabled");
      }
      
      public function set backgroundDisabledSkin(value:DisplayObject) : void
      {
         this.setSkinForState("disabled",value);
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
         this.invalidate("skin");
      }
      
      public function get defaultIcon() : DisplayObject
      {
         return this._defaultIcon;
      }
      
      public function set defaultIcon(value:DisplayObject) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._defaultIcon === value)
         {
            return;
         }
         this._defaultIcon = value;
         this.invalidate("styles");
      }
      
      public function get enabledIcon() : DisplayObject
      {
         return this.getIconForState("enabled");
      }
      
      public function set enabledIcon(value:DisplayObject) : void
      {
         this.setIconForState("enabled",value);
      }
      
      public function get disabledIcon() : DisplayObject
      {
         return this.getIconForState("disabled");
      }
      
      public function set disabledIcon(value:DisplayObject) : void
      {
         this.setIconForState("disabled",value);
      }
      
      public function get focusedIcon() : DisplayObject
      {
         return this.getIconForState("focused");
      }
      
      public function set focusedIcon(value:DisplayObject) : void
      {
         this.setIconForState("focused",value);
      }
      
      public function get errorIcon() : DisplayObject
      {
         return this.getIconForState("error");
      }
      
      public function set errorIcon(value:DisplayObject) : void
      {
         this.setIconForState("error",value);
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
      
      public function get verticalAlign() : String
      {
         return this._verticalAlign;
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
      
      public function get textEditorProperties() : Object
      {
         if(!this._textEditorProperties)
         {
            this._textEditorProperties = new PropertyProxy(childProperties_onChange);
         }
         return this._textEditorProperties;
      }
      
      public function set textEditorProperties(value:Object) : void
      {
         var newValue:PropertyProxy = null;
         if(this._textEditorProperties == value)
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
         if(this._textEditorProperties)
         {
            this._textEditorProperties.removeOnChangeCallback(childProperties_onChange);
         }
         this._textEditorProperties = PropertyProxy(value);
         if(this._textEditorProperties)
         {
            this._textEditorProperties.addOnChangeCallback(childProperties_onChange);
         }
         this.invalidate("styles");
      }
      
      public function get selectionBeginIndex() : int
      {
         if(this._pendingSelectionBeginIndex >= 0)
         {
            return this._pendingSelectionBeginIndex;
         }
         if(this.textEditor)
         {
            return this.textEditor.selectionBeginIndex;
         }
         return 0;
      }
      
      public function get selectionEndIndex() : int
      {
         if(this._pendingSelectionEndIndex >= 0)
         {
            return this._pendingSelectionEndIndex;
         }
         if(this.textEditor)
         {
            return this.textEditor.selectionEndIndex;
         }
         return 0;
      }
      
      override public function set visible(value:Boolean) : void
      {
         if(!value)
         {
            this._isWaitingToSetFocus = false;
         }
         super.visible = value;
         if(!value && this._textEditorHasFocus)
         {
            this.textEditor.clearFocus();
         }
      }
      
      override public function hitTest(localPoint:Point) : DisplayObject
      {
         if(!this.visible || !this.touchable)
         {
            return null;
         }
         if(this.mask && !this.hitTestMask(localPoint))
         {
            return null;
         }
         return this._hitArea.containsPoint(localPoint) ? DisplayObject(this.textEditor) : null;
      }
      
      public function setFocus() : void
      {
         if(this._textEditorHasFocus || !this.visible || this._touchPointID >= 0)
         {
            return;
         }
         if(this._isEditable || this._isSelectable)
         {
            this.selectRange(0,this._text.length);
         }
         if(this.textEditor)
         {
            this._isWaitingToSetFocus = false;
            this.textEditor.setFocus();
         }
         else
         {
            this._isWaitingToSetFocus = true;
            this.invalidate("selected");
         }
      }
      
      public function clearFocus() : void
      {
         this._isWaitingToSetFocus = false;
         if(!this.textEditor || !this._textEditorHasFocus)
         {
            return;
         }
         this.textEditor.clearFocus();
      }
      
      public function selectRange(beginIndex:int, endIndex:int = -1) : void
      {
         if(endIndex < 0)
         {
            endIndex = beginIndex;
         }
         if(beginIndex < 0)
         {
            throw new RangeError("Expected begin index >= 0. Received " + beginIndex + ".");
         }
         if(endIndex > this._text.length)
         {
            throw new RangeError("Expected end index <= " + this._text.length + ". Received " + endIndex + ".");
         }
         if(this.textEditor && (this._isValidating || !this.isInvalid()))
         {
            this._pendingSelectionBeginIndex = -1;
            this._pendingSelectionEndIndex = -1;
            this.textEditor.selectRange(beginIndex,endIndex);
         }
         else
         {
            this._pendingSelectionBeginIndex = beginIndex;
            this._pendingSelectionEndIndex = endIndex;
            this.invalidate("selected");
         }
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
      
      public function getPromptFontStylesForState(state:String) : TextFormat
      {
         if(this._promptFontStylesSet === null)
         {
            return null;
         }
         return this._promptFontStylesSet.getFormatForState(state);
      }
      
      public function setPromptFontStylesForState(state:String, format:TextFormat) : void
      {
         var changeHandler:* = function(event:Event):void
         {
            processStyleRestriction(key);
         };
         var key:String = "setPromptFontStylesForState--" + state;
         if(this.processStyleRestriction(key))
         {
            return;
         }
         if(format !== null)
         {
            format.removeEventListener("change",changeHandler);
         }
         this._promptFontStylesSet.setFormatForState(state,format);
         if(format !== null)
         {
            format.addEventListener("change",changeHandler);
         }
      }
      
      public function getSkinForState(state:String) : DisplayObject
      {
         return this._stateToSkin[state] as DisplayObject;
      }
      
      public function setSkinForState(state:String, skin:DisplayObject) : void
      {
         var key:String = "setSkinForState--" + state;
         if(this.processStyleRestriction(key))
         {
            if(skin !== null)
            {
               skin.dispose();
            }
            return;
         }
         var oldSkin:DisplayObject = this._stateToSkin[state] as DisplayObject;
         if(oldSkin !== null && this.currentBackground === oldSkin)
         {
            this.removeCurrentBackground(oldSkin);
            this.currentBackground = null;
         }
         if(skin !== null)
         {
            this._stateToSkin[state] = skin;
         }
         else
         {
            delete this._stateToSkin[state];
         }
         this.invalidate("styles");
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
      
      override public function dispose() : void
      {
         var skin:DisplayObject = null;
         var icon:DisplayObject = null;
         if(this._backgroundSkin !== null && this._backgroundSkin.parent !== this)
         {
            this._backgroundSkin.dispose();
         }
         for(var state:String in this._stateToSkin)
         {
            skin = this._stateToSkin[state] as DisplayObject;
            if(skin !== null && skin.parent !== this)
            {
               skin.dispose();
            }
         }
         if(this._defaultIcon !== null && this._defaultIcon.parent !== this)
         {
            this._defaultIcon.dispose();
         }
         for(state in this._stateToIcon)
         {
            icon = this._stateToIcon[state] as DisplayObject;
            if(icon !== null && icon.parent !== this)
            {
               icon.dispose();
            }
         }
         if(this._fontStylesSet !== null)
         {
            this._fontStylesSet.dispose();
            this._fontStylesSet = null;
         }
         if(this._promptFontStylesSet !== null)
         {
            this._promptFontStylesSet.dispose();
            this._promptFontStylesSet = null;
         }
         super.dispose();
      }
      
      override protected function draw() : void
      {
         var oldIgnoreTextChanges:Boolean = false;
         var stateInvalid:Boolean = this.isInvalid("state");
         var stylesInvalid:Boolean = this.isInvalid("styles");
         var dataInvalid:Boolean = this.isInvalid("data");
         var skinInvalid:Boolean = this.isInvalid("skin");
         var sizeInvalid:Boolean = this.isInvalid("size");
         var textEditorInvalid:Boolean = this.isInvalid("textEditor");
         var promptFactoryInvalid:Boolean = this.isInvalid("promptFactory");
         var focusInvalid:Boolean = this.isInvalid("focus");
         if(textEditorInvalid)
         {
            this.createTextEditor();
         }
         if(promptFactoryInvalid || this._prompt !== null && !this.promptTextRenderer)
         {
            this.createPrompt();
         }
         if(textEditorInvalid || stylesInvalid)
         {
            this.refreshTextEditorProperties();
         }
         if(promptFactoryInvalid || stylesInvalid)
         {
            this.refreshPromptProperties();
         }
         if(textEditorInvalid || dataInvalid)
         {
            oldIgnoreTextChanges = this._ignoreTextChanges;
            this._ignoreTextChanges = true;
            this.textEditor.text = this._text;
            this._ignoreTextChanges = oldIgnoreTextChanges;
         }
         if(this.promptTextRenderer)
         {
            if(promptFactoryInvalid || dataInvalid || stylesInvalid)
            {
               this.promptTextRenderer.visible = this._prompt && this._text.length == 0;
            }
            if(promptFactoryInvalid || stateInvalid)
            {
               this.promptTextRenderer.isEnabled = this._isEnabled;
            }
         }
         if(textEditorInvalid || stateInvalid)
         {
            this.textEditor.isEnabled = this._isEnabled;
            if(!this._isEnabled && Mouse.supportsNativeCursor && this._oldMouseCursor)
            {
               Mouse.cursor = this._oldMouseCursor;
               this._oldMouseCursor = null;
            }
         }
         if(stateInvalid || skinInvalid)
         {
            this.refreshBackgroundSkin();
         }
         if(stateInvalid || stylesInvalid)
         {
            this.refreshIcon();
         }
         sizeInvalid = this.autoSizeIfNeeded() || sizeInvalid;
         this.layoutChildren();
         if(stateInvalid || stylesInvalid)
         {
            this.refreshErrorCallout();
         }
         if(sizeInvalid || focusInvalid)
         {
            this.refreshFocusIndicator();
         }
         this.doPendingActions();
      }
      
      protected function autoSizeIfNeeded() : Boolean
      {
         var point:Point = null;
         var oldTextEditorWidth:Number = NaN;
         var oldTextEditorHeight:Number = NaN;
         var oldIgnoreTextChanges:Boolean = false;
         var backgroundMinWidth:Number = NaN;
         var iconMinHeight:Number = NaN;
         var backgroundMinHeight:Number = NaN;
         var needsWidth:Boolean = this._explicitWidth !== this._explicitWidth;
         var needsHeight:Boolean = this._explicitHeight !== this._explicitHeight;
         var needsMinWidth:Boolean = this._explicitMinWidth !== this._explicitMinWidth;
         var needsMinHeight:Boolean = this._explicitMinHeight !== this._explicitMinHeight;
         if(!needsWidth && !needsHeight && !needsMinWidth && !needsMinHeight)
         {
            return false;
         }
         var measureBackground:IMeasureDisplayObject = this.currentBackground as IMeasureDisplayObject;
         resetFluidChildDimensionsForMeasurement(this.currentBackground,this._explicitWidth,this._explicitHeight,this._explicitMinWidth,this._explicitMinHeight,this._explicitMaxWidth,this._explicitMaxHeight,this._explicitBackgroundWidth,this._explicitBackgroundHeight,this._explicitBackgroundMinWidth,this._explicitBackgroundMinHeight,this._explicitBackgroundMaxWidth,this._explicitBackgroundMaxHeight);
         if(this.currentBackground is IValidating)
         {
            IValidating(this.currentBackground).validate();
         }
         if(this.currentIcon is IValidating)
         {
            IValidating(this.currentIcon).validate();
         }
         var measuredContentWidth:Number = 0;
         var measuredContentHeight:Number = 0;
         if(this._typicalText !== null)
         {
            point = Pool.getPoint();
            oldTextEditorWidth = Number(this.textEditor.width);
            oldTextEditorHeight = Number(this.textEditor.height);
            oldIgnoreTextChanges = this._ignoreTextChanges;
            this._ignoreTextChanges = true;
            this.textEditor.setSize(NaN,NaN);
            this.textEditor.text = this._typicalText;
            this.textEditor.measureText(point);
            this.textEditor.text = this._text;
            this._ignoreTextChanges = oldIgnoreTextChanges;
            measuredContentWidth = point.x;
            measuredContentHeight = point.y;
            Pool.putPoint(point);
         }
         if(this._prompt !== null)
         {
            point = Pool.getPoint();
            this.promptTextRenderer.setSize(NaN,NaN);
            this.promptTextRenderer.measureText(point);
            if(point.x > measuredContentWidth)
            {
               measuredContentWidth = point.x;
            }
            if(point.y > measuredContentHeight)
            {
               measuredContentHeight = point.y;
            }
            Pool.putPoint(point);
         }
         var newWidth:Number = this._explicitWidth;
         if(needsWidth)
         {
            newWidth = measuredContentWidth;
            if(this._originalIconWidth === this._originalIconWidth)
            {
               newWidth += this._originalIconWidth + this._gap;
            }
            newWidth += this._paddingLeft + this._paddingRight;
            if(this.currentBackground !== null && this.currentBackground.width > newWidth)
            {
               newWidth = this.currentBackground.width;
            }
         }
         var newHeight:Number = this._explicitHeight;
         if(needsHeight)
         {
            newHeight = measuredContentHeight;
            if(this._originalIconHeight === this._originalIconHeight && this._originalIconHeight > newHeight)
            {
               newHeight = this._originalIconHeight;
            }
            newHeight += this._paddingTop + this._paddingBottom;
            if(this.currentBackground !== null && this.currentBackground.height > newHeight)
            {
               newHeight = this.currentBackground.height;
            }
         }
         var newMinWidth:Number = this._explicitMinWidth;
         if(needsMinWidth)
         {
            newMinWidth = measuredContentWidth;
            if(this.currentIcon is IFeathersControl)
            {
               newMinWidth += IFeathersControl(this.currentIcon).minWidth + this._gap;
            }
            else if(this._originalIconWidth === this._originalIconWidth)
            {
               newMinWidth += this._originalIconWidth + this._gap;
            }
            newMinWidth += this._paddingLeft + this._paddingRight;
            backgroundMinWidth = 0;
            if(measureBackground !== null)
            {
               backgroundMinWidth = measureBackground.minWidth;
            }
            else if(this.currentBackground !== null)
            {
               backgroundMinWidth = this._explicitBackgroundMinWidth;
            }
            if(backgroundMinWidth > newMinWidth)
            {
               newMinWidth = backgroundMinWidth;
            }
         }
         var newMinHeight:Number = this._explicitMinHeight;
         if(needsMinHeight)
         {
            newMinHeight = measuredContentHeight;
            if(this.currentIcon is IFeathersControl)
            {
               iconMinHeight = Number(IFeathersControl(this.currentIcon).minHeight);
               if(iconMinHeight > newMinHeight)
               {
                  newMinHeight = iconMinHeight;
               }
            }
            else if(this._originalIconHeight === this._originalIconHeight && this._originalIconHeight > newMinHeight)
            {
               newMinHeight = this._originalIconHeight;
            }
            newMinHeight += this._paddingTop + this._paddingBottom;
            backgroundMinHeight = 0;
            if(measureBackground !== null)
            {
               backgroundMinHeight = measureBackground.minHeight;
            }
            else if(this.currentBackground !== null)
            {
               backgroundMinHeight = this._explicitBackgroundMinHeight;
            }
            if(backgroundMinHeight > newMinHeight)
            {
               newMinHeight = backgroundMinHeight;
            }
         }
         var isMultiline:Boolean = this.textEditor is IMultilineTextEditor && Boolean(IMultilineTextEditor(this.textEditor).multiline);
         if(this._typicalText !== null && (this._verticalAlign == "justify" || isMultiline))
         {
            this.textEditor.width = oldTextEditorWidth;
            this.textEditor.height = oldTextEditorHeight;
         }
         return this.saveMeasurements(newWidth,newHeight,newMinWidth,newMinHeight);
      }
      
      protected function createTextEditor() : void
      {
         if(this.textEditor)
         {
            this.removeChild(DisplayObject(this.textEditor),true);
            this.textEditor.removeEventListener("change",textEditor_changeHandler);
            this.textEditor.removeEventListener("enter",textEditor_enterHandler);
            this.textEditor.removeEventListener("focusIn",textEditor_focusInHandler);
            this.textEditor.removeEventListener("focusOut",textEditor_focusOutHandler);
            this.textEditor = null;
         }
         var factory:Function = this._textEditorFactory ?? FeathersControl.defaultTextEditorFactory;
         this.textEditor = ITextEditor(factory());
         var textEditorStyleName:String = this._customTextEditorStyleName ?? this.textEditorStyleName;
         this.textEditor.styleNameList.add(textEditorStyleName);
         if(this.textEditor is IStateObserver)
         {
            IStateObserver(this.textEditor).stateContext = this;
         }
         this.textEditor.addEventListener("change",textEditor_changeHandler);
         this.textEditor.addEventListener("enter",textEditor_enterHandler);
         this.textEditor.addEventListener("focusIn",textEditor_focusInHandler);
         this.textEditor.addEventListener("focusOut",textEditor_focusOutHandler);
         this.addChild(DisplayObject(this.textEditor));
      }
      
      protected function createPrompt() : void
      {
         if(this.promptTextRenderer)
         {
            this.removeChild(DisplayObject(this.promptTextRenderer),true);
            this.promptTextRenderer = null;
         }
         if(this._prompt === null)
         {
            return;
         }
         var factory:Function = this._promptFactory ?? FeathersControl.defaultTextRendererFactory;
         this.promptTextRenderer = ITextRenderer(factory());
         var promptStyleName:String = this._customPromptStyleName ?? this.promptStyleName;
         this.promptTextRenderer.styleNameList.add(promptStyleName);
         this.addChild(DisplayObject(this.promptTextRenderer));
      }
      
      protected function createErrorCallout() : void
      {
         if(this.callout !== null)
         {
            this.callout.removeFromParent(true);
            this.callout = null;
         }
         if(this._errorString === null)
         {
            return;
         }
         this.callout = new TextCallout();
         var errorCalloutStyleName:String = this._customErrorCalloutStyleName ?? this.errorCalloutStyleName;
         this.callout.styleNameList.add(errorCalloutStyleName);
         this.callout.closeOnKeys = null;
         this.callout.closeOnTouchBeganOutside = false;
         this.callout.closeOnTouchEndedOutside = false;
         this.callout.touchable = false;
         this.callout.origin = this;
         PopUpManager.addPopUp(this.callout,false,false);
      }
      
      protected function changeState(state:String) : void
      {
         if(this._currentState === state)
         {
            return;
         }
         this._currentState = state;
         this.invalidate("state");
         this.dispatchEventWith("stageChange");
      }
      
      protected function doPendingActions() : void
      {
         var startIndex:int = 0;
         var endIndex:int = 0;
         var textLength:int = 0;
         if(this._isWaitingToSetFocus)
         {
            this._isWaitingToSetFocus = false;
            if(!this._textEditorHasFocus)
            {
               if((this._isEditable || this._isSelectable) && this._pendingSelectionBeginIndex < 0)
               {
                  this._pendingSelectionBeginIndex = 0;
                  this._pendingSelectionEndIndex = this._text.length;
               }
               this.textEditor.setFocus();
            }
         }
         if(this._pendingSelectionBeginIndex >= 0)
         {
            startIndex = this._pendingSelectionBeginIndex;
            endIndex = this._pendingSelectionEndIndex;
            this._pendingSelectionBeginIndex = -1;
            this._pendingSelectionEndIndex = -1;
            if(endIndex >= 0)
            {
               textLength = this._text.length;
               if(endIndex > textLength)
               {
                  endIndex = textLength;
               }
            }
            this.selectRange(startIndex,endIndex);
         }
      }
      
      protected function refreshTextEditorProperties() : void
      {
         var propertyValue:Object = null;
         this.textEditor.displayAsPassword = this._displayAsPassword;
         this.textEditor.maxChars = this._maxChars;
         this.textEditor.restrict = this._restrict;
         this.textEditor.isEditable = this._isEditable;
         this.textEditor.isSelectable = this._isSelectable;
         this.textEditor.fontStyles = this._fontStylesSet;
         for(var propertyName:String in this._textEditorProperties)
         {
            propertyValue = this._textEditorProperties[propertyName];
            this.textEditor[propertyName] = propertyValue;
         }
      }
      
      protected function refreshPromptProperties() : void
      {
         var propertyValue:Object = null;
         if(!this.promptTextRenderer)
         {
            return;
         }
         this.promptTextRenderer.text = this._prompt;
         this.promptTextRenderer.fontStyles = this._promptFontStylesSet;
         for(var propertyName:String in this._promptProperties)
         {
            propertyValue = this._promptProperties[propertyName];
            this.promptTextRenderer[propertyName] = propertyValue;
         }
      }
      
      protected function refreshBackgroundSkin() : void
      {
         var measureSkin:IMeasureDisplayObject = null;
         var oldSkin:DisplayObject = this.currentBackground;
         this.currentBackground = this.getCurrentSkin();
         if(this.currentBackground !== oldSkin)
         {
            this.removeCurrentBackground(oldSkin);
            if(this.currentBackground !== null)
            {
               if(this.currentBackground is IStateObserver)
               {
                  IStateObserver(this.currentBackground).stateContext = this;
               }
               if(this.currentBackground is IFeathersControl)
               {
                  IFeathersControl(this.currentBackground).initializeNow();
               }
               if(this.currentBackground is IMeasureDisplayObject)
               {
                  measureSkin = IMeasureDisplayObject(this.currentBackground);
                  this._explicitBackgroundWidth = measureSkin.explicitWidth;
                  this._explicitBackgroundHeight = measureSkin.explicitHeight;
                  this._explicitBackgroundMinWidth = measureSkin.explicitMinWidth;
                  this._explicitBackgroundMinHeight = measureSkin.explicitMinHeight;
                  this._explicitBackgroundMaxWidth = measureSkin.explicitMaxWidth;
                  this._explicitBackgroundMaxHeight = measureSkin.explicitMaxHeight;
               }
               else
               {
                  this._explicitBackgroundWidth = this.currentBackground.width;
                  this._explicitBackgroundHeight = this.currentBackground.height;
                  this._explicitBackgroundMinWidth = this._explicitBackgroundWidth;
                  this._explicitBackgroundMinHeight = this._explicitBackgroundHeight;
                  this._explicitBackgroundMaxWidth = this._explicitBackgroundWidth;
                  this._explicitBackgroundMaxHeight = this._explicitBackgroundHeight;
               }
               this.addChildAt(this.currentBackground,0);
            }
         }
      }
      
      protected function removeCurrentBackground(skin:DisplayObject) : void
      {
         var measureSkin:IMeasureDisplayObject = null;
         if(skin === null)
         {
            return;
         }
         if(skin is IStateObserver)
         {
            IStateObserver(skin).stateContext = null;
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
            skin.removeFromParent(false);
         }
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
            if(oldIcon)
            {
               if(oldIcon is IStateObserver)
               {
                  IStateObserver(oldIcon).stateContext = null;
               }
               this.removeChild(oldIcon,false);
            }
            if(this.currentIcon)
            {
               if(this.currentIcon is IStateObserver)
               {
                  IStateObserver(this.currentIcon).stateContext = this;
               }
               index = this.getChildIndex(DisplayObject(this.textEditor));
               this.addChildAt(this.currentIcon,index);
            }
         }
         if(this.currentIcon && (this._originalIconWidth !== this._originalIconWidth || this._originalIconHeight !== this._originalIconHeight))
         {
            if(this.currentIcon is IValidating)
            {
               IValidating(this.currentIcon).validate();
            }
            this._originalIconWidth = this.currentIcon.width;
            this._originalIconHeight = this.currentIcon.height;
         }
      }
      
      protected function getCurrentSkin() : DisplayObject
      {
         if(this._stateToSkinFunction !== null)
         {
            return DisplayObject(this._stateToSkinFunction(this,this._currentState,this.currentBackground));
         }
         var result:DisplayObject = this._stateToSkin[this._currentState] as DisplayObject;
         if(result !== null)
         {
            return result;
         }
         return this._backgroundSkin;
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
      
      protected function layoutChildren() : void
      {
         var promptBaseline:Number = NaN;
         var promptHeight:Number = NaN;
         if(this.currentBackground !== null)
         {
            this.currentBackground.visible = true;
            this.currentBackground.touchable = true;
            this.currentBackground.width = this.actualWidth;
            this.currentBackground.height = this.actualHeight;
         }
         if(this.currentIcon is IValidating)
         {
            IValidating(this.currentIcon).validate();
         }
         if(this.currentIcon !== null)
         {
            if(this._iconPosition === "right")
            {
               this.currentIcon.x = this.actualWidth - this.currentIcon.width - this._paddingRight;
               this.textEditor.x = this._paddingLeft;
               if(this.promptTextRenderer !== null)
               {
                  this.promptTextRenderer.x = this._paddingLeft;
               }
            }
            else
            {
               this.currentIcon.x = this._paddingLeft;
               this.textEditor.x = this.currentIcon.x + this.currentIcon.width + this._gap;
               if(this.promptTextRenderer !== null)
               {
                  this.promptTextRenderer.x = this.currentIcon.x + this.currentIcon.width + this._gap;
               }
            }
         }
         else
         {
            this.textEditor.x = this._paddingLeft;
            if(this.promptTextRenderer !== null)
            {
               this.promptTextRenderer.x = this._paddingLeft;
            }
         }
         var textEditorWidth:Number = this.actualWidth - this._paddingRight - this.textEditor.x;
         if(this.currentIcon !== null && this._iconPosition === "right")
         {
            textEditorWidth -= this.currentIcon.width + this._gap;
         }
         this.textEditor.width = textEditorWidth;
         if(this.promptTextRenderer !== null)
         {
            this.promptTextRenderer.width = textEditorWidth;
         }
         var isMultiline:Boolean = this.textEditor is IMultilineTextEditor && Boolean(IMultilineTextEditor(this.textEditor).multiline);
         if(isMultiline || this._verticalAlign === "justify")
         {
            this.textEditor.height = this.actualHeight - this._paddingTop - this._paddingBottom;
         }
         else
         {
            this.textEditor.height = NaN;
         }
         this.textEditor.validate();
         if(this.promptTextRenderer !== null)
         {
            this.promptTextRenderer.validate();
         }
         var biggerHeight:Number = Number(this.textEditor.height);
         var biggerBaseline:Number = Number(this.textEditor.baseline);
         if(this.promptTextRenderer !== null)
         {
            promptBaseline = Number(this.promptTextRenderer.baseline);
            promptHeight = Number(this.promptTextRenderer.height);
            if(promptBaseline > biggerBaseline)
            {
               biggerBaseline = promptBaseline;
            }
            if(promptHeight > biggerHeight)
            {
               biggerHeight = promptHeight;
            }
         }
         if(isMultiline)
         {
            this.textEditor.y = this._paddingTop + biggerBaseline - this.textEditor.baseline;
            if(this.promptTextRenderer !== null)
            {
               this.promptTextRenderer.y = this._paddingTop + biggerBaseline - promptBaseline;
               this.promptTextRenderer.height = this.actualHeight - this.promptTextRenderer.y - this._paddingBottom;
            }
            if(this.currentIcon !== null)
            {
               this.currentIcon.y = this._paddingTop;
            }
         }
         else
         {
            switch(this._verticalAlign)
            {
               case "justify":
                  this.textEditor.y = this._paddingTop + biggerBaseline - this.textEditor.baseline;
                  if(this.promptTextRenderer)
                  {
                     this.promptTextRenderer.y = this._paddingTop + biggerBaseline - promptBaseline;
                     this.promptTextRenderer.height = this.actualHeight - this.promptTextRenderer.y - this._paddingBottom;
                  }
                  if(this.currentIcon)
                  {
                     this.currentIcon.y = this._paddingTop;
                  }
                  break;
               case "top":
                  this.textEditor.y = this._paddingTop + biggerBaseline - this.textEditor.baseline;
                  if(this.promptTextRenderer)
                  {
                     this.promptTextRenderer.y = this._paddingTop + biggerBaseline - promptBaseline;
                  }
                  if(this.currentIcon)
                  {
                     this.currentIcon.y = this._paddingTop;
                  }
                  break;
               case "bottom":
                  this.textEditor.y = this.actualHeight - this._paddingBottom - biggerHeight + biggerBaseline - this.textEditor.baseline;
                  if(this.promptTextRenderer)
                  {
                     this.promptTextRenderer.y = this.actualHeight - this._paddingBottom - biggerHeight + biggerBaseline - promptBaseline;
                  }
                  if(this.currentIcon)
                  {
                     this.currentIcon.y = this.actualHeight - this._paddingBottom - this.currentIcon.height;
                  }
                  break;
               default:
                  this.textEditor.y = biggerBaseline - this.textEditor.baseline + this._paddingTop + Math.round((this.actualHeight - this._paddingTop - this._paddingBottom - biggerHeight) / 2);
                  if(this.promptTextRenderer)
                  {
                     this.promptTextRenderer.y = biggerBaseline - promptBaseline + this._paddingTop + Math.round((this.actualHeight - this._paddingTop - this._paddingBottom - biggerHeight) / 2);
                  }
                  if(this.currentIcon)
                  {
                     this.currentIcon.y = this._paddingTop + Math.round((this.actualHeight - this._paddingTop - this._paddingBottom - this.currentIcon.height) / 2);
                  }
            }
         }
      }
      
      protected function setFocusOnTextEditorWithTouch(touch:Touch) : void
      {
         if(!this.isFocusEnabled)
         {
            return;
         }
         var point:Point = Pool.getPoint();
         touch.getLocation(this.stage,point);
         var isInBounds:Boolean = this.contains(this.stage.hitTest(point));
         if((this._hasFocus || isInBounds) && !this._textEditorHasFocus)
         {
            this.textEditor.globalToLocal(point,point);
            this._isWaitingToSetFocus = false;
            this.textEditor.setFocus(point);
         }
         Pool.putPoint(point);
      }
      
      protected function refreshState() : void
      {
         if(this._isEnabled)
         {
            if(this._textEditorHasFocus || this._hasFocus)
            {
               this.changeState("focused");
            }
            else if(this._errorString !== null)
            {
               this.changeState("error");
            }
            else
            {
               this.changeState("enabled");
            }
         }
         else
         {
            this.changeState("disabled");
         }
      }
      
      protected function refreshErrorCallout() : void
      {
         if(this._textEditorHasFocus && this.callout === null && this._errorString !== null && this._errorString.length > 0)
         {
            this.createErrorCallout();
         }
         else if(this.callout !== null && (!this._textEditorHasFocus || this._errorString === null || this._errorString.length == 0))
         {
            this.callout.removeFromParent(true);
            this.callout = null;
         }
         if(this.callout !== null)
         {
            this.callout.text = this._errorString;
         }
      }
      
      protected function childProperties_onChange(proxy:PropertyProxy, name:Object) : void
      {
         this.invalidate("styles");
      }
      
      protected function textInput_removedFromStageHandler(event:Event) : void
      {
         if(!this._focusManager && this._textEditorHasFocus)
         {
            this.clearFocus();
         }
         this._textEditorHasFocus = false;
         this._isWaitingToSetFocus = false;
         this._touchPointID = -1;
         if(Mouse.supportsNativeCursor && this._oldMouseCursor)
         {
            Mouse.cursor = this._oldMouseCursor;
            this._oldMouseCursor = null;
         }
      }
      
      protected function textInput_touchHandler(event:TouchEvent) : void
      {
         var touch:Touch = null;
         var point:Point = null;
         var isInBounds:Boolean = false;
         if(!this._isEnabled)
         {
            this._touchPointID = -1;
            return;
         }
         if(this._touchPointID >= 0)
         {
            touch = event.getTouch(this,"ended",this._touchPointID);
            if(!touch)
            {
               return;
            }
            point = Pool.getPoint();
            touch.getLocation(this.stage,point);
            isInBounds = this.contains(this.stage.hitTest(point));
            Pool.putPoint(point);
            if(!isInBounds)
            {
               if(Mouse.supportsNativeCursor && this._oldMouseCursor)
               {
                  Mouse.cursor = this._oldMouseCursor;
                  this._oldMouseCursor = null;
               }
            }
            this._touchPointID = -1;
            if(this.textEditor.setTouchFocusOnEndedPhase)
            {
               this.setFocusOnTextEditorWithTouch(touch);
            }
         }
         else
         {
            touch = event.getTouch(this,"began");
            if(touch)
            {
               this._touchPointID = touch.id;
               if(!this.textEditor.setTouchFocusOnEndedPhase)
               {
                  this.setFocusOnTextEditorWithTouch(touch);
               }
               return;
            }
            touch = event.getTouch(this,"hover");
            if(touch)
            {
               if((this._isEditable || this._isSelectable) && Mouse.supportsNativeCursor && !this._oldMouseCursor)
               {
                  this._oldMouseCursor = Mouse.cursor;
                  Mouse.cursor = "ibeam";
               }
               return;
            }
            if(Mouse.supportsNativeCursor && this._oldMouseCursor)
            {
               Mouse.cursor = this._oldMouseCursor;
               this._oldMouseCursor = null;
            }
         }
      }
      
      override protected function focusInHandler(event:Event) : void
      {
         if(!this._focusManager)
         {
            return;
         }
         super.focusInHandler(event);
         this.refreshState();
         this.setFocus();
      }
      
      override protected function focusOutHandler(event:Event) : void
      {
         if(!this._focusManager)
         {
            return;
         }
         super.focusOutHandler(event);
         this.refreshState();
         this.textEditor.clearFocus();
      }
      
      protected function textEditor_changeHandler(event:Event) : void
      {
         if(this._ignoreTextChanges)
         {
            return;
         }
         this.text = this.textEditor.text;
      }
      
      protected function textEditor_enterHandler(event:Event) : void
      {
         this.dispatchEventWith("enter");
      }
      
      protected function textEditor_focusInHandler(event:Event) : void
      {
         if(!this.visible)
         {
            this.textEditor.clearFocus();
            return;
         }
         this._textEditorHasFocus = true;
         this.refreshState();
         this.refreshErrorCallout();
         if(this._focusManager !== null && this.isFocusEnabled)
         {
            if(this._focusManager.focus !== this)
            {
               this._focusManager.focus = this;
            }
         }
         else
         {
            this.dispatchEventWith("focusIn");
         }
      }
      
      protected function textEditor_focusOutHandler(event:Event) : void
      {
         this._textEditorHasFocus = false;
         this.refreshState();
         this.refreshErrorCallout();
         if(this._focusManager !== null && this.isFocusEnabled)
         {
            if(this._focusManager.focus === this)
            {
               this._focusManager.focus = null;
            }
         }
         else
         {
            this.dispatchEventWith("focusOut");
         }
      }
      
      protected function fontStyles_changeHandler(event:Event) : void
      {
         this.invalidate("styles");
      }
   }
}

