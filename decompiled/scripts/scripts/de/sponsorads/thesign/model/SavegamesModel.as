package de.sponsorads.thesign.model
{
   public class SavegamesModel extends MainModel
   {
      
      public static const UPDATE:String = "modelWasUpdated";
      
      public static const INIT:String = "modelWasInitiated";
      
      public static const URL_SAVE:String = "savegames/create";
      
      public static const URL_APPLY:String = "savegames/apply";
      
      public static const URL_CONFIRM:String = "savegames/confirm";
      
      public static const URL_REMOVE:String = "savegames/remove";
      
      public static const URL_GET:String = "savegames/getactive";
      
      private var cb_save:Function;
      
      private var cb_active:Function;
      
      private var cb_remove:Function;
      
      private var cb_apply:Function;
      
      public function SavegamesModel()
      {
         super();
         app.db.query("SELECT id FROM settings",init);
      }
      
      public function init(param1:Array) : void
      {
         dispatchEventWith("modelWasInitiated");
      }
      
      public function onExecFinish(param1:int = 0) : void
      {
         dispatchEventWith("modelWasUpdated");
      }
      
      public function saveGame(param1:Function = null) : void
      {
         var _loc2_:int = 0;
         cb_save = param1;
         app.startLoading("white");
         app.log("saveGame. START");
         var _loc3_:Object = {
            "settings":{
               "has_premium":int(app.settingsModel.getSetting("premium")) == 1,
               "has_flatrate":int(app.settingsModel.getSetting("has_flatrate")) == 1,
               "has_heartflatrate":int(app.settingsModel.getSetting("heart_flatrate")) == 1,
               "currency":app.settingsModel.getSetting("currency"),
               "node_sort":app.settingsModel.getSetting("node_sort"),
               "current_day":app.settingsModel.getSetting("current_day"),
               "current_chatkind":app.settingsModel.getSetting("current_chatkind"),
               "activationcode":app.settingsModel.getSetting("activationcode"),
               "lifes":app.settingsModel.getSetting("lifes"),
               "lifes_max":app.settingsModel.getSetting("lifes_max"),
               "abtest_id":app.settingsModel.getSetting("abtest_id"),
               "appupdate_id":app.settingsModel.getSetting("appupdate_id"),
               "db_version":35,
               "app_version":"1.4.2",
               "language":app.settingsModel.getLangugeString()
            },
            "variables":[],
            "tutorials":[],
            "gamelevels":[],
            "gamecategories":[],
            "gameboosts":[],
            "chatTypes":[],
            "chapters":[],
            "nodes":[],
            "media":[]
         };
         _loc2_ = 0;
         while(_loc2_ < app.variablesModel.variables.length)
         {
            if(app.variablesModel.variables[_loc2_].value != app.variablesModel.variables[_loc2_].value_default)
            {
               _loc3_.variables.push({
                  "id":app.variablesModel.variables[_loc2_].id,
                  "value":app.variablesModel.variables[_loc2_].value
               });
            }
            _loc2_++;
         }
         _loc2_ = 0;
         while(_loc2_ < app.tutorialsModel.tutorials.length)
         {
            if(app.tutorialsModel.tutorials[_loc2_].status > 0)
            {
               _loc3_.tutorials.push({
                  "id":app.tutorialsModel.tutorials[_loc2_].id,
                  "status":app.tutorialsModel.tutorials[_loc2_].status
               });
            }
            _loc2_++;
         }
         _loc2_ = 0;
         while(_loc2_ < app.gamelevelsModel.levels.length)
         {
            if(app.gamelevelsModel.levels[_loc2_].stars_earned > 0 || app.gamelevelsModel.levels[_loc2_].bonusturns > 0)
            {
               _loc3_.gamelevels.push({
                  "id":app.gamelevelsModel.levels[_loc2_].id,
                  "stars_earned":app.gamelevelsModel.levels[_loc2_].stars_earned,
                  "popup_shown":app.gamelevelsModel.levels[_loc2_].popup_shown,
                  "unlock_tries":app.gamelevelsModel.levels[_loc2_].unlock_tries,
                  "bonusturns":app.gamelevelsModel.levels[_loc2_].bonusturns
               });
            }
            _loc2_++;
         }
         _loc2_ = 0;
         while(_loc2_ < app.gamecategoriesModel.categories.length)
         {
            if(app.gamecategoriesModel.categories[_loc2_].unlocked > 0 || app.gamecategoriesModel.categories[_loc2_].reward_received > 0)
            {
               _loc3_.gamecategories.push({
                  "id":app.gamecategoriesModel.categories[_loc2_].id,
                  "active":app.gamecategoriesModel.categories[_loc2_].active,
                  "unlocked":app.gamecategoriesModel.categories[_loc2_].unlocked,
                  "goal":app.gamecategoriesModel.categories[_loc2_].goal,
                  "node_id":app.gamecategoriesModel.categories[_loc2_].node_id,
                  "reward_received":app.gamecategoriesModel.categories[_loc2_].reward_received
               });
            }
            _loc2_++;
         }
         _loc2_ = 0;
         while(_loc2_ < app.gameboostsModel.boosts.length)
         {
            _loc3_.gameboosts.push({
               "id":app.gameboostsModel.boosts[_loc2_].id,
               "amount":app.gameboostsModel.boosts[_loc2_].amount
            });
            _loc2_++;
         }
         _loc2_ = 0;
         while(_loc2_ < app.chatTypesModel.chatTypes.length)
         {
            _loc3_.chatTypes.push({
               "id":app.chatTypesModel.chatTypes[_loc2_].id,
               "active":app.chatTypesModel.chatTypes[_loc2_].active,
               "is_available":app.chatTypesModel.chatTypes[_loc2_].is_available,
               "online_status":app.chatTypesModel.chatTypes[_loc2_].online_status,
               "online_status_list":app.chatTypesModel.chatTypes[_loc2_].online_status_list,
               "relationship":app.chatTypesModel.chatTypes[_loc2_].relationship,
               "gallery_unlocked":app.chatTypesModel.chatTypes[_loc2_].gallery_unlocked,
               "like_1":app.chatTypesModel.chatTypes[_loc2_].like_1,
               "like_2":app.chatTypesModel.chatTypes[_loc2_].like_2,
               "like_3":app.chatTypesModel.chatTypes[_loc2_].like_3,
               "like_4":app.chatTypesModel.chatTypes[_loc2_].like_4,
               "like_5":app.chatTypesModel.chatTypes[_loc2_].like_5
            });
            _loc2_++;
         }
         _loc2_ = 0;
         while(_loc2_ < app.chaptersModel.chapters.length)
         {
            _loc3_.chapters.push({
               "id":app.chaptersModel.chapters[_loc2_].id,
               "activationcode":app.chaptersModel.chapters[_loc2_].activationcode,
               "activationcode_active":app.chaptersModel.chapters[_loc2_].activationcode_active,
               "is_active":app.chaptersModel.chapters[_loc2_].is_active,
               "online_status":app.chaptersModel.chapters[_loc2_].online_status
            });
            _loc2_++;
         }
         _loc2_ = 0;
         while(_loc2_ < app.nodesModel.nodes.length)
         {
            if(app.nodesModel.nodes[_loc2_].status != "closed")
            {
               _loc3_.nodes.push({
                  "id":app.nodesModel.nodes[_loc2_].id,
                  "status":app.nodesModel.nodes[_loc2_].status,
                  "sort":app.nodesModel.nodes[_loc2_].sort,
                  "date_start":app.nodesModel.nodes[_loc2_].date_start
               });
            }
            _loc2_++;
         }
         _loc2_ = 0;
         while(_loc2_ < app.mediaModel.media.length)
         {
            _loc3_.media.push({
               "id":app.mediaModel.media[_loc2_].id,
               "kind":app.mediaModel.media[_loc2_].kind,
               "text_id":app.mediaModel.media[_loc2_].text_id,
               "filename":app.mediaModel.media[_loc2_].filename,
               "chat_type_id":app.mediaModel.media[_loc2_].chat_type_id,
               "name_anruf":app.mediaModel.media[_loc2_].name_anruf,
               "avatar_anruf":app.mediaModel.media[_loc2_].avatar_anruf,
               "read":app.mediaModel.media[_loc2_].read
            });
            _loc2_++;
         }
         app.log("saveGame. Send");
         startUpdate(saveGamefinished,{"savegame_data":_loc3_},"savegames/create",false,false);
      }
      
      private function saveGamefinished(param1:Object) : void
      {
         if(param1 != null && param1["success"] == false && param1["message"] != "")
         {
            app.showPopup(param1["message"]);
         }
         app.stopLoading();
         app.log("saveGame. FINISHED");
         app.log("saveGame. " + JSON.stringify(param1));
         if(cb_save != null)
         {
            cb_save(param1);
            cb_save = null;
         }
      }
      
      public function applySavegame(param1:String, param2:Function) : void
      {
         cb_apply = param2;
         app.startLoading();
         app.log("applySavegame. LOAD " + param1);
         startUpdate(applySavegameStart,{
            "savegame_token":param1,
            "language":app.settingsModel.getLangugeString()
         },"savegames/apply",false,false);
      }
      
      private function applySavegameStart(param1:Object) : void
      {
         var _loc2_:Object = null;
         var _loc6_:int = 0;
         app.log("applySavegameStart. START. " + JSON.stringify(param1));
         if(cb_apply != null)
         {
            cb_apply(param1);
            cb_apply = null;
         }
         if(param1 != null && param1["success"] == false && param1["message"] != "")
         {
            app.stopLoading();
            app.showPopup(app.langModel.getLang(param1["message"]));
            return;
         }
         _loc2_ = param1["savegame_data"];
         if(_loc2_ == null)
         {
            app.stopLoading();
            app.showPopup(app.langModel.getLang("Spielstand konnte nicht gefunden werden"));
            app.log("applySavegameStart. savegame not found");
            return;
         }
         var _loc3_:Array = [];
         if(_loc2_["variables"])
         {
            _loc3_.push("UPDATE variables SET value = value_default;");
            _loc6_ = 0;
            while(_loc6_ < _loc2_["variables"].length)
            {
               _loc3_.push("UPDATE variables SET value = \'" + _loc2_["variables"][_loc6_]["value"] + "\' WHERE id = " + _loc2_["variables"][_loc6_]["id"]);
               _loc6_++;
            }
         }
         if(_loc2_["tutorials"])
         {
            _loc6_ = 0;
            while(_loc6_ < _loc2_["tutorials"].length)
            {
               _loc3_.push("UPDATE tutorials SET status = \'" + _loc2_["tutorials"][_loc6_]["status"] + "\' WHERE id = " + _loc2_["tutorials"][_loc6_]["id"]);
               _loc6_++;
            }
         }
         if(_loc2_["gamelevels"])
         {
            _loc3_.push("UPDATE gamelevels SET stars_earned = \'0\', popup_shown = \'0\', unlock_tries = \'0\', bonusturns = \'0\';");
            _loc6_ = 0;
            while(_loc6_ < _loc2_["gamelevels"].length)
            {
               _loc3_.push("UPDATE gamelevels SET stars_earned = \'" + _loc2_["gamelevels"][_loc6_]["stars_earned"] + "\', popup_shown = \'" + _loc2_["gamelevels"][_loc6_]["popup_shown"] + "\', unlock_tries = \'" + _loc2_["gamelevels"][_loc6_]["unlock_tries"] + "\', bonusturns = \'" + _loc2_["gamelevels"][_loc6_]["bonusturns"] + "\' WHERE id = " + _loc2_["gamelevels"][_loc6_]["id"]);
               _loc6_++;
            }
         }
         if(_loc2_["gamecategories"])
         {
            _loc3_.push("UPDATE gamecategories SET active = \'0\', unlocked = \'0\', goal = \'0\', node_id = \'0\', reward_received = \'0\';");
            _loc6_ = 0;
            while(_loc6_ < _loc2_["gamecategories"].length)
            {
               _loc3_.push("UPDATE gamecategories SET active = \'" + _loc2_["gamecategories"][_loc6_]["active"] + "\', unlocked = \'" + _loc2_["gamecategories"][_loc6_]["unlocked"] + "\', goal = \'" + _loc2_["gamecategories"][_loc6_]["goal"] + "\', node_id = \'" + _loc2_["gamecategories"][_loc6_]["node_id"] + "\', reward_received = \'" + _loc2_["gamecategories"][_loc6_]["reward_received"] + "\' WHERE id = " + _loc2_["gamecategories"][_loc6_]["id"]);
               _loc6_++;
            }
         }
         if(_loc2_["gameboosts"])
         {
            _loc6_ = 0;
            while(_loc6_ < _loc2_["gameboosts"].length)
            {
               _loc3_.push("UPDATE gameboosts SET amount = \'" + _loc2_["gameboosts"][_loc6_]["amount"] + "\' WHERE id = " + _loc2_["gameboosts"][_loc6_]["id"]);
               _loc6_++;
            }
         }
         if(_loc2_["chatTypes"])
         {
            _loc3_.push("UPDATE chat_types SET active = active_default, is_available = \'0\', online_status = \'0\', online_status_list = online_status_list_default, relationship = relationship_default, gallery_unlocked = \'0\', like_1 = null, like_2 = null, like_3 = null, like_4 = null, like_5 = null;");
            _loc6_ = 0;
            while(_loc6_ < _loc2_["chatTypes"].length)
            {
               _loc3_.push("UPDATE chat_types SET active = \'" + _loc2_["chatTypes"][_loc6_]["active"] + "\', is_available = \'" + _loc2_["chatTypes"][_loc6_]["is_available"] + "\', online_status = \'" + _loc2_["chatTypes"][_loc6_]["online_status"] + "\', online_status_list = \'" + _loc2_["chatTypes"][_loc6_]["online_status_list"] + "\', relationship = \'" + _loc2_["chatTypes"][_loc6_]["relationship"] + "\', gallery_unlocked = \'" + _loc2_["chatTypes"][_loc6_]["gallery_unlocked"] + "\', like_1 = \'" + _loc2_["chatTypes"][_loc6_]["like_1"] + "\', like_2 = \'" + _loc2_["chatTypes"][_loc6_]["like_2"] + "\', like_3 = \'" + _loc2_["chatTypes"][_loc6_]["like_3"] + "\', like_4 = \'" + _loc2_["chatTypes"][_loc6_]["like_4"] + "\', like_5 = \'" + _loc2_["chatTypes"][_loc6_]["like_5"] + "\' WHERE id = " + _loc2_["chatTypes"][_loc6_]["id"]);
               _loc6_++;
            }
         }
         if(_loc2_["chapters"])
         {
            _loc3_.push("UPDATE chapters SET activationcode = null, activationcode_active = \'0\', is_active = is_active_default, online_status = \'0\';");
            _loc6_ = 0;
            while(_loc6_ < _loc2_["chapters"].length)
            {
               _loc3_.push("UPDATE chapters SET activationcode = \'" + _loc2_["chapters"][_loc6_]["activationcode"] + "\', activationcode_active = \'" + _loc2_["chapters"][_loc6_]["activationcode_active"] + "\', is_active = \'" + _loc2_["chapters"][_loc6_]["is_active"] + "\', online_status = \'" + _loc2_["chapters"][_loc6_]["online_status"] + "\' WHERE id = " + _loc2_["chapters"][_loc6_]["id"]);
               _loc6_++;
            }
         }
         if(_loc2_["nodes"])
         {
            _loc3_.push("UPDATE nodes SET status = \'closed\', sort = \'0\', date_start = null;");
            _loc6_ = 0;
            while(_loc6_ < _loc2_["nodes"].length)
            {
               _loc3_.push("UPDATE nodes SET status = \'" + _loc2_["nodes"][_loc6_]["status"] + "\', sort = \'" + _loc2_["nodes"][_loc6_]["sort"] + "\', date_start = \'" + _loc2_["nodes"][_loc6_]["date_start"] + "\' WHERE id = " + _loc2_["nodes"][_loc6_]["id"]);
               _loc6_++;
            }
         }
         if(_loc2_["media"])
         {
            _loc3_.push("DELETE FROM media;");
            _loc6_ = 0;
            while(_loc6_ < _loc2_["media"].length)
            {
               _loc3_.push("INSERT INTO media (id, kind, text_id, filename, chat_type_id, name_anruf, avatar_anruf, read) VALUES (\'" + _loc2_["media"][_loc6_]["id"] + "\', \'" + _loc2_["media"][_loc6_]["kind"] + "\', \'" + _loc2_["media"][_loc6_]["text_id"] + "\', \'" + _loc2_["media"][_loc6_]["filename"] + "\', \'" + _loc2_["media"][_loc6_]["chat_type_id"] + "\', \'" + _loc2_["media"][_loc6_]["name_anruf"] + "\', \'" + _loc2_["media"][_loc6_]["avatar_anruf"] + "\', \'" + _loc2_["media"][_loc6_]["read"] + "\')");
               _loc6_++;
            }
         }
         var _loc7_:Number = Number(_loc2_["settings"]["currency"]);
         var _loc8_:int = _loc2_["settings"]["has_premium"] == 1 ? 1 : 0;
         var _loc4_:int = _loc2_["settings"]["has_flatrate"] == 1 ? 1 : 0;
         var _loc5_:int = _loc2_["settings"]["has_heartflatrate"] == 1 ? 1 : 0;
         if(_loc8_ == 1 || _loc4_ == 1)
         {
            _loc3_.push("UPDATE galleries SET is_unlocked = 1");
         }
         _loc3_.push("UPDATE settings SET currency = \'" + _loc7_ + "\', premium = \'" + _loc8_ + "\', heart_flatrate = \'" + _loc5_ + "\', has_flatrate = \'" + _loc4_ + "\', node_sort = \'" + _loc2_["settings"]["node_sort"] + "\', current_day = \'" + _loc2_["settings"]["current_day"] + "\',current_chatkind = \'" + _loc2_["settings"]["current_chatkind"] + "\' ,activationcode = \'" + _loc2_["settings"]["activationcode"] + "\', abtest_id = \'" + _loc2_["settings"]["abtest_id"] + "\', appupdate_id = \'" + _loc2_["settings"]["appupdate_id"] + "\'");
         app.log("applySavegameStart. Transaction");
         app.db.transaction(_loc3_,applySavegameFinished,false,15);
      }
      
      private function applySavegameFinished(param1:Boolean) : void
      {
         app.log("applySavegameFinished");
         startUpdate(confirmFinished,{"success":param1},"savegames/confirm",false,false);
      }
      
      private function confirmFinished(param1:Object = null) : void
      {
         if(param1 != null && param1["success"] == false && param1["message"] != "")
         {
            app.showPopup(param1["message"]);
         }
         app.stopLoading();
         app.reload();
      }
      
      public function removeActiveCode(param1:Function) : void
      {
         app.log("removeActiveCode");
         cb_remove = param1;
         app.startLoading();
         startUpdate(removeActiveCodeFinished,{},"savegames/remove",false,false);
      }
      
      private function removeActiveCodeFinished(param1:Object = null) : void
      {
         if(param1 != null && param1["success"] == false && param1["message"] != "")
         {
            app.showPopup(param1["message"]);
         }
         app.stopLoading();
         if(cb_remove != null)
         {
            cb_remove(param1);
            cb_remove = null;
         }
      }
      
      public function getActiveCode(param1:Function) : void
      {
         app.log("getActiveCode");
         cb_active = param1;
         startUpdate(getActiveCodeFinished,{},"savegames/getactive",false,false);
      }
      
      private function getActiveCodeFinished(param1:Object = null) : void
      {
         if(param1 != null && param1["success"] == false && param1["message"] != "")
         {
         }
         if(cb_active != null)
         {
            cb_active(param1);
            cb_active = null;
         }
      }
      
      public function startUpdate(param1:Function, param2:Object = null, param3:String = null, param4:Boolean = false, param5:Boolean = false) : void
      {
         if(param3 == null)
         {
            param3 = "savegames/create";
         }
         con.sendRequest(param3,param2,param1,param4,param5);
      }
   }
}

