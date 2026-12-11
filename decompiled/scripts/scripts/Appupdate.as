package
{
   import flash.events.Event;
   import flash.filesystem.File;
   import flash.filesystem.FileStream;
   import flash.net.URLLoader;
   import flash.net.URLRequest;
   import flash.net.URLStream;
   import flash.utils.ByteArray;
   import flash.utils.getQualifiedClassName;
   import utils.connection.external.Network;
   
   public class Appupdate
   {
      
      public static const SEND_ERROR:String = "appupdateErrors/saveError";
      
      public static const SEND_SUCCESS:String = "appupdates/saveSuccess";
      
      private var _app:App;
      
      private var loadedData:Array;
      
      private var myLoader:URLLoader;
      
      private var stmts:Array;
      
      private var currentPosition:uint;
      
      private var stream:URLStream;
      
      private var fileAccess:FileStream;
      
      private var requester:URLRequest;
      
      private var callback:Function;
      
      private var updateData:Object;
      
      private var appupdate:Object;
      
      private var csvToProcess:Array;
      
      private var currentCsv:String;
      
      private var currentCsvObj:Object;
      
      private var currentTableName:String;
      
      private var currentMode:String;
      
      private var includesTexts:Boolean = false;
      
      public function Appupdate()
      {
         super();
         _app = App.getInstance();
      }
      
      public function startUpdate(param1:Object, param2:Function) : void
      {
         _app.log("Appupdate startUpdate " + JSON.stringify(param1));
         _app.startLoading();
         callback = param2;
         updateData = param1;
         stmts = [];
         csvToProcess = [];
         currentCsv = null;
         currentTableName = null;
         includesTexts = false;
         var _loc5_:File = File.applicationStorageDirectory.resolvePath("appupdates/");
         if(!_loc5_.exists)
         {
            _loc5_.createDirectory();
            if(!_loc5_.exists)
            {
               this.sendError("localdir_not_found");
               this.updateFinished();
               return;
            }
         }
         var _loc3_:String = _app.config.url + "/" + param1.path + param1.filename + ".zip";
         var _loc4_:File = File.applicationStorageDirectory.resolvePath("appupdates/" + param1.filename + ".zip");
         if(_loc5_.exists)
         {
            try
            {
            }
            catch(e:Error)
            {
            }
         }
         _app.log("Appupdate remotePath " + _loc3_ + " " + _loc4_.nativePath);
         this.currentPosition = 0;
         this.stream = new URLStream();
         this.fileAccess = new FileStream();
         this.requester = new URLRequest(_loc3_);
         fileAccess.openAsync(_loc4_,"write");
         stream.addEventListener("progress",onStreamProgress);
         stream.addEventListener("complete",onStreamComplete);
         stream.addEventListener("ioError",onStreamIoError);
         stream.addEventListener("securityError",onStreamSecurityError);
         stream.load(requester);
      }
      
      private function onStreamProgress(param1:Event) : void
      {
         var _loc2_:ByteArray = new ByteArray();
         var _loc3_:uint = currentPosition;
         currentPosition += stream.bytesAvailable;
         stream.readBytes(_loc2_,_loc3_);
         fileAccess.writeBytes(_loc2_,_loc3_);
      }
      
      private function onStreamIoError(param1:Event) : void
      {
         _app.log("appupdate download onStreamIoError");
         this.cleanupStream();
         sendError("ioError");
         updateFinished();
      }
      
      private function onStreamSecurityError(param1:Event) : void
      {
         _app.log("appupdate download onStreamSecurityError");
         this.cleanupStream();
         sendError("ioError");
         updateFinished();
      }
      
      private function onStreamComplete(param1:Event) : void
      {
         _app.log("appupdate download complete");
         this.cleanupStream();
         unpackUpdate();
      }
      
      private function cleanupStream() : void
      {
         if(this.stream != null)
         {
            stream.stop();
            stream.close();
            stream.removeEventListener("progress",onStreamProgress);
            stream.removeEventListener("complete",onStreamComplete);
            stream.removeEventListener("ioError",onStreamIoError);
            stream.removeEventListener("securityError",onStreamSecurityError);
         }
         if(this.fileAccess != null)
         {
            fileAccess.close();
         }
         this.stream = null;
         this.fileAccess = null;
         this.requester = null;
         this.currentPosition = 0;
      }
      
      public function unpackUpdate() : void
      {
         _app.log("Appupdate unpackUpdate " + JSON.stringify(updateData));
         _app.zipUtil.unzip("appupdates/" + updateData.filename + ".zip","appupdates/",startProcessing);
      }
      
      public function startProcessing(param1:Boolean = false) : void
      {
         var appupdateFile:File;
         var success:Boolean = param1;
         _app.log("Appupdate startProcessing " + success);
         if(!success)
         {
            this.sendError("unzip_error");
            this.updateFinished();
            return;
         }
         appupdateFile = File.applicationStorageDirectory.resolvePath("appupdates/" + updateData.filename + "/appupdate.json");
         if(!appupdateFile.exists)
         {
            _app.log("Appupdate appupdateFile does not exist");
            this.sendError("index_not_found");
            this.updateFinished();
            return;
         }
         _app.log("appupdateFile exists? " + appupdateFile.exists + " ; " + appupdateFile.nativePath);
         _app.assets.enqueue(appupdateFile);
         _app.assets.loadQueue((function():*
         {
            var onComplete:Function;
            return onComplete = function():void
            {
               appupdate = _app.assets.getObject("appupdate");
               if(appupdate == null)
               {
                  sendError("index_not_loaded");
                  updateFinished();
                  return;
               }
               _app.log("appupdate file " + JSON.stringify(appupdate));
               csvToProcess = appupdate.csv;
               _app.log("csvToProcess " + JSON.stringify(csvToProcess));
               stmts.push("UPDATE settings SET appupdate_id = \'" + updateData.id + "\'");
               switch(appupdate.mode)
               {
                  case "add":
                  case "update":
                  case "remove":
                     break;
                  default:
                     _app.log("unknown appupdate mode " + appupdate.mode);
                     sendError("unknown_mode");
                     updateFinished();
                     return;
               }
               loadNextCsv();
            };
         })());
      }
      
      private function loadNextCsv() : void
      {
         var _loc3_:Array = null;
         var _loc1_:Function = null;
         var _loc2_:File = null;
         var _loc4_:URLRequest = null;
         if(csvToProcess.length > 0)
         {
            if(getQualifiedClassName(csvToProcess[0]) == "String")
            {
               currentCsv = csvToProcess.shift();
               _loc3_ = currentCsv.split(".");
               currentMode = appupdate.mode;
            }
            else
            {
               currentCsvObj = csvToProcess.shift();
               _loc3_ = currentCsvObj["name"].split(".");
               currentMode = currentCsvObj["mode"] ?? appupdate.mode;
            }
            currentTableName = _loc3_[0];
            if(currentTableName == "texts")
            {
               includesTexts = true;
            }
            _app.log("loadNextCsv. CSV: " + currentCsv + "; table: " + currentTableName);
            _loc1_ = null;
            if(currentTableName == "custom")
            {
               _loc1_ = processCSVCustom;
            }
            else
            {
               switch(currentMode)
               {
                  case "add":
                     _loc1_ = processCSV;
                     break;
                  case "update":
                     _loc1_ = processCSVUpdate;
                     break;
                  case "remove":
                     _loc1_ = processCSVRemove;
               }
            }
            _loc2_ = File.applicationStorageDirectory.resolvePath("appupdates/" + updateData.filename + "/" + currentCsv);
            _loc4_ = new URLRequest(_loc2_.url);
            loadedData = [];
            myLoader = new URLLoader();
            myLoader.addEventListener("complete",_loc1_);
            myLoader.addEventListener("ioError",onCsvLoadError);
            myLoader.addEventListener("securityError",onCsvLoadError);
            myLoader.load(_loc4_);
         }
         else
         {
            _app.log("loadNextCsv FINISHED");
            _app.db.transaction(stmts,onTransactionFinished,true,15);
         }
      }
      
      private function onCsvLoadError(param1:Event) : void
      {
         sendError("csv_load_error");
         updateFinished();
      }
      
      private function processCSVCustom(param1:Event = null) : void
      {
         var _loc2_:int = 0;
         _app.log("processCSVCustom");
         loadedData = myLoader.data.split(/\r\n|\n|\r/);
         _loc2_ = 0;
         while(_loc2_ < loadedData.length)
         {
            stmts.push(loadedData[_loc2_]);
            _loc2_++;
         }
         this.loadNextCsv();
      }
      
      private function processCSVUpdate(param1:Event = null) : void
      {
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc5_:String = null;
         _app.log("processCSVUpdate");
         var _loc6_:RegExp = /'/g;
         var _loc3_:* = -1;
         loadedData = myLoader.data.split(/\r\n|\n|\r/);
         _loc7_ = 0;
         while(_loc7_ < loadedData.length)
         {
            loadedData[_loc7_] = loadedData[_loc7_].split(";");
            _loc7_++;
         }
         _loc7_ = 0;
         while(_loc7_ < loadedData[0].length)
         {
            if(loadedData[0][_loc7_] == "id")
            {
               _loc3_ = _loc7_;
               break;
            }
            _loc7_++;
         }
         if(_loc3_ < 0)
         {
            _loc3_ = 0;
         }
         var _loc2_:String = loadedData[0][_loc3_];
         var _loc4_:String = "UPDATE " + currentTableName + " SET ";
         _loc7_ = 1;
         while(_loc7_ < loadedData.length)
         {
            if(loadedData[_loc7_].length >= loadedData[0].length)
            {
               _loc5_ = _loc4_;
               _loc8_ = 0;
               while(_loc8_ < loadedData[_loc7_].length)
               {
                  if(_loc8_ != _loc3_)
                  {
                     _loc5_ += String(loadedData[0][_loc8_]) + " = \'" + String(loadedData[_loc7_][_loc8_]).replace(_loc6_,"\'\'") + "\'";
                     if(loadedData[_loc7_][_loc8_ + 1] != null)
                     {
                        _loc5_ += ",";
                     }
                  }
                  _loc8_++;
               }
               _loc5_ += " WHERE " + _loc2_ + " = \'" + loadedData[_loc7_][_loc3_] + "\'";
               stmts.push(_loc5_);
            }
            _loc7_++;
         }
         this.loadNextCsv();
      }
      
      private function processCSVRemove(param1:Event = null) : void
      {
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc3_:String = null;
         _app.log("processCSVRemove");
         var _loc4_:RegExp = /'/g;
         var _loc5_:String = "WHERE ";
         loadedData = myLoader.data.split(/\r\n|\n|\r/);
         _loc6_ = 0;
         while(_loc6_ < loadedData.length)
         {
            loadedData[_loc6_] = loadedData[_loc6_].split(";");
            _loc6_++;
         }
         _loc6_ = 0;
         while(_loc6_ < loadedData[0].length)
         {
            if(_loc6_ > 0)
            {
               _loc5_ += " AND ";
            }
            _loc5_ += loadedData[0][_loc6_] + " =  \'%" + loadedData[0][_loc6_] + "%\'";
            _loc6_++;
         }
         var _loc2_:String = "DELETE FROM " + currentTableName + " " + _loc5_;
         _loc6_ = 1;
         while(_loc6_ < loadedData.length)
         {
            if(loadedData[_loc6_].length >= loadedData[0].length)
            {
               _loc3_ = _loc2_;
               _loc7_ = 0;
               while(_loc7_ < loadedData[_loc6_].length)
               {
                  _loc3_ = _loc3_.replace("%" + loadedData[0][_loc7_] + "%",loadedData[_loc6_][_loc7_]);
                  _loc7_++;
               }
               stmts.push(_loc3_);
            }
            _loc6_++;
         }
         this.loadNextCsv();
      }
      
      private function processCSV(param1:Event = null) : void
      {
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc3_:String = null;
         _app.log("processCSV");
         var _loc4_:RegExp = /'/g;
         loadedData = myLoader.data.split(/\r\n|\n|\r/);
         _loc5_ = 0;
         while(_loc5_ < loadedData.length)
         {
            loadedData[_loc5_] = loadedData[_loc5_].split(";");
            _loc5_++;
         }
         var _loc2_:String = "INSERT INTO " + currentTableName + " (";
         _loc5_ = 0;
         while(_loc5_ < loadedData[0].length)
         {
            if(loadedData[0][_loc5_ + 1] != null)
            {
               _loc2_ += String(loadedData[0][_loc5_]) + ",";
            }
            else
            {
               _loc2_ += String(loadedData[0][_loc5_]);
            }
            _loc5_++;
         }
         _loc2_ += ") VALUES (";
         _loc5_ = 1;
         while(_loc5_ < loadedData.length)
         {
            if(loadedData[_loc5_].length >= loadedData[0].length)
            {
               _loc3_ = _loc2_;
               _loc6_ = 0;
               while(_loc6_ < loadedData[_loc5_].length)
               {
                  if(loadedData[_loc5_][_loc6_ + 1] != null)
                  {
                     _loc3_ += "\'" + String(loadedData[_loc5_][_loc6_]).replace(_loc4_,"\'\'") + "\',";
                  }
                  else
                  {
                     _loc3_ += "\'" + String(loadedData[_loc5_][_loc6_]).replace(_loc4_,"\'\'") + "\'";
                  }
                  _loc6_++;
               }
               _loc3_ += ")";
               stmts.push(_loc3_);
            }
            _loc5_++;
         }
         this.loadNextCsv();
      }
      
      private function onTransactionFinished(param1:Boolean = false) : void
      {
         var username:String;
         var success:Boolean = param1;
         if(!success)
         {
            this.sendError("transaction_error");
         }
         if(includesTexts)
         {
            username = String(_app.settingsModel.getSetting("username"));
            if(username != null && username != "")
            {
               _app.langModel.setUsername("%username%",username,function():void
               {
                  updateFinished(success);
               });
            }
            else
            {
               updateFinished(success);
            }
         }
         else
         {
            updateFinished(success);
         }
      }
      
      private function updateFinished(param1:Boolean = false) : void
      {
         _app.log("updateFinished " + param1);
         var _loc3_:File = File.applicationStorageDirectory.resolvePath("appupdates/" + updateData.filename + ".zip");
         var _loc2_:File = File.applicationStorageDirectory.resolvePath("appupdates/" + updateData.filename + "/");
         try
         {
            if(_loc3_.exists)
            {
               try
               {
                  _loc3_.deleteFileAsync();
               }
               catch(e:Error)
               {
               }
            }
            if(_loc2_.exists)
            {
               _loc2_.deleteDirectoryAsync(true);
            }
         }
         catch(e:Error)
         {
         }
         if(!param1)
         {
            if(appupdate != null && appupdate.mode == "replace")
            {
               _app.settingsModel.setSetting("appupdate_id",0);
               _app.settingsModel.setSetting("abtest_id",0);
            }
         }
         if(this.callback != null)
         {
            this.callback(param1);
            this.callback = null;
         }
      }
      
      private function sendError(param1:String, param2:Object = null) : void
      {
         var _loc3_:Network = Network.getInstance();
         _loc3_.sendRequest("appupdateErrors/saveError",{
            "kind":param1,
            "payload":param2,
            "appupdate_id":updateData.id
         },null,false,false);
      }
      
      private function sendSuccess() : void
      {
         var _loc1_:Network = Network.getInstance();
         _loc1_.sendRequest("appupdates/saveSuccess",{"appupdate_id":updateData.id},null,false,false);
      }
   }
}

