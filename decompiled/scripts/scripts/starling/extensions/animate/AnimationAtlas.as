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
      
      public function AnimationAtlas(param1:Object, param2:TextureAtlas)
      {
         super();
         if(param1 == null)
         {
            throw new ArgumentError("data must not be null");
         }
         if(param2 == null)
         {
            throw new ArgumentError("atlas must not be null");
         }
         param1 = normalizeJsonKeys(param1);
         parseData(param1);
         _atlas = param2;
         _symbolPool = new Dictionary();
         _imagePool = [];
      }
      
      private static function preprocessSymbolData(param1:Object) : Object
      {
         var _loc5_:int = 0;
         var _loc12_:Object = null;
         var _loc2_:Array = null;
         var _loc8_:int = 0;
         var _loc4_:int = 0;
         var _loc11_:Array = null;
         var _loc6_:int = 0;
         var _loc3_:int = 0;
         var _loc13_:Object = null;
         var _loc10_:Object = param1.timeline;
         var _loc9_:Array = _loc10_.layers;
         if(!_loc10_.sortedForRender)
         {
            _loc10_.sortedForRender = true;
            _loc9_.reverse();
         }
         var _loc7_:int = int(_loc9_.length);
         _loc5_ = 0;
         while(_loc5_ < _loc7_)
         {
            _loc12_ = _loc9_[_loc5_];
            _loc2_ = _loc12_.frames as Array;
            _loc8_ = int(_loc2_.length);
            _loc4_ = 0;
            while(_loc4_ < _loc8_)
            {
               _loc11_ = _loc2_[_loc4_].elements as Array;
               _loc6_ = int(_loc11_.length);
               _loc3_ = 0;
               while(_loc3_ < _loc6_)
               {
                  _loc13_ = _loc11_[_loc3_];
                  if("atlasSpriteInstance" in _loc13_)
                  {
                     _loc13_ = _loc11_[_loc3_] = {"symbolInstance":{
                        "symbolName":"___atlas_sprite___",
                        "instanceName":"InstName",
                        "bitmap":_loc13_.atlasSpriteInstance,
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
                  if("decomposedMatrix" in _loc13_.symbolInstance)
                  {
                     delete _loc13_.symbolInstance.decomposedMatrix;
                  }
                  _loc3_++;
               }
               _loc4_++;
            }
            _loc5_++;
         }
         return param1;
      }
      
      private static function normalizeJsonKeys(param1:Object) : Object
      {
         var _loc3_:Array = null;
         var _loc2_:uint = 0;
         var _loc4_:int = 0;
         var _loc7_:Object = null;
         var _loc5_:Object = null;
         if(param1 is String || param1 is Number || param1 is int)
         {
            return param1;
         }
         if(param1 is Array)
         {
            _loc3_ = [];
            _loc2_ = uint(param1.length);
            _loc4_ = 0;
            while(_loc4_ < _loc2_)
            {
               _loc3_[_loc4_] = normalizeJsonKeys(param1[_loc4_]);
               _loc4_++;
            }
            return _loc3_;
         }
         _loc7_ = {};
         for(var _loc6_:String in param1)
         {
            _loc5_ = normalizeJsonKeys(param1[_loc6_]);
            if(_loc6_ in JsonKeys)
            {
               _loc6_ = JsonKeys[_loc6_];
            }
            _loc7_[_loc6_] = _loc5_;
         }
         return _loc7_;
      }
      
      public function hasAnimation(param1:String) : Boolean
      {
         return hasSymbol(param1);
      }
      
      public function createAnimation(param1:String = null) : Animation
      {
         if(!param1)
         {
            param1 = _defaultSymbolName;
         }
         if(!hasSymbol(param1))
         {
            throw new ArgumentError("Animation not found: " + param1);
         }
         return new Animation(param1,this);
      }
      
      public function getAnimationNames(param1:String = "", param2:Vector.<String> = null) : Vector.<String>
      {
         if(!param2)
         {
            param2 = new Vector.<String>();
         }
         for(var _loc3_:String in _symbolData)
         {
            if(_loc3_ != "___atlas_sprite___" && _loc3_.indexOf(param1) == 0)
            {
               param2[param2.length] = _loc3_;
            }
         }
         param2.sort(1);
         return param2;
      }
      
      internal function getTexture(param1:String) : Texture
      {
         return _atlas.getTexture(param1);
      }
      
      internal function getImage(param1:Texture) : Image
      {
         var _loc2_:Image = null;
         if(_imagePool.length == 0)
         {
            return new Image(param1);
         }
         _loc2_ = _imagePool.pop() as Image;
         _loc2_.texture = param1;
         _loc2_.readjustSize();
         return _loc2_;
      }
      
      internal function putImage(param1:Image) : void
      {
         _imagePool[_imagePool.length] = param1;
      }
      
      internal function hasSymbol(param1:String) : Boolean
      {
         return param1 in _symbolData;
      }
      
      internal function getSymbol(param1:String) : Symbol
      {
         var _loc2_:Array = getSymbolPool(param1);
         if(_loc2_.length == 0)
         {
            return new Symbol(getSymbolData(param1),this);
         }
         return _loc2_.pop();
      }
      
      internal function putSymbol(param1:Symbol) : void
      {
         param1.reset();
         var _loc2_:Array = getSymbolPool(param1.symbolName);
         _loc2_[_loc2_.length] = param1;
         param1.currentFrame = 0;
      }
      
      internal function getSymbolData(param1:String) : Object
      {
         return _symbolData[param1];
      }
      
      private function parseData(param1:Object) : void
      {
         var _loc2_:Object = param1.metadata;
         if(_loc2_ && _loc2_.frameRate > 0)
         {
            _frameRate = int(_loc2_.frameRate);
         }
         else
         {
            _frameRate = 24;
         }
         _symbolData = new Dictionary();
         for each(var _loc3_:Object in param1.symbolDictionary.symbols)
         {
            _symbolData[_loc3_.symbolName] = preprocessSymbolData(_loc3_);
         }
         var _loc4_:Object = preprocessSymbolData(param1.animation);
         _defaultSymbolName = _loc4_.symbolName;
         _symbolData[_defaultSymbolName] = _loc4_;
         _symbolData["___atlas_sprite___"] = {
            "symbolName":"___atlas_sprite___",
            "timeline":{"layers":[]}
         };
      }
      
      private function getSymbolPool(param1:String) : Array
      {
         var _loc2_:Array = _symbolPool[param1];
         if(_loc2_ == null)
         {
            _loc2_ = _symbolPool[param1] = [];
         }
         return _loc2_;
      }
      
      public function get frameRate() : Number
      {
         return _frameRate;
      }
      
      public function set frameRate(param1:Number) : void
      {
         _frameRate = param1;
      }
   }
}

