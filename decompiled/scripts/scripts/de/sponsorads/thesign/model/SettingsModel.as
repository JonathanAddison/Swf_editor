package de.sponsorads.thesign.model
{
   import com.hurlant.crypto.hash.MD5;
   import com.hurlant.util.Hex;
   import flash.globalization.DateTimeFormatter;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   import starling.utils.StringUtil;
   
   public final class SettingsModel extends MainModel
   {
      
      public static const UPDATE:String = "modelWasUpdated";
      
      public static const INIT:String = "modelWasInitiated";
      
      public static const INAPP_EVENT_STARTED:String = "inappEventStarted";
      
      public static const INAPP_EVENT_STOPPED:String = "inappEventStopped";
      
      public static const DELAY_SKIP:String = "delaySkipChanged";
      
      public static const URL_DEVICEINFO_SAVE:String = "devices/saveInfo";
      
      public static const URL_EVENT_SAVE:String = "devices/saveEvent";
      
      public static const URL_USERINFO_SAVE:String = "devices/saveUserinfo";
      
      public static const URL_LIFECD_FETCH:String = "devices/getLifeCd";
      
      public static const URL_LIFE_USED:String = "devices/lifeUsed";
      
      public static const URL_STATS_BACKGROUNDLOADS:String = "stats/saveStatsBackgroundloads";
      
      public static const URL_PROMOTIONCODE:String = "promotioncodes/checkCode";
      
      private var _settings:Object;
      
      private var lifeCdCb:Function;
      
      private var lifeUsedCb:Function;
      
      private var promocodeCb:Function;
      
      private var saveUserinfoCb:Function;
      
      private var deviceSaveCb:Function;
      
      private var bgloadsCount:int = 0;
      
      public function SettingsModel()
      {
         super();
         app.db.query("SELECT * FROM settings",init);
      }
      
      public function init(data:Array) : void
      {
         _settings = data[0];
         dispatchEventWith("modelWasInitiated");
      }
      
      public function reloadSettings() : void
      {
         app.db.query("SELECT * FROM settings",init);
      }
      
      public function sendStatsBackgroundloads(data:Object, cb:Function) : void
      {
         bgloadsCount++;
         if(bgloadsCount % 2 != 0)
         {
            return;
         }
         if(int(getSetting("stats_backgroundloads")) != 1)
         {
            return;
         }
         bgloadsCount = 0;
         startUpdate(cb,data,"stats/saveStatsBackgroundloads",false,false);
      }
      
      public function startUpdate(callback:Function, data:Object = null, url:String = null, showLoader:Boolean = false, showError:Boolean = false) : void
      {
         if(url == null)
         {
            url = "devices/saveInfo";
         }
         con.sendRequest(url,data,callback,showLoader,showError);
      }
      
      public function fetchLifeCd(cb:Function) : void
      {
         lifeCdCb = cb;
         startUpdate(fetchLifeCdFinish,{
            "cd_start":false,
            "current_lifes":int(app.settingsModel.getSetting("lifes")),
            "lifes_max":int(app.settingsModel.getSetting("lifes_max"))
         },"devices/getLifeCd",false,false);
      }
      
      private function fetchLifeCdFinish(data:Object) : void
      {
         if(lifeCdCb != null)
         {
            lifeCdCb(data);
            lifeCdCb = null;
         }
      }
      
      public function isBicAdsActive() : Boolean
      {
         var bicReward:int = int(getSetting("ad_bics"));
         if(bicReward <= 0)
         {
            return false;
         }
         var bicLatest:String = String(getSetting("ad_bics_latest"));
         var currentDate:Date = new Date();
         var df:DateTimeFormatter = new DateTimeFormatter("en_US");
         df.setDateTimePattern("yyyy-MM-dd");
         var dateStr:String = df.format(currentDate);
         if(bicLatest != "" && bicLatest != null && bicLatest != "null")
         {
            if(bicLatest < dateStr)
            {
               setSetting("ad_bics_count",0);
            }
         }
         setSetting("ad_bics_latest",dateStr);
         return true;
      }
      
      public function saveLifeUsed(cb:Function, max_lifes:Number, current_lifes:Number) : void
      {
         lifeUsedCb = cb;
         var cd_start:Boolean = current_lifes == max_lifes ? true : false;
         startUpdate(saveLifeUsedFinish,{
            "cd_start":cd_start,
            "current_lifes":current_lifes,
            "lifes_max":max_lifes
         },"devices/lifeUsed",false,false);
      }
      
      private function saveLifeUsedFinish(data:Object) : void
      {
         if(data != null && data["offers"] != null)
         {
         }
         if(lifeUsedCb != null)
         {
            lifeUsedCb(data);
            lifeUsedCb = null;
         }
      }
      
      public function isStartOfferActive() : Boolean
      {
         var offer_bought:Number = Number(app.settingsModel.getSetting("start_offer_bought"));
         var offer_from:Number = Number(app.settingsModel.getSetting("start_offer_start"));
         var offer_time:Number = Number(app.settingsModel.getSetting("start_offer_time"));
         var offer_to:Number = offer_from + offer_time * 1000;
         var currentDate:Date = new Date();
         if(offer_bought == 0 && offer_from > 0 && offer_time > 0 && offer_to >= currentDate.time)
         {
            return true;
         }
         return false;
      }
      
      public function getStartOfferCd() : Number
      {
         var offer_from:Number = Number(app.settingsModel.getSetting("start_offer_start"));
         var offer_time:Number = Number(app.settingsModel.getSetting("start_offer_time"));
         return offer_from + offer_time * 1000;
      }
      
      public function isInappOfferActive() : Boolean
      {
         var offer_bought:Number = Number(app.settingsModel.getSetting("inapp_offer_bought"));
         var offer_from:Number = Number(app.settingsModel.getSetting("inapp_offer_start"));
         var offer_time:Number = Number(app.settingsModel.getSetting("inapp_offer_time"));
         var offer_to:Number = offer_from + offer_time * 1000;
         var currentDate:Date = new Date();
         if(offer_bought == 0 && offer_from > 0 && offer_time > 0 && offer_to >= currentDate.time)
         {
            return true;
         }
         return false;
      }
      
      public function getInAppOfferCd() : Number
      {
         var offer_from:Number = Number(app.settingsModel.getSetting("inapp_offer_start"));
         var offer_time:Number = Number(app.settingsModel.getSetting("inapp_offer_time"));
         return offer_from + offer_time * 1000;
      }
      
      public function isNichtzahlerOfferActive() : Boolean
      {
         var offer_from:Number = Number(app.settingsModel.getSetting("payment_offer_start"));
         var offer_time:Number = Number(app.settingsModel.getSetting("payment_offer_time"));
         var offer_to:Number = offer_from + offer_time * 1000;
         var currentDate:Date = new Date();
         if(offer_from > 0 && offer_time > 0 && offer_to >= currentDate.time)
         {
            return true;
         }
         return false;
      }
      
      public function getNichtzahlerOfferCd() : Number
      {
         var offer_from:Number = Number(app.settingsModel.getSetting("payment_offer_start"));
         var offer_time:Number = Number(app.settingsModel.getSetting("payment_offer_time"));
         return offer_from + offer_time * 1000;
      }
      
      public function isSkipDelayActive() : Boolean
      {
         var skip_delays:Number = Number(getSetting("skip_delays"));
         if(skip_delays === 1 || false && app.testOverlay != null && app.testOverlay.status == "running")
         {
            return true;
         }
         return false;
      }
      
      public function toggleSkipDelays() : void
      {
         var skip_delays:Number = Number(getSetting("skip_delays"));
         if(skip_delays != 1)
         {
            setSetting("skip_delays",1);
         }
         else
         {
            setSetting("skip_delays",0);
         }
         dispatchEventWith("delaySkipChanged",false,{"skip_delays":skip_delays});
      }
      
      public function restartGame() : void
      {
         var stmts:Array;
         var nodes:Array;
         var textchangeFound:Boolean;
         var i:int;
         app.log("restartGame");
         app.startLoading();
         clearTimeout(app.nodesModel.nextNodesTimeout);
         stmts = [];
         stmts.push("UPDATE chapters SET is_active = is_active_default, activationcode_active = 0");
         stmts.push("UPDATE chat_types SET like_1 = null, like_2 = null, like_3 = null, like_4 = null, like_5 = null, gallery_unlocked = 0, note = note_default, online_status_list = online_status_list_default, online_status = online_status_default, offline_text = offline_text_default, active = active_default, is_available = active_default, relationship = relationship_default");
         stmts.push("UPDATE gamecategories SET reward_received = 0, active = 0, goal = 0, unlocked = 0, node_id = 0");
         stmts.push("UPDATE gamelevels SET popup_shown = 0, stars_earned = 0, unlock_tries = 0");
         stmts.push("DELETE FROM media");
         stmts.push("DELETE FROM phonecalls");
         stmts.push("UPDATE nodes SET clicks = 0, type = type_default");
         stmts.push("UPDATE nodes SET status = \'closed\', sort = 0, date_start = -1, date_delay = -1, read = 0");
         stmts.push("UPDATE tutorials SET status = 0 WHERE kind != \'rate_game\'");
         stmts.push("UPDATE variables SET value = value_default WHERE keep_on_restart != 1");
         stmts.push("UPDATE settings SET language = \'\', node_time = \'\', genderchoice = 0, minigame_latestresult = \'\', dicegame_active = 0, dicegame_playerpos = 1, activationcode_call = null, puzzleriddle = null, skip_delays = 0, payment_offer_start = 0, payment_offer_time = 0, payment_offer_amount = 0, share_heart_whatsapp_finished = 0, share_heart_finished = 0, moerder_choice_latest = 0, moerder_choice_active = 0, moerder_tipp_current = \'\', lifes_cd = 0, latest_ad = 0, lifes = lifes_max, node_sort = 1, current_day = 0, current_chatkind = 0, game_playing = 0, latest_adtype = \'\'");
         stmts.push("UPDATE gameboosts SET amount = 0 WHERE type = \'key\'");
         stmts.push("UPDATE gameboosts SET amount = 0 WHERE type = \'block\'");
         stmts.push("UPDATE gameboosts SET amount = 0 WHERE type = \'bomb\'");
         stmts.push("UPDATE galleries SET is_available = 0 WHERE is_available_default = 0");
         stmts.push("UPDATE galleries SET is_unlocked = 0 WHERE is_unlocked_default = 0");
         nodes = app.nodesModel.nodes;
         for(i = 0; i < nodes.length; )
         {
            textchangeFound = false;
            if(nodes[i].nodePayload.text_id_old)
            {
               nodes[i].nodePayload.text_id = nodes[i].nodePayload.text_id_old;
               nodes[i].nodePayload.text_id_old = null;
               textchangeFound = true;
            }
            if(nodes[i].nodePayload.text_smiley_old)
            {
               nodes[i].nodePayload.text_smiley = nodes[i].nodePayload.text_smiley_old;
               nodes[i].nodePayload.text_smiley_old = null;
               textchangeFound = true;
            }
            if(nodes[i].nodePayload.text_smileycount_old)
            {
               nodes[i].nodePayload.text_smileycount = nodes[i].nodePayload.text_smileycount_old;
               nodes[i].nodePayload.text_smileycount_old = null;
               textchangeFound = true;
            }
            if(textchangeFound)
            {
               stmts.push("UPDATE nodes SET payload = \'" + JSON.stringify(nodes[i].nodePayload) + "\' WHERE id = " + nodes[i].id);
            }
            i = i + 1;
         }
         if(int(this.getSetting("inapp_offer_bought")) == 0)
         {
            stmts.push("UPDATE settings SET inapp_offer_start = 0");
         }
         if(int(this.getSetting("start_offer_bought")) == 0)
         {
            stmts.push("UPDATE settings SET start_offer_start = 0");
         }
         if(int(this.getSetting("currency")) <= int(this.getSetting("premium_currency_init")))
         {
            stmts.push("UPDATE settings SET currency = " + int(this.getSetting("premium_currency_init")));
         }
         app.db.transaction(stmts,function(success:Boolean = true):void
         {
            app.log("restartGame FINISH");
            saveEvent({"kind":"game_reset"});
            app.reload();
         });
      }
      
      public function saveEvent(payload:Object) : void
      {
         if(payload.kind != null)
         {
            if(payload.kind == "chapter_reached")
            {
               if(app.settingsModel.getSetting("events_chapters") == 0)
               {
                  return;
               }
            }
            else if(["level_lost","level_won","gamecategory_reached","gamecategory_finished"].indexOf(payload.kind) != -1)
            {
               if(app.settingsModel.getSetting("events_minigames") == 0)
               {
                  return;
               }
            }
         }
         startUpdate(saveEventFinished,payload,"devices/saveEvent",false,false);
         if(app.fbUtil != null)
         {
            app.fbUtil.logAppEvent(payload);
         }
      }
      
      public function saveEventFinished(data:Object) : void
      {
      }
      
      public function saveUserinfo(payload:Object, cb:Function) : void
      {
         this.saveUserinfoCb = cb;
         startUpdate(saveUserinfoFinished,payload,"devices/saveUserinfo",false,false);
      }
      
      public function saveUserinfoFinished(data:Object) : void
      {
         if(data != null && data["con_error"] != null)
         {
            if(saveUserinfoCb != null)
            {
               saveUserinfoCb(false);
            }
            return;
         }
         if(this.saveUserinfoCb != null)
         {
            this.saveUserinfoCb(true,data["credit_id"]);
         }
      }
      
      public function checkPromotioncode(code:String, cb:Function) : void
      {
         this.promocodeCb = cb;
         startUpdate(checkPromotioncodeFinish,{"promotion_code":code},"promotioncodes/checkCode");
      }
      
      private function checkPromotioncodeFinish(data:Object) : void
      {
         var kind:String = null;
         if(data == null || data["success"] == false)
         {
            app.showPopup(app.langModel.getLang("code_notfound"));
         }
         else
         {
            kind = "";
            switch(data["kind"])
            {
               case "currency":
                  kind = "BicS";
                  app.changeCurrency(data["amount"]);
                  break;
               case "hearts":
                  kind = "Herzen";
                  app.changeLifes(data["amount"]);
                  break;
               case "flatrate":
                  kind = "Flatrate";
                  app.settingsModel.setSetting("premium",1);
                  app.settingsModel.setSetting("galleryflat",1);
                  app.dispatchGalleryFlatUpdate();
                  app.dispatchPremiumUpdate();
                  app.settingsModel.setSetting("has_flatrate",1);
                  app.changeCurrency(0,true);
                  data["amount"] = "1x";
                  break;
               case "premium":
                  kind = "Premium";
                  app.settingsModel.setSetting("premium",1);
                  app.settingsModel.setSetting("galleryflat",1);
                  app.dispatchGalleryFlatUpdate();
                  app.dispatchPremiumUpdate();
                  data["amount"] = "1x";
            }
            app.showPopup(app.langModel.getLang("code_success_reward").replace("%s1",data["amount"]).replace("%s2",kind));
         }
         if(promocodeCb != null)
         {
            promocodeCb(data);
            promocodeCb = null;
         }
      }
      
      public function deviceSaveStart(cb:Function = null) : void
      {
         var date:Date = null;
         var md5:MD5 = null;
         this.deviceSaveCb = cb;
         app.latestAppStart = new Date();
         var info:Object = {};
         if(getSetting("app_id") == "null" || String(getSetting("app_id")).length <= 1)
         {
            app.firstStart = true;
            date = new Date();
            md5 = new MD5();
            info.app_id = Hex.fromArray(md5.hash(Hex.toArray(String(date.time) + randomRange(0,1000000000)))).substr(randomRange(0,3),randomRange(12,20));
            setSetting("app_id",info.app_id);
         }
         else
         {
            info.app_id = String(getSetting("app_id"));
         }
         info.firstStart = app.firstStart;
         info.os = app.config.os;
         info.language = app.config.device_lang;
         info.device_string = app.config.device_string;
         info.push_id = String(getSetting("push_id"));
         startUpdate(deviceSaveFinish,info,"devices/saveInfo");
      }
      
      public function savePushId(id:String) : void
      {
         setSetting("push_id",id);
         deviceSaveStart();
      }
      
      public function deviceSaveFinish(data:Object) : void
      {
         if(data != null && data["con_error"] != null)
         {
            setTimeout(deviceSaveStart,300000);
            if(this.deviceSaveCb != null)
            {
               this.deviceSaveCb(null);
               this.deviceSaveCb = null;
            }
            return;
         }
         if(data != null && data["success"] != false)
         {
            this.saveSettings(data);
            if(this.deviceSaveCb != null)
            {
               this.deviceSaveCb(data);
               this.deviceSaveCb = null;
            }
         }
         else if(this.deviceSaveCb != null)
         {
            this.deviceSaveCb(null);
            this.deviceSaveCb = null;
         }
      }
      
      private function saveSettings(data:Object) : void
      {
         var currentDate:Date = null;
         if(int(this.getSetting("premium_currency_init")) == 0)
         {
            if(data["premium_currency_start"] != null && data["premium_currency_start"] > 0)
            {
               this.setSetting("premium_currency_init",data["premium_currency_start"],false);
               this.setSetting("currency",data["premium_currency_start"],false);
               this.setSetting("lifes",data["lifes_start"],false);
               this.setSetting("lifes_max",data["lifes_start"],false);
               app.dispatchCurrencyChange();
            }
         }
         if(data["abtest_id"] != null && data["abtest_id"] != false)
         {
            this.setSetting("abtest_id",data["abtest_id"],false);
         }
         this.setSetting("turns_buy_amount",data["turns_buy_amount"],false);
         this.setSetting("turns_buy_price",data["turns_buy_price"],false);
         this.setSetting("block_unlock_cost",data["block_unlock_cost"],false);
         this.setSetting("ads_vungle_active",data["ads_vungle_active"],false);
         this.setSetting("ads_adcolony_active",data["ads_adcolony_active"],false);
         this.setSetting("ads_admob_active",data["ads_admob_active"],false);
         this.setSetting("ads_ironsource_active",data["ads_ironsource_active"],false);
         this.setSetting("ads_time_between",data["ads_time_between"] * 1000,false);
         this.setSetting("lifes_cd",data["lifes_cd"],false);
         this.setSetting("start_offer_price",data["start_offer_price"],false);
         this.setSetting("start_offer_price_real",data["start_offer_price_real"],false);
         this.setSetting("start_offer_amount",data["start_offer_amount"],false);
         this.setSetting("start_offer_amount_hearts",data["start_offer_amount_hearts"],false);
         this.setSetting("start_offer_time",data["start_offer_time"],false);
         this.setSetting("inapp_offer_time",data["inapp_offer_time_new"],false);
         this.setSetting("moerder_tipp_costs_4",data["moerder_tipp_costs_4"],false);
         this.setSetting("moerder_tipp_costs_5",data["moerder_tipp_costs_5"],false);
         this.setSetting("moerder_tipp_costs_6",data["moerder_tipp_costs_6"],false);
         this.setSetting("timeout_settings",data["timeout_settings"],false);
         this.setSetting("timeout_lifecd",data["timeout_lifecd"],false);
         this.setSetting("ad_double_rewards",data["ad_double_rewards"],false);
         this.setSetting("bonusturns_active",data["bonusturns_active"],false);
         this.setSetting("bonusturns_amount",data["bonusturns_amount"],false);
         this.setSetting("ad_blockunlock",data["ad_blockunlock"],false);
         this.setSetting("ad_starunlock",data["ad_starunlock"],false);
         this.setSetting("share_heart_reward",data["share_heart_reward"],false);
         this.setSetting("share_heart_whatsapp_reward",data["share_heart_whatsapp_reward"],false);
         this.setSetting("ad_bics_limit",data["ad_bics_limit"],false);
         this.setSetting("ad_bics",data["ad_bics"],false);
         this.setSetting("backgroundload",data["backgroundload"],false);
         this.setSetting("testerlink_url",data["testerlink_url"],false);
         this.setSetting("testerlink_desc",data["testerlink_desc"],false);
         this.setSetting("turns_adview",data["turns_adview"],false);
         this.setSetting("turns_adview_limit",data["turns_adview_limit"],false);
         this.setSetting("premium_answers",data["premium_answers"],false);
         this.setSetting("premium_links",data["premium_links"],false);
         this.setSetting("premium_notes",data["premium_notes"],false);
         this.setSetting("premium_galleries",data["premium_galleries"],false);
         this.setSetting("premium_media",data["premium_media"],false);
         this.setSetting("bannerads_active",data["bannerads_active"],false);
         this.setSetting("bannerads_position_y",data["bannerads_position_y"],false);
         this.setSetting("bannerads_node_first",data["bannerads_node_first"],false);
         this.setSetting("bannerads_node_interval",data["bannerads_node_interval"],false);
         this.setSetting("adunit_ios",data["adunit_ios"],false);
         this.setSetting("adunit_android",data["adunit_android"],false);
         this.setSetting("adunit_banner_ios",data["adunit_banner_ios"],false);
         this.setSetting("adunit_banner_android",data["adunit_banner_android"],false);
         this.setSetting("ad_bics_noad",data["ad_bics_noad"],false);
         this.setSetting("ask_idfa",data["ask_idfa"],false);
         this.setSetting("interstitial_timeout",data["interstitial_timeout"],false);
         this.setSetting("gallery_preview_type",data["gallery_preview_type"],false);
         this.setSetting("bgloadsortpreload",data["bgloadsortpreload"],false);
         this.setSetting("stats_backgroundloads",data["stats_backgroundloads"],false);
         app.log("settings: " + JSON.stringify(data));
         if(app.firstStart)
         {
            this.setSetting("writingspeed",data["writingspeed_default"],false);
         }
         if(data["iaps_lifes"] != null)
         {
            app.iapsLifesModel.updateIaps(data["iaps_lifes"]);
         }
         if(int(this.getSetting("start_offer_start")) == 0 && app.gamecategoriesModel.getUnlockedCategories().length > 0)
         {
            currentDate = new Date();
            this.setSetting("start_offer_start",currentDate.time,false);
            dispatchInappEventStart();
         }
         if(data["episodesettings"] != null)
         {
            app.episodesettingsModel.setSettings(data["episodesettings"]);
         }
         this.updateAllSettings();
         app.dispatchLifesChange();
      }
      
      public function dispatchInappEventStart() : void
      {
         dispatchEventWith("inappEventStarted");
      }
      
      public function dispatchInappEventStop() : void
      {
         dispatchEventWith("inappEventStopped");
      }
      
      public function setLanguage(language:String) : void
      {
         var variable:Object = null;
         app.log("Setting setLanguage " + language);
         setSetting("language",language);
         if(app.variablesModel != null)
         {
            variable = app.variablesModel.getVariableByName("language");
            if(variable != null)
            {
               variable.value = language;
               app.variablesModel.saveVariable(variable);
            }
         }
         deviceSaveStart();
      }
      
      public function getSupportedLanguages() : Array
      {
         var i:int = 0;
         var langsArr:Array = null;
         var langToCheck:String = null;
         var j:int = 0;
         var supportedLangs:Array = [];
         var language_choices:String = String(app.settingsModel.getSetting("language_choices"));
         var abtest_id:int = int(app.settingsModel.getSetting("abtest_id"));
         if(false && language_choices != null && language_choices != "" && language_choices != "null")
         {
            langsArr = language_choices.split(",");
            for(i = 0; i < langsArr.length; )
            {
               langToCheck = StringUtil.trim(langsArr[i]);
               for(j = 0; j < app.config.langs.length; )
               {
                  if(langToCheck == app.config.langs[j].lang)
                  {
                     supportedLangs.push(app.config.langs[j]);
                     break;
                  }
                  j++;
               }
               i++;
            }
         }
         else
         {
            supportedLangs = app.config.langs;
         }
         return supportedLangs;
      }
      
      public function getLangugeString() : String
      {
         return String(this.getSetting("language"));
      }
      
      public function switchLanguage(lang:String) : void
      {
         app.log("Settings switchLanguage " + lang);
         app.db.exec("UPDATE settings SET language = \'\'",switchLanguageFinish);
      }
      
      private function switchLanguageFinish(v:Number = 0) : void
      {
         app.log("switchLanguageFinish");
         restartGame();
      }
      
      public function hasFlat() : Boolean
      {
         var active:Number = NaN;
         if(app.inAppModel.isSubscriptionActive(true))
         {
            return true;
         }
         active = int(app.settingsModel.getSetting("has_flatrate"));
         if(active == 1)
         {
            return true;
         }
         return false;
      }
      
      public function hasPremium() : Boolean
      {
         var active:Number = NaN;
         if(app.inAppModel.isSubscriptionActive())
         {
            return true;
         }
         active = int(int(app.settingsModel.getSetting("premium")) || int(app.settingsModel.getSetting("has_flatrate")));
         if(active == 1)
         {
            return true;
         }
         return false;
      }
      
      public function onExecFinish(id:int = 0) : void
      {
         dispatchEventWith("modelWasUpdated");
      }
      
      public function updateSetting(attribute:String, value:Object) : void
      {
         app.db.exec("UPDATE settings SET " + attribute + " = \'" + value + "\'",onExecFinish);
      }
      
      public function updateAllSettings() : void
      {
         app.log("updateAllSettings");
         var stmt:String = "UPDATE settings SET ";
         var init:Boolean = false;
         for(var setting:String in this.settings)
         {
            if(init)
            {
               stmt += ",";
            }
            stmt += setting + "=\'" + this.settings[setting] + "\'";
            init = true;
         }
         app.db.exec(stmt,onExecFinish);
      }
      
      public function settingExists(setting:String) : Boolean
      {
         return settings.hasOwnProperty(setting);
      }
      
      public function getSetting(setting:String) : Object
      {
         if(settings != null && settings[setting] != null)
         {
            return settings[setting];
         }
         return null;
      }
      
      public function setSetting(setting:String, value:Object, save:Boolean = true) : void
      {
         if(value == null)
         {
            return;
         }
         try
         {
            settings[setting] = value;
            if(save)
            {
               updateSetting(setting,value);
            }
         }
         catch(e:Error)
         {
         }
      }
      
      public function get settings() : Object
      {
         return _settings;
      }
   }
}

