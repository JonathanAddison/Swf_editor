package starling.extensions.animate
{
   import flash.display.FrameLabel;
   import flash.geom.Matrix;
   import starling.display.DisplayObjectContainer;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.textures.Texture;
   import starling.utils.MathUtil;
   
   internal class Symbol extends DisplayObjectContainer
   {
      
      public static const BITMAP_SYMBOL_NAME:String = "___atlas_sprite___";
      
      private static const sMatrix:Matrix = new Matrix();
      
      private var _data:Object;
      
      private var _atlas:AnimationAtlas;
      
      private var _symbolName:String;
      
      private var _type:String;
      
      private var _loopMode:String;
      
      private var _currentFrame:int;
      
      private var _composedFrame:int;
      
      private var _layers:Sprite;
      
      private var _bitmap:Image;
      
      private var _numFrames:int;
      
      private var _numLayers:int;
      
      private var _frameLabels:Array;
      
      public function Symbol(param1:Object, param2:AnimationAtlas)
      {
         super();
         _data = param1;
         _atlas = param2;
         _composedFrame = -1;
         _numLayers = param1.timeline.layers.length;
         _numFrames = getNumFrames();
         _frameLabels = getFrameLabels();
         _symbolName = param1.symbolName;
         _type = "graphic";
         _loopMode = "loop";
         createLayers();
      }
      
      public function reset() : void
      {
         sMatrix.identity();
         transformationMatrix = sMatrix;
         alpha = 1;
         _currentFrame = 0;
         _composedFrame = -1;
      }
      
      public function nextFrame() : void
      {
         if(_loopMode != "singleframe")
         {
            currentFrame += 1;
         }
         nextFrame_MovieClips();
      }
      
      public function nextFrame_MovieClips() : void
      {
         var _loc2_:int = 0;
         var _loc3_:Sprite = null;
         var _loc4_:int = 0;
         var _loc1_:int = 0;
         if(_type == "movieclip")
         {
            currentFrame += 1;
         }
         _loc2_ = 0;
         while(_loc2_ < _numLayers)
         {
            _loc3_ = getLayer(_loc2_);
            _loc4_ = _loc3_.numChildren;
            _loc1_ = 0;
            while(_loc1_ < _loc4_)
            {
               (_loc3_.getChildAt(_loc1_) as Symbol).nextFrame_MovieClips();
               _loc1_++;
            }
            _loc2_++;
         }
      }
      
      public function update() : void
      {
         var _loc1_:int = 0;
         _loc1_ = 0;
         while(_loc1_ < _numLayers)
         {
            updateLayer(_loc1_);
            _loc1_++;
         }
         _composedFrame = _currentFrame;
      }
      
      private function updateLayer(param1:int) : void
      {
         var _loc6_:int = 0;
         var _loc4_:Object = null;
         var _loc5_:Symbol = null;
         var _loc12_:Symbol = null;
         var _loc13_:String = null;
         var _loc9_:int = 0;
         var _loc3_:int = 0;
         var _loc7_:Sprite = getLayer(param1);
         var _loc2_:Object = getFrameData(param1,_currentFrame);
         var _loc11_:Array = _loc2_ ? _loc2_.elements : null;
         var _loc8_:int = int(_loc11_ ? _loc11_.length : 0);
         _loc6_ = 0;
         while(_loc6_ < _loc8_)
         {
            _loc4_ = _loc11_[_loc6_].symbolInstance;
            _loc5_ = _loc7_.numChildren > _loc6_ ? _loc7_.getChildAt(_loc6_) as Symbol : null;
            _loc12_ = null;
            _loc13_ = _loc4_.symbolName;
            if(!_atlas.hasSymbol(_loc13_))
            {
               _loc13_ = "___atlas_sprite___";
            }
            if(_loc5_ && _loc5_._symbolName == _loc13_)
            {
               _loc12_ = _loc5_;
            }
            else
            {
               if(_loc5_)
               {
                  _loc5_.removeFromParent();
                  _atlas.putSymbol(_loc5_);
               }
               _loc12_ = _atlas.getSymbol(_loc13_);
               _loc7_.addChildAt(_loc12_,_loc6_);
            }
            _loc12_.setTransformationMatrix(_loc4_.matrix3D);
            _loc12_.setBitmap(_loc4_.bitmap);
            _loc12_.setColor(_loc4_.color);
            _loc12_.setLoop(_loc4_.loop);
            _loc12_.setType(_loc4_.symbolType);
            if(_loc12_.type == "graphic")
            {
               _loc9_ = int(_loc4_.firstFrame);
               _loc3_ = _currentFrame - _loc2_.index;
               if(_loc12_.loopMode == "singleframe")
               {
                  _loc12_.currentFrame = _loc9_;
               }
               else if(_loc12_.loopMode == "loop")
               {
                  _loc12_.currentFrame = (_loc9_ + _loc3_) % _loc12_._numFrames;
               }
               else
               {
                  _loc12_.currentFrame = _loc9_ + _loc3_;
               }
            }
            _loc6_++;
         }
         var _loc10_:int = _loc7_.numChildren - _loc8_;
         _loc6_ = 0;
         while(_loc6_ < _loc10_)
         {
            _loc5_ = _loc7_.removeChildAt(_loc8_) as Symbol;
            _atlas.putSymbol(_loc5_);
            _loc6_++;
         }
      }
      
      private function createLayers() : void
      {
         var _loc1_:int = 0;
         var _loc2_:Sprite = null;
         if(_layers)
         {
            throw new Error("Method must only be called once");
         }
         _layers = new Sprite();
         addChild(_layers);
         _loc1_ = 0;
         while(_loc1_ < _numLayers)
         {
            _loc2_ = new Sprite();
            _loc2_.name = getLayerData(_loc1_).layerName;
            _layers.addChild(_loc2_);
            _loc1_++;
         }
      }
      
      public function setBitmap(param1:Object) : void
      {
         var _loc2_:Texture = null;
         if(param1)
         {
            _loc2_ = _atlas.getTexture(param1.name);
            if(_bitmap)
            {
               _bitmap.texture = _loc2_;
               _bitmap.readjustSize();
            }
            else
            {
               _bitmap = _atlas.getImage(_loc2_);
               addChild(_bitmap);
            }
            _bitmap.x = param1.position.x;
            _bitmap.y = param1.position.y;
         }
         else if(_bitmap)
         {
            _bitmap.x = _bitmap.y = 0;
            _bitmap.removeFromParent();
            _atlas.putImage(_bitmap);
            _bitmap = null;
         }
      }
      
      private function setTransformationMatrix(param1:Object) : void
      {
         sMatrix.setTo(param1.m00,param1.m01,param1.m10,param1.m11,param1.m30,param1.m31);
         transformationMatrix = sMatrix;
      }
      
      private function setColor(param1:Object) : void
      {
         var _loc2_:String = null;
         var _loc3_:Array = null;
         if(param1)
         {
            _loc2_ = param1.mode;
            _loc3_ = ["Alpha","Advanced","AD"];
            alpha = _loc3_.indexOf(_loc2_) >= 0 ? param1.alphaMultiplier : 1;
         }
         else
         {
            alpha = 1;
         }
      }
      
      private function setLoop(param1:String) : void
      {
         if(param1)
         {
            _loopMode = LoopMode.parse(param1);
         }
         else
         {
            _loopMode = "loop";
         }
      }
      
      private function setType(param1:String) : void
      {
         if(param1)
         {
            _type = SymbolType.parse(param1);
         }
      }
      
      private function getNumFrames() : int
      {
         var _loc5_:int = 0;
         var _loc2_:Array = null;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc6_:int = 0;
         var _loc1_:int = 0;
         _loc5_ = 0;
         while(_loc5_ < _numLayers)
         {
            _loc2_ = getLayerData(_loc5_).frames as Array;
            _loc3_ = int(_loc2_ ? _loc2_.length : 0);
            _loc4_ = int(_loc3_ ? _loc2_[0].index : 0);
            _loc6_ = 0;
            while(_loc6_ < _loc3_)
            {
               _loc4_ += _loc2_[_loc6_].duration;
               _loc6_++;
            }
            if(_loc4_ > _loc1_)
            {
               _loc1_ = _loc4_;
            }
            _loc5_++;
         }
         return _loc1_ || 1;
      }
      
      private function getFrameLabels() : Array
      {
         var _loc4_:int = 0;
         var _loc2_:Array = null;
         var _loc3_:int = 0;
         var _loc5_:int = 0;
         var _loc1_:Object = null;
         var _loc6_:Array = [];
         _loc4_ = 0;
         while(_loc4_ < _numLayers)
         {
            _loc2_ = getLayerData(_loc4_).frames as Array;
            _loc3_ = int(_loc2_ ? _loc2_.length : 0);
            _loc5_ = 0;
            while(_loc5_ < _loc3_)
            {
               _loc1_ = _loc2_[_loc5_];
               if("name" in _loc1_)
               {
                  _loc6_[_loc6_.length] = new FrameLabel(_loc1_.name,_loc1_.index);
               }
               _loc5_++;
            }
            _loc4_++;
         }
         _loc6_.sortOn("frame",16);
         return _loc6_;
      }
      
      private function getLayer(param1:int) : Sprite
      {
         return _layers.getChildAt(param1) as Sprite;
      }
      
      public function getNextLabel(param1:String = null) : String
      {
         var _loc4_:int = 0;
         var _loc5_:FrameLabel = null;
         var _loc3_:int = int(_frameLabels.length);
         var _loc2_:int = getFrame(param1 || currentLabel);
         _loc4_ = 0;
         while(_loc4_ < _loc3_)
         {
            _loc5_ = _frameLabels[_loc4_];
            if(_loc5_.frame > _loc2_)
            {
               return _loc5_.name;
            }
            _loc4_++;
         }
         return _frameLabels ? _frameLabels[0].name : null;
      }
      
      public function get currentLabel() : String
      {
         var _loc3_:int = 0;
         var _loc4_:FrameLabel = null;
         var _loc2_:int = int(_frameLabels.length);
         var _loc1_:* = _loc2_ ? _frameLabels[0] : null;
         _loc3_ = 1;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = _frameLabels[_loc3_];
            if(_loc4_.frame > _currentFrame)
            {
               break;
            }
            _loc1_ = _loc4_;
            _loc3_++;
         }
         return _loc1_ ? _loc1_.name : null;
      }
      
      public function getFrame(param1:String) : int
      {
         var _loc3_:int = 0;
         var _loc4_:FrameLabel = null;
         var _loc2_:int = int(_frameLabels.length);
         _loc3_ = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = _frameLabels[_loc3_];
            if(_loc4_.name == param1)
            {
               return _loc4_.frame;
            }
            _loc3_++;
         }
         return -1;
      }
      
      public function get currentFrame() : int
      {
         return _currentFrame;
      }
      
      public function set currentFrame(param1:int) : void
      {
         while(param1 < 0)
         {
            param1 += _numFrames;
         }
         if(_loopMode == "playonce")
         {
            _currentFrame = MathUtil.clamp(param1,0,_numFrames - 1);
         }
         else
         {
            _currentFrame = Math.abs(param1 % _numFrames);
         }
         if(_composedFrame != _currentFrame)
         {
            update();
         }
      }
      
      public function get type() : String
      {
         return _type;
      }
      
      public function set type(param1:String) : void
      {
         if(SymbolType.isValid(param1))
         {
            _type = param1;
            return;
         }
         throw new ArgumentError("Invalid symbol type: " + param1);
      }
      
      public function get loopMode() : String
      {
         return _loopMode;
      }
      
      public function set loopMode(param1:String) : void
      {
         if(LoopMode.isValid(param1))
         {
            _loopMode = param1;
            return;
         }
         throw new ArgumentError("Invalid loop mode: " + param1);
      }
      
      public function get symbolName() : String
      {
         return _symbolName;
      }
      
      public function get numLayers() : int
      {
         return _numLayers;
      }
      
      public function get numFrames() : int
      {
         return _numFrames;
      }
      
      private function getLayerData(param1:int) : Object
      {
         return _data.timeline.layers[param1];
      }
      
      private function getFrameData(param1:int, param2:int) : Object
      {
         var _loc5_:int = 0;
         var _loc6_:Object = null;
         var _loc4_:Array = getLayerData(param1).frames;
         var _loc3_:int = int(_loc4_.length);
         _loc5_ = 0;
         while(_loc5_ < _loc3_)
         {
            _loc6_ = _loc4_[_loc5_];
            if(_loc6_.index <= param2 && _loc6_.index + _loc6_.duration > param2)
            {
               return _loc6_;
            }
            _loc5_++;
         }
         return null;
      }
   }
}

