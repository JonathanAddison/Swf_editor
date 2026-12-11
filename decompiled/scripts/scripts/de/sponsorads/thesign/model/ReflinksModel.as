package de.sponsorads.thesign.model
{
   import flash.utils.setTimeout;
   
   public final class ReflinksModel extends MainModel
   {
      
      public static const UPDATE:String = "modelWasUpdated";
      
      public static const INIT:String = "modelWasInitiated";
      
      public static const URL_GET:String = "reflinks/get";
      
      public static const URL_COUNT:String = "reflinks/countclick";
      
      private var _reflinks:Array;
      
      public function ReflinksModel()
      {
         super();
         app.db.query("SELECT * FROM reflinks ORDER BY id DESC",init);
      }
      
      public function init(param1:Array) : void
      {
         _reflinks = param1;
         app.log("reflinks loaded: " + _reflinks.length);
         dispatchEventWith("modelWasInitiated");
      }
      
      public function reloadReflinks(param1:Object = null) : void
      {
         app.db.query("SELECT * FROM reflinks ORDER BY sort ASC",reloadReflinksFinished);
      }
      
      public function reloadReflinksFinished(param1:Array) : void
      {
         _reflinks = param1;
         if(app.backgroundLoader)
         {
            app.backgroundLoader.startLoadingReflinks();
         }
         dispatchEventWith("modelWasUpdated");
      }
      
      public function fetchReflinks() : void
      {
         app.log("fetchReflinks");
         startUpdate(fetchReflinksFinish,{},"reflinks/get",false,false);
      }
      
      private function fetchReflinksFinish(param1:Object) : void
      {
         var _loc3_:int = 0;
         var _loc4_:Object = null;
         var _loc5_:int = 0;
         _loc5_ = 0;
         _loc5_ = 0;
         _loc5_ = 0;
         _loc5_ = 0;
         if(param1 == null || param1["reflinks"] == null || param1["reflinks"].length == 0)
         {
            return;
         }
         var _loc2_:Array = [];
         _loc3_ = 0;
         while(_loc3_ < param1["reflinks"].length)
         {
            app.log("reflink " + JSON.stringify(param1["reflinks"][_loc3_]));
            _loc4_ = null;
            if(_reflinks != null && _reflinks.length > 0)
            {
               _loc5_ = 0;
               while(_loc5_ < _reflinks.length)
               {
                  if(param1["reflinks"][_loc3_]["id"] == _reflinks[_loc5_]["id"])
                  {
                     _loc4_ = _reflinks[_loc5_];
                     _reflinks[_loc5_].found = true;
                     break;
                  }
                  _loc5_++;
               }
            }
            if(_loc4_ == null && param1["reflinks"][_loc3_]["is_active"] == 1)
            {
               _loc2_.push("INSERT INTO reflinks (id, filepath, filename, url, title_token, text_token, status, loadtries, premiumcode, premiumcode_value, sort) VALUES (\'" + param1["reflinks"][_loc3_]["id"] + "\', \'" + param1["reflinks"][_loc3_]["filepath"] + "\', \'" + param1["reflinks"][_loc3_]["filename"] + "\', \'" + param1["reflinks"][_loc3_]["url"] + "\', \'" + param1["reflinks"][_loc3_]["title_token"] + "\', \'" + param1["reflinks"][_loc3_]["text_token"] + "\', \'notloaded\', \'0\', \'" + param1["reflinks"][_loc3_]["premiumcode"] + "\', \'" + param1["reflinks"][_loc3_]["premiumcode_value"] + "\', \'" + param1["reflinks"][_loc3_]["sort"] + "\')");
               _loc5_ = 0;
               while(_loc5_ < param1["reflinks"][_loc3_]["titles"].length)
               {
                  _loc2_.push("INSERT INTO texts (identifier, language, text) VALUES (\'" + param1["reflinks"][_loc3_]["titles"][_loc5_]["identifier"] + "\', \'" + param1["reflinks"][_loc3_]["titles"][_loc5_]["language"] + "\', \'" + param1["reflinks"][_loc3_]["titles"][_loc5_]["text"] + "\')");
                  _loc5_++;
               }
               _loc5_ = 0;
               while(_loc5_ < param1["reflinks"][_loc3_]["texts"].length)
               {
                  _loc2_.push("INSERT INTO texts (identifier, language, text) VALUES (\'" + param1["reflinks"][_loc3_]["texts"][_loc5_]["identifier"] + "\', \'" + param1["reflinks"][_loc3_]["texts"][_loc5_]["language"] + "\', \'" + param1["reflinks"][_loc3_]["texts"][_loc5_]["text"] + "\')");
                  _loc5_++;
               }
            }
            else if(_loc4_ != null && param1["reflinks"][_loc3_]["is_active"] == 1)
            {
               _loc2_.push("UPDATE reflinks SET url = \'" + param1["reflinks"][_loc3_]["url"] + "\', premiumcode = \'" + param1["reflinks"][_loc3_]["premiumcode"] + "\', premiumcode_value = \'" + param1["reflinks"][_loc3_]["premiumcode_value"] + "\', sort = \'" + param1["reflinks"][_loc3_]["sort"] + "\' WHERE id = " + _loc4_["id"]);
               _loc5_ = 0;
               while(_loc5_ < param1["reflinks"][_loc3_]["titles"].length)
               {
                  _loc2_.push("UPDATE texts SET text = \'" + param1["reflinks"][_loc3_]["titles"][_loc5_]["text"] + "\' WHERE identifier = \'" + param1["reflinks"][_loc3_]["titles"][_loc5_]["identifier"] + "\' AND language = \'" + param1["reflinks"][_loc3_]["titles"][_loc5_]["language"] + "\'");
                  _loc5_++;
               }
               _loc5_ = 0;
               while(_loc5_ < param1["reflinks"][_loc3_]["texts"].length)
               {
                  _loc2_.push("UPDATE texts SET text = \'" + param1["reflinks"][_loc3_]["texts"][_loc5_]["text"] + "\' WHERE identifier = \'" + param1["reflinks"][_loc3_]["texts"][_loc5_]["identifier"] + "\' AND language = \'" + param1["reflinks"][_loc3_]["texts"][_loc5_]["language"] + "\'");
                  _loc5_++;
               }
            }
            else if(_loc4_ != null && param1["reflinks"][_loc3_]["is_active"] != 1)
            {
               _loc2_.push("DELETE FROM reflinks WHERE id = " + _loc4_["id"]);
               _loc2_.push("DELETE FROM texts WHERE identifier = \'" + _loc4_["title_token"] + "\' OR identifier = \'" + _loc4_["text_token"] + "\'");
            }
            _loc3_++;
         }
         _loc3_ = 0;
         while(_loc3_ < _reflinks.length)
         {
            if(!_reflinks[_loc3_].found)
            {
               _loc2_.push("DELETE FROM reflinks WHERE id = " + _reflinks[_loc3_]["id"]);
               _loc2_.push("DELETE FROM texts WHERE identifier = \'" + _reflinks[_loc3_]["title_token"] + "\' OR identifier = \'" + _reflinks[_loc3_]["text_token"] + "\'");
            }
            _loc3_++;
         }
         if(_loc2_.length > 0)
         {
            app.log("fetchReflinksFinish #4 stmts " + _loc2_.length);
            app.db.transaction(_loc2_,updateReflinksFinish);
         }
         else
         {
            updateReflinksFinish();
         }
      }
      
      private function updateReflinksFinish(param1:Object = null) : void
      {
         setTimeout(fetchReflinks,600000);
         reloadReflinks();
         app.langModel.reloadEntries();
      }
      
      public function countclickNode(param1:String) : void
      {
         startUpdate(countclickFinish,{"value":param1},"reflinks/countclick",false,false);
      }
      
      public function countclick(param1:int) : void
      {
         startUpdate(countclickFinish,{"id":param1},"reflinks/countclick",false,false);
      }
      
      private function countclickFinish(param1:Object) : void
      {
      }
      
      public function getReflinks() : Array
      {
         var _loc2_:int = 0;
         var _loc1_:Array = [];
         _loc2_ = 0;
         while(_loc2_ < _reflinks.length)
         {
            app.log("reflink " + JSON.stringify(_reflinks[_loc2_]));
            if(_reflinks[_loc2_].status == "loaded")
            {
               _loc1_.push(_reflinks[_loc2_]);
            }
            _loc2_++;
         }
         return _loc1_;
      }
      
      public function startUpdate(param1:Function, param2:Object = null, param3:String = null, param4:Boolean = false, param5:Boolean = false) : void
      {
         if(param3 == null)
         {
            param3 = "reflinks/get";
         }
         con.sendRequest(param3,param2,param1,param4,param5);
      }
      
      public function onExecFinish(param1:int = 0) : void
      {
         dispatchEventWith("modelWasUpdated");
      }
      
      public function save(param1:Object, param2:Function = null) : void
      {
         app.db.query("UPDATE reflinks SET status = \'" + param1.status + "\', loadtries = \'" + param1.loadtries + "\' WHERE id = " + param1.id,param2);
      }
      
      public function get reflinks() : Array
      {
         return _reflinks;
      }
      
      public function set reflinks(param1:Array) : void
      {
         _reflinks = param1;
      }
   }
}

