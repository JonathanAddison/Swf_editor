package feathers.controls.text
{
   import feathers.core.IFeathersControl;
   import feathers.core.ITextRenderer;
   import feathers.core.IToggle;
   import feathers.skins.IStyleProvider;
   import feathers.text.BitmapFontTextFormat;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import starling.display.Image;
   import starling.display.MeshBatch;
   import starling.rendering.Painter;
   import starling.styles.MeshStyle;
   import starling.text.BitmapChar;
   import starling.text.BitmapFont;
   import starling.text.TextField;
   import starling.text.TextFormat;
   import starling.textures.Texture;
   import starling.utils.MathUtil;
   import starling.utils.Pool;
   
   public class BitmapFontTextRenderer extends BaseTextRenderer implements ITextRenderer
   {
      
      private static const CHARACTER_ID_SPACE:int = 32;
      
      private static const CHARACTER_ID_TAB:int = 9;
      
      private static const CHARACTER_ID_LINE_FEED:int = 10;
      
      private static const CHARACTER_ID_CARRIAGE_RETURN:int = 13;
      
      private static var CHARACTER_BUFFER:Vector.<CharLocation>;
      
      private static var CHAR_LOCATION_POOL:Vector.<CharLocation>;
      
      private static const FUZZY_MAX_WIDTH_PADDING:Number = 0.000001;
      
      public static var globalStyleProvider:IStyleProvider;
      
      private static const HELPER_RESULT:MeasureTextResult = new MeasureTextResult();
      
      protected var _characterBatch:MeshBatch = null;
      
      protected var _batchX:Number = 0;
      
      protected var _textFormatChanged:Boolean = true;
      
      protected var _currentFontStyles:TextFormat = null;
      
      protected var _fontStylesTextFormat:BitmapFontTextFormat;
      
      protected var _currentVerticalAlign:String;
      
      protected var _verticalAlignOffsetY:Number = 0;
      
      protected var _currentTextFormat:BitmapFontTextFormat;
      
      protected var _numLines:int = 0;
      
      protected var _textFormatForState:Object;
      
      protected var _textFormat:BitmapFontTextFormat;
      
      protected var _disabledTextFormat:BitmapFontTextFormat;
      
      protected var _selectedTextFormat:BitmapFontTextFormat;
      
      protected var _textureSmoothing:String = null;
      
      protected var _pixelSnapping:Boolean = true;
      
      protected var _breakLongWords:Boolean = false;
      
      protected var _truncateToFit:Boolean = true;
      
      protected var _truncationText:String = "...";
      
      protected var _useSeparateBatch:Boolean = true;
      
      protected var _defaultStyle:MeshStyle = null;
      
      protected var _style:MeshStyle = null;
      
      protected var _image:Image = null;
      
      private var _compilerWorkaround:Object;
      
      protected var _lastLayoutWidth:Number = 0;
      
      protected var _lastLayoutHeight:Number = 0;
      
      protected var _lastLayoutIsTruncated:Boolean = false;
      
      public function BitmapFontTextRenderer()
      {
         super();
         if(!CHAR_LOCATION_POOL)
         {
            CHAR_LOCATION_POOL = new Vector.<CharLocation>(0);
         }
         if(!CHARACTER_BUFFER)
         {
            CHARACTER_BUFFER = new Vector.<CharLocation>(0);
         }
         this.isQuickHitAreaEnabled = true;
      }
      
      public function get currentTextFormat() : BitmapFontTextFormat
      {
         return this._currentTextFormat;
      }
      
      override protected function get defaultStyleProvider() : IStyleProvider
      {
         return BitmapFontTextRenderer.globalStyleProvider;
      }
      
      override public function set maxWidth(value:Number) : void
      {
         var needsInvalidate:Boolean = value > this._explicitMaxWidth && this._lastLayoutIsTruncated;
         super.maxWidth = value;
         if(needsInvalidate)
         {
            this.invalidate("size");
         }
      }
      
      public function get numLines() : int
      {
         return this._numLines;
      }
      
      public function get textFormat() : BitmapFontTextFormat
      {
         return this._textFormat;
      }
      
      public function set textFormat(value:BitmapFontTextFormat) : void
      {
         if(this._textFormat == value)
         {
            return;
         }
         this._textFormat = value;
         this.invalidate("styles");
      }
      
      public function get disabledTextFormat() : BitmapFontTextFormat
      {
         return this._disabledTextFormat;
      }
      
      public function set disabledTextFormat(value:BitmapFontTextFormat) : void
      {
         if(this._disabledTextFormat == value)
         {
            return;
         }
         this._disabledTextFormat = value;
         this.invalidate("styles");
      }
      
      public function get selectedTextFormat() : BitmapFontTextFormat
      {
         return this._selectedTextFormat;
      }
      
      public function set selectedTextFormat(value:BitmapFontTextFormat) : void
      {
         if(this._selectedTextFormat == value)
         {
            return;
         }
         this._selectedTextFormat = value;
         this.invalidate("styles");
      }
      
      public function get textureSmoothing() : String
      {
         return this._textureSmoothing;
      }
      
      public function set textureSmoothing(value:String) : void
      {
         if(this._textureSmoothing == value)
         {
            return;
         }
         this._textureSmoothing = value;
         this.invalidate("styles");
      }
      
      public function get pixelSnapping() : Boolean
      {
         return _pixelSnapping;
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
      
      public function get breakLongWords() : Boolean
      {
         return _breakLongWords;
      }
      
      public function set breakLongWords(value:Boolean) : void
      {
         if(this._breakLongWords === value)
         {
            return;
         }
         this._breakLongWords = value;
         this.invalidate("styles");
      }
      
      public function get truncateToFit() : Boolean
      {
         return _truncateToFit;
      }
      
      public function set truncateToFit(value:Boolean) : void
      {
         if(this._truncateToFit == value)
         {
            return;
         }
         this._truncateToFit = value;
         this.invalidate("data");
      }
      
      public function get truncationText() : String
      {
         return _truncationText;
      }
      
      public function set truncationText(value:String) : void
      {
         if(this._truncationText == value)
         {
            return;
         }
         this._truncationText = value;
         this.invalidate("data");
      }
      
      public function get useSeparateBatch() : Boolean
      {
         return this._useSeparateBatch;
      }
      
      public function set useSeparateBatch(value:Boolean) : void
      {
         if(this._useSeparateBatch == value)
         {
            return;
         }
         this._useSeparateBatch = value;
         this.invalidate("styles");
      }
      
      public function get style() : MeshStyle
      {
         return this._style;
      }
      
      public function set style(value:MeshStyle) : void
      {
         if(this._style == value)
         {
            return;
         }
         this._style = value;
         this.invalidate("styles");
      }
      
      public function get baseline() : Number
      {
         if(this._currentTextFormat === null)
         {
            return 0;
         }
         var font:BitmapFont = this._currentTextFormat.font;
         var formatSize:Number = this._currentTextFormat.size;
         var fontSizeScale:Number = formatSize / font.size;
         if(fontSizeScale !== fontSizeScale)
         {
            fontSizeScale = 1;
         }
         var baseline:Number = font.baseline;
         this._compilerWorkaround = baseline;
         if(baseline !== baseline)
         {
            return font.lineHeight * fontSizeScale;
         }
         return baseline * fontSizeScale;
      }
      
      override public function render(painter:Painter) : void
      {
         this._characterBatch.x = this._batchX;
         this._characterBatch.y = this._verticalAlignOffsetY;
         super.render(painter);
      }
      
      public function measureText(result:Point = null) : Point
      {
         return this.measureTextInternal(result,true);
      }
      
      public function getTextFormatForState(state:String) : BitmapFontTextFormat
      {
         if(this._textFormatForState === null)
         {
            return null;
         }
         return BitmapFontTextFormat(this._textFormatForState[state]);
      }
      
      public function setTextFormatForState(state:String, textFormat:BitmapFontTextFormat) : void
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
         if(this._characterBatch === null)
         {
            this._characterBatch = new MeshBatch();
            this._characterBatch.touchable = false;
            this.addChild(this._characterBatch);
         }
      }
      
      override protected function draw() : void
      {
         var sizeInvalid:Boolean = false;
         var dataInvalid:Boolean = this.isInvalid("data");
         var stylesInvalid:Boolean = this.isInvalid("styles");
         var stateInvalid:Boolean = this.isInvalid("state");
         if(stylesInvalid || stateInvalid)
         {
            this.refreshTextFormat();
         }
         if(stylesInvalid)
         {
            this._characterBatch.pixelSnapping = this._pixelSnapping;
            this._characterBatch.batchable = !this._useSeparateBatch;
         }
         var newWidth:Number = this._explicitWidth;
         if(newWidth !== newWidth)
         {
            newWidth = this._explicitMaxWidth;
         }
         if(this._wordWrap)
         {
            sizeInvalid = newWidth != this._lastLayoutWidth;
         }
         else
         {
            sizeInvalid = newWidth < this._lastLayoutWidth;
            if(!sizeInvalid)
            {
               sizeInvalid = this._lastLayoutIsTruncated && newWidth != this._lastLayoutWidth;
            }
            if(!sizeInvalid)
            {
               sizeInvalid = this._currentTextFormat.align !== "left";
            }
         }
         if(dataInvalid || sizeInvalid || stylesInvalid || this._textFormatChanged)
         {
            this._textFormatChanged = false;
            this._characterBatch.clear();
            if(!this._currentTextFormat || this._text === null)
            {
               this.saveMeasurements(0,0,0,0);
               return;
            }
            this.layoutCharacters(HELPER_RESULT);
            if(this._style !== null)
            {
               this._characterBatch.style = this._style;
            }
            else
            {
               this._defaultStyle = this._currentTextFormat.font.getDefaultMeshStyle(this._defaultStyle,this._currentFontStyles,null);
               if(this._defaultStyle)
               {
                  this._characterBatch.style = this._defaultStyle;
               }
            }
            this._lastLayoutWidth = HELPER_RESULT.width;
            this._lastLayoutHeight = HELPER_RESULT.height;
            this._lastLayoutIsTruncated = HELPER_RESULT.isTruncated;
         }
         this.saveMeasurements(this._lastLayoutWidth,this._lastLayoutHeight,this._lastLayoutWidth,this._lastLayoutHeight);
         this._verticalAlignOffsetY = this.getVerticalAlignOffsetY();
      }
      
      protected function layoutCharacters(result:MeasureTextResult = null) : MeasureTextResult
      {
         var point:Point = null;
         var truncatedText:String = null;
         var i:int = 0;
         var charID:int = 0;
         var xAdvance:Number = NaN;
         var currentCharIsWhitespace:Boolean = false;
         var previousCharIsWhitespace:Boolean = false;
         var previousCharData:BitmapChar = null;
         var charWidth:Number = NaN;
         var charLocation:CharLocation = null;
         var align:String = null;
         if(!result)
         {
            result = new MeasureTextResult();
         }
         this._numLines = 1;
         var font:BitmapFont = this._currentTextFormat.font;
         var customSize:Number = this._currentTextFormat.size;
         var customLetterSpacing:Number = this._currentTextFormat.letterSpacing;
         var isKerningEnabled:Boolean = this._currentTextFormat.isKerningEnabled;
         var scale:Number = customSize / font.size;
         if(scale !== scale)
         {
            scale = 1;
         }
         var lineHeight:Number = font.lineHeight * scale + this._currentTextFormat.leading;
         var offsetX:Number = font.offsetX * scale;
         var offsetY:Number = font.offsetY * scale;
         var hasExplicitWidth:Boolean = this._explicitWidth === this._explicitWidth;
         var isAligned:Boolean = this._currentTextFormat.align != "left";
         var maxLineWidth:Number = hasExplicitWidth ? this._explicitWidth : this._explicitMaxWidth;
         if(isAligned && maxLineWidth == Infinity)
         {
            point = Pool.getPoint();
            this.measureText(point);
            maxLineWidth = point.x;
            Pool.putPoint(point);
         }
         var textToDraw:String = this._text;
         if(this._truncateToFit)
         {
            truncatedText = this.getTruncatedText(maxLineWidth);
            result.isTruncated = truncatedText !== textToDraw;
            textToDraw = truncatedText;
         }
         else
         {
            result.isTruncated = false;
         }
         CHARACTER_BUFFER.length = 0;
         var maxX:Number = 0;
         var currentX:Number = 0;
         var currentY:Number = 0;
         var previousCharID:Number = NaN;
         var isWordComplete:Boolean = false;
         var startXOfPreviousWord:Number = 0;
         var widthOfWhitespaceAfterWord:Number = 0;
         var wordLength:int = 0;
         var wordCountForLine:int = 0;
         var charData:BitmapChar = null;
         var charCount:int = int(textToDraw ? textToDraw.length : 0);
         for(i = 0; i < charCount; )
         {
            isWordComplete = false;
            charID = textToDraw.charCodeAt(i);
            if(charID == 10 || charID == 13)
            {
               currentX -= customLetterSpacing;
               if(charData !== null)
               {
                  currentX -= (charData.xAdvance - charData.width) * scale;
               }
               if(currentX < 0)
               {
                  currentX = 0;
               }
               if(this._wordWrap || isAligned)
               {
                  this.alignBuffer(maxLineWidth,currentX,0);
                  this.addBufferToBatch(0);
               }
               if(maxX < currentX)
               {
                  maxX = currentX;
               }
               previousCharID = NaN;
               currentX = 0;
               currentY += lineHeight;
               startXOfPreviousWord = 0;
               widthOfWhitespaceAfterWord = 0;
               wordLength = 0;
               wordCountForLine = 0;
               this._numLines++;
            }
            else
            {
               charData = font.getChar(charID);
               if(charData === null)
               {
                  trace("Missing character " + String.fromCharCode(charID) + " in font " + font.name + ".");
               }
               else
               {
                  if(isKerningEnabled && previousCharID === previousCharID)
                  {
                     currentX += charData.getKerning(previousCharID) * scale;
                  }
                  xAdvance = charData.xAdvance * scale;
                  if(this._wordWrap)
                  {
                     currentCharIsWhitespace = charID == 32 || charID == 9;
                     previousCharIsWhitespace = previousCharID == 32 || previousCharID == 9;
                     if(currentCharIsWhitespace)
                     {
                        if(!previousCharIsWhitespace)
                        {
                           previousCharData = font.getChar(previousCharID);
                           widthOfWhitespaceAfterWord = customLetterSpacing + (previousCharData.xAdvance - previousCharData.width) * scale;
                        }
                        widthOfWhitespaceAfterWord += xAdvance;
                     }
                     else if(previousCharIsWhitespace)
                     {
                        startXOfPreviousWord = currentX;
                        wordLength = 0;
                        wordCountForLine++;
                        isWordComplete = true;
                     }
                     if(isWordComplete && !isAligned)
                     {
                        this.addBufferToBatch(0);
                     }
                     charWidth = charData.width * scale;
                     if(!currentCharIsWhitespace && (wordCountForLine > 0 || this._breakLongWords) && currentX + charWidth - maxLineWidth > 0.000001)
                     {
                        if(wordCountForLine == 0)
                        {
                           wordLength = 0;
                           startXOfPreviousWord = currentX;
                           widthOfWhitespaceAfterWord = 0;
                           if(previousCharID === previousCharID)
                           {
                              previousCharData = font.getChar(previousCharID);
                              widthOfWhitespaceAfterWord = customLetterSpacing + (previousCharData.xAdvance - previousCharData.width) * scale;
                           }
                           if(!isAligned)
                           {
                              this.addBufferToBatch(0);
                           }
                        }
                        if(isAligned)
                        {
                           this.trimBuffer(wordLength);
                           this.alignBuffer(maxLineWidth,startXOfPreviousWord - widthOfWhitespaceAfterWord,wordLength);
                           this.addBufferToBatch(wordLength);
                        }
                        this.moveBufferedCharacters(-startXOfPreviousWord,lineHeight,0);
                        widthOfWhitespaceAfterWord = startXOfPreviousWord - widthOfWhitespaceAfterWord;
                        if(maxX < widthOfWhitespaceAfterWord)
                        {
                           maxX = widthOfWhitespaceAfterWord;
                        }
                        previousCharID = NaN;
                        currentX -= startXOfPreviousWord;
                        currentY += lineHeight;
                        startXOfPreviousWord = 0;
                        widthOfWhitespaceAfterWord = 0;
                        wordLength = 0;
                        isWordComplete = false;
                        wordCountForLine = 0;
                        this._numLines++;
                     }
                  }
                  if(this._wordWrap || isAligned)
                  {
                     charLocation = CHAR_LOCATION_POOL.length > 0 ? CHAR_LOCATION_POOL.shift() : new CharLocation();
                     charLocation.char = charData;
                     charLocation.x = currentX + offsetX + charData.xOffset * scale;
                     charLocation.y = currentY + offsetY + charData.yOffset * scale;
                     charLocation.scale = scale;
                     CHARACTER_BUFFER[CHARACTER_BUFFER.length] = charLocation;
                     wordLength++;
                  }
                  else
                  {
                     this.addCharacterToBatch(charData,currentX + offsetX + charData.xOffset * scale,currentY + offsetY + charData.yOffset * scale,scale);
                  }
                  currentX += xAdvance + customLetterSpacing;
                  previousCharID = charID;
               }
            }
            i++;
         }
         currentX -= customLetterSpacing;
         if(charData !== null)
         {
            currentX -= (charData.xAdvance - charData.width) * scale;
         }
         if(currentX < 0)
         {
            currentX = 0;
         }
         if(this._wordWrap || isAligned)
         {
            this.alignBuffer(maxLineWidth,currentX,0);
            this.addBufferToBatch(0);
         }
         if(this._wordWrap)
         {
            while(currentX > maxLineWidth && !MathUtil.isEquivalent(currentX,maxLineWidth))
            {
               currentX -= maxLineWidth;
               currentY += lineHeight;
               if(maxLineWidth == 0)
               {
                  break;
               }
            }
         }
         if(maxX < currentX)
         {
            maxX = currentX;
         }
         if(isAligned && !hasExplicitWidth)
         {
            align = this._currentTextFormat.align;
            if(align == "center")
            {
               this._batchX = (maxX - maxLineWidth) / 2;
            }
            else if(align == "right")
            {
               this._batchX = maxX - maxLineWidth;
            }
         }
         else
         {
            this._batchX = 0;
         }
         this._characterBatch.x = this._batchX;
         result.width = maxX;
         result.height = currentY + lineHeight - this._currentTextFormat.leading;
         return result;
      }
      
      protected function trimBuffer(skipCount:int) : void
      {
         var i:int = 0;
         var charLocation:CharLocation = null;
         var charData:BitmapChar = null;
         var charID:int = 0;
         var countToRemove:int = 0;
         var charCount:int = CHARACTER_BUFFER.length - skipCount;
         for(i = charCount - 1; i >= 0; )
         {
            charLocation = CHARACTER_BUFFER[i];
            charData = charLocation.char;
            charID = charData.charID;
            if(!(charID == 32 || charID == 9))
            {
               break;
            }
            countToRemove++;
            i--;
         }
         if(countToRemove > 0)
         {
            CHARACTER_BUFFER.splice(i + 1,countToRemove);
         }
      }
      
      protected function alignBuffer(maxLineWidth:Number, currentLineWidth:Number, skipCount:int) : void
      {
         var align:String = this._currentTextFormat.align;
         if(align == "center")
         {
            this.moveBufferedCharacters(Math.round((maxLineWidth - currentLineWidth) / 2),0,skipCount);
         }
         else if(align == "right")
         {
            this.moveBufferedCharacters(maxLineWidth - currentLineWidth,0,skipCount);
         }
      }
      
      protected function addBufferToBatch(skipCount:int) : void
      {
         var i:int = 0;
         var charLocation:CharLocation = null;
         var charCount:int = CHARACTER_BUFFER.length - skipCount;
         var pushIndex:int = int(CHAR_LOCATION_POOL.length);
         for(i = 0; i < charCount; )
         {
            charLocation = CHARACTER_BUFFER.shift();
            this.addCharacterToBatch(charLocation.char,charLocation.x,charLocation.y,charLocation.scale);
            charLocation.char = null;
            CHAR_LOCATION_POOL[pushIndex] = charLocation;
            pushIndex++;
            i++;
         }
      }
      
      protected function moveBufferedCharacters(xOffset:Number, yOffset:Number, skipCount:int) : void
      {
         var i:int = 0;
         var charLocation:CharLocation = null;
         var charCount:int = CHARACTER_BUFFER.length - skipCount;
         for(i = 0; i < charCount; )
         {
            charLocation = CHARACTER_BUFFER[i];
            charLocation.x = charLocation.x + xOffset;
            charLocation.y += yOffset;
            i++;
         }
      }
      
      protected function addCharacterToBatch(charData:BitmapChar, x:Number, y:Number, scale:Number, painter:Painter = null) : void
      {
         var texture:Texture = charData.texture;
         var frame:Rectangle = texture.frame;
         if(frame)
         {
            if(frame.width == 0 || frame.height == 0)
            {
               return;
            }
         }
         else if(texture.width == 0 || texture.height == 0)
         {
            return;
         }
         var font:BitmapFont = this._currentTextFormat.font;
         if(this._image === null)
         {
            this._image = new Image(texture);
         }
         else
         {
            this._image.texture = texture;
            this._image.readjustSize();
         }
         this._image.scaleX = scale;
         this._image.scaleY = scale;
         this._image.x = x;
         this._image.y = y;
         this._image.color = this._currentTextFormat.color;
         if(this._textureSmoothing !== null)
         {
            this._image.textureSmoothing = this._textureSmoothing;
         }
         else
         {
            this._image.textureSmoothing = font.smoothing;
         }
         if(painter !== null)
         {
            painter.pushState();
            painter.setStateTo(this._image.transformationMatrix);
            painter.batchMesh(this._image);
            painter.popState();
         }
         else
         {
            this._characterBatch.addMesh(this._image);
         }
      }
      
      protected function refreshTextFormat() : void
      {
         var textFormat:BitmapFontTextFormat = null;
         var currentState:String = null;
         if(this._stateContext !== null)
         {
            if(this._textFormatForState !== null)
            {
               currentState = this._stateContext.currentState;
               if(currentState in this._textFormatForState)
               {
                  textFormat = BitmapFontTextFormat(this._textFormatForState[currentState]);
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
            if(this._currentFontStyles === null)
            {
               this._currentFontStyles = new TextFormat();
            }
            this._currentFontStyles.size = textFormat.size;
         }
         if(this._currentTextFormat !== textFormat)
         {
            this._currentTextFormat = textFormat;
            this._textFormatChanged = true;
         }
      }
      
      protected function getTextFormatFromFontStyles() : BitmapFontTextFormat
      {
         var textFormat:TextFormat = null;
         var font:BitmapFont = null;
         if(this.isInvalid("styles") || this.isInvalid("state"))
         {
            if(this._fontStyles !== null)
            {
               textFormat = this._fontStyles.getTextFormatForTarget(this);
               this._currentFontStyles = textFormat;
            }
            if(textFormat !== null)
            {
               this._fontStylesTextFormat = new BitmapFontTextFormat(textFormat.font,textFormat.size,textFormat.color,textFormat.horizontalAlign,textFormat.leading);
               this._fontStylesTextFormat.isKerningEnabled = textFormat.kerning;
               this._fontStylesTextFormat.letterSpacing = textFormat.letterSpacing;
               this._currentVerticalAlign = textFormat.verticalAlign;
            }
            else if(this._fontStylesTextFormat === null)
            {
               if(!TextField.getBitmapFont("mini"))
               {
                  font = new BitmapFont();
                  TextField.registerCompositor(font,font.name);
               }
               this._fontStylesTextFormat = new BitmapFontTextFormat("mini",NaN,0);
               this._currentVerticalAlign = "top";
            }
         }
         return this._fontStylesTextFormat;
      }
      
      protected function measureTextInternal(result:Point, useExplicit:Boolean) : Point
      {
         var i:int = 0;
         var charID:int = 0;
         var xAdvance:Number = NaN;
         var currentCharIsWhitespace:Boolean = false;
         var previousCharIsWhitespace:Boolean = false;
         var previousCharData:BitmapChar = null;
         var charWidth:Number = NaN;
         if(!result)
         {
            result = new Point();
         }
         var needsWidth:Boolean = !useExplicit || this._explicitWidth !== this._explicitWidth;
         var needsHeight:Boolean = !useExplicit || this._explicitHeight !== this._explicitHeight;
         if(!needsWidth && !needsHeight)
         {
            result.x = this._explicitWidth;
            result.y = this._explicitHeight;
            return result;
         }
         if(this.isInvalid("styles") || this.isInvalid("state"))
         {
            this.refreshTextFormat();
         }
         if(!this._currentTextFormat || this._text === null)
         {
            result.setTo(0,0);
            return result;
         }
         var font:BitmapFont = this._currentTextFormat.font;
         var customSize:Number = this._currentTextFormat.size;
         var customLetterSpacing:Number = this._currentTextFormat.letterSpacing;
         var isKerningEnabled:Boolean = this._currentTextFormat.isKerningEnabled;
         var scale:Number = customSize / font.size;
         if(scale !== scale)
         {
            scale = 1;
         }
         var lineHeight:Number = font.lineHeight * scale + this._currentTextFormat.leading;
         var maxLineWidth:Number = this._explicitWidth;
         if(maxLineWidth !== maxLineWidth)
         {
            maxLineWidth = this._explicitMaxWidth;
         }
         var maxX:Number = 0;
         var currentX:Number = 0;
         var currentY:Number = 0;
         var previousCharID:Number = NaN;
         var charCount:int = this._text.length;
         var startXOfPreviousWord:Number = 0;
         var widthOfWhitespaceAfterWord:Number = 0;
         var wordCountForLine:int = 0;
         var line:String = "";
         var word:String = "";
         var charData:BitmapChar = null;
         for(i = 0; i < charCount; )
         {
            charID = this._text.charCodeAt(i);
            if(charID == 10 || charID == 13)
            {
               currentX -= customLetterSpacing;
               if(charData !== null)
               {
                  currentX -= (charData.xAdvance - charData.width) * scale;
               }
               if(currentX < 0)
               {
                  currentX = 0;
               }
               if(maxX < currentX)
               {
                  maxX = currentX;
               }
               previousCharID = NaN;
               currentX = 0;
               currentY += lineHeight;
               startXOfPreviousWord = 0;
               wordCountForLine = 0;
               widthOfWhitespaceAfterWord = 0;
            }
            else
            {
               charData = font.getChar(charID);
               if(charData === null)
               {
                  trace("Missing character " + String.fromCharCode(charID) + " in font " + font.name + ".");
               }
               else
               {
                  if(isKerningEnabled && previousCharID === previousCharID)
                  {
                     currentX += charData.getKerning(previousCharID) * scale;
                  }
                  xAdvance = charData.xAdvance * scale;
                  if(this._wordWrap)
                  {
                     currentCharIsWhitespace = charID == 32 || charID == 9;
                     previousCharIsWhitespace = previousCharID == 32 || previousCharID == 9;
                     if(currentCharIsWhitespace)
                     {
                        if(!previousCharIsWhitespace)
                        {
                           previousCharData = font.getChar(previousCharID);
                           widthOfWhitespaceAfterWord = customLetterSpacing + (previousCharData.xAdvance - previousCharData.width) * scale;
                        }
                        widthOfWhitespaceAfterWord += xAdvance;
                     }
                     else if(previousCharIsWhitespace)
                     {
                        startXOfPreviousWord = currentX;
                        wordCountForLine++;
                        line += word;
                        word = "";
                     }
                     charWidth = charData.width * scale;
                     if(!currentCharIsWhitespace && (wordCountForLine > 0 || this._breakLongWords) && currentX + charWidth > maxLineWidth)
                     {
                        if(wordCountForLine == 0)
                        {
                           startXOfPreviousWord = currentX;
                           if(previousCharID === previousCharID)
                           {
                              previousCharData = font.getChar(previousCharID);
                              widthOfWhitespaceAfterWord = customLetterSpacing + (previousCharData.xAdvance - previousCharData.width) * scale;
                           }
                        }
                        widthOfWhitespaceAfterWord = startXOfPreviousWord - widthOfWhitespaceAfterWord;
                        if(maxX < widthOfWhitespaceAfterWord)
                        {
                           maxX = widthOfWhitespaceAfterWord;
                        }
                        previousCharID = NaN;
                        currentX -= startXOfPreviousWord;
                        currentY += lineHeight;
                        startXOfPreviousWord = 0;
                        widthOfWhitespaceAfterWord = 0;
                        wordCountForLine = 0;
                        line = "";
                     }
                  }
                  currentX += xAdvance + customLetterSpacing;
                  previousCharID = charID;
                  word += String.fromCharCode(charID);
               }
            }
            i++;
         }
         currentX -= customLetterSpacing;
         if(charData !== null)
         {
            currentX -= (charData.xAdvance - charData.width) * scale;
         }
         if(currentX < 0)
         {
            currentX = 0;
         }
         if(this._wordWrap)
         {
            while(currentX > maxLineWidth && !MathUtil.isEquivalent(currentX,maxLineWidth))
            {
               currentX -= maxLineWidth;
               currentY += lineHeight;
               if(maxLineWidth == 0)
               {
                  break;
               }
            }
         }
         if(maxX < currentX)
         {
            maxX = currentX;
         }
         if(needsWidth)
         {
            result.x = maxX;
         }
         else
         {
            result.x = this._explicitWidth;
         }
         if(needsHeight)
         {
            result.y = currentY + lineHeight - this._currentTextFormat.leading;
         }
         else
         {
            result.y = this._explicitHeight;
         }
         return result;
      }
      
      protected function getTruncatedText(width:Number) : String
      {
         var i:* = 0;
         var charID:int = 0;
         var charData:BitmapChar = null;
         var currentKerning:Number = NaN;
         var charWidth:Number = NaN;
         var difference:Number = NaN;
         if(!this._text)
         {
            return "";
         }
         if(width == Infinity || this._wordWrap || this._text.indexOf(String.fromCharCode(10)) >= 0 || this._text.indexOf(String.fromCharCode(13)) >= 0)
         {
            return this._text;
         }
         var font:BitmapFont = this._currentTextFormat.font;
         var customSize:Number = this._currentTextFormat.size;
         var customLetterSpacing:Number = this._currentTextFormat.letterSpacing;
         var isKerningEnabled:Boolean = this._currentTextFormat.isKerningEnabled;
         var scale:Number = customSize / font.size;
         if(scale !== scale)
         {
            scale = 1;
         }
         var currentX:Number = 0;
         var previousCharID:Number = NaN;
         var charCount:int = this._text.length;
         var truncationIndex:* = -1;
         for(i = 0; i < charCount; )
         {
            charID = this._text.charCodeAt(i);
            charData = font.getChar(charID);
            if(charData !== null)
            {
               currentKerning = 0;
               if(isKerningEnabled && previousCharID === previousCharID)
               {
                  currentKerning = charData.getKerning(previousCharID) * scale;
               }
               charWidth = charData.width * scale;
               currentX += currentKerning + charWidth;
               if(currentX > width)
               {
                  difference = Math.abs(currentX - width);
                  if(difference > 0.000001)
                  {
                     truncationIndex = i;
                     currentX += charData.xAdvance * scale - charWidth;
                     break;
                  }
               }
               currentX += customLetterSpacing + charData.xAdvance * scale - charWidth;
               previousCharID = charID;
            }
            i++;
         }
         if(truncationIndex >= 0)
         {
            charCount = this._truncationText.length;
            for(i = 0; i < charCount; )
            {
               charID = this._truncationText.charCodeAt(i);
               charData = font.getChar(charID);
               if(charData !== null)
               {
                  currentKerning = 0;
                  if(isKerningEnabled && previousCharID === previousCharID)
                  {
                     currentKerning = charData.getKerning(previousCharID) * scale;
                  }
                  currentX += currentKerning + charData.xAdvance * scale + customLetterSpacing;
                  previousCharID = charID;
               }
               i++;
            }
            currentX -= customLetterSpacing;
            if(charData !== null)
            {
               currentX -= (charData.xAdvance - charData.width) * scale;
            }
            for(i = truncationIndex; i >= 0; )
            {
               charID = this._text.charCodeAt(i);
               previousCharID = i > 0 ? this._text.charCodeAt(i - 1) : NaN;
               charData = font.getChar(charID);
               if(charData !== null)
               {
                  currentKerning = 0;
                  if(isKerningEnabled && previousCharID === previousCharID)
                  {
                     currentKerning = charData.getKerning(previousCharID) * scale;
                  }
                  currentX -= currentKerning + charData.xAdvance * scale + customLetterSpacing;
                  if(currentX <= width)
                  {
                     return this._text.substr(0,i) + this._truncationText;
                  }
               }
               i--;
            }
            return this._truncationText;
         }
         return this._text;
      }
      
      protected function getVerticalAlignOffsetY() : Number
      {
         var font:BitmapFont = this._currentTextFormat.font;
         var customSize:Number = this._currentTextFormat.size;
         var scale:Number = customSize / font.size;
         if(scale !== scale)
         {
            scale = 1;
         }
         var lineHeight:Number = font.lineHeight * scale + this._currentTextFormat.leading;
         var textHeight:Number = this._numLines * lineHeight;
         if(textHeight > this.actualHeight)
         {
            return 0;
         }
         if(this._currentVerticalAlign === "bottom")
         {
            return this.actualHeight - textHeight;
         }
         if(this._currentVerticalAlign === "center")
         {
            return (this.actualHeight - textHeight) / 2;
         }
         return 0;
      }
   }
}

import starling.text.BitmapChar;

class CharLocation
{
   
   public var char:BitmapChar;
   
   public var scale:Number;
   
   public var x:Number;
   
   public var y:Number;
   
   public function CharLocation()
   {
      super();
   }
}
