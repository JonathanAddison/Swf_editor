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
      
      public function init(data:Array) : void
      {
         _adunits = data;
         dispatchEventWith("modelWasInitiated");
         setTimeout(fetchAdunits,15000);
      }
      
      public function reloadAdunits(data:Object = null) : void
      {
         app.db.query("SELECT * FROM adunits",reloadAdunitsFinished);
      }
      
      public function reloadAdunitsFinished(data:Array) : void
      {
         _adunits = data;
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
      
      private function fetchAdunitsFinish(data:Object) : void
      {
         var i:int = 0;
         var adunitFound:Object = null;
         var j:int = 0;
         if(data == null || data["adunits"] == null || data["adunits"].length == 0)
         {
            return;
         }
         var stmts:Array = [];
         for(i = 0; i < data["adunits"].length; )
         {
            adunitFound = null;
            if(_adunits != null && _adunits.length > 0)
            {
               for(j = 0; j < _adunits.length; )
               {
                  if(data["adunits"][i]["type"] == _adunits[j]["type"])
                  {
                     adunitFound = _adunits[j];
                     break;
                  }
                  j++;
               }
            }
            if(adunitFound == null)
            {
               stmts.push("INSERT INTO adunits (type, adunit) VALUES (\'" + data["adunits"][i]["type"] + "\', \'" + data["adunits"][i]["adunit"] + "\')");
            }
            else
            {
               stmts.push("UPDATE adunits SET adunit = \'" + data["adunits"][i]["adunit"] + "\' WHERE id = " + adunitFound["id"]);
            }
            i++;
         }
         if(stmts.length > 0)
         {
            app.log("fetchAdunitsFinish #4 stmts " + stmts.length);
            app.db.transaction(stmts,reloadAdunits);
         }
      }
      
      public function startUpdate(callback:Function, data:Object = null, url:String = null, showLoader:Boolean = false, showError:Boolean = false) : void
      {
         if(url == null)
         {
            url = "adunits/get";
         }
         con.sendRequest(url,data,callback,showLoader,showError);
      }
      
      public function onExecFinish(id:int = 0) : void
      {
         dispatchEventWith("modelWasUpdated");
      }
      
      public function get adunits() : Array
      {
         return _adunits;
      }
      
      public function set adunits(value:Array) : void
      {
         _adunits = value;
      }
   }
}

