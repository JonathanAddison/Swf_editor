package starling.extensions.animate
{
   import flash.utils.Dictionary;
   import starling.display.Image;
   import starling.textures.Texture;
   import starling.textures.TextureAtlas;
   
   public class AnimationAtlas
   {
      
      public static const ASSET_TYPE:String = "animationAtlas";
      
      private static const STD_MATRIX3D_DATA:Object = {
         "m00":1,
         "m01":0,
         "m02":0,
         "m03":0,
         "m10":0,
         "m11":1,
         "m12":0,
         "m13":0,
         "m20":0,
         "m21":0,
         "m22":1,
         "m23":0,
         "m30":0,
         "m31":0,
         "m32":0,
         "m33":1
      };
      
      private static const JsonKeys:Object = {
         "ANIMATION":"animation",
         "ATLAS_SPRITE_instance":"atlasSpriteInstance",
         "DecomposedMatrix":"decomposedMatrix",
         "Frames":"frames",
         "framerate":"frameRate",
         "Instance_Name":"instanceName",
         "Layer_name":"layerName",
         "LAYERS":"layers",
         "Matrix3D":"matrix3D",
         "Position":"position",
         "Rotation":"rotation",
         "Scaling":"scaling",
         "SYMBOL_DICTIONARY":"symbolDictionary",
         "SYMBOL_Instance":"symbolInstance",
         "SYMBOL_name":"symbolName",
         "Symbols":"symbols",
         "TIMELINE":"timeline",
         "AN":"animation",
         "AM":"alphaMultiplier",
         "ASI":"atlasSpriteInstance",
         "BM":"bitmap",
         "C":"color",
         "DU":"duration",
         "E":"elements",
         "FF":"firstFrame",
         "FR":"frames",
         "FRT":"frameRate",
         "I":"index",
         "IN":"instanceName",
         "L":"layers",
         "LN":"layerName",
         "LP":"loop",
         "M3D":"matrix3D",
         "MD":"metadata",
         "M":"mode",
         "N":"name",
         "POS":"position",
         "S":"symbols",
         "SD":"symbolDictionary",
         "SI":"symbolInstance",
         "SN":"symbolName",
         "ST":"symbolType",
         "TL":"timeline",
         "TRP":"transformationPoint"
      };
      
      private var _atlas:TextureAtlas;
      
      private var _symbolData:Dictionary;
      
      private var _symbolPool:Dictionary;
      
      private var _imagePool:Array;
      
      private var _frameRate:Number;
      
      private var _defaultSymbolName:String;
      
      public function AnimationAtlas(data:Object, atlas:TextureAtlas)
      {
         super();
         if(data == null)
         {
            throw new ArgumentError("data must not be null");
         }
         if(atlas == null)
         {
            throw new ArgumentError("atlas must not be null");
         }
         data = normalizeJsonKeys(data);
         parseData(data);
         _atlas = atlas;
         _symbolPool = new Dictionary();
         _imagePool = [];
      }
      
      private static function preprocessSymbolData(symbolData:Object) : Object
      {
         var l:int = 0;
         var layerData:Object = null;
         var frames:Array = null;
         var numFrames:int = 0;
         var f:int = 0;
         var elements:Array = null;
         var numElements:int = 0;
         var e:int = 0;
         var element:Object = null;
         var timeLineData:Object = symbolData.timeline;
         var layerDates:Array = timeLineData.layers;
         if(!timeLineData.sortedForRender)
         {
            timeLineData.sortedForRender = true;
            layerDates.reverse();
         }
         var numLayers:int = int(layerDates.length);
         for(l = 0; l < numLayers; )
         {
            layerData = layerDates[l];
            frames = layerData.frames as Array;
            numFrames = int(frames.length);
            for(f = 0; f < numFrames; )
            {
               elements = frames[f].elements as Array;
               numElements = int(elements.length);
               for(e = 0; e < numElements; )
               {
                  element = elements[e];
                  if("atlasSpriteInstance" in element)
                  {
                     element = elements[e] = {"symbolInstance":{
                        "symbolName":"___atlas_sprite___",
                        "instanceName":"InstName",
                        "bitmap":element.atlasSpriteInstance,
                        "symbolType":"graphic",
                        "firstFrame":0,
                        "loop":"loop",
                        "transformationPoint":{
                           "x":0,
                           "y":0
                        },
                        "matrix3D":STD_MATRIX3D_DATA
                     }};
                  }
                  if("decomposedMatrix" in element.symbolInstance)
                  {
                     delete element.symbolInstance.decomposedMatrix;
                  }
                  e++;
               }
               f++;
            }
            l++;
         }
         return symbolData;
      }
      
      private static function normalizeJsonKeys(data:Object) : Object
      {
         var array:Array = null;
         var arrayLength:uint = 0;
         var i:int = 0;
         var out:Object = null;
         var value:Object = null;
         if(data is String || data is Number || data is int)
         {
            return data;
         }
         if(data is Array)
         {
            array = [];
            arrayLength = uint(data.length);
            for(i = 0; i < arrayLength; )
            {
               array[i] = normalizeJsonKeys(data[i]);
               i++;
            }
            return array;
         }
         out = {};
         for(var key:String in data)
         {
            value = normalizeJsonKeys(data[key]);
            if(key in JsonKeys)
            {
               key = JsonKeys[key];
            }
            out[key] = value;
         }
         return out;
      }
      
      public function hasAnimation(name:String) : Boolean
      {
         return hasSymbol(name);
      }
      
      public function createAnimation(name:String = null) : Animation
      {
         if(!name)
         {
            name = _defaultSymbolName;
         }
         if(!hasSymbol(name))
         {
            throw new ArgumentError("Animation not found: " + name);
         }
         return new Animation(name,this);
      }
      
      public function getAnimationNames(prefix:String = "", out:Vector.<String> = null) : Vector.<String>
      {
         if(!out)
         {
            out = new Vector.<String>();
         }
         for(var name:String in _symbolData)
         {
            if(name != "___atlas_sprite___" && name.indexOf(prefix) == 0)
            {
               out[out.length] = name;
            }
         }
         out.sort(1);
         return out;
      }
      
      internal function getTexture(name:String) : Texture
      {
         return _atlas.getTexture(name);
      }
      
      internal function getImage(texture:Texture) : Image
      {
         var image:Image = null;
         if(_imagePool.length == 0)
         {
            return new Image(texture);
         }
         image = _imagePool.pop() as Image;
         image.texture = texture;
         image.readjustSize();
         return image;
      }
      
      internal function putImage(image:Image) : void
      {
         _imagePool[_imagePool.length] = image;
      }
      
      internal function hasSymbol(name:String) : Boolean
      {
         return name in _symbolData;
      }
      
      internal function getSymbol(name:String) : Symbol
      {
         var pool:Array = getSymbolPool(name);
         if(pool.length == 0)
         {
            return new Symbol(getSymbolData(name),this);
         }
         return pool.pop();
      }
      
      internal function putSymbol(symbol:Symbol) : void
      {
         symbol.reset();
         var pool:Array = getSymbolPool(symbol.symbolName);
         pool[pool.length] = symbol;
         symbol.currentFrame = 0;
      }
      
      internal function getSymbolData(name:String) : Object
      {
         return _symbolData[name];
      }
      
      private function parseData(data:Object) : void
      {
         var metaData:Object = data.metadata;
         if(metaData && metaData.frameRate > 0)
         {
            _frameRate = int(metaData.frameRate);
         }
         else
         {
            _frameRate = 24;
         }
         _symbolData = new Dictionary();
         for each(var symbolData:Object in data.symbolDictionary.symbols)
         {
            _symbolData[symbolData.symbolName] = preprocessSymbolData(symbolData);
         }
         var defaultSymbolData:Object = preprocessSymbolData(data.animation);
         _defaultSymbolName = defaultSymbolData.symbolName;
         _symbolData[_defaultSymbolName] = defaultSymbolData;
         _symbolData["___atlas_sprite___"] = {
            "symbolName":"___atlas_sprite___",
            "timeline":{"layers":[]}
         };
      }
      
      private function getSymbolPool(name:String) : Array
      {
         var pool:Array = _symbolPool[name];
         if(pool == null)
         {
            pool = _symbolPool[name] = [];
         }
         return pool;
      }
      
      public function get frameRate() : Number
      {
         return _frameRate;
      }
      
      public function set frameRate(value:Number) : void
      {
         _frameRate = value;
      }
   }
}

