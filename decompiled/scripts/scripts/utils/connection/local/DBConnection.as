package utils.connection.local
{
   import flash.data.SQLConnection;
   import flash.events.Event;
   import flash.events.SQLErrorEvent;
   import flash.events.SQLEvent;
   import flash.filesystem.File;
   import flash.net.URLLoader;
   import flash.net.URLRequest;
   import flash.utils.ByteArray;
   
   public class DBConnection
   {
      
      private static var instance:DBConnection;
      
      private var _app:App;
      
      private var _con:SQLConnection;
      
      private var newDB:Boolean = false;
      
      private var loadedData:Array;
      
      private var myLoader:URLLoader;
      
      private var dbCSV:Array;
      
      private var currentCSV:String;
      
      private var stmtObj:Array = [];
      
      private var stmtQueue:Array = [];
      
      private var currentStmt:Object = null;
      
      public var transactionIsRunning:Boolean = false;
      
      public function DBConnection()
      {
         var _loc3_:File = null;
         var _loc1_:File = null;
         var _loc4_:File = null;
         var _loc2_:ByteArray = null;
         super();
         _app = App.getInstance();
         _con = new SQLConnection();
         _con.addEventListener("open",this.onSuccessOpen);
         _con.addEventListener("error",this.OnFailureOpen);
         _loc3_ = File.applicationDirectory.resolvePath("assets/db/TheSignDB.db");
         _loc1_ = File.applicationStorageDirectory.resolvePath("assets/db/TheSignDB.db");
         _app.log("DB location " + _loc1_.nativePath,false);
         if(!_loc1_.exists)
         {
            try
            {
               _loc3_.copyTo(_loc1_);
            }
            catch(error:Error)
            {
            }
         }
         _loc4_ = _loc1_;
         try
         {
            _loc2_ = new ByteArray();
            _loc2_.writeUTFBytes("f4G2cvJtFEB2vQT!");
            _con.openAsync(_loc4_,"create",null,false,4096,_loc2_);
         }
         catch(error:Error)
         {
         }
      }
      
      public static function getInstance() : DBConnection
      {
         if(instance == null)
         {
            instance = new DBConnection();
         }
         return instance;
      }
      
      private function onSuccessOpen(param1:SQLEvent) : void
      {
         _con.removeEventListener("open",onSuccessOpen);
         _con.removeEventListener("error",OnFailureOpen);
         log("Database successfully connected");
         if(newDB)
         {
            prepareNewDBCreate();
         }
         else
         {
            _app.init();
         }
      }
      
      private function prepareNewDBStart(param1:Boolean = true) : void
      {
         log("prepareNewDBStart");
         dbCSV = [];
         dbCSV.push("chapters");
         dbCSV.push("chat_kinds");
         dbCSV.push("chat_types");
         dbCSV.push("gameboosts");
         dbCSV.push("gamecategories");
         dbCSV.push("gamelevels");
         dbCSV.push("iaps");
         dbCSV.push("iaps_lifes");
         dbCSV.push("links");
         dbCSV.push("nodes");
         dbCSV.push("notes");
         dbCSV.push("settings");
         dbCSV.push("texts");
         dbCSV.push("tutorials");
         dbCSV.push("variables");
         dbCSV.push("backgroundloads");
         dbCSV.push("chapter_groups");
         dbCSV.push("galleries");
         prepareNewDBLoad();
      }
      
      private function prepareNewDBCreate() : void
      {
         var _loc1_:Array = [];
         _loc1_.push("CREATE TABLE push_texts (id INTEGER PRIMARY KEY AUTOINCREMENT, title_token TEXT, gamecategory_id INTEGER DEFAULT (0), target_time TEXT, time_intervall TEXT, text_token TEXT);");
         _loc1_.push("CREATE TABLE chapters ( id INTEGER PRIMARY KEY AUTOINCREMENT, sort INTEGER DEFAULT (0), chapter_id INTEGER DEFAULT (0), day TEXT DEFAULT (0), start TEXT DEFAULT (0), activationcode TEXT, activationcode_active INTEGER DEFAULT (0), is_active INTEGER DEFAULT (0), chat_kind_id INTEGER DEFAULT (0), online_status INTEGER DEFAULT (0), chat_type_id INTEGER DEFAULT (0), is_active_default INTEGER DEFAULT (0), individuelles_angebot INTEGER DEFAULT (0), chapter_group_id INTEGER DEFAULT (0), time_start TEXT ); ");
         _loc1_.push("CREATE TABLE chat_kinds ( id INTEGER PRIMARY KEY AUTOINCREMENT, username_left TEXT, username_right TEXT, text_id TEXT ); ");
         _loc1_.push("CREATE TABLE chat_types ( id INTEGER PRIMARY KEY AUTOINCREMENT, sort INTEGER DEFAULT 0, name TEXT DEFAULT 0, username_left TEXT DEFAULT 0, atlas TEXT, active INTEGER, default_type INTEGER, payload TEXT, username_right TEXT, is_available INTEGER DEFAULT (0), relationship INTEGER DEFAULT (0), description TEXT, securechat INTEGER DEFAULT (0), avatar TEXT, chatlist_show INTEGER DEFAULT (0), online_status INTEGER DEFAULT (0), online_status_default INTEGER DEFAULT (0), offline_text TEXT, online_status_list INTEGER DEFAULT (0), active_default INTEGER DEFAULT (0), relationship_default INTEGER DEFAULT (0), online_status_list_default INTEGER DEFAULT (0), offline_text_default TEXT, gallery_group_id INTEGER DEFAULT (0), gallery_unlocked INTEGER DEFAULT (0), like_1 TEXT, like_2 TEXT, like_3 TEXT, like_4 TEXT, like_5 TEXT, has_like INTEGER DEFAULT (0), is_groupchat INTEGER DEFAULT (0), note TEXT, color_groupchat TEXT, note_default TEXT ); ");
         _loc1_.push("CREATE TABLE gameboosts ( id INTEGER PRIMARY KEY AUTOINCREMENT, type TEXT, amount INTEGER DEFAULT (0) ); ");
         _loc1_.push("CREATE TABLE gamecategories ( id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT, type TEXT, goal INTEGER DEFAULT (0), active INTEGER DEFAULT (0), unlocked INTEGER DEFAULT (0), cost_skip TEXT, reward_end_value TEXT, reward_end_type TEXT, reward_received INTEGER DEFAULT (0), boost_activation TEXT, node_id INTEGER DEFAULT (0) ); ");
         _loc1_.push("CREATE TABLE gamelevels ( id INTEGER PRIMARY KEY AUTOINCREMENT, category_id INTEGER, turns_max TEXT, stars_needed INTEGER, stars_max INTEGER, playingfield TEXT, colors TEXT, goals TEXT, blocks TEXT, stars_earned INTEGER DEFAULT (0), extrablocks TEXT, sort INTEGER DEFAULT (0), stars_pct TEXT, boost_activation TEXT, tresor_rewards TEXT, popup_image TEXT, popup_content TEXT, popup_shown INTEGER DEFAULT (0), unlock_tries INTEGER DEFAULT 0, bonusturns INTEGER DEFAULT 0, difficulty TEXT ); ");
         _loc1_.push("CREATE TABLE iaps ( id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT, identifier TEXT, price TEXT, subtitle TEXT, icon TEXT, sort INTEGER DEFAULT (0), quantity INTEGER DEFAULT (0), price_real TEXT, heart_iap INTEGER DEFAULT 0, gallery_iap INTEGER DEFAULT (0), heart_flat INTEGER DEFAULT (0), gallery_flat INTEGER DEFAULT (0), starteroffer INTEGER DEFAULT (0), price_old TEXT, flat INTEGER DEFAULT (0), premium INTEGER DEFAULT (0), special INTEGER DEFAULT (0), iap_type TEXT ); ");
         _loc1_.push("CREATE TABLE iaps_lifes ( id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT, identifier TEXT, price INTEGER DEFAULT (0), icon TEXT, sort INTEGER DEFAULT (0), quantity INTEGER DEFAULT (0), kind TEXT ); ");
         _loc1_.push("CREATE TABLE links ( id INTEGER PRIMARY KEY AUTOINCREMENT, text_id TEXT, chat_type_id INTEGER, link_url TEXT, read INTEGER DEFAULT (0), text_smiley TEXT, text_smileycount TEXT, is_premium INTEGER DEFAULT (0) ); ");
         _loc1_.push("CREATE TABLE logs ( id INTEGER PRIMARY KEY AUTOINCREMENT, log_entry TEXT, created TEXT, sort INTEGER ); ");
         _loc1_.push("CREATE TABLE media ( id INTEGER PRIMARY KEY AUTOINCREMENT, kind TEXT, text_id INTEGER DEFAULT (0), filename TEXT, chat_type_id INTEGER DEFAULT (0), name_anruf TEXT, avatar_anruf TEXT, read INTEGER DEFAULT (0), filename_preview TEXT, showinprofile INTEGER DEFAULT (0), avatar_name TEXT, text_identifier TEXT, title_identifier TEXT, is_premium INTEGER DEFAULT (0) ); ");
         _loc1_.push("CREATE TABLE nodes ( id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL UNIQUE, chapter_id INTEGER DEFAULT 1, type TEXT, payload TEXT DEFAULT -1, status TEXT DEFAULT -1, sort INTEGER DEFAULT 0, date_start TEXT, date_delay INTEGER, read INTEGER, chat_type_id INTEGER, modified TEXT, day INTEGER DEFAULT (0), clicks INTEGER DEFAULT (0), type_default TEXT ); ");
         _loc1_.push("CREATE TABLE notes ( id INTEGER PRIMARY KEY AUTOINCREMENT, text_id TEXT, chat_type_id INTEGER, filename TEXT, read INTEGER DEFAULT (0), text_smiley TEXT, text_smileycount TEXT, is_premium INTEGER DEFAULT (0) ); ");
         _loc1_.push("CREATE TABLE phonecalls ( filename TEXT, text_id TEXT, id INTEGER PRIMARY KEY AUTOINCREMENT, has_clicked INTEGER DEFAULT (0) ); ");
         _loc1_.push("CREATE TABLE settings ( id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL UNIQUE DEFAULT 0, app_id TEXT, version INTEGER, gallery_preview_type TEXT, language TEXT, premium INTEGER, sound INTEGER DEFAULT 0, localtime INTEGER DEFAULT 0, app_init INTEGER, push_id TEXT, node_sort INTEGER DEFAULT (0), push_auth TEXT, currency INTEGER DEFAULT (0), activationcode TEXT, premium_currency_init INTEGER DEFAULT (0), current_day INTEGER DEFAULT (1), current_chatkind INTEGER DEFAULT (0), lifes INTEGER DEFAULT (0), lifes_max INTEGER DEFAULT (0), turns_buy_amount INTEGER DEFAULT (0), turns_buy_price INTEGER DEFAULT (0), block_unlock_cost INTEGER DEFAULT (0), game_playing INTEGER DEFAULT (0), ads_vungle_active INTEGER DEFAULT (0), ads_adcolony_active INTEGER DEFAULT (0), ads_time_between INTEGER DEFAULT (0), latest_adtype TEXT, latest_ad INTEGER DEFAULT (0), lifes_cd INTEGER DEFAULT (0), inapp_offer_start INTEGER DEFAULT 0, inapp_offer_price TEXT DEFAULT \'\', inapp_offer_amount INTEGER DEFAULT 0, inapp_offer_time INTEGER DEFAULT 0, inapp_offer_bought INTEGER DEFAULT 0, has_flatrate INTEGER DEFAULT 0, moerder_tipp_costs_4 INTEGER DEFAULT 0, moerder_tipp_costs_5 INTEGER DEFAULT 0, moerder_tipp_costs_6 INTEGER DEFAULT 0, moerder_tipp_current TEXT DEFAULT \'\', moerder_choice_active INTEGER DEFAULT 0, moerder_choice_latest INTEGER DEFAULT 0, timeout_settings INTEGER DEFAULT 300, timeout_lifecd INTEGER DEFAULT 60, ads_admob_active INTEGER DEFAULT 1, ads_ironsource_active INTEGER DEFAULT 1, ad_double_rewards INTEGER DEFAULT 0, bonusturns_active INTEGER DEFAULT 1, inapp_offer_amount_hearts INTEGER DEFAULT 0, bonusturns_amount INTEGER DEFAULT 0, ad_blockunlock INTEGER DEFAULT 0, ad_starunlock INTEGER DEFAULT 0, share_heart_reward INTEGER DEFAULT 0, share_heart_finished INTEGER DEFAULT 0, share_heart_whatsapp_reward INTEGER DEFAULT 0, share_heart_whatsapp_finished INTEGER DEFAULT 0, version_initial INTEGER DEFAULT 0, ad_bics_limit INTEGER DEFAULT 0, ad_bics INTEGER DEFAULT 0, ad_bics_latest TEXT DEFAULT \'\', ad_bics_count INTEGER DEFAULT 0, payment_offer_start INTEGER DEFAULT (0), inapp_offer_identifier TEXT, payment_offer_amount INTEGER DEFAULT (0), payment_offer_time INTEGER DEFAULT (0), skip_delays INTEGER DEFAULT (0), start_offer_start INTEGER DEFAULT (0), start_offer_price TEXT, start_offer_amount INTEGER DEFAULT (0), start_offer_amount_hearts INTEGER DEFAULT (0), start_offer_bought INTEGER DEFAULT (0), start_offer_time INTEGER DEFAULT (0), abtest_id INTEGER DEFAULT -1, appupdate_id INTEGER DEFAULT 0, start_offer_price_real TEXT, heart_flatrate INTEGER DEFAULT 0, activationcode_call TEXT, puzzleriddle TEXT, dicegame_active INTEGER DEFAULT (0), dicegame_playerpos INTEGER DEFAULT (1), minigame_latestresult TEXT, phonecall_speaker INTEGER DEFAULT (1), backgroundload INTEGER DEFAULT (1), testerlink_url TEXT, testerlink_desc TEXT, username TEXT, galleryflat INTEGER DEFAULT (0), genderchoice INTEGER DEFAULT (0), writingspeed TEXT DEFAULT normal, premium_answers INTEGER DEFAULT (0), premium_links INTEGER DEFAULT (0), premium_notes INTEGER DEFAULT (0), premium_galleries INTEGER DEFAULT (0), premium_media INTEGER DEFAULT (0), turns_adview INTEGER DEFAULT (0), turns_adview_limit INTEGER DEFAULT (0), node_time TEXT, bannerads_active INTEGER NOT NULL DEFAULT 0, bannerads_position_y TEXT DEFAULT \'\', bannerads_node_first TEXT DEFAULT \'\', bannerads_node_interval TEXT DEFAULT \'\', bannerads_node_count INTEGER NOT NULL DEFAULT 0, bannerads_start_reached INTEGER NOT NULL DEFAULT 0, adunit_ios TEXT, adunit_android TEXT, adunit_banner_ios TEXT, adunit_banner_android TEXT, ad_bics_noad INTEGER NOT NULL DEFAULT 0, ask_idfa INTEGER NOT NULL DEFAULT 0, interstitial_timeout INTEGER NOT NULL DEFAULT 0, bgloadsortpreload INTEGER DEFAULT 0, stats_backgroundloads INTEGER DEFAULT 0, sub_reward_received INTEGER DEFAULT 0 ); ");
         _loc1_.push("CREATE TABLE texts ( id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL UNIQUE, identifier TEXT, language TEXT, text TEXT, modified TEXT ); ");
         _loc1_.push("CREATE TABLE tutorials ( id INTEGER PRIMARY KEY AUTOINCREMENT, kind TEXT, status INTEGER DEFAULT (0) ); ");
         _loc1_.push("CREATE TABLE variables ( id INTEGER PRIMARY KEY AUTOINCREMENT NOT NULL UNIQUE, type TEXT, name TEXT, value TEXT, value_default TEXT, keep_on_restart INTEGER DEFAULT (0) ); ");
         _loc1_.push("CREATE TABLE backgroundloads ( id INTEGER PRIMARY KEY AUTOINCREMENT, day INTEGER, sort INTEGER, filetype TEXT, filename TEXT, filesize TEXT, status TEXT, translated INTEGER DEFAULT (0), init INTEGER DEFAULT (0), lang TEXT, loadtries INTEGER DEFAULT (0), gender TEXT, languages TEXT ); ");
         _loc1_.push("CREATE TABLE chapter_groups ( id INTEGER PRIMARY KEY AUTOINCREMENT, next_chapter_id INTEGER ); ");
         _loc1_.push("CREATE TABLE galleries ( id INTEGER PRIMARY KEY AUTOINCREMENT, gallery_group_id INTEGER, description TEXT, is_unlocked INTEGER DEFAULT (0), filepath TEXT, filename TEXT, is_available INTEGER DEFAULT (0), is_unlocked_default INTEGER DEFAULT (0), is_available_default INTEGER DEFAULT (0), title TEXT, sort INTEGER DEFAULT (0), status TEXT, loadtries INTEGER DEFAULT (0), filetype TEXT, filesize TEXT, lang TEXT DEFAULT [default], gallery_id INTEGER, filename_preview TEXT, status_preview TEXT, loadtries_preview TEXT, filename_preview_premium TEXT, status_preview_premium TEXT, loadtries_preview_premium TEXT, is_premium INTEGER DEFAULT (0) ); ");
         _loc1_.push("CREATE TABLE adunits (id INTEGER PRIMARY KEY AUTOINCREMENT, adunit TEXT, type TEXT);");
         _loc1_.push("CREATE TABLE episodesettings ( id INTEGER PRIMARY KEY AUTOINCREMENT, language TEXT, episode_1_active INTEGER, episode_2_active INTEGER, episode_3_active INTEGER, episode_4_active INTEGER, episode_5_active INTEGER, episode_1_start TEXT, episode_2_start TEXT, episode_3_start TEXT, episode_4_start TEXT, episode_5_start TEXT, store_ios TEXT, store_android TEXT, link_fb TEXT, link_insta TEXT, link_tiktok TEXT, link_forum TEXT );");
         _loc1_.push("CREATE TABLE reflinks ( id INTEGER PRIMARY KEY AUTOINCREMENT, filepath TEXT, filename TEXT, url TEXT, title_token TEXT, text_token TEXT, status TEXT, loadtries INTEGER NOT NULL DEFAULT 0, sort INTEGER NOT NULL DEFAULT 0, premiumcode TEXT, premiumcode_value TEXT ); ");
         transaction(_loc1_,prepareNewDBStart);
      }
      
      private function prepareNewDBLoad(param1:Boolean = true) : void
      {
         if(dbCSV == null || dbCSV.length <= 0)
         {
            return;
         }
         currentCSV = dbCSV.pop();
         var _loc2_:URLRequest = new URLRequest(File.applicationDirectory.resolvePath("assets/db/csv/" + currentCSV + ".csv").url);
         loadedData = [];
         myLoader = new URLLoader();
         myLoader.addEventListener("complete",prepareNewDB);
         myLoader.load(_loc2_);
      }
      
      private function prepareNewDB(param1:Event) : void
      {
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc4_:String = null;
         log("load " + currentCSV);
         var _loc2_:Array = [];
         loadedData = myLoader.data.split(/\r\n|\n|\r/);
         _loc6_ = 0;
         while(_loc6_ < loadedData.length)
         {
            if(!(loadedData[_loc6_] == "" || loadedData[_loc6_] == null || !loadedData[_loc6_]))
            {
               loadedData[_loc6_] = loadedData[_loc6_].split(";");
            }
            _loc6_++;
         }
         var _loc3_:String = "INSERT INTO " + currentCSV + " (";
         _loc6_ = 0;
         while(_loc6_ < loadedData[0].length)
         {
            if(loadedData[0][_loc6_ + 1] != null)
            {
               _loc3_ += String(loadedData[0][_loc6_]) + ",";
            }
            else
            {
               _loc3_ += String(loadedData[0][_loc6_]);
            }
            _loc6_++;
         }
         _loc3_ += ") VALUES (";
         var _loc5_:RegExp = /'/g;
         _loc6_ = 1;
         while(_loc6_ < loadedData.length)
         {
            if(!(loadedData[_loc6_] == "" || loadedData[_loc6_] == null || !loadedData[_loc6_]))
            {
               _loc4_ = _loc3_;
               _loc7_ = 0;
               while(_loc7_ < loadedData[_loc6_].length)
               {
                  if(loadedData[_loc6_][_loc7_ + 1] != null)
                  {
                     _loc4_ += "\'" + String(loadedData[_loc6_][_loc7_]).replace(_loc5_,"\'\'") + "\',";
                  }
                  else
                  {
                     _loc4_ += "\'" + String(loadedData[_loc6_][_loc7_]).replace(_loc5_,"\'\'") + "\'";
                  }
                  _loc7_++;
               }
               _loc4_ += ")";
               _loc2_.push(_loc4_);
            }
            _loc6_++;
         }
         transaction(_loc2_,prepareNewDBLoad);
      }
      
      private function OnFailureOpen(param1:SQLErrorEvent) : void
      {
         _con.removeEventListener("open",onSuccessOpen);
         _con.removeEventListener("error",OnFailureOpen);
         log("Database connection failed");
      }
      
      public function execNextStmt() : void
      {
         var _loc2_:DBTransaction = null;
         if(stmtQueue.length == 0 || Boolean(con.inTransaction) || transactionIsRunning || currentStmt != null && currentStmt.type == "transaction")
         {
            this.currentStmt = null;
            return;
         }
         this.currentStmt = stmtQueue.shift();
         var _loc1_:DBStatement = this.getStmtObject();
         switch(currentStmt.type)
         {
            case "query":
               _loc1_.query(currentStmt.stmt,currentStmt.cb,currentStmt.log);
               break;
            case "exec":
               _loc1_.exec(currentStmt.stmt,currentStmt.cb,currentStmt.log);
               break;
            case "transaction":
               transactionIsRunning = true;
               _loc2_ = new DBTransaction(currentStmt.stmt,currentStmt.cb,currentStmt.showProgress,currentStmt.pool_size);
         }
      }
      
      private function getStmtObject() : DBStatement
      {
         var _loc1_:DBStatement = null;
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < this.stmtObj.length)
         {
            if(DBStatement(this.stmtObj[_loc2_]).isReady)
            {
               _loc1_ = DBStatement(this.stmtObj[_loc2_]);
               break;
            }
            _loc2_++;
         }
         if(_loc1_ == null)
         {
            _loc1_ = new DBStatement();
            this.stmtObj.push(_loc1_);
         }
         return _loc1_;
      }
      
      public function query(param1:String, param2:Function = null, param3:Boolean = true) : void
      {
         stmtQueue.push({
            "type":"query",
            "stmt":param1,
            "cb":param2,
            "log":param3
         });
         this.execNextStmt();
      }
      
      public function exec(param1:String, param2:Function = null, param3:Boolean = true) : void
      {
         stmtQueue.push({
            "type":"exec",
            "stmt":param1,
            "cb":param2,
            "log":param3
         });
         this.execNextStmt();
      }
      
      public function transaction(param1:Array, param2:Function = null, param3:Boolean = false, param4:int = 1) : void
      {
         stmtQueue.push({
            "type":"transaction",
            "stmt":param1,
            "cb":param2,
            "showProgress":param3,
            "pool_size":param4
         });
         if(this.currentStmt == null)
         {
            this.execNextStmt();
         }
      }
      
      public function get con() : SQLConnection
      {
         return _con;
      }
      
      public function log(param1:String, param2:Boolean = true) : void
      {
      }
   }
}

