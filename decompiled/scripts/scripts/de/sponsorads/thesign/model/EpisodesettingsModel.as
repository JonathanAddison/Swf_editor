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
      
      public function init(data:Array) : void
      {
         episodesettings = data;
         dispatchEventWith("modelWasInitiated");
      }
      
      public function reloadSettings() : void
      {
         app.db.query("SELECT * FROM episodesettings",reloadSettingsFinish);
      }
      
      private function reloadSettingsFinish(data:Array) : void
      {
         episodesettings = data;
      }
      
      public function setSettings(data:Object = null) : void
      {
         var i:int = 0;
         app.log("Episodesettings fetchSettings. Finish. " + JSON.stringify(data));
         var stmts:Array = [];
         stmts.push("DELETE FROM episodesettings;");
         for(i = 0; i < data.length; )
         {
            stmts.push("INSERT INTO episodesettings (\'language\', \'episode_1_active\', \'episode_2_active\', \'episode_3_active\', \'episode_4_active\', \'episode_5_active\', \'episode_1_start\', \'episode_2_start\', \'episode_3_start\', \'episode_4_start\', \'episode_5_start\', \'store_ios\', \'store_android\', \'link_fb\', \'link_insta\', \'link_tiktok\', \'link_forum\') VALUES (\'" + data[i]["language"] + "\', \'" + data[i]["episode_1_active"] + "\', \'" + data[i]["episode_2_active"] + "\', \'" + data[i]["episode_3_active"] + "\', \'" + data[i]["episode_4_active"] + "\', \'" + data[i]["episode_5_active"] + "\', \'" + data[i]["episode_1_start"] + "\', \'" + data[i]["episode_2_start"] + "\', \'" + data[i]["episode_3_start"] + "\', \'" + data[i]["episode_4_start"] + "\', \'" + data[i]["episode_5_start"] + "\', \'" + data[i]["store_ios"] + "\', \'" + data[i]["store_android"] + "\', \'" + data[i]["link_fb"] + "\', \'" + data[i]["link_insta"] + "\', \'" + data[i]["link_tiktok"] + "\', \'" + data[i]["link_forum"] + "\');");
            i++;
         }
         app.db.transaction(stmts,settingsUpdateFinished,false,15);
      }
      
      private function settingsUpdateFinished(success:Boolean) : void
      {
         app.log("settingsUpdateFinished");
         reloadSettings();
      }
      
      public function getSettings(language:String = null) : Object
      {
         var setting:Object = null;
         var i:int = 0;
         if(language == null)
         {
            language = app.settingsModel.getLangugeString();
         }
         for(i = 0; i < episodesettings.length; )
         {
            if(episodesettings[i]["language"] == language)
            {
               setting = episodesettings[i];
               break;
            }
            i++;
         }
         return setting;
      }
      
      public function isEpisodeActive(episode:int) : Boolean
      {
         var setting:Object = null;
         var i:int = 0;
         var language:String = app.settingsModel.getLangugeString();
         app.log("isEpisodeActive " + language + " " + episode);
         if(language == "de")
         {
            return true;
         }
         i = 0;
         while(i < episodesettings.length)
         {
            if(episodesettings[i]["language"] == language)
            {
               setting = episodesettings[i];
               break;
            }
            i++;
         }
         if(setting == null)
         {
            return false;
         }
         app.log("isEpisodeActive :: " + setting["episode_" + episode + "_active"]);
         if(setting["episode_" + episode + "_active"] == null || setting["episode_" + episode + "_active"] != 1)
         {
            return false;
         }
         return true;
      }
      
      public function getStartFormatted(episode:int) : String
      {
         var date:Date = null;
         var df:DateTimeFormatter = null;
         var result:* = null;
         var settings:Object = app.episodesettingsModel.getSettings();
         try
         {
            date = new Date();
            date.setTime(parseInt(settings["episode_" + episode + "_start"]));
            df = new DateTimeFormatter("en_US");
            df.setDateTimePattern("MMMM dd, yyyy");
            return df.format(date);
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

