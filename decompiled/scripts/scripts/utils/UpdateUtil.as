package utils
{
   import flash.events.Event;
   import flash.events.IOErrorEvent;
   import flash.filesystem.File;
   import flash.filesystem.FileStream;
   import flash.net.URLLoader;
   import flash.net.URLRequest;
   import flash.utils.ByteArray;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   
   public class UpdateUtil
   {
      
      public static const UPDATE_INTERVALL:Number = 600000;
      
      private var update_url:String;
      
      private var app:App;
      
      private var initial_version:int;
      
      private var current_version:int;
      
      private var updates:Array;
      
      private var files:Array;
      
      private var queries:Array;
      
      private var current_loader:URLLoader;
      
      private var current_update:Object;
      
      private var update:Object;
      
      private var current_file:Object;
      
      private var file_queue:Array;
      
      private var timeout:uint;
      
      private var restart_required:Boolean = false;
      
      private var trigger_Nextnode:Boolean = false;
      
      private var currentDateString:String = null;
      
      public function UpdateUtil()
      {
         super();
         init();
      }
      
      private function init() : void
      {
         this.app = App.getInstance();
         app.log("UpdateUtil init()",true);
         this.update_url = app.config.url + "/updates/" + "prod";
         this.initial_version = Number(app.settingsModel.getSetting("version"));
         this.current_version = this.initial_version;
         this.file_queue = [];
         app.log("current version " + this.current_version,true);
      }
      
      private function updateTimeout() : void
      {
         clearTimeout(timeout);
         timeout = setTimeout(fetchUpdateFile,600000);
      }
      
      public function fetchUpdateFile() : void
      {
         clearTimeout(timeout);
         this.fetchFile(this.update_url + "/app_update.json",onCheckUpdate);
      }
      
      private function onCheckUpdate(param1:Event) : void
      {
         try
         {
            this.updates = JSON.parse(this.current_loader.data.readUTFBytes(this.current_loader.data.length)) as Array;
         }
         catch(e:Error)
         {
            this.updateTimeout();
            app.log("Could not parse update file JSON: " + e.message,true);
            return;
         }
         this.loadPatch();
      }
      
      private function patchFinished() : void
      {
         app.log("patchFinished",true);
         if(this.restart_required)
         {
            app.reload();
            return;
         }
         if(app.langModel != null)
         {
            app.langModel.reloadEntries();
         }
      }
      
      private function nodesSynced() : void
      {
         var file:String;
         app.log("nodesSynced");
         for each(file in this.file_queue)
         {
            app.assets.enqueue(File.applicationStorageDirectory.resolvePath(file));
         }
         if(this.file_queue && this.file_queue.length > 0)
         {
            for each(file in this.file_queue)
            {
               app.assets.enqueue(File.applicationStorageDirectory.resolvePath(file));
            }
            app.assets.loadQueue((function():*
            {
               var onProgress:Function;
               return onProgress = function(param1:Number):void
               {
                  if(param1 == 1)
                  {
                     triggerNextnode();
                  }
               };
            })());
         }
         else
         {
            triggerNextnode();
         }
         this.updateTimeout();
      }
      
      private function triggerNextnode() : void
      {
      }
      
      private function loadPatch() : void
      {
         app.log("loadPatch " + this.updates.length,true);
         if(this.updates.length == 0)
         {
            app.log("Update finished",true);
            if(this.initial_version < this.current_version)
            {
               this.patchFinished();
            }
            else
            {
               this.updateTimeout();
            }
            return;
         }
         app.log("Starting update",true);
         this.current_update = this.updates.shift();
         if(Number(this.current_update.app_version) <= this.current_version)
         {
            app.log("Skipping update #" + this.current_update.app_version,true);
            this.loadPatch();
            return;
         }
         if(!this.restart_required && this.current_update.restart_required)
         {
            this.restart_required = true;
         }
         this.fetchFile(this.update_url + "/" + this.current_update.update_path + "/" + this.current_update.update_config,startPatch);
      }
      
      private function startPatch(param1:Event) : void
      {
         try
         {
            this.update = JSON.parse(this.current_loader.data.readUTFBytes(this.current_loader.data.length));
         }
         catch(e:Error)
         {
            app.log("Could not parse patch file JSON: " + e.message,true);
            this.loadPatch();
            return;
         }
         if(this.currentDateString == null)
         {
            this.currentDateString = this.update.datetime;
         }
         files = this.update.files;
         queries = this.update.database;
         this.loadFile();
      }
      
      private function loadFile(param1:Event = null) : void
      {
         app.log("Loading " + this.files.length + " files",true);
         if(this.files.length == 0)
         {
            app.log("No more files to load",true);
            this.patchDatabase();
            return;
         }
         this.current_file = this.files.pop();
         var _loc2_:File = File.applicationStorageDirectory.resolvePath("assets/" + this.current_file.target);
         if(_loc2_.exists)
         {
            app.log("Skipping File " + this.current_file.target,true);
            this.loadFile();
            return;
         }
         this.fetchFile(this.update_url + "/" + this.current_update.update_path + "/" + this.current_file.path,onFileLoaded);
      }
      
      private function onFileLoaded(param1:Event) : void
      {
         var _loc2_:ByteArray = param1.target.data;
         var _loc3_:File = File.applicationStorageDirectory.resolvePath("assets/" + this.current_file.target);
         var _loc4_:FileStream = new FileStream();
         _loc4_.openAsync(_loc3_,"write");
         _loc4_.addEventListener("close",loadFile);
         _loc4_.writeBytes(_loc2_);
         _loc4_.close();
         this.file_queue.push("assets/" + this.current_file.target);
      }
      
      private function patchDatabase() : void
      {
         app.log("patchDatabase",true);
         var _loc1_:Array = [];
         var _loc2_:int = 0;
         while(_loc2_ < this.queries.length)
         {
            _loc1_.push(this.queries[_loc2_]);
            _loc2_++;
         }
         app.log(_loc1_.length + " queries prepared",true);
         if(_loc1_.length > 0)
         {
            app.db.transaction(_loc1_,onDatabasePatched);
         }
         else
         {
            this.onDatabasePatched();
         }
      }
      
      private function onDatabasePatched(param1:Boolean = true) : void
      {
         var _loc3_:Object = null;
         var _loc2_:Object = null;
         app.log("onDatabasePatched",true);
         this.current_version = this.update.app_version;
         app.settingsModel.setSetting("version",this.current_version);
         app.log("new version " + JSON.stringify(this.update),true);
         app.log("new version " + this.update.app_version,true);
         app.log("new content " + this.update.new_content,true);
         if(this.update.new_content == true)
         {
            _loc3_ = this;
            app.log("get last node " + this.update.last_id,true);
            _loc2_ = false;
            if(!_loc2_)
            {
               return this.loadPatch();
            }
            _loc2_.nodePayload.children.push(this.update.connected_id);
         }
      }
      
      private function fetchFile(param1:String, param2:Function) : void
      {
         app.log("fetchFile " + param1,true);
         var _loc3_:URLRequest = new URLRequest(param1);
         this.current_loader = new URLLoader();
         this.current_loader.dataFormat = "binary";
         this.current_loader.addEventListener("complete",param2);
         this.current_loader.addEventListener("ioError",fetchFileError);
         this.current_loader.load(_loc3_);
      }
      
      private function fetchFileError(param1:IOErrorEvent) : void
      {
         app.log("fetchFileError");
         this.updateTimeout();
      }
   }
}

