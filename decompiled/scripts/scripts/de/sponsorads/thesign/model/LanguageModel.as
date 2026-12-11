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
      
      public function init(param1:Array) : void
      {
         var _loc2_:int = 0;
         _translations = new Dictionary();
         for(_loc2_ in param1)
         {
            _translations[param1[_loc2_]["identifier"]] = param1[_loc2_]["text"];
         }
         dispatchEventWith("modelWasInitiated");
      }
      
      public function reloadEntries(param1:Function = null) : void
      {
         var _loc2_:String = app.settingsModel.getLangugeString();
         reloadCb = param1;
         app.db.query("SELECT * FROM texts, settings WHERE texts.language = \'" + _loc2_ + "\' AND text != \'\'",reloadEntriesFinish);
      }
      
      private function reloadEntriesFinish(param1:Array) : void
      {
         var _loc2_:int = 0;
         _translations = new Dictionary();
         for(_loc2_ in param1)
         {
            _translations[param1[_loc2_]["identifier"]] = param1[_loc2_]["text"];
         }
         if(reloadCb != null)
         {
            this.reloadCb();
            this.reloadCb = null;
         }
      }
      
      public function onExecFinish(param1:int = 0) : void
      {
         dispatchEventWith("modelWasUpdated");
      }
      
      public function setUsername(param1:String, param2:String, param3:Function = null) : void
      {
         var oldValue:String = param1;
         var newValue:String = param2;
         var cb:Function = param3;
         app.db.exec("UPDATE texts SET text = replace(text, \'" + oldValue + "\', \'" + newValue + "\');",function():void
         {
            reloadEntries(cb);
         });
      }
      
      public function getLang(param1:String, param2:Boolean = false) : String
      {
         var _loc3_:String = param1;
         if(_translations[param1] != null)
         {
            _loc3_ = StringUtil.trim(_translations[param1]);
            if(_loc3_.search(this.varPattern) > -1)
            {
               _loc3_ = app.variablesModel.insertVars(_loc3_);
            }
            return _loc3_.replace(/\\n/g,"\n");
         }
         if(false && isNaN(Number(param1)))
         {
            saveMissing(param1);
         }
         return param2 ? "" : param1;
      }
      
      public function saveMissing(param1:String) : void
      {
         startUpdate(saveMissingFinish,{
            "identifier":param1,
            "language":app.settingsModel.getLangugeString()
         },"translations/saveMissing");
      }
      
      private function saveMissingFinish(param1:Object) : void
      {
      }
      
      public function startUpdate(param1:Function, param2:Object = null, param3:String = null, param4:Boolean = false, param5:Boolean = false) : void
      {
         if(param3 == null)
         {
            param3 = "translations/saveMissing";
         }
         con.sendRequest(param3,param2,param1,param4,param5);
      }
   }
}

