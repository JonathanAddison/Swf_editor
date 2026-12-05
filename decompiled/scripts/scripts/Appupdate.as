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
      
      public function startUpdate(data:Object, cb:Function) : void
      {
         _app.log("Appupdate startUpdate " + JSON.stringify(data));
         _app.startLoading();
         callback = cb;
         updateData = data;
         stmts = [];
         csvToProcess = [];
         currentCsv = null;
         currentTableName = null;
         includesTexts = false;
         var localDir:File = File.applicationStorageDirectory.resolvePath("appupdates/");
         if(!localDir.exists)
         {
            localDir.createDirectory();
            if(!localDir.exists)
            {
               this.sendError("localdir_not_found");
               this.updateFinished();
               return;
            }
         }
         var remotePath:String = _app.config.url + "/" + data.path + data.filename + ".zip";
         var localFile:File = File.applicationStorageDirectory.resolvePath("appupdates/" + data.filename + ".zip");
         if(localDir.exists)
         {
            try
            {
            }
            catch(e:Error)
            {
            }
         }
         _app.log("Appupdate remotePath " + remotePath + " " + localFile.nativePath);
         this.currentPosition = 0;
         this.stream = new URLStream();
         this.fileAccess = new FileStream();
         this.requester = new URLRequest(remotePath);
         fileAccess.openAsync(localFile,"write");
         stream.addEventListener("progress",onStreamProgress);
         stream.addEventListener("complete",onStreamComplete);
         stream.addEventListener("ioError",onStreamIoError);
         stream.addEventListener("securityError",onStreamSecurityError);
         stream.load(requester);
      }
      
      private function onStreamProgress(evt:Event) : void
      {
         var bytes:ByteArray = new ByteArray();
         var thisStart:uint = currentPosition;
         currentPosition += stream.bytesAvailable;
         stream.readBytes(bytes,thisStart);
         fileAccess.writeBytes(bytes,thisStart);
      }
      
      private function onStreamIoError(evt:Event) : void
      {
         _app.log("appupdate download onStreamIoError");
         this.cleanupStream();
         sendError("ioError");
         updateFinished();
      }
      
      private function onStreamSecurityError(evt:Event) : void
      {
         _app.log("appupdate download onStreamSecurityError");
         this.cleanupStream();
         sendError("ioError");
         updateFinished();
      }
      
      private function onStreamComplete(evt:Event) : void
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
      
      public function startProcessing(success:Boolean = false) : void
      {
         var appupdateFile:File;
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
         var splitCsvName:Array = null;
         var processCb:Function = null;
         var csvToLoad:File = null;
         var myRequest:URLRequest = null;
         if(csvToProcess.length > 0)
         {
            if(getQualifiedClassName(csvToProcess[0]) == "String")
            {
               currentCsv = csvToProcess.shift();
               splitCsvName = currentCsv.split(".");
               currentMode = appupdate.mode;
            }
            else
            {
               currentCsvObj = csvToProcess.shift();
               splitCsvName = currentCsvObj["name"].split(".");
               currentMode = currentCsvObj["mode"] ?? appupdate.mode;
            }
            currentTableName = splitCsvName[0];
            if(currentTableName == "texts")
            {
               includesTexts = true;
            }
            _app.log("loadNextCsv. CSV: " + currentCsv + "; table: " + currentTableName);
            processCb = null;
            if(currentTableName == "custom")
            {
               processCb = processCSVCustom;
            }
            else
            {
               switch(currentMode)
               {
                  case "add":
                     processCb = processCSV;
                     break;
                  case "update":
                     processCb = processCSVUpdate;
                     break;
                  case "remove":
                     processCb = processCSVRemove;
               }
            }
            csvToLoad = File.applicationStorageDirectory.resolvePath("appupdates/" + updateData.filename + "/" + currentCsv);
            myRequest = new URLRequest(csvToLoad.url);
            loadedData = [];
            myLoader = new URLLoader();
            myLoader.addEventListener("complete",processCb);
            myLoader.addEventListener("ioError",onCsvLoadError);
            myLoader.addEventListener("securityError",onCsvLoadError);
            myLoader.load(myRequest);
         }
         else
         {
            _app.log("loadNextCsv FINISHED");
            _app.db.transaction(stmts,onTransactionFinished,true,15);
         }
      }
      
      private function onCsvLoadError(evt:Event) : void
      {
         sendError("csv_load_error");
         updateFinished();
      }
      
      private function processCSVCustom(evt:Event = null) : void
      {
         var i:int = 0;
         _app.log("processCSVCustom");
         loadedData = myLoader.data.split(/\r\n|\n|\r/);
         for(i = 0; i < loadedData.length; )
         {
            stmts.push(loadedData[i]);
            i++;
         }
         this.loadNextCsv();
      }
      
      private function processCSVUpdate(evt:Event = null) : void
      {
         var i:int = 0;
         var j:int = 0;
         var query:String = null;
         _app.log("processCSVUpdate");
         var pattern:RegExp = /'/g;
         var idPosition:* = -1;
         loadedData = myLoader.data.split(/\r\n|\n|\r/);
         for(i = 0; i < loadedData.length; )
         {
            loadedData[i] = loadedData[i].split(";");
            i++;
         }
         for(i = 0; i < loadedData[0].length; )
         {
            if(loadedData[0][i] == "id")
            {
               idPosition = i;
               break;
            }
            i++;
         }
         if(idPosition < 0)
         {
            idPosition = 0;
         }
         var idField:String = loadedData[0][idPosition];
         var queryDefault:String = "UPDATE " + currentTableName + " SET ";
         for(i = 1; i < loadedData.length; )
         {
            if(loadedData[i].length >= loadedData[0].length)
            {
               query = queryDefault;
               for(j = 0; j < loadedData[i].length; )
               {
                  if(j != idPosition)
                  {
                     query += String(loadedData[0][j]) + " = \'" + String(loadedData[i][j]).replace(pattern,"\'\'") + "\'";
                     if(loadedData[i][j + 1] != null)
                     {
                        query += ",";
                     }
                  }
                  j++;
               }
               query += " WHERE " + idField + " = \'" + loadedData[i][idPosition] + "\'";
               stmts.push(query);
            }
            i++;
         }
         this.loadNextCsv();
      }
      
      private function processCSVRemove(evt:Event = null) : void
      {
         var i:int = 0;
         var j:int = 0;
         var query:String = null;
         _app.log("processCSVRemove");
         var pattern:RegExp = /'/g;
         var whereDefault:String = "WHERE ";
         loadedData = myLoader.data.split(/\r\n|\n|\r/);
         for(i = 0; i < loadedData.length; )
         {
            loadedData[i] = loadedData[i].split(";");
            i++;
         }
         for(i = 0; i < loadedData[0].length; )
         {
            if(i > 0)
            {
               whereDefault += " AND ";
            }
            whereDefault += loadedData[0][i] + " =  \'%" + loadedData[0][i] + "%\'";
            i++;
         }
         var queryDefault:String = "DELETE FROM " + currentTableName + " " + whereDefault;
         for(i = 1; i < loadedData.length; )
         {
            if(loadedData[i].length >= loadedData[0].length)
            {
               query = queryDefault;
               for(j = 0; j < loadedData[i].length; )
               {
                  query = query.replace("%" + loadedData[0][j] + "%",loadedData[i][j]);
                  j++;
               }
               stmts.push(query);
            }
            i++;
         }
         this.loadNextCsv();
      }
      
      private function processCSV(evt:Event = null) : void
      {
         var i:int = 0;
         var j:int = 0;
         var query:String = null;
         _app.log("processCSV");
         var pattern:RegExp = /'/g;
         loadedData = myLoader.data.split(/\r\n|\n|\r/);
         for(i = 0; i < loadedData.length; )
         {
            loadedData[i] = loadedData[i].split(";");
            i++;
         }
         var queryDefault:String = "INSERT INTO " + currentTableName + " (";
         for(i = 0; i < loadedData[0].length; )
         {
            if(loadedData[0][i + 1] != null)
            {
               queryDefault += String(loadedData[0][i]) + ",";
            }
            else
            {
               queryDefault += String(loadedData[0][i]);
            }
            i++;
         }
         queryDefault += ") VALUES (";
         for(i = 1; i < loadedData.length; )
         {
            if(loadedData[i].length >= loadedData[0].length)
            {
               query = queryDefault;
               for(j = 0; j < loadedData[i].length; )
               {
                  if(loadedData[i][j + 1] != null)
                  {
                     query += "\'" + String(loadedData[i][j]).replace(pattern,"\'\'") + "\',";
                  }
                  else
                  {
                     query += "\'" + String(loadedData[i][j]).replace(pattern,"\'\'") + "\'";
                  }
                  j++;
               }
               query += ")";
               stmts.push(query);
            }
            i++;
         }
         this.loadNextCsv();
      }
      
      private function onTransactionFinished(success:Boolean = false) : void
      {
         var username:String;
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
      
      private function updateFinished(success:Boolean = false) : void
      {
         _app.log("updateFinished " + success);
         var zipFile:File = File.applicationStorageDirectory.resolvePath("appupdates/" + updateData.filename + ".zip");
         var updateFolder:File = File.applicationStorageDirectory.resolvePath("appupdates/" + updateData.filename + "/");
         try
         {
            if(zipFile.exists)
            {
               try
               {
                  zipFile.deleteFileAsync();
               }
               catch(e:Error)
               {
               }
            }
            if(updateFolder.exists)
            {
               updateFolder.deleteDirectoryAsync(true);
            }
         }
         catch(e:Error)
         {
         }
         if(!success)
         {
            if(appupdate != null && appupdate.mode == "replace")
            {
               _app.settingsModel.setSetting("appupdate_id",0);
               _app.settingsModel.setSetting("abtest_id",0);
            }
         }
         if(this.callback != null)
         {
            this.callback(success);
            this.callback = null;
         }
      }
      
      private function sendError(kind:String, payload:Object = null) : void
      {
         var con:Network = Network.getInstance();
         con.sendRequest("appupdateErrors/saveError",{
            "kind":kind,
            "payload":payload,
            "appupdate_id":updateData.id
         },null,false,false);
      }
      
      private function sendSuccess() : void
      {
         var con:Network = Network.getInstance();
         con.sendRequest("appupdates/saveSuccess",{"appupdate_id":updateData.id},null,false,false);
      }
   }
}

