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
      
      public function BackgroundloaderFile(fileToLoad:Object)
      {
         super();
         this.fileToLoad = fileToLoad;
         this.app = App.getInstance();
         this.language = app.settingsModel.getLangugeString();
         this.initFileLoad();
      }
      
      private function initFileLoad() : void
      {
         var filenameSplit:Array = null;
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
                  filenameSplit = fileToLoad.filename.split(".");
                  localFile = File.applicationStorageDirectory.resolvePath("assets/" + fileToLoad.filepath + "" + language + "/" + filenameSplit[0] + "_" + language + "." + filenameSplit[1]);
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
                  filenameSplit = fileToLoad.filename.split(".");
                  localFile = File.applicationStorageDirectory.resolvePath("assets/" + fileToLoad.filetype + "/" + language + "/" + filenameSplit[0] + "_" + language + "." + filenameSplit[1]);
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
      
      private function fileLoadStart(evt:Event = null) : void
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
      
      private function onOpenFile(evt:Event) : void
      {
         fileAccess.removeEventListener("complete",onOpenFile);
         fileAccess.removeEventListener("ioError",onOpenFileIOError);
         stream.addEventListener("progress",onStreamProgress);
         stream.addEventListener("complete",onStreamComplete);
         stream.addEventListener("ioError",onStreamIoError);
         stream.addEventListener("securityError",onStreamSecurityError);
         stream.load(requester);
      }
      
      private function onOpenFileIOError(evt:IOErrorEvent) : void
      {
         fileAccess.removeEventListener("complete",onOpenFile);
         fileAccess.removeEventListener("ioError",onOpenFileIOError);
         app.backgroundLoader.sendError("onOpenFileIOError",fileToLoad);
         this.cleanupStream();
         app.backgroundLoader.fileFinishedLoading(fileToLoad,false);
         deleteFileToLoad();
      }
      
      private function onStreamProgress(evt:ProgressEvent) : void
      {
         var bytes:ByteArray = new ByteArray();
         var thisStart:uint = currentPosition;
         currentPosition += stream.bytesAvailable;
         sizeToLoadDone += (evt.bytesLoaded - latestBytesLoaded) / 1024 / 1024;
         latestBytesLoaded = evt.bytesLoaded;
         fileProgress = Math.round(evt.bytesLoaded / evt.bytesTotal * 100);
         stream.readBytes(bytes,thisStart);
         fileAccess.writeBytes(bytes,thisStart);
         fileToLoad.file_progress = fileProgress;
         fileToLoad.download_speed = downloadSpeed;
         app.backgroundLoader.fileProgressed(fileToLoad);
      }
      
      private function onStreamIoError(evt:IOErrorEvent) : void
      {
         app.backgroundLoader.sendError("onStreamIoError",fileToLoad);
         this.cleanupStream();
         app.backgroundLoader.fileFinishedLoading(fileToLoad,false);
         deleteFileToLoad();
      }
      
      private function onStreamSecurityError(evt:SecurityErrorEvent) : void
      {
         app.backgroundLoader.sendError("onStreamSecurityError",fileToLoad);
         this.cleanupStream();
         app.backgroundLoader.fileFinishedLoading(fileToLoad,false);
         deleteFileToLoad();
      }
      
      private function onStreamComplete(evt:Event = null) : void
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
      
      private function cleanupStreamAndLoadNext(res:Object = null) : void
      {
         this.cleanupStream();
         app.backgroundLoader.fileFinishedLoading(fileToLoad,true);
      }
      
      private function cleanupStream(res:Object = null) : void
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
         var path:String = null;
         var filenameSplit:Array = null;
         if(fileToLoad == null)
         {
            return;
         }
         if(fileToLoad.filepath != null && fileToLoad.filepath != "")
         {
            if(language != "de")
            {
               filenameSplit = fileToLoad.filename.split(".");
               path = "assets" + fileToLoad.filepath + language + "/" + filenameSplit[0];
            }
            else
            {
               path = "assets" + fileToLoad.filepath + fileToLoad.filename;
            }
         }
         else if(language != "de")
         {
            filenameSplit = fileToLoad.filename.split(".");
            path = "assets/" + fileToLoad.filetype + "/" + language + "/" + filenameSplit[0];
         }
         else
         {
            path = "assets/" + fileToLoad.filetype + "/" + fileToLoad.filename;
         }
         var currentFile:File = File.applicationStorageDirectory.resolvePath(path);
         if(currentFile != null && Boolean(currentFile.exists))
         {
            try
            {
               currentFile.deleteFileAsync();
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

