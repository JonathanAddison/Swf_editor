package utils.connection.local
{
   import flash.data.SQLStatement;
   import flash.events.SQLErrorEvent;
   import flash.events.SQLEvent;
   import utils.connection.external.Network;
   
   public class DBTransactionStatement
   {
      
      private var _app:App;
      
      public var stmt:SQLStatement;
      
      private var _query:String;
      
      private var _callback:Function;
      
      private var _log:Boolean;
      
      public function DBTransactionStatement()
      {
         super();
         _app = App.getInstance();
      }
      
      public function exec(query:String, cb:Function = null, log:Boolean = false) : Boolean
      {
         _callback = cb;
         _query = query;
         _log = log;
         stmt = new SQLStatement();
         stmt.addEventListener("result",execResultHandler);
         stmt.addEventListener("error",execErrorHandler);
         stmt.sqlConnection = _app.db.con;
         stmt.text = query;
         stmt.execute();
         return true;
      }
      
      private function execResultHandler(event:SQLEvent) : void
      {
         stmt.removeEventListener("result",execResultHandler);
         stmt.removeEventListener("error",execErrorHandler);
         if(this._log)
         {
            _app.db.log(_query);
         }
         if(_callback != null)
         {
            _callback(true);
            _callback = null;
         }
      }
      
      private function execErrorHandler(event:SQLErrorEvent) : void
      {
         stmt.removeEventListener("result",execResultHandler);
         stmt.removeEventListener("error",execErrorHandler);
         if(this._log)
         {
            _app.db.log("SQL Error: " + event.error.message + "(" + _query + ")",this._log);
         }
         sendError();
         if(_callback != null)
         {
            _callback(false);
            _callback = null;
         }
      }
      
      private function sendError() : void
      {
         var con:Network = Network.getInstance();
         var dataToSend:Object = {"payload":_query};
         con.sendRequest("appsqlErrors/saveError",dataToSend,null,false,false);
      }
   }
}

