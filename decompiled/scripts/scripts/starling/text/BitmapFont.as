package starling.text
{
   import flash.geom.Rectangle;
   import flash.utils.Dictionary;
   import starling.display.Image;
   import starling.display.MeshBatch;
   import starling.display.Sprite;
   import starling.styles.DistanceFieldStyle;
   import starling.styles.MeshStyle;
   import starling.textures.Texture;
   import starling.utils.StringUtil;
   
   public class BitmapFont implements ITextCompositor
   {
      
      public static const NATIVE_SIZE:int = -1;
      
      public static const MINI:String = "mini";
      
      private static const CHAR_MISSING:int = 0;
      
      private static const CHAR_TAB:int = 9;
      
      private static const CHAR_NEWLINE:int = 10;
      
      private static const CHAR_CARRIAGE_RETURN:int = 13;
      
      private static const CHAR_SPACE:int = 32;
      
      private static var sLines:Array = [];
      
      private static var sDefaultOptions:TextOptions = new TextOptions();
      
      private var _texture:Texture;
      
      private var _chars:Dictionary;
      
      private var _name:String;
      
      private var _size:Number;
      
      private var _lineHeight:Number;
      
      private var _baseline:Number;
      
      private var _offsetX:Number;
      
      private var _offsetY:Number;
      
      private var _padding:Number;
      
      private var _helperImage:Image;
      
      private var _type:String;
      
      private var _distanceFieldSpread:Number;
      
      public function BitmapFont(texture:Texture = null, fontData:* = null)
      {
         super();
         if(texture == null && fontData == null)
         {
            texture = MiniBitmapFont.texture;
            fontData = MiniBitmapFont.xml;
         }
         else if(texture == null || fontData == null)
         {
            throw new ArgumentError("Set both of the \'texture\' and \'fontData\' arguments to valid objects or leave both of them null.");
         }
         _name = "unknown";
         _lineHeight = _size = _baseline = 14;
         _offsetX = _offsetY = _padding = 0;
         _texture = texture;
         _chars = new Dictionary();
         _helperImage = new Image(texture);
         _type = "standard";
         _distanceFieldSpread = 0;
         addChar(0,new BitmapChar(0,null,0,0,0));
         parseFontData(fontData);
      }
      
      public function dispose() : void
      {
         if(_texture)
         {
            _texture.dispose();
         }
      }
      
      protected function parseFontData(data:*) : void
      {
         if(data is XML)
         {
            parseFontXml(data);
            return;
         }
         throw new ArgumentError("BitmapFont only supports XML data");
      }
      
      private function parseFontXml(fontXml:XML) : void
      {
         var id:int = 0;
         var xOffset:Number = NaN;
         var yOffset:Number = NaN;
         var xAdvance:Number = NaN;
         var region:Rectangle = null;
         var texture:Texture = null;
         var bitmapChar:BitmapChar = null;
         var first:int = 0;
         var second:int = 0;
         var amount:Number = NaN;
         var scale:Number = _texture.scale;
         var frame:Rectangle = _texture.frame;
         var frameX:Number = frame ? frame.x : 0;
         var frameY:Number = frame ? frame.y : 0;
         _name = StringUtil.clean(fontXml.info.@face);
         _size = parseFloat(fontXml.info.@size) / scale;
         _lineHeight = parseFloat(fontXml.common.@lineHeight) / scale;
         _baseline = parseFloat(fontXml.common.@base) / scale;
         if(fontXml.info.@smooth.toString() == "0")
         {
            smoothing = "none";
         }
         if(_size <= 0)
         {
            trace("[Starling] Warning: invalid font size in \'" + _name + "\' font.");
            _size = _size == 0 ? 16 : _size * -1;
         }
         if(fontXml.distanceField.length())
         {
            _distanceFieldSpread = parseFloat(fontXml.distanceField.@distanceRange);
            _type = fontXml.distanceField.@fieldType == "msdf" ? "multiChannelDistanceField" : "distanceField";
         }
         else
         {
            _distanceFieldSpread = 0;
            _type = "standard";
         }
         for each(var charElement:XML in fontXml.chars.char)
         {
            id = parseInt(charElement.@id);
            xOffset = parseFloat(charElement.@xoffset) / scale;
            yOffset = parseFloat(charElement.@yoffset) / scale;
            xAdvance = parseFloat(charElement.@xadvance) / scale;
            region = new Rectangle();
            region.x = parseFloat(charElement.@x) / scale + frameX;
            region.y = parseFloat(charElement.@y) / scale + frameY;
            region.width = parseFloat(charElement.@width) / scale;
            region.height = parseFloat(charElement.@height) / scale;
            texture = Texture.fromTexture(_texture,region);
            bitmapChar = new BitmapChar(id,texture,xOffset,yOffset,xAdvance);
            addChar(id,bitmapChar);
         }
         for each(var kerningElement:XML in fontXml.kernings.kerning)
         {
            first = parseInt(kerningElement.@first);
            second = parseInt(kerningElement.@second);
            amount = parseFloat(kerningElement.@amount) / scale;
            if(second in _chars)
            {
               getChar(second).addKerning(first,amount);
            }
         }
      }
      
      public function getChar(charID:int) : BitmapChar
      {
         return _chars[charID];
      }
      
      public function addChar(charID:int, bitmapChar:BitmapChar) : void
      {
         _chars[charID] = bitmapChar;
      }
      
      public function getCharIDs(out:Vector.<int> = null) : Vector.<int>
      {
         if(out == null)
         {
            out = new Vector.<int>(0);
         }
         for(var key in _chars)
         {
            out[out.length] = key;
         }
         return out;
      }
      
      public function hasChars(text:String) : Boolean
      {
         var charID:int = 0;
         var i:int = 0;
         if(text == null)
         {
            return true;
         }
         var numChars:int = text.length;
         for(i = 0; i < numChars; )
         {
            charID = text.charCodeAt(i);
            if(charID != 32 && charID != 9 && charID != 10 && charID != 13 && getChar(charID) == null)
            {
               return false;
            }
            i++;
         }
         return true;
      }
      
      public function createSprite(width:Number, height:Number, text:String, format:TextFormat, options:TextOptions = null) : Sprite
      {
         var i:int = 0;
         var charLocation:BitmapCharLocation = null;
         var char:Image = null;
         var charLocations:Vector.<BitmapCharLocation> = arrangeChars(width,height,text,format,options);
         var numChars:int = int(charLocations.length);
         var smoothing:String = this.smoothing;
         var sprite:Sprite = new Sprite();
         for(i = 0; i < numChars; )
         {
            charLocation = charLocations[i];
            char = charLocation.char.createImage();
            char.x = charLocation.x;
            char.y = charLocation.y;
            char.scale = charLocation.scale;
            char.color = format.color;
            char.textureSmoothing = smoothing;
            sprite.addChild(char);
            i++;
         }
         BitmapCharLocation.rechargePool();
         return sprite;
      }
      
      public function fillMeshBatch(meshBatch:MeshBatch, width:Number, height:Number, text:String, format:TextFormat, options:TextOptions = null) : void
      {
         var i:int = 0;
         var charLocation:BitmapCharLocation = null;
         var charLocations:Vector.<BitmapCharLocation> = arrangeChars(width,height,text,format,options);
         var numChars:int = int(charLocations.length);
         _helperImage.color = format.color;
         for(i = 0; i < numChars; )
         {
            charLocation = charLocations[i];
            _helperImage.texture = charLocation.char.texture;
            _helperImage.readjustSize();
            _helperImage.x = charLocation.x;
            _helperImage.y = charLocation.y;
            _helperImage.scale = charLocation.scale;
            meshBatch.addMeshAt(_helperImage);
            i++;
         }
         BitmapCharLocation.rechargePool();
      }
      
      public function clearMeshBatch(meshBatch:MeshBatch) : void
      {
         meshBatch.clear();
      }
      
      public function getDefaultMeshStyle(previousStyle:MeshStyle, format:TextFormat, options:TextOptions) : MeshStyle
      {
         var dfStyle:DistanceFieldStyle = null;
         var fontSize:Number = NaN;
         if(_type == "standard")
         {
            return null;
         }
         fontSize = format.size < 0 ? format.size * -_size : format.size;
         dfStyle = previousStyle as DistanceFieldStyle || new DistanceFieldStyle();
         dfStyle.multiChannel = _type == "multiChannelDistanceField";
         dfStyle.softness = _size / (fontSize * _distanceFieldSpread);
         return dfStyle;
      }
      
      public function arrangeChars(width:Number, height:Number, text:String, format:TextFormat, options:TextOptions) : Vector.<BitmapCharLocation>
      {
         var charLocation:BitmapCharLocation = null;
         var numChars:int = 0;
         var containerWidth:Number = NaN;
         var containerHeight:Number = NaN;
         var scale:Number = NaN;
         var j:int = 0;
         var i:int = 0;
         var lastWhiteSpace:* = 0;
         var lastCharID:int = 0;
         var currentX:Number = NaN;
         var currentY:Number = NaN;
         var currentLine:Vector.<BitmapCharLocation> = undefined;
         var lineFull:Boolean = false;
         var charID:int = 0;
         var char:BitmapChar = null;
         var numCharsToRemove:int = 0;
         var lineID:int = 0;
         var line:Vector.<BitmapCharLocation> = undefined;
         var xOffset:int = 0;
         var lastLocation:BitmapCharLocation = null;
         var right:Number = NaN;
         var c:int = 0;
         if(text == null || text.length == 0)
         {
            return BitmapCharLocation.vectorFromPool();
         }
         if(options == null)
         {
            options = sDefaultOptions;
         }
         var kerning:Boolean = format.kerning;
         var leading:Number = format.leading;
         var spacing:Number = format.letterSpacing;
         var hAlign:String = format.horizontalAlign;
         var vAlign:String = format.verticalAlign;
         var fontSize:Number = format.size;
         var autoScale:Boolean = options.autoScale;
         var wordWrap:Boolean = options.wordWrap;
         var finished:Boolean = false;
         if(fontSize < 0)
         {
            fontSize *= -_size;
         }
         while(!finished)
         {
            sLines.length = 0;
            scale = fontSize / _size;
            containerWidth = (width - 2 * _padding) / scale;
            containerHeight = (height - 2 * _padding) / scale;
            if(_size <= containerHeight)
            {
               lastWhiteSpace = -1;
               lastCharID = -1;
               currentX = 0;
               currentY = 0;
               currentLine = BitmapCharLocation.vectorFromPool();
               numChars = text.length;
               for(i = 0; i < numChars; )
               {
                  lineFull = false;
                  charID = text.charCodeAt(i);
                  char = getChar(charID);
                  if(charID == 10 || charID == 13)
                  {
                     lineFull = true;
                  }
                  else
                  {
                     if(char == null)
                     {
                        trace(StringUtil.format("[Starling] Character \'{0}\' (id: {1}) not found in \'{2}\'",text.charAt(i),charID,name));
                        charID = 0;
                        char = getChar(0);
                     }
                     if(charID == 32 || charID == 9)
                     {
                        lastWhiteSpace = i;
                     }
                     if(kerning)
                     {
                        currentX += char.getKerning(lastCharID);
                     }
                     charLocation = BitmapCharLocation.instanceFromPool(char);
                     charLocation.index = i;
                     charLocation.x = currentX + char.xOffset;
                     charLocation.y = currentY + char.yOffset;
                     currentLine[currentLine.length] = charLocation;
                     currentX += char.xAdvance + spacing;
                     lastCharID = charID;
                     if(charLocation.x + char.width > containerWidth)
                     {
                        if(wordWrap)
                        {
                           if(autoScale && lastWhiteSpace == -1)
                           {
                              break;
                           }
                           numCharsToRemove = lastWhiteSpace == -1 ? 1 : i - lastWhiteSpace;
                           for(j = 0; j < numCharsToRemove; )
                           {
                              currentLine.pop();
                              j++;
                           }
                           if(currentLine.length == 0)
                           {
                              break;
                           }
                           i -= numCharsToRemove;
                        }
                        else
                        {
                           if(autoScale)
                           {
                              break;
                           }
                           currentLine.pop();
                           while(i < numChars - 1 && text.charCodeAt(i) != 10)
                           {
                              i++;
                           }
                        }
                        lineFull = true;
                     }
                  }
                  if(i == numChars - 1)
                  {
                     sLines[sLines.length] = currentLine;
                     finished = true;
                  }
                  else if(lineFull)
                  {
                     sLines[sLines.length] = currentLine;
                     if(lastWhiteSpace == i)
                     {
                        currentLine.pop();
                     }
                     if(currentY + _lineHeight + leading + _size > containerHeight)
                     {
                        break;
                     }
                     currentLine = BitmapCharLocation.vectorFromPool();
                     currentX = 0;
                     currentY += _lineHeight + leading;
                     lastWhiteSpace = -1;
                     lastCharID = -1;
                  }
                  i++;
               }
            }
            if(autoScale && !finished && fontSize > 3)
            {
               fontSize -= 1;
            }
            else
            {
               finished = true;
            }
         }
         var finalLocations:Vector.<BitmapCharLocation> = BitmapCharLocation.vectorFromPool();
         var numLines:int = int(sLines.length);
         var bottom:Number = currentY + _lineHeight;
         var yOffset:int = 0;
         if(vAlign == "bottom")
         {
            yOffset = containerHeight - bottom;
         }
         else if(vAlign == "center")
         {
            yOffset = (containerHeight - bottom) / 2;
         }
         lineID = 0;
         while(lineID < numLines)
         {
            line = sLines[lineID];
            numChars = int(line.length);
            if(numChars != 0)
            {
               xOffset = 0;
               lastLocation = line[line.length - 1];
               right = lastLocation.x - lastLocation.char.xOffset + lastLocation.char.xAdvance;
               if(hAlign == "right")
               {
                  xOffset = containerWidth - right;
               }
               else if(hAlign == "center")
               {
                  xOffset = (containerWidth - right) / 2;
               }
               c = 0;
               while(c < numChars)
               {
                  charLocation = line[c];
                  charLocation.x = scale * (charLocation.x + xOffset + _offsetX) + _padding;
                  charLocation.y = scale * (charLocation.y + yOffset + _offsetY) + _padding;
                  charLocation.scale = scale;
                  if(charLocation.char.width > 0 && charLocation.char.height > 0)
                  {
                     finalLocations[finalLocations.length] = charLocation;
                  }
                  c++;
               }
            }
            lineID++;
         }
         return finalLocations;
      }
      
      public function get name() : String
      {
         return _name;
      }
      
      public function set name(value:String) : void
      {
         _name = value;
      }
      
      public function get size() : Number
      {
         return _size;
      }
      
      public function set size(value:Number) : void
      {
         _size = value;
      }
      
      public function get type() : String
      {
         return _type;
      }
      
      public function set type(value:String) : void
      {
         _type = value;
      }
      
      public function get distanceFieldSpread() : Number
      {
         return _distanceFieldSpread;
      }
      
      public function set distanceFieldSpread(value:Number) : void
      {
         _distanceFieldSpread = value;
      }
      
      public function get lineHeight() : Number
      {
         return _lineHeight;
      }
      
      public function set lineHeight(value:Number) : void
      {
         _lineHeight = value;
      }
      
      public function get smoothing() : String
      {
         return _helperImage.textureSmoothing;
      }
      
      public function set smoothing(value:String) : void
      {
         _helperImage.textureSmoothing = value;
      }
      
      public function get baseline() : Number
      {
         return _baseline;
      }
      
      public function set baseline(value:Number) : void
      {
         _baseline = value;
      }
      
      public function get offsetX() : Number
      {
         return _offsetX;
      }
      
      public function set offsetX(value:Number) : void
      {
         _offsetX = value;
      }
      
      public function get offsetY() : Number
      {
         return _offsetY;
      }
      
      public function set offsetY(value:Number) : void
      {
         _offsetY = value;
      }
      
      public function get padding() : Number
      {
         return _padding;
      }
      
      public function set padding(value:Number) : void
      {
         _padding = value;
      }
      
      public function get texture() : Texture
      {
         return _texture;
      }
   }
}

