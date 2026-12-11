package de.sponsorads.thesign.model
{
   public final class IapsLifesModel extends MainModel
   {
      
      public static const UPDATE:String = "modelWasUpdated";
      
      public static const INIT:String = "modelWasInitiated";
      
      private var _iaps:Array;
      
      public var iapIcons:Object = {
         "herzen_1":"pay6",
         "herzen_2":"pay7",
         "herzen_3":"pay8"
      };
      
      private var iapsCB:Function;
      
      private var kindNeeded:String;
      
      public function IapsLifesModel()
      {
         super();
         app.db.query("SELECT * FROM iaps_lifes order by sort asc",init);
      }
      
      public function init(param1:Array) : void
      {
         _iaps = param1;
         dispatchEventWith("modelWasInitiated");
      }
      
      public function reloadIaps() : void
      {
         app.db.query("SELECT * FROM iaps_lifes order by sort asc",reloadIapsFinished);
      }
      
      private function reloadIapsFinished(param1:Array) : void
      {
         iaps = param1;
      }
      
      public function onExecFinish(param1:int = 0) : void
      {
         dispatchEventWith("modelWasUpdated");
      }
      
      public function updateIaps(param1:Array) : void
      {
         var _loc3_:int = 0;
         var _loc2_:Array = [];
         _loc2_.push("DELETE FROM iaps_lifes");
         _loc3_ = 0;
         while(_loc3_ < param1.length)
         {
            _loc2_.push("INSERT INTO iaps_lifes (name, identifier, price, icon, sort, quantity, kind) VALUES (\'" + param1[_loc3_]["description"] + "\', \'" + param1[_loc3_]["identifier"] + "\', \'" + param1[_loc3_]["price"] + "\', \'" + param1[_loc3_]["icon"] + "\', " + param1[_loc3_]["sort"] + ", " + param1[_loc3_]["quantity"] + ", \'" + param1[_loc3_]["kind"] + "\')");
            _loc3_++;
         }
         if(_loc2_.length > 0)
         {
            app.db.transaction(_loc2_,updateIapsFinish);
         }
      }
      
      private function updateIapsFinish(param1:Boolean = true) : void
      {
         reloadIaps();
         dispatchEventWith("paymentsWereUpdated");
      }
      
      public function getIaps(param1:Function, param2:String = null) : void
      {
         iapsCB = param1;
         kindNeeded = param2;
         app.db.query("SELECT * FROM iaps_lifes ORDER BY sort ASC, price ASC",getIapsFinish);
      }
      
      private function getIapsFinish(param1:Array) : void
      {
         var _loc3_:int = 0;
         var _loc2_:Array = [];
         if(this.kindNeeded != null)
         {
            _loc3_ = 0;
            while(_loc3_ < param1.length)
            {
               if(param1[_loc3_].kind == this.kindNeeded)
               {
                  _loc2_.push(param1[_loc3_]);
               }
               _loc3_++;
            }
         }
         else
         {
            _loc2_ = param1;
         }
         if(iapsCB != null)
         {
            iapsCB(_loc2_);
            iapsCB = null;
         }
         this.kindNeeded = null;
      }
      
      public function get iaps() : Array
      {
         return _iaps;
      }
      
      public function set iaps(param1:Array) : void
      {
         _iaps = param1;
      }
   }
}

