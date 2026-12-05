package utils.connection.local
{
   import flash.data.SQLResult;
   import flash.data.SQLStatement;
   import flash.events.SQLErrorEvent;
   import flash.events.SQLEvent;
   import utils.connection.external.Network;
   
   public class DBStatement
   {
      
      private var _app:App;
      
      private var _stmt:SQLStatement;
      
      private var _query:String;
      
      private var _callback:Function;
      
      private var lastInsertId:int;
      
      private var _log:Boolean;
      
      private var _isReady:Boolean = false;
      
      public function DBStatement()
      {
         super();
         _app = App.getInstance();
         this.isReady = true;
      }
      
      public function query(query:String, cb:Function = null, log:Boolean = true) : Boolean
      {
         this.isReady = false;
         _callback = cb;
         _query = query;
         _log = log;
         _stmt = new SQLStatement();
         _stmt.addEventListener("result",queryResultHandler);
         _stmt.addEventListener("error",queryErrorHandler);
         _stmt.sqlConnection = _app.db.con;
         _stmt.text = query;
         _stmt.execute();
         return true;
      }
      
      public function exec(query:String, cb:Function = null, log:Boolean = true) : Boolean
      {
         this.isReady = false;
         _callback = cb;
         _query = query;
         _log = log;
         _stmt = new SQLStatement();
         _stmt.addEventListener("result",execResultHandler);
         _stmt.addEventListener("error",execErrorHandler);
         _stmt.sqlConnection = _app.db.con;
         _stmt.text = query;
         _stmt.execute();
         return true;
      }
      
      private function queryResultHandler(event:SQLEvent) : void
      {
         var numResults:int = 0;
         var i:int = 0;
         var row:Object = null;
         _stmt.removeEventListener("result",queryResultHandler);
         _stmt.removeEventListener("error",queryErrorHandler);
         var result:SQLResult = _stmt.getResult();
         var data:Array = [];
         if(result.data != null && result.data.length > 0)
         {
            numResults = int(result.data.length);
            for(i = 0; i < numResults; )
            {
               row = result.data[i];
               data[i] = row;
               i++;
            }
         }
         if(this._log)
         {
            _app.db.log(_query);
         }
         if(_callback != null)
         {
            _callback(data);
            _callback = null;
         }
         this.isReady = true;
         _app.db.execNextStmt();
      }
      
      private function queryErrorHandler(event:SQLErrorEvent) : void
      {
         _stmt.removeEventListener("result",queryResultHandler);
         _stmt.removeEventListener("error",queryErrorHandler);
         if(this._log)
         {
            _app.db.log("SQL Error: " + event.error.message + "(" + _query + ")",this._log);
         }
         if(_callback != null)
         {
            _callback(null);
            _callback = null;
         }
         this.isReady = true;
         _app.db.execNextStmt();
      }
      
      private function execResultHandler(event:SQLEvent) : void
      {
         _stmt.removeEventListener("result",execResultHandler);
         _stmt.removeEventListener("error",execErrorHandler);
         lastInsertId = _stmt.getResult().lastInsertRowID;
         if(this._log)
         {
            _app.db.log(_query);
         }
         if(_callback != null)
         {
            _callback(lastInsertId);
            _callback = null;
         }
         this.isReady = true;
         _app.db.execNextStmt();
      }
      
      private function execErrorHandler(event:SQLErrorEvent) : void
      {
         _stmt.removeEventListener("result",execResultHandler);
         _stmt.removeEventListener("error",execErrorHandler);
         if(this._log)
         {
            _app.db.log("SQL Error: " + event.error.message + "(" + _query + ")",this._log);
         }
         if(!_app.db.con.inTransaction)
         {
         }
         sendError();
         if(_callback != null)
         {
            _callback();
            _callback = null;
         }
         this.isReady = true;
         _app.db.execNextStmt();
      }
      
      public function get isReady() : Boolean
      {
         return this._isReady;
      }
      
      public function set isReady(value:Boolean) : void
      {
         this._isReady = value;
      }
      
      private function sendError() : void
      {
         var con:Network = Network.getInstance();
         var dataToSend:Object = {"payload":_query};
         con.sendRequest("appsqlErrors/saveError",dataToSend,null,false,false);
      }
   }
}

