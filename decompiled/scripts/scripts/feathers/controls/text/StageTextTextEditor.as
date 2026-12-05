package feathers.controls.text
{
   import feathers.core.BaseTextEditor;
   import feathers.core.FocusManager;
   import feathers.core.IFocusDisplayObject;
   import feathers.core.IMultilineTextEditor;
   import feathers.core.INativeFocusOwner;
   import feathers.skins.IStyleProvider;
   import feathers.system.DeviceCapabilities;
   import feathers.text.StageTextField;
   import feathers.utils.display.nativeToGlobal;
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
   import flash.system.Capabilities;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.utils.getDefinitionByName;
   import starling.core.Starling;
   import starling.display.DisplayObject;
   import starling.display.DisplayObjectContainer;
   import starling.display.Image;
   import starling.events.Event;
   import starling.rendering.Painter;
   import starling.text.TextFormat;
   import starling.textures.ConcreteTexture;
   import starling.textures.Texture;
   import starling.utils.MatrixUtil;
   import starling.utils.Pool;
   import starling.utils.SystemUtil;
   
   public class StageTextTextEditor extends BaseTextEditor implements IMultilineTextEditor, INativeFocusOwner
   {
      
      public static var globalStyleProvider:IStyleProvider;
      
      protected static const MIN_VIEW_PORT_POSITION:Number = -8192;
      
      protected static const MAX_VIEW_PORT_POSITION:Number = 8191;
      
      protected var stageText:Object;
      
      protected var textSnapshot:Image;
      
      protected var _needsNewTexture:Boolean = false;
      
      protected var _needsTextureUpdate:Boolean = false;
      
      protected var _ignoreStageTextChanges:Boolean = false;
      
      protected var _measureTextField:TextField;
      
      protected var _stageTextIsTextField:Boolean = false;
      
      protected var _stageTextHasFocus:Boolean = false;
      
      protected var _isWaitingToSetFocus:Boolean = false;
      
      protected var _pendingSelectionBeginIndex:int = -1;
      
      protected var _pendingSelectionEndIndex:int = -1;
      
      protected var _stageTextIsComplete:Boolean = false;
      
      protected var _autoCapitalize:String = "none";
      
      protected var _autoCorrect:Boolean = false;
      
      protected var _color:uint = 4294967295;
      
      protected var _disabledColor:uint = 4294967295;
      
      protected var _displayAsPassword:Boolean = false;
      
      protected var _isEditable:Boolean = true;
      
      protected var _isSelectable:Boolean = true;
      
      protected var _fontFamily:String = null;
      
      protected var _fontPosture:String;
      
      protected var _fontSize:int = 0;
      
      protected var _fontWeight:String = null;
      
      protected var _locale:String = "en";
      
      protected var _maxChars:int = 0;
      
      protected var _multiline:Boolean = false;
      
      protected var _restrict:String;
      
      protected var _returnKeyLabel:String = "default";
      
      protected var _softKeyboardType:String = "default";
      
      protected var _textAlign:String;
      
      protected var _maintainTouchFocus:Boolean = false;
      
      protected var _lastGlobalScaleX:Number = 0;
      
      protected var _lastGlobalScaleY:Number = 0;
      
      protected var _updateSnapshotOnScaleChange:Boolean = false;
      
      protected var _clearButtonMode:String = "whileEditing";
      
      public function StageTextTextEditor()
      {
         super();
         this._stageTextIsTextField = /^(Windows|Mac OS|Linux) .*/.exec(Capabilities.os) || Capabilities.playerType === "Desktop" && Capabilities.isDebugger;
         this.isQuickHitAreaEnabled = true;
         this.addEventListener("removedFromStage",textEditor_removedFromStageHandler);
      }
      
      override protected function get defaultStyleProvider() : IStyleProvider
      {
         return globalStyleProvider;
      }
      
      public function get nativeFocus() : Object
      {
         if(!this._isEditable)
         {
            return null;
         }
         return this.stageText;
      }
      
      public function get selectionBeginIndex() : int
      {
         if(this._pendingSelectionBeginIndex >= 0)
         {
            return this._pendingSelectionBeginIndex;
         }
         if(this.stageText)
         {
            return this.stageText.selectionAnchorIndex;
         }
         return 0;
      }
      
      public function get selectionEndIndex() : int
      {
         if(this._pendingSelectionEndIndex >= 0)
         {
            return this._pendingSelectionEndIndex;
         }
         if(this.stageText)
         {
            return this.stageText.selectionActiveIndex;
         }
         return 0;
      }
      
      public function get baseline() : Number
      {
         if(!this._measureTextField)
         {
            return 0;
         }
         return this._measureTextField.getLineMetrics(0).ascent;
      }
      
      public function get autoCapitalize() : String
      {
         return this._autoCapitalize;
      }
      
      public function set autoCapitalize(value:String) : void
      {
         if(this._autoCapitalize == value)
         {
            return;
         }
         this._autoCapitalize = value;
         this.invalidate("styles");
      }
      
      public function get autoCorrect() : Boolean
      {
         return this._autoCorrect;
      }
      
      public function set autoCorrect(value:Boolean) : void
      {
         if(this._autoCorrect == value)
         {
            return;
         }
         this._autoCorrect = value;
         this.invalidate("styles");
      }
      
      public function get color() : uint
      {
         return this._color;
      }
      
      public function set color(value:uint) : void
      {
         if(this._color == value)
         {
            return;
         }
         this._color = value;
         this.invalidate("styles");
      }
      
      public function get disabledColor() : uint
      {
         return this._disabledColor;
      }
      
      public function set disabledColor(value:uint) : void
      {
         if(this._disabledColor == value)
         {
            return;
         }
         this._disabledColor = value;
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
      
      public function get setTouchFocusOnEndedPhase() : Boolean
      {
         return true;
      }
      
      public function get fontFamily() : String
      {
         return this._fontFamily;
      }
      
      public function set fontFamily(value:String) : void
      {
         if(this._fontFamily == value)
         {
            return;
         }
         this._fontFamily = value;
         this.invalidate("styles");
      }
      
      public function get fontPosture() : String
      {
         return this._fontPosture;
      }
      
      public function set fontPosture(value:String) : void
      {
         if(this._fontPosture == value)
         {
            return;
         }
         this._fontPosture = value;
         this.invalidate("styles");
      }
      
      public function get fontSize() : int
      {
         return this._fontSize;
      }
      
      public function set fontSize(value:int) : void
      {
         if(this._fontSize == value)
         {
            return;
         }
         this._fontSize = value;
         this.invalidate("styles");
      }
      
      public function get fontWeight() : String
      {
         return this._fontWeight;
      }
      
      public function set fontWeight(value:String) : void
      {
         if(this._fontWeight == value)
         {
            return;
         }
         this._fontWeight = value;
         this.invalidate("styles");
      }
      
      public function get locale() : String
      {
         return this._locale;
      }
      
      public function set locale(value:String) : void
      {
         if(this._locale == value)
         {
            return;
         }
         this._locale = value;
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
      
      public function get returnKeyLabel() : String
      {
         return this._returnKeyLabel;
      }
      
      public function set returnKeyLabel(value:String) : void
      {
         if(this._returnKeyLabel == value)
         {
            return;
         }
         this._returnKeyLabel = value;
         this.invalidate("styles");
      }
      
      public function get softKeyboardType() : String
      {
         return this._softKeyboardType;
      }
      
      public function set softKeyboardType(value:String) : void
      {
         if(this._softKeyboardType == value)
         {
            return;
         }
         this._softKeyboardType = value;
         this.invalidate("styles");
      }
      
      public function get textAlign() : String
      {
         return this._textAlign;
      }
      
      public function set textAlign(value:String) : void
      {
         if(this._textAlign == value)
         {
            return;
         }
         this._textAlign = value;
         this.invalidate("styles");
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
      
      public function get clearButtonMode() : String
      {
         return this._clearButtonMode;
      }
      
      public function set clearButtonMode(value:String) : void
      {
         if(this._clearButtonMode == value)
         {
            return;
         }
         this._clearButtonMode = value;
         this.invalidate("styles");
      }
      
      override public function dispose() : void
      {
         var starling:Starling = null;
         if(this._measureTextField !== null)
         {
            starling = this.stage !== null ? this.stage.starling : Starling.current;
            starling.nativeStage.removeChild(this._measureTextField);
            this._measureTextField = null;
         }
         if(this.stageText)
         {
            this.disposeStageText();
         }
         if(this.textSnapshot)
         {
            this.textSnapshot.texture.dispose();
            this.removeChild(this.textSnapshot,true);
            this.textSnapshot = null;
         }
         super.dispose();
      }
      
      override public function render(painter:Painter) : void
      {
         var matrix:Matrix = null;
         var hasText:Boolean = false;
         if(this._stageTextHasFocus)
         {
            painter.excludeFromCache(this);
         }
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
            hasText = this._text.length > 0;
            if(hasText)
            {
               this.refreshSnapshot();
            }
            if(this.textSnapshot)
            {
               this.textSnapshot.visible = !this._stageTextHasFocus;
               this.textSnapshot.alpha = hasText ? 1 : 0;
            }
            if(!this._stageTextHasFocus)
            {
               this.stageText.visible = false;
            }
         }
         if(this.stageText !== null && this.stageText.visible)
         {
            this.refreshViewPortAndFontSize();
         }
         if(this.textSnapshot)
         {
            this.positionSnapshot();
         }
         super.render(painter);
      }
      
      public function setFocus(position:Point = null) : void
      {
         var starling:Starling = null;
         var positionX:Number = NaN;
         var positionY:Number = NaN;
         var lineIndex:int = 0;
         var bounds:Rectangle = null;
         var boundsX:Number = NaN;
         if(!this._isEditable && SystemUtil.platform === "AND")
         {
            return;
         }
         if(!this._isEditable && !this._isSelectable)
         {
            return;
         }
         if(this.stage !== null && this.stageText.stage === null)
         {
            starling = this.stage !== null ? this.stage.starling : Starling.current;
            this.stageText.stage = starling.nativeStage;
         }
         if(this.stageText && this._stageTextIsComplete)
         {
            if(position)
            {
               positionX = position.x + 2;
               positionY = position.y + 2;
               if(positionX < 0)
               {
                  this._pendingSelectionBeginIndex = this._pendingSelectionEndIndex = 0;
               }
               else
               {
                  this._pendingSelectionBeginIndex = this._measureTextField.getCharIndexAtPoint(positionX,positionY);
                  if(this._pendingSelectionBeginIndex < 0)
                  {
                     if(this._multiline)
                     {
                        lineIndex = positionY / this._measureTextField.getLineMetrics(0).height;
                        try
                        {
                           this._pendingSelectionBeginIndex = this._measureTextField.getLineOffset(lineIndex) + this._measureTextField.getLineLength(lineIndex);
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
                        this._pendingSelectionBeginIndex = this._measureTextField.getCharIndexAtPoint(positionX,this._measureTextField.getLineMetrics(0).ascent / 2);
                        if(this._pendingSelectionBeginIndex < 0)
                        {
                           this._pendingSelectionBeginIndex = this._text.length;
                        }
                     }
                  }
                  else
                  {
                     bounds = this._measureTextField.getCharBoundaries(this._pendingSelectionBeginIndex);
                     boundsX = bounds.x;
                     if(bounds && boundsX + bounds.width - positionX < positionX - boundsX)
                     {
                        this._pendingSelectionBeginIndex++;
                     }
                  }
                  this._pendingSelectionEndIndex = this._pendingSelectionBeginIndex;
               }
            }
            else
            {
               this._pendingSelectionBeginIndex = this._pendingSelectionEndIndex = -1;
            }
            this.stageText.visible = true;
            if(!this._isEditable)
            {
               this.stageText.editable = true;
            }
            if(!this._stageTextHasFocus)
            {
               this.stageText.assignFocus();
            }
         }
         else
         {
            this._isWaitingToSetFocus = true;
         }
      }
      
      public function clearFocus() : void
      {
         if(!this._stageTextHasFocus)
         {
            return;
         }
         var starling:Starling = this.stage !== null ? this.stage.starling : Starling.current;
         starling.nativeStage.focus = null;
         if(!this.isParentChainVisible())
         {
            this.stageText.visible = false;
         }
      }
      
      public function selectRange(beginIndex:int, endIndex:int) : void
      {
         if(this._stageTextIsComplete && this.stageText)
         {
            this._pendingSelectionBeginIndex = -1;
            this._pendingSelectionEndIndex = -1;
            this.stageText.selectRange(beginIndex,endIndex);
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
         var stylesInvalid:Boolean = this.isInvalid("styles");
         var dataInvalid:Boolean = this.isInvalid("data");
         if(stylesInvalid || dataInvalid)
         {
            this.refreshMeasureProperties();
         }
         return this.measure(result);
      }
      
      override protected function initialize() : void
      {
         var starling:Starling = this.stage !== null ? this.stage.starling : Starling.current;
         if(this._measureTextField !== null && this._measureTextField.parent === null)
         {
            starling.nativeStage.addChild(this._measureTextField);
         }
         else if(!this._measureTextField)
         {
            this._measureTextField = new TextField();
            this._measureTextField.visible = false;
            this._measureTextField.mouseEnabled = this._measureTextField.mouseWheelEnabled = false;
            this._measureTextField.autoSize = "left";
            this._measureTextField.multiline = false;
            this._measureTextField.wordWrap = false;
            this._measureTextField.embedFonts = false;
            this._measureTextField.defaultTextFormat = new flash.text.TextFormat(null,11,0,false,false,false);
            starling.nativeStage.addChild(this._measureTextField);
         }
         this.createStageText();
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
         var stateInvalid:Boolean = this.isInvalid("state");
         var stylesInvalid:Boolean = this.isInvalid("styles");
         var dataInvalid:Boolean = this.isInvalid("data");
         if(stylesInvalid || dataInvalid)
         {
            this.refreshMeasureProperties();
         }
         var oldIgnoreStageTextChanges:Boolean = this._ignoreStageTextChanges;
         this._ignoreStageTextChanges = true;
         if(stateInvalid || stylesInvalid)
         {
            this.refreshStageTextProperties();
         }
         if(dataInvalid)
         {
            if(this.stageText.text != this._text)
            {
               if(this._pendingSelectionBeginIndex < 0)
               {
                  this._pendingSelectionBeginIndex = this.stageText.selectionActiveIndex;
                  this._pendingSelectionEndIndex = this.stageText.selectionAnchorIndex;
               }
               this.stageText.text = this._text;
            }
         }
         this._ignoreStageTextChanges = oldIgnoreStageTextChanges;
         if(stylesInvalid || stateInvalid)
         {
            this.stageText.editable = this._isEditable && this._isEnabled;
         }
      }
      
      protected function measure(result:Point = null) : Point
      {
         if(!result)
         {
            result = new Point();
         }
         var needsWidth:Boolean = this._explicitWidth !== this._explicitWidth;
         var needsHeight:Boolean = this._explicitHeight !== this._explicitHeight;
         this._measureTextField.autoSize = "left";
         var newWidth:Number = this._explicitWidth;
         if(needsWidth)
         {
            newWidth = this._measureTextField.textWidth;
            if(newWidth < this._explicitMinWidth)
            {
               newWidth = this._explicitMinWidth;
            }
            else if(newWidth > this._explicitMaxWidth)
            {
               newWidth = this._explicitMaxWidth;
            }
         }
         this._measureTextField.width = newWidth + 4;
         var newHeight:Number = this._explicitHeight;
         if(needsHeight)
         {
            if(this._stageTextIsTextField)
            {
               newHeight = this._measureTextField.textHeight;
            }
            else
            {
               newHeight = this._measureTextField.height;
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
         this._measureTextField.autoSize = "none";
         this._measureTextField.width = this.actualWidth + 4;
         this._measureTextField.height = this.actualHeight;
         result.x = newWidth;
         result.y = newHeight;
         return result;
      }
      
      protected function layout(sizeInvalid:Boolean) : void
      {
         var starling:Starling = null;
         var viewPort:Rectangle = null;
         var textureRoot:ConcreteTexture = null;
         var stateInvalid:Boolean = this.isInvalid("state");
         var stylesInvalid:Boolean = this.isInvalid("styles");
         var dataInvalid:Boolean = this.isInvalid("data");
         var skinInvalid:Boolean = this.isInvalid("skin");
         if(sizeInvalid || stylesInvalid || skinInvalid || stateInvalid)
         {
            starling = this.stage !== null ? this.stage.starling : Starling.current;
            this.refreshViewPortAndFontSize();
            this.refreshMeasureTextFieldDimensions();
            viewPort = this.stageText.viewPort;
            textureRoot = this.textSnapshot ? this.textSnapshot.texture.root : null;
            this._needsNewTexture = this._needsNewTexture || !this.textSnapshot || textureRoot !== null && (textureRoot.scale != starling.contentScaleFactor || viewPort.width != textureRoot.nativeWidth || viewPort.height != textureRoot.nativeHeight);
         }
         if(!this._stageTextHasFocus && (stateInvalid || stylesInvalid || dataInvalid || sizeInvalid || this._needsNewTexture))
         {
            if(!this.isParentChainVisible())
            {
               this.stageText.visible = false;
            }
            this._needsTextureUpdate = true;
            this.setRequiresRedraw();
         }
         this.doPendingActions();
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
      
      protected function refreshMeasureProperties() : void
      {
         var fontStylesFormat:starling.text.TextFormat = null;
         this._measureTextField.displayAsPassword = this._displayAsPassword;
         this._measureTextField.maxChars = this._maxChars;
         this._measureTextField.restrict = this._restrict;
         this._measureTextField.multiline = this._multiline;
         this._measureTextField.wordWrap = this._multiline;
         var measureFormat:flash.text.TextFormat = this._measureTextField.defaultTextFormat;
         if(this._fontStyles !== null)
         {
            fontStylesFormat = this._fontStyles.getTextFormatForTarget(this);
         }
         if(this._fontFamily !== null)
         {
            measureFormat.font = this._fontFamily;
         }
         else if(fontStylesFormat !== null)
         {
            measureFormat.font = fontStylesFormat.font;
         }
         else
         {
            measureFormat.font = null;
         }
         if(this._fontSize > 0)
         {
            measureFormat.size = this._fontSize;
         }
         else if(fontStylesFormat !== null)
         {
            measureFormat.size = fontStylesFormat.size;
         }
         else
         {
            measureFormat.size = 12;
         }
         if(this._fontWeight !== null)
         {
            measureFormat.bold = this._fontWeight === "bold";
         }
         else if(fontStylesFormat !== null)
         {
            measureFormat.bold = fontStylesFormat.bold;
         }
         else
         {
            measureFormat.bold = false;
         }
         if(this._fontPosture !== null)
         {
            measureFormat.italic = this._fontPosture === "italic";
         }
         else if(fontStylesFormat !== null)
         {
            measureFormat.italic = fontStylesFormat.italic;
         }
         else
         {
            measureFormat.italic = false;
         }
         this._measureTextField.defaultTextFormat = measureFormat;
         this._measureTextField.setTextFormat(measureFormat);
         if(this._text.length == 0)
         {
            this._measureTextField.text = " ";
         }
         else
         {
            this._measureTextField.text = this._text;
         }
      }
      
      protected function refreshStageTextProperties() : void
      {
         var textFormat:starling.text.TextFormat = null;
         if(this.stageText.multiline != this._multiline)
         {
            if(this.stageText)
            {
               this.disposeStageText();
            }
            this.createStageText();
         }
         if(this._fontStyles !== null)
         {
            textFormat = this._fontStyles.getTextFormatForTarget(this);
         }
         this.stageText.autoCapitalize = this._autoCapitalize;
         this.stageText.autoCorrect = this._autoCorrect;
         if(this._isEnabled)
         {
            if(this._color == 4294967295)
            {
               if(textFormat !== null)
               {
                  this.stageText.color = textFormat.color;
               }
               else
               {
                  this.stageText.color = 0;
               }
            }
            else
            {
               this.stageText.color = this._color;
            }
         }
         else if(this._disabledColor == 4294967295)
         {
            if(this._color == 4294967295)
            {
               if(textFormat !== null)
               {
                  this.stageText.color = textFormat.color;
               }
               else
               {
                  this.stageText.color = 0;
               }
            }
            else
            {
               this.stageText.color = this._color;
            }
         }
         else
         {
            this.stageText.color = this._disabledColor;
         }
         this.stageText.displayAsPassword = this._displayAsPassword;
         var fontFamily:String = this._fontFamily;
         if(fontFamily === null && textFormat !== null)
         {
            fontFamily = textFormat.font;
         }
         this.stageText.fontFamily = fontFamily;
         var fontPosture:String = this._fontPosture;
         if(fontPosture === null)
         {
            if(textFormat !== null && textFormat.italic)
            {
               fontPosture = "italic";
            }
            else
            {
               fontPosture = "normal";
            }
         }
         this.stageText.fontPosture = fontPosture;
         var fontWeight:String = this._fontWeight;
         if(fontWeight === null)
         {
            if(textFormat !== null && textFormat.bold)
            {
               fontWeight = "bold";
            }
            else
            {
               fontWeight = "normal";
            }
         }
         this.stageText.fontWeight = fontWeight;
         this.stageText.locale = this._locale;
         this.stageText.maxChars = this._maxChars;
         this.stageText.restrict = this._restrict;
         this.stageText.returnKeyLabel = this._returnKeyLabel;
         this.stageText.softKeyboardType = this._softKeyboardType;
         var textAlign:String = this._textAlign;
         if(textAlign === null)
         {
            if(textFormat !== null && textFormat.horizontalAlign)
            {
               textAlign = textFormat.horizontalAlign;
            }
            else
            {
               textAlign = "start";
            }
         }
         this.stageText.textAlign = textAlign;
         if("clearButtonMode" in this.stageText)
         {
            this.stageText.clearButtonMode = this._clearButtonMode;
         }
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
            endIndex = this._pendingSelectionEndIndex < 0 ? this._pendingSelectionBeginIndex : this._pendingSelectionEndIndex;
            this._pendingSelectionBeginIndex = -1;
            this._pendingSelectionEndIndex = -1;
            if(this.stageText.selectionAnchorIndex != startIndex || this.stageText.selectionActiveIndex != endIndex)
            {
               this.selectRange(startIndex,endIndex);
            }
         }
      }
      
      protected function texture_onRestore() : void
      {
         var starling:Starling = this.stage !== null ? this.stage.starling : Starling.current;
         if(this.textSnapshot.texture.scale != starling.contentScaleFactor)
         {
            this.invalidate("size");
         }
         else
         {
            this.refreshSnapshot();
            if(this.textSnapshot)
            {
               this.textSnapshot.visible = !this._stageTextHasFocus;
               this.textSnapshot.alpha = this._text.length > 0 ? 1 : 0;
            }
            if(!this._stageTextHasFocus)
            {
               this.stageText.visible = false;
            }
         }
      }
      
      protected function refreshSnapshot() : void
      {
         var bitmapData:BitmapData = null;
         var newTexture:Texture = null;
         var scaleFactor:Number = NaN;
         var existingTexture:Texture = null;
         var starling:Starling = this.stage !== null ? this.stage.starling : Starling.current;
         if(this.stage !== null && this.stageText.stage === null)
         {
            this.stageText.stage = starling.nativeStage;
         }
         if(this.stageText.stage === null)
         {
            this.invalidate("data");
            return;
         }
         var viewPort:Rectangle = this.stageText.viewPort;
         if(viewPort.width == 0 || viewPort.height == 0)
         {
            return;
         }
         var nativeScaleFactor:Number = 1;
         if(starling.supportHighResolutions)
         {
            nativeScaleFactor = starling.nativeStage.contentsScaleFactor;
         }
         try
         {
            bitmapData = new BitmapData(viewPort.width * nativeScaleFactor,viewPort.height * nativeScaleFactor,true,16711935);
            this.stageText.drawViewPortToBitmapData(bitmapData);
         }
         catch(error:Error)
         {
            bitmapData.dispose();
            bitmapData = new BitmapData(viewPort.width,viewPort.height,true,16711935);
            this.stageText.drawViewPortToBitmapData(bitmapData);
         }
         if(!this.textSnapshot || this._needsNewTexture)
         {
            scaleFactor = starling.contentScaleFactor;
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
         var matrix:Matrix = Pool.getMatrix();
         this.getTransformationMatrix(this.stage,matrix);
         var globalScaleX:Number = matrixToScaleX(matrix);
         var globalScaleY:Number = matrixToScaleY(matrix);
         Pool.putMatrix(matrix);
         if(this._updateSnapshotOnScaleChange)
         {
            this.textSnapshot.scaleX = 1 / globalScaleX;
            this.textSnapshot.scaleY = 1 / globalScaleY;
            this._lastGlobalScaleX = globalScaleX;
            this._lastGlobalScaleY = globalScaleY;
         }
         else
         {
            this.textSnapshot.scaleX = 1;
            this.textSnapshot.scaleY = 1;
         }
         if(nativeScaleFactor > 1 && bitmapData.width == viewPort.width)
         {
            this.textSnapshot.scaleX *= nativeScaleFactor;
            this.textSnapshot.scaleY *= nativeScaleFactor;
         }
         bitmapData.dispose();
         this._needsNewTexture = false;
      }
      
      protected function refreshViewPortAndFontSize() : void
      {
         var globalScaleX:Number = NaN;
         var globalScaleY:Number = NaN;
         var smallerGlobalScale:Number = NaN;
         var matrix3D:Matrix3D = null;
         var point3D:Vector3D = null;
         var textFormat:starling.text.TextFormat = null;
         var matrix:Matrix = Pool.getMatrix();
         var point:Point = Pool.getPoint();
         var desktopGutterPositionOffset:Number = 0;
         var desktopGutterDimensionsOffset:Number = 0;
         if(this._stageTextIsTextField)
         {
            desktopGutterPositionOffset = 2;
            desktopGutterDimensionsOffset = 4;
         }
         this.getTransformationMatrix(this.stage,matrix);
         if(this._stageTextHasFocus || this._updateSnapshotOnScaleChange)
         {
            globalScaleX = matrixToScaleX(matrix);
            globalScaleY = matrixToScaleY(matrix);
            smallerGlobalScale = globalScaleX;
            if(globalScaleY < smallerGlobalScale)
            {
               smallerGlobalScale = globalScaleY;
            }
         }
         else
         {
            globalScaleX = 1;
            globalScaleY = 1;
            smallerGlobalScale = 1;
         }
         var verticalAlignOffsetY:Number = this.getVerticalAlignmentOffsetY();
         if(this.is3D)
         {
            matrix3D = Pool.getMatrix3D();
            point3D = Pool.getPoint3D();
            this.getTransformationMatrix3D(this.stage,matrix3D);
            MatrixUtil.transformCoords3D(matrix3D,-desktopGutterPositionOffset,-desktopGutterPositionOffset + verticalAlignOffsetY,0,point3D);
            point.setTo(point3D.x,point3D.y);
            Pool.putPoint3D(point3D);
            Pool.putMatrix3D(matrix3D);
         }
         else
         {
            MatrixUtil.transformCoords(matrix,-desktopGutterPositionOffset,-desktopGutterPositionOffset + verticalAlignOffsetY,point);
         }
         var starling:Starling = this.stage !== null ? this.stage.starling : Starling.current;
         var nativeScaleFactor:Number = 1;
         if(starling.supportHighResolutions)
         {
            nativeScaleFactor = starling.nativeStage.contentsScaleFactor;
         }
         var scaleFactor:Number = starling.contentScaleFactor / nativeScaleFactor;
         var starlingViewPort:Rectangle = starling.viewPort;
         var stageTextViewPort:Rectangle = this.stageText.viewPort;
         if(!stageTextViewPort)
         {
            stageTextViewPort = new Rectangle();
         }
         var viewPortWidth:Number = Math.round((this.actualWidth + desktopGutterDimensionsOffset) * scaleFactor * globalScaleX);
         if(viewPortWidth < 1 || viewPortWidth !== viewPortWidth)
         {
            viewPortWidth = 1;
         }
         var viewPortHeight:Number = Math.round((this.actualHeight + desktopGutterDimensionsOffset) * scaleFactor * globalScaleY);
         if(viewPortHeight < 1 || viewPortHeight !== viewPortHeight)
         {
            viewPortHeight = 1;
         }
         stageTextViewPort.width = viewPortWidth;
         stageTextViewPort.height = viewPortHeight;
         var viewPortX:Number = Math.round(starlingViewPort.x + point.x * scaleFactor);
         if(viewPortX + viewPortWidth > 8191)
         {
            viewPortX = 8191 - viewPortWidth;
         }
         else if(viewPortX < -8192)
         {
            viewPortX = -8192;
         }
         var viewPortY:Number = Math.round(starlingViewPort.y + point.y * scaleFactor);
         if(viewPortY + viewPortHeight > 8191)
         {
            viewPortY = 8191 - viewPortHeight;
         }
         else if(viewPortY < -8192)
         {
            viewPortY = -8192;
         }
         stageTextViewPort.x = viewPortX;
         stageTextViewPort.y = viewPortY;
         this.stageText.viewPort = stageTextViewPort;
         var fontSize:int = 12;
         if(this._fontSize > 0)
         {
            fontSize = this._fontSize;
         }
         else if(this._fontStyles !== null)
         {
            textFormat = this._fontStyles.getTextFormatForTarget(this);
            if(textFormat !== null)
            {
               fontSize = textFormat.size;
            }
         }
         var newFontSize:int = fontSize * scaleFactor * smallerGlobalScale;
         if(this.stageText.fontSize != newFontSize)
         {
            this.stageText.fontSize = newFontSize;
         }
         Pool.putPoint(point);
         Pool.putMatrix(matrix);
      }
      
      protected function refreshMeasureTextFieldDimensions() : void
      {
         this._measureTextField.width = this.actualWidth + 4;
         this._measureTextField.height = this.actualHeight;
      }
      
      protected function positionSnapshot() : void
      {
         var matrix:Matrix = Pool.getMatrix();
         this.getTransformationMatrix(this.stage,matrix);
         var desktopGutterPositionOffset:Number = 0;
         if(this._stageTextIsTextField)
         {
            desktopGutterPositionOffset = 2;
         }
         this.textSnapshot.x = Math.round(matrix.tx) - matrix.tx - desktopGutterPositionOffset;
         this.textSnapshot.y = Math.round(matrix.ty) - matrix.ty - desktopGutterPositionOffset + this.getVerticalAlignmentOffsetY();
         Pool.putMatrix(matrix);
      }
      
      protected function disposeStageText() : void
      {
         if(!this.stageText)
         {
            return;
         }
         this.stageText.removeEventListener("change",stageText_changeHandler);
         this.stageText.removeEventListener("keyDown",stageText_keyDownHandler);
         this.stageText.removeEventListener("keyUp",stageText_keyUpHandler);
         this.stageText.removeEventListener("focusIn",stageText_focusInHandler);
         this.stageText.removeEventListener("focusOut",stageText_focusOutHandler);
         this.stageText.removeEventListener("complete",stageText_completeHandler);
         this.stageText.removeEventListener("softKeyboardActivate",stageText_softKeyboardActivateHandler);
         this.stageText.removeEventListener("softKeyboardActivating",stageText_softKeyboardActivatingHandler);
         this.stageText.removeEventListener("softKeyboardDeactivate",stageText_softKeyboardDeactivateHandler);
         this.stageText.stage = null;
         this.stageText.dispose();
         this.stageText = null;
      }
      
      protected function createStageText() : void
      {
         var StageTextType:Class = null;
         var initOptions:Object = null;
         var StageTextInitOptionsType:Class = null;
         this._stageTextIsComplete = false;
         try
         {
            StageTextType = Class(getDefinitionByName("flash.text.StageText"));
            StageTextInitOptionsType = Class(getDefinitionByName("flash.text.StageTextInitOptions"));
            initOptions = new StageTextInitOptionsType(this._multiline);
         }
         catch(error:Error)
         {
            StageTextType = StageTextField;
            initOptions = {"multiline":this._multiline};
         }
         this.stageText = new StageTextType(initOptions);
         this.stageText.visible = false;
         this.stageText.addEventListener("change",stageText_changeHandler);
         this.stageText.addEventListener("keyDown",stageText_keyDownHandler);
         this.stageText.addEventListener("keyUp",stageText_keyUpHandler);
         this.stageText.addEventListener("focusIn",stageText_focusInHandler);
         this.stageText.addEventListener("focusOut",stageText_focusOutHandler);
         this.stageText.addEventListener("softKeyboardActivate",stageText_softKeyboardActivateHandler);
         this.stageText.addEventListener("softKeyboardActivating",stageText_softKeyboardActivatingHandler);
         this.stageText.addEventListener("softKeyboardDeactivate",stageText_softKeyboardDeactivateHandler);
         this.stageText.addEventListener("complete",stageText_completeHandler);
         this.stageText.addEventListener("mouseFocusChange",stageText_mouseFocusChangeHandler);
         this.invalidate();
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
         if(this._measureTextField.textHeight > this.actualHeight)
         {
            return 0;
         }
         if(verticalAlign === "bottom")
         {
            return this.actualHeight - this._measureTextField.textHeight;
         }
         if(verticalAlign === "center")
         {
            return (this.actualHeight - this._measureTextField.textHeight) / 2;
         }
         return 0;
      }
      
      protected function dispatchKeyFocusChangeEvent(event:KeyboardEvent) : void
      {
         var focusEvent:FocusEvent = new FocusEvent("keyFocusChange",true,false,null,event.shiftKey,event.keyCode);
         this.stage.starling.nativeStage.dispatchEvent(focusEvent);
      }
      
      protected function dispatchKeyboardEventToStage(event:KeyboardEvent) : void
      {
         this.stage.starling.nativeStage.dispatchEvent(event);
      }
      
      protected function isParentChainVisible() : Boolean
      {
         var target:DisplayObject = this;
         while(target.visible)
         {
            target = target.parent;
            if(!target)
            {
               return true;
            }
         }
         return false;
      }
      
      protected function textEditor_removedFromStageHandler(event:starling.events.Event) : void
      {
         this.stageText.stage = null;
      }
      
      protected function stageText_changeHandler(event:flash.events.Event) : void
      {
         if(this._ignoreStageTextChanges)
         {
            return;
         }
         this.text = this.stageText.text;
      }
      
      protected function stageText_completeHandler(event:flash.events.Event) : void
      {
         this.stageText.removeEventListener("complete",stageText_completeHandler);
         this.invalidate();
         this._stageTextIsComplete = true;
      }
      
      protected function stageText_focusInHandler(event:FocusEvent) : void
      {
         this._stageTextHasFocus = true;
         if(!this._isEditable)
         {
            this.stageText.editable = false;
         }
         this.addEventListener("enterFrame",hasFocus_enterFrameHandler);
         if(this.textSnapshot)
         {
            this.textSnapshot.visible = false;
         }
         this.invalidate("skin");
         this.dispatchEventWith("focusIn");
      }
      
      protected function stageText_focusOutHandler(event:FocusEvent) : void
      {
         this._stageTextHasFocus = false;
         this.stageText.selectRange(1,1);
         this.invalidate("data");
         this.invalidate("skin");
         this.dispatchEventWith("focusOut");
      }
      
      protected function hasFocus_enterFrameHandler(event:starling.events.Event) : void
      {
         if(this._stageTextHasFocus)
         {
            if(!this.isParentChainVisible())
            {
               this.stageText.stage.focus = null;
            }
         }
         else
         {
            this.removeEventListener("enterFrame",hasFocus_enterFrameHandler);
         }
      }
      
      protected function stageText_mouseFocusChangeHandler(event:FocusEvent) : void
      {
         var focusResult:IFocusDisplayObject = null;
         var focusOwner:IFocusDisplayObject = null;
         var nativeStage:Stage = this.stage.starling.nativeStage;
         var point:Point = Pool.getPoint(nativeStage.mouseX,nativeStage.mouseY);
         nativeToGlobal(point,this.stage.starling,point);
         var result:DisplayObject = this.stage.hitTest(point);
         while(result !== null)
         {
            focusResult = result as IFocusDisplayObject;
            if(focusResult !== null)
            {
               focusOwner = focusResult.focusOwner;
               if(focusOwner !== null)
               {
                  if(focusOwner is DisplayObjectContainer && Boolean(DisplayObjectContainer(focusOwner).contains(this)))
                  {
                     event.preventDefault();
                  }
                  break;
               }
               if(focusResult.isFocusEnabled)
               {
                  break;
               }
            }
            result = result.parent;
         }
         if(!this._maintainTouchFocus)
         {
            return;
         }
         event.preventDefault();
      }
      
      protected function stageText_keyDownHandler(event:KeyboardEvent) : void
      {
         var starling:Starling = null;
         if(!this._multiline && (event.keyCode == 13 || event.keyCode == 16777230))
         {
            event.preventDefault();
            this.dispatchEventWith("enter");
         }
         else if(event.keyCode == 16777238)
         {
            event.preventDefault();
            starling = this.stage !== null ? this.stage.starling : Starling.current;
            starling.nativeStage.focus = starling.nativeStage;
         }
         if(FocusManager.isEnabledForStage(this.stage))
         {
            if(event.keyCode == 9)
            {
               event.preventDefault();
               this.dispatchKeyFocusChangeEvent(event);
            }
            if((event.keyLocation == 4 || DeviceCapabilities.simulateDPad) && (event.keyCode == 13 || event.keyCode == 38 || event.keyCode == 40))
            {
               event.preventDefault();
               this.dispatchKeyboardEventToStage(event);
            }
         }
      }
      
      protected function stageText_keyUpHandler(event:KeyboardEvent) : void
      {
         if(!this._multiline && (event.keyCode == 13 || event.keyCode == 16777230))
         {
            event.preventDefault();
         }
         if(event.keyCode == 9 && FocusManager.isEnabledForStage(this.stage))
         {
            event.preventDefault();
         }
      }
      
      protected function stageText_softKeyboardActivateHandler(event:SoftKeyboardEvent) : void
      {
         this.dispatchEventWith("softKeyboardActivate",true);
      }
      
      protected function stageText_softKeyboardActivatingHandler(event:SoftKeyboardEvent) : void
      {
         this.dispatchEventWith("softKeyboardActivating",true);
      }
      
      protected function stageText_softKeyboardDeactivateHandler(event:SoftKeyboardEvent) : void
      {
         this.dispatchEventWith("softKeyboardDeactivate",true);
      }
   }
}

