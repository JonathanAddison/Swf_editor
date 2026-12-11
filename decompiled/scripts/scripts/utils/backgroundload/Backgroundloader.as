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
         var _loc1_:File = File.applicationStorageDirectory.resolvePath("assets/");
         if(!_loc1_.exists)
         {
            _loc1_.createDirectory();
            if(!_loc1_.exists)
            {
               this.sendError("localdir_not_found");
               this.loadingFinished();
               return false;
            }
         }
         return true;
      }
      
      public function addFilesToLoad(param1:Array, param2:Boolean = false) : void
      {
         var _loc3_:int = 0;
         if(!this.prepareStartLoading())
         {
            return;
         }
         _loc3_ = 0;
         while(_loc3_ < param1.length)
         {
            removeFromQueue(param1[_loc3_]);
            param1[_loc3_].hash = GUID.create();
            _loc3_++;
         }
         if(param2)
         {
            filesToLoad = param1.concat(filesToLoad);
         }
         else
         {
            filesToLoad = filesToLoad.concat(param1);
         }
         if(this.filesToLoadStartcount <= 0)
         {
            this.filesToLoadStartcount = this.filesToLoad.length;
         }
         else
         {
            this.filesToLoadStartcount += param1.length;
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
      
      public function startLoadingGallery(param1:int, param2:Boolean = false, param3:Function = null) : int
      {
         var _loc5_:int = 0;
         var _loc4_:Array = _app.backgroundloadsModel.getUnfinishedGalleryFiles(param1);
         if(param3 != null)
         {
            if(_loc4_ != null && _loc4_.length > 0)
            {
               _loc5_ = 0;
               while(_loc5_ < _loc4_.length)
               {
                  _loc4_[_loc5_].callback = param3;
                  _loc5_++;
               }
            }
         }
         addFilesToLoad(_loc4_,param2);
         return _loc4_.length;
      }
      
      public function startLoadingReflinks(param1:Boolean = false, param2:Function = null) : int
      {
         var _loc4_:int = 0;
         var _loc3_:Array = _app.backgroundloadsModel.getUnfinishedReflinkFiles();
         if(param2 != null)
         {
            if(_loc3_ != null && _loc3_.length > 0)
            {
               _loc4_ = 0;
               while(_loc4_ < _loc3_.length)
               {
                  _loc3_[_loc4_].callback = param2;
                  _loc4_++;
               }
            }
         }
         addFilesToLoad(_loc3_,param1);
         return _loc3_.length;
      }
      
      public function startLoading(param1:int = -1, param2:Boolean = false) : void
      {
         param1 = param1 > -1 ? param1 : int(_app.settingsModel.getSetting("current_day"));
         param1 = Math.min(9,Math.max(1,param1));
         dayLoading = param1;
         var _loc3_:Boolean = _app.backgroundloadsModel.hasDayFinishedLoading(param1);
         if(_loc3_)
         {
            if(param1 < 9)
            {
               startLoading(param1 + 1,param2);
            }
            return;
         }
         addFilesToLoad(_app.backgroundloadsModel.getUnfinishedFilesUntilDay(param1),param2);
      }
      
      public function stopLoading() : void
      {
         var _loc1_:int = 0;
         _loc1_ = 0;
         while(_loc1_ < filesLoading.length)
         {
            BackgroundloaderFile(filesLoading[_loc1_]).stopLoading();
            _loc1_++;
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
      
      public function fileProgressed(param1:Object) : void
      {
         var _loc2_:Number = filesToLoadStartcount - filesToLoad.length;
         filesProgress = Math.round(_loc2_ / filesToLoadStartcount * 100);
         this.dispatchEventWith("bgload_progress",false,{
            "kind":"file_progress",
            "networkReachable":networkReachable,
            "files_count":_loc2_,
            "files_max":filesToLoadStartcount,
            "files_progress":filesProgress,
            "file_progress":null,
            "download_speed":0,
            "fileToLoad":param1,
            "language":language,
            "day":dayLoading
         });
      }
      
      public function fileFinishedLoading(param1:Object, param2:Boolean = true) : void
      {
         if(param1 != null && param1.callback != null)
         {
            param1.callback({
               "object":param1,
               "success":param2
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
            "fileToLoad":param1,
            "language":language,
            "day":dayLoading
         });
         removeLoadingFile(param1);
         loadNextFile();
      }
      
      private function removeFromQueue(param1:Object) : void
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < filesToLoad.length)
         {
            if(filesToLoad[_loc2_].id == param1.id && filesToLoad[_loc2_].type == param1.type)
            {
               filesToLoad.splice(_loc2_,1);
               break;
            }
            _loc2_++;
         }
      }
      
      private function removeLoadingFile(param1:Object) : void
      {
         var _loc3_:int = 0;
         var _loc2_:BackgroundloaderFile = null;
         _loc3_ = 0;
         while(_loc3_ < filesLoading.length)
         {
            _loc2_ = BackgroundloaderFile(filesLoading[_loc3_]);
            if(_loc2_ != null)
            {
               if(BackgroundloaderFile(filesLoading[_loc3_]).fileToLoad.hash == param1.hash)
               {
                  filesLoading.splice(_loc3_,1);
                  break;
               }
            }
            _loc3_++;
         }
      }
      
      private function loadNextFile() : void
      {
         var _loc1_:Object = null;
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
            _loc1_ = filesToLoad.pop();
            if(_loc1_ == null)
            {
               return;
            }
            filesLoading.push(new BackgroundloaderFile(_loc1_));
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
      
      private function onNetworkChanged(param1:Event = null) : void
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
      
      public function sendError(param1:String, param2:Object = null) : void
      {
         var _loc3_:String = null;
         var _loc4_:Network = null;
         if(param2 != null)
         {
            param2.status = "error";
            param2.loadtries += 1;
            if(param2.type != null && param2.type == "reflink")
            {
               _app.reflinksModel.save(param2);
            }
            else if(param2.type != null && param2.type == "gallery")
            {
               if(param2.is_preview)
               {
                  _app.galleriesModel.save({
                     "id":param2.id,
                     "status_preview":param2.status,
                     "loadtries_preview":param2.loadtries
                  });
               }
               else
               {
                  _app.galleriesModel.save({
                     "id":param2.id,
                     "status":param2.status,
                     "loadtries":param2.loadtries
                  });
               }
            }
            else
            {
               _app.backgroundloadsModel.save(param2);
            }
            if(param2 != null && param2.callback != null)
            {
               param2.callback({
                  "object":param2,
                  "success":false
               });
            }
            removeLoadingFile(param2);
            if(param2.loadtries < 5)
            {
               filesToLoad.push(param2);
            }
            if(param2.filepath != null && param2.filepath != "")
            {
               _loc3_ = "assets" + param2.filepath + "/" + param2.lang + "/" + param2.filename;
            }
            else
            {
               _loc3_ = "assets/" + param2.filetype + "/" + param2.lang + "/" + param2.filename;
            }
            _loc4_ = Network.getInstance();
            _loc4_.sendRequest("bgloaderErrors/saveError",{
               "kind":param1,
               "filename":_loc3_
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
         var _loc5_:int = 0;
         if(int(_app.settingsModel.getSetting("backgroundload")) != 1)
         {
            return;
         }
         if(_app.galleriesModel == null)
         {
            return;
         }
         var _loc4_:Array = _app.backgroundloadsModel.getUnfinishedReflinkFiles();
         if(_loc4_ != null && _loc4_.length > 0)
         {
            startLoadingReflinks();
            return;
         }
         var _loc6_:int = int(_app.settingsModel.getSetting("current_day"));
         var _loc2_:Boolean = _app.backgroundloadsModel.hasDayFinishedLoading(_loc6_);
         if(!_loc2_)
         {
            startLoading(_loc6_);
            return;
         }
         var _loc3_:Array = _app.galleriesModel.getGalleryGroupIds();
         var _loc1_:Boolean = true;
         _loc5_ = 0;
         while(_loc5_ < _loc3_.length)
         {
            _loc1_ = _app.backgroundloadsModel.hasGalleryFinishedLoading(_loc3_[_loc5_]);
            if(!_loc1_)
            {
               startLoadingGallery(_loc3_[_loc5_]);
               break;
            }
            _loc5_++;
         }
      }
   }
}

