package starling.extensions.animate
{
   import starling.animation.IAnimatable;
   import starling.display.DisplayObjectContainer;
   
   public class Animation extends DisplayObjectContainer implements IAnimatable
   {
      
      private var _symbol:Symbol;
      
      private var _behavior:MovieBehavior;
      
      private var _cumulatedTime:Number = 0;
      
      public function Animation(param1:String, param2:AnimationAtlas)
      {
         super();
         _symbol = new Symbol(param2.getSymbolData(param1),param2);
         _symbol.update();
         addChild(_symbol);
         _behavior = new MovieBehavior(this,onFrameChanged,param2.frameRate);
         _behavior.numFrames = _symbol.numFrames;
         _behavior.addEventListener("complete",onComplete);
         play();
      }
      
      private function onComplete() : void
      {
         dispatchEventWith("complete");
      }
      
      private function onFrameChanged(param1:int) : void
      {
         _symbol.currentFrame = param1;
      }
      
      public function play() : void
      {
         _behavior.play();
      }
      
      public function pause() : void
      {
         _behavior.pause();
      }
      
      public function stop() : void
      {
         _behavior.stop();
      }
      
      public function gotoFrame(param1:*) : void
      {
         currentFrame = param1 is String ? _symbol.getFrame(param1 as String) : int(param1);
      }
      
      public function addFrameAction(param1:*, param2:Function) : void
      {
         var _loc3_:int = param1 is String ? _symbol.getFrame(param1 as String) : int(param1);
         _behavior.addFrameAction(_loc3_,param2);
      }
      
      public function removeFrameAction(param1:*, param2:Function) : void
      {
         var _loc3_:int = param1 is String ? _symbol.getFrame(param1 as String) : int(param1);
         _behavior.removeFrameAction(_loc3_,param2);
      }
      
      public function removeFrameActions(param1:*) : void
      {
         var _loc2_:int = param1 is String ? _symbol.getFrame(param1 as String) : int(param1);
         _behavior.removeFrameActions(_loc2_);
      }
      
      public function advanceTime(param1:Number) : void
      {
         var _loc2_:Number = _behavior.frameRate;
         var _loc3_:Number = _cumulatedTime;
         _behavior.advanceTime(param1);
         _cumulatedTime += param1;
         if(int(_loc3_ * _loc2_) != int(_cumulatedTime * _loc2_))
         {
            _symbol.nextFrame_MovieClips();
         }
      }
      
      public function getNextLabel(param1:String = null) : String
      {
         return _symbol.getNextLabel(param1);
      }
      
      public function getFrame(param1:String) : int
      {
         return _symbol.getFrame(param1);
      }
      
      public function get currentLabel() : String
      {
         return _symbol.currentLabel;
      }
      
      public function get currentFrame() : int
      {
         return _behavior.currentFrame;
      }
      
      public function set currentFrame(param1:int) : void
      {
         _behavior.currentFrame = param1;
      }
      
      public function get currentTime() : Number
      {
         return _behavior.currentTime;
      }
      
      public function set currentTime(param1:Number) : void
      {
         _behavior.currentTime = param1;
      }
      
      public function get frameRate() : Number
      {
         return _behavior.frameRate;
      }
      
      public function set frameRate(param1:Number) : void
      {
         _behavior.frameRate = param1;
      }
      
      public function get loop() : Boolean
      {
         return _behavior.loop;
      }
      
      public function set loop(param1:Boolean) : void
      {
         _behavior.loop = param1;
      }
      
      public function get numFrames() : int
      {
         return _behavior.numFrames;
      }
      
      public function get isPlaying() : Boolean
      {
         return _behavior.isPlaying;
      }
      
      public function get totalTime() : Number
      {
         return _behavior.totalTime;
      }
   }
}

