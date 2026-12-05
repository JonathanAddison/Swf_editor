package feathers.controls.text
{
   import feathers.core.IFeathersControl;
   import feathers.core.ITextRenderer;
   import feathers.core.IToggle;
   import feathers.skins.IStyleProvider;
   import feathers.utils.geom.matrixToScaleX;
   import feathers.utils.geom.matrixToScaleY;
   import feathers.utils.math.roundUpToNearest;
   import feathers.utils.textures.calculateSnapshotTextureDimensions;
   import flash.display.BitmapData;
   import flash.filters.BitmapFilter;
   import flash.geom.Matrix;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.text.StyleSheet;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import starling.core.Starling;
   import starling.display.Image;
   import starling.events.Event;
   import starling.rendering.Painter;
   import starling.text.TextFormat;
   import starling.textures.ConcreteTexture;
   import starling.textures.Texture;
   import starling.utils.MathUtil;
   import starling.utils.Pool;
   import starling.utils.SystemUtil;
   
   public class TextFieldTextRenderer extends BaseTextRenderer implements ITextRenderer
   {
      
      public static var globalStyleProvider:IStyleProvider;
      
      private static const HELPER_POINT:Point = new Point();
      
      private static const HELPER_MATRIX:Matrix = new Matrix();
      
      private static const HELPER_RECTANGLE:Rectangle = new Rectangle();
      
      protected var textField:TextField;
      
      protected var textSnapshot:Image;
      
      protected var textSnapshots:Vector.<Image>;
      
      protected var _textSnapshotOffsetX:Number = 0;
      
      protected var _textSnapshotOffsetY:Number = 0;
      
      protected var _previousActualWidth:Number = NaN;
      
      protected var _previousActualHeight:Number = NaN;
      
      protected var _snapshotWidth:int = 0;
      
      protected var _snapshotHeight:int = 0;
      
      protected var _snapshotVisibleWidth:int = 0;
      
      protected var _snapshotVisibleHeight:int = 0;
      
      protected var _needsTextureUpdate:Boolean = false;
      
      protected var _needsNewTexture:Boolean = false;
      
      protected var _hasMeasured:Boolean = false;
      
      protected var _isHTML:Boolean = false;
      
      protected var _currentTextFormat:flash.text.TextFormat;
      
      protected var _fontStylesTextFormat:flash.text.TextFormat;
      
      protected var _currentVerticalAlign:String;
      
      protected var _verticalAlignOffsetY:Number = 0;
      
      protected var _textFormatForState:Object;
      
      protected var _textFormat:flash.text.TextFormat;
      
      protected var _disabledTextFormat:flash.text.TextFormat;
      
      protected var _selectedTextFormat:flash.text.TextFormat;
      
      protected var _styleSheet:StyleSheet;
      
      protected var _embedFonts:Boolean = false;
      
      protected var _pixelSnapping:Boolean = true;
      
      private var _antiAliasType:String = "advanced";
      
      private var _background:Boolean = false;
      
      private var _backgroundColor:uint = 16777215;
      
      private var _border:Boolean = false;
      
      private var _borderColor:uint = 0;
      
      private var _condenseWhite:Boolean = false;
      
      private var _displayAsPassword:Boolean = false;
      
      private var _gridFitType:String = "pixel";
      
      private var _sharpness:Number = 0;
      
      private var _thickness:Number = 0;
      
      protected var _maxTextureDimensions:int = 2048;
      
      protected var _nativeFilters:Array;
      
      protected var _useGutter:Boolean = false;
      
      protected var _lastGlobalScaleX:Number = 0;
      
      protected var _lastGlobalScaleY:Number = 0;
      
      protected var _lastContentScaleFactor:Number = 0;
      
      protected var _updateSnapshotOnScaleChange:Boolean = false;
      
      protected var _useSnapshotDelayWorkaround:Boolean = false;
      
      public function TextFieldTextRenderer()
      {
         if(this._text === null)
         {
            this._text = "";
         }
         super();
         this.isQuickHitAreaEnabled = true;
      }
      
      override protected function get defaultStyleProvider() : IStyleProvider
      {
         return TextFieldTextRenderer.globalStyleProvider;
      }
      
      override public function set text(value:String) : void
      {
         if(value === null)
         {
            value = "";
         }
         super.text = value;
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
      
      public function get numLines() : int
      {
         if(this.textField === null)
         {
            return 0;
         }
         return this.textField.numLines;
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
      
      public function get selectedTextFormat() : flash.text.TextFormat
      {
         return this._selectedTextFormat;
      }
      
      public function set selectedTextFormat(value:flash.text.TextFormat) : void
      {
         if(this._selectedTextFormat == value)
         {
            return;
         }
         this._selectedTextFormat = value;
         this.invalidate("styles");
      }
      
      public function get styleSheet() : StyleSheet
      {
         return this._styleSheet;
      }
      
      public function set styleSheet(value:StyleSheet) : void
      {
         if(this._styleSheet == value)
         {
            return;
         }
         this._styleSheet = value;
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
      
      public function get pixelSnapping() : Boolean
      {
         return this._pixelSnapping;
      }
      
      public function set pixelSnapping(value:Boolean) : void
      {
         if(this._pixelSnapping === value)
         {
            return;
         }
         this._pixelSnapping = value;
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
      
      public function get condenseWhite() : Boolean
      {
         return this._condenseWhite;
      }
      
      public function set condenseWhite(value:Boolean) : void
      {
         if(this._condenseWhite == value)
         {
            return;
         }
         this._condenseWhite = value;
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
      
      public function get maxTextureDimensions() : int
      {
         return this._maxTextureDimensions;
      }
      
      public function set maxTextureDimensions(value:int) : void
      {
         var starling:Starling = this.stage !== null ? this.stage.starling : Starling.current;
         if(starling.profile === "baselineConstrained")
         {
            value = MathUtil.getNextPowerOfTwo(value);
         }
         if(this._maxTextureDimensions == value)
         {
            return;
         }
         this._maxTextureDimensions = value;
         this._needsNewTexture = true;
         this.invalidate("size");
      }
      
      public function get nativeFilters() : Array
      {
         return this._nativeFilters;
      }
      
      public function set nativeFilters(value:Array) : void
      {
         if(this._nativeFilters == value)
         {
            return;
         }
         this._nativeFilters = value;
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
      
      override public function dispose() : void
      {
         var snapshotCount:int = 0;
         var i:int = 0;
         var snapshot:Image = null;
         if(this.textSnapshot)
         {
            this.textSnapshot.texture.dispose();
            this.removeChild(this.textSnapshot,true);
            this.textSnapshot = null;
         }
         if(this.textSnapshots)
         {
            snapshotCount = int(this.textSnapshots.length);
            for(i = 0; i < snapshotCount; )
            {
               snapshot = this.textSnapshots[i];
               snapshot.texture.dispose();
               this.removeChild(snapshot,true);
               i++;
            }
            this.textSnapshots = null;
         }
         this.textField = null;
         this._previousActualWidth = NaN;
         this._previousActualHeight = NaN;
         this._needsNewTexture = false;
         this._snapshotWidth = 0;
         this._snapshotHeight = 0;
         super.dispose();
      }
      
      override public function render(painter:Painter) : void
      {
         var globalScaleX:Number = NaN;
         var globalScaleY:Number = NaN;
         var scaleFactor:Number = NaN;
         var offsetX:Number = NaN;
         var offsetY:Number = NaN;
         var snapshotIndex:int = 0;
         var totalBitmapWidth:Number = NaN;
         var totalBitmapHeight:Number = NaN;
         var xPosition:Number = NaN;
         var yPosition:Number = NaN;
         var currentBitmapWidth:Number = NaN;
         var currentBitmapHeight:Number = NaN;
         var snapshot:Image = null;
         var starling:Starling = this.stage !== null ? this.stage.starling : Starling.current;
         if(this._updateSnapshotOnScaleChange)
         {
            this.getTransformationMatrix(this.stage,HELPER_MATRIX);
            globalScaleX = matrixToScaleX(HELPER_MATRIX);
            globalScaleY = matrixToScaleY(HELPER_MATRIX);
            if(globalScaleX != this._lastGlobalScaleX || globalScaleY != this._lastGlobalScaleY || starling.contentScaleFactor != this._lastContentScaleFactor)
            {
               this.invalidate("size");
               this.validate();
            }
         }
         if(this._needsTextureUpdate)
         {
            this._needsTextureUpdate = false;
            if(this._text.length > 0)
            {
               if(this._useSnapshotDelayWorkaround)
               {
                  this.addEventListener("enterFrame",enterFrameHandler);
               }
               else
               {
                  this.refreshSnapshot();
               }
            }
         }
         if(this.textSnapshot !== null)
         {
            scaleFactor = starling.contentScaleFactor;
            if(!this._nativeFilters || this._nativeFilters.length == 0)
            {
               offsetX = 0;
               offsetY = 0;
            }
            else
            {
               offsetX = this._textSnapshotOffsetX / scaleFactor;
               offsetY = this._textSnapshotOffsetY / scaleFactor;
            }
            offsetY += this._verticalAlignOffsetY * scaleFactor;
            snapshotIndex = -1;
            totalBitmapWidth = this._snapshotWidth;
            totalBitmapHeight = this._snapshotHeight;
            xPosition = offsetX;
            yPosition = offsetY;
            do
            {
               currentBitmapWidth = totalBitmapWidth;
               if(currentBitmapWidth > this._maxTextureDimensions)
               {
                  currentBitmapWidth = this._maxTextureDimensions;
               }
               do
               {
                  currentBitmapHeight = totalBitmapHeight;
                  if(currentBitmapHeight > this._maxTextureDimensions)
                  {
                     currentBitmapHeight = this._maxTextureDimensions;
                  }
                  if(snapshotIndex < 0)
                  {
                     snapshot = this.textSnapshot;
                     snapshot.visible = this._text.length > 0 && this._snapshotWidth > 0 && this._snapshotHeight > 0;
                  }
                  else
                  {
                     snapshot = this.textSnapshots[snapshotIndex];
                  }
                  snapshot.pixelSnapping = this._pixelSnapping;
                  snapshot.x = xPosition / scaleFactor;
                  snapshot.y = yPosition / scaleFactor;
                  snapshotIndex++;
                  yPosition += currentBitmapHeight;
               }
               while(totalBitmapHeight -= currentBitmapHeight, totalBitmapHeight > 0);
               xPosition += currentBitmapWidth;
               totalBitmapWidth -= currentBitmapWidth;
               yPosition = offsetY;
               totalBitmapHeight = this._snapshotHeight;
            }
            while(totalBitmapWidth > 0);
         }
         super.render(painter);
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
         var starling:Starling = null;
         var scaleFactor:Number = NaN;
         if(this.textField === null)
         {
            this.textField = new TextField();
            starling = this.stage !== null ? this.stage.starling : Starling.current;
            scaleFactor = starling.contentScaleFactor;
            this.textField.scaleX = scaleFactor;
            this.textField.scaleY = scaleFactor;
            this.textField.mouseEnabled = this.textField.mouseWheelEnabled = false;
            this.textField.selectable = false;
            this.textField.multiline = true;
         }
      }
      
      override protected function draw() : void
      {
         var sizeInvalid:Boolean = this.isInvalid("size");
         this.commit();
         this._hasMeasured = false;
         sizeInvalid = this.autoSizeIfNeeded() || sizeInvalid;
         this._verticalAlignOffsetY = this.getVerticalAlignOffsetY();
         this.layout(sizeInvalid);
      }
      
      protected function commit() : void
      {
         var stylesInvalid:Boolean = this.isInvalid("styles");
         var dataInvalid:Boolean = this.isInvalid("data");
         var stateInvalid:Boolean = this.isInvalid("state");
         if(stylesInvalid || stateInvalid)
         {
            this.refreshTextFormat();
         }
         if(stylesInvalid)
         {
            this.textField.antiAliasType = this._antiAliasType;
            this.textField.background = this._background;
            this.textField.backgroundColor = this._backgroundColor;
            this.textField.border = this._border;
            this.textField.borderColor = this._borderColor;
            this.textField.condenseWhite = this._condenseWhite;
            this.textField.displayAsPassword = this._displayAsPassword;
            this.textField.gridFitType = this._gridFitType;
            this.textField.sharpness = this._sharpness;
            this.textField.thickness = this._thickness;
            this.textField.filters = this._nativeFilters;
         }
         if(dataInvalid || stylesInvalid || stateInvalid)
         {
            this.textField.wordWrap = this._wordWrap;
            if(this._styleSheet)
            {
               this.textField.embedFonts = this._embedFonts;
               this.textField.styleSheet = this._styleSheet;
            }
            else
            {
               if(!this._embedFonts && this._currentTextFormat === this._fontStylesTextFormat)
               {
                  this.textField.embedFonts = SystemUtil.isEmbeddedFont(this._currentTextFormat.font,this._currentTextFormat.bold,this._currentTextFormat.italic,"embedded");
               }
               else
               {
                  this.textField.embedFonts = this._embedFonts;
               }
               this.textField.styleSheet = null;
               this.textField.defaultTextFormat = this._currentTextFormat;
            }
            if(this._isHTML)
            {
               this.textField.htmlText = this._text;
            }
            else
            {
               this.textField.text = this._text;
            }
         }
      }
      
      protected function measure(result:Point = null) : Point
      {
         var hackWorkaround:Number = NaN;
         if(!result)
         {
            result = new Point();
         }
         var needsWidth:Boolean = this._explicitWidth !== this._explicitWidth;
         var needsHeight:Boolean = this._explicitHeight !== this._explicitHeight;
         this.textField.autoSize = "left";
         this.textField.wordWrap = false;
         var starling:Starling = this.stage !== null ? this.stage.starling : Starling.current;
         var scaleFactor:Number = starling.contentScaleFactor;
         var gutterDimensionsOffset:Number = 4;
         if(this._useGutter || this._border)
         {
            gutterDimensionsOffset = 0;
         }
         var newWidth:Number = this._explicitWidth;
         if(needsWidth)
         {
            hackWorkaround = this.textField.width;
            newWidth = this.textField.width / scaleFactor - gutterDimensionsOffset;
            if(newWidth < this._explicitMinWidth)
            {
               newWidth = this._explicitMinWidth;
            }
            else if(newWidth > this._explicitMaxWidth)
            {
               newWidth = this._explicitMaxWidth;
            }
         }
         if(!needsWidth || this.textField.width / scaleFactor - gutterDimensionsOffset > newWidth)
         {
            this.textField.width = newWidth + gutterDimensionsOffset;
            this.textField.wordWrap = this._wordWrap;
         }
         var newHeight:Number = this._explicitHeight;
         if(needsHeight)
         {
            newHeight = this.textField.height / scaleFactor - gutterDimensionsOffset;
            newHeight = roundUpToNearest(newHeight,0.05);
            if(newHeight < this._explicitMinHeight)
            {
               newHeight = this._explicitMinHeight;
            }
            else if(newHeight > this._explicitMaxHeight)
            {
               newHeight = this._explicitMaxHeight;
            }
         }
         this.textField.autoSize = "none";
         this.textField.width = this.actualWidth + gutterDimensionsOffset;
         this.textField.height = this.actualHeight + gutterDimensionsOffset;
         result.x = newWidth;
         result.y = newHeight;
         this._hasMeasured = true;
         return result;
      }
      
      protected function layout(sizeInvalid:Boolean) : void
      {
         var stylesInvalid:Boolean = this.isInvalid("styles");
         var dataInvalid:Boolean = this.isInvalid("data");
         var stateInvalid:Boolean = this.isInvalid("state");
         var starling:Starling = this.stage !== null ? this.stage.starling : Starling.current;
         var scaleFactor:Number = starling.contentScaleFactor;
         var gutterDimensionsOffset:Number = 4;
         if(this._useGutter || this._border)
         {
            gutterDimensionsOffset = 0;
         }
         if(!this._hasMeasured && this._wordWrap)
         {
            this.textField.autoSize = "left";
            this.textField.wordWrap = false;
            if(this.textField.width / scaleFactor - gutterDimensionsOffset > this.actualWidth)
            {
               this.textField.wordWrap = true;
            }
            this.textField.autoSize = "none";
            this.textField.width = this.actualWidth + gutterDimensionsOffset;
         }
         if(sizeInvalid)
         {
            this.textField.width = this.actualWidth + gutterDimensionsOffset;
            this.textField.height = this.actualHeight + gutterDimensionsOffset;
            this.calculateSnapshotDimensions();
         }
         if(stylesInvalid || dataInvalid || stateInvalid || this._needsNewTexture || this.actualWidth != this._previousActualWidth || this.actualHeight != this._previousActualHeight)
         {
            this._previousActualWidth = this.actualWidth;
            this._previousActualHeight = this.actualHeight;
            this._needsTextureUpdate = true;
            this.setRequiresRedraw();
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
         this.measure(HELPER_POINT);
         var newWidth:Number = this._explicitWidth;
         if(needsWidth)
         {
            newWidth = HELPER_POINT.x;
         }
         var newHeight:Number = this._explicitHeight;
         if(needsHeight)
         {
            newHeight = HELPER_POINT.y;
         }
         var newMinWidth:Number = this._explicitMinWidth;
         if(needsMinWidth)
         {
            if(needsWidth)
            {
               newMinWidth = 0;
            }
            else
            {
               newMinWidth = newWidth;
            }
         }
         var newMinHeight:Number = this._explicitMinHeight;
         if(needsMinHeight)
         {
            newMinHeight = newHeight;
         }
         return this.saveMeasurements(newWidth,newHeight,newMinWidth,newMinHeight);
      }
      
      protected function measureNativeFilters(bitmapData:BitmapData, result:Rectangle = null) : Rectangle
      {
         var i:int = 0;
         var filter:BitmapFilter = null;
         var filterRect:Rectangle = null;
         var filterX:Number = NaN;
         var filterY:Number = NaN;
         var filterWidth:Number = NaN;
         var filterHeight:Number = NaN;
         if(!result)
         {
            result = new Rectangle();
         }
         var resultX:Number = 0;
         var resultY:Number = 0;
         var resultWidth:Number = 0;
         var resultHeight:Number = 0;
         var filterCount:int = int(this._nativeFilters.length);
         for(i = 0; i < filterCount; )
         {
            filter = this._nativeFilters[i];
            filterRect = bitmapData.generateFilterRect(bitmapData.rect,filter);
            filterX = filterRect.x;
            filterY = filterRect.y;
            filterWidth = filterRect.width;
            filterHeight = filterRect.height;
            if(resultX > filterX)
            {
               resultX = filterX;
            }
            if(resultY > filterY)
            {
               resultY = filterY;
            }
            if(resultWidth < filterWidth)
            {
               resultWidth = filterWidth;
            }
            if(resultHeight < filterHeight)
            {
               resultHeight = filterHeight;
            }
            i++;
         }
         result.setTo(resultX,resultY,resultWidth,resultHeight);
         return result;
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
            if(textFormat === null && this._selectedTextFormat !== null && this._stateContext is IToggle && Boolean(IToggle(this._stateContext).isSelected))
            {
               textFormat = this._selectedTextFormat;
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
         else
         {
            this._currentVerticalAlign = "top";
         }
         this._currentTextFormat = textFormat;
      }
      
      protected function getTextFormatFromFontStyles() : flash.text.TextFormat
      {
         var fontStylesFormat:starling.text.TextFormat = null;
         if(this.isInvalid("styles") || this.isInvalid("state"))
         {
            if(this._fontStyles !== null)
            {
               fontStylesFormat = this._fontStyles.getTextFormatForTarget(this);
            }
            if(fontStylesFormat !== null)
            {
               this._fontStylesTextFormat = fontStylesFormat.toNativeFormat(this._fontStylesTextFormat);
               this._currentVerticalAlign = fontStylesFormat.verticalAlign;
            }
            else if(this._fontStylesTextFormat === null)
            {
               this._fontStylesTextFormat = new flash.text.TextFormat();
               this._currentVerticalAlign = "top";
            }
         }
         return this._fontStylesTextFormat;
      }
      
      protected function getVerticalAlignOffsetY() : Number
      {
         var textFieldTextHeight:Number = this.textField.textHeight;
         if(textFieldTextHeight > this.actualHeight)
         {
            return 0;
         }
         if(this._currentVerticalAlign === "bottom")
         {
            return this.actualHeight - textFieldTextHeight;
         }
         if(this._currentVerticalAlign === "center")
         {
            return (this.actualHeight - textFieldTextHeight) / 2;
         }
         return 0;
      }
      
      protected function createTextureOnRestoreCallback(snapshot:Image) : void
      {
         var self:TextFieldTextRenderer = this;
         var texture:Texture = snapshot.texture;
         texture.root.onRestore = function():void
         {
            var starling:Starling = self.stage !== null ? self.stage.starling : Starling.current;
            var scaleFactor:Number = starling.contentScaleFactor;
            HELPER_MATRIX.identity();
            HELPER_MATRIX.scale(scaleFactor,scaleFactor);
            var bitmapData:BitmapData = self.drawTextFieldRegionToBitmapData(snapshot.x,snapshot.y,texture.nativeWidth,texture.nativeHeight);
            texture.root.uploadBitmapData(bitmapData);
            bitmapData.dispose();
         };
      }
      
      protected function drawTextFieldRegionToBitmapData(textFieldX:Number, textFieldY:Number, bitmapWidth:Number, bitmapHeight:Number, bitmapData:BitmapData = null) : BitmapData
      {
         var starling:Starling = this.stage !== null ? this.stage.starling : Starling.current;
         var scaleFactor:Number = starling.contentScaleFactor;
         var clipWidth:Number = this._snapshotVisibleWidth - textFieldX;
         var clipHeight:Number = this._snapshotVisibleHeight - textFieldY;
         if(!bitmapData || bitmapData.width != bitmapWidth || bitmapData.height != bitmapHeight)
         {
            if(bitmapData)
            {
               bitmapData.dispose();
            }
            bitmapData = new BitmapData(bitmapWidth,bitmapHeight,true,16711935);
         }
         else
         {
            bitmapData.fillRect(bitmapData.rect,16711935);
         }
         var gutterPositionOffset:Number = 2 * scaleFactor;
         if(this._useGutter || this._border)
         {
            gutterPositionOffset = 0;
         }
         HELPER_MATRIX.tx = -(textFieldX + gutterPositionOffset) - this._textSnapshotOffsetX;
         HELPER_MATRIX.ty = -(textFieldY + gutterPositionOffset) - this._textSnapshotOffsetY;
         HELPER_RECTANGLE.setTo(0,0,clipWidth,clipHeight);
         bitmapData.draw(this.textField,HELPER_MATRIX,null,null,HELPER_RECTANGLE);
         return bitmapData;
      }
      
      protected function calculateSnapshotDimensions() : void
      {
         var bitmapData:BitmapData = null;
         var starling:Starling = this.stage !== null ? this.stage.starling : Starling.current;
         var scaleFactor:Number = starling.contentScaleFactor;
         this._lastContentScaleFactor = scaleFactor;
         var rectangleSnapshotWidth:Number = Math.ceil(this.textField.width);
         var rectangleSnapshotHeight:Number = Math.ceil(this.textField.height);
         if(this._updateSnapshotOnScaleChange)
         {
            this.getTransformationMatrix(this.stage,HELPER_MATRIX);
            this._lastGlobalScaleX = matrixToScaleX(HELPER_MATRIX);
            this._lastGlobalScaleY = matrixToScaleY(HELPER_MATRIX);
            rectangleSnapshotWidth *= this._lastGlobalScaleX;
            rectangleSnapshotHeight *= this._lastGlobalScaleY;
         }
         if(rectangleSnapshotWidth >= 1 && rectangleSnapshotHeight >= 1 && this._nativeFilters !== null && this._nativeFilters.length > 0)
         {
            HELPER_MATRIX.identity();
            HELPER_MATRIX.scale(scaleFactor,scaleFactor);
            bitmapData = new BitmapData(rectangleSnapshotWidth,rectangleSnapshotHeight,true,16711935);
            bitmapData.draw(this.textField,HELPER_MATRIX,null,null,HELPER_RECTANGLE);
            this.measureNativeFilters(bitmapData,HELPER_RECTANGLE);
            bitmapData.dispose();
            bitmapData = null;
            this._textSnapshotOffsetX = HELPER_RECTANGLE.x;
            this._textSnapshotOffsetY = HELPER_RECTANGLE.y;
            rectangleSnapshotWidth = HELPER_RECTANGLE.width;
            rectangleSnapshotHeight = HELPER_RECTANGLE.height;
         }
         var point:Point = Pool.getPoint();
         calculateSnapshotTextureDimensions(rectangleSnapshotWidth,rectangleSnapshotHeight,this._maxTextureDimensions,starling.profile !== "baselineConstrained",point);
         this._snapshotWidth = point.x;
         this._snapshotHeight = point.y;
         this._snapshotVisibleWidth = rectangleSnapshotWidth;
         this._snapshotVisibleHeight = rectangleSnapshotHeight;
         Pool.putPoint(point);
         var textureRoot:ConcreteTexture = this.textSnapshot ? this.textSnapshot.texture.root : null;
         this._needsNewTexture = this._needsNewTexture || this.textSnapshot === null || textureRoot !== null && (textureRoot.scale != scaleFactor || this._snapshotWidth != textureRoot.nativeWidth || this._snapshotHeight != textureRoot.nativeHeight);
      }
      
      protected function refreshSnapshot() : void
      {
         var globalScaleX:Number = NaN;
         var globalScaleY:Number = NaN;
         var bitmapData:BitmapData = null;
         var currentBitmapWidth:Number = NaN;
         var currentBitmapHeight:Number = NaN;
         var newTexture:Texture = null;
         var snapshot:Image = null;
         var existingTexture:Texture = null;
         var snapshotCount:int = 0;
         var i:* = 0;
         if(this._snapshotWidth <= 0 || this._snapshotHeight <= 0)
         {
            return;
         }
         var starling:Starling = this.stage !== null ? this.stage.starling : Starling.current;
         var scaleFactor:Number = starling.contentScaleFactor;
         if(this._updateSnapshotOnScaleChange)
         {
            this.getTransformationMatrix(this.stage,HELPER_MATRIX);
            globalScaleX = matrixToScaleX(HELPER_MATRIX);
            globalScaleY = matrixToScaleY(HELPER_MATRIX);
         }
         HELPER_MATRIX.identity();
         HELPER_MATRIX.scale(scaleFactor,scaleFactor);
         if(this._updateSnapshotOnScaleChange)
         {
            HELPER_MATRIX.scale(globalScaleX,globalScaleY);
         }
         var totalBitmapWidth:Number = this._snapshotWidth;
         var totalBitmapHeight:Number = this._snapshotHeight;
         var xPosition:Number = 0;
         var yPosition:Number = 0;
         var snapshotIndex:int = -1;
         do
         {
            currentBitmapWidth = totalBitmapWidth;
            if(currentBitmapWidth > this._maxTextureDimensions)
            {
               currentBitmapWidth = this._maxTextureDimensions;
            }
            do
            {
               currentBitmapHeight = totalBitmapHeight;
               if(currentBitmapHeight > this._maxTextureDimensions)
               {
                  currentBitmapHeight = this._maxTextureDimensions;
               }
               bitmapData = this.drawTextFieldRegionToBitmapData(xPosition,yPosition,currentBitmapWidth,currentBitmapHeight,bitmapData);
               if(!this.textSnapshot || this._needsNewTexture)
               {
                  newTexture = Texture.empty(bitmapData.width / scaleFactor,bitmapData.height / scaleFactor,true,false,false,scaleFactor);
                  newTexture.root.uploadBitmapData(bitmapData);
               }
               snapshot = null;
               if(snapshotIndex >= 0)
               {
                  if(!this.textSnapshots)
                  {
                     this.textSnapshots = new Vector.<Image>(0);
                  }
                  else if(this.textSnapshots.length > snapshotIndex)
                  {
                     snapshot = this.textSnapshots[snapshotIndex];
                  }
               }
               else
               {
                  snapshot = this.textSnapshot;
               }
               if(!snapshot)
               {
                  snapshot = new Image(newTexture);
                  snapshot.pixelSnapping = true;
                  this.addChild(snapshot);
               }
               else if(this._needsNewTexture)
               {
                  snapshot.texture.dispose();
                  snapshot.texture = newTexture;
                  snapshot.readjustSize();
               }
               else
               {
                  existingTexture = snapshot.texture;
                  existingTexture.root.uploadBitmapData(bitmapData);
                  this.textSnapshot.setRequiresRedraw();
               }
               if(newTexture)
               {
                  this.createTextureOnRestoreCallback(snapshot);
               }
               if(snapshotIndex >= 0)
               {
                  this.textSnapshots[snapshotIndex] = snapshot;
               }
               else
               {
                  this.textSnapshot = snapshot;
               }
               snapshot.x = xPosition / scaleFactor;
               snapshot.y = yPosition / scaleFactor;
               if(this._updateSnapshotOnScaleChange)
               {
                  snapshot.scaleX = 1 / globalScaleX;
                  snapshot.scaleY = 1 / globalScaleY;
               }
               else
               {
                  snapshot.scale = 1;
               }
               snapshotIndex++;
               yPosition += currentBitmapHeight;
            }
            while(totalBitmapHeight -= currentBitmapHeight, totalBitmapHeight > 0);
            xPosition += currentBitmapWidth;
            totalBitmapWidth -= currentBitmapWidth;
            yPosition = 0;
            totalBitmapHeight = this._snapshotHeight;
         }
         while(totalBitmapWidth > 0);
         bitmapData.dispose();
         if(this.textSnapshots)
         {
            snapshotCount = int(this.textSnapshots.length);
            for(i = snapshotIndex; i < snapshotCount; )
            {
               snapshot = this.textSnapshots[i];
               snapshot.texture.dispose();
               snapshot.removeFromParent(true);
               i++;
            }
            if(snapshotIndex == 0)
            {
               this.textSnapshots = null;
            }
            else
            {
               this.textSnapshots.length = snapshotIndex;
            }
         }
         if(this._updateSnapshotOnScaleChange)
         {
            this._lastGlobalScaleX = globalScaleX;
            this._lastGlobalScaleY = globalScaleY;
            this._lastContentScaleFactor = scaleFactor;
         }
         this._needsNewTexture = false;
      }
      
      protected function enterFrameHandler(event:Event) : void
      {
         this.removeEventListener("enterFrame",enterFrameHandler);
         this.refreshSnapshot();
      }
   }
}

