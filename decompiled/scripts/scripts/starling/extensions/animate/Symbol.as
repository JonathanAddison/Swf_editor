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
      
      public function Symbol(data:Object, atlas:AnimationAtlas)
      {
         super();
         _data = data;
         _atlas = atlas;
         _composedFrame = -1;
         _numLayers = data.timeline.layers.length;
         _numFrames = getNumFrames();
         _frameLabels = getFrameLabels();
         _symbolName = data.symbolName;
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
         var l:int = 0;
         var layer:Sprite = null;
         var numElements:int = 0;
         var e:int = 0;
         if(_type == "movieclip")
         {
            currentFrame += 1;
         }
         for(l = 0; l < _numLayers; )
         {
            layer = getLayer(l);
            numElements = layer.numChildren;
            for(e = 0; e < numElements; )
            {
               (layer.getChildAt(e) as Symbol).nextFrame_MovieClips();
               e++;
            }
            l++;
         }
      }
      
      public function update() : void
      {
         var i:int = 0;
         for(i = 0; i < _numLayers; )
         {
            updateLayer(i);
            i++;
         }
         _composedFrame = _currentFrame;
      }
      
      private function updateLayer(layerIndex:int) : void
      {
         var i:int = 0;
         var elementData:Object = null;
         var oldSymbol:Symbol = null;
         var newSymbol:Symbol = null;
         var symbolName:String = null;
         var firstFrame:int = 0;
         var frameAge:int = 0;
         var layer:Sprite = getLayer(layerIndex);
         var frameData:Object = getFrameData(layerIndex,_currentFrame);
         var elements:Array = frameData ? frameData.elements : null;
         var numElements:int = int(elements ? elements.length : 0);
         for(i = 0; i < numElements; )
         {
            elementData = elements[i].symbolInstance;
            oldSymbol = layer.numChildren > i ? layer.getChildAt(i) as Symbol : null;
            newSymbol = null;
            symbolName = elementData.symbolName;
            if(!_atlas.hasSymbol(symbolName))
            {
               symbolName = "___atlas_sprite___";
            }
            if(oldSymbol && oldSymbol._symbolName == symbolName)
            {
               newSymbol = oldSymbol;
            }
            else
            {
               if(oldSymbol)
               {
                  oldSymbol.removeFromParent();
                  _atlas.putSymbol(oldSymbol);
               }
               newSymbol = _atlas.getSymbol(symbolName);
               layer.addChildAt(newSymbol,i);
            }
            newSymbol.setTransformationMatrix(elementData.matrix3D);
            newSymbol.setBitmap(elementData.bitmap);
            newSymbol.setColor(elementData.color);
            newSymbol.setLoop(elementData.loop);
            newSymbol.setType(elementData.symbolType);
            if(newSymbol.type == "graphic")
            {
               firstFrame = int(elementData.firstFrame);
               frameAge = _currentFrame - frameData.index;
               if(newSymbol.loopMode == "singleframe")
               {
                  newSymbol.currentFrame = firstFrame;
               }
               else if(newSymbol.loopMode == "loop")
               {
                  newSymbol.currentFrame = (firstFrame + frameAge) % newSymbol._numFrames;
               }
               else
               {
                  newSymbol.currentFrame = firstFrame + frameAge;
               }
            }
            i++;
         }
         var numObsoleteSymbols:int = layer.numChildren - numElements;
         for(i = 0; i < numObsoleteSymbols; )
         {
            oldSymbol = layer.removeChildAt(numElements) as Symbol;
            _atlas.putSymbol(oldSymbol);
            i++;
         }
      }
      
      private function createLayers() : void
      {
         var i:int = 0;
         var layer:Sprite = null;
         if(_layers)
         {
            throw new Error("Method must only be called once");
         }
         _layers = new Sprite();
         addChild(_layers);
         for(i = 0; i < _numLayers; )
         {
            layer = new Sprite();
            layer.name = getLayerData(i).layerName;
            _layers.addChild(layer);
            i++;
         }
      }
      
      public function setBitmap(data:Object) : void
      {
         var texture:Texture = null;
         if(data)
         {
            texture = _atlas.getTexture(data.name);
            if(_bitmap)
            {
               _bitmap.texture = texture;
               _bitmap.readjustSize();
            }
            else
            {
               _bitmap = _atlas.getImage(texture);
               addChild(_bitmap);
            }
            _bitmap.x = data.position.x;
            _bitmap.y = data.position.y;
         }
         else if(_bitmap)
         {
            _bitmap.x = _bitmap.y = 0;
            _bitmap.removeFromParent();
            _atlas.putImage(_bitmap);
            _bitmap = null;
         }
      }
      
      private function setTransformationMatrix(data:Object) : void
      {
         sMatrix.setTo(data.m00,data.m01,data.m10,data.m11,data.m30,data.m31);
         transformationMatrix = sMatrix;
      }
      
      private function setColor(data:Object) : void
      {
         var mode:String = null;
         var ALPHA_MODES:Array = null;
         if(data)
         {
            mode = data.mode;
            ALPHA_MODES = ["Alpha","Advanced","AD"];
            alpha = ALPHA_MODES.indexOf(mode) >= 0 ? data.alphaMultiplier : 1;
         }
         else
         {
            alpha = 1;
         }
      }
      
      private function setLoop(data:String) : void
      {
         if(data)
         {
            _loopMode = LoopMode.parse(data);
         }
         else
         {
            _loopMode = "loop";
         }
      }
      
      private function setType(data:String) : void
      {
         if(data)
         {
            _type = SymbolType.parse(data);
         }
      }
      
      private function getNumFrames() : int
      {
         var i:int = 0;
         var frameDates:Array = null;
         var numFrameDates:int = 0;
         var layerNumFrames:int = 0;
         var j:int = 0;
         var numFrames:int = 0;
         for(i = 0; i < _numLayers; )
         {
            frameDates = getLayerData(i).frames as Array;
            numFrameDates = int(frameDates ? frameDates.length : 0);
            layerNumFrames = int(numFrameDates ? frameDates[0].index : 0);
            for(j = 0; j < numFrameDates; )
            {
               layerNumFrames += frameDates[j].duration;
               j++;
            }
            if(layerNumFrames > numFrames)
            {
               numFrames = layerNumFrames;
            }
            i++;
         }
         return numFrames || 1;
      }
      
      private function getFrameLabels() : Array
      {
         var i:int = 0;
         var frameDates:Array = null;
         var numFrameDates:int = 0;
         var j:int = 0;
         var frameData:Object = null;
         var labels:Array = [];
         for(i = 0; i < _numLayers; )
         {
            frameDates = getLayerData(i).frames as Array;
            numFrameDates = int(frameDates ? frameDates.length : 0);
            for(j = 0; j < numFrameDates; )
            {
               frameData = frameDates[j];
               if("name" in frameData)
               {
                  labels[labels.length] = new FrameLabel(frameData.name,frameData.index);
               }
               j++;
            }
            i++;
         }
         labels.sortOn("frame",16);
         return labels;
      }
      
      private function getLayer(layerIndex:int) : Sprite
      {
         return _layers.getChildAt(layerIndex) as Sprite;
      }
      
      public function getNextLabel(afterLabel:String = null) : String
      {
         var i:int = 0;
         var label:FrameLabel = null;
         var numLabels:int = int(_frameLabels.length);
         var startFrame:int = getFrame(afterLabel || currentLabel);
         for(i = 0; i < numLabels; )
         {
            label = _frameLabels[i];
            if(label.frame > startFrame)
            {
               return label.name;
            }
            i++;
         }
         return _frameLabels ? _frameLabels[0].name : null;
      }
      
      public function get currentLabel() : String
      {
         var i:int = 0;
         var label:FrameLabel = null;
         var numLabels:int = int(_frameLabels.length);
         var highestLabel:* = numLabels ? _frameLabels[0] : null;
         for(i = 1; i < numLabels; )
         {
            label = _frameLabels[i];
            if(label.frame > _currentFrame)
            {
               break;
            }
            highestLabel = label;
            i++;
         }
         return highestLabel ? highestLabel.name : null;
      }
      
      public function getFrame(label:String) : int
      {
         var i:int = 0;
         var frameLabel:FrameLabel = null;
         var numLabels:int = int(_frameLabels.length);
         for(i = 0; i < numLabels; )
         {
            frameLabel = _frameLabels[i];
            if(frameLabel.name == label)
            {
               return frameLabel.frame;
            }
            i++;
         }
         return -1;
      }
      
      public function get currentFrame() : int
      {
         return _currentFrame;
      }
      
      public function set currentFrame(value:int) : void
      {
         while(value < 0)
         {
            value += _numFrames;
         }
         if(_loopMode == "playonce")
         {
            _currentFrame = MathUtil.clamp(value,0,_numFrames - 1);
         }
         else
         {
            _currentFrame = Math.abs(value % _numFrames);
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
      
      public function set type(value:String) : void
      {
         if(SymbolType.isValid(value))
         {
            _type = value;
            return;
         }
         throw new ArgumentError("Invalid symbol type: " + value);
      }
      
      public function get loopMode() : String
      {
         return _loopMode;
      }
      
      public function set loopMode(value:String) : void
      {
         if(LoopMode.isValid(value))
         {
            _loopMode = value;
            return;
         }
         throw new ArgumentError("Invalid loop mode: " + value);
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
      
      private function getLayerData(layerIndex:int) : Object
      {
         return _data.timeline.layers[layerIndex];
      }
      
      private function getFrameData(layerIndex:int, frameIndex:int) : Object
      {
         var i:int = 0;
         var frame:Object = null;
         var frames:Array = getLayerData(layerIndex).frames;
         var numFrames:int = int(frames.length);
         for(i = 0; i < numFrames; )
         {
            frame = frames[i];
            if(frame.index <= frameIndex && frame.index + frame.duration > frameIndex)
            {
               return frame;
            }
            i++;
         }
         return null;
      }
   }
}

