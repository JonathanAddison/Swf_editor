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
         var options:AudioPlayerOptions = new AudioPlayerOptions();
         this.audioPlayer = MediaPlayer.service.createAudioPlayer(options);
         this.audioPlayer.addEventListener("audioplayer:complete",onAudioComplete);
         this.audioPlayer.addEventListener("audioplayer:loaded",onAudioLoaded);
      }
      
      private function onPaused(evt:AudioPlayerEvent) : void
      {
         trace("MyAudioPlayer onPaused");
      }
      
      private function onInterruptStart(evt:AudioPlayerEvent) : void
      {
         trace("MyAudioPlayer onInterruptStart");
      }
      
      private function onInterruptEnd(evt:AudioPlayerEvent) : void
      {
         trace("MyAudioPlayer onInterruptEnd");
      }
      
      public function playSound(name:String = null) : void
      {
         var nextSound:String = null;
         var fileName:String = null;
         var targetSoundFile:File = null;
         var sourceSoundFile:File = null;
         if(name != null)
         {
            this.audiofiles.push(name);
         }
         if(this.state == "idle")
         {
            nextSound = this.getNextSound();
            if(nextSound != null)
            {
               this.state = "playing";
               fileName = "assets/sound/" + nextSound + ".mp3";
               targetSoundFile = File.applicationStorageDirectory.resolvePath(fileName);
               if(!targetSoundFile.exists)
               {
                  sourceSoundFile = File.applicationDirectory.resolvePath(fileName);
                  sourceSoundFile.copyTo(targetSoundFile,false);
                  targetSoundFile = File.applicationStorageDirectory.resolvePath(fileName);
               }
               this.audioPlayer.load(targetSoundFile.nativePath);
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
      
      private function onAudioComplete(evt:AudioPlayerEvent) : void
      {
         this.state = "idle";
         this.playSound();
      }
      
      private function onAudioLoaded(evt:AudioPlayerEvent) : void
      {
      }
      
      private function onAudioError(evt:MediaErrorEvent) : void
      {
      }
   }
}

