package utils
{
   import com.distriqt.extension.volume.Volume;
   import com.distriqt.extension.volume.events.VolumeEvent;
   
   public class VolumeUtil
   {
      
      private var app:App;
      
      public function VolumeUtil()
      {
         super();
         app = App.getInstance();
         try
         {
            Volume.init();
            if(Volume.isSupported)
            {
               Volume.service.setVolumeControlStream("stream:music");
               this.setupEvents();
            }
            app.log("Volume.isSupported:     " + Volume.isSupported);
            app.log("Volume.service.version: " + Volume.service.version);
         }
         catch(e:Error)
         {
         }
      }
      
      public function setupEvents() : void
      {
         if(!Volume.isSupported)
         {
            return;
         }
         Volume.service.monitorMuteState(true);
         Volume.service.addEventListener("volume:changed",onVolumeChange);
         if(app.config.os == "ios")
         {
            if(this.isMuted())
            {
               Volume.service.addEventListener("volume:unmuted",onUnmute);
            }
            else
            {
               Volume.service.addEventListener("volume:muted",onMute);
            }
         }
         Volume.service.register();
      }
      
      public function removeEvents() : void
      {
         Volume.service.monitorMuteState(false);
         Volume.service.removeEventListener("volume:changed",onVolumeChange);
         Volume.service.removeEventListener("volume:unmuted",onUnmute);
         Volume.service.removeEventListener("volume:muted",onMute);
         Volume.service.unregister();
      }
      
      private function onMute(param1:VolumeEvent) : void
      {
         Volume.service.removeEventListener("volume:muted",onMute);
         Volume.service.addEventListener("volume:unmuted",onUnmute);
      }
      
      private function onUnmute(param1:VolumeEvent) : void
      {
         Volume.service.removeEventListener("volume:unmuted",onUnmute);
         Volume.service.addEventListener("volume:muted",onMute);
      }
      
      private function onVolumeChange(param1:VolumeEvent) : void
      {
         if(param1.stream == "stream:music")
         {
         }
      }
      
      public function isSupported() : Boolean
      {
         return Volume.isSupported;
      }
      
      public function getVolume() : Number
      {
         if(Volume.isSupported)
         {
            return Volume.service.getVolume();
         }
         return -1;
      }
      
      public function isMuted() : Boolean
      {
         if(!Volume.isSupported)
         {
            return false;
         }
         if(app.config != null && app.config.os == "ios" && Boolean(Volume.service.isMuted()))
         {
            return true;
         }
         if(this.getVolume() <= 0)
         {
            return true;
         }
         return false;
      }
      
      public function setVolume(param1:Number) : void
      {
         if(Volume.isSupported)
         {
            Volume.service.setVolume(param1);
         }
      }
   }
}

