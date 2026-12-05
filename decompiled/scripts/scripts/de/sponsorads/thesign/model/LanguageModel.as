package de.sponsorads.thesign.model
{
   import flash.utils.Dictionary;
   import mx.utils.StringUtil;
   
   public final class LanguageModel extends MainModel
   {
      
      public static const UPDATE:String = "modelWasUpdated";
      
      public static const INIT:String = "modelWasInitiated";
      
      public static const URL_MISSING:String = "translations/saveMissing";
      
      private var varPattern:RegExp = /%*%/;
      
      private var _translations:Dictionary;
      
      private var reloadCb:Function;
      
      public function LanguageModel()
      {
         super();
         app.db.query("SELECT * FROM texts, settings WHERE texts.language = settings.language AND text != \'\'",init);
      }
      
      public function init(data:Array) : void
      {
         var i:int = 0;
         _translations = new Dictionary();
         for(i in data)
         {
            _translations[data[i]["identifier"]] = data[i]["text"];
         }
         dispatchEventWith("modelWasInitiated");
      }
      
      public function reloadEntries(cb:Function = null) : void
      {
         var language:String = app.settingsModel.getLangugeString();
         reloadCb = cb;
         app.db.query("SELECT * FROM texts, settings WHERE texts.language = \'" + language + "\' AND text != \'\'",reloadEntriesFinish);
      }
      
      private function reloadEntriesFinish(data:Array) : void
      {
         var i:int = 0;
         _translations = new Dictionary();
         for(i in data)
         {
            _translations[data[i]["identifier"]] = data[i]["text"];
         }
         if(reloadCb != null)
         {
            this.reloadCb();
            this.reloadCb = null;
         }
      }
      
      public function onExecFinish(id:int = 0) : void
      {
         dispatchEventWith("modelWasUpdated");
      }
      
      public function setUsername(oldValue:String, newValue:String, cb:Function = null) : void
      {
         app.db.exec("UPDATE texts SET text = replace(text, \'" + oldValue + "\', \'" + newValue + "\');",function():void
         {
            reloadEntries(cb);
         });
      }
      
      public function getLang(key:String, missingAsEmpty:Boolean = false) : String
      {
         var translation:String = key;
         if(_translations[key] != null)
         {
            translation = StringUtil.trim(_translations[key]);
            if(translation.search(this.varPattern) > -1)
            {
               translation = app.variablesModel.insertVars(translation);
            }
            return translation.replace(/\\n/g,"\n");
         }
         if(false && isNaN(Number(key)))
         {
            saveMissing(key);
         }
         return missingAsEmpty ? "" : key;
      }
      
      public function saveMissing(identifier:String) : void
      {
         startUpdate(saveMissingFinish,{
            "identifier":identifier,
            "language":app.settingsModel.getLangugeString()
         },"translations/saveMissing");
      }
      
      private function saveMissingFinish(data:Object) : void
      {
      }
      
      public function startUpdate(callback:Function, data:Object = null, url:String = null, showLoader:Boolean = false, showError:Boolean = false) : void
      {
         if(url == null)
         {
            url = "translations/saveMissing";
         }
         con.sendRequest(url,data,callback,showLoader,showError);
      }
   }
}

