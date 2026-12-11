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
      
      public function query(param1:String, param2:Function = null, param3:Boolean = true) : Boolean
      {
         this.isReady = false;
         _callback = param2;
         _query = param1;
         _log = param3;
         _stmt = new SQLStatement();
         _stmt.addEventListener("result",queryResultHandler);
         _stmt.addEventListener("error",queryErrorHandler);
         _stmt.sqlConnection = _app.db.con;
         _stmt.text = param1;
         _stmt.execute();
         return true;
      }
      
      public function exec(param1:String, param2:Function = null, param3:Boolean = true) : Boolean
      {
         this.isReady = false;
         _callback = param2;
         _query = param1;
         _log = param3;
         _stmt = new SQLStatement();
         _stmt.addEventListener("result",execResultHandler);
         _stmt.addEventListener("error",execErrorHandler);
         _stmt.sqlConnection = _app.db.con;
         _stmt.text = param1;
         _stmt.execute();
         return true;
      }
      
      private function queryResultHandler(param1:SQLEvent) : void
      {
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:Object = null;
         _stmt.removeEventListener("result",queryResultHandler);
         _stmt.removeEventListener("error",queryErrorHandler);
         var _loc2_:SQLResult = _stmt.getResult();
         var _loc3_:Array = [];
         if(_loc2_.data != null && _loc2_.data.length > 0)
         {
            _loc4_ = int(_loc2_.data.length);
            _loc5_ = 0;
            while(_loc5_ < _loc4_)
            {
               _loc6_ = _loc2_.data[_loc5_];
               _loc3_[_loc5_] = _loc6_;
               _loc5_++;
            }
         }
         if(this._log)
         {
            _app.db.log(_query);
         }
         if(_callback != null)
         {
            _callback(_loc3_);
            _callback = null;
         }
         this.isReady = true;
         _app.db.execNextStmt();
      }
      
      private function queryErrorHandler(param1:SQLErrorEvent) : void
      {
         _stmt.removeEventListener("result",queryResultHandler);
         _stmt.removeEventListener("error",queryErrorHandler);
         if(this._log)
         {
            _app.db.log("SQL Error: " + param1.error.message + "(" + _query + ")",this._log);
         }
         if(_callback != null)
         {
            _callback(null);
            _callback = null;
         }
         this.isReady = true;
         _app.db.execNextStmt();
      }
      
      private function execResultHandler(param1:SQLEvent) : void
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
      
      private function execErrorHandler(param1:SQLErrorEvent) : void
      {
         _stmt.removeEventListener("result",execResultHandler);
         _stmt.removeEventListener("error",execErrorHandler);
         if(this._log)
         {
            _app.db.log("SQL Error: " + param1.error.message + "(" + _query + ")",this._log);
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
      
      public function set isReady(param1:Boolean) : void
      {
         this._isReady = param1;
      }
      
      private function sendError() : void
      {
         var _loc2_:Network = Network.getInstance();
         var _loc1_:Object = {"payload":_query};
         _loc2_.sendRequest("appsqlErrors/saveError",_loc1_,null,false,false);
      }
   }
}

