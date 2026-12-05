package
{
   import flash.events.Event;
   import flash.filesystem.File;
   import flash.net.URLLoader;
   import flash.net.URLRequest;
   
   public class DBPatcher
   {
      
      private var _app:App;
      
      private var _next_version:int;
      
      private var _current_version:int;
      
      private var _newest_version:int;
      
      private var _callback:Function;
      
      private var stmts:Array;
      
      private var loadedData:Array;
      
      private var myLoader:URLLoader;
      
      private var currentCSV:String;
      
      private var currentCSVType:String;
      
      private var csvQueue:Array;
      
      private var cb:Function;
      
      public function DBPatcher(cb:Function = null)
      {
         super();
         _app = App.getInstance();
         _callback = cb;
         init();
      }
      
      private function init() : void
      {
         _current_version = Number(_app.settingsModel.getSetting("version"));
         _newest_version = 36;
         if(_current_version >= _newest_version)
         {
            log("No DB patch needed: " + _current_version + " = " + _newest_version);
            if(_callback != null)
            {
               _callback();
            }
            return;
         }
         applyPatch();
      }
      
      public function applyPatch(res:Object = null) : void
      {
         if(_current_version >= _newest_version)
         {
            log("DB patch completed: " + _current_version + " = " + _newest_version);
            _app.settingsModel.reloadSettings();
            if(_callback != null)
            {
               _callback();
            }
            return;
         }
         _app.startLoading();
         next_version = _current_version + 1;
         csvQueue = [];
         switch(next_version)
         {
            case 2:
               startPatch2();
               break;
            case 3:
               startPatch3();
               break;
            case 4:
               startPatch4();
               break;
            case 5:
               startPatch5();
               break;
            case 6:
               startPatch6();
               break;
            case 7:
               startPatch7();
               break;
            case 8:
               startPatch8();
               break;
            case 9:
               startPatch9();
               break;
            case 10:
               startPatch10();
               break;
            case 11:
               startPatch11();
               break;
            case 12:
               startPatch12();
               break;
            case 13:
               startPatch13();
               break;
            case 14:
               startPatch14();
               break;
            case 15:
               startPatch15();
               break;
            case 16:
               startPatch16();
               break;
            case 17:
               startPatch17();
               break;
            case 18:
               startPatch18();
               break;
            case 19:
               startPatch19();
               break;
            case 20:
               startPatch20();
               break;
            case 21:
               startPatch21();
               break;
            case 22:
               startPatch22();
               break;
            case 23:
               startPatch23();
               break;
            case 24:
               startPatch24();
               break;
            case 25:
               startPatch25();
               break;
            case 26:
               startPatch26();
               break;
            case 27:
               startPatch27();
               break;
            case 28:
               startPatch28();
               break;
            case 29:
               startPatch29();
               break;
            case 30:
               startPatch30();
               break;
            case 31:
               startPatch31();
               break;
            case 32:
               startPatch32();
               break;
            case 33:
               startPatch33();
               break;
            case 34:
               startPatch34();
               break;
            case 35:
               startPatch35();
               break;
            case 36:
               startPatch36();
               break;
            default:
               log("No DB patch found: " + _current_version + " = " + _newest_version);
               if(_callback != null)
               {
                  _callback();
               }
               return;
         }
      }
      
      private function startPatch36() : void
      {
         log("startPatch36");
         stmts = [];
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'promocodes_enter_desc\', \'de\', \'Falls du einen Code erhalten hast, kannst du diesen hier eingeben.\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'promocodes_enter_desc\', \'en\', \'If you have received a code, you can enter it here.\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'promocodes_enter_desc\', \'fr\', \'Si vous avez reçu un code, vous pouvez le saisir ici.\')");
         cb = startPatch13Finish;
         startPatch13Finish();
      }
      
      private function startPatch35() : void
      {
         log("startPatch35");
         stmts = [];
         stmts.push("alter table settings add events_chapters integer default 1;");
         stmts.push("alter table settings add events_minigames integer default 1;");
         cb = startPatch13Finish;
         startPatch13Finish();
      }
      
      private function startPatch34() : void
      {
         log("startPatch34");
         stmts = [];
         stmts.push("ALTER TABLE iaps ADD iap_type TEXT;");
         stmts.push("ALTER TABLE settings ADD sub_reward_received INTEGER default 0;");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'WEITER2\', \'de\', \'WEITER\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'WEITER2\', \'en\', \'INFO\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'WEITER2\', \'fr\', \'INFO\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'payitem_subtitle_flatsub\', \'de\', \'Alle Premium-Inhalte + unendlich Bics und Herzen + Minigames überspringen\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'payitem_subtitle_flatsub\', \'en\', \'Includes all Premium contents + unlimited Bics and Hearts + Skip minigames\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'payitem_subtitle_flatsub\', \'fr\', \'Inclut tous les contenus Premium + Bics et Coeurs illimités + Sauter les mini-jeux\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'payitem_price_premiumsub\', \'de\', \'%s / Monat\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'payitem_price_premiumsub\', \'en\', \'%s / Month\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'payitem_price_premiumsub\', \'fr\', \'%s / mois\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'AGB\', \'de\', \'Unsere Nutzungsbestimmungen\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'AGB\', \'en\', \'Our terms and conditions\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'AGB\', \'fr\', \'Nos conditions générales de vente\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'Datenschutz\', \'de\', \'Unsere Datenschutzbestimmungen\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'Datenschutz\', \'en\', \'Our data protection policy\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'Datenschutz\', \'fr\', \'Notre politique de protection des données\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'Abo\', \'de\', \'Abo\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'Abo\', \'en\', \'Abo\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'Abo\', \'fr\', \'Abo\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'premiuminfo_1\', \'de\', \'Zugang zu allen privaten Galerien, Links und Notizen\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'premiuminfo_1\', \'en\', \'Access to all private galleries, links and notes\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'premiuminfo_1\', \'fr\', \'Accès à toutes les galeries privées, aux liens et aux notes\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'premiuminfo_2\', \'de\', \'Kontakt zu den Darstellern über Social Media\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'premiuminfo_2\', \'en\', \'Get access to the social media accounts of our talented actors\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'premiuminfo_2\', \'fr\', \'Contact avec les acteurs via les réseaux sociaux\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'premiuminfo_3\', \'de\', \'Zusätzliche Bilder, Videos und exklusive Antworten\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'premiuminfo_3\', \'en\', \'Additional pictures, videos and exclusive answers\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'premiuminfo_3\', \'fr\', \'Images supplémentaires, vidéos et réponses exclusives\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'premiuminfo_4\', \'de\', \'Unendlich Bics\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'premiuminfo_4\', \'en\', \'Unlimited Bics\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'premiuminfo_4\', \'fr\', \'\tBics illimités\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'premiuminfo_5\', \'de\', \'Unendlich Herzen\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'premiuminfo_5\', \'en\', \'Unlimited Hearts\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'premiuminfo_5\', \'fr\', \'\tCœurs illimités\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'premiuminfo_6\', \'de\', \'Minispiele kostenlos überspringen\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'premiuminfo_6\', \'en\', \'Skip minigames for free\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'premiuminfo_6\', \'fr\', \'Sauter les mini-jeux gratuitement\')");
         cb = startPatch13Finish;
         startPatch13Finish();
      }
      
      private function startPatch33() : void
      {
         log("startPatch33");
         stmts = [];
         stmts.push("ALTER TABLE variables ADD keep_on_restart INTEGER default 0;");
         csvQueue.push({
            "path":"assets/db/csv/update/patch33/nodes_update.csv",
            "table":"nodes",
            "type":"update"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch33/nodes_add.csv",
            "table":"nodes"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch33/texts.csv",
            "table":"texts"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch33/variables_add.csv",
            "table":"variables"
         });
         cb = startPatch13Finish;
         startPatch13Finish();
      }
      
      private function startPatch32() : void
      {
         log("startPatch32");
         stmts = [];
         stmts.push("ALTER TABLE settings ADD bgloadsortpreload INTEGER default 0;");
         stmts.push("ALTER TABLE settings ADD stats_backgroundloads INTEGER default 0;");
         stmts.push("ALTER TABLE backgroundloads ADD sort INTEGER;");
         cb = startPatch13Finish;
         startPatch13Finish();
      }
      
      private function startPatch31() : void
      {
         log("startPatch31");
         stmts = [];
         stmts.push("UPDATE texts SET text = \'Wolf?\' WHERE identifier = 105573;");
         stmts.push("DELETE FROM texts WHERE identifier like \'popup.ad%\'");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'popup.ad.btntext\', \'de\', \'weiter\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'popup.ad.reason.4\', \'de\', \'dein Spielerlebnis zu verbessern\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'popup.ad.reason.3\', \'de\', \'die Werbung gering halten und auf deine Interessen zu optimieren\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'popup.ad.reason.2\', \'de\', \'unsere Spiele weiterhin kostenlos anbieten zu können\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'popup.ad.reason.1\', \'de\', \'weitere, spannende Geschichten zu entwickeln\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'popup.ad.text.2\', \'de\', \'indem du zustimmst hilfst du uns dabei:\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'popup.ad.text.1\', \'de\', \'bei dieser Version von iOS müssen wir um die Erlaubnis bitten deine Werbung zu personalisieren um dein Spielerlebnis zu verbessern.\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'popup.ad.headline\', \'de\', \'Wir bitten um deine Zustimmung\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'popup.ad.btntext\', \'en\', \'Continue\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'popup.ad.reason.4\', \'en\', \'improve your gaming experience\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'popup.ad.reason.3\', \'en\', \'keep ads to a minimum and customize them to your interests\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'popup.ad.reason.2\', \'en\', \'continue to provide our games for free\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'popup.ad.reason.1\', \'en\', \'develop more exciting stories\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'popup.ad.text.2\', \'en\', \'With your permission you help us:\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'popup.ad.text.1\', \'en\', \'With this version of iOS, we need to ask for your permission to personalize your ads to improve your gaming experience.\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'popup.ad.headline\', \'en\', \'We need your permission to continue\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'popup.ad.btntext\', \'fr\', \'continuer\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'popup.ad.reason.4\', \'fr\', \'améliorer ton expérience de jeu\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'popup.ad.reason.3\', \'fr\', \'limiter la publicité et l\'\'optimiser en fonction de tes intérêts\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'popup.ad.reason.2\', \'fr\', \'à continuer à proposer nos jeux gratuitement\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'popup.ad.reason.1\', \'fr\', \'développer d\'\'autres histoires passionnantes\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'popup.ad.text.2\', \'fr\', \'En donnant ton accord, tu nous aides:\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'popup.ad.text.1\', \'fr\', \'avec cette version d\'\'iOS, nous devons demander ton autorisation afin de pouvoir personnaliser les publicités pour améliorer ton expérience de jeu.\')");
         stmts.push("INSERT INTO texts (identifier, language, text) VALUES (\'popup.ad.headline\', \'fr\', \'Nous demandons ton accord\')");
         cb = startPatch13Finish;
         startPatch13Finish();
      }
      
      private function startPatch30() : void
      {
         log("startPatch30");
         stmts = [];
         stmts.push("ALTER TABLE settings add testerlink_url TEXT NULL DEFAULT \'\';");
         stmts.push("ALTER TABLE settings add testerlink_desc TEXT NULL DEFAULT \'\';");
         cb = startPatch13Finish;
         startPatch13Finish();
      }
      
      private function startPatch29() : void
      {
         log("startPatch26");
         stmts = [];
         var username:String = String(_app.settingsModel.getSetting("username"));
         if(!(username == null || username == "null" || username == ""))
         {
            stmts.push("UPDATE texts SET text = replace(text, \'%username%\', \'" + username + "\');");
         }
         cb = startPatch13Finish;
         startPatch13Finish();
      }
      
      private function startPatch28() : void
      {
         log("startPatch27");
         stmts = [];
         stmts.push("DELETE FROM texts WHERE language = \'fr\'");
         csvQueue.push({
            "path":"assets/db/csv/update/patch28/texts.csv",
            "table":"texts"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch28/nodes_new.csv",
            "table":"nodes"
         });
         cb = startPatch13Finish;
         startPatch13Finish();
      }
      
      private function startPatch27() : void
      {
         log("startPatch27");
         stmts = [];
         stmts.push("ALTER TABLE galleries ADD filename_preview_premium TEXT;");
         stmts.push("ALTER TABLE galleries ADD status_preview_premium TEXT;");
         stmts.push("ALTER TABLE galleries ADD loadtries_preview_premium TEXT;");
         stmts.push("ALTER TABLE settings ADD gallery_preview_type TEXT;");
         stmts.push("UPDATE settings SET gallery_preview_type = \'default\';");
         cb = startPatch13Finish;
         startPatch13Finish();
      }
      
      private function startPatch26() : void
      {
         log("startPatch26");
         stmts = [];
         var galleryflat:Number = int(_app.settingsModel.getSetting("galleryflat"));
         if(galleryflat == 1)
         {
            stmts.push("UPDATE galleries SET is_unlocked = 1;");
         }
         var username:String = String(_app.settingsModel.getSetting("username"));
         if(!(username == null || username == "null" || username == ""))
         {
            stmts.push("UPDATE texts SET text = replace(text, \'%username%\', \'" + username + "\');");
         }
         cb = startPatch13Finish;
         startPatch13Finish();
      }
      
      private function startPatch25() : *
      {
         stmts = [];
         stmts.push("DELETE FROM texts WHERE identifier != \'reflink_maintitle\' AND identifier like \'%reflink_%\'");
         stmts.push("DELETE FROM reflinks");
         stmts.push("DELETE FROM backgroundloads WHERE lang = \'fr\'");
         csvQueue.push({
            "path":"assets/db/csv/update/patch25/backgroundloads_fr.csv",
            "table":"backgroundloads"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch25/nodes_new.csv",
            "table":"nodes"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch25/nodes_update.csv",
            "table":"nodes",
            "type":"update"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch25/galleries_fr.csv",
            "table":"galleries"
         });
         stmts.push("INSERT INTO links (id, text_id, chat_type_id, link_url, text_smiley, text_smileycount, is_premium) VALUES (74, \'link_beschreibung_74\', 26, \'link_url_74\', \'\', \'\', 0)");
         cb = startPatch13Finish;
         startPatch13Finish();
      }
      
      private function startPatch24() : void
      {
         log("startPatch24");
         stmts = [];
         stmts.push("DELETE FROM texts WHERE identifier != \'reflink_maintitle\' AND identifier like \'%reflink_%\'");
         stmts.push("DELETE FROM reflinks");
         var username:String = String(_app.settingsModel.getSetting("username"));
         if(!(username == null || username == "null" || username == ""))
         {
            stmts.push("UPDATE texts SET text = replace(text, \'%username%\', \'" + username + "\');");
         }
         cb = startPatch13Finish;
         startPatch13Finish();
      }
      
      private function startPatch23() : *
      {
         stmts = [];
         stmts.push("DELETE FROM texts WHERE language = \'en\'");
         stmts.push("DELETE FROM texts WHERE identifier = \'linkwolf\'");
         stmts.push("DELETE FROM texts WHERE id in (\'216976\', \'177620\', \'177590\', \'177578\')");
         stmts.push("DELETE FROM reflinks");
         stmts.push("UPDATE settings SET appupdate_id = \'3\'");
         csvQueue.push({
            "path":"assets/db/csv/update/patch23/backgroundloads.csv",
            "table":"backgroundloads",
            "type":"update"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch23/nodes.csv",
            "table":"nodes",
            "type":"update"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch23/nodes_add.csv",
            "table":"nodes"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch23/texts.csv",
            "table":"texts"
         });
         cb = startPatch13Finish;
         startPatch13Finish();
      }
      
      private function startPatch22() : void
      {
         log("startPatch22");
         stmts = [];
         var galleryflat:Number = int(_app.settingsModel.getSetting("galleryflat"));
         if(galleryflat == 1)
         {
            stmts.push("UPDATE galleries SET is_unlocked = 1;");
         }
         var username:String = String(_app.settingsModel.getSetting("username"));
         if(!(username == null || username == "null" || username == ""))
         {
            stmts.push("UPDATE texts SET text = replace(text, \'%username%\', \'" + username + "\');");
         }
         cb = startPatch13Finish;
         startPatch13Finish();
      }
      
      private function startPatch21() : *
      {
         stmts = [];
         stmts.push("DELETE FROM texts WHERE identifier != \'reflink_maintitle\' AND identifier like \'%reflink_%\'");
         stmts.push("DELETE FROM reflinks");
         stmts.push("UPDATE chat_types SET description = \'chattype_damian_desc\' WHERE id = 26");
         stmts.push("UPDATE chat_types SET description = \'chattype_silvia_desc\' WHERE id = 32");
         stmts.push("UPDATE texts SET text = \'Oh man ... okay...\' WHERE id = 78499");
         stmts.push("UPDATE texts SET text = \'Hacke Emilys Handy, damit Hans die Suche nach dem Schlagwort \"Hannah\" ausführen kann.\' WHERE id = 218790");
         stmts.push("INSERT INTO texts (id, identifier, language, text) VALUES (233399, \'game_chapter_24\', \'de\', \'Was hat Yannic kurz vor seinem Verschwinden gesehen? Hacke sein Handy, um es herauszufinden!\')");
         stmts.push("INSERT INTO texts (id, identifier, language, text) VALUES (233405, \'game_chapter_25\', \'de\', \'Was verbirgt sich hinter dem Artikel \"Glück im Unglück\"? Hacke den DPA-Server um es herauszufinden!\')");
         stmts.push("INSERT INTO texts (id, identifier, language, text) VALUES (233411, \'game_chapter_26\', \'de\', \'Tinas Geheimnis wartet darauf entschlüsselt zu werden! Hacke ihr Tagebuch!\')");
         stmts.push("UPDATE galleries SET status = \'notloaded\', status_preview = \'notlaoded\' WHERE gallery_group_id IN (28,29)");
         stmts.push("CREATE TABLE episodesettings ( id INTEGER PRIMARY KEY AUTOINCREMENT, language TEXT, episode_1_active INTEGER, episode_2_active INTEGER, episode_3_active INTEGER, episode_4_active INTEGER, episode_5_active INTEGER, episode_1_start TEXT, episode_2_start TEXT, episode_3_start TEXT, episode_4_start TEXT, episode_5_start TEXT, store_ios TEXT, store_android TEXT, link_fb TEXT, link_insta TEXT, link_tiktok TEXT, link_forum TEXT );");
         stmts.push("ALTER TABLE backgroundloads ADD languages TEXT");
         stmts.push("ALTER TABLE chat_types ADD online_status_default INTEGER DEFAULT 0");
         csvQueue.push({
            "path":"assets/db/csv/update/patch21/backgroundloads_en.csv",
            "table":"backgroundloads"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch21/backgroundloads_update.csv",
            "table":"backgroundloads",
            "type":"update"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch21/chat_types.csv",
            "table":"chat_types",
            "type":"update"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch21/links.csv",
            "table":"links",
            "type":"update"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch21/notes.csv",
            "table":"notes",
            "type":"update"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch21/texts.csv",
            "table":"texts"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch21/nodes_new.csv",
            "table":"nodes"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch21/nodes_update.csv",
            "table":"nodes",
            "type":"update"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch21/galleries_en.csv",
            "table":"galleries"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch21/galleries_update.csv",
            "table":"galleries",
            "type":"update"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch21/texts_en.csv",
            "table":"texts"
         });
         cb = startPatch13Finish;
         startPatch13Finish();
      }
      
      private function startPatch20() : void
      {
         log("startPatch20");
         stmts = [];
         stmts.push("CREATE TABLE reflinks ( id INTEGER PRIMARY KEY AUTOINCREMENT, filepath TEXT, filename TEXT, url TEXT, title_token TEXT, text_token TEXT, status TEXT, loadtries INTEGER NOT NULL DEFAULT 0, sort INTEGER NOT NULL DEFAULT 0, premiumcode TEXT, premiumcode_value TEXT ); ");
         stmts.push("DELETE FROM texts WHERE identifier != \'reflink_maintitle\' AND identifier like \'%reflink_%\'");
         stmts.push("DELETE FROM texts WHERE identifier = \'reflink_maintitle\'");
         stmts.push("INSERT INTO texts (id, identifier, language, text) VALUES (231972, \'reflink_maintitle\', \'de\', \'Du hast das Ende von \"The Sign\" erreicht. Wenn dir das Spiel gefallen hat, solltest du unsere anderen Games auf keinen Fall verpassen:\')");
         stmts.push("UPDATE texts SET text = \'Gutscheincode: 7721295\' WHERE identifier = 31033");
         stmts.push("UPDATE texts SET text = \'Damit erhältst du 50 Bics für \"Sieben - Tödliche Offenbarung\"\' WHERE identifier = 31034");
         csvQueue.push({
            "path":"assets/db/csv/update/patch20/texts.csv",
            "table":"texts"
         });
         cb = startPatch13Finish;
         startPatch13Finish();
      }
      
      private function startPatch19() : void
      {
         log("startPatch19");
         stmts = [];
         var galleryflat:Number = int(_app.settingsModel.getSetting("galleryflat"));
         if(galleryflat == 1)
         {
            stmts.push("UPDATE galleries SET is_unlocked = 1;");
         }
         var username:String = String(_app.settingsModel.getSetting("username"));
         if(!(username == null || username == "null" || username == ""))
         {
            stmts.push("UPDATE texts SET text = replace(text, \'%username%\', \'" + username + "\');");
         }
         if(_app.settingsModel.settingExists("ask_idfa") == false)
         {
            stmts.push("ALTER TABLE settings ADD ask_idfa integer DEFAULT 0;");
            stmts.push("ALTER TABLE settings ADD interstitial_timeout integer DEFAULT 0;");
         }
         cb = startPatch13Finish;
         startPatch13Finish();
      }
      
      private function startPatch18() : void
      {
         log("startPatch18");
         stmts = [];
         stmts.push("DELETE FROM backgroundloads WHERE id >= 1056;");
         stmts.push("DELETE FROM gamecategories WHERE id >= 23;");
         stmts.push("DELETE FROM gamelevels WHERE category_id >= 23;");
         stmts.push("DELETE FROM chat_types WHERE id >= 43;");
         stmts.push("DELETE FROM texts;");
         stmts.push("DELETE FROM chapters WHERE sort >= 3918");
         stmts.push("DELETE FROM nodes WHERE chapter_id >= 3918");
         stmts.push("DELETE FROM variables WHERE id >= 179");
         stmts.push("DELETE FROM links WHERE id >= 37");
         stmts.push("DELETE FROM notes WHERE id >= 22");
         stmts.push("DELETE FROM galleries WHERE gallery_group_id >= 44");
         stmts.push("UPDATE chat_types SET description = null, note = null, note_default = null WHERE id = 42");
         stmts.push("UPDATE chat_types SET has_like = 0 WHERE id = 38");
         csvQueue.push({
            "path":"assets/db/csv/update/patch18/backgroundloads.csv",
            "table":"backgroundloads"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch18/chapters.csv",
            "table":"chapters"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch18/chat_types.csv",
            "table":"chat_types"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch18/galleries.csv",
            "table":"galleries"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch18/gamecategories.csv",
            "table":"gamecategories"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch18/gamelevels.csv",
            "table":"gamelevels"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch18/links.csv",
            "table":"links"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch18/nodes.csv",
            "table":"nodes"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch18/notes.csv",
            "table":"notes"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch18/texts.csv",
            "table":"texts"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch18/variables.csv",
            "table":"variables"
         });
         cb = startPatch13Finish;
         startPatch13Finish();
      }
      
      private function startPatch17() : void
      {
         var payload:String;
         log("startPatch17");
         stmts = [];
         payload = "{\"type\":\"decision\",\"text_id\":20171,\"beziehungsstatus_art\":\"additiv\",\"beziehungsstatus_chattypeid\":\"0\",\"children\":[20729],\"beziehungsstatus\":\"0\",\"bitcoins\":\"0\",\"noanswer\":\"0\",\"text_smileycount\":\"1\",\"reddecision\":\"0\",\"variables\":[],\"text_smiley\":\"\",\"is_chapterstart\":0,\"chat_type_id\":null,\"time\":\"\",\"decision_order\":\"2\",\"is_start\":0,\"premium\":0,\"is_aborting\":0}";
         stmts.push("UPDATE nodes SET payload = \'" + payload + "\' WHERE id = 21500;");
         payload = "{\"type\":\"video\",\"text_id\":17722,\"filename\":\"emilia.mp4\",\"showinprofile\":\"1\",\"children\":[18872],\"name_anruf\":\"Unbekannt\",\"avatar_anruf\":\"anruf_avatar\",\"premium\":0,\"is_chapterstart\":0,\"chat_type_id\":\"39\",\"is_start\":0,\"filename_preview\":\"emilia_s\",\"filename_to_replace\":\"\",\"is_aborting\":0}";
         stmts.push("UPDATE nodes SET payload = \'" + payload + "\' WHERE id = 18871;");
         payload = "{\"type\":\"video\",\"text_id\":504,\"filename\":\"geisteranruf.mp4\",\"showinprofile\":\"1\",\"children\":[539],\"name_anruf\":\"Unbekannt\",\"avatar_anruf\":\"anruf_avatar\",\"premium\":0,\"is_chapterstart\":0,\"chat_type_id\":\"2\",\"is_start\":0,\"filename_preview\":\"geisteranruf_s\",\"filename_to_replace\":\"\",\"is_aborting\":0}";
         stmts.push("UPDATE nodes SET payload = \'" + payload + "\' WHERE id = 534;");
         stmts.push("UPDATE chapters SET sort = 2472 WHERE chapter_id = 337;");
         stmts.push("UPDATE chapters SET sort = 2473 WHERE chapter_id = 338;");
         csvQueue.push({
            "path":"assets/db/csv/update/patch17/texts.csv",
            "table":"texts",
            "type":"update"
         });
         _app.db.query("SELECT id, sort FROM nodes WHERE id = 1546",function(data:Array):void
         {
            if(data != null && data.length > 0)
            {
               if(data[0].sort > 200)
               {
                  stmts.push("UPDATE nodes SET sort = 0, status = \'closed\' WHERE chapter_id = 20;");
               }
            }
            cb = startPatch13Finish;
            startPatch13Finish();
         });
      }
      
      private function startPatch16() : void
      {
         var payload:String;
         log("startPatch16");
         stmts = [];
         payload = "{\"text_id\":19719,\"delay_writing\":\"3\",\"delay_busy\":\"0\",\"time\":\"\",\"is_aborting\":\"0\",\"chat_type_id\":\"7\",\"text_smiley\":\"\",\"text_smileycount\":\"1\",\"is_chapterstart\":0,\"is_start\":0,\"children\":[21002]}";
         stmts.push("UPDATE nodes SET payload = \'" + payload + "\' WHERE id = 21001;");
         _app.db.query("SELECT id FROM nodes WHERE chapter_id = 1622",function(data:Array):void
         {
            if(data == null || data.length == 0)
            {
               csvQueue.push({
                  "path":"assets/db/csv/update/patch16/nodes.csv",
                  "table":"nodes"
               });
            }
            cb = startPatch13Finish;
            startPatch13Finish();
         });
      }
      
      private function startPatch15() : void
      {
         log("startPatch15");
         stmts = [];
         stmts.push("UPDATE chat_types SET chatlist_show = 1 WHERE id = 30;");
         cb = startPatch2Finish;
         startPatch2Finish();
      }
      
      private function startPatch14() : void
      {
         log("startPatch14");
         stmts = [];
         var galleryflat:Number = int(_app.settingsModel.getSetting("galleryflat"));
         if(galleryflat == 1)
         {
            stmts.push("UPDATE galleries SET is_unlocked = 1;");
         }
         var username:String = String(_app.settingsModel.getSetting("username"));
         if(!(username == null || username == "null" || username == ""))
         {
            stmts.push("UPDATE texts SET text = replace(text, \'%username%\', \'" + username + "\');");
         }
         cb = startPatch2Finish;
         startPatch2Finish();
      }
      
      private function startPatch13() : void
      {
         var payload:String;
         log("startPatch13");
         stmts = [];
         stmts.push("DELETE FROM variables WHERE id >= 167;");
         stmts.push("DELETE FROM backgroundloads WHERE id >= 921;");
         stmts.push("DELETE FROM gamecategories WHERE id >= 20;");
         stmts.push("DELETE FROM gamelevels WHERE category_id >= 20;");
         stmts.push("DELETE FROM chat_types WHERE id >= 40;");
         stmts.push("DELETE FROM texts;");
         stmts.push("DELETE FROM chapters WHERE sort >= 3530");
         stmts.push("DELETE FROM nodes WHERE chapter_id >= 3530");
         csvQueue.push({
            "path":"assets/db/csv/update/patch13/backgroundloads.csv",
            "table":"backgroundloads"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch13/chapters.csv",
            "table":"chapters"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch13/chat_types.csv",
            "table":"chat_types"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch13/galleries.csv",
            "table":"galleries"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch13/gamecategories.csv",
            "table":"gamecategories"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch13/gamelevels.csv",
            "table":"gamelevels"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch13/nodes.csv",
            "table":"nodes"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch13/texts.csv",
            "table":"texts"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch13/variables.csv",
            "table":"variables"
         });
         payload = "{\"delay_busy\":\"1\",\"online_status\":\"-1\",\"online_status_list\":\"-1\",\"offline_text\":\"\",\"show_push\":\"0\",\"text_busy_id\":17464,\"is_chapterstart\":0,\"is_start\":0,\"children\":[18597]}";
         stmts.push("UPDATE nodes SET payload = \'" + payload + "\' WHERE id = 18595;");
         _app.db.query("SELECT * FROM nodes WHERE id = 19370",function(data:Array):void
         {
            if(data != null && data.length > 0 && data[0]["status"] == "finished")
            {
               stmts.push("UPDATE nodes SET status = \'finished\' WHERE status = \'open\' OR status = \'waiting\';");
            }
            cb = startPatch13Finish;
            startPatch13Finish();
         });
      }
      
      private function startPatch12() : void
      {
         log("startPatch12");
         stmts = [];
         csvQueue.push({
            "path":"assets/db/csv/update/patch12/nodes.csv",
            "table":"nodes"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch12/chapters.csv",
            "table":"chapters"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch12/texts.csv",
            "table":"texts"
         });
         cb = startPatch2Finish;
         startPatch2Finish();
      }
      
      private function startPatch11() : void
      {
         log("startPatch11");
         stmts = [];
         stmts.push("DELETE FROM texts WHERE identifier IN (\'13516\',\'13517\',\'13518\',\'13519\',\'13520\',\'14821\',\'14822\',\'14823\',\'14824\',\'14825\',\'14826\',\'14827\',\'14829\',\'14830\',\'14831\',\'14833\',\'14834\',\'14835\',\'14838\',\'14840\',\'14865\',\'14866\',\'14867\',\'14868\',\'14869\',\'14870\',\'14871\',\'14872\',\'14873\',\'14874\',\'14875\',\'14876\',\'14877\',\'14878\',\'14879\',\'14880\',\'14881\',\'14882\',\'14883\',\'14888\',\'14889\',\'14892\',\'14893\',\'14894\',\'14895\',\'14896\',\'14897\',\'14898\',\'14899\',\'14900\',\'14903\',\'14904\',\'14905\',\'14910\',\'14913\',\'14914\',\'14915\',\'14916\',\'14917\',\'14918\',\'14919\',\'14920\',\'14921\',\'14922\',\'14923\',\'15103\',\'15114\',\'15115\',\'15120\',\'16294\',\'18595\',\'18596\',\'18597\',\'18598\',\'14955\',\'14959\',\'14960\',\'14961\',\'14962\',\'14963\',\'14965\',\'14969\',\'14971\',\'14974\',\'14975\',\'14976\',\'14978\',\'14983\',\'14984\',\'14986\',\'14987\',\'14989\',\'14990\',\'14991\',\'14996\',\'15001\',\'15005\',\'15009\',\'15010\',\'15011\',\'15012\',\'15013\',\'15014\',\'15015\',\'15016\',\'15017\',\'15018\',\'15019\',\'15020\',\'15021\',\'15025\',\'15026\',\'15027\',\'15029\',\'15030\',\'15061\',\'15064\',\'15068\',\'15072\',\'15074\',\'15075\',\'15076\',\'15077\',\'15078\',\'15079\',\'15081\',\'15084\',\'15089\',\'15094\',\'15095\',\'15096\',\'15101\',\'15102\',\'15106\',\'15108\',\'15109\',\'15110\',\'15125\',\'18599\',\'18600\',\'18601\',\'18602\');");
         stmts.push("DELETE FROM nodes WHERE chapter_id IN (2252,2254)");
         stmts.push("DELETE FROM chapters WHERE sort IN (2252,2254)");
         cb = startPatch2Finish;
         startPatch2Finish();
      }
      
      private function startPatch10() : void
      {
         log("startPatch10");
         stmts = [];
         var galleryflat:Number = int(_app.settingsModel.getSetting("galleryflat"));
         if(galleryflat == 1)
         {
            stmts.push("UPDATE galleries SET is_unlocked = 1;");
         }
         var username:String = String(_app.settingsModel.getSetting("username"));
         if(!(username == null || username == "null" || username == ""))
         {
            stmts.push("UPDATE texts SET text = replace(text, \'%username%\', \'" + username + "\');");
         }
         cb = startPatch2Finish;
         startPatch2Finish();
      }
      
      private function startPatch9() : void
      {
         log("startPatch9");
         stmts = [];
         csvQueue.push({
            "path":"assets/db/csv/update/patch8/backgroundloads.csv",
            "table":"backgroundloads"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch8/chapters.csv",
            "table":"chapters"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch8/chat_types.csv",
            "table":"chat_types"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch8/galleries.csv",
            "table":"galleries"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch8/gamecategories.csv",
            "table":"gamecategories"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch8/gamelevels.csv",
            "table":"gamelevels"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch8/links.csv",
            "table":"links"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch8/nodes.csv",
            "table":"nodes"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch8/texts.csv",
            "table":"texts"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch8/variables.csv",
            "table":"variables"
         });
         cb = startPatch2Finish;
         startPatch2Finish();
      }
      
      private function startPatch8() : void
      {
         log("startPatch8");
         stmts = [];
         stmts.push("ALTER TABLE settings ADD ask_idfa integer DEFAULT 0;");
         stmts.push("ALTER TABLE settings ADD interstitial_timeout integer DEFAULT 0;");
         stmts.push("DELETE FROM variables WHERE id > 143;");
         stmts.push("DELETE FROM backgroundloads WHERE day >= 4;");
         stmts.push("DELETE FROM gamecategories WHERE id >= 14;");
         stmts.push("DELETE FROM gamelevels WHERE category_id >= 14;");
         stmts.push("DELETE FROM chat_types WHERE id >= 36;");
         stmts.push("DELETE FROM links WHERE id >= 34;");
         stmts.push("DELETE FROM texts;");
         cb = startPatch2Finish;
         startPatch2Finish();
      }
      
      private function startPatch7() : void
      {
         log("startPatch7");
         stmts = [];
         stmts.push("DELETE FROM chapters WHERE sort > 2140;");
         stmts.push("DELETE FROM nodes WHERE chapter_id > 2140;");
         cb = startPatch2Finish;
         startPatch2Finish();
      }
      
      private function startPatch6() : void
      {
         var updt_node:String = null;
         log("startPatch6");
         stmts = [];
         stmts.push("INSERT INTO backgroundloads (day,filetype,filename,filesize,status,translated,init,lang,loadtries,gender) VALUES (3,\'picture\',\'poolroboter.jpg\',\'0\',\'notloaded\',\'0\',\'0\',\'default\',\'0\',\'default\')");
         updt_node = "{\"type\":\"condition\",\"is_chapterstart\":0,\"children\":[11910],\"variable_id\":\"96\",\"beziehungsstatus\":\"0\",\"condition_type\":\"eq\",\"is_aborting\":0,\"is_start\":0,\"chat_type_id\":null,\"condition_value\":\"blumen\"}";
         stmts.push("UPDATE nodes SET payload = \'" + updt_node + "\' WHERE id = 11909");
         cb = startPatch2Finish;
         startPatch2Finish();
      }
      
      private function startPatch5() : void
      {
         log("startPatch5");
         stmts = [];
         _app.db.query("SELECT * FROM galleries",function(data:Array):void
         {
            if(data.length < 100)
            {
               csvQueue.push({
                  "path":"assets/db/csv/update/patch5/galleries.csv",
                  "table":"galleries"
               });
            }
            cb = startPatch2Finish;
            startPatch2Finish();
         });
      }
      
      private function startPatch4() : void
      {
         log("startPatch4");
         stmts = [];
         var username:String = String(_app.settingsModel.getSetting("username"));
         if(username == null || username == "null" || username == "")
         {
            finishPatch();
            return;
         }
         stmts.push("UPDATE texts SET text = replace(text, \'%username%\', \'" + username + "\');");
         cb = startPatch2Finish;
         startPatch2Finish();
      }
      
      private function startPatch3() : void
      {
         var updt_node:String = null;
         log("startPatch3");
         stmts = [];
         stmts.push("DELETE FROM chapters WHERE sort >= 1035");
         stmts.push("DELETE FROM gamecategories WHERE id >= 8");
         stmts.push("DELETE FROM gamelevels WHERE category_id >= 8");
         stmts.push("DELETE FROM galleries WHERE gallery_id >= 287");
         stmts.push("DELETE FROM nodes WHERE chapter_id >= 1035");
         stmts.push("DELETE FROM texts");
         stmts.push("DELETE FROM nodes WHERE id = 9481");
         updt_node = "{\"type\":\"decision\",\"is_chapterstart\":0,\"text_smileycount\":\"1\",\"noanswer\":\"0\",\"bitcoins\":\"0\",\"decision_order\":\"\",\"children\":[9780],\"beziehungsstatus\":\"2\",\"premium\":0,\"variables\":[],\"text_id\":8002,\"text_smiley\":\"\",\"beziehungsstatus_chattypeid\":\"0\",\"time\":\"\",\"is_aborting\":0,\"is_start\":0,\"reddecision\":\"0\",\"chat_type_id\":null,\"beziehungsstatus_art\":\"additiv\"}";
         stmts.push("UPDATE nodes SET payload = \'" + updt_node + "\' WHERE id = 8741");
         updt_node = "{\"type\":\"decision\",\"is_chapterstart\":0,\"text_smileycount\":\"1\",\"noanswer\":\"0\",\"bitcoins\":\"0\",\"decision_order\":\"\",\"children\":[9780],\"beziehungsstatus\":\"\",\"premium\":0,\"variables\":[],\"text_id\":8003,\"text_smiley\":\"smiley78\",\"beziehungsstatus_chattypeid\":\"0\",\"time\":\"\",\"is_aborting\":0,\"is_start\":0,\"reddecision\":\"0\",\"chat_type_id\":null,\"beziehungsstatus_art\":\"additiv\"}";
         stmts.push("UPDATE nodes SET payload = \'" + updt_node + "\' WHERE id = 8742");
         csvQueue.push({
            "path":"assets/db/csv/update/patch3/backgroundloads.csv",
            "table":"backgroundloads"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch3/chapters.csv",
            "table":"chapters"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch3/chat_types.csv",
            "table":"chat_types"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch3/galleries.csv",
            "table":"galleries"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch3/gamecategories.csv",
            "table":"gamecategories"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch3/gamelevels.csv",
            "table":"gamelevels"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch3/links.csv",
            "table":"links"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch3/nodes.csv",
            "table":"nodes"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch3/texts.csv",
            "table":"texts"
         });
         csvQueue.push({
            "path":"assets/db/csv/update/patch3/variables.csv",
            "table":"variables"
         });
         cb = startPatch2Finish;
         startPatch2Finish();
      }
      
      private function startPatch2() : void
      {
         log("startPatch2");
         stmts = [];
         stmts.push("CREATE TABLE adunits (id INTEGER PRIMARY KEY AUTOINCREMENT, adunit TEXT, type TEXT);");
         cb = startPatch2Finish;
         startPatch2Finish();
      }
      
      private function startPatch13Finish(success:Boolean = true) : void
      {
         var nextCsv:Object = null;
         var myRequest:URLRequest = null;
         log("startPatch13Finish [" + csvQueue.length + "|" + stmts.length + "]");
         if(stmts.length > 0)
         {
            try
            {
               _app.db.transaction(stmts,startPatch13Finish,true,15);
            }
            catch(error:TypeError)
            {
               log("DB patch " + (_current_version + 1) + " error: " + error.message);
               if(_callback != null)
               {
                  _callback();
               }
            }
         }
         else if(csvQueue.length > 0)
         {
            nextCsv = csvQueue.pop();
            currentCSV = nextCsv.table;
            currentCSVType = nextCsv.type ? nextCsv.type : "add";
            myRequest = new URLRequest(File.applicationDirectory.resolvePath(nextCsv.path).url);
            loadedData = [];
            myLoader = new URLLoader();
            myLoader.addEventListener("complete",processCSV);
            myLoader.load(myRequest);
         }
         else
         {
            finishPatch();
         }
      }
      
      private function startPatch2Finish() : void
      {
         var nextCsv:Object = null;
         var myRequest:URLRequest = null;
         log("startPatch2Finish [" + csvQueue.length + "|" + stmts.length + "]");
         if(csvQueue.length > 0)
         {
            nextCsv = csvQueue.pop();
            currentCSV = nextCsv.table;
            currentCSVType = nextCsv.type ? nextCsv.type : "add";
            myRequest = new URLRequest(File.applicationDirectory.resolvePath(nextCsv.path).url);
            loadedData = [];
            myLoader = new URLLoader();
            myLoader.addEventListener("complete",processCSV);
            myLoader.load(myRequest);
         }
         else if(stmts.length > 0)
         {
            try
            {
               _app.db.transaction(stmts,finishPatch,true,15);
            }
            catch(error:TypeError)
            {
               log("DB patch " + (_current_version + 1) + " error: " + error.message);
               if(_callback != null)
               {
                  _callback();
               }
            }
         }
         else
         {
            finishPatch();
         }
      }
      
      public function finishPatch(success:Boolean = true) : void
      {
         log("finishPatch");
         stmts = null;
         currentCSV = null;
         csvQueue = [];
         _current_version++;
         _app.settingsModel.settings.version = _current_version;
         _app.db.exec("UPDATE settings SET version = " + _current_version,applyPatch);
         log("DB patched: " + _current_version + " = " + _newest_version);
      }
      
      private function processCSVUpdate() : void
      {
         var i:int = 0;
         var j:int = 0;
         var query:String = null;
         log("CSV patch UPDATE " + currentCSV);
         loadedData = myLoader.data.split(/\r\n|\n|\r/);
         for(i = 0; i < loadedData.length; )
         {
            if(!(loadedData[i] == "" || loadedData[i] == null || !loadedData[i]))
            {
               loadedData[i] = loadedData[i].split(";");
            }
            i++;
         }
         var idField:String = loadedData[0][0];
         var queryDefault:String = "UPDATE " + currentCSV + " SET ";
         var pattern:RegExp = /'/g;
         var currentId:String = "";
         for(i = 1; i < loadedData.length; )
         {
            if(!(loadedData[i] == "" || loadedData[i] == null || !loadedData[i]))
            {
               currentId = loadedData[i][0];
               query = queryDefault;
               for(j = 1; j < loadedData[i].length; )
               {
                  query += String(loadedData[0][j]) + "=" + "\'" + String(loadedData[i][j]).replace(pattern,"\'\'") + "\'";
                  if(loadedData[i][j + 1] != null)
                  {
                     query += ",";
                  }
                  j++;
               }
               query += " WHERE " + idField + " = \'" + currentId + "\'";
               stmts.push(query);
            }
            i++;
         }
         if(cb != null)
         {
            cb();
         }
         else
         {
            _app.db.transaction(stmts,finishPatch);
         }
      }
      
      private function processCSV(evt:Event = null) : void
      {
         log("CSV patch " + currentCSV);
         if(currentCSVType == null || currentCSVType == "add")
         {
            processCSVAdd();
         }
         else
         {
            processCSVUpdate();
         }
      }
      
      private function processCSVAdd() : void
      {
         var i:int = 0;
         var j:int = 0;
         var query:String = null;
         log("CSV patch ADD " + currentCSV);
         loadedData = myLoader.data.split(/\r\n|\n|\r/);
         for(i = 0; i < loadedData.length; )
         {
            if(!(loadedData[i] == "" || loadedData[i] == null || !loadedData[i]))
            {
               loadedData[i] = loadedData[i].split(";");
            }
            i++;
         }
         var queryDefault:String = "INSERT INTO " + currentCSV + " (";
         for(i = 0; i < loadedData[0].length; )
         {
            if(loadedData[0][i + 1] != null)
            {
               queryDefault += String(loadedData[0][i]) + ",";
            }
            else
            {
               queryDefault += String(loadedData[0][i]);
            }
            i++;
         }
         queryDefault += ") VALUES (";
         var pattern:RegExp = /'/g;
         for(i = 1; i < loadedData.length; )
         {
            if(!(loadedData[i] == "" || loadedData[i] == null || !loadedData[i]))
            {
               query = queryDefault;
               for(j = 0; j < loadedData[i].length; )
               {
                  if(loadedData[i][j + 1] != null)
                  {
                     query += "\'" + String(loadedData[i][j]).replace(pattern,"\'\'") + "\',";
                  }
                  else
                  {
                     query += "\'" + String(loadedData[i][j]).replace(pattern,"\'\'") + "\'";
                  }
                  j++;
               }
               query += ")";
               stmts.push(query);
            }
            i++;
         }
         if(cb != null)
         {
            cb();
         }
         else
         {
            _app.db.transaction(stmts,finishPatch);
         }
      }
      
      public function get next_version() : int
      {
         return _next_version;
      }
      
      public function set next_version(value:int) : void
      {
         _next_version = value;
      }
      
      private function log(message:String) : void
      {
      }
   }
}

