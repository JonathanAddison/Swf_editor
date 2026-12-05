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
      
      public function init(data:Array) : void
      {
         _reflinks = data;
         app.log("reflinks loaded: " + _reflinks.length);
         dispatchEventWith("modelWasInitiated");
      }
      
      public function reloadReflinks(data:Object = null) : void
      {
         app.db.query("SELECT * FROM reflinks ORDER BY sort ASC",reloadReflinksFinished);
      }
      
      public function reloadReflinksFinished(data:Array) : void
      {
         _reflinks = data;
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
      
      private function fetchReflinksFinish(data:Object) : void
      {
         var i:int = 0;
         var entryFound:Object = null;
         var j:int = 0;
         j = 0;
         j = 0;
         j = 0;
         j = 0;
         if(data == null || data["reflinks"] == null || data["reflinks"].length == 0)
         {
            return;
         }
         var stmts:Array = [];
         for(i = 0; i < data["reflinks"].length; )
         {
            app.log("reflink " + JSON.stringify(data["reflinks"][i]));
            entryFound = null;
            if(_reflinks != null && _reflinks.length > 0)
            {
               for(j = 0; j < _reflinks.length; )
               {
                  if(data["reflinks"][i]["id"] == _reflinks[j]["id"])
                  {
                     entryFound = _reflinks[j];
                     _reflinks[j].found = true;
                     break;
                  }
                  j++;
               }
            }
            if(entryFound == null && data["reflinks"][i]["is_active"] == 1)
            {
               stmts.push("INSERT INTO reflinks (id, filepath, filename, url, title_token, text_token, status, loadtries, premiumcode, premiumcode_value, sort) VALUES (\'" + data["reflinks"][i]["id"] + "\', \'" + data["reflinks"][i]["filepath"] + "\', \'" + data["reflinks"][i]["filename"] + "\', \'" + data["reflinks"][i]["url"] + "\', \'" + data["reflinks"][i]["title_token"] + "\', \'" + data["reflinks"][i]["text_token"] + "\', \'notloaded\', \'0\', \'" + data["reflinks"][i]["premiumcode"] + "\', \'" + data["reflinks"][i]["premiumcode_value"] + "\', \'" + data["reflinks"][i]["sort"] + "\')");
               for(j = 0; j < data["reflinks"][i]["titles"].length; )
               {
                  stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'" + data["reflinks"][i]["titles"][j]["identifier"] + "\', \'" + data["reflinks"][i]["titles"][j]["language"] + "\', \'" + data["reflinks"][i]["titles"][j]["text"] + "\')");
                  j++;
               }
               for(j = 0; j < data["reflinks"][i]["texts"].length; )
               {
                  stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'" + data["reflinks"][i]["texts"][j]["identifier"] + "\', \'" + data["reflinks"][i]["texts"][j]["language"] + "\', \'" + data["reflinks"][i]["texts"][j]["text"] + "\')");
                  j++;
               }
            }
            else if(entryFound != null && data["reflinks"][i]["is_active"] == 1)
            {
               stmts.push("UPDATE reflinks SET url = \'" + data["reflinks"][i]["url"] + "\', premiumcode = \'" + data["reflinks"][i]["premiumcode"] + "\', premiumcode_value = \'" + data["reflinks"][i]["premiumcode_value"] + "\', sort = \'" + data["reflinks"][i]["sort"] + "\' WHERE id = " + entryFound["id"]);
               for(j = 0; j < data["reflinks"][i]["titles"].length; )
               {
                  stmts.push("UPDATE texts SET text = \'" + data["reflinks"][i]["titles"][j]["text"] + "\' WHERE identifier = \'" + data["reflinks"][i]["titles"][j]["identifier"] + "\' AND language = \'" + data["reflinks"][i]["titles"][j]["language"] + "\'");
                  j++;
               }
               for(j = 0; j < data["reflinks"][i]["texts"].length; )
               {
                  stmts.push("UPDATE texts SET text = \'" + data["reflinks"][i]["texts"][j]["text"] + "\' WHERE identifier = \'" + data["reflinks"][i]["texts"][j]["identifier"] + "\' AND language = \'" + data["reflinks"][i]["texts"][j]["language"] + "\'");
                  j++;
               }
            }
            else if(entryFound != null && data["reflinks"][i]["is_active"] != 1)
            {
               stmts.push("DELETE FROM reflinks WHERE id = " + entryFound["id"]);
               stmts.push("DELETE FROM texts WHERE identifier = \'" + entryFound["title_token"] + "\' OR identifier = \'" + entryFound["text_token"] + "\'");
            }
            i++;
         }
         for(i = 0; i < _reflinks.length; )
         {
            if(!_reflinks[i].found)
            {
               stmts.push("DELETE FROM reflinks WHERE id = " + _reflinks[i]["id"]);
               stmts.push("DELETE FROM texts WHERE identifier = \'" + _reflinks[i]["title_token"] + "\' OR identifier = \'" + _reflinks[i]["text_token"] + "\'");
            }
            i++;
         }
         if(stmts.length > 0)
         {
            app.log("fetchReflinksFinish #4 stmts " + stmts.length);
            app.db.transaction(stmts,updateReflinksFinish);
         }
         else
         {
            updateReflinksFinish();
         }
      }
      
      private function updateReflinksFinish(data:Object = null) : void
      {
         setTimeout(fetchReflinks,600000);
         reloadReflinks();
         app.langModel.reloadEntries();
      }
      
      public function countclickNode(value:String) : void
      {
         startUpdate(countclickFinish,{"value":value},"reflinks/countclick",false,false);
      }
      
      public function countclick(id:int) : void
      {
         startUpdate(countclickFinish,{"id":id},"reflinks/countclick",false,false);
      }
      
      private function countclickFinish(data:Object) : void
      {
      }
      
      public function getReflinks() : Array
      {
         var i:int = 0;
         var reflinksTmp:Array = [];
         for(i = 0; i < _reflinks.length; )
         {
            app.log("reflink " + JSON.stringify(_reflinks[i]));
            if(_reflinks[i].status == "loaded")
            {
               reflinksTmp.push(_reflinks[i]);
            }
            i++;
         }
         return reflinksTmp;
      }
      
      public function startUpdate(callback:Function, data:Object = null, url:String = null, showLoader:Boolean = false, showError:Boolean = false) : void
      {
         if(url == null)
         {
            url = "reflinks/get";
         }
         con.sendRequest(url,data,callback,showLoader,showError);
      }
      
      public function onExecFinish(id:int = 0) : void
      {
         dispatchEventWith("modelWasUpdated");
      }
      
      public function save(entry:Object, cb:Function = null) : void
      {
         app.db.query("UPDATE reflinks SET status = \'" + entry.status + "\', loadtries = \'" + entry.loadtries + "\' WHERE id = " + entry.id,cb);
      }
      
      public function get reflinks() : Array
      {
         return _reflinks;
      }
      
      public function set reflinks(value:Array) : void
      {
         _reflinks = value;
      }
   }
}

