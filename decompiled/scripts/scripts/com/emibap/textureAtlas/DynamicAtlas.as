package com.emibap.textureAtlas
{
   import flash.display.BitmapData;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.geom.ColorTransform;
   import flash.geom.Matrix;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.text.Font;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.utils.getQualifiedClassName;
   import starling.text.BitmapFont;
   import starling.text.TextField;
   import starling.textures.Texture;
   import starling.textures.TextureAtlas;
   
   public class DynamicAtlas
   {
      
      protected static const DEFAULT_CANVAS_WIDTH:Number = 2048;
      
      protected static var canvasWidth:Number = 2048;
      
      protected static var _items:Array;
      
      protected static var _canvas:Sprite;
      
      protected static var _currentLab:String;
      
      protected static var _x:Number;
      
      protected static var _y:Number;
      
      protected static var _bData:BitmapData;
      
      protected static var _mat:Matrix;
      
      protected static var _margin:Number;
      
      protected static var _preserveColor:Boolean;
      
      protected static var pivots:Object = {};
      
      public function DynamicAtlas()
      {
         super();
      }
      
      protected static function appendIntToString(num:int, numOfPlaces:int) : String
      {
         var i:int = 0;
         var numString:String = num.toString();
         var outString:String = "";
         for(i = 0; i < numOfPlaces - numString.length; )
         {
            outString += "0";
            i++;
         }
         return outString + numString;
      }
      
      protected static function layoutChildren() : void
      {
         var itm:TextureItem = null;
         var i:uint = 0;
         var xPos:Number = 0;
         var yPos:Number = 0;
         var maxY:Number = 0;
         var len:int = int(_items.length);
         for(i = 0; i < len; )
         {
            itm = _items[i];
            if(xPos + itm.width > canvasWidth)
            {
               xPos = 0;
               yPos += maxY;
               maxY = 0;
            }
            if(itm.height + 1 > maxY)
            {
               maxY = itm.height + 1;
            }
            itm.x = xPos;
            itm.y = yPos;
            xPos += itm.width + 1;
            i++;
         }
      }
      
      protected static function isEmbedded(fontFamily:String) : Boolean
      {
         var i:int = 0;
         var embeddedFonts:Vector.<Font> = Vector.<Font>(Font.enumerateFonts());
         i = embeddedFonts.length - 1;
         while(i > -1 && embeddedFonts[i].fontName != fontFamily)
         {
            i--;
         }
         return i > -1;
      }
      
      protected static function getRealBounds(clip:DisplayObject) : Rectangle
      {
         var j:int = 0;
         var clipFilters:Array = null;
         var clipFiltersLength:int = 0;
         var tmpBData:BitmapData = null;
         var filterRect:Rectangle = null;
         var bounds:Rectangle = clip.getBounds(clip.parent);
         bounds.x = Math.floor(bounds.x);
         bounds.y = Math.floor(bounds.y);
         bounds.height = Math.ceil(bounds.height);
         bounds.width = Math.ceil(bounds.width);
         var realBounds:Rectangle = new Rectangle(0,0,bounds.width + _margin * 2,bounds.height + _margin * 2);
         if(clip.filters.length > 0)
         {
            j = 0;
            clipFilters = clip.filters;
            clipFiltersLength = int(clipFilters.length);
            tmpBData = new BitmapData(realBounds.width,realBounds.height,false);
            filterRect = tmpBData.generateFilterRect(tmpBData.rect,clipFilters[j]);
            realBounds = realBounds.union(filterRect);
            tmpBData.dispose();
            while(++j < clipFiltersLength)
            {
               tmpBData = new BitmapData(filterRect.width,filterRect.height,true,0);
               filterRect = tmpBData.generateFilterRect(tmpBData.rect,clipFilters[j]);
               realBounds = realBounds.union(filterRect);
               tmpBData.dispose();
            }
         }
         realBounds.offset(bounds.x,bounds.y);
         realBounds.width = Math.max(realBounds.width,1);
         realBounds.height = Math.max(realBounds.height,1);
         tmpBData = null;
         return realBounds;
      }
      
      protected static function drawItem(clip:DisplayObject, name:String = "", baseName:String = "", clipColorTransform:ColorTransform = null, frameBounds:Rectangle = null) : TextureItem
      {
         var realBounds:Rectangle = getRealBounds(clip);
         _bData = new BitmapData(realBounds.width,realBounds.height,true,0);
         _mat = clip.transform.matrix;
         _mat.translate(-realBounds.x + _margin,-realBounds.y + _margin);
         _bData.draw(clip,_mat,_preserveColor ? clipColorTransform : null);
         var label:String = "";
         if(clip is MovieClip)
         {
            if(clip["currentLabel"] != _currentLab && clip["currentLabel"] != null)
            {
               _currentLab = clip["currentLabel"];
               label = _currentLab;
            }
         }
         if(frameBounds)
         {
            realBounds.x = frameBounds.x - realBounds.x;
            realBounds.y = frameBounds.y - realBounds.y;
            realBounds.width = frameBounds.width;
            realBounds.height = frameBounds.height;
         }
         var item:TextureItem = new TextureItem(_bData,name,label,realBounds.x,realBounds.y,realBounds.width,realBounds.height);
         _items.push(item);
         _canvas.addChild(item);
         _bData = null;
         return item;
      }
      
      public static function setCanvasWidth(width:int) : void
      {
         canvasWidth = width;
      }
      
      public static function getPivot(name:String) : Point
      {
         return pivots[name];
      }
      
      public static function fromClassVector(assets:Vector.<Class>, scaleFactor:Number = 1, margin:uint = 0, preserveColor:Boolean = true, checkBounds:Boolean = false) : TextureAtlas
      {
         var assetInstance:DisplayObject = null;
         var container:MovieClip = new MovieClip();
         for each(var assetClass:Class in assets)
         {
            assetInstance = new assetClass();
            assetInstance.name = getQualifiedClassName(assetClass);
            container.addChild(assetInstance);
         }
         return fromMovieClipContainer(container,scaleFactor,margin,preserveColor,checkBounds);
      }
      
      public static function getTexturesByClass(textureAtlas:TextureAtlas, assetClass:Class) : Vector.<Texture>
      {
         return textureAtlas.getTextures(getQualifiedClassName(assetClass));
      }
      
      public static function fromMovieClipContainer(swf:Sprite, scaleFactor:Number = 1, margin:uint = 0, preserveColor:Boolean = true, checkBounds:Boolean = false) : TextureAtlas
      {
         var selected:DisplayObject = null;
         var selectedTotalFrames:int = 0;
         var selectedColorTransform:ColorTransform = null;
         var canvasData:BitmapData = null;
         var texture:Texture = null;
         var xml:XML = null;
         var subText:XML = null;
         var atlas:TextureAtlas = null;
         var itemsLen:int = 0;
         var itm:TextureItem = null;
         var m:uint = 0;
         var scales:Vector.<Point> = undefined;
         var i:uint = 0;
         var filters:Array = null;
         var filtersLen:int = 0;
         var filter:Object = null;
         var j:uint = 0;
         var k:uint = 0;
         var scale:Point = null;
         var parseFrame:Boolean = false;
         var frameBounds:Rectangle = new Rectangle(0,0,0,0);
         var children:uint = uint(swf.numChildren);
         _margin = margin;
         _preserveColor = preserveColor;
         _items = [];
         if(!_canvas)
         {
            _canvas = new Sprite();
         }
         if(swf is MovieClip)
         {
            MovieClip(swf).gotoAndStop(1);
         }
         if(scaleFactor != 1)
         {
            scales = new Vector.<Point>(children,true);
         }
         for(i = 0; i < children; )
         {
            selected = swf.getChildAt(i);
            selectedColorTransform = selected.transform.colorTransform;
            _x = selected.x;
            _y = selected.y;
            if(scaleFactor != 1)
            {
               scales[i] = new Point(selected.scaleX,selected.scaleY);
               selected.scaleX *= scaleFactor;
               selected.scaleY *= scaleFactor;
               if(selected.filters.length > 0)
               {
                  filters = selected.filters;
                  filtersLen = int(selected.filters.length);
                  for(j = 0; j < filtersLen; )
                  {
                     filter = filters[j];
                     if(filter.hasOwnProperty("blurX"))
                     {
                        filter.blurX *= scaleFactor;
                        filter.blurY *= scaleFactor;
                     }
                     if(filter.hasOwnProperty("distance"))
                     {
                        filter.distance *= scaleFactor;
                     }
                     j++;
                  }
                  selected.filters = filters;
               }
            }
            if(selected is MovieClip)
            {
               selectedTotalFrames = int(MovieClip(selected).totalFrames);
               if(checkBounds)
               {
                  MovieClip(selected).gotoAndStop(0);
                  frameBounds = getRealBounds(selected);
                  m = 1;
                  while(++m <= selectedTotalFrames)
                  {
                     MovieClip(selected).gotoAndStop(m);
                     frameBounds = frameBounds.union(getRealBounds(selected));
                  }
                  pivots[selected.name] = new Point(-frameBounds.x + margin,-frameBounds.y + margin);
               }
            }
            else
            {
               selectedTotalFrames = 1;
            }
            m = 0;
            while(++m <= selectedTotalFrames)
            {
               if(selected is MovieClip)
               {
                  MovieClip(selected).gotoAndStop(m);
               }
               drawItem(selected,selected.name + "_" + appendIntToString(m - 1,5),selected.name,selectedColorTransform,frameBounds);
            }
            i++;
         }
         _currentLab = "";
         layoutChildren();
         canvasData = new BitmapData(_canvas.width,_canvas.height,true,0);
         canvasData.draw(_canvas);
         xml = new XML(<TextureAtlas></TextureAtlas>);
         xml.@imagePath = "atlas.png";
         itemsLen = int(_items.length);
         for(k = 0; k < itemsLen; )
         {
            itm = _items[k];
            itm.graphic.dispose();
            subText = new XML(<SubTexture />);
            subText.@name = itm.textureName;
            subText.@x = itm.x;
            subText.@y = itm.y;
            subText.@width = itm.width;
            subText.@height = itm.height;
            subText.@frameX = itm.frameX;
            subText.@frameY = itm.frameY;
            subText.@frameWidth = itm.frameWidth;
            subText.@frameHeight = itm.frameHeight;
            if(itm.frameName != "")
            {
               subText.@frameLabel = itm.frameName;
            }
            xml.appendChild(subText);
            k++;
         }
         texture = Texture.fromBitmapData(canvasData);
         atlas = new TextureAtlas(texture,xml);
         _items.length = 0;
         _canvas.removeChildren();
         _items = null;
         xml = null;
         _canvas = null;
         _currentLab = null;
         if(scaleFactor != 1)
         {
            for(i = 0; i < children; )
            {
               scale = scales[i];
               selected = swf.getChildAt(i);
               selected.scaleX = scale.x;
               selected.scaleY = scale.y;
               i++;
            }
         }
         return atlas;
      }
      
      public static function bitmapFontFromString(chars:String, fontFamily:String, fontSize:Number = 12, bold:Boolean = false, italic:Boolean = false, charMarginX:int = 0, fontCustomID:String = "") : void
      {
         var format:TextFormat = new TextFormat(fontFamily,fontSize,16777215,bold,italic);
         var tf:flash.text.TextField = new flash.text.TextField();
         tf.autoSize = "left";
         if(isEmbedded(fontFamily))
         {
            tf.antiAliasType = "advanced";
            tf.embedFonts = true;
         }
         tf.defaultTextFormat = format;
         tf.text = chars;
         if(fontCustomID == "")
         {
            fontCustomID = fontFamily;
         }
         bitmapFontFromTextField(tf,charMarginX,fontCustomID);
      }
      
      public static function bitmapFontFromTextField(tf:flash.text.TextField, charMarginX:int = 0, fontCustomID:String = "") : void
      {
         var canvasData:BitmapData = null;
         var texture:Texture = null;
         var xml:XML = null;
         var myChar:String = null;
         var itm:TextureItem = null;
         var itemsLen:int = 0;
         var i:int = 0;
         var charNode:XML = null;
         var k:uint = 0;
         var charCol:Vector.<String> = Vector.<String>(tf.text.split(""));
         var format:TextFormat = tf.defaultTextFormat;
         var fontFamily:String = format.font;
         var fontSize:Object = format.size;
         var oldAutoSize:String = tf.autoSize;
         tf.autoSize = "left";
         _margin = 0;
         _preserveColor = true;
         _items = [];
         if(!_canvas)
         {
            _canvas = new Sprite();
         }
         if(charCol.indexOf(" ") == -1)
         {
            charCol.push(" ");
         }
         for(i = charCol.length - 1; i > -1; )
         {
            myChar = tf.text = charCol[i];
            drawItem(tf,myChar.charCodeAt().toString());
            i--;
         }
         _currentLab = "";
         layoutChildren();
         canvasData = new BitmapData(_canvas.width,_canvas.height,true,0);
         canvasData.draw(_canvas);
         itemsLen = int(_items.length);
         xml = new XML(<font></font>);
         var infoNode:XML = new XML(<info />);
         infoNode.@face = fontCustomID == "" ? fontFamily : fontCustomID;
         infoNode.@size = fontSize;
         xml.appendChild(infoNode);
         var commonNode:XML = new XML(<common />);
         commonNode.@lineHeight = fontSize;
         xml.appendChild(commonNode);
         xml.appendChild(new XML(<pages><page id="0" file="texture.png" /></pages>));
         var charsNode:XML = new XML(<chars> </chars>);
         charsNode.@count = itemsLen;
         for(k = 0; k < itemsLen; )
         {
            itm = _items[k];
            itm.graphic.dispose();
            charNode = new XML(<char page="0" xoffset="0" yoffset="0"/>);
            charNode.@id = itm.textureName;
            charNode.@x = itm.x;
            charNode.@y = itm.y;
            charNode.@width = itm.width;
            charNode.@height = itm.height;
            charNode.@xadvance = itm.width + 2 * charMarginX;
            charsNode.appendChild(charNode);
            k++;
         }
         xml.appendChild(charsNode);
         texture = Texture.fromBitmapData(canvasData);
         starling.text.TextField.registerCompositor(new BitmapFont(texture,xml),fontCustomID || fontFamily);
         _items.length = 0;
         _canvas.removeChildren();
         tf.autoSize = oldAutoSize;
         tf.text = charCol.join();
         _items = null;
         xml = null;
         _canvas = null;
         _currentLab = null;
      }
   }
}

