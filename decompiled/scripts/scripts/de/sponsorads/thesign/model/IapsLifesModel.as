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
      
      public function init(data:Array) : void
      {
         _iaps = data;
         dispatchEventWith("modelWasInitiated");
      }
      
      public function reloadIaps() : void
      {
         app.db.query("SELECT * FROM iaps_lifes order by sort asc",reloadIapsFinished);
      }
      
      private function reloadIapsFinished(data:Array) : void
      {
         iaps = data;
      }
      
      public function onExecFinish(id:int = 0) : void
      {
         dispatchEventWith("modelWasUpdated");
      }
      
      public function updateIaps(iaps:Array) : void
      {
         var i:int = 0;
         var stmts:Array = [];
         stmts.push("DELETE FROM iaps_lifes");
         for(i = 0; i < iaps.length; )
         {
            stmts.push("INSERT INTO iaps_lifes (name, identifier, price, icon, sort, quantity, kind) VALUES (\'" + iaps[i]["description"] + "\', \'" + iaps[i]["identifier"] + "\', \'" + iaps[i]["price"] + "\', \'" + iaps[i]["icon"] + "\', " + iaps[i]["sort"] + ", " + iaps[i]["quantity"] + ", \'" + iaps[i]["kind"] + "\')");
            i++;
         }
         if(stmts.length > 0)
         {
            app.db.transaction(stmts,updateIapsFinish);
         }
      }
      
      private function updateIapsFinish(success:Boolean = true) : void
      {
         reloadIaps();
         dispatchEventWith("paymentsWereUpdated");
      }
      
      public function getIaps(cb:Function, kind:String = null) : void
      {
         iapsCB = cb;
         kindNeeded = kind;
         app.db.query("SELECT * FROM iaps_lifes ORDER BY sort ASC, price ASC",getIapsFinish);
      }
      
      private function getIapsFinish(data:Array) : void
      {
         var i:int = 0;
         var iapsTmp:Array = [];
         if(this.kindNeeded != null)
         {
            for(i = 0; i < data.length; )
            {
               if(data[i].kind == this.kindNeeded)
               {
                  iapsTmp.push(data[i]);
               }
               i++;
            }
         }
         else
         {
            iapsTmp = data;
         }
         if(iapsCB != null)
         {
            iapsCB(iapsTmp);
            iapsCB = null;
         }
         this.kindNeeded = null;
      }
      
      public function get iaps() : Array
      {
         return _iaps;
      }
      
      public function set iaps(value:Array) : void
      {
         _iaps = value;
      }
   }
}

