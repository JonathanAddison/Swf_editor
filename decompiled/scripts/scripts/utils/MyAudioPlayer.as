package utils
{
   import com.distriqt.extension.mediaplayer.MediaPlayer;
   import com.distriqt.extension.mediaplayer.audio.AudioPlayer;
   import com.distriqt.extension.mediaplayer.audio.AudioPlayerOptions;
   import com.distriqt.extension.mediaplayer.events.AudioPlayerEvent;
   import com.distriqt.extension.mediaplayer.events.MediaErrorEvent;
   import flash.filesystem.File;
   
   public class MyAudioPlayer
   {
      
      public static const STATE_PLAYING:String = "playing";
      
      public static const STATE_IDLE:String = "idle";
      
      public var state:String = "idle";
      
      private var audiofiles:Array = [];
      
      private var audioPlayer:AudioPlayer;
      
      public function MyAudioPlayer()
      {
         super();
         var _loc1_:AudioPlayerOptions = new AudioPlayerOptions();
         this.audioPlayer = MediaPlayer.service.createAudioPlayer(_loc1_);
         this.audioPlayer.addEventListener("audioplayer:complete",onAudioComplete);
         this.audioPlayer.addEventListener("audioplayer:loaded",onAudioLoaded);
      }
      
      private function onPaused(param1:AudioPlayerEvent) : void
      {
      }
      
      private function onInterruptStart(param1:AudioPlayerEvent) : void
      {
      }
      
      private function onInterruptEnd(param1:AudioPlayerEvent) : void
      {
      }
      
      public function playSound(param1:String = null) : void
      {
         var _loc5_:String = null;
         var _loc2_:String = null;
         var _loc3_:File = null;
         var _loc4_:File = null;
         if(param1 != null)
         {
            this.audiofiles.push(param1);
         }
         if(this.state == "idle")
         {
            _loc5_ = this.getNextSound();
            if(_loc5_ != null)
            {
               this.state = "playing";
               _loc2_ = "assets/sound/" + _loc5_ + ".mp3";
               _loc3_ = File.applicationStorageDirectory.resolvePath(_loc2_);
               if(!_loc3_.exists)
               {
                  _loc4_ = File.applicationDirectory.resolvePath(_loc2_);
                  _loc4_.copyTo(_loc3_,false);
                  _loc3_ = File.applicationStorageDirectory.resolvePath(_loc2_);
               }
               this.audioPlayer.load(_loc3_.nativePath);
               this.audioPlayer.play();
            }
         }
      }
      
      private function getNextSound() : String
      {
         if(this.audiofiles.length > 0)
         {
            return this.audiofiles.shift();
         }
         return null;
      }
      
      private function onAudioComplete(param1:AudioPlayerEvent) : void
      {
         this.state = "idle";
         this.playSound();
      }
      
      private function onAudioLoaded(param1:AudioPlayerEvent) : void
      {
      }
      
      private function onAudioError(param1:MediaErrorEvent) : void
      {
      }
   }
}

