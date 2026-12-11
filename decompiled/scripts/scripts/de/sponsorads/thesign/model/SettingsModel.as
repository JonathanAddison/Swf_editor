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
      
      public function init(param1:Array) : void
      {
         _settings = param1[0];
         dispatchEventWith("modelWasInitiated");
      }
      
      public function reloadSettings() : void
      {
         app.db.query("SELECT * FROM settings",init);
      }
      
      public function sendStatsBackgroundloads(param1:Object, param2:Function) : void
      {
         bgloadsCount = bgloadsCount + 1;
         if(bgloadsCount % 2 != 0)
         {
            return;
         }
         if(int(getSetting("stats_backgroundloads")) != 1)
         {
            return;
         }
         bgloadsCount = 0;
         startUpdate(param2,param1,"stats/saveStatsBackgroundloads",false,false);
      }
      
      public function startUpdate(param1:Function, param2:Object = null, param3:String = null, param4:Boolean = false, param5:Boolean = false) : void
      {
         if(param3 == null)
         {
            param3 = "devices/saveInfo";
         }
         con.sendRequest(param3,param2,param1,param4,param5);
      }
      
      public function fetchLifeCd(param1:Function) : void
      {
         lifeCdCb = param1;
         startUpdate(fetchLifeCdFinish,{
            "cd_start":false,
            "current_lifes":int(app.settingsModel.getSetting("lifes")),
            "lifes_max":int(app.settingsModel.getSetting("lifes_max"))
         },"devices/getLifeCd",false,false);
      }
      
      private function fetchLifeCdFinish(param1:Object) : void
      {
         if(lifeCdCb != null)
         {
            lifeCdCb(param1);
            lifeCdCb = null;
         }
      }
      
      public function isBicAdsActive() : Boolean
      {
         var _loc1_:int = int(getSetting("ad_bics"));
         if(_loc1_ <= 0)
         {
            return false;
         }
         var _loc4_:String = String(getSetting("ad_bics_latest"));
         var _loc5_:Date = new Date();
         var _loc2_:DateTimeFormatter = new DateTimeFormatter("en_US");
         _loc2_.setDateTimePattern("yyyy-MM-dd");
         var _loc3_:String = _loc2_.format(_loc5_);
         if(_loc4_ != "" && _loc4_ != null && _loc4_ != "null")
         {
            if(_loc4_ < _loc3_)
            {
               setSetting("ad_bics_count",0);
            }
         }
         setSetting("ad_bics_latest",_loc3_);
         return true;
      }
      
      public function saveLifeUsed(param1:Function, param2:Number, param3:Number) : void
      {
         lifeUsedCb = param1;
         var _loc4_:Boolean = param3 == param2 ? true : false;
         startUpdate(saveLifeUsedFinish,{
            "cd_start":_loc4_,
            "current_lifes":param3,
            "lifes_max":param2
         },"devices/lifeUsed",false,false);
      }
      
      private function saveLifeUsedFinish(param1:Object) : void
      {
         if(param1 != null && param1["offers"] != null)
         {
         }
         if(lifeUsedCb != null)
         {
            lifeUsedCb(param1);
            lifeUsedCb = null;
         }
      }
      
      public function isStartOfferActive() : Boolean
      {
         var _loc2_:Number = Number(app.settingsModel.getSetting("start_offer_bought"));
         var _loc1_:Number = Number(app.settingsModel.getSetting("start_offer_start"));
         var _loc3_:Number = Number(app.settingsModel.getSetting("start_offer_time"));
         var _loc5_:Number = _loc1_ + _loc3_ * 1000;
         var _loc4_:Date = new Date();
         if(_loc2_ == 0 && _loc1_ > 0 && _loc3_ > 0 && _loc5_ >= _loc4_.time)
         {
            return true;
         }
         return false;
      }
      
      public function getStartOfferCd() : Number
      {
         var _loc1_:Number = Number(app.settingsModel.getSetting("start_offer_start"));
         var _loc2_:Number = Number(app.settingsModel.getSetting("start_offer_time"));
         return _loc1_ + _loc2_ * 1000;
      }
      
      public function isInappOfferActive() : Boolean
      {
         var _loc2_:Number = Number(app.settingsModel.getSetting("inapp_offer_bought"));
         var _loc1_:Number = Number(app.settingsModel.getSetting("inapp_offer_start"));
         var _loc3_:Number = Number(app.settingsModel.getSetting("inapp_offer_time"));
         var _loc5_:Number = _loc1_ + _loc3_ * 1000;
         var _loc4_:Date = new Date();
         if(_loc2_ == 0 && _loc1_ > 0 && _loc3_ > 0 && _loc5_ >= _loc4_.time)
         {
            return true;
         }
         return false;
      }
      
      public function getInAppOfferCd() : Number
      {
         var _loc1_:Number = Number(app.settingsModel.getSetting("inapp_offer_start"));
         var _loc2_:Number = Number(app.settingsModel.getSetting("inapp_offer_time"));
         return _loc1_ + _loc2_ * 1000;
      }
      
      public function isNichtzahlerOfferActive() : Boolean
      {
         var _loc1_:Number = Number(app.settingsModel.getSetting("payment_offer_start"));
         var _loc2_:Number = Number(app.settingsModel.getSetting("payment_offer_time"));
         var _loc4_:Number = _loc1_ + _loc2_ * 1000;
         var _loc3_:Date = new Date();
         if(_loc1_ > 0 && _loc2_ > 0 && _loc4_ >= _loc3_.time)
         {
            return true;
         }
         return false;
      }
      
      public function getNichtzahlerOfferCd() : Number
      {
         var _loc1_:Number = Number(app.settingsModel.getSetting("payment_offer_start"));
         var _loc2_:Number = Number(app.settingsModel.getSetting("payment_offer_time"));
         return _loc1_ + _loc2_ * 1000;
      }
      
      public function isSkipDelayActive() : Boolean
      {
         var _loc1_:Number = Number(getSetting("skip_delays"));
         if(_loc1_ === 1 || false && app.testOverlay != null && app.testOverlay.status == "running")
         {
            return true;
         }
         return false;
      }
      
      public function toggleSkipDelays() : void
      {
         var _loc1_:Number = Number(getSetting("skip_delays"));
         if(_loc1_ != 1)
         {
            setSetting("skip_delays",1);
         }
         else
         {
            setSetting("skip_delays",0);
         }
         dispatchEventWith("delaySkipChanged",false,{"skip_delays":_loc1_});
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
         i = 0;
         while(i < nodes.length)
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
         app.db.transaction(stmts,function(param1:Boolean = true):void
         {
            app.log("restartGame FINISH");
            saveEvent({"kind":"game_reset"});
            app.reload();
         });
      }
      
      public function saveEvent(param1:Object) : void
      {
         if(param1.kind != null)
         {
            if(param1.kind == "chapter_reached")
            {
               if(app.settingsModel.getSetting("events_chapters") == 0)
               {
                  return;
               }
            }
            else if(["level_lost","level_won","gamecategory_reached","gamecategory_finished"].indexOf(param1.kind) != -1)
            {
               if(app.settingsModel.getSetting("events_minigames") == 0)
               {
                  return;
               }
            }
         }
         startUpdate(saveEventFinished,param1,"devices/saveEvent",false,false);
         if(app.fbUtil != null)
         {
            app.fbUtil.logAppEvent(param1);
         }
         if(app.firebaseUtil != null)
         {
            app.firebaseUtil.trackEvent(param1.kind,param1);
         }
      }
      
      public function saveEventFinished(param1:Object) : void
      {
      }
      
      public function saveUserinfo(param1:Object, param2:Function) : void
      {
         this.saveUserinfoCb = param2;
         startUpdate(saveUserinfoFinished,param1,"devices/saveUserinfo",false,false);
      }
      
      public function saveUserinfoFinished(param1:Object) : void
      {
         if(param1 != null && param1["con_error"] != null)
         {
            if(saveUserinfoCb != null)
            {
               saveUserinfoCb(false);
            }
            return;
         }
         if(this.saveUserinfoCb != null)
         {
            this.saveUserinfoCb(true,param1["credit_id"]);
         }
      }
      
      public function checkPromotioncode(param1:String, param2:Function) : void
      {
         this.promocodeCb = param2;
         startUpdate(checkPromotioncodeFinish,{"promotion_code":param1},"promotioncodes/checkCode");
      }
      
      private function checkPromotioncodeFinish(param1:Object) : void
      {
         if(promocodeCb != null)
         {
            promocodeCb(param1);
            promocodeCb = null;
         }
      }
      
      public function deviceSaveStart(param1:Function = null) : void
      {
         var _loc2_:Date = null;
         var _loc4_:MD5 = null;
         this.deviceSaveCb = param1;
         app.latestAppStart = new Date();
         var _loc3_:Object = {};
         if(getSetting("app_id") == "null" || String(getSetting("app_id")).length <= 1)
         {
            app.firstStart = true;
            _loc2_ = new Date();
            _loc4_ = new MD5();
            _loc3_.app_id = Hex.fromArray(_loc4_.hash(Hex.toArray(String(_loc2_.time) + randomRange(0,1000000000)))).substr(randomRange(0,3),randomRange(12,20));
            setSetting("app_id",_loc3_.app_id);
         }
         else
         {
            _loc3_.app_id = String(getSetting("app_id"));
         }
         _loc3_.firstStart = app.firstStart;
         _loc3_.os = app.config.os;
         _loc3_.language = app.config.device_lang;
         _loc3_.device_string = app.config.device_string;
         _loc3_.push_id = String(getSetting("push_id"));
         startUpdate(deviceSaveFinish,_loc3_,"devices/saveInfo");
      }
      
      public function savePushId(param1:String) : void
      {
         setSetting("push_id",param1);
         deviceSaveStart();
      }
      
      public function deviceSaveFinish(param1:Object) : void
      {
         if(param1 != null && param1["con_error"] != null)
         {
            setTimeout(deviceSaveStart,300000);
            if(this.deviceSaveCb != null)
            {
               this.deviceSaveCb(null);
               this.deviceSaveCb = null;
            }
            return;
         }
         if(param1 != null && param1["success"] != false)
         {
            this.saveSettings(param1);
            if(this.deviceSaveCb != null)
            {
               this.deviceSaveCb(param1);
               this.deviceSaveCb = null;
            }
         }
         else if(this.deviceSaveCb != null)
         {
            this.deviceSaveCb(null);
            this.deviceSaveCb = null;
         }
      }
      
      private function saveSettings(param1:Object) : void
      {
         var _loc2_:Date = null;
         if(int(this.getSetting("premium_currency_init")) == 0)
         {
            if(param1["premium_currency_start"] != null && param1["premium_currency_start"] > 0)
            {
               this.setSetting("premium_currency_init",param1["premium_currency_start"],false);
               this.setSetting("currency",param1["premium_currency_start"],false);
               this.setSetting("lifes",param1["lifes_start"],false);
               this.setSetting("lifes_max",param1["lifes_start"],false);
               app.dispatchCurrencyChange();
            }
         }
         if(param1["abtest_id"] != null && param1["abtest_id"] != false)
         {
            this.setSetting("abtest_id",param1["abtest_id"],false);
         }
         this.setSetting("turns_buy_amount",param1["turns_buy_amount"],false);
         this.setSetting("turns_buy_price",param1["turns_buy_price"],false);
         this.setSetting("block_unlock_cost",param1["block_unlock_cost"],false);
         this.setSetting("ads_vungle_active",param1["ads_vungle_active"],false);
         this.setSetting("ads_adcolony_active",param1["ads_adcolony_active"],false);
         this.setSetting("ads_admob_active",param1["ads_admob_active"],false);
         this.setSetting("ads_ironsource_active",param1["ads_ironsource_active"],false);
         this.setSetting("ads_time_between",param1["ads_time_between"] * 1000,false);
         this.setSetting("lifes_cd",param1["lifes_cd"],false);
         this.setSetting("start_offer_price",param1["start_offer_price"],false);
         this.setSetting("start_offer_price_real",param1["start_offer_price_real"],false);
         this.setSetting("start_offer_amount",param1["start_offer_amount"],false);
         this.setSetting("start_offer_amount_hearts",param1["start_offer_amount_hearts"],false);
         this.setSetting("start_offer_time",param1["start_offer_time"],false);
         this.setSetting("inapp_offer_time",param1["inapp_offer_time_new"],false);
         this.setSetting("moerder_tipp_costs_4",param1["moerder_tipp_costs_4"],false);
         this.setSetting("moerder_tipp_costs_5",param1["moerder_tipp_costs_5"],false);
         this.setSetting("moerder_tipp_costs_6",param1["moerder_tipp_costs_6"],false);
         this.setSetting("timeout_settings",param1["timeout_settings"],false);
         this.setSetting("timeout_lifecd",param1["timeout_lifecd"],false);
         this.setSetting("ad_double_rewards",param1["ad_double_rewards"],false);
         this.setSetting("bonusturns_active",param1["bonusturns_active"],false);
         this.setSetting("bonusturns_amount",param1["bonusturns_amount"],false);
         this.setSetting("ad_blockunlock",param1["ad_blockunlock"],false);
         this.setSetting("ad_starunlock",param1["ad_starunlock"],false);
         this.setSetting("share_heart_reward",param1["share_heart_reward"],false);
         this.setSetting("share_heart_whatsapp_reward",param1["share_heart_whatsapp_reward"],false);
         this.setSetting("ad_bics_limit",param1["ad_bics_limit"],false);
         this.setSetting("ad_bics",param1["ad_bics"],false);
         this.setSetting("backgroundload",param1["backgroundload"],false);
         this.setSetting("testerlink_url",param1["testerlink_url"],false);
         this.setSetting("testerlink_desc",param1["testerlink_desc"],false);
         this.setSetting("turns_adview",param1["turns_adview"],false);
         this.setSetting("turns_adview_limit",param1["turns_adview_limit"],false);
         this.setSetting("premium_answers",param1["premium_answers"],false);
         this.setSetting("premium_links",param1["premium_links"],false);
         this.setSetting("premium_notes",param1["premium_notes"],false);
         this.setSetting("premium_galleries",param1["premium_galleries"],false);
         this.setSetting("premium_media",param1["premium_media"],false);
         this.setSetting("bannerads_active",param1["bannerads_active"],false);
         this.setSetting("bannerads_position_y",param1["bannerads_position_y"],false);
         this.setSetting("bannerads_node_first",param1["bannerads_node_first"],false);
         this.setSetting("bannerads_node_interval",param1["bannerads_node_interval"],false);
         this.setSetting("adunit_ios",param1["adunit_ios"],false);
         this.setSetting("adunit_android",param1["adunit_android"],false);
         this.setSetting("adunit_banner_ios",param1["adunit_banner_ios"],false);
         this.setSetting("adunit_banner_android",param1["adunit_banner_android"],false);
         this.setSetting("ad_bics_noad",param1["ad_bics_noad"],false);
         this.setSetting("ask_idfa",param1["ask_idfa"],false);
         this.setSetting("interstitial_timeout",param1["interstitial_timeout"],false);
         this.setSetting("gallery_preview_type",param1["gallery_preview_type"],false);
         this.setSetting("bgloadsortpreload",param1["bgloadsortpreload"],false);
         this.setSetting("stats_backgroundloads",param1["stats_backgroundloads"],false);
         app.log("settings: " + JSON.stringify(param1));
         if(app.firstStart)
         {
            this.setSetting("writingspeed",param1["writingspeed_default"],false);
         }
         if(param1["iaps_lifes"] != null)
         {
            app.iapsLifesModel.updateIaps(param1["iaps_lifes"]);
         }
         if(int(this.getSetting("start_offer_start")) == 0 && app.gamecategoriesModel.getUnlockedCategories().length > 0)
         {
            _loc2_ = new Date();
            this.setSetting("start_offer_start",_loc2_.time,false);
            dispatchInappEventStart();
         }
         if(param1["episodesettings"] != null)
         {
            app.episodesettingsModel.setSettings(param1["episodesettings"]);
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
      
      public function setLanguage(param1:String) : void
      {
         var _loc2_:Object = null;
         app.log("Setting setLanguage " + param1);
         setSetting("language",param1);
         if(app.variablesModel != null)
         {
            _loc2_ = app.variablesModel.getVariableByName("language");
            if(_loc2_ != null)
            {
               _loc2_.value = param1;
               app.variablesModel.saveVariable(_loc2_);
            }
         }
         deviceSaveStart();
      }
      
      public function getSupportedLanguages() : Array
      {
         var _loc2_:int = 0;
         var _loc6_:Array = null;
         var _loc3_:String = null;
         var _loc4_:int = 0;
         var _loc5_:Array = [];
         var _loc1_:String = String(app.settingsModel.getSetting("language_choices"));
         var _loc7_:int = int(app.settingsModel.getSetting("abtest_id"));
         if(false && _loc1_ != null && _loc1_ != "" && _loc1_ != "null")
         {
            _loc6_ = _loc1_.split(",");
            _loc2_ = 0;
            while(_loc2_ < _loc6_.length)
            {
               _loc3_ = StringUtil.trim(_loc6_[_loc2_]);
               _loc4_ = 0;
               while(_loc4_ < app.config.langs.length)
               {
                  if(_loc3_ == app.config.langs[_loc4_].lang)
                  {
                     _loc5_.push(app.config.langs[_loc4_]);
                     break;
                  }
                  _loc4_++;
               }
               _loc2_++;
            }
         }
         else
         {
            _loc5_ = app.config.langs;
         }
         return _loc5_;
      }
      
      public function getLangugeString() : String
      {
         return String(this.getSetting("language"));
      }
      
      public function switchLanguage(param1:String) : void
      {
         app.log("Settings switchLanguage " + param1);
         app.db.exec("UPDATE settings SET language = \'\'",switchLanguageFinish);
      }
      
      private function switchLanguageFinish(param1:Number = 0) : void
      {
         app.log("switchLanguageFinish");
         restartGame();
      }
      
      public function hasFlat() : Boolean
      {
         var _loc1_:Number = NaN;
         if(app.inAppModel.isSubscriptionActive(true))
         {
            return true;
         }
         _loc1_ = int(app.settingsModel.getSetting("has_flatrate"));
         if(_loc1_ == 1)
         {
            return true;
         }
         return false;
      }
      
      public function hasPremium() : Boolean
      {
         var _loc1_:Number = NaN;
         if(app.inAppModel.isSubscriptionActive())
         {
            return true;
         }
         _loc1_ = int(int(app.settingsModel.getSetting("premium")) || int(app.settingsModel.getSetting("has_flatrate")));
         if(_loc1_ == 1)
         {
            return true;
         }
         return false;
      }
      
      public function onExecFinish(param1:int = 0) : void
      {
         dispatchEventWith("modelWasUpdated");
      }
      
      public function updateSetting(param1:String, param2:Object) : void
      {
         app.db.exec("UPDATE settings SET " + param1 + " = \'" + param2 + "\'",onExecFinish);
      }
      
      public function updateAllSettings() : void
      {
         app.log("updateAllSettings");
         var _loc2_:String = "UPDATE settings SET ";
         var _loc1_:Boolean = false;
         for(var _loc3_:String in this.settings)
         {
            if(_loc1_)
            {
               _loc2_ += ",";
            }
            _loc2_ += _loc3_ + "=\'" + this.settings[_loc3_] + "\'";
            _loc1_ = true;
         }
         app.db.exec(_loc2_,onExecFinish);
      }
      
      public function settingExists(param1:String) : Boolean
      {
         return settings.hasOwnProperty(param1);
      }
      
      public function getSetting(param1:String) : Object
      {
         if(settings != null && settings[param1] != null)
         {
            return settings[param1];
         }
         return null;
      }
      
      public function setSetting(param1:String, param2:Object, param3:Boolean = true) : void
      {
         if(param2 == null)
         {
            return;
         }
         try
         {
            settings[param1] = param2;
            if(param3)
            {
               updateSetting(param1,param2);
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

