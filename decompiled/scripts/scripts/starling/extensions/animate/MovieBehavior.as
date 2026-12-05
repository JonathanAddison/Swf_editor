package starling.extensions.animate
{
   import starling.animation.IAnimatable;
   import starling.display.DisplayObject;
   import starling.events.EventDispatcher;
   import starling.utils.MathUtil;
   
   internal class MovieBehavior extends EventDispatcher implements IAnimatable
   {
      
      private static const E:Number = 0.00001;
      
      private var _frames:Vector.<MovieFrame>;
      
      private var _frameDuration:Number;
      
      private var _currentTime:Number;
      
      private var _currentFrame:int;
      
      private var _loop:Boolean;
      
      private var _playing:Boolean;
      
      private var _wasStopped:Boolean;
      
      private var _target:DisplayObject;
      
      private var _onFrameChanged:Function;
      
      public function MovieBehavior(target:DisplayObject, onFrameChanged:Function, frameRate:Number = 24)
      {
         super();
         if(frameRate <= 0)
         {
            throw new ArgumentError("Invalid frame rate");
         }
         if(target == null)
         {
            throw new ArgumentError("Target cannot be null");
         }
         if(onFrameChanged == null)
         {
            throw new ArgumentError("Callback cannot be null");
         }
         _target = target;
         _onFrameChanged = onFrameChanged;
         _frameDuration = 1 / frameRate;
         _frames = new Vector.<MovieFrame>(0);
         _loop = true;
         _playing = true;
         _currentTime = 0;
         _currentFrame = 0;
         _wasStopped = true;
      }
      
      public function play() : void
      {
         _playing = true;
      }
      
      public function pause() : void
      {
         _playing = false;
      }
      
      public function stop() : void
      {
         _playing = false;
         _wasStopped = true;
         currentFrame = 0;
      }
      
      public function addFrameAction(index:int, action:Function) : void
      {
         getFrameAt(index).addAction(action);
      }
      
      public function removeFrameAction(index:int, action:Function) : void
      {
         getFrameAt(index).removeAction(action);
      }
      
      public function removeFrameActions(index:int) : void
      {
         getFrameAt(index).removeActions();
      }
      
      private function getFrameAt(index:int) : MovieFrame
      {
         if(index < 0 || index >= numFrames)
         {
            throw new ArgumentError("Invalid frame index");
         }
         return _frames[index];
      }
      
      public function advanceTime(passedTime:Number) : void
      {
         var restTimeInFrame:Number = NaN;
         var numActions:int = 0;
         if(!_playing)
         {
            return;
         }
         var frame:MovieFrame = _frames[_currentFrame];
         var totalTime:Number = this.totalTime;
         if(_wasStopped)
         {
            _wasStopped = false;
            if(frame.numActions)
            {
               frame.executeActions(_target,_currentFrame);
               advanceTime(passedTime);
               return;
            }
         }
         if(_currentTime >= totalTime)
         {
            if(!_loop)
            {
               return;
            }
            _currentTime = 0;
            _currentFrame = 0;
            _onFrameChanged(0);
            frame = _frames[0];
            if(frame.numActions)
            {
               frame.executeActions(_target,_currentFrame);
               advanceTime(passedTime);
               return;
            }
         }
         var finalFrame:int = _frames.length - 1;
         var frameStartTime:Number = _currentFrame * _frameDuration;
         var dispatchCompleteEvent:Boolean = false;
         var previousFrame:int = _currentFrame;
         while(_currentTime + passedTime >= frameStartTime + _frameDuration)
         {
            restTimeInFrame = _frameDuration - _currentTime + frameStartTime;
            passedTime -= restTimeInFrame;
            _currentTime = frameStartTime + _frameDuration;
            if(_currentFrame == finalFrame)
            {
               _currentTime = totalTime;
               if(hasEventListener("complete"))
               {
                  dispatchCompleteEvent = true;
               }
               else
               {
                  if(!_loop)
                  {
                     return;
                  }
                  _currentTime = 0;
                  _currentFrame = 0;
                  frameStartTime = 0;
               }
            }
            else
            {
               _currentFrame += 1;
               frameStartTime += _frameDuration;
            }
            frame = _frames[_currentFrame];
            numActions = frame.numActions;
            if(dispatchCompleteEvent)
            {
               _onFrameChanged(_currentFrame);
               dispatchEventWith("complete");
               advanceTime(passedTime);
               return;
            }
            if(numActions)
            {
               _onFrameChanged(_currentFrame);
               frame.executeActions(_target,_currentFrame);
               advanceTime(passedTime);
               return;
            }
         }
         if(previousFrame != _currentFrame)
         {
            _onFrameChanged(_currentFrame);
         }
         _currentTime += passedTime;
      }
      
      public function get numFrames() : int
      {
         return _frames.length;
      }
      
      public function set numFrames(value:int) : void
      {
         var i:int = 0;
         for(i = numFrames; i < value; )
         {
            _frames[i] = new MovieFrame();
            i++;
         }
         _frames.length = value;
      }
      
      public function get totalTime() : Number
      {
         return numFrames * _frameDuration;
      }
      
      public function get currentTime() : Number
      {
         return _currentTime;
      }
      
      public function set currentTime(value:Number) : void
      {
         value = MathUtil.clamp(value,0,totalTime);
         var prevFrame:int = _currentFrame;
         _currentFrame = value / _frameDuration;
         _currentTime = value;
         if(prevFrame != _currentFrame)
         {
            _onFrameChanged(_currentFrame);
         }
      }
      
      public function get frameRate() : Number
      {
         return 1 / _frameDuration;
      }
      
      public function set frameRate(value:Number) : void
      {
         if(value <= 0)
         {
            throw new ArgumentError("Invalid frame rate");
         }
         var newFrameDuration:Number = 1 / value;
         var acceleration:Number = newFrameDuration / _frameDuration;
         _currentTime *= acceleration;
         _frameDuration = newFrameDuration;
      }
      
      public function get loop() : Boolean
      {
         return _loop;
      }
      
      public function set loop(value:Boolean) : void
      {
         _loop = value;
      }
      
      public function get currentFrame() : int
      {
         return _currentFrame;
      }
      
      public function set currentFrame(value:int) : void
      {
         value = MathUtil.clamp(value,0,numFrames);
         var prevFrame:int = _currentFrame;
         _currentTime = _frameDuration * value;
         _currentFrame = value;
         if(prevFrame != _currentFrame)
         {
            _onFrameChanged(_currentFrame);
         }
      }
      
      public function get isPlaying() : Boolean
      {
         if(_playing)
         {
            return _loop || _currentTime < totalTime;
         }
         return false;
      }
      
      public function get isComplete() : Boolean
      {
         return !_loop && _currentTime >= totalTime;
      }
   }
}

import starling.display.DisplayObject;

class MovieFrame
{
   
   private var _actions:Vector.<Function>;
   
   public function MovieFrame()
   {
      super();
   }
   
   public function addAction(action:Function) : void
   {
      if(action == null)
      {
         throw new ArgumentError("action cannot be null");
      }
      if(_actions == null)
      {
         _actions = new Vector.<Function>(0);
      }
      if(_actions.indexOf(action) == -1)
      {
         _actions[_actions.length] = action;
      }
   }
   
   public function removeAction(action:Function) : void
   {
      var index:int = 0;
      if(_actions)
      {
         index = int(_actions.indexOf(action));
         if(index >= 0)
         {
            _actions.removeAt(index);
         }
      }
   }
   
   public function removeActions() : void
   {
      if(_actions)
      {
         _actions.length = 0;
      }
   }
   
   public function executeActions(target:DisplayObject, frameID:int) : void
   {
      var i:int = 0;
      var len:int = 0;
      var action:Function = null;
      var numArgs:int = 0;
      if(_actions)
      {
         i = 0;
         len = int(_actions.length);
         while(i < len)
         {
            action = _actions[i];
            numArgs = action.length;
            if(numArgs == 0)
            {
               action();
            }
            else if(numArgs == 1)
            {
               action(target);
            }
            else
            {
               if(numArgs != 2)
               {
                  throw new Error("Frame actions support zero, one or two parameters: movie:MovieClip, frameID:int");
               }
               action(target,frameID);
            }
            i++;
         }
      }
   }
   
   public function get numActions() : int
   {
      return _actions ? _actions.length : 0;
   }
}
