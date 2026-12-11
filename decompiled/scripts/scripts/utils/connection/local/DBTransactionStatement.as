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
      
      public function exec(param1:String, param2:Function = null, param3:Boolean = false) : Boolean
      {
         _callback = param2;
         _query = param1;
         _log = param3;
         stmt = new SQLStatement();
         stmt.addEventListener("result",execResultHandler);
         stmt.addEventListener("error",execErrorHandler);
         stmt.sqlConnection = _app.db.con;
         stmt.text = param1;
         stmt.execute();
         return true;
      }
      
      private function execResultHandler(param1:SQLEvent) : void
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
      
      private function execErrorHandler(param1:SQLErrorEvent) : void
      {
         stmt.removeEventListener("result",execResultHandler);
         stmt.removeEventListener("error",execErrorHandler);
         if(this._log)
         {
            _app.db.log("SQL Error: " + param1.error.message + "(" + _query + ")",this._log);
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
         var _loc2_:Network = Network.getInstance();
         var _loc1_:Object = {"payload":_query};
         _loc2_.sendRequest("appsqlErrors/saveError",_loc1_,null,false,false);
      }
   }
}

