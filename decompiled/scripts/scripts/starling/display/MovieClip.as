package starling.display
{
   import flash.errors.IllegalOperationError;
   import flash.media.Sound;
   import flash.media.SoundTransform;
   import starling.animation.IAnimatable;
   import starling.textures.Texture;
   
   public class MovieClip extends Image implements IAnimatable
   {
      
      private var _frames:Vector.<MovieClipFrame>;
      
      private var _defaultFrameDuration:Number;
      
      private var _currentTime:Number;
      
      private var _currentFrameID:int;
      
      private var _loop:Boolean;
      
      private var _playing:Boolean;
      
      private var _muted:Boolean;
      
      private var _wasStopped:Boolean;
      
      private var _soundTransform:SoundTransform;
      
      public function MovieClip(textures:Vector.<Texture>, fps:Number = 12)
      {
         if(textures.length > 0)
         {
            super(textures[0]);
            init(textures,fps);
            return;
         }
         throw new ArgumentError("Empty texture array");
      }
      
      private function init(textures:Vector.<Texture>, fps:Number) : void
      {
         var i:int = 0;
         if(fps <= 0)
         {
            throw new ArgumentError("Invalid fps: " + fps);
         }
         var numFrames:int = int(textures.length);
         _defaultFrameDuration = 1 / fps;
         _loop = true;
         _playing = true;
         _currentTime = 0;
         _currentFrameID = 0;
         _wasStopped = true;
         _frames = new Vector.<MovieClipFrame>(0);
         for(i = 0; i < numFrames; )
         {
            _frames[i] = new MovieClipFrame(textures[i],_defaultFrameDuration,_defaultFrameDuration * i);
            i++;
         }
      }
      
      public function addFrame(texture:Texture, sound:Sound = null, duration:Number = -1) : void
      {
         addFrameAt(numFrames,texture,sound,duration);
      }
      
      public function addFrameAt(frameID:int, texture:Texture, sound:Sound = null, duration:Number = -1) : void
      {
         var prevStartTime:Number = NaN;
         var prevDuration:Number = NaN;
         if(frameID < 0 || frameID > numFrames)
         {
            throw new ArgumentError("Invalid frame id");
         }
         if(duration < 0)
         {
            duration = _defaultFrameDuration;
         }
         var frame:MovieClipFrame = new MovieClipFrame(texture,duration);
         frame.sound = sound;
         _frames.insertAt(frameID,frame);
         if(frameID == numFrames)
         {
            prevStartTime = Number(frameID > 0 ? _frames[frameID - 1].startTime : 0);
            prevDuration = Number(frameID > 0 ? _frames[frameID - 1].duration : 0);
            frame.startTime = prevStartTime + prevDuration;
         }
         else
         {
            updateStartTimes();
         }
      }
      
      public function removeFrameAt(frameID:int) : void
      {
         if(frameID < 0 || frameID >= numFrames)
         {
            throw new ArgumentError("Invalid frame id");
         }
         if(numFrames == 1)
         {
            throw new IllegalOperationError("Movie clip must not be empty");
         }
         _frames.removeAt(frameID);
         if(frameID != numFrames)
         {
            updateStartTimes();
         }
      }
      
      public function getFrameTexture(frameID:int) : Texture
      {
         if(frameID < 0 || frameID >= numFrames)
         {
            throw new ArgumentError("Invalid frame id");
         }
         return _frames[frameID].texture;
      }
      
      public function setFrameTexture(frameID:int, texture:Texture) : void
      {
         if(frameID < 0 || frameID >= numFrames)
         {
            throw new ArgumentError("Invalid frame id");
         }
         _frames[frameID].texture = texture;
      }
      
      public function getFrameSound(frameID:int) : Sound
      {
         if(frameID < 0 || frameID >= numFrames)
         {
            throw new ArgumentError("Invalid frame id");
         }
         return _frames[frameID].sound;
      }
      
      public function setFrameSound(frameID:int, sound:Sound) : void
      {
         if(frameID < 0 || frameID >= numFrames)
         {
            throw new ArgumentError("Invalid frame id");
         }
         _frames[frameID].sound = sound;
      }
      
      public function getFrameAction(frameID:int) : Function
      {
         if(frameID < 0 || frameID >= numFrames)
         {
            throw new ArgumentError("Invalid frame id");
         }
         return _frames[frameID].action;
      }
      
      public function setFrameAction(frameID:int, action:Function) : void
      {
         if(frameID < 0 || frameID >= numFrames)
         {
            throw new ArgumentError("Invalid frame id");
         }
         _frames[frameID].action = action;
      }
      
      public function getFrameDuration(frameID:int) : Number
      {
         if(frameID < 0 || frameID >= numFrames)
         {
            throw new ArgumentError("Invalid frame id");
         }
         return _frames[frameID].duration;
      }
      
      public function setFrameDuration(frameID:int, duration:Number) : void
      {
         if(frameID < 0 || frameID >= numFrames)
         {
            throw new ArgumentError("Invalid frame id");
         }
         _frames[frameID].duration = duration;
         updateStartTimes();
      }
      
      public function reverseFrames() : void
      {
         _frames.reverse();
         _currentTime = totalTime - _currentTime;
         _currentFrameID = numFrames - _currentFrameID - 1;
         updateStartTimes();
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
      
      private function updateStartTimes() : void
      {
         var i:int = 0;
         var numFrames:int = this.numFrames;
         var prevFrame:MovieClipFrame = _frames[0];
         prevFrame.startTime = 0;
         for(i = 1; i < numFrames; )
         {
            _frames[i].startTime = prevFrame.startTime + prevFrame.duration;
            prevFrame = _frames[i];
            i++;
         }
      }
      
      public function advanceTime(passedTime:Number) : void
      {
         var restTimeInFrame:Number = NaN;
         var changedFrame:Boolean = false;
         if(!_playing)
         {
            return;
         }
         var frame:MovieClipFrame = _frames[_currentFrameID];
         if(_wasStopped)
         {
            _wasStopped = false;
            frame.playSound(_soundTransform);
            if(frame.action != null)
            {
               frame.executeAction(this,_currentFrameID);
               advanceTime(passedTime);
               return;
            }
         }
         if(_currentTime == totalTime)
         {
            if(!_loop)
            {
               return;
            }
            _currentTime = 0;
            _currentFrameID = 0;
            frame = _frames[0];
            frame.playSound(_soundTransform);
            texture = frame.texture;
            if(frame.action != null)
            {
               frame.executeAction(this,_currentFrameID);
               advanceTime(passedTime);
               return;
            }
         }
         var finalFrameID:int = _frames.length - 1;
         var dispatchCompleteEvent:Boolean = false;
         var frameAction:Function = null;
         var previousFrameID:int = _currentFrameID;
         while(_currentTime + passedTime >= frame.endTime)
         {
            changedFrame = false;
            restTimeInFrame = frame.duration - _currentTime + frame.startTime;
            passedTime -= restTimeInFrame;
            _currentTime = frame.startTime + frame.duration;
            if(_currentFrameID == finalFrameID)
            {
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
                  _currentFrameID = 0;
                  changedFrame = true;
               }
            }
            else
            {
               _currentFrameID += 1;
               changedFrame = true;
            }
            frame = _frames[_currentFrameID];
            frameAction = frame.action;
            if(changedFrame)
            {
               frame.playSound(_soundTransform);
            }
            if(dispatchCompleteEvent)
            {
               texture = frame.texture;
               dispatchEventWith("complete");
               advanceTime(passedTime);
               return;
            }
            if(frameAction != null)
            {
               texture = frame.texture;
               frame.executeAction(this,_currentFrameID);
               advanceTime(passedTime);
               return;
            }
         }
         if(previousFrameID != _currentFrameID)
         {
            texture = _frames[_currentFrameID].texture;
         }
         _currentTime += passedTime;
      }
      
      public function get numFrames() : int
      {
         return _frames.length;
      }
      
      public function get totalTime() : Number
      {
         var lastFrame:MovieClipFrame = _frames[_frames.length - 1];
         return lastFrame.startTime + lastFrame.duration;
      }
      
      public function get currentTime() : Number
      {
         return _currentTime;
      }
      
      public function set currentTime(value:Number) : void
      {
         if(value < 0 || value > totalTime)
         {
            throw new ArgumentError("Invalid time: " + value);
         }
         var lastFrameID:int = _frames.length - 1;
         _currentTime = value;
         _currentFrameID = 0;
         while(_currentFrameID < lastFrameID && _frames[_currentFrameID + 1].startTime <= value)
         {
            ++_currentFrameID;
         }
         var frame:MovieClipFrame = _frames[_currentFrameID];
         texture = frame.texture;
      }
      
      public function get loop() : Boolean
      {
         return _loop;
      }
      
      public function set loop(value:Boolean) : void
      {
         _loop = value;
      }
      
      public function get muted() : Boolean
      {
         return _muted;
      }
      
      public function set muted(value:Boolean) : void
      {
         _muted = value;
      }
      
      public function get soundTransform() : SoundTransform
      {
         return _soundTransform;
      }
      
      public function set soundTransform(value:SoundTransform) : void
      {
         _soundTransform = value;
      }
      
      public function get currentFrame() : int
      {
         return _currentFrameID;
      }
      
      public function set currentFrame(value:int) : void
      {
         if(value < 0 || value >= numFrames)
         {
            throw new ArgumentError("Invalid frame id");
         }
         currentTime = _frames[value].startTime;
      }
      
      public function get fps() : Number
      {
         return 1 / _defaultFrameDuration;
      }
      
      public function set fps(value:Number) : void
      {
         var i:int = 0;
         if(value <= 0)
         {
            throw new ArgumentError("Invalid fps: " + value);
         }
         var newFrameDuration:Number = 1 / value;
         var acceleration:Number = newFrameDuration / _defaultFrameDuration;
         _currentTime *= acceleration;
         _defaultFrameDuration = newFrameDuration;
         for(i = 0; i < numFrames; )
         {
            _frames[i].duration *= acceleration;
            i++;
         }
         updateStartTimes();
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

import flash.media.Sound;
import flash.media.SoundTransform;
import starling.display.MovieClip;
import starling.textures.Texture;

class MovieClipFrame
{
   
   public var texture:Texture;
   
   public var sound:Sound;
   
   public var duration:Number;
   
   public var startTime:Number;
   
   public var action:Function;
   
   public function MovieClipFrame(texture:Texture, duration:Number = 0.1, startTime:Number = 0)
   {
      super();
      this.texture = texture;
      this.duration = duration;
      this.startTime = startTime;
   }
   
   public function playSound(transform:SoundTransform) : void
   {
      if(sound)
      {
         sound.play(0,0,transform);
      }
   }
   
   public function executeAction(movie:MovieClip, frameID:int) : void
   {
      var numArgs:int = 0;
      if(action != null)
      {
         numArgs = int(action.length);
         if(numArgs == 0)
         {
            action();
         }
         else if(numArgs == 1)
         {
            action(movie);
         }
         else
         {
            if(numArgs != 2)
            {
               throw new Error("Frame actions support zero, one or two parameters: movie:MovieClip, frameID:int");
            }
            action(movie,frameID);
         }
      }
   }
   
   public function get endTime() : Number
   {
      return startTime + duration;
   }
}
