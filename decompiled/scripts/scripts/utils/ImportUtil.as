package utils
{
   import flash.events.SQLErrorEvent;
   import flash.events.SQLEvent;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   import starling.events.EventDispatcher;
   import utils.connection.external.Network;
   
   public class ImportUtil extends EventDispatcher
   {
      
      private static var _instance:ImportUtil;
      
      public static const IMPORT_START:String = "importStarted";
      
      public static const URL_IMPORT:String = "export/fetchData";
      
      private var app:App;
      
      public var con:Network;
      
      private var CURRENT_DB_VERSION:int = 21;
      
      private var currentLanguageToken:String = "de";
      
      private var currentDay:int = 0;
      
      private var maxDays:int = 9;
      
      public function ImportUtil()
      {
         super();
         app = App.getInstance();
         con = Network.getInstance();
      }
      
      public static function get instance() : ImportUtil
      {
         if(_instance == null)
         {
            _instance = new ImportUtil();
         }
         return _instance;
      }
      
      public function startImportNodes() : void
      {
         app.startLoading();
         currentDay = 0;
         currentLanguageToken = app.settingsModel.getLangugeString();
         app.gameStopped = true;
         app.contentImported = true;
         clearTimeout(app.nodesModel.nextNodesTimeout);
         dispatchEventWith("importStarted");
         fetchImportData();
      }
      
      private function fetchImportData() : void
      {
         currentDay++;
         app.setLoadingProgress("Tag " + currentDay + " von " + maxDays + "\n[Fetching data..]");
         var requestData:Object = {
            "day":currentDay,
            "language_token":currentLanguageToken
         };
         app.log("fetchImportData " + JSON.stringify(requestData));
         con.sendRequest("export/fetchData",requestData,importNodes,false,false);
      }
      
      private function importNodes(data:Object) : void
      {
         var node_status:String = null;
         var galleryloadstatus:String = null;
         var bgloadinit:int = 0;
         var bgloadstatus:String = null;
         if(data != null && data["con_error"] != null)
         {
            app.setLoadingProgress("Tag " + currentDay + " von " + maxDays + "\n[ERROR Fetching data... resetting]");
            setTimeout(importFinished,2500);
            return;
         }
         app.setLoadingProgress("Tag " + currentDay + " von " + maxDays + "\n[Processing data..]");
         var node_sort:int = 0;
         var i:int = 0;
         var j:int = 0;
         var stmts:Array = [];
         var languages:Array = app.settingsModel.getSupportedLanguages();
         if(currentDay == 1)
         {
            stmts.push("DELETE FROM links");
            stmts.push("DELETE FROM chapters");
            stmts.push("DELETE FROM nodes");
            stmts.push("DELETE FROM texts");
            stmts.push("DELETE FROM variables");
            stmts.push("DELETE FROM chat_types");
            stmts.push("DELETE FROM logs");
            stmts.push("DELETE FROM phonecalls");
            stmts.push("DELETE FROM chat_kinds");
            stmts.push("DELETE FROM media");
            stmts.push("DELETE FROM gamecategories");
            stmts.push("DELETE FROM gamelevels");
            stmts.push("DELETE FROM push_texts");
            stmts.push("DELETE FROM chapter_groups");
            stmts.push("DELETE FROM backgroundloads");
            stmts.push("DELETE FROM galleries");
            stmts.push("DELETE FROM notes");
            stmts.push("DELETE FROM reflinks");
            stmts.push("UPDATE gameboosts SET amount = 0 WHERE type = \'key\'");
            stmts.push("UPDATE gameboosts SET amount = 0 WHERE type = \'block\'");
            stmts.push("UPDATE gameboosts SET amount = 0 WHERE type = \'bomb\'");
            stmts.push("UPDATE tutorials SET status = 0");
            if(data["chat_types"] != null)
            {
               i = 0;
               while(i < data["chat_types"].length)
               {
                  if(data["chat_types"][i]["active"] == 1)
                  {
                     data["chat_types"][i]["default"] = 1;
                  }
                  else
                  {
                     data["chat_types"][i]["default"] = 0;
                  }
                  stmts.push("INSERT INTO chat_types (id, is_groupchat, name, color_groupchat, username_left, username_right, atlas, active, active_default, default_type, payload, relationship, relationship_default, description, securechat, avatar, chatlist_show, online_status, online_status_default, offline_text, offline_text_default, online_status_list, online_status_list_default, gallery_group_id, has_like, note, note_default) VALUES (" + data["chat_types"][i]["id"] + ", " + data["chat_types"][i]["is_groupchat"] + ", \'" + data["chat_types"][i]["name"] + "\', \'" + data["chat_types"][i]["color_groupchat"] + "\', \'" + data["chat_types"][i]["username_left"] + "\', \'" + data["chat_types"][i]["username_right"] + "\', \'" + data["chat_types"][i]["atlas"] + "\', \'" + data["chat_types"][i]["active"] + "\', \'" + data["chat_types"][i]["active"] + "\', \'" + data["chat_types"][i]["default"] + "\', \'" + JSON.stringify(data["chat_types"][i]["payload"]) + "\', " + data["chat_types"][i]["relationship"] + ", " + data["chat_types"][i]["relationship"] + ", \'" + data["chat_types"][i]["description"] + "\', " + data["chat_types"][i]["securechat"] + ", \'" + data["chat_types"][i]["avatar"] + "\', " + data["chat_types"][i]["chatlist_show"] + ", " + data["chat_types"][i]["online_status"] + ", " + data["chat_types"][i]["online_status"] + ", \'" + data["chat_types"][i]["offline_text"] + "\', \'" + data["chat_types"][i]["offline_text"] + "\', 0, 0, " + data["chat_types"][i]["gallery_group_id"] + ", " + data["chat_types"][i]["has_like"] + ", \'" + data["chat_types"][i]["note"] + "\', \'" + data["chat_types"][i]["note"] + "\')");
                  i++;
               }
            }
            if(data["chat_kinds"] != null)
            {
               i = 0;
               while(i < data["chat_kinds"].length)
               {
                  if(data["chat_kinds"][i]["active"] == 1)
                  {
                     data["chat_kinds"][i]["default"] = 1;
                  }
                  else
                  {
                     data["chat_kinds"][i]["default"] = 0;
                  }
                  stmts.push("INSERT INTO chat_kinds (id, username_left, username_right, text_id) VALUES (" + data["chat_kinds"][i]["id"] + ", \'" + data["chat_kinds"][i]["username_left"] + "\', \'" + data["chat_kinds"][i]["username_right"] + "\', \'" + data["chat_kinds"][i]["fadetext"] + "\')");
                  i++;
               }
            }
            if(data["variables"] != null)
            {
               i = 0;
               while(i < data["variables"].length)
               {
                  stmts.push("INSERT INTO variables (id, type, name, value) VALUES (" + data["variables"][i]["id"] + ", \'" + data["variables"][i]["type"] + "\', \'" + data["variables"][i]["name"] + "\', \'" + data["variables"][i]["value"] + "\')");
                  i++;
               }
            }
            if(data["links"] != null)
            {
               i = 0;
               while(i < data["links"].length)
               {
                  stmts.push("INSERT INTO links (id, text_id, chat_type_id, link_url, read, text_smiley, text_smileycount, is_premium) VALUES (" + data["links"][i]["id"] + ", \'" + data["links"][i]["text_id"] + "\', \'" + data["links"][i]["chat_type_id"] + "\', \'" + data["links"][i]["link_url"] + "\', 0, \'" + data["links"][i]["text_smiley"] + "\', \'" + data["links"][i]["text_smileycount"] + "\', \'" + data["links"][i]["premium"] + "\')");
                  i++;
               }
            }
            if(data["notes"] != null)
            {
               i = 0;
               while(i < data["notes"].length)
               {
                  stmts.push("INSERT INTO notes (id, text_id, chat_type_id, filename, read, text_smiley, text_smileycount, is_premium) VALUES (" + data["notes"][i]["id"] + ", \'" + data["notes"][i]["text_id"] + "\', \'" + data["notes"][i]["chat_type_id"] + "\', \'" + data["notes"][i]["filename"] + "\', 0, \'" + data["notes"][i]["text_smiley"] + "\', \'" + data["notes"][i]["text_smileycount"] + "\', \'" + data["notes"][i]["premium"] + "\')");
                  i++;
               }
            }
            if(data["chapter_groups"] != null)
            {
               i = 0;
               while(i < data["chapter_groups"].length)
               {
                  stmts.push("INSERT INTO chapter_groups (id, next_chapter_id) VALUES (" + data["chapter_groups"][i]["id"] + ", " + data["chapter_groups"][i]["next_chapter_id"] + ")");
                  i++;
               }
            }
            if(data["gamecategories"] != null)
            {
               i = 0;
               while(i < data["gamecategories"].length)
               {
                  stmts.push("INSERT INTO gamecategories (id, name, type, unlocked, cost_skip, reward_end_value, reward_end_type, boost_activation) VALUES (" + data["gamecategories"][i]["id"] + ", \'" + data["gamecategories"][i]["name"] + "\', \'" + data["gamecategories"][i]["type"] + "\', 0, \'" + data["gamecategories"][i]["cost_skip"] + "\', \'" + data["gamecategories"][i]["reward_end_value"] + "\', \'" + data["gamecategories"][i]["reward_end_type"] + "\', \'" + data["gamecategories"][i]["boost_activation"] + "\')");
                  i++;
               }
            }
            if(data["push_texts"] != null)
            {
               i = 0;
               while(i < data["push_texts"].length)
               {
                  stmts.push("INSERT INTO push_texts (id, title_token, text_token, gamecategory_id, target_time, time_intervall) VALUES (" + data["push_texts"][i]["id"] + ", \'" + data["push_texts"][i]["title_token"] + "\', \'" + data["push_texts"][i]["text_token"] + "\', \'" + data["push_texts"][i]["gamecategory_id"] + "\', \'" + data["push_texts"][i]["target_time"] + "\', \'" + data["push_texts"][i]["time_intervall"] + "\')");
                  i++;
               }
            }
            if(data["gamelevels"] != null)
            {
               i = 0;
               while(i < data["gamelevels"].length)
               {
                  stmts.push("INSERT INTO gamelevels (id, category_id, turns_max, stars_needed, stars_max, playingfield, colors, goals, blocks, extrablocks, sort, stars_pct, boost_activation, tresor_rewards, popup_image, popup_content, difficulty) VALUES (" + data["gamelevels"][i]["id"] + ", " + data["gamelevels"][i]["category_id"] + ", \'" + data["gamelevels"][i]["turns_max"] + "\', " + data["gamelevels"][i]["stars_needed"] + ", " + data["gamelevels"][i]["stars_max"] + ", \'" + data["gamelevels"][i]["playingfield"] + "\', \'" + data["gamelevels"][i]["colors"] + "\', \'" + data["gamelevels"][i]["goals"] + "\', \'" + data["gamelevels"][i]["blocks"] + "\', \'" + data["gamelevels"][i]["extrablocks"] + "\', " + data["gamelevels"][i]["sort"] + ", \'" + data["gamelevels"][i]["stars_pct"] + "\', \'" + data["gamelevels"][i]["boost_activation"] + "\', \'" + data["gamelevels"][i]["tresor_rewards"] + "\', \'" + data["gamelevels"][i]["popup_image"] + "\', \'" + data["gamelevels"][i]["popup_content"] + "\', \'" + data["gamelevels"][i]["difficulty"] + "\')");
                  i++;
               }
            }
            if(data["galleries"] != null)
            {
               for(i = 0; i < data["galleries"].length; )
               {
                  if(data["galleries"][i]["translated"] == 0)
                  {
                     galleryloadstatus = "notloaded";
                     stmts.push("INSERT INTO galleries (gallery_id, gallery_group_id, title, description, is_available, is_unlocked, filepath, filename, is_available_default, is_unlocked_default, status, filetype, filesize, lang, filename_preview, status_preview, loadtries_preview, filename_preview, status_preview, loadtries_preview, sort, is_premium) VALUES (" + data["galleries"][i]["id"] + ", " + data["galleries"][i]["gallery_group_id"] + ", \'" + data["galleries"][i]["title"] + "\', \'" + data["galleries"][i]["description"] + "\', " + data["galleries"][i]["is_available"] + ", " + data["galleries"][i]["is_unlocked"] + ", \'" + data["galleries"][i]["filepath"] + "\', \'" + data["galleries"][i]["filename"] + "\', " + data["galleries"][i]["is_available"] + ", " + data["galleries"][i]["is_unlocked"] + ", \'" + galleryloadstatus + "\', \'" + data["galleries"][i]["filetype"] + "\', \'" + data["galleries"][i]["filesize"] + "\', \'default\', \'" + data["galleries"][i]["filename_preview"] + "\', \'" + galleryloadstatus + "\', \'0\', \'" + data["galleries"][i]["filename_preview_premium"] + "\', \'" + galleryloadstatus + "\', \'0\', \'" + data["galleries"][i]["sort"] + "\', \'" + data["galleries"][i]["premium"] + "\')");
                  }
                  i++;
               }
               for(j = 0; j < languages.length; )
               {
                  for(i = 0; i < data["galleries"].length; )
                  {
                     if(data["galleries"][i]["translated"] != 0)
                     {
                        galleryloadstatus = "notloaded";
                        stmts.push("INSERT INTO galleries (gallery_id, gallery_group_id, title, description, is_available, is_unlocked, filepath, filename, is_available_default, is_unlocked_default, status, filetype, filesize, lang, filename_preview, status_preview, loadtries_preview, filename_preview, status_preview, loadtries_preview, is_premium) VALUES (" + data["galleries"][i]["id"] + ", " + data["galleries"][i]["gallery_group_id"] + ", \'" + data["galleries"][i]["title"] + "\', \'" + data["galleries"][i]["description"] + "\', " + data["galleries"][i]["is_available"] + ", " + data["galleries"][i]["is_unlocked"] + ", \'" + data["galleries"][i]["filepath"] + "\', \'" + data["galleries"][i]["filename"] + "\', " + data["galleries"][i]["is_available"] + ", " + data["galleries"][i]["is_unlocked"] + ", \'" + galleryloadstatus + "\', \'" + data["galleries"][i]["filetype"] + "\', \'" + data["galleries"][i]["filesize"] + "\', \'" + languages[j]["lang"] + "\', \'" + data["galleries"][i]["filename_preview"] + "\', \'" + galleryloadstatus + "\', \'0\', \'" + data["galleries"][i]["filename_preview_premium"] + "\', \'" + galleryloadstatus + "\', \'0\', \'" + data["galleries"][i]["premium"] + "\')");
                     }
                     i++;
                  }
                  j++;
               }
            }
         }
         if(data["backgroundloads"] != null)
         {
            for(i = 0; i < data["backgroundloads"].length; )
            {
               if(data["backgroundloads"][i]["translated"] == 0)
               {
                  bgloadinit = 0;
                  bgloadstatus = bgloadinit ? "loaded" : "notloaded";
                  stmts.push("INSERT INTO backgroundloads (day, filetype, filename, filesize, status, translated, init, lang, gender, languages) VALUES (" + data["backgroundloads"][i]["day"] + ", \'" + data["backgroundloads"][i]["filetype"] + "\', \'" + data["backgroundloads"][i]["filename"] + "\', \'" + data["backgroundloads"][i]["filesize"] + "\', \'" + bgloadstatus + "\', " + data["backgroundloads"][i]["translated"] + ", " + bgloadinit + ", \'default\', \'" + data["backgroundloads"][i]["gender"] + "\', \'" + data["backgroundloads"][i]["languages"] + "\')");
               }
               i++;
            }
            for(j = 0; j < languages.length; )
            {
               for(i = 0; i < data["backgroundloads"].length; )
               {
                  if(!(data["backgroundloads"][i]["languages"] != null && data["backgroundloads"][i]["languages"] != "null" && data["backgroundloads"][i]["languages"] != "" && data["backgroundloads"][i]["languages"].indexOf(languages[j]["lang"]) < 0))
                  {
                     if(data["backgroundloads"][i]["translated"] != 0)
                     {
                        bgloadinit = 0;
                        bgloadstatus = bgloadinit ? "loaded" : "notloaded";
                        stmts.push("INSERT INTO backgroundloads (day, filetype, filename, filesize, status, translated, init, lang, gender) VALUES (" + data["backgroundloads"][i]["day"] + ", \'" + data["backgroundloads"][i]["filetype"] + "\', \'" + data["backgroundloads"][i]["filename"] + "\', \'" + data["backgroundloads"][i]["filesize"] + "\', \'" + bgloadstatus + "\', " + data["backgroundloads"][i]["translated"] + ", " + bgloadinit + ", \'" + languages[j]["lang"] + "\', \'" + data["backgroundloads"][i]["gender"] + "\')");
                     }
                  }
                  i++;
               }
               j++;
            }
         }
         if(data["chapters"] != null)
         {
            i = 0;
            while(i < data["chapters"].length)
            {
               if(data["chapters"][i]["activationcode"] == null || data["chapters"][i]["activationcode"] == "")
               {
                  data["chapters"][i]["activationcode"] = null;
                  data["chapters"][i]["is_active"] = 1;
               }
               else
               {
                  data["chapters"][i]["is_active"] = 0;
               }
               stmts.push("INSERT INTO chapters (chapter_group_id, individuelles_angebot, chapter_id, sort, day, start, activationcode, activationcode_active, is_active, is_active_default, chat_kind_id, online_status, chat_type_id, time_start) VALUES (" + data["chapters"][i]["chapter_group_id"] + ", " + data["chapters"][i]["individuelles_angebot"] + ", " + data["chapters"][i]["id"] + ", " + data["chapters"][i]["sort"] + ", \'" + data["chapters"][i]["day"] + "\', \'" + data["chapters"][i]["is_start"] + "\', \'" + data["chapters"][i]["activationcode"] + "\', 0, " + data["chapters"][i]["is_active"] + ", " + data["chapters"][i]["is_active"] + ", " + data["chapters"][i]["chat_kind_id"] + ", " + data["chapters"][i]["online_status"] + ", " + data["chapters"][i]["chat_type_id"] + ", \'" + data["chapters"][i]["time_start"] + "\')");
               i++;
            }
         }
         if(data["texts"] != null)
         {
            i = 0;
            while(i < data["texts"].length)
            {
               stmts.push("INSERT INTO texts (id, identifier, language, text, modified) VALUES (\'" + data["texts"][i]["id"] + "\', \'" + data["texts"][i]["identifier"] + "\', \'" + data["texts"][i]["language"] + "\', \'" + data["texts"][i]["text"] + "\', CURRENT_TIMESTAMP)");
               i++;
            }
         }
         if(data["nodes"] != null)
         {
            i = 0;
            while(i < data["nodes"].length)
            {
               if(data["nodes"][i]["payload"]["is_chapterstart"] == 1 && data["nodes"][i]["payload"]["is_start"] == 1)
               {
                  node_status = "start";
                  node_sort = 1;
                  stmts.push("UPDATE chat_types SET active = 1, active_default = 1, is_available = 1, online_status_list = 1, online_status_list_default = 1, online_status = 1, online_status_list = 1 WHERE id = " + data["nodes"][i]["chat_type_id"]);
                  stmts.push("UPDATE settings SET current_day = " + data["nodes"][i]["day"]);
               }
               else
               {
                  node_status = "closed";
                  node_sort = 0;
               }
               stmts.push("INSERT INTO nodes (id, chapter_id, chat_type_id, type, type_default, payload, status, sort, date_start, date_delay, read, day, modified) VALUES (" + data["nodes"][i]["id"] + ", \'" + data["nodes"][i]["chapter_id"] + "\', " + data["nodes"][i]["chat_type_id"] + ", \'" + data["nodes"][i]["type"] + "\', \'" + data["nodes"][i]["type"] + "\', \'" + JSON.stringify(data["nodes"][i]["payload"]) + "\', \'" + node_status + "\', " + node_sort + ", -1, -1, 0, " + data["nodes"][i]["day"] + ", CURRENT_TIMESTAMP)");
               i++;
            }
         }
         stmts.push("UPDATE settings SET version = " + CURRENT_DB_VERSION + ", node_time = \'\', premium = 0, writingspeed = \'normal\', username = \'\', genderchoice = 0, galleryflat = 0, start_offer_start = 0, minigame_latestresult = \'\', phonecall_speaker = 1, dicegame_active = 0, dicegame_playerpos = 1, activationcode_call = null, puzzleriddle = null, heart_flatrate = 0, skip_delays = 0, payment_offer_start = 0, payment_offer_time = 0, payment_offer_amount = 0, language = \'\', share_heart_whatsapp_reward = 0, share_heart_whatsapp_finished = 0, share_heart_reward = 0, share_heart_finished = 0, ad_double_rewards = 0, timeout_settings = 300, timeout_lifecd = 60, moerder_choice_latest = 0, moerder_choice_active = 0, moerder_tipp_costs_4 = 0, moerder_tipp_costs_5 = 0, moerder_tipp_costs_6 = 0, moerder_tipp_current = \'\', has_flatrate = 0, inapp_offer_start = 0, inapp_offer_price = \'\', inapp_offer_amount = 0, inapp_offer_time = 0, inapp_offer_bought = 0, lifes_cd = 0, latest_ad = 0, latest_adtype = \'\', ads_vungle_active = 0, ads_adcolony_active = 0, ads_admob_active = 0, ads_time_between = 0, game_playing = 0, block_unlock_cost = 2, turns_buy_amount = 0, turns_buy_price = 0, lifes_max = 0, lifes = 0, current_chatkind = 0, premium_currency_init = 0, currency = 0, app_id = \'\', node_sort = 1, localtime = -1, sound = 1, app_init = 0, push_id = \'\', push_auth = \'\', activationcode = \'\'");
         app.db.transaction(stmts,importNodesFinish,false,15);
      }
      
      private function importNodesFinish(success:Boolean = true) : void
      {
         if(currentDay >= maxDays)
         {
            return importFinished();
         }
         fetchImportData();
      }
      
      private function importFinished() : void
      {
         app.db.con.addEventListener("compact",onCompactFinished);
         app.db.con.addEventListener("error",onCompactError);
         app.db.con.compact();
      }
      
      private function onCompactFinished(evt:SQLEvent) : void
      {
         app.db.con.removeEventListener("compact",onCompactFinished);
         app.stopLoading();
         app.reload();
      }
      
      private function onCompactError(evt:SQLErrorEvent) : void
      {
         app.db.con.removeEventListener("error",onCompactError);
      }
   }
}

