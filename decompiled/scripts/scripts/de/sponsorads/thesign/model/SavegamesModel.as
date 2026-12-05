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
      
      public function init(data:Array) : void
      {
         dispatchEventWith("modelWasInitiated");
      }
      
      public function onExecFinish(id:int = 0) : void
      {
         dispatchEventWith("modelWasUpdated");
      }
      
      public function saveGame(cb:Function = null) : void
      {
         var i:int = 0;
         cb_save = cb;
         app.startLoading("white");
         app.log("saveGame. START");
         var savegameData:Object = {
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
               "db_version":36,
               "app_version":"1.6.0",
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
         for(i = 0; i < app.variablesModel.variables.length; )
         {
            if(app.variablesModel.variables[i].value != app.variablesModel.variables[i].value_default)
            {
               savegameData.variables.push({
                  "id":app.variablesModel.variables[i].id,
                  "value":app.variablesModel.variables[i].value
               });
            }
            i++;
         }
         for(i = 0; i < app.tutorialsModel.tutorials.length; )
         {
            if(app.tutorialsModel.tutorials[i].status > 0)
            {
               savegameData.tutorials.push({
                  "id":app.tutorialsModel.tutorials[i].id,
                  "status":app.tutorialsModel.tutorials[i].status
               });
            }
            i++;
         }
         for(i = 0; i < app.gamelevelsModel.levels.length; )
         {
            if(app.gamelevelsModel.levels[i].stars_earned > 0 || app.gamelevelsModel.levels[i].bonusturns > 0)
            {
               savegameData.gamelevels.push({
                  "id":app.gamelevelsModel.levels[i].id,
                  "stars_earned":app.gamelevelsModel.levels[i].stars_earned,
                  "popup_shown":app.gamelevelsModel.levels[i].popup_shown,
                  "unlock_tries":app.gamelevelsModel.levels[i].unlock_tries,
                  "bonusturns":app.gamelevelsModel.levels[i].bonusturns
               });
            }
            i++;
         }
         for(i = 0; i < app.gamecategoriesModel.categories.length; )
         {
            if(app.gamecategoriesModel.categories[i].unlocked > 0 || app.gamecategoriesModel.categories[i].reward_received > 0)
            {
               savegameData.gamecategories.push({
                  "id":app.gamecategoriesModel.categories[i].id,
                  "active":app.gamecategoriesModel.categories[i].active,
                  "unlocked":app.gamecategoriesModel.categories[i].unlocked,
                  "goal":app.gamecategoriesModel.categories[i].goal,
                  "node_id":app.gamecategoriesModel.categories[i].node_id,
                  "reward_received":app.gamecategoriesModel.categories[i].reward_received
               });
            }
            i++;
         }
         for(i = 0; i < app.gameboostsModel.boosts.length; )
         {
            savegameData.gameboosts.push({
               "id":app.gameboostsModel.boosts[i].id,
               "amount":app.gameboostsModel.boosts[i].amount
            });
            i++;
         }
         for(i = 0; i < app.chatTypesModel.chatTypes.length; )
         {
            savegameData.chatTypes.push({
               "id":app.chatTypesModel.chatTypes[i].id,
               "active":app.chatTypesModel.chatTypes[i].active,
               "is_available":app.chatTypesModel.chatTypes[i].is_available,
               "online_status":app.chatTypesModel.chatTypes[i].online_status,
               "online_status_list":app.chatTypesModel.chatTypes[i].online_status_list,
               "relationship":app.chatTypesModel.chatTypes[i].relationship,
               "gallery_unlocked":app.chatTypesModel.chatTypes[i].gallery_unlocked,
               "like_1":app.chatTypesModel.chatTypes[i].like_1,
               "like_2":app.chatTypesModel.chatTypes[i].like_2,
               "like_3":app.chatTypesModel.chatTypes[i].like_3,
               "like_4":app.chatTypesModel.chatTypes[i].like_4,
               "like_5":app.chatTypesModel.chatTypes[i].like_5
            });
            i++;
         }
         for(i = 0; i < app.chaptersModel.chapters.length; )
         {
            savegameData.chapters.push({
               "id":app.chaptersModel.chapters[i].id,
               "activationcode":app.chaptersModel.chapters[i].activationcode,
               "activationcode_active":app.chaptersModel.chapters[i].activationcode_active,
               "is_active":app.chaptersModel.chapters[i].is_active,
               "online_status":app.chaptersModel.chapters[i].online_status
            });
            i++;
         }
         for(i = 0; i < app.nodesModel.nodes.length; )
         {
            if(app.nodesModel.nodes[i].status != "closed")
            {
               savegameData.nodes.push({
                  "id":app.nodesModel.nodes[i].id,
                  "status":app.nodesModel.nodes[i].status,
                  "sort":app.nodesModel.nodes[i].sort,
                  "date_start":app.nodesModel.nodes[i].date_start
               });
            }
            i++;
         }
         for(i = 0; i < app.mediaModel.media.length; )
         {
            savegameData.media.push({
               "id":app.mediaModel.media[i].id,
               "kind":app.mediaModel.media[i].kind,
               "text_id":app.mediaModel.media[i].text_id,
               "filename":app.mediaModel.media[i].filename,
               "chat_type_id":app.mediaModel.media[i].chat_type_id,
               "name_anruf":app.mediaModel.media[i].name_anruf,
               "avatar_anruf":app.mediaModel.media[i].avatar_anruf,
               "read":app.mediaModel.media[i].read
            });
            i++;
         }
         app.log("saveGame. Send");
         startUpdate(saveGamefinished,{"savegame_data":savegameData},"savegames/create",false,false);
      }
      
      private function saveGamefinished(data:Object) : void
      {
         if(data != null && data["success"] == false && data["message"] != "")
         {
            app.showPopup(data["message"]);
         }
         app.stopLoading();
         app.log("saveGame. FINISHED");
         app.log("saveGame. " + JSON.stringify(data));
         if(cb_save != null)
         {
            cb_save(data);
            cb_save = null;
         }
      }
      
      public function applySavegame(code:String, cb:Function) : void
      {
         cb_apply = cb;
         app.startLoading();
         app.log("applySavegame. LOAD " + code);
         startUpdate(applySavegameStart,{
            "savegame_token":code,
            "language":app.settingsModel.getLangugeString()
         },"savegames/apply",false,false);
      }
      
      private function applySavegameStart(data:Object) : void
      {
         var savegame:Object = null;
         var i:int = 0;
         app.log("applySavegameStart. START. " + JSON.stringify(data));
         if(cb_apply != null)
         {
            cb_apply(data);
            cb_apply = null;
         }
         if(data != null && data["success"] == false && data["message"] != "")
         {
            app.stopLoading();
            app.showPopup(app.langModel.getLang(data["message"]));
            return;
         }
         savegame = data["savegame_data"];
         if(savegame == null)
         {
            app.stopLoading();
            app.showPopup(app.langModel.getLang("Spielstand konnte nicht gefunden werden"));
            app.log("applySavegameStart. savegame not found");
            return;
         }
         var stmts:Array = [];
         if(savegame["variables"])
         {
            stmts.push("UPDATE variables SET value = value_default;");
            for(i = 0; i < savegame["variables"].length; )
            {
               stmts.push("UPDATE variables SET value = \'" + savegame["variables"][i]["value"] + "\' WHERE id = " + savegame["variables"][i]["id"]);
               i++;
            }
         }
         if(savegame["tutorials"])
         {
            for(i = 0; i < savegame["tutorials"].length; )
            {
               stmts.push("UPDATE tutorials SET status = \'" + savegame["tutorials"][i]["status"] + "\' WHERE id = " + savegame["tutorials"][i]["id"]);
               i++;
            }
         }
         if(savegame["gamelevels"])
         {
            stmts.push("UPDATE gamelevels SET stars_earned = \'0\', popup_shown = \'0\', unlock_tries = \'0\', bonusturns = \'0\';");
            for(i = 0; i < savegame["gamelevels"].length; )
            {
               stmts.push("UPDATE gamelevels SET stars_earned = \'" + savegame["gamelevels"][i]["stars_earned"] + "\', popup_shown = \'" + savegame["gamelevels"][i]["popup_shown"] + "\', unlock_tries = \'" + savegame["gamelevels"][i]["unlock_tries"] + "\', bonusturns = \'" + savegame["gamelevels"][i]["bonusturns"] + "\' WHERE id = " + savegame["gamelevels"][i]["id"]);
               i++;
            }
         }
         if(savegame["gamecategories"])
         {
            stmts.push("UPDATE gamecategories SET active = \'0\', unlocked = \'0\', goal = \'0\', node_id = \'0\', reward_received = \'0\';");
            for(i = 0; i < savegame["gamecategories"].length; )
            {
               stmts.push("UPDATE gamecategories SET active = \'" + savegame["gamecategories"][i]["active"] + "\', unlocked = \'" + savegame["gamecategories"][i]["unlocked"] + "\', goal = \'" + savegame["gamecategories"][i]["goal"] + "\', node_id = \'" + savegame["gamecategories"][i]["node_id"] + "\', reward_received = \'" + savegame["gamecategories"][i]["reward_received"] + "\' WHERE id = " + savegame["gamecategories"][i]["id"]);
               i++;
            }
         }
         if(savegame["gameboosts"])
         {
            for(i = 0; i < savegame["gameboosts"].length; )
            {
               stmts.push("UPDATE gameboosts SET amount = \'" + savegame["gameboosts"][i]["amount"] + "\' WHERE id = " + savegame["gameboosts"][i]["id"]);
               i++;
            }
         }
         if(savegame["chatTypes"])
         {
            stmts.push("UPDATE chat_types SET active = active_default, is_available = \'0\', online_status = \'0\', online_status_list = online_status_list_default, relationship = relationship_default, gallery_unlocked = \'0\', like_1 = null, like_2 = null, like_3 = null, like_4 = null, like_5 = null;");
            for(i = 0; i < savegame["chatTypes"].length; )
            {
               stmts.push("UPDATE chat_types SET active = \'" + savegame["chatTypes"][i]["active"] + "\', is_available = \'" + savegame["chatTypes"][i]["is_available"] + "\', online_status = \'" + savegame["chatTypes"][i]["online_status"] + "\', online_status_list = \'" + savegame["chatTypes"][i]["online_status_list"] + "\', relationship = \'" + savegame["chatTypes"][i]["relationship"] + "\', gallery_unlocked = \'" + savegame["chatTypes"][i]["gallery_unlocked"] + "\', like_1 = \'" + savegame["chatTypes"][i]["like_1"] + "\', like_2 = \'" + savegame["chatTypes"][i]["like_2"] + "\', like_3 = \'" + savegame["chatTypes"][i]["like_3"] + "\', like_4 = \'" + savegame["chatTypes"][i]["like_4"] + "\', like_5 = \'" + savegame["chatTypes"][i]["like_5"] + "\' WHERE id = " + savegame["chatTypes"][i]["id"]);
               i++;
            }
         }
         if(savegame["chapters"])
         {
            stmts.push("UPDATE chapters SET activationcode = null, activationcode_active = \'0\', is_active = is_active_default, online_status = \'0\';");
            for(i = 0; i < savegame["chapters"].length; )
            {
               stmts.push("UPDATE chapters SET activationcode = \'" + savegame["chapters"][i]["activationcode"] + "\', activationcode_active = \'" + savegame["chapters"][i]["activationcode_active"] + "\', is_active = \'" + savegame["chapters"][i]["is_active"] + "\', online_status = \'" + savegame["chapters"][i]["online_status"] + "\' WHERE id = " + savegame["chapters"][i]["id"]);
               i++;
            }
         }
         if(savegame["nodes"])
         {
            stmts.push("UPDATE nodes SET status = \'closed\', sort = \'0\', date_start = null;");
            for(i = 0; i < savegame["nodes"].length; )
            {
               stmts.push("UPDATE nodes SET status = \'" + savegame["nodes"][i]["status"] + "\', sort = \'" + savegame["nodes"][i]["sort"] + "\', date_start = \'" + savegame["nodes"][i]["date_start"] + "\' WHERE id = " + savegame["nodes"][i]["id"]);
               i++;
            }
         }
         if(savegame["media"])
         {
            stmts.push("DELETE FROM media;");
            for(i = 0; i < savegame["media"].length; )
            {
               stmts.push("INSERT INTO media (id, kind, text_id, filename, chat_type_id, name_anruf, avatar_anruf, read) VALUES (\'" + savegame["media"][i]["id"] + "\', \'" + savegame["media"][i]["kind"] + "\', \'" + savegame["media"][i]["text_id"] + "\', \'" + savegame["media"][i]["filename"] + "\', \'" + savegame["media"][i]["chat_type_id"] + "\', \'" + savegame["media"][i]["name_anruf"] + "\', \'" + savegame["media"][i]["avatar_anruf"] + "\', \'" + savegame["media"][i]["read"] + "\')");
               i++;
            }
         }
         var currency:Number = Number(savegame["settings"]["currency"]);
         var has_premium:int = savegame["settings"]["has_premium"] == 1 ? 1 : 0;
         var has_flatrate:int = savegame["settings"]["has_flatrate"] == 1 ? 1 : 0;
         var has_heartflatrate:int = savegame["settings"]["has_heartflatrate"] == 1 ? 1 : 0;
         if(has_premium == 1 || has_flatrate == 1)
         {
            stmts.push("UPDATE galleries SET is_unlocked = 1");
         }
         stmts.push("UPDATE settings SET currency = \'" + currency + "\', premium = \'" + has_premium + "\', heart_flatrate = \'" + has_heartflatrate + "\', has_flatrate = \'" + has_flatrate + "\', node_sort = \'" + savegame["settings"]["node_sort"] + "\', current_day = \'" + savegame["settings"]["current_day"] + "\',current_chatkind = \'" + savegame["settings"]["current_chatkind"] + "\' ,activationcode = \'" + savegame["settings"]["activationcode"] + "\', abtest_id = \'" + savegame["settings"]["abtest_id"] + "\', appupdate_id = \'" + savegame["settings"]["appupdate_id"] + "\'");
         app.log("applySavegameStart. Transaction");
         app.db.transaction(stmts,applySavegameFinished,false,15);
      }
      
      private function applySavegameFinished(success:Boolean) : void
      {
         app.log("applySavegameFinished");
         startUpdate(confirmFinished,{"success":success},"savegames/confirm",false,false);
      }
      
      private function confirmFinished(data:Object = null) : void
      {
         if(data != null && data["success"] == false && data["message"] != "")
         {
            app.showPopup(data["message"]);
         }
         app.stopLoading();
         app.reload();
      }
      
      public function removeActiveCode(cb:Function) : void
      {
         app.log("removeActiveCode");
         cb_remove = cb;
         app.startLoading();
         startUpdate(removeActiveCodeFinished,{},"savegames/remove",false,false);
      }
      
      private function removeActiveCodeFinished(data:Object = null) : void
      {
         if(data != null && data["success"] == false && data["message"] != "")
         {
            app.showPopup(data["message"]);
         }
         app.stopLoading();
         if(cb_remove != null)
         {
            cb_remove(data);
            cb_remove = null;
         }
      }
      
      public function getActiveCode(cb:Function) : void
      {
         app.log("getActiveCode");
         cb_active = cb;
         startUpdate(getActiveCodeFinished,{},"savegames/getactive",false,false);
      }
      
      private function getActiveCodeFinished(data:Object = null) : void
      {
         if(data != null && data["success"] == false && data["message"] != "")
         {
         }
         if(cb_active != null)
         {
            cb_active(data);
            cb_active = null;
         }
      }
      
      public function startUpdate(callback:Function, data:Object = null, url:String = null, showLoader:Boolean = false, showError:Boolean = false) : void
      {
         if(url == null)
         {
            url = "savegames/create";
         }
         con.sendRequest(url,data,callback,showLoader,showError);
      }
   }
}

