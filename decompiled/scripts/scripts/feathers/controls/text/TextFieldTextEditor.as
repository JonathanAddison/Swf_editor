package feathers.controls.text
{
   import feathers.core.BaseTextEditor;
   import feathers.core.FocusManager;
   import feathers.core.IFeathersControl;
   import feathers.core.INativeFocusOwner;
   import feathers.core.ITextEditor;
   import feathers.skins.IStyleProvider;
   import feathers.utils.geom.matrixToRotation;
   import feathers.utils.geom.matrixToScaleX;
   import feathers.utils.geom.matrixToScaleY;
   import flash.display.BitmapData;
   import flash.display.Stage;
   import flash.events.Event;
   import flash.events.FocusEvent;
   import flash.events.KeyboardEvent;
   import flash.events.SoftKeyboardEvent;
   import flash.geom.Matrix;
   import flash.geom.Matrix3D;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.geom.Vector3D;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import starling.core.Starling;
   import starling.display.DisplayObject;
   import starling.display.Image;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   import starling.rendering.Painter;
   import starling.text.TextFormat;
   import starling.textures.ConcreteTexture;
   import starling.textures.Texture;
   import starling.utils.MathUtil;
   import starling.utils.MatrixUtil;
   import starling.utils.Pool;
   import starling.utils.SystemUtil;
   
   public class TextFieldTextEditor extends BaseTextEditor implements ITextEditor, INativeFocusOwner
   {
      
      public static var globalStyleProvider:IStyleProvider;
      
      protected var textField:TextField;
      
      protected var textSnapshot:Image;
      
      protected var measureTextField:TextField;
      
      protected var _snapshotWidth:int = 0;
      
      protected var _snapshotHeight:int = 0;
      
      protected var _textFieldSnapshotClipRect:Rectangle = new Rectangle();
      
      protected var _textFieldOffsetX:Number = 0;
      
      protected var _textFieldOffsetY:Number = 0;
      
      protected var _lastGlobalScaleX:Number = 0;
      
      protected var _lastGlobalScaleY:Number = 0;
      
      protected var _needsTextureUpdate:Boolean = false;
      
      protected var _needsNewTexture:Boolean = false;
      
      protected var _previousStarlingTextFormat:starling.text.TextFormat;
      
      protected var _currentStarlingTextFormat:starling.text.TextFormat;
      
      protected var _previousTextFormat:flash.text.TextFormat;
      
      protected var _currentTextFormat:flash.text.TextFormat;
      
      protected var _textFormatForState:Object;
      
      protected var _fontStylesTextFormat:flash.text.TextFormat;
      
      protected var _textFormat:flash.text.TextFormat;
      
      protected var _disabledTextFormat:flash.text.TextFormat;
      
      protected var _embedFonts:Boolean = false;
      
      protected var _wordWrap:Boolean = false;
      
      protected var _multiline:Boolean = false;
      
      protected var _isHTML:Boolean = false;
      
      protected var _alwaysShowSelection:Boolean = false;
      
      protected var _displayAsPassword:Boolean = false;
      
      protected var _maxChars:int = 0;
      
      protected var _restrict:String;
      
      protected var _isEditable:Boolean = true;
      
      protected var _isSelectable:Boolean = true;
      
      private var _antiAliasType:String = "advanced";
      
      private var _gridFitType:String = "pixel";
      
      private var _sharpness:Number = 0;
      
      private var _thickness:Number = 0;
      
      private var _background:Boolean = false;
      
      private var _backgroundColor:uint = 16777215;
      
      private var _border:Boolean = false;
      
      private var _borderColor:uint = 0;
      
      protected var _useGutter:Boolean = false;
      
      protected var _textFieldHasFocus:Boolean = false;
      
      protected var _isWaitingToSetFocus:Boolean = false;
      
      protected var _pendingSelectionBeginIndex:int = -1;
      
      protected var _pendingSelectionEndIndex:int = -1;
      
      protected var _maintainTouchFocus:Boolean = false;
      
      protected var _updateSnapshotOnScaleChange:Boolean = false;
      
      protected var _useSnapshotDelayWorkaround:Boolean = false;
      
      protected var _softKeyboard:String = "default";
      
      protected var _resetScrollOnFocusOut:Boolean = true;
      
      public function TextFieldTextEditor()
      {
         super();
         this.isQuickHitAreaEnabled = true;
         this.addEventListener("addedToStage",textEditor_addedToStageHandler);
         this.addEventListener("removedFromStage",textEditor_removedFromStageHandler);
      }
      
      override protected function get defaultStyleProvider() : IStyleProvider
      {
         return globalStyleProvider;
      }
      
      public function get nativeFocus() : Object
      {
         return this.textField;
      }
      
      public function get baseline() : Number
      {
         if(!this.textField)
         {
            return 0;
         }
         var gutterDimensionsOffset:Number = 0;
         if(this._useGutter || this._border)
         {
            gutterDimensionsOffset = 2;
         }
         return gutterDimensionsOffset + this.textField.getLineMetrics(0).ascent;
      }
      
      public function get currentTextFormat() : flash.text.TextFormat
      {
         return this._currentTextFormat;
      }
      
      public function get textFormat() : flash.text.TextFormat
      {
         return this._textFormat;
      }
      
      public function set textFormat(value:flash.text.TextFormat) : void
      {
         if(this._textFormat == value)
         {
            return;
         }
         this._textFormat = value;
         this._previousTextFormat = null;
         this.invalidate("styles");
      }
      
      public function get disabledTextFormat() : flash.text.TextFormat
      {
         return this._disabledTextFormat;
      }
      
      public function set disabledTextFormat(value:flash.text.TextFormat) : void
      {
         if(this._disabledTextFormat == value)
         {
            return;
         }
         this._disabledTextFormat = value;
         this.invalidate("styles");
      }
      
      public function get embedFonts() : Boolean
      {
         return this._embedFonts;
      }
      
      public function set embedFonts(value:Boolean) : void
      {
         if(this._embedFonts == value)
         {
            return;
         }
         this._embedFonts = value;
         this.invalidate("styles");
      }
      
      public function get wordWrap() : Boolean
      {
         return this._wordWrap;
      }
      
      public function set wordWrap(value:Boolean) : void
      {
         if(this._wordWrap == value)
         {
            return;
         }
         this._wordWrap = value;
         this.invalidate("styles");
      }
      
      public function get multiline() : Boolean
      {
         return this._multiline;
      }
      
      public function set multiline(value:Boolean) : void
      {
         if(this._multiline == value)
         {
            return;
         }
         this._multiline = value;
         this.invalidate("styles");
      }
      
      public function get isHTML() : Boolean
      {
         return this._isHTML;
      }
      
      public function set isHTML(value:Boolean) : void
      {
         if(this._isHTML == value)
         {
            return;
         }
         this._isHTML = value;
         this.invalidate("data");
      }
      
      public function get alwaysShowSelection() : Boolean
      {
         return this._alwaysShowSelection;
      }
      
      public function set alwaysShowSelection(value:Boolean) : void
      {
         if(this._alwaysShowSelection == value)
         {
            return;
         }
         this._alwaysShowSelection = value;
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
      
      public function get antiAliasType() : String
      {
         return this._antiAliasType;
      }
      
      public function set antiAliasType(value:String) : void
      {
         if(this._antiAliasType == value)
         {
            return;
         }
         this._antiAliasType = value;
         this.invalidate("styles");
      }
      
      public function get gridFitType() : String
      {
         return this._gridFitType;
      }
      
      public function set gridFitType(value:String) : void
      {
         if(this._gridFitType == value)
         {
            return;
         }
         this._gridFitType = value;
         this.invalidate("styles");
      }
      
      public function get sharpness() : Number
      {
         return this._sharpness;
      }
      
      public function set sharpness(value:Number) : void
      {
         if(this._sharpness == value)
         {
            return;
         }
         this._sharpness = value;
         this.invalidate("data");
      }
      
      public function get thickness() : Number
      {
         return this._thickness;
      }
      
      public function set thickness(value:Number) : void
      {
         if(this._thickness == value)
         {
            return;
         }
         this._thickness = value;
         this.invalidate("data");
      }
      
      public function get background() : Boolean
      {
         return this._background;
      }
      
      public function set background(value:Boolean) : void
      {
         if(this._background == value)
         {
            return;
         }
         this._background = value;
         this.invalidate("styles");
      }
      
      public function get backgroundColor() : uint
      {
         return this._backgroundColor;
      }
      
      public function set backgroundColor(value:uint) : void
      {
         if(this._backgroundColor == value)
         {
            return;
         }
         this._backgroundColor = value;
         this.invalidate("styles");
      }
      
      public function get border() : Boolean
      {
         return this._border;
      }
      
      public function set border(value:Boolean) : void
      {
         if(this._border == value)
         {
            return;
         }
         this._border = value;
         this.invalidate("styles");
      }
      
      public function get borderColor() : uint
      {
         return this._borderColor;
      }
      
      public function set borderColor(value:uint) : void
      {
         if(this._borderColor == value)
         {
            return;
         }
         this._borderColor = value;
         this.invalidate("styles");
      }
      
      public function get useGutter() : Boolean
      {
         return this._useGutter || this._border;
      }
      
      public function set useGutter(value:Boolean) : void
      {
         if(this._useGutter == value)
         {
            return;
         }
         this._useGutter = value;
         this.invalidate("styles");
      }
      
      public function get setTouchFocusOnEndedPhase() : Boolean
      {
         return false;
      }
      
      public function get selectionBeginIndex() : int
      {
         if(this._pendingSelectionBeginIndex >= 0)
         {
            return this._pendingSelectionBeginIndex;
         }
         if(this.textField)
         {
            return this.textField.selectionBeginIndex;
         }
         return 0;
      }
      
      public function get selectionEndIndex() : int
      {
         if(this._pendingSelectionEndIndex >= 0)
         {
            return this._pendingSelectionEndIndex;
         }
         if(this.textField)
         {
            return this.textField.selectionEndIndex;
         }
         return 0;
      }
      
      override public function get maintainTouchFocus() : Boolean
      {
         return this._maintainTouchFocus;
      }
      
      public function set maintainTouchFocus(value:Boolean) : void
      {
         this._maintainTouchFocus = value;
      }
      
      public function get updateSnapshotOnScaleChange() : Boolean
      {
         return this._updateSnapshotOnScaleChange;
      }
      
      public function set updateSnapshotOnScaleChange(value:Boolean) : void
      {
         if(this._updateSnapshotOnScaleChange == value)
         {
            return;
         }
         this._updateSnapshotOnScaleChange = value;
         this.invalidate("data");
      }
      
      public function get useSnapshotDelayWorkaround() : Boolean
      {
         return this._useSnapshotDelayWorkaround;
      }
      
      public function set useSnapshotDelayWorkaround(value:Boolean) : void
      {
         if(this._useSnapshotDelayWorkaround == value)
         {
            return;
         }
         this._useSnapshotDelayWorkaround = value;
         this.invalidate("data");
      }
      
      public function get softKeyboard() : String
      {
         return this._softKeyboard;
      }
      
      public function set softKeyboard(value:String) : void
      {
         if(this._softKeyboard === value)
         {
            return;
         }
         this._softKeyboard = value;
         this.invalidate("styles");
      }
      
      public function get resetScrollOnFocusOut() : Boolean
      {
         return this._resetScrollOnFocusOut;
      }
      
      public function set resetScrollOnFocusOut(value:Boolean) : void
      {
         this._resetScrollOnFocusOut = value;
      }
      
      override public function dispose() : void
      {
         if(this.textSnapshot)
         {
            this.textSnapshot.texture.dispose();
            this.removeChild(this.textSnapshot,true);
            this.textSnapshot = null;
         }
         if(this.textField)
         {
            if(this.textField.parent)
            {
               this.textField.parent.removeChild(this.textField);
            }
            this.textField.removeEventListener("change",textField_changeHandler);
            this.textField.removeEventListener("focusIn",textField_focusInHandler);
            this.textField.removeEventListener("focusOut",textField_focusOutHandler);
            this.textField.removeEventListener("keyDown",textField_keyDownHandler);
            this.textField.removeEventListener("softKeyboardActivating",textField_softKeyboardActivatingHandler);
            this.textField.removeEventListener("softKeyboardActivate",textField_softKeyboardActivateHandler);
            this.textField.removeEventListener("softKeyboardDeactivate",textField_softKeyboardDeactivateHandler);
         }
         this.textField = null;
         this.measureTextField = null;
         this.stateContext = null;
         super.dispose();
      }
      
      override public function render(painter:Painter) : void
      {
         var matrix:Matrix = null;
         if(this.textSnapshot !== null && this._updateSnapshotOnScaleChange)
         {
            matrix = Pool.getMatrix();
            this.getTransformationMatrix(this.stage,matrix);
            if(matrixToScaleX(matrix) != this._lastGlobalScaleX || matrixToScaleY(matrix) != this._lastGlobalScaleY)
            {
               this.invalidate("size");
               this.validate();
            }
            Pool.putMatrix(matrix);
         }
         if(this._needsTextureUpdate)
         {
            this._needsTextureUpdate = false;
            if(this._useSnapshotDelayWorkaround)
            {
               this.addEventListener("enterFrame",refreshSnapshot_enterFrameHandler);
            }
            else
            {
               this.refreshSnapshot();
            }
            this.positionSnapshot();
         }
         if(this.textField && this.textField.visible)
         {
            this.transformTextField();
         }
         super.render(painter);
      }
      
      public function setFocus(position:Point = null) : void
      {
         var starling:Starling = null;
         var nativeScaleFactor:Number = NaN;
         var scaleFactor:Number = NaN;
         var scaleX:Number = NaN;
         var scaleY:Number = NaN;
         var gutterPositionOffset:Number = NaN;
         var positionX:Number = NaN;
         var positionY:Number = NaN;
         var maxPositionX:Number = NaN;
         var maxPositionY:Number = NaN;
         var lineIndex:int = 0;
         var bounds:Rectangle = null;
         var boundsX:Number = NaN;
         if(this.textField !== null)
         {
            starling = this.stage !== null ? this.stage.starling : Starling.current;
            if(this.textField.parent === null)
            {
               starling.nativeStage.addChild(this.textField);
            }
            if(position !== null)
            {
               nativeScaleFactor = 1;
               if(starling.supportHighResolutions)
               {
                  nativeScaleFactor = starling.nativeStage.contentsScaleFactor;
               }
               scaleFactor = starling.contentScaleFactor / nativeScaleFactor;
               scaleX = this.textField.scaleX;
               scaleY = this.textField.scaleY;
               gutterPositionOffset = 2;
               if(this._useGutter || this._border)
               {
                  gutterPositionOffset = 0;
               }
               positionX = position.x + gutterPositionOffset;
               positionY = position.y + gutterPositionOffset;
               if(positionX < gutterPositionOffset)
               {
                  positionX = gutterPositionOffset;
               }
               else
               {
                  maxPositionX = this.textField.width / scaleX - gutterPositionOffset;
                  if(positionX > maxPositionX)
                  {
                     positionX = maxPositionX;
                  }
               }
               if(positionY < gutterPositionOffset)
               {
                  positionY = gutterPositionOffset;
               }
               else
               {
                  maxPositionY = this.textField.height / scaleY - gutterPositionOffset;
                  if(positionY > maxPositionY)
                  {
                     positionY = maxPositionY;
                  }
               }
               this._pendingSelectionBeginIndex = this.getSelectionIndexAtPoint(positionX,positionY);
               if(this._pendingSelectionBeginIndex < 0)
               {
                  if(this._multiline)
                  {
                     lineIndex = this.textField.getLineIndexAtPoint(this.textField.width / 2 / scaleX,positionY);
                     try
                     {
                        this._pendingSelectionBeginIndex = this.textField.getLineOffset(lineIndex) + this.textField.getLineLength(lineIndex);
                        if(this._pendingSelectionBeginIndex != this._text.length)
                        {
                           this._pendingSelectionBeginIndex--;
                        }
                     }
                     catch(error:Error)
                     {
                        this._pendingSelectionBeginIndex = this._text.length;
                     }
                  }
                  else
                  {
                     this._pendingSelectionBeginIndex = this.getSelectionIndexAtPoint(positionX,this.textField.getLineMetrics(0).ascent / 2);
                     if(this._pendingSelectionBeginIndex < 0)
                     {
                        this._pendingSelectionBeginIndex = this._text.length;
                     }
                  }
               }
               else
               {
                  bounds = this.textField.getCharBoundaries(this._pendingSelectionBeginIndex);
                  if(bounds)
                  {
                     boundsX = bounds.x;
                     if(bounds && boundsX + bounds.width - positionX < positionX - boundsX)
                     {
                        this._pendingSelectionBeginIndex++;
                     }
                  }
               }
               this._pendingSelectionEndIndex = this._pendingSelectionBeginIndex;
            }
            else
            {
               this._pendingSelectionBeginIndex = this._pendingSelectionEndIndex = -1;
            }
            if(!FocusManager.isEnabledForStage(this.stage))
            {
               starling.nativeStage.focus = this.textField;
            }
            this.textField.requestSoftKeyboard();
            if(this._textFieldHasFocus)
            {
               this.invalidate("selected");
            }
         }
         else
         {
            this._isWaitingToSetFocus = true;
         }
      }
      
      public function clearFocus() : void
      {
         if(!this._textFieldHasFocus)
         {
            return;
         }
         var starling:Starling = this.stage !== null ? this.stage.starling : Starling.current;
         var nativeStage:Stage = starling.nativeStage;
         if(nativeStage.focus === this.textField)
         {
            nativeStage.focus = null;
         }
      }
      
      public function selectRange(beginIndex:int, endIndex:int) : void
      {
         if(!this._isEditable && !this._isSelectable)
         {
            return;
         }
         if(this.textField)
         {
            if(!this._isValidating)
            {
               this.validate();
            }
            this.textField.setSelection(beginIndex,endIndex);
         }
         else
         {
            this._pendingSelectionBeginIndex = beginIndex;
            this._pendingSelectionEndIndex = endIndex;
         }
      }
      
      public function measureText(result:Point = null) : Point
      {
         if(!result)
         {
            result = new Point();
         }
         var needsWidth:Boolean = this._explicitWidth !== this._explicitWidth;
         var needsHeight:Boolean = this._explicitHeight !== this._explicitHeight;
         if(!needsWidth && !needsHeight)
         {
            result.x = this._explicitWidth;
            result.y = this._explicitHeight;
            return result;
         }
         if(!this._isInitialized)
         {
            this.initializeNow();
         }
         this.commit();
         return this.measure(result);
      }
      
      public function getTextFormatForState(state:String) : flash.text.TextFormat
      {
         if(this._textFormatForState === null)
         {
            return null;
         }
         return flash.text.TextFormat(this._textFormatForState[state]);
      }
      
      public function setTextFormatForState(state:String, textFormat:flash.text.TextFormat) : void
      {
         if(textFormat)
         {
            if(!this._textFormatForState)
            {
               this._textFormatForState = {};
            }
            this._textFormatForState[state] = textFormat;
         }
         else
         {
            delete this._textFormatForState[state];
         }
         if(this._stateContext && this._stateContext.currentState === state)
         {
            this.invalidate("state");
         }
      }
      
      override protected function initialize() : void
      {
         this.textField = new TextField();
         this.textField.tabEnabled = false;
         this.textField.visible = false;
         this.textField.needsSoftKeyboard = true;
         this.textField.addEventListener("change",textField_changeHandler);
         this.textField.addEventListener("focusIn",textField_focusInHandler);
         this.textField.addEventListener("focusOut",textField_focusOutHandler);
         this.textField.addEventListener("mouseFocusChange",textField_mouseFocusChangeHandler);
         this.textField.addEventListener("keyDown",textField_keyDownHandler);
         this.textField.addEventListener("softKeyboardActivating",textField_softKeyboardActivatingHandler);
         this.textField.addEventListener("softKeyboardActivate",textField_softKeyboardActivateHandler);
         this.textField.addEventListener("softKeyboardDeactivate",textField_softKeyboardDeactivateHandler);
         this.measureTextField = new TextField();
         this.measureTextField.autoSize = "left";
         this.measureTextField.selectable = false;
         this.measureTextField.tabEnabled = false;
         this.measureTextField.mouseWheelEnabled = false;
         this.measureTextField.mouseEnabled = false;
      }
      
      override protected function draw() : void
      {
         var sizeInvalid:Boolean = this.isInvalid("size");
         this.commit();
         sizeInvalid = this.autoSizeIfNeeded() || sizeInvalid;
         this.layout(sizeInvalid);
      }
      
      protected function commit() : void
      {
         var stylesInvalid:Boolean = this.isInvalid("styles");
         var dataInvalid:Boolean = this.isInvalid("data");
         var stateInvalid:Boolean = this.isInvalid("state");
         if(dataInvalid || stylesInvalid || stateInvalid)
         {
            this.refreshTextFormat();
            this.commitStylesAndData(this.textField);
         }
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
         var point:Point = Pool.getPoint();
         this.measure(point);
         var result:Boolean = this.saveMeasurements(point.x,point.y,point.x,point.y);
         Pool.putPoint(point);
         return result;
      }
      
      protected function measure(result:Point = null) : Point
      {
         if(!result)
         {
            result = new Point();
         }
         var needsWidth:Boolean = this._explicitWidth !== this._explicitWidth;
         var needsHeight:Boolean = this._explicitHeight !== this._explicitHeight;
         if(!needsWidth && !needsHeight)
         {
            result.x = this._explicitWidth;
            result.y = this._explicitHeight;
            return result;
         }
         this.commitStylesAndData(this.measureTextField);
         var gutterDimensionsOffset:Number = 4;
         if(this._useGutter || this._border)
         {
            gutterDimensionsOffset = 0;
         }
         var newWidth:Number = this._explicitWidth;
         if(needsWidth)
         {
            this.measureTextField.wordWrap = false;
            newWidth = this.measureTextField.width - gutterDimensionsOffset;
            if(newWidth < this._explicitMinWidth)
            {
               newWidth = this._explicitMinWidth;
            }
            else if(newWidth > this._explicitMaxWidth)
            {
               newWidth = this._explicitMaxWidth;
            }
         }
         var newHeight:Number = this._explicitHeight;
         if(needsHeight)
         {
            this.measureTextField.wordWrap = this._wordWrap;
            this.measureTextField.width = newWidth + gutterDimensionsOffset;
            newHeight = this.measureTextField.height - gutterDimensionsOffset;
            if(this._useGutter || this._border)
            {
               newHeight += 4;
            }
            if(newHeight < this._explicitMinHeight)
            {
               newHeight = this._explicitMinHeight;
            }
            else if(newHeight > this._explicitMaxHeight)
            {
               newHeight = this._explicitMaxHeight;
            }
         }
         result.x = newWidth;
         result.y = newHeight;
         return result;
      }
      
      protected function commitStylesAndData(textField:TextField) : void
      {
         textField.antiAliasType = this._antiAliasType;
         textField.background = this._background;
         textField.backgroundColor = this._backgroundColor;
         textField.border = this._border;
         textField.borderColor = this._borderColor;
         textField.gridFitType = this._gridFitType;
         textField.sharpness = this._sharpness;
         textField.thickness = this._thickness;
         textField.maxChars = this._maxChars;
         textField.restrict = this._restrict;
         textField.alwaysShowSelection = this._alwaysShowSelection;
         textField.displayAsPassword = this._displayAsPassword;
         textField.wordWrap = this._wordWrap;
         textField.multiline = this._multiline;
         if("softKeyboard" in textField)
         {
            textField["softKeyboard"] = this._softKeyboard;
         }
         if(!this._embedFonts && this._currentTextFormat === this._fontStylesTextFormat)
         {
            textField.embedFonts = SystemUtil.isEmbeddedFont(this._currentTextFormat.font,this._currentTextFormat.bold,this._currentTextFormat.italic,"embedded");
         }
         else
         {
            textField.embedFonts = this._embedFonts;
         }
         textField.type = this._isEditable ? "input" : "dynamic";
         textField.selectable = this._isEnabled && (this._isEditable || this._isSelectable);
         var isFormatDifferent:Boolean = false;
         if(textField === this.textField)
         {
            if(this._currentTextFormat === this._fontStylesTextFormat)
            {
               isFormatDifferent = this._previousStarlingTextFormat !== this._currentStarlingTextFormat;
            }
            else
            {
               isFormatDifferent = this._previousTextFormat !== this._currentTextFormat;
            }
            this._previousStarlingTextFormat = this._currentStarlingTextFormat;
            this._previousTextFormat = this._currentTextFormat;
         }
         else
         {
            isFormatDifferent = true;
         }
         textField.defaultTextFormat = this._currentTextFormat;
         if(this._isHTML)
         {
            if(isFormatDifferent || textField.htmlText != this._text)
            {
               if(textField == this.textField && this._pendingSelectionBeginIndex < 0)
               {
                  this._pendingSelectionBeginIndex = this.textField.selectionBeginIndex;
                  this._pendingSelectionEndIndex = this.textField.selectionEndIndex;
               }
               textField.htmlText = this._text;
            }
         }
         else if(isFormatDifferent || textField.text != this._text)
         {
            if(textField == this.textField && this._pendingSelectionBeginIndex < 0)
            {
               this._pendingSelectionBeginIndex = this.textField.selectionBeginIndex;
               this._pendingSelectionEndIndex = this.textField.selectionEndIndex;
            }
            textField.text = this._text;
         }
      }
      
      protected function refreshTextFormat() : void
      {
         var textFormat:flash.text.TextFormat = null;
         var currentState:String = null;
         if(this._stateContext !== null)
         {
            if(this._textFormatForState !== null)
            {
               currentState = this._stateContext.currentState;
               if(currentState in this._textFormatForState)
               {
                  textFormat = flash.text.TextFormat(this._textFormatForState[currentState]);
               }
            }
            if(textFormat === null && this._disabledTextFormat !== null && this._stateContext is IFeathersControl && !IFeathersControl(this._stateContext).isEnabled)
            {
               textFormat = this._disabledTextFormat;
            }
         }
         else if(!this._isEnabled && this._disabledTextFormat !== null)
         {
            textFormat = this._disabledTextFormat;
         }
         if(textFormat === null)
         {
            textFormat = this._textFormat;
         }
         if(textFormat === null)
         {
            textFormat = this.getTextFormatFromFontStyles();
         }
         this._currentTextFormat = textFormat;
      }
      
      protected function getTextFormatFromFontStyles() : flash.text.TextFormat
      {
         if(this.isInvalid("styles") || this.isInvalid("state"))
         {
            if(this._fontStyles !== null)
            {
               this._currentStarlingTextFormat = this._fontStyles.getTextFormatForTarget(this);
            }
            else
            {
               this._currentStarlingTextFormat = null;
            }
            if(this._currentStarlingTextFormat !== null)
            {
               this._fontStylesTextFormat = this._currentStarlingTextFormat.toNativeFormat(this._fontStylesTextFormat);
            }
            else if(this._fontStylesTextFormat === null)
            {
               this._fontStylesTextFormat = new flash.text.TextFormat();
            }
         }
         return this._fontStylesTextFormat;
      }
      
      protected function getVerticalAlignment() : String
      {
         var format:starling.text.TextFormat = null;
         var verticalAlign:String = null;
         if(this._fontStyles !== null)
         {
            format = this._fontStyles.getTextFormatForTarget(this);
            if(format !== null)
            {
               verticalAlign = format.verticalAlign;
            }
         }
         if(verticalAlign === null)
         {
            verticalAlign = "top";
         }
         return verticalAlign;
      }
      
      protected function getVerticalAlignmentOffsetY() : Number
      {
         var verticalAlign:String = this.getVerticalAlignment();
         var textFieldTextHeight:Number = this.textField.textHeight;
         if(textFieldTextHeight > this.actualHeight)
         {
            return 0;
         }
         if(verticalAlign === "bottom")
         {
            return this.actualHeight - textFieldTextHeight;
         }
         if(verticalAlign === "center")
         {
            return (this.actualHeight - textFieldTextHeight) / 2;
         }
         return 0;
      }
      
      protected function layout(sizeInvalid:Boolean) : void
      {
         var stylesInvalid:Boolean = this.isInvalid("styles");
         var dataInvalid:Boolean = this.isInvalid("data");
         var stateInvalid:Boolean = this.isInvalid("state");
         if(sizeInvalid)
         {
            this.refreshSnapshotParameters();
            this.refreshTextFieldSize();
            this.transformTextField();
            this.positionSnapshot();
         }
         this.checkIfNewSnapshotIsNeeded();
         if(!this._textFieldHasFocus && (sizeInvalid || stylesInvalid || dataInvalid || stateInvalid || this._needsNewTexture))
         {
            this._needsTextureUpdate = true;
            this.setRequiresRedraw();
         }
         this.doPendingActions();
      }
      
      protected function getSelectionIndexAtPoint(pointX:Number, pointY:Number) : int
      {
         return this.textField.getCharIndexAtPoint(pointX,pointY);
      }
      
      protected function refreshTextFieldSize() : void
      {
         var gutterDimensionsOffset:Number = 4;
         if(this._useGutter || this._border)
         {
            gutterDimensionsOffset = 0;
         }
         this.textField.width = this.actualWidth + gutterDimensionsOffset;
         this.textField.height = this.actualHeight + gutterDimensionsOffset;
      }
      
      protected function refreshSnapshotParameters() : void
      {
         var matrix:Matrix = null;
         this._textFieldOffsetX = 0;
         this._textFieldOffsetY = 0;
         this._textFieldSnapshotClipRect.x = 0;
         this._textFieldSnapshotClipRect.y = 0;
         var starling:Starling = this.stage !== null ? this.stage.starling : Starling.current;
         var scaleFactor:Number = starling.contentScaleFactor;
         var clipWidth:Number = this.actualWidth * scaleFactor;
         if(this._updateSnapshotOnScaleChange)
         {
            matrix = Pool.getMatrix();
            this.getTransformationMatrix(this.stage,matrix);
            clipWidth *= matrixToScaleX(matrix);
         }
         if(clipWidth < 0)
         {
            clipWidth = 0;
         }
         var clipHeight:Number = this.actualHeight * scaleFactor;
         if(this._updateSnapshotOnScaleChange)
         {
            clipHeight *= matrixToScaleY(matrix);
            Pool.putMatrix(matrix);
         }
         if(clipHeight < 0)
         {
            clipHeight = 0;
         }
         this._textFieldSnapshotClipRect.width = clipWidth;
         this._textFieldSnapshotClipRect.height = clipHeight;
      }
      
      protected function transformTextField() : void
      {
         var matrix3D:Matrix3D = null;
         var point3D:Vector3D = null;
         var matrix:Matrix = Pool.getMatrix();
         var point:Point = Pool.getPoint();
         this.getTransformationMatrix(this.stage,matrix);
         var globalScaleX:Number = matrixToScaleX(matrix);
         var globalScaleY:Number = matrixToScaleY(matrix);
         var smallerGlobalScale:Number = globalScaleX;
         if(globalScaleY < smallerGlobalScale)
         {
            smallerGlobalScale = globalScaleY;
         }
         var starling:Starling = this.stage !== null ? this.stage.starling : Starling.current;
         var nativeScaleFactor:Number = 1;
         if(starling.supportHighResolutions)
         {
            nativeScaleFactor = starling.nativeStage.contentsScaleFactor;
         }
         var scaleFactor:Number = starling.contentScaleFactor / nativeScaleFactor;
         var gutterPositionOffset:Number = 0;
         if(!this._useGutter || this._border)
         {
            gutterPositionOffset = 2 * smallerGlobalScale;
         }
         var verticalAlignOffsetY:Number = this.getVerticalAlignmentOffsetY();
         if(this.is3D)
         {
            matrix3D = Pool.getMatrix3D();
            point3D = Pool.getPoint3D();
            this.getTransformationMatrix3D(this.stage,matrix3D);
            MatrixUtil.transformCoords3D(matrix3D,-gutterPositionOffset,-gutterPositionOffset + verticalAlignOffsetY,0,point3D);
            point.setTo(point3D.x,point3D.y);
            Pool.putPoint3D(point3D);
            Pool.putMatrix3D(matrix3D);
         }
         else
         {
            MatrixUtil.transformCoords(matrix,-gutterPositionOffset,-gutterPositionOffset + verticalAlignOffsetY,point);
         }
         var starlingViewPort:Rectangle = starling.viewPort;
         this.textField.x = Math.round(starlingViewPort.x + point.x * scaleFactor);
         this.textField.y = Math.round(starlingViewPort.y + point.y * scaleFactor);
         this.textField.rotation = matrixToRotation(matrix) * 180 / 3.141592653589793;
         this.textField.scaleX = matrixToScaleX(matrix) * scaleFactor;
         this.textField.scaleY = matrixToScaleY(matrix) * scaleFactor;
         Pool.putPoint(point);
         Pool.putMatrix(matrix);
      }
      
      protected function positionSnapshot() : void
      {
         if(!this.textSnapshot)
         {
            return;
         }
         var matrix:Matrix = Pool.getMatrix();
         this.getTransformationMatrix(this.stage,matrix);
         this.textSnapshot.x = Math.round(matrix.tx) - matrix.tx;
         this.textSnapshot.y = Math.round(matrix.ty) - matrix.ty;
         this.textSnapshot.y += this.getVerticalAlignmentOffsetY();
         Pool.putMatrix(matrix);
      }
      
      protected function checkIfNewSnapshotIsNeeded() : void
      {
         var starling:Starling = this.stage !== null ? this.stage.starling : Starling.current;
         var canUseRectangleTexture:Boolean = starling.profile !== "baselineConstrained";
         if(canUseRectangleTexture)
         {
            this._snapshotWidth = this._textFieldSnapshotClipRect.width;
            this._snapshotHeight = this._textFieldSnapshotClipRect.height;
         }
         else
         {
            this._snapshotWidth = MathUtil.getNextPowerOfTwo(this._textFieldSnapshotClipRect.width);
            this._snapshotHeight = MathUtil.getNextPowerOfTwo(this._textFieldSnapshotClipRect.height);
         }
         var textureRoot:ConcreteTexture = this.textSnapshot ? this.textSnapshot.texture.root : null;
         this._needsNewTexture = this._needsNewTexture || !this.textSnapshot || textureRoot !== null && (textureRoot.scale != starling.contentScaleFactor || this._snapshotWidth != textureRoot.nativeWidth || this._snapshotHeight != textureRoot.nativeHeight);
      }
      
      protected function doPendingActions() : void
      {
         var startIndex:int = 0;
         var endIndex:int = 0;
         if(this._isWaitingToSetFocus)
         {
            this._isWaitingToSetFocus = false;
            this.setFocus();
         }
         if(this._pendingSelectionBeginIndex >= 0)
         {
            startIndex = this._pendingSelectionBeginIndex;
            endIndex = this._pendingSelectionEndIndex;
            this._pendingSelectionBeginIndex = -1;
            this._pendingSelectionEndIndex = -1;
            this.selectRange(startIndex,endIndex);
         }
      }
      
      protected function texture_onRestore() : void
      {
         var starling:Starling = this.stage !== null ? this.stage.starling : Starling.current;
         if(this.textSnapshot && this.textSnapshot.texture && this.textSnapshot.texture.scale != starling.contentScaleFactor)
         {
            this.invalidate("size");
         }
         else
         {
            this.refreshSnapshot();
         }
      }
      
      protected function refreshSnapshot() : void
      {
         var globalScaleX:Number = NaN;
         var globalScaleY:Number = NaN;
         var newTexture:Texture = null;
         var existingTexture:Texture = null;
         if(this._snapshotWidth <= 0 || this._snapshotHeight <= 0)
         {
            return;
         }
         var gutterPositionOffset:Number = 2;
         if(this._useGutter || this._border)
         {
            gutterPositionOffset = 0;
         }
         var starling:Starling = this.stage !== null ? this.stage.starling : Starling.current;
         var scaleFactor:Number = starling.contentScaleFactor;
         var matrix:Matrix = Pool.getMatrix();
         if(this._updateSnapshotOnScaleChange)
         {
            this.getTransformationMatrix(this.stage,matrix);
            globalScaleX = matrixToScaleX(matrix);
            globalScaleY = matrixToScaleY(matrix);
         }
         matrix.identity();
         matrix.translate(this._textFieldOffsetX - gutterPositionOffset,this._textFieldOffsetY - gutterPositionOffset);
         matrix.scale(scaleFactor,scaleFactor);
         if(this._updateSnapshotOnScaleChange)
         {
            matrix.scale(globalScaleX,globalScaleY);
         }
         var bitmapData:BitmapData = new BitmapData(this._snapshotWidth,this._snapshotHeight,true,16711935);
         bitmapData.draw(this.textField,matrix,null,null,this._textFieldSnapshotClipRect);
         Pool.putMatrix(matrix);
         if(!this.textSnapshot || this._needsNewTexture)
         {
            newTexture = Texture.empty(bitmapData.width / scaleFactor,bitmapData.height / scaleFactor,true,false,false,scaleFactor);
            newTexture.root.uploadBitmapData(bitmapData);
            newTexture.root.onRestore = texture_onRestore;
         }
         if(!this.textSnapshot)
         {
            this.textSnapshot = new Image(newTexture);
            this.textSnapshot.pixelSnapping = true;
            this.addChild(this.textSnapshot);
         }
         else if(this._needsNewTexture)
         {
            this.textSnapshot.texture.dispose();
            this.textSnapshot.texture = newTexture;
            this.textSnapshot.readjustSize();
         }
         else
         {
            existingTexture = this.textSnapshot.texture;
            existingTexture.root.uploadBitmapData(bitmapData);
            this.textSnapshot.setRequiresRedraw();
         }
         if(this._updateSnapshotOnScaleChange)
         {
            this.textSnapshot.scaleX = 1 / globalScaleX;
            this.textSnapshot.scaleY = 1 / globalScaleY;
            this._lastGlobalScaleX = globalScaleX;
            this._lastGlobalScaleY = globalScaleY;
         }
         this.textSnapshot.alpha = this._text.length > 0 ? 1 : 0;
         bitmapData.dispose();
         this._needsNewTexture = false;
      }
      
      protected function textEditor_addedToStageHandler(event:starling.events.Event) : void
      {
         var starling:Starling = null;
         if(this.textField.parent === null)
         {
            starling = this.stage !== null ? this.stage.starling : Starling.current;
            starling.nativeStage.addChild(this.textField);
         }
      }
      
      protected function textEditor_removedFromStageHandler(event:starling.events.Event) : void
      {
         if(this.textField.parent)
         {
            this.textField.parent.removeChild(this.textField);
         }
      }
      
      protected function hasFocus_enterFrameHandler(event:starling.events.Event) : void
      {
         var target:DisplayObject = null;
         if(this.textSnapshot)
         {
            this.textSnapshot.visible = !this._textFieldHasFocus;
         }
         this.textField.visible = this._textFieldHasFocus;
         if(this._textFieldHasFocus)
         {
            target = this;
            do
            {
               if(!target.visible)
               {
                  this.clearFocus();
                  break;
               }
               target = target.parent;
            }
            while(target);
         }
         else
         {
            this.removeEventListener("enterFrame",hasFocus_enterFrameHandler);
         }
      }
      
      protected function refreshSnapshot_enterFrameHandler(event:starling.events.Event) : void
      {
         this.removeEventListener("enterFrame",refreshSnapshot_enterFrameHandler);
         this.refreshSnapshot();
      }
      
      protected function stage_touchHandler(event:TouchEvent) : void
      {
         if(this._maintainTouchFocus || FocusManager.isEnabledForStage(this.stage))
         {
            return;
         }
         var touch:Touch = event.getTouch(this.stage,"began");
         if(!touch)
         {
            return;
         }
         var point:Point = Pool.getPoint();
         touch.getLocation(this.stage,point);
         var isInBounds:Boolean = this.contains(this.stage.hitTest(point));
         Pool.putPoint(point);
         if(isInBounds)
         {
            return;
         }
         this.clearFocus();
      }
      
      protected function textField_changeHandler(event:flash.events.Event) : void
      {
         if(this._isHTML)
         {
            this.text = this.textField.htmlText;
         }
         else
         {
            this.text = this.textField.text;
         }
      }
      
      protected function textField_focusInHandler(event:FocusEvent) : void
      {
         this._textFieldHasFocus = true;
         this.stage.addEventListener("touch",stage_touchHandler);
         this.addEventListener("enterFrame",hasFocus_enterFrameHandler);
         this.dispatchEventWith("focusIn");
      }
      
      protected function textField_focusOutHandler(event:FocusEvent) : void
      {
         this._textFieldHasFocus = false;
         this.stage.removeEventListener("touch",stage_touchHandler);
         if(this._resetScrollOnFocusOut)
         {
            this.textField.scrollH = this.textField.scrollV = 0;
         }
         this.invalidate("data");
         this.dispatchEventWith("focusOut");
      }
      
      protected function textField_mouseFocusChangeHandler(event:FocusEvent) : void
      {
         if(!this._maintainTouchFocus)
         {
            return;
         }
         event.preventDefault();
      }
      
      protected function textField_keyDownHandler(event:KeyboardEvent) : void
      {
         if(event.keyCode == 13)
         {
            this.dispatchEventWith("enter");
         }
         else if(!FocusManager.isEnabledForStage(this.stage) && event.keyCode == 9)
         {
            this.clearFocus();
         }
      }
      
      protected function textField_softKeyboardActivateHandler(event:SoftKeyboardEvent) : void
      {
         this.dispatchEventWith("softKeyboardActivate",true);
      }
      
      protected function textField_softKeyboardActivatingHandler(event:SoftKeyboardEvent) : void
      {
         this.dispatchEventWith("softKeyboardActivating",true);
      }
      
      protected function textField_softKeyboardDeactivateHandler(event:SoftKeyboardEvent) : void
      {
         this.dispatchEventWith("softKeyboardDeactivate",true);
      }
      
      override protected function fontStylesSet_changeHandler(event:starling.events.Event) : void
      {
         this._previousStarlingTextFormat = null;
         super.fontStylesSet_changeHandler(event);
      }
   }
}

