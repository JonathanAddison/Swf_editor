package de.sponsorads.thesign.model
{
   import flash.utils.setTimeout;
   
   public final class AdunitsModel extends MainModel
   {
      
      public static const UPDATE:String = "modelWasUpdated";
      
      public static const INIT:String = "modelWasInitiated";
      
      public static const URL_FETCH:String = "adunits/get";
      
      private var _adunits:Array;
      
      public function AdunitsModel()
      {
         super();
         app.db.query("SELECT * FROM adunits",init);
      }
      
      public function init(param1:Array) : void
      {
         _adunits = param1;
         dispatchEventWith("modelWasInitiated");
         setTimeout(fetchAdunits,15000);
      }
      
      public function reloadAdunits(param1:Object = null) : void
      {
         app.db.query("SELECT * FROM adunits",reloadAdunitsFinished);
      }
      
      public function reloadAdunitsFinished(param1:Array) : void
      {
         _adunits = param1;
         dispatchEventWith("modelWasUpdated");
         if(app.advertsAds != null)
         {
            app.advertsAds.updateAdunits();
         }
      }
      
      public function fetchAdunits() : void
      {
         startUpdate(fetchAdunitsFinish,{},"adunits/get",false,false);
      }
      
      private function fetchAdunitsFinish(param1:Object) : void
      {
         var _loc4_:int = 0;
         var _loc3_:Object = null;
         var _loc5_:int = 0;
         if(param1 == null || param1["adunits"] == null || param1["adunits"].length == 0)
         {
            return;
         }
         var _loc2_:Array = [];
         _loc4_ = 0;
         while(_loc4_ < param1["adunits"].length)
         {
            _loc3_ = null;
            if(_adunits != null && _adunits.length > 0)
            {
               _loc5_ = 0;
               while(_loc5_ < _adunits.length)
               {
                  if(param1["adunits"][_loc4_]["type"] == _adunits[_loc5_]["type"])
                  {
                     _loc3_ = _adunits[_loc5_];
                     break;
                  }
                  _loc5_++;
               }
            }
            if(_loc3_ == null)
            {
               _loc2_.push("INSERT INTO adunits (type, adunit) VALUES (\'" + param1["adunits"][_loc4_]["type"] + "\', \'" + param1["adunits"][_loc4_]["adunit"] + "\')");
            }
            else
            {
               _loc2_.push("UPDATE adunits SET adunit = \'" + param1["adunits"][_loc4_]["adunit"] + "\' WHERE id = " + _loc3_["id"]);
            }
            _loc4_++;
         }
         if(_loc2_.length > 0)
         {
            app.log("fetchAdunitsFinish #4 stmts " + _loc2_.length);
            app.db.transaction(_loc2_,reloadAdunits);
         }
      }
      
      public function startUpdate(param1:Function, param2:Object = null, param3:String = null, param4:Boolean = false, param5:Boolean = false) : void
      {
         if(param3 == null)
         {
            param3 = "adunits/get";
         }
         con.sendRequest(param3,param2,param1,param4,param5);
      }
      
      public function onExecFinish(param1:int = 0) : void
      {
         dispatchEventWith("modelWasUpdated");
      }
      
      public function get adunits() : Array
      {
         return _adunits;
      }
      
      public function set adunits(param1:Array) : void
      {
         _adunits = param1;
      }
   }
}

