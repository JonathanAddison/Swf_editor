package utils
{
   import com.distriqt.extension.ziputils.ZipUtils;
   import com.distriqt.extension.ziputils.events.ZipUtilsEvent;
   import flash.filesystem.File;
   
   public class ZipUtil
   {
      
      private var app:App;
      
      private var callback:Function;
      
      public function ZipUtil()
      {
         super();
         app = App.getInstance();
         try
         {
            if(!ZipUtils.isSupported)
            {
            }
         }
         catch(e:Error)
         {
         }
      }
      
      public function unzip(src:String, dst:String, cb:Function = null) : void
      {
         this.callback = cb;
         if(!ZipUtils.isSupported)
         {
            if(this.callback != null)
            {
               this.callback(false);
               this.callback = null;
            }
            return;
         }
         var zipFile:File = File.applicationStorageDirectory.resolvePath(src);
         var destinationDir:File = File.applicationStorageDirectory.resolvePath(dst);
         this.setupEvents();
         ZipUtils.service.unzip(zipFile.nativePath,destinationDir.nativePath,true);
      }
      
      public function setupEvents() : void
      {
         ZipUtils.service.addEventListener("ziputils:unzip:complete",onUnzipComplete);
         ZipUtils.service.addEventListener("ziputils:unzip:error",onUnzipError);
      }
      
      public function removeEvents() : void
      {
         ZipUtils.service.removeEventListener("ziputils:unzip:complete",onUnzipComplete);
         ZipUtils.service.removeEventListener("ziputils:unzip:error",onUnzipError);
      }
      
      private function onUnzipComplete(evt:ZipUtilsEvent) : void
      {
         this.removeEvents();
         if(this.callback != null)
         {
            this.callback(true);
            this.callback = null;
         }
      }
      
      private function onUnzipError(evt:ZipUtilsEvent) : void
      {
         this.removeEvents();
         if(this.callback != null)
         {
            this.callback(false);
            this.callback = null;
         }
      }
   }
}

