package de.sponsorads.thesign.model
{
   import flash.globalization.DateTimeFormatter;
   
   public class EpisodesettingsModel extends MainModel
   {
      
      public static const UPDATE:String = "modelWasUpdated";
      
      public static const INIT:String = "modelWasInitiated";
      
      private var episodesettings:Array = [];
      
      public function EpisodesettingsModel()
      {
         super();
         app.db.query("SELECT * FROM episodesettings",init);
      }
      
      public function init(param1:Array) : void
      {
         episodesettings = param1;
         dispatchEventWith("modelWasInitiated");
      }
      
      public function reloadSettings() : void
      {
         app.db.query("SELECT * FROM episodesettings",reloadSettingsFinish);
      }
      
      private function reloadSettingsFinish(param1:Array) : void
      {
         episodesettings = param1;
      }
      
      public function setSettings(param1:Object = null) : void
      {
         var _loc3_:int = 0;
         app.log("Episodesettings fetchSettings. Finish. " + JSON.stringify(param1));
         var _loc2_:Array = [];
         _loc2_.push("DELETE FROM episodesettings;");
         _loc3_ = 0;
         while(_loc3_ < param1.length)
         {
            _loc2_.push("INSERT INTO episodesettings (\'language\', \'episode_1_active\', \'episode_2_active\', \'episode_3_active\', \'episode_4_active\', \'episode_5_active\', \'episode_1_start\', \'episode_2_start\', \'episode_3_start\', \'episode_4_start\', \'episode_5_start\', \'store_ios\', \'store_android\', \'link_fb\', \'link_insta\', \'link_tiktok\', \'link_forum\') VALUES (\'" + param1[_loc3_]["language"] + "\', \'" + param1[_loc3_]["episode_1_active"] + "\', \'" + param1[_loc3_]["episode_2_active"] + "\', \'" + param1[_loc3_]["episode_3_active"] + "\', \'" + param1[_loc3_]["episode_4_active"] + "\', \'" + param1[_loc3_]["episode_5_active"] + "\', \'" + param1[_loc3_]["episode_1_start"] + "\', \'" + param1[_loc3_]["episode_2_start"] + "\', \'" + param1[_loc3_]["episode_3_start"] + "\', \'" + param1[_loc3_]["episode_4_start"] + "\', \'" + param1[_loc3_]["episode_5_start"] + "\', \'" + param1[_loc3_]["store_ios"] + "\', \'" + param1[_loc3_]["store_android"] + "\', \'" + param1[_loc3_]["link_fb"] + "\', \'" + param1[_loc3_]["link_insta"] + "\', \'" + param1[_loc3_]["link_tiktok"] + "\', \'" + param1[_loc3_]["link_forum"] + "\');");
            _loc3_++;
         }
         app.db.transaction(_loc2_,settingsUpdateFinished,false,15);
      }
      
      private function settingsUpdateFinished(param1:Boolean) : void
      {
         app.log("settingsUpdateFinished");
         reloadSettings();
      }
      
      public function getSettings(param1:String = null) : Object
      {
         var _loc3_:Object = null;
         var _loc2_:int = 0;
         if(param1 == null)
         {
            param1 = app.settingsModel.getLangugeString();
         }
         _loc2_ = 0;
         while(_loc2_ < episodesettings.length)
         {
            if(episodesettings[_loc2_]["language"] == param1)
            {
               _loc3_ = episodesettings[_loc2_];
               break;
            }
            _loc2_++;
         }
         return _loc3_;
      }
      
      public function isEpisodeActive(param1:int) : Boolean
      {
         var _loc4_:Object = null;
         var _loc2_:int = 0;
         var _loc3_:String = app.settingsModel.getLangugeString();
         app.log("isEpisodeActive " + _loc3_ + " " + param1);
         if(_loc3_ == "de")
         {
            return true;
         }
         _loc2_ = 0;
         while(_loc2_ < episodesettings.length)
         {
            if(episodesettings[_loc2_]["language"] == _loc3_)
            {
               _loc4_ = episodesettings[_loc2_];
               break;
            }
            _loc2_++;
         }
         if(_loc4_ == null)
         {
            return false;
         }
         app.log("isEpisodeActive :: " + _loc4_["episode_" + param1 + "_active"]);
         if(_loc4_["episode_" + param1 + "_active"] == null || _loc4_["episode_" + param1 + "_active"] != 1)
         {
            return false;
         }
         return true;
      }
      
      public function getStartFormatted(param1:int) : String
      {
         var _loc2_:Date = null;
         var _loc5_:DateTimeFormatter = null;
         var _loc3_:* = null;
         var _loc4_:Object = app.episodesettingsModel.getSettings();
         try
         {
            _loc2_ = new Date();
            _loc2_.setTime(parseInt(_loc4_["episode_" + param1 + "_start"]));
            _loc5_ = new DateTimeFormatter("en_US");
            _loc5_.setDateTimePattern("MMMM dd, yyyy");
            return _loc5_.format(_loc2_);
         }
         catch(e:*)
         {
            app.log("getStartFormatted ERR " + JSON.stringify(e));
            var _loc8_:String = "";
         }
         return _loc8_;
      }
   }
}

