package de.sponsorads.thesign.model
{
   import com.hurlant.util.Base64;
   import flash.globalization.DateTimeFormatter;
   
   public final class LogsModel extends MainModel
   {
      
      public static const UPDATE:String = "modelWasUpdated";
      
      public static const INIT:String = "modelWasInitiated";
      
      public static const URL_SENDLOGS:String = "logs/receiveLogs";
      
      private var sort:int = 0;
      
      public function LogsModel()
      {
         super();
         app.db.query("SELECT * FROM settings",init);
      }
      
      public function init(param1:Array) : void
      {
         dispatchEventWith("modelWasInitiated");
      }
      
      public function insertEntry(param1:String) : void
      {
         var _loc2_:Date = new Date();
         var _loc4_:DateTimeFormatter = new DateTimeFormatter("en_US");
         _loc4_.setDateTimePattern("yyyy-MM-dd HH:mm:ss");
         var _loc3_:String = _loc4_.format(_loc2_);
         this.sort++;
         app.db.exec("INSERT INTO logs (log_entry, created, sort) VALUES (\'" + Base64.encode(param1) + "\', \'" + _loc3_ + "\', " + this.sort + ")",null,false);
      }
      
      public function sendLogs() : void
      {
         app.startLoading();
         app.db.query("SELECT * FROM logs ORDER BY created ASC, sort ASC, id ASC",function(param1:Array):Array
         {
            var data:Array = param1;
            var logs:String = "";
            var i:int = 0;
            while(i < data.length)
            {
               logs += "[" + data[i].created + "] " + Base64.decode(data[i].log_entry) + "<br>";
               i = i + 1;
            }
            logs += "<br><br><hr><br><br>";
            app.db.query("SELECT * FROM nodes ORDER BY chapter_id ASC, sort DESC, date_start DESC",function(param1:Array):Array
            {
               var _loc2_:int = 0;
               _loc2_ = 0;
               while(_loc2_ < param1.length)
               {
                  logs += "[" + param1[_loc2_].id + "][" + param1[_loc2_].chapter_id + "][" + param1[_loc2_].type + "][" + param1[_loc2_].date_start + "][" + param1[_loc2_].sort + "] " + param1[_loc2_].status + "<br>";
                  _loc2_++;
               }
               con.sendRequest("logs/receiveLogs",{"logs":logs},sendLogsFinished,false,false);
               return undefined;
            });
            return undefined;
         });
      }
      
      private function sendLogsFinished(param1:Object) : void
      {
         if(param1 != null && param1["con_error"] != null)
         {
            app.showPopup("Fehler beim Sendne der Logs");
         }
         else
         {
            app.showPopup("Logs erfolgreich gesendet");
         }
         app.stopLoading();
      }
   }
}

