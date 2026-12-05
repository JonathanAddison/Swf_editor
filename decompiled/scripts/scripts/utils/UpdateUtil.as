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
      
      private function onCheckUpdate(evt:Event) : void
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
               return onProgress = function(ratio:Number):void
               {
                  if(ratio == 1)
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
      
      private function startPatch(evt:Event) : void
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
      
      private function loadFile(evt:Event = null) : void
      {
         app.log("Loading " + this.files.length + " files",true);
         if(this.files.length == 0)
         {
            app.log("No more files to load",true);
            this.patchDatabase();
            return;
         }
         this.current_file = this.files.pop();
         var fileHandle:File = File.applicationStorageDirectory.resolvePath("assets/" + this.current_file.target);
         if(fileHandle.exists)
         {
            app.log("Skipping File " + this.current_file.target,true);
            this.loadFile();
            return;
         }
         this.fetchFile(this.update_url + "/" + this.current_update.update_path + "/" + this.current_file.path,onFileLoaded);
      }
      
      private function onFileLoaded(evt:Event) : void
      {
         var dataContent:ByteArray = evt.target.data;
         var fileHandle:File = File.applicationStorageDirectory.resolvePath("assets/" + this.current_file.target);
         var fileAccess:FileStream = new FileStream();
         fileAccess.openAsync(fileHandle,"write");
         fileAccess.addEventListener("close",loadFile);
         fileAccess.writeBytes(dataContent);
         fileAccess.close();
         this.file_queue.push("assets/" + this.current_file.target);
      }
      
      private function patchDatabase() : void
      {
         app.log("patchDatabase",true);
         var stmts:Array = [];
         var i:int = 0;
         while(i < this.queries.length)
         {
            stmts.push(this.queries[i]);
            i++;
         }
         app.log(stmts.length + " queries prepared",true);
         if(stmts.length > 0)
         {
            app.db.transaction(stmts,onDatabasePatched);
         }
         else
         {
            this.onDatabasePatched();
         }
      }
      
      private function onDatabasePatched(success:Boolean = true) : void
      {
         var scope:Object = null;
         var last_node:Object = null;
         app.log("onDatabasePatched",true);
         this.current_version = this.update.app_version;
         app.settingsModel.setSetting("version",this.current_version);
         app.log("new version " + JSON.stringify(this.update),true);
         app.log("new version " + this.update.app_version,true);
         app.log("new content " + this.update.new_content,true);
         if(this.update.new_content == true)
         {
            scope = this;
            app.log("get last node " + this.update.last_id,true);
            last_node = false;
            if(!last_node)
            {
               return this.loadPatch();
            }
            last_node.nodePayload.children.push(this.update.connected_id);
         }
      }
      
      private function fetchFile(path:String, cb:Function) : void
      {
         app.log("fetchFile " + path,true);
         var myRequest:URLRequest = new URLRequest(path);
         this.current_loader = new URLLoader();
         this.current_loader.dataFormat = "binary";
         this.current_loader.addEventListener("complete",cb);
         this.current_loader.addEventListener("ioError",fetchFileError);
         this.current_loader.load(myRequest);
      }
      
      private function fetchFileError(evt:IOErrorEvent) : void
      {
         app.log("fetchFileError");
         this.updateTimeout();
      }
   }
}

