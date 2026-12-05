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
      
      public function init(data:Array) : void
      {
         dispatchEventWith("modelWasInitiated");
      }
      
      public function insertEntry(logEntry:String) : void
      {
         var date:Date = new Date();
         var df:DateTimeFormatter = new DateTimeFormatter("en_US");
         df.setDateTimePattern("yyyy-MM-dd HH:mm:ss");
         var result:String = df.format(date);
         this.sort++;
         app.db.exec("INSERT INTO logs (log_entry, created, sort) VALUES (\'" + Base64.encode(logEntry) + "\', \'" + result + "\', " + this.sort + ")",null,false);
      }
      
      public function sendLogs() : void
      {
         app.startLoading();
         app.db.query("SELECT * FROM logs ORDER BY created ASC, sort ASC, id ASC",function(data:Array):Array
         {
            var i:int;
            var logs:String = "";
            for(i = 0; i < data.length; )
            {
               logs += "[" + data[i].created + "] " + Base64.decode(data[i].log_entry) + "<br>";
               i = i + 1;
            }
            logs += "<br><br><hr><br><br>";
            app.db.query("SELECT * FROM nodes ORDER BY chapter_id ASC, sort DESC, date_start DESC",function(data:Array):Array
            {
               var j:int = 0;
               for(j = 0; j < data.length; )
               {
                  logs += "[" + data[j].id + "][" + data[j].chapter_id + "][" + data[j].type + "][" + data[j].date_start + "][" + data[j].sort + "] " + data[j].status + "<br>";
                  j++;
               }
               con.sendRequest("logs/receiveLogs",{"logs":logs},sendLogsFinished,false,false);
               return undefined;
            });
            return undefined;
         });
      }
      
      private function sendLogsFinished(data:Object) : void
      {
         if(data != null && data["con_error"] != null)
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

