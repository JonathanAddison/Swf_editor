package utils.backgroundload
{
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.events.ProgressEvent;
   import flash.events.SecurityErrorEvent;
   import flash.filesystem.File;
   import flash.filesystem.FileStream;
   import flash.net.URLRequest;
   import flash.net.URLStream;
   import flash.utils.ByteArray;
   
   public class BackgroundloaderFile
   {
      
      private var currentPosition:uint;
      
      private var stream:URLStream;
      
      private var fileAccess:FileStream;
      
      private var requester:URLRequest;
      
      private var removePath:String;
      
      private var localFile:File;
      
      private var fileProgress:Number = 0;
      
      private var downloadSpeed:Number = 0;
      
      private var latestSizeToLoadDone:Number = 0;
      
      private var sizeToLoadDone:Number = 0;
      
      private var latestBytesLoaded:Number = 0;
      
      private var app:App;
      
      public var fileToLoad:Object;
      
      private var language:String;
      
      public function BackgroundloaderFile(param1:Object)
      {
         super();
         this.fileToLoad = param1;
         this.app = App.getInstance();
         this.language = app.settingsModel.getLangugeString();
         this.initFileLoad();
      }
      
      private function initFileLoad() : void
      {
         var _loc1_:Array = null;
         if(fileToLoad != null)
         {
            if(fileToLoad.type != null && fileToLoad.type == "reflink")
            {
               removePath = "https://backgroundloads.reality-games.com/thesign" + fileToLoad.filepath + fileToLoad.filename;
               localFile = File.applicationStorageDirectory.resolvePath("assets/" + fileToLoad.filepath + "" + fileToLoad.filename);
            }
            else if(fileToLoad.filepath != null)
            {
               removePath = "https://backgroundloads.reality-games.com/thesign" + fileToLoad.filepath + fileToLoad.lang + "/" + fileToLoad.filename;
               if(language != "de" && fileToLoad.lang != "default")
               {
                  _loc1_ = fileToLoad.filename.split(".");
                  localFile = File.applicationStorageDirectory.resolvePath("assets/" + fileToLoad.filepath + "" + language + "/" + _loc1_[0] + "_" + language + "." + _loc1_[1]);
               }
               else
               {
                  localFile = File.applicationStorageDirectory.resolvePath("assets/" + fileToLoad.filepath + "" + fileToLoad.filename);
               }
            }
            else
            {
               removePath = "https://backgroundloads.reality-games.com/thesign/backgroundloads/" + fileToLoad.filetype + "/" + fileToLoad.lang + "/" + fileToLoad.filename;
               if(language != "de" && fileToLoad.lang != "default")
               {
                  _loc1_ = fileToLoad.filename.split(".");
                  localFile = File.applicationStorageDirectory.resolvePath("assets/" + fileToLoad.filetype + "/" + language + "/" + _loc1_[0] + "_" + language + "." + _loc1_[1]);
               }
               else
               {
                  localFile = File.applicationStorageDirectory.resolvePath("assets/" + fileToLoad.filetype + "/" + fileToLoad.filename);
               }
            }
         }
         if(localFile != null && Boolean(localFile.exists))
         {
            localFile.addEventListener("complete",fileLoadStart);
            localFile.deleteFileAsync();
         }
         else
         {
            this.fileLoadStart();
         }
      }
      
      private function fileLoadStart(param1:Event = null) : void
      {
         if(localFile != null)
         {
            localFile.removeEventListener("complete",fileLoadStart);
         }
         this.currentPosition = 0;
         this.stream = new URLStream();
         this.fileAccess = new FileStream();
         this.requester = new URLRequest(removePath);
         fileAccess.addEventListener("complete",onOpenFile);
         fileAccess.addEventListener("ioError",onOpenFileIOError);
         fileAccess.openAsync(localFile,"update");
      }
      
      private function onOpenFile(param1:Event) : void
      {
         fileAccess.removeEventListener("complete",onOpenFile);
         fileAccess.removeEventListener("ioError",onOpenFileIOError);
         stream.addEventListener("progress",onStreamProgress);
         stream.addEventListener("complete",onStreamComplete);
         stream.addEventListener("ioError",onStreamIoError);
         stream.addEventListener("securityError",onStreamSecurityError);
         stream.load(requester);
      }
      
      private function onOpenFileIOError(param1:IOErrorEvent) : void
      {
         fileAccess.removeEventListener("complete",onOpenFile);
         fileAccess.removeEventListener("ioError",onOpenFileIOError);
         app.backgroundLoader.sendError("onOpenFileIOError",fileToLoad);
         this.cleanupStream();
         app.backgroundLoader.fileFinishedLoading(fileToLoad,false);
         deleteFileToLoad();
      }
      
      private function onStreamProgress(param1:ProgressEvent) : void
      {
         var _loc2_:ByteArray = new ByteArray();
         var _loc3_:uint = currentPosition;
         currentPosition += stream.bytesAvailable;
         sizeToLoadDone += (param1.bytesLoaded - latestBytesLoaded) / 1024 / 1024;
         latestBytesLoaded = param1.bytesLoaded;
         fileProgress = Math.round(param1.bytesLoaded / param1.bytesTotal * 100);
         stream.readBytes(_loc2_,_loc3_);
         fileAccess.writeBytes(_loc2_,_loc3_);
         fileToLoad.file_progress = fileProgress;
         fileToLoad.download_speed = downloadSpeed;
         app.backgroundLoader.fileProgressed(fileToLoad);
      }
      
      private function onStreamIoError(param1:IOErrorEvent) : void
      {
         app.backgroundLoader.sendError("onStreamIoError",fileToLoad);
         this.cleanupStream();
         app.backgroundLoader.fileFinishedLoading(fileToLoad,false);
         deleteFileToLoad();
      }
      
      private function onStreamSecurityError(param1:SecurityErrorEvent) : void
      {
         app.backgroundLoader.sendError("onStreamSecurityError",fileToLoad);
         this.cleanupStream();
         app.backgroundLoader.fileFinishedLoading(fileToLoad,false);
         deleteFileToLoad();
      }
      
      private function onStreamComplete(param1:Event = null) : void
      {
         if(fileToLoad != null)
         {
            fileToLoad.status = "loaded";
            if(fileToLoad.type != null && fileToLoad.type == "reflink")
            {
               app.reflinksModel.save(fileToLoad,cleanupStreamAndLoadNext);
            }
            else if(fileToLoad.type != null && fileToLoad.type == "gallery")
            {
               if(fileToLoad.is_preview && app.galleriesModel)
               {
                  app.galleriesModel.save({
                     "id":fileToLoad.id,
                     "status_preview":fileToLoad.status
                  },cleanupStreamAndLoadNext);
               }
               else if(app.galleriesModel)
               {
                  app.galleriesModel.save({
                     "id":fileToLoad.id,
                     "status":fileToLoad.status
                  },cleanupStreamAndLoadNext);
               }
            }
            else if(app.backgroundloadsModel)
            {
               app.backgroundloadsModel.save(fileToLoad,cleanupStreamAndLoadNext);
            }
         }
         else
         {
            cleanupStreamAndLoadNext();
         }
      }
      
      private function cleanupStreamAndLoadNext(param1:Object = null) : void
      {
         this.cleanupStream();
         app.backgroundLoader.fileFinishedLoading(fileToLoad,true);
      }
      
      private function cleanupStream(param1:Object = null) : void
      {
         if(this.stream != null)
         {
            try
            {
               stream.stop();
               stream.close();
            }
            catch(e:Error)
            {
            }
            stream.removeEventListener("progress",onStreamProgress);
            stream.removeEventListener("complete",onStreamComplete);
            stream.removeEventListener("ioError",onStreamIoError);
            stream.removeEventListener("securityError",onStreamSecurityError);
         }
         if(this.fileAccess != null)
         {
            try
            {
               fileAccess.close();
            }
            catch(e:Error)
            {
            }
         }
         if(localFile != null)
         {
            if(!localFile.exists)
            {
               app.backgroundLoader.sendError("FILE_MISSING_CLEANUP",fileToLoad);
            }
         }
         if(this.localFile != null)
         {
            this.localFile.removeEventListener("complete",fileLoadStart);
         }
         this.stream = null;
         this.fileAccess = null;
         this.requester = null;
         this.currentPosition = 0;
         this.localFile = null;
         this.removePath = "";
      }
      
      public function stopLoading() : void
      {
         this.cleanupStream();
         deleteFileToLoad();
      }
      
      public function deleteFileToLoad() : void
      {
         var _loc1_:String = null;
         var _loc2_:Array = null;
         if(fileToLoad == null)
         {
            return;
         }
         if(fileToLoad.filepath != null && fileToLoad.filepath != "")
         {
            if(language != "de")
            {
               _loc2_ = fileToLoad.filename.split(".");
               _loc1_ = "assets" + fileToLoad.filepath + language + "/" + _loc2_[0];
            }
            else
            {
               _loc1_ = "assets" + fileToLoad.filepath + fileToLoad.filename;
            }
         }
         else if(language != "de")
         {
            _loc2_ = fileToLoad.filename.split(".");
            _loc1_ = "assets/" + fileToLoad.filetype + "/" + language + "/" + _loc2_[0];
         }
         else
         {
            _loc1_ = "assets/" + fileToLoad.filetype + "/" + fileToLoad.filename;
         }
         var _loc3_:File = File.applicationStorageDirectory.resolvePath(_loc1_);
         if(_loc3_ != null && Boolean(_loc3_.exists))
         {
            try
            {
               _loc3_.deleteFileAsync();
            }
            catch(e:Error)
            {
            }
         }
      }
      
      private function calcDownloadSpeed() : void
      {
         this.downloadSpeed = this.sizeToLoadDone - this.latestSizeToLoadDone;
         this.latestSizeToLoadDone = this.sizeToLoadDone;
      }
   }
}

