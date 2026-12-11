package utils.connection.local
{
   import flash.events.SQLEvent;
   import flash.utils.setTimeout;
   
   public class DBTransaction
   {
      
      public static const DEFAULT_POOL_SIZE:int = 1;
      
      private var _app:App;
      
      private var _stmts:Array;
      
      private var _callback:Function;
      
      private var _pool_size:int = 1;
      
      private var _stmts_pool:Array = [];
      
      private var _stmts_max:int;
      
      private var _stmts_count:int;
      
      private var _showProgress:Boolean = false;
      
      private var _started:Boolean = false;
      
      private var _committed:Boolean = false;
      
      private var hasError:Boolean = false;
      
      private var currentRow:String;
      
      public function DBTransaction(param1:Array, param2:Function = null, param3:Boolean = false, param4:int = 1)
      {
         super();
         _app = App.getInstance();
         _app.db.log("Transaction DBTransaction");
         _pool_size = param4;
         _showProgress = param3;
         _stmts = param1;
         _callback = param2;
         _stmts_max = _stmts.length;
         _stmts_count = 0;
         setTimeout(initTransaction,100);
      }
      
      private function initTransaction() : void
      {
         if(_app.db.con.inTransaction)
         {
            _app.db.log("Transaction open; Return transaction to queue");
            _app.db.transaction(_stmts,_callback,_showProgress,_pool_size);
         }
         else
         {
            _app.db.con.addEventListener("begin",beginTransaction);
            _app.db.con.begin("immediate");
         }
      }
      
      public function beginTransaction(param1:SQLEvent) : void
      {
         if(_started)
         {
            return;
         }
         _started = true;
         _app.db.log("Transaction beginn");
         _app.db.con.removeEventListener("begin",beginTransaction);
         execNextStmt();
      }
      
      public function execNextStmt() : void
      {
         var _loc1_:DBTransactionStatement = null;
         if(_committed || hasError)
         {
            return;
         }
         currentRow = _stmts.shift();
         if(currentRow != null && currentRow != "")
         {
            _loc1_ = new DBTransactionStatement();
            _loc1_.exec(currentRow,onStmtFinished,false);
            _stmts_pool.push(_loc1_);
            _stmts_count = _stmts_count + 1;
            if(_showProgress === true)
            {
               _app.setLoadingProgress("",_stmts_count / _stmts_max);
            }
         }
         if(_stmts.length > 0 && _stmts_pool.length < _pool_size)
         {
            execNextStmt();
         }
      }
      
      private function onStmtFinished(param1:Boolean) : void
      {
         if(param1 == false)
         {
            onTransactionError();
         }
         else
         {
            resultHandler();
         }
      }
      
      private function areStmtsExecuting() : Boolean
      {
         var _loc1_:int = 0;
         _loc1_ = 0;
         while(_loc1_ < _stmts_pool.length)
         {
            if(DBTransactionStatement(_stmts_pool[_loc1_]).stmt != null && DBTransactionStatement(_stmts_pool[_loc1_]).stmt.executing === true)
            {
               return true;
            }
            _stmts_pool.splice(_loc1_,1);
            _loc1_++;
         }
         return false;
      }
      
      public function resultHandler() : void
      {
         if(areStmtsExecuting() || _stmts.length > 0)
         {
            execNextStmt();
         }
         else
         {
            commitTransaction();
         }
      }
      
      private function commitTransaction() : void
      {
         if(_committed || hasError)
         {
            return;
         }
         _committed = true;
         _app.db.con.addEventListener("commit",finishTransaction);
         _app.db.con.commit();
      }
      
      public function finishTransaction(param1:SQLEvent) : void
      {
         _app.db.con.removeEventListener("commit",finishTransaction);
         param1.target.removeEventListener("error",onTransactionError);
         _app.db.log("Transaction successful");
         if(_callback != null)
         {
            _callback(true);
            _callback = null;
         }
         _app.db.transactionIsRunning = false;
         _app.db.execNextStmt();
      }
      
      public function onTransactionError() : void
      {
         _app.db.log("Transaction Error");
         hasError = true;
         _app.db.con.addEventListener("rollback",onRollbackFinished);
         _app.db.con.rollback();
         if(_showProgress)
         {
            _app.showLoadingError();
         }
         try
         {
         }
         catch(evt:TypeError)
         {
         }
      }
      
      public function onRollbackFinished(param1:SQLEvent) : void
      {
         _app.db.con.removeEventListener("rollback",onRollbackFinished);
         _app.db.log("Rollback successful");
         if(_callback != null)
         {
            _callback(false);
            _callback = null;
         }
         _app.db.transactionIsRunning = false;
         _app.db.execNextStmt();
      }
   }
}

