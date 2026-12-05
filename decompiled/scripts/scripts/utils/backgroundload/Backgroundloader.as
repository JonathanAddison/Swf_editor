package utils.backgroundload
{
   import flash.filesystem.File;
   import flash.utils.clearInterval;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   import starling.display.Sprite;
   import starling.events.Event;
   import utils.GUID;
   import utils.connection.external.Network;
   
   public class Backgroundloader extends Sprite
   {
      
      public static const SEND_ERROR:String = "bgloaderErrors/saveError";
      
      public static const BGLOAD_PROGRESS:String = "bgload_progress";
      
      public static const MAX_LOADTRIES:int = 5;
      
      public static const MAX_PARALLEL_DOWNLOADS:int = 2;
      
      public static const MAX_DAYS_TO_LOAD:int = 9;
      
      private var _app:App;
      
      private var language:String;
      
      private var dayLoading:int;
      
      private var startTimeout:uint;
      
      private var speedcalcTimeout:uint;
      
      private var filesToLoad:Array = [];
      
      private var filesToLoadStartcount:int = 0;
      
      private var filesLoading:Array = [];
      
      private var filesProgress:Number = 0;
      
      private var networkReachable:Boolean = true;
      
      private var failedFilesReset:Boolean = false;
      
      public function Backgroundloader()
      {
         super();
         _app = App.getInstance();
         _app.networkUtil.addEventListener("networkHasChanged",onNetworkChanged);
         if(!failedFilesReset)
         {
            failedFilesReset = true;
            _app.backgroundloadsModel.resetFailedFiles();
         }
      }
      
      private function prepareStartLoading() : Boolean
      {
         language = _app.settingsModel.getLangugeString();
         networkReachable = _app.networkUtil.isReachable();
         clearTimeout(startTimeout);
         clearInterval(speedcalcTimeout);
         var localDir:File = File.applicationStorageDirectory.resolvePath("assets/");
         if(!localDir.exists)
         {
            localDir.createDirectory();
            if(!localDir.exists)
            {
               this.sendError("localdir_not_found");
               this.loadingFinished();
               return false;
            }
         }
         return true;
      }
      
      public function addFilesToLoad(files:Array, unshift:Boolean = false) : void
      {
         var i:int = 0;
         if(!this.prepareStartLoading())
         {
            return;
         }
         for(i = 0; i < files.length; )
         {
            removeFromQueue(files[i]);
            files[i].hash = GUID.create();
            i++;
         }
         if(unshift)
         {
            filesToLoad = files.concat(filesToLoad);
         }
         else
         {
            filesToLoad = filesToLoad.concat(files);
         }
         if(this.filesToLoadStartcount <= 0)
         {
            this.filesToLoadStartcount = this.filesToLoad.length;
         }
         else
         {
            this.filesToLoadStartcount += files.length;
         }
         this.dispatchEventWith("bgload_progress",false,{
            "kind":"added",
            "networkReachable":networkReachable,
            "files_count":filesToLoadStartcount - filesToLoad.length,
            "files_max":filesToLoadStartcount,
            "files_progress":filesProgress,
            "file_progress":null,
            "download_speed":0,
            "language":language,
            "day":dayLoading
         });
         loadNextFile();
      }
      
      public function startLoadingGallery(gallery_group_id:int, unshift:Boolean = false, callback:Function = null) : int
      {
         var i:int = 0;
         var files:Array = _app.backgroundloadsModel.getUnfinishedGalleryFiles(gallery_group_id);
         if(callback != null)
         {
            if(files != null && files.length > 0)
            {
               for(i = 0; i < files.length; )
               {
                  files[i].callback = callback;
                  i++;
               }
            }
         }
         addFilesToLoad(files,unshift);
         return files.length;
      }
      
      public function startLoadingReflinks(unshift:Boolean = false, callback:Function = null) : int
      {
         var i:int = 0;
         var files:Array = _app.backgroundloadsModel.getUnfinishedReflinkFiles();
         if(callback != null)
         {
            if(files != null && files.length > 0)
            {
               for(i = 0; i < files.length; )
               {
                  files[i].callback = callback;
                  i++;
               }
            }
         }
         addFilesToLoad(files,unshift);
         return files.length;
      }
      
      public function startLoading(dayToLoad:int = -1, unshift:Boolean = false) : void
      {
         dayToLoad = dayToLoad > -1 ? dayToLoad : int(_app.settingsModel.getSetting("current_day"));
         dayToLoad = Math.min(9,Math.max(1,dayToLoad));
         dayLoading = dayToLoad;
         var day_finished:Boolean = _app.backgroundloadsModel.hasDayFinishedLoading(dayToLoad);
         if(day_finished)
         {
            if(dayToLoad < 9)
            {
               startLoading(dayToLoad + 1,unshift);
            }
            return;
         }
         addFilesToLoad(_app.backgroundloadsModel.getUnfinishedFilesUntilDay(dayToLoad),unshift);
      }
      
      public function stopLoading() : void
      {
         var i:int = 0;
         for(i = 0; i < filesLoading.length; )
         {
            BackgroundloaderFile(filesLoading[i]).stopLoading();
            i++;
         }
         this.filesProgress = 0;
         this.filesToLoadStartcount = 0;
         this.filesToLoad = [];
         this.filesLoading = [];
         this.dispatchEventWith("bgload_progress",false,{
            "kind":"stopped",
            "networkReachable":networkReachable,
            "files_count":0,
            "files_max":0,
            "files_progress":0,
            "file_progress":null,
            "download_speed":0,
            "language":language,
            "day":dayLoading
         });
      }
      
      public function fileProgressed(fileToLoad:Object) : void
      {
         var filesCount:Number = filesToLoadStartcount - filesToLoad.length;
         filesProgress = Math.round(filesCount / filesToLoadStartcount * 100);
         this.dispatchEventWith("bgload_progress",false,{
            "kind":"file_progress",
            "networkReachable":networkReachable,
            "files_count":filesCount,
            "files_max":filesToLoadStartcount,
            "files_progress":filesProgress,
            "file_progress":null,
            "download_speed":0,
            "fileToLoad":fileToLoad,
            "language":language,
            "day":dayLoading
         });
      }
      
      public function fileFinishedLoading(fileToLoad:Object, success:Boolean = true) : void
      {
         if(fileToLoad != null && fileToLoad.callback != null)
         {
            fileToLoad.callback({
               "object":fileToLoad,
               "success":success
            });
         }
         this.dispatchEventWith("bgload_progress",false,{
            "kind":"file_finished",
            "networkReachable":networkReachable,
            "files_count":filesToLoadStartcount - filesToLoad.length,
            "files_max":filesToLoadStartcount,
            "files_progress":filesProgress,
            "file_progress":null,
            "download_speed":0,
            "fileToLoad":fileToLoad,
            "language":language,
            "day":dayLoading
         });
         removeLoadingFile(fileToLoad);
         loadNextFile();
      }
      
      private function removeFromQueue(file:Object) : void
      {
         var i:int = 0;
         for(i = 0; i < filesToLoad.length; )
         {
            if(filesToLoad[i].id == file.id && filesToLoad[i].type == file.type)
            {
               filesToLoad.splice(i,1);
               break;
            }
            i++;
         }
      }
      
      private function removeLoadingFile(fileToLoad:Object) : void
      {
         var i:int = 0;
         var bgloadFile:BackgroundloaderFile = null;
         for(i = 0; i < filesLoading.length; )
         {
            bgloadFile = BackgroundloaderFile(filesLoading[i]);
            if(bgloadFile != null)
            {
               if(BackgroundloaderFile(filesLoading[i]).fileToLoad.hash == fileToLoad.hash)
               {
                  filesLoading.splice(i,1);
                  break;
               }
            }
            i++;
         }
      }
      
      private function loadNextFile() : void
      {
         var nextFile:Object = null;
         if(_app.gameStopped)
         {
            return;
         }
         if(!networkReachable)
         {
            return;
         }
         if(filesToLoad.length == 0 && filesLoading.length == 0)
         {
            this.loadingFinished();
         }
         else
         {
            if(2 <= filesLoading.length)
            {
               return;
            }
            nextFile = filesToLoad.pop();
            if(nextFile == null)
            {
               return;
            }
            filesLoading.push(new BackgroundloaderFile(nextFile));
         }
         this.dispatchEventWith("bgload_progress",false,{
            "kind":"next_file",
            "networkReachable":networkReachable,
            "files_count":filesToLoadStartcount - filesToLoad.length,
            "files_max":filesToLoadStartcount,
            "files_progress":filesProgress,
            "file_progress":null,
            "download_speed":0,
            "language":language,
            "day":dayLoading
         });
      }
      
      private function onNetworkChanged(evt:Event = null) : void
      {
         networkReachable = _app.networkUtil.isReachable();
         if(_app.config.os == "win")
         {
            return;
         }
         this.dispatchEventWith("bgload_progress",false,{
            "kind":"network_changed",
            "networkReachable":networkReachable,
            "files_count":filesToLoadStartcount - filesToLoad.length,
            "files_max":filesToLoadStartcount,
            "files_progress":filesProgress,
            "file_progress":null,
            "download_speed":0,
            "language":language,
            "day":dayLoading
         });
         if(networkReachable)
         {
            if(networkReachable)
            {
               if(filesToLoad.length > 0)
               {
                  loadNextFile();
               }
               else
               {
                  startLoadingInBackground();
               }
            }
         }
      }
      
      public function sendError(kind:String, fileToLoad:Object = null) : void
      {
         var path:String = null;
         var con:Network = null;
         if(fileToLoad != null)
         {
            fileToLoad.status = "error";
            fileToLoad.loadtries += 1;
            if(fileToLoad.type != null && fileToLoad.type == "reflink")
            {
               _app.reflinksModel.save(fileToLoad);
            }
            else if(fileToLoad.type != null && fileToLoad.type == "gallery")
            {
               if(fileToLoad.is_preview)
               {
                  _app.galleriesModel.save({
                     "id":fileToLoad.id,
                     "status_preview":fileToLoad.status,
                     "loadtries_preview":fileToLoad.loadtries
                  });
               }
               else
               {
                  _app.galleriesModel.save({
                     "id":fileToLoad.id,
                     "status":fileToLoad.status,
                     "loadtries":fileToLoad.loadtries
                  });
               }
            }
            else
            {
               _app.backgroundloadsModel.save(fileToLoad);
            }
            if(fileToLoad != null && fileToLoad.callback != null)
            {
               fileToLoad.callback({
                  "object":fileToLoad,
                  "success":false
               });
            }
            removeLoadingFile(fileToLoad);
            if(fileToLoad.loadtries < 5)
            {
               filesToLoad.push(fileToLoad);
            }
            if(fileToLoad.filepath != null && fileToLoad.filepath != "")
            {
               path = "assets" + fileToLoad.filepath + "/" + fileToLoad.lang + "/" + fileToLoad.filename;
            }
            else
            {
               path = "assets/" + fileToLoad.filetype + "/" + fileToLoad.lang + "/" + fileToLoad.filename;
            }
            con = Network.getInstance();
            con.sendRequest("bgloaderErrors/saveError",{
               "kind":kind,
               "filename":path
            },null,false,false);
         }
      }
      
      private function loadingFinished() : void
      {
         var timeout:int;
         this.dispatchEventWith("bgload_progress",false,{"kind":"finished"});
         timeout = 5000;
         this.startTimeout = setTimeout(function():void
         {
            startLoadingInBackground();
         },timeout);
      }
      
      public function startLoadingInBackground() : void
      {
         var i:int = 0;
         if(int(_app.settingsModel.getSetting("backgroundload")) != 1)
         {
            return;
         }
         if(_app.galleriesModel == null)
         {
            return;
         }
         var reflinkFiles:Array = _app.backgroundloadsModel.getUnfinishedReflinkFiles();
         if(reflinkFiles != null && reflinkFiles.length > 0)
         {
            startLoadingReflinks();
            return;
         }
         var day:int = int(_app.settingsModel.getSetting("current_day"));
         var day_finished:Boolean = _app.backgroundloadsModel.hasDayFinishedLoading(day);
         if(!day_finished)
         {
            startLoading(day);
            return;
         }
         var group_ids:Array = _app.galleriesModel.getGalleryGroupIds();
         var group_finished:Boolean = true;
         for(i = 0; i < group_ids.length; )
         {
            group_finished = _app.backgroundloadsModel.hasGalleryFinishedLoading(group_ids[i]);
            if(!group_finished)
            {
               startLoadingGallery(group_ids[i]);
               break;
            }
            i++;
         }
      }
   }
}

