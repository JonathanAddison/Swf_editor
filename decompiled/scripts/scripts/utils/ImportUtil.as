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
         currentDay = currentDay + 1;
         app.setLoadingProgress("Tag " + currentDay + " von " + maxDays + "\n[Fetching data..]");
         var _loc1_:Object = {
            "day":currentDay,
            "language_token":currentLanguageToken
         };
         app.log("fetchImportData " + JSON.stringify(_loc1_));
         con.sendRequest("export/fetchData",_loc1_,importNodes,false,false);
      }
      
      private function importNodes(param1:Object) : void
      {
         var _loc5_:String = null;
         var _loc3_:String = null;
         var _loc10_:int = 0;
         var _loc4_:String = null;
         if(param1 != null && param1["con_error"] != null)
         {
            app.setLoadingProgress("Tag " + currentDay + " von " + maxDays + "\n[ERROR Fetching data... resetting]");
            setTimeout(importFinished,2500);
            return;
         }
         app.setLoadingProgress("Tag " + currentDay + " von " + maxDays + "\n[Processing data..]");
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc2_:Array = [];
         var _loc6_:Array = app.settingsModel.getSupportedLanguages();
         if(currentDay == 1)
         {
            _loc2_.push("DELETE FROM links");
            _loc2_.push("DELETE FROM chapters");
            _loc2_.push("DELETE FROM nodes");
            _loc2_.push("DELETE FROM texts");
            _loc2_.push("DELETE FROM variables");
            _loc2_.push("DELETE FROM chat_types");
            _loc2_.push("DELETE FROM logs");
            _loc2_.push("DELETE FROM phonecalls");
            _loc2_.push("DELETE FROM chat_kinds");
            _loc2_.push("DELETE FROM media");
            _loc2_.push("DELETE FROM gamecategories");
            _loc2_.push("DELETE FROM gamelevels");
            _loc2_.push("DELETE FROM push_texts");
            _loc2_.push("DELETE FROM chapter_groups");
            _loc2_.push("DELETE FROM backgroundloads");
            _loc2_.push("DELETE FROM galleries");
            _loc2_.push("DELETE FROM notes");
            _loc2_.push("DELETE FROM reflinks");
            _loc2_.push("UPDATE gameboosts SET amount = 0 WHERE type = \'key\'");
            _loc2_.push("UPDATE gameboosts SET amount = 0 WHERE type = \'block\'");
            _loc2_.push("UPDATE gameboosts SET amount = 0 WHERE type = \'bomb\'");
            _loc2_.push("UPDATE tutorials SET status = 0");
            if(param1["chat_types"] != null)
            {
               _loc8_ = 0;
               while(_loc8_ < param1["chat_types"].length)
               {
                  if(param1["chat_types"][_loc8_]["active"] == 1)
                  {
                     param1["chat_types"][_loc8_]["default"] = 1;
                  }
                  else
                  {
                     param1["chat_types"][_loc8_]["default"] = 0;
                  }
                  _loc2_.push("INSERT INTO chat_types (id, is_groupchat, name, color_groupchat, username_left, username_right, atlas, active, active_default, default_type, payload, relationship, relationship_default, description, securechat, avatar, chatlist_show, online_status, online_status_default, offline_text, offline_text_default, online_status_list, online_status_list_default, gallery_group_id, has_like, note, note_default) VALUES (" + param1["chat_types"][_loc8_]["id"] + ", " + param1["chat_types"][_loc8_]["is_groupchat"] + ", \'" + param1["chat_types"][_loc8_]["name"] + "\', \'" + param1["chat_types"][_loc8_]["color_groupchat"] + "\', \'" + param1["chat_types"][_loc8_]["username_left"] + "\', \'" + param1["chat_types"][_loc8_]["username_right"] + "\', \'" + param1["chat_types"][_loc8_]["atlas"] + "\', \'" + param1["chat_types"][_loc8_]["active"] + "\', \'" + param1["chat_types"][_loc8_]["active"] + "\', \'" + param1["chat_types"][_loc8_]["default"] + "\', \'" + JSON.stringify(param1["chat_types"][_loc8_]["payload"]) + "\', " + param1["chat_types"][_loc8_]["relationship"] + ", " + param1["chat_types"][_loc8_]["relationship"] + ", \'" + param1["chat_types"][_loc8_]["description"] + "\', " + param1["chat_types"][_loc8_]["securechat"] + ", \'" + param1["chat_types"][_loc8_]["avatar"] + "\', " + param1["chat_types"][_loc8_]["chatlist_show"] + ", " + param1["chat_types"][_loc8_]["online_status"] + ", " + param1["chat_types"][_loc8_]["online_status"] + ", \'" + param1["chat_types"][_loc8_]["offline_text"] + "\', \'" + param1["chat_types"][_loc8_]["offline_text"] + "\', 0, 0, " + param1["chat_types"][_loc8_]["gallery_group_id"] + ", " + param1["chat_types"][_loc8_]["has_like"] + ", \'" + param1["chat_types"][_loc8_]["note"] + "\', \'" + param1["chat_types"][_loc8_]["note"] + "\')");
                  _loc8_++;
               }
            }
            if(param1["chat_kinds"] != null)
            {
               _loc8_ = 0;
               while(_loc8_ < param1["chat_kinds"].length)
               {
                  if(param1["chat_kinds"][_loc8_]["active"] == 1)
                  {
                     param1["chat_kinds"][_loc8_]["default"] = 1;
                  }
                  else
                  {
                     param1["chat_kinds"][_loc8_]["default"] = 0;
                  }
                  _loc2_.push("INSERT INTO chat_kinds (id, username_left, username_right, text_id) VALUES (" + param1["chat_kinds"][_loc8_]["id"] + ", \'" + param1["chat_kinds"][_loc8_]["username_left"] + "\', \'" + param1["chat_kinds"][_loc8_]["username_right"] + "\', \'" + param1["chat_kinds"][_loc8_]["fadetext"] + "\')");
                  _loc8_++;
               }
            }
            if(param1["variables"] != null)
            {
               _loc8_ = 0;
               while(_loc8_ < param1["variables"].length)
               {
                  _loc2_.push("INSERT INTO variables (id, type, name, value) VALUES (" + param1["variables"][_loc8_]["id"] + ", \'" + param1["variables"][_loc8_]["type"] + "\', \'" + param1["variables"][_loc8_]["name"] + "\', \'" + param1["variables"][_loc8_]["value"] + "\')");
                  _loc8_++;
               }
            }
            if(param1["links"] != null)
            {
               _loc8_ = 0;
               while(_loc8_ < param1["links"].length)
               {
                  _loc2_.push("INSERT INTO links (id, text_id, chat_type_id, link_url, read, text_smiley, text_smileycount, is_premium) VALUES (" + param1["links"][_loc8_]["id"] + ", \'" + param1["links"][_loc8_]["text_id"] + "\', \'" + param1["links"][_loc8_]["chat_type_id"] + "\', \'" + param1["links"][_loc8_]["link_url"] + "\', 0, \'" + param1["links"][_loc8_]["text_smiley"] + "\', \'" + param1["links"][_loc8_]["text_smileycount"] + "\', \'" + param1["links"][_loc8_]["premium"] + "\')");
                  _loc8_++;
               }
            }
            if(param1["notes"] != null)
            {
               _loc8_ = 0;
               while(_loc8_ < param1["notes"].length)
               {
                  _loc2_.push("INSERT INTO notes (id, text_id, chat_type_id, filename, read, text_smiley, text_smileycount, is_premium) VALUES (" + param1["notes"][_loc8_]["id"] + ", \'" + param1["notes"][_loc8_]["text_id"] + "\', \'" + param1["notes"][_loc8_]["chat_type_id"] + "\', \'" + param1["notes"][_loc8_]["filename"] + "\', 0, \'" + param1["notes"][_loc8_]["text_smiley"] + "\', \'" + param1["notes"][_loc8_]["text_smileycount"] + "\', \'" + param1["notes"][_loc8_]["premium"] + "\')");
                  _loc8_++;
               }
            }
            if(param1["chapter_groups"] != null)
            {
               _loc8_ = 0;
               while(_loc8_ < param1["chapter_groups"].length)
               {
                  _loc2_.push("INSERT INTO chapter_groups (id, next_chapter_id) VALUES (" + param1["chapter_groups"][_loc8_]["id"] + ", " + param1["chapter_groups"][_loc8_]["next_chapter_id"] + ")");
                  _loc8_++;
               }
            }
            if(param1["gamecategories"] != null)
            {
               _loc8_ = 0;
               while(_loc8_ < param1["gamecategories"].length)
               {
                  _loc2_.push("INSERT INTO gamecategories (id, name, type, unlocked, cost_skip, reward_end_value, reward_end_type, boost_activation) VALUES (" + param1["gamecategories"][_loc8_]["id"] + ", \'" + param1["gamecategories"][_loc8_]["name"] + "\', \'" + param1["gamecategories"][_loc8_]["type"] + "\', 0, \'" + param1["gamecategories"][_loc8_]["cost_skip"] + "\', \'" + param1["gamecategories"][_loc8_]["reward_end_value"] + "\', \'" + param1["gamecategories"][_loc8_]["reward_end_type"] + "\', \'" + param1["gamecategories"][_loc8_]["boost_activation"] + "\')");
                  _loc8_++;
               }
            }
            if(param1["push_texts"] != null)
            {
               _loc8_ = 0;
               while(_loc8_ < param1["push_texts"].length)
               {
                  _loc2_.push("INSERT INTO push_texts (id, title_token, text_token, gamecategory_id, target_time, time_intervall) VALUES (" + param1["push_texts"][_loc8_]["id"] + ", \'" + param1["push_texts"][_loc8_]["title_token"] + "\', \'" + param1["push_texts"][_loc8_]["text_token"] + "\', \'" + param1["push_texts"][_loc8_]["gamecategory_id"] + "\', \'" + param1["push_texts"][_loc8_]["target_time"] + "\', \'" + param1["push_texts"][_loc8_]["time_intervall"] + "\')");
                  _loc8_++;
               }
            }
            if(param1["gamelevels"] != null)
            {
               _loc8_ = 0;
               while(_loc8_ < param1["gamelevels"].length)
               {
                  _loc2_.push("INSERT INTO gamelevels (id, category_id, turns_max, stars_needed, stars_max, playingfield, colors, goals, blocks, extrablocks, sort, stars_pct, boost_activation, tresor_rewards, popup_image, popup_content, difficulty) VALUES (" + param1["gamelevels"][_loc8_]["id"] + ", " + param1["gamelevels"][_loc8_]["category_id"] + ", \'" + param1["gamelevels"][_loc8_]["turns_max"] + "\', " + param1["gamelevels"][_loc8_]["stars_needed"] + ", " + param1["gamelevels"][_loc8_]["stars_max"] + ", \'" + param1["gamelevels"][_loc8_]["playingfield"] + "\', \'" + param1["gamelevels"][_loc8_]["colors"] + "\', \'" + param1["gamelevels"][_loc8_]["goals"] + "\', \'" + param1["gamelevels"][_loc8_]["blocks"] + "\', \'" + param1["gamelevels"][_loc8_]["extrablocks"] + "\', " + param1["gamelevels"][_loc8_]["sort"] + ", \'" + param1["gamelevels"][_loc8_]["stars_pct"] + "\', \'" + param1["gamelevels"][_loc8_]["boost_activation"] + "\', \'" + param1["gamelevels"][_loc8_]["tresor_rewards"] + "\', \'" + param1["gamelevels"][_loc8_]["popup_image"] + "\', \'" + param1["gamelevels"][_loc8_]["popup_content"] + "\', \'" + param1["gamelevels"][_loc8_]["difficulty"] + "\')");
                  _loc8_++;
               }
            }
            if(param1["galleries"] != null)
            {
               _loc8_ = 0;
               while(_loc8_ < param1["galleries"].length)
               {
                  if(param1["galleries"][_loc8_]["translated"] == 0)
                  {
                     _loc3_ = "notloaded";
                     _loc2_.push("INSERT INTO galleries (gallery_id, gallery_group_id, title, description, is_available, is_unlocked, filepath, filename, is_available_default, is_unlocked_default, status, filetype, filesize, lang, filename_preview, status_preview, loadtries_preview, filename_preview, status_preview, loadtries_preview, sort, is_premium) VALUES (" + param1["galleries"][_loc8_]["id"] + ", " + param1["galleries"][_loc8_]["gallery_group_id"] + ", \'" + param1["galleries"][_loc8_]["title"] + "\', \'" + param1["galleries"][_loc8_]["description"] + "\', " + param1["galleries"][_loc8_]["is_available"] + ", " + param1["galleries"][_loc8_]["is_unlocked"] + ", \'" + param1["galleries"][_loc8_]["filepath"] + "\', \'" + param1["galleries"][_loc8_]["filename"] + "\', " + param1["galleries"][_loc8_]["is_available"] + ", " + param1["galleries"][_loc8_]["is_unlocked"] + ", \'" + _loc3_ + "\', \'" + param1["galleries"][_loc8_]["filetype"] + "\', \'" + param1["galleries"][_loc8_]["filesize"] + "\', \'default\', \'" + param1["galleries"][_loc8_]["filename_preview"] + "\', \'" + _loc3_ + "\', \'0\', \'" + param1["galleries"][_loc8_]["filename_preview_premium"] + "\', \'" + _loc3_ + "\', \'0\', \'" + param1["galleries"][_loc8_]["sort"] + "\', \'" + param1["galleries"][_loc8_]["premium"] + "\')");
                  }
                  _loc8_++;
               }
               _loc9_ = 0;
               while(_loc9_ < _loc6_.length)
               {
                  _loc8_ = 0;
                  while(_loc8_ < param1["galleries"].length)
                  {
                     if(param1["galleries"][_loc8_]["translated"] != 0)
                     {
                        _loc3_ = "notloaded";
                        _loc2_.push("INSERT INTO galleries (gallery_id, gallery_group_id, title, description, is_available, is_unlocked, filepath, filename, is_available_default, is_unlocked_default, status, filetype, filesize, lang, filename_preview, status_preview, loadtries_preview, filename_preview, status_preview, loadtries_preview, is_premium) VALUES (" + param1["galleries"][_loc8_]["id"] + ", " + param1["galleries"][_loc8_]["gallery_group_id"] + ", \'" + param1["galleries"][_loc8_]["title"] + "\', \'" + param1["galleries"][_loc8_]["description"] + "\', " + param1["galleries"][_loc8_]["is_available"] + ", " + param1["galleries"][_loc8_]["is_unlocked"] + ", \'" + param1["galleries"][_loc8_]["filepath"] + "\', \'" + param1["galleries"][_loc8_]["filename"] + "\', " + param1["galleries"][_loc8_]["is_available"] + ", " + param1["galleries"][_loc8_]["is_unlocked"] + ", \'" + _loc3_ + "\', \'" + param1["galleries"][_loc8_]["filetype"] + "\', \'" + param1["galleries"][_loc8_]["filesize"] + "\', \'" + _loc6_[_loc9_]["lang"] + "\', \'" + param1["galleries"][_loc8_]["filename_preview"] + "\', \'" + _loc3_ + "\', \'0\', \'" + param1["galleries"][_loc8_]["filename_preview_premium"] + "\', \'" + _loc3_ + "\', \'0\', \'" + param1["galleries"][_loc8_]["premium"] + "\')");
                     }
                     _loc8_++;
                  }
                  _loc9_++;
               }
            }
         }
         if(param1["backgroundloads"] != null)
         {
            _loc8_ = 0;
            while(_loc8_ < param1["backgroundloads"].length)
            {
               if(param1["backgroundloads"][_loc8_]["translated"] == 0)
               {
                  _loc10_ = 0;
                  _loc4_ = _loc10_ ? "loaded" : "notloaded";
                  _loc2_.push("INSERT INTO backgroundloads (day, filetype, filename, filesize, status, translated, init, lang, gender, languages) VALUES (" + param1["backgroundloads"][_loc8_]["day"] + ", \'" + param1["backgroundloads"][_loc8_]["filetype"] + "\', \'" + param1["backgroundloads"][_loc8_]["filename"] + "\', \'" + param1["backgroundloads"][_loc8_]["filesize"] + "\', \'" + _loc4_ + "\', " + param1["backgroundloads"][_loc8_]["translated"] + ", " + _loc10_ + ", \'default\', \'" + param1["backgroundloads"][_loc8_]["gender"] + "\', \'" + param1["backgroundloads"][_loc8_]["languages"] + "\')");
               }
               _loc8_++;
            }
            _loc9_ = 0;
            while(_loc9_ < _loc6_.length)
            {
               _loc8_ = 0;
               while(_loc8_ < param1["backgroundloads"].length)
               {
                  if(!(param1["backgroundloads"][_loc8_]["languages"] != null && param1["backgroundloads"][_loc8_]["languages"] != "null" && param1["backgroundloads"][_loc8_]["languages"] != "" && param1["backgroundloads"][_loc8_]["languages"].indexOf(_loc6_[_loc9_]["lang"]) < 0))
                  {
                     if(param1["backgroundloads"][_loc8_]["translated"] != 0)
                     {
                        _loc10_ = 0;
                        _loc4_ = _loc10_ ? "loaded" : "notloaded";
                        _loc2_.push("INSERT INTO backgroundloads (day, filetype, filename, filesize, status, translated, init, lang, gender) VALUES (" + param1["backgroundloads"][_loc8_]["day"] + ", \'" + param1["backgroundloads"][_loc8_]["filetype"] + "\', \'" + param1["backgroundloads"][_loc8_]["filename"] + "\', \'" + param1["backgroundloads"][_loc8_]["filesize"] + "\', \'" + _loc4_ + "\', " + param1["backgroundloads"][_loc8_]["translated"] + ", " + _loc10_ + ", \'" + _loc6_[_loc9_]["lang"] + "\', \'" + param1["backgroundloads"][_loc8_]["gender"] + "\')");
                     }
                  }
                  _loc8_++;
               }
               _loc9_++;
            }
         }
         if(param1["chapters"] != null)
         {
            _loc8_ = 0;
            while(_loc8_ < param1["chapters"].length)
            {
               if(param1["chapters"][_loc8_]["activationcode"] == null || param1["chapters"][_loc8_]["activationcode"] == "")
               {
                  param1["chapters"][_loc8_]["activationcode"] = null;
                  param1["chapters"][_loc8_]["is_active"] = 1;
               }
               else
               {
                  param1["chapters"][_loc8_]["is_active"] = 0;
               }
               _loc2_.push("INSERT INTO chapters (chapter_group_id, individuelles_angebot, chapter_id, sort, day, start, activationcode, activationcode_active, is_active, is_active_default, chat_kind_id, online_status, chat_type_id, time_start) VALUES (" + param1["chapters"][_loc8_]["chapter_group_id"] + ", " + param1["chapters"][_loc8_]["individuelles_angebot"] + ", " + param1["chapters"][_loc8_]["id"] + ", " + param1["chapters"][_loc8_]["sort"] + ", \'" + param1["chapters"][_loc8_]["day"] + "\', \'" + param1["chapters"][_loc8_]["is_start"] + "\', \'" + param1["chapters"][_loc8_]["activationcode"] + "\', 0, " + param1["chapters"][_loc8_]["is_active"] + ", " + param1["chapters"][_loc8_]["is_active"] + ", " + param1["chapters"][_loc8_]["chat_kind_id"] + ", " + param1["chapters"][_loc8_]["online_status"] + ", " + param1["chapters"][_loc8_]["chat_type_id"] + ", \'" + param1["chapters"][_loc8_]["time_start"] + "\')");
               _loc8_++;
            }
         }
         if(param1["texts"] != null)
         {
            _loc8_ = 0;
            while(_loc8_ < param1["texts"].length)
            {
               _loc2_.push("INSERT INTO texts (id, identifier, language, text, modified) VALUES (\'" + param1["texts"][_loc8_]["id"] + "\', \'" + param1["texts"][_loc8_]["identifier"] + "\', \'" + param1["texts"][_loc8_]["language"] + "\', \'" + param1["texts"][_loc8_]["text"] + "\', CURRENT_TIMESTAMP)");
               _loc8_++;
            }
         }
         if(param1["nodes"] != null)
         {
            _loc8_ = 0;
            while(_loc8_ < param1["nodes"].length)
            {
               if(param1["nodes"][_loc8_]["payload"]["is_chapterstart"] == 1 && param1["nodes"][_loc8_]["payload"]["is_start"] == 1)
               {
                  _loc5_ = "start";
                  _loc7_ = 1;
                  _loc2_.push("UPDATE chat_types SET active = 1, active_default = 1, is_available = 1, online_status_list = 1, online_status_list_default = 1, online_status = 1, online_status_list = 1 WHERE id = " + param1["nodes"][_loc8_]["chat_type_id"]);
                  _loc2_.push("UPDATE settings SET current_day = " + param1["nodes"][_loc8_]["day"]);
               }
               else
               {
                  _loc5_ = "closed";
                  _loc7_ = 0;
               }
               _loc2_.push("INSERT INTO nodes (id, chapter_id, chat_type_id, type, type_default, payload, status, sort, date_start, date_delay, read, day, modified) VALUES (" + param1["nodes"][_loc8_]["id"] + ", \'" + param1["nodes"][_loc8_]["chapter_id"] + "\', " + param1["nodes"][_loc8_]["chat_type_id"] + ", \'" + param1["nodes"][_loc8_]["type"] + "\', \'" + param1["nodes"][_loc8_]["type"] + "\', \'" + JSON.stringify(param1["nodes"][_loc8_]["payload"]) + "\', \'" + _loc5_ + "\', " + _loc7_ + ", -1, -1, 0, " + param1["nodes"][_loc8_]["day"] + ", CURRENT_TIMESTAMP)");
               _loc8_++;
            }
         }
         _loc2_.push("UPDATE settings SET version = " + CURRENT_DB_VERSION + ", node_time = \'\', premium = 0, writingspeed = \'normal\', username = \'\', genderchoice = 0, galleryflat = 0, start_offer_start = 0, minigame_latestresult = \'\', phonecall_speaker = 1, dicegame_active = 0, dicegame_playerpos = 1, activationcode_call = null, puzzleriddle = null, heart_flatrate = 0, skip_delays = 0, payment_offer_start = 0, payment_offer_time = 0, payment_offer_amount = 0, language = \'\', share_heart_whatsapp_reward = 0, share_heart_whatsapp_finished = 0, share_heart_reward = 0, share_heart_finished = 0, ad_double_rewards = 0, timeout_settings = 300, timeout_lifecd = 60, moerder_choice_latest = 0, moerder_choice_active = 0, moerder_tipp_costs_4 = 0, moerder_tipp_costs_5 = 0, moerder_tipp_costs_6 = 0, moerder_tipp_current = \'\', has_flatrate = 0, inapp_offer_start = 0, inapp_offer_price = \'\', inapp_offer_amount = 0, inapp_offer_time = 0, inapp_offer_bought = 0, lifes_cd = 0, latest_ad = 0, latest_adtype = \'\', ads_vungle_active = 0, ads_adcolony_active = 0, ads_admob_active = 0, ads_time_between = 0, game_playing = 0, block_unlock_cost = 2, turns_buy_amount = 0, turns_buy_price = 0, lifes_max = 0, lifes = 0, current_chatkind = 0, premium_currency_init = 0, currency = 0, app_id = \'\', node_sort = 1, localtime = -1, sound = 1, app_init = 0, push_id = \'\', push_auth = \'\', activationcode = \'\'");
         app.db.transaction(_loc2_,importNodesFinish,false,15);
      }
      
      private function importNodesFinish(param1:Boolean = true) : void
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
      
      private function onCompactFinished(param1:SQLEvent) : void
      {
         app.db.con.removeEventListener("compact",onCompactFinished);
         app.stopLoading();
         app.reload();
      }
      
      private function onCompactError(param1:SQLErrorEvent) : void
      {
         app.db.con.removeEventListener("error",onCompactError);
      }
   }
}

