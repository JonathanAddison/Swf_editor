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
            ZipUtils.init();
            if(!ZipUtils.isSupported)
            {
            }
         }
         catch(e:Error)
         {
         }
      }
      
      public function unzip(param1:String, param2:String, param3:Function = null) : void
      {
         this.callback = param3;
         if(!ZipUtils.isSupported)
         {
            if(this.callback != null)
            {
               this.callback(false);
               this.callback = null;
            }
            return;
         }
         var _loc5_:File = File.applicationStorageDirectory.resolvePath(param1);
         var _loc4_:File = File.applicationStorageDirectory.resolvePath(param2);
         this.setupEvents();
         ZipUtils.service.unzip(_loc5_.nativePath,_loc4_.nativePath,true);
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
      
      private function onUnzipComplete(param1:ZipUtilsEvent) : void
      {
         this.removeEvents();
         if(this.callback != null)
         {
            this.callback(true);
            this.callback = null;
         }
      }
      
      private function onUnzipError(param1:ZipUtilsEvent) : void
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

