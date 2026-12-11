package
{
   import com.distriqt.extension.core.Core;
   import com.distriqt.extension.mediaplayer.MediaPlayer;
   import com.greensock.TimelineMax;
   import com.greensock.TweenLite;
   import com.greensock.TweenMax;
   import com.greensock.easing.Sine;
   import com.hurlant.util.Base64;
   import de.sponsorads.thesign.model.AdunitsModel;
   import de.sponsorads.thesign.model.BackgroundloadsModel;
   import de.sponsorads.thesign.model.ChapterGroupsModel;
   import de.sponsorads.thesign.model.ChaptersModel;
   import de.sponsorads.thesign.model.ChatKindsModel;
   import de.sponsorads.thesign.model.ChatTypesModel;
   import de.sponsorads.thesign.model.EpisodesettingsModel;
   import de.sponsorads.thesign.model.GalleriesModel;
   import de.sponsorads.thesign.model.GameboostsModel;
   import de.sponsorads.thesign.model.GamecategoriesModel;
   import de.sponsorads.thesign.model.GamelevelsModel;
   import de.sponsorads.thesign.model.IapsLifesModel;
   import de.sponsorads.thesign.model.InAppModel;
   import de.sponsorads.thesign.model.LanguageModel;
   import de.sponsorads.thesign.model.LinksModel;
   import de.sponsorads.thesign.model.LogsModel;
   import de.sponsorads.thesign.model.MediaModel;
   import de.sponsorads.thesign.model.NodesModel;
   import de.sponsorads.thesign.model.NotesModel;
   import de.sponsorads.thesign.model.NotificationsModel;
   import de.sponsorads.thesign.model.PhonecallsModel;
   import de.sponsorads.thesign.model.ReflinksModel;
   import de.sponsorads.thesign.model.SavegamesModel;
   import de.sponsorads.thesign.model.SettingsModel;
   import de.sponsorads.thesign.model.TutorialsModel;
   import de.sponsorads.thesign.model.VariablesModel;
   import de.sponsorads.thesign.view.LoadingView;
   import de.sponsorads.thesign.view.Preloader;
   import de.sponsorads.thesign.view.components.BgloadWrapper;
   import de.sponsorads.thesign.view.components.ChatAudioPlayer;
   import de.sponsorads.thesign.view.components.FadeText;
   import de.sponsorads.thesign.view.components.LogOverlay;
   import de.sponsorads.thesign.view.components.PhoneCall;
   import de.sponsorads.thesign.view.components.PictureShow;
   import de.sponsorads.thesign.view.components.Popup;
   import de.sponsorads.thesign.view.components.TestOverlay;
   import de.sponsorads.thesign.view.components.Toast;
   import de.sponsorads.thesign.view.components.TutCircle;
   import de.sponsorads.thesign.view.components.VariablesOverlay;
   import de.sponsorads.thesign.view.components.VideoContainer;
   import de.sponsorads.thesign.view.components.chat.entries.ChatMessageRemoved;
   import de.sponsorads.thesign.view.components.menu.MenuOverlay;
   import de.sponsorads.thesign.view.components.popups.PopupBics;
   import de.sponsorads.thesign.view.components.popups.PopupMoerder;
   import de.sponsorads.thesign.view.components.popups.PopupSavegame;
   import de.sponsorads.thesign.view.components.popups.PopupSavegameEnter;
   import de.sponsorads.thesign.view.components.purchase_overlays.PaymentFlatrateOverlay;
   import de.sponsorads.thesign.view.components.purchase_overlays.PaymentOverlay;
   import de.sponsorads.thesign.view.components.purchase_overlays.PaymentPremiumOverlay;
   import de.sponsorads.thesign.view.components.purchase_overlays.boosts.BlockBoostOverlay;
   import de.sponsorads.thesign.view.components.purchase_overlays.boosts.BombBoostOverlay;
   import de.sponsorads.thesign.view.components.purchase_overlays.boosts.KeyBoostOverlay;
   import de.sponsorads.thesign.view.components.purchase_overlays.lifes.LifesOverlay;
   import de.sponsorads.thesign.view.pages.Chat;
   import de.sponsorads.thesign.view.pages.ContactAdd;
   import de.sponsorads.thesign.view.pages.ContactCall;
   import de.sponsorads.thesign.view.pages.ContactDetails;
   import de.sponsorads.thesign.view.pages.ContainerPage;
   import de.sponsorads.thesign.view.pages.EpisodeWaitEN;
   import de.sponsorads.thesign.view.pages.Episodeinfo;
   import de.sponsorads.thesign.view.pages.Gallery;
   import de.sponsorads.thesign.view.pages.GameOver;
   import de.sponsorads.thesign.view.pages.GenderChoice;
   import de.sponsorads.thesign.view.pages.IPage;
   import de.sponsorads.thesign.view.pages.LanguageChoice;
   import de.sponsorads.thesign.view.pages.Minigame;
   import de.sponsorads.thesign.view.pages.Reflinks;
   import de.sponsorads.thesign.view.pages.Settings;
   import feathers.controls.text.BitmapFontTextRenderer;
   import feathers.controls.text.TextFieldTextRenderer;
   import feathers.core.FeathersControl;
   import feathers.core.ITextRenderer;
   import flash.desktop.NativeApplication;
   import flash.events.ErrorEvent;
   import flash.events.Event;
   import flash.events.UncaughtErrorEvent;
   import flash.filesystem.File;
   import flash.net.URLRequest;
   import flash.net.navigateToURL;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   import starling.core.Starling;
   import starling.display.DisplayObject;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   import starling.filters.LineGlitchFilter;
   import starling.filters.PixelateFilter;
   import starling.filters.RadialBlurFilter;
   import starling.filters.SineWaveFilter;
   import starling.styles.DistanceFieldStyle;
   import utils.ApplicationUtil;
   import utils.FbUtil;
   import utils.FirebaseUtil;
   import utils.MyAssetManager;
   import utils.MyAudioPlayer;
   import utils.NetworkUtil;
   import utils.PushService;
   import utils.UpdateUtil;
   import utils.VolumeUtil;
   import utils.ZipUtil;
   import utils.ads.AdvertAds;
   import utils.backgroundload.Backgroundloader;
   import utils.connection.external.Network;
   import utils.connection.local.DBConnection;
   import utils.date.DateUtil;
   import utils.starling.extensions.PDParticleSystem;
   
   public class App extends Sprite
   {
      
      private static var instance:App;
      
      public static const PAYMENT_OPENED:String = "paymentOpened";
      
      public static const CURRENCY_CHANGED:String = "currencyHasChanged";
      
      public static const LIFES_CHANGED:String = "lifeHasChanged";
      
      public static const AD_READY:String = "adIsReady";
      
      public static const AD_FINISHED:String = "adHasBeenFinished";
      
      public static const NETWORK_CHANGED:String = "networkHasChanged";
      
      public static const SHARE_FINISHED:String = "fbShareFinished";
      
      public static const LOG_MESSAGE:String = "logMessageReceived";
      
      public static const ABLAUFTEST_UPDATE:String = "ablauftestUpdate";
      
      public static const CONTACTCALL_UPDATE:String = "contactCallUpdate";
      
      public static const BGLOAD_NEEDED:String = "bgloadIsNeeded";
      
      public static const BGLOAD_FINISHED:String = "galleryBgloadFinished";
      
      public static const GALLERYFLAT_BOUGHT:String = "galleryFlatAvailable";
      
      public static const PREMIUM_BOUGHT:String = "premiumAvailable";
      
      public static const WRITING_FINISHED:String = "writingIsFinished";
      
      public static const FIX_CHAT_POSITION:String = " fixChatPosition";
      
      public static const AVATAR_CLICKED:String = "avatarClicked";
      
      public static const ADVIEW_SHOW:String = "adviewShow";
      
      public static const ADVIEW_HIDE:String = "adviewHide";
      
      protected static const INPUTFONT:Class = §Roboto-Regular_ttf$65ffabf31d00e0f598324c54af9097e9-589368400§;
      
      protected static const lightitalic:Class = §ROBOTO-LIGHTITALIC_TTF$e791f08da58bfaf6301c8b2744c26447907972592§;
      
      private var _initCounter:int = 0;
      
      public var firstStart:Boolean = false;
      
      public var latestAppStart:Date;
      
      public var appActive:Boolean = true;
      
      public var currentPageName:String = "";
      
      public var banneradReady:Boolean = false;
      
      public var config:Config;
      
      private var pending_purchases:Array;
      
      private var fetchSettingsTimeout:uint;
      
      private var audioPlayers:Array = [];
      
      public var assets:MyAssetManager;
      
      public var db:DBConnection;
      
      public var con:Network;
      
      public var dbPatcher:DBPatcher;
      
      public var appupdate:Appupdate;
      
      public var applicationUtil:ApplicationUtil;
      
      public var volumeUtil:VolumeUtil;
      
      public var updateUtil:UpdateUtil;
      
      public var pushService:PushService;
      
      private var _dateUtil:DateUtil;
      
      public var advertsAds:AdvertAds;
      
      public var fbUtil:FbUtil;
      
      public var zipUtil:ZipUtil;
      
      public var logOverlay:LogOverlay;
      
      public var variablesOverlay:VariablesOverlay;
      
      public var testOverlay:TestOverlay;
      
      public var backgroundLoader:Backgroundloader;
      
      public var networkUtil:NetworkUtil;
      
      public var firebaseUtil:FirebaseUtil;
      
      private var _topLayer:Sprite;
      
      private var _middleLayer:Sprite;
      
      private var _bottomLayer:Sprite;
      
      private var _loading:LoadingView;
      
      private var _popup:Popup;
      
      private var preloader:Preloader;
      
      public var _toast:Toast;
      
      private var videoContainer:VideoContainer;
      
      public var phoneCall:PhoneCall;
      
      public var audioPlayer:ChatAudioPlayer;
      
      private var paymentOverlay:PaymentOverlay;
      
      private var flatrateOverlay:PaymentFlatrateOverlay;
      
      private var premiumOverlay:PaymentPremiumOverlay;
      
      private var boostBombOverlay:BombBoostOverlay;
      
      private var boostBlockOverlay:BlockBoostOverlay;
      
      private var boostKeyOverlay:KeyBoostOverlay;
      
      private var lifesOverlay:LifesOverlay;
      
      private var skull:Image;
      
      private var mainMenuOverlay:MenuOverlay;
      
      private var tutCircle:TutCircle;
      
      private var moerderPopup:PopupMoerder;
      
      private var languageChoice:LanguageChoice;
      
      private var bgloadWrapper:BgloadWrapper;
      
      private var flimmerPicture:Sprite;
      
      private var flimmerpictureCb:Function;
      
      private var flimmerpictureNode:Object;
      
      private var reflinkTimeout:uint;
      
      private var _settingsModel:SettingsModel;
      
      private var _langModel:LanguageModel;
      
      private var _notificationsModel:NotificationsModel;
      
      private var _inAppModel:InAppModel;
      
      private var _nodesModel:NodesModel;
      
      private var _variablesModel:VariablesModel;
      
      private var _chatTypesModel:ChatTypesModel;
      
      private var _logsModel:LogsModel;
      
      private var _phonecallsModel:PhonecallsModel;
      
      private var _chaptersModel:ChaptersModel;
      
      private var _chatKindsModel:ChatKindsModel;
      
      private var _mediaModel:MediaModel;
      
      private var _gamecategoriesModel:GamecategoriesModel;
      
      private var _gamelevelsModel:GamelevelsModel;
      
      private var _iapsLifesModel:IapsLifesModel;
      
      private var _gameboostsModel:GameboostsModel;
      
      private var _tutorialsModel:TutorialsModel;
      
      private var _chapterGroupsModel:ChapterGroupsModel;
      
      private var _backgroundloadsModel:BackgroundloadsModel;
      
      private var _galleriesModel:GalleriesModel;
      
      private var _notesModel:NotesModel;
      
      private var _linksModel:LinksModel;
      
      private var _adunitsModel:AdunitsModel;
      
      private var _reflinksModel:ReflinksModel;
      
      private var _savegamesModel:SavegamesModel;
      
      private var _episodesettingsModel:EpisodesettingsModel;
      
      private var chats:Object;
      
      public var containerPage:ContainerPage;
      
      private var _genderChoice:GenderChoice;
      
      private var _episodeinfo:Episodeinfo;
      
      private var _episodewait:EpisodeWaitEN;
      
      private var _gameover:GameOver;
      
      private var contactAdd:ContactAdd;
      
      private var contactCall:ContactCall;
      
      private var _gallery:Gallery;
      
      private var settings:Settings;
      
      public var minigame:Minigame;
      
      private var chatkind:Chat;
      
      public var reflinks:Reflinks;
      
      private var contactDetailStack:Array;
      
      public var currentPage:IPage;
      
      private var isReloading:Boolean = false;
      
      public var gameStopped:Boolean = false;
      
      public var adIsPlaying:Boolean = false;
      
      private var transition_cb:Function;
      
      private var transitionOutTween:TweenLite;
      
      private var transitionInTween:TweenLite;
      
      private var activateTimeout:uint;
      
      private var activateTimeout2:uint;
      
      public var contentImported:Boolean = false;
      
      public function App()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
      }
      
      public static function getInstance() : App
      {
         if(instance == null)
         {
            instance = new App();
         }
         return instance;
      }
      
      public function uncaughtErrorHandler(param1:UncaughtErrorEvent) : void
      {
         var _loc2_:String = null;
         var _loc3_:String = null;
         if(param1.error is Error)
         {
            _loc2_ = (param1.error as Error).message;
            _loc3_ = (param1.error as Error).getStackTrace();
            if(_loc3_ != null)
            {
               _loc2_ += _loc3_;
            }
         }
         else if(param1.error is ErrorEvent)
         {
            _loc2_ = (param1.error as ErrorEvent).text;
         }
         else
         {
            _loc2_ = param1.text;
         }
         param1.preventDefault();
         log("Error: " + _loc2_ + " " + param1.error);
      }
      
      private function onAddedToStage(param1:starling.events.Event) : void
      {
         var event:starling.events.Event = param1;
         this.removeEventListener("addedToStage",onAddedToStage);
         instance = this;
         FeathersControl.defaultTextRendererFactory = function():ITextRenderer
         {
            var _loc1_:TextFieldTextRenderer = new TextFieldTextRenderer();
            _loc1_.isHTML = true;
            return _loc1_;
         };
         assets = MyAssetManager.getInstance();
         config = Config.getInstance();
         db = DBConnection.getInstance();
         con = Network.getInstance();
         contactDetailStack = [];
         if(this.appupdate == null)
         {
            this.appupdate = new Appupdate();
         }
         if(applicationUtil == null)
         {
            applicationUtil = new ApplicationUtil();
         }
         if(volumeUtil == null)
         {
            volumeUtil = new VolumeUtil();
         }
         if(networkUtil == null)
         {
            networkUtil = new NetworkUtil();
         }
      }
      
      public function reload(param1:Object = null) : void
      {
         var _loc3_:Sprite = null;
         var _loc2_:int = 0;
         log("app reload");
         volumeUtil.removeEvents();
         isReloading = true;
         gameStopped = false;
         this.removeEventListener("fbShareFinished",onLifeShareFinished);
         if(chatTypesModel != null)
         {
            chatTypesModel.removeEventListener("chatTypeNowActive",onChatTypeActivate);
            chatTypesModel.removeEventListener("chatTypeNowAvailable",onChatTypeAvailable);
         }
         containerPage = null;
         _gallery = null;
         minigame = null;
         chatkind = null;
         reflinks = null;
         clearTimeout(reflinkTimeout);
         contactDetailStack = [];
         _loc2_ = 0;
         while(_loc2_ < _bottomLayer.numChildren)
         {
            _loc3_ = Sprite(_bottomLayer.getChildAt(_loc2_));
            _bottomLayer.removeChild(_loc3_);
            _loc3_.dispose();
            _loc2_++;
         }
         if(this.contactAdd != null)
         {
            this._bottomLayer.removeChild(this.contactAdd);
            this.contactAdd.dispose();
            this.contactAdd = null;
         }
         if(this.contactCall != null)
         {
            this._bottomLayer.removeChild(this.contactCall);
            this.contactCall.dispose();
            this.contactCall = null;
         }
         if(this.settings != null)
         {
            this._bottomLayer.removeChild(this.settings);
            this.settings.dispose();
            this.settings = null;
         }
         if(this._popup != null)
         {
            this.topLayer.removeChild(this._popup);
            this._popup.dispose();
            this._popup = null;
         }
         if(this._genderChoice != null)
         {
            this.bottomLayer.removeChild(this._genderChoice);
            this._genderChoice.dispose();
            this._genderChoice = null;
         }
         if(this._episodeinfo != null)
         {
            this.bottomLayer.removeChild(this._episodeinfo);
            this._episodeinfo.dispose();
            this._episodeinfo = null;
         }
         if(this._episodewait != null)
         {
            this.bottomLayer.removeChild(this._episodewait);
            this._episodewait.dispose();
            this._episodewait = null;
         }
         if(this._gameover != null)
         {
            this.bottomLayer.removeChild(this._gameover);
            this._gameover.dispose();
            this._gameover = null;
         }
         if(this._toast != null)
         {
            this.topLayer.removeChild(this._toast);
            this._toast.dispose();
            this._toast = null;
         }
         if(this.preloader != null)
         {
            this.removeOverlay(this.preloader);
            this.preloader.dispose();
            this.preloader = null;
         }
         removeChild(_topLayer);
         removeChild(_middleLayer);
         removeChild(_bottomLayer);
         if(_loading != null)
         {
            this.removeChild(_loading);
            _loading.dispose();
            _loading = null;
         }
         chats = null;
         chatTypesModel.addEventListener("chatTypeNowActive",onChatTypeActivate);
         chatTypesModel.addEventListener("chatTypeNowAvailable",onChatTypeAvailable);
         if(_notificationsModel != null)
         {
            this._notificationsModel.softDispose();
         }
         this._settingsModel = null;
         this._langModel = null;
         this._nodesModel = null;
         this._notificationsModel = null;
         this._variablesModel = null;
         this._chatTypesModel = null;
         this._logsModel = null;
         this._phonecallsModel = null;
         this._chaptersModel = null;
         this._chatKindsModel = null;
         this._mediaModel = null;
         this._gamecategoriesModel = null;
         this._gamelevelsModel = null;
         this._iapsLifesModel = null;
         this._gameboostsModel = null;
         this._tutorialsModel = null;
         this._backgroundloadsModel = null;
         this._galleriesModel = null;
         this._adunitsModel = null;
         this._reflinksModel = null;
         this._savegamesModel = null;
         this._episodesettingsModel = null;
         this.currentPage = null;
         this.phoneCall = null;
         this.audioPlayer = null;
         this.chatkind = null;
         this.paymentOverlay = null;
         this.lifesOverlay = null;
         this.boostBlockOverlay = null;
         this.boostBombOverlay = null;
         this.boostKeyOverlay = null;
         this.skull = null;
         this.mainMenuOverlay = null;
         this.tutCircle = null;
         this.moerderPopup = null;
         this.updateUtil = null;
         this.adIsPlaying = false;
         init();
      }
      
      public function init() : void
      {
         this.pending_purchases = [];
         _topLayer = new Sprite();
         _middleLayer = new Sprite();
         _bottomLayer = new Sprite();
         this.addChild(_bottomLayer);
         this.addChild(_middleLayer);
         this.addChild(_topLayer);
         _initCounter = 0;
         try
         {
            settingsModel = new SettingsModel();
            settingsModel.addEventListener("modelWasInitiated",initSettingsModel);
         }
         catch(e:Error)
         {
         }
      }
      
      public function initSettingsModel(param1:starling.events.Event = null) : void
      {
         if(settingsModel.getSetting("app_id") == "null" || String(settingsModel.getSetting("app_id")).length <= 1)
         {
            firstStart = true;
         }
         if(this.firebaseUtil == null)
         {
            this.firebaseUtil = new FirebaseUtil();
         }
         _initCounter = _initCounter + 1;
         settingsModel.removeEventListener("modelWasInitiated",initSettingsModel);
         loadPreloader();
      }
      
      public function initModelStart() : void
      {
         log("app initModelStart");
         if(!isReloading)
         {
            Core.init();
         }
         try
         {
            _langModel = new LanguageModel();
            _langModel.addEventListener("modelWasInitiated",initModel);
         }
         catch(e:Error)
         {
         }
         try
         {
            _notificationsModel = new NotificationsModel();
            _notificationsModel.addEventListener("modelWasInitiated",initModel);
         }
         catch(e:Error)
         {
         }
         if(this._inAppModel == null)
         {
            try
            {
               _inAppModel = new InAppModel();
               _inAppModel.addEventListener("modelWasInitiated",initModel);
            }
            catch(e:Error)
            {
            }
         }
         else
         {
            this.initModel();
         }
         try
         {
            _nodesModel = new NodesModel();
            _nodesModel.addEventListener("modelWasInitiated",initModel);
         }
         catch(e:Error)
         {
         }
         try
         {
            _variablesModel = new VariablesModel();
            _variablesModel.addEventListener("modelWasInitiated",initModel);
         }
         catch(e:Error)
         {
         }
         try
         {
            _chatTypesModel = new ChatTypesModel();
            _chatTypesModel.addEventListener("modelWasInitiated",initModel);
         }
         catch(e:Error)
         {
         }
         try
         {
            _logsModel = new LogsModel();
            _logsModel.addEventListener("modelWasInitiated",initModel);
         }
         catch(e:Error)
         {
         }
         try
         {
            _phonecallsModel = new PhonecallsModel();
            _phonecallsModel.addEventListener("modelWasInitiated",initModel);
         }
         catch(e:Error)
         {
         }
         try
         {
            _chaptersModel = new ChaptersModel();
            _chaptersModel.addEventListener("modelWasInitiated",initModel);
         }
         catch(e:Error)
         {
         }
         try
         {
            _chatKindsModel = new ChatKindsModel();
            _chatKindsModel.addEventListener("modelWasInitiated",initModel);
         }
         catch(e:Error)
         {
         }
         try
         {
            _mediaModel = new MediaModel();
            _mediaModel.addEventListener("modelWasInitiated",initModel);
         }
         catch(e:Error)
         {
         }
         try
         {
            _gamecategoriesModel = new GamecategoriesModel();
            _gamecategoriesModel.addEventListener("modelWasInitiated",initModel);
         }
         catch(e:Error)
         {
         }
         try
         {
            _gamelevelsModel = new GamelevelsModel();
            _gamelevelsModel.addEventListener("modelWasInitiated",initModel);
         }
         catch(e:Error)
         {
         }
         try
         {
            _iapsLifesModel = new IapsLifesModel();
            _iapsLifesModel.addEventListener("modelWasInitiated",initModel);
         }
         catch(e:Error)
         {
         }
         try
         {
            _gameboostsModel = new GameboostsModel();
            _gameboostsModel.addEventListener("modelWasInitiated",initModel);
         }
         catch(e:Error)
         {
         }
         try
         {
            _tutorialsModel = new TutorialsModel();
            _tutorialsModel.addEventListener("modelWasInitiated",initModel);
         }
         catch(e:Error)
         {
         }
         try
         {
            _chapterGroupsModel = new ChapterGroupsModel();
            _chapterGroupsModel.addEventListener("modelWasInitiated",initModel);
         }
         catch(e:Error)
         {
         }
         try
         {
            _backgroundloadsModel = new BackgroundloadsModel();
            _backgroundloadsModel.addEventListener("modelWasInitiated",initModel);
         }
         catch(e:Error)
         {
         }
         try
         {
            _galleriesModel = new GalleriesModel();
            _galleriesModel.addEventListener("modelWasInitiated",initModel);
         }
         catch(e:Error)
         {
         }
         try
         {
            _notesModel = new NotesModel();
            _notesModel.addEventListener("modelWasInitiated",initModel);
         }
         catch(e:Error)
         {
         }
         try
         {
            _linksModel = new LinksModel();
            _linksModel.addEventListener("modelWasInitiated",initModel);
         }
         catch(e:Error)
         {
         }
         try
         {
            _adunitsModel = new AdunitsModel();
            _adunitsModel.addEventListener("modelWasInitiated",initModel);
         }
         catch(e:Error)
         {
         }
         try
         {
            _reflinksModel = new ReflinksModel();
            _reflinksModel.addEventListener("modelWasInitiated",initModel);
         }
         catch(e:Error)
         {
         }
         try
         {
            _savegamesModel = new SavegamesModel();
            _savegamesModel.addEventListener("modelWasInitiated",initModel);
         }
         catch(e:Error)
         {
         }
         try
         {
            _episodesettingsModel = new EpisodesettingsModel();
            _episodesettingsModel.addEventListener("modelWasInitiated",initModel);
         }
         catch(e:Error)
         {
         }
      }
      
      public function initModel(param1:starling.events.Event = null) : void
      {
         _initCounter = _initCounter + 1;
         if(_initCounter >= 25)
         {
            afterModelInit();
         }
      }
      
      public function afterModelInit() : void
      {
         log("afterModelInit");
         _langModel.removeEventListener("modelWasInitiated",initModel);
         _notificationsModel.removeEventListener("modelWasInitiated",initModel);
         _inAppModel.removeEventListener("modelWasInitiated",initModel);
         _nodesModel.removeEventListener("modelWasInitiated",initModel);
         _variablesModel.removeEventListener("modelWasInitiated",initModel);
         _chatTypesModel.removeEventListener("modelWasInitiated",initModel);
         _logsModel.removeEventListener("modelWasInitiated",initModel);
         _phonecallsModel.removeEventListener("modelWasInitiated",initModel);
         _chaptersModel.removeEventListener("modelWasInitiated",initModel);
         _chatKindsModel.removeEventListener("modelWasInitiated",initModel);
         _mediaModel.removeEventListener("modelWasInitiated",initModel);
         _gamecategoriesModel.removeEventListener("modelWasInitiated",initModel);
         _gamelevelsModel.removeEventListener("modelWasInitiated",initModel);
         _iapsLifesModel.removeEventListener("modelWasInitiated",initModel);
         _gameboostsModel.removeEventListener("modelWasInitiated",initModel);
         _tutorialsModel.removeEventListener("modelWasInitiated",initModel);
         _chapterGroupsModel.removeEventListener("modelWasInitiated",initModel);
         _backgroundloadsModel.removeEventListener("modelWasInitiated",initModel);
         _galleriesModel.removeEventListener("modelWasInitiated",initModel);
         _notesModel.removeEventListener("modelWasInitiated",initModel);
         _linksModel.removeEventListener("modelWasInitiated",initModel);
         _adunitsModel.removeEventListener("modelWasInitiated",initModel);
         _reflinksModel.removeEventListener("modelWasInitiated",initModel);
         _savegamesModel.removeEventListener("modelWasInitiated",initModel);
         _episodesettingsModel.removeEventListener("modelWasInitiated",initModel);
         _dateUtil = new DateUtil();
         if(this.zipUtil == null)
         {
            this.zipUtil = new ZipUtil();
         }
         try
         {
            firstSettingsLoad();
         }
         catch(e:Error)
         {
            log("err finishSettingsLoad " + e.message);
         }
      }
      
      private function transitionOut(param1:Function = null) : void
      {
         log("transitionOut");
         this.transitionOutTween = null;
         this.transition_cb = param1;
         this.transitionOutTween = TweenLite.to(this,2,{
            "delay":1.5,
            "alpha":0,
            "onComplete":this.transition_cb
         });
      }
      
      private function transitionIn(param1:Function = null) : void
      {
         log("transitionIn");
         this.transition_cb = param1;
         this.transitionInTween = TweenLite.to(this,2,{
            "alpha":1,
            "onComplete":this.transition_cb
         });
      }
      
      private function loadPreloader() : void
      {
         log("loadPreloader");
         assets.enqueue(File.applicationDirectory.resolvePath("assets/fonts/bitmap/"),File.applicationDirectory.resolvePath("assets/graphics/content/main/trans.png"),File.applicationDirectory.resolvePath("assets/graphics/content/main/trans2.png"),File.applicationDirectory.resolvePath("assets/graphics/content/bgs/premiuminfo_bg.png"),File.applicationDirectory.resolvePath("assets/animations/loading/"),File.applicationDirectory.resolvePath("assets/animations/preloading/"));
         assets.loadQueue((function():*
         {
            var onComplete:Function;
            return onComplete = function():void
            {
               initPreloader();
            };
         })());
      }
      
      private function firstSettingsLoad() : void
      {
         startLoading();
         this.onFetchSettings(firstSettingsLoadFinished);
      }
      
      private function firstSettingsLoadFinished(param1:Object) : void
      {
         log("firstSettingsLoadFinished");
         if(!this.isReloading && this.inAppModel.isReady == false)
         {
            this.inAppModel.setup();
         }
         if(param1 == null)
         {
            this.startPreloader();
            return;
         }
         if(param1["appupdate"] == null)
         {
            log("no appupdate");
            this.startPreloader();
            return;
         }
         log("firstSettingsLoadFinished " + JSON.stringify(param1["appupdate"]));
         this.appupdate.startUpdate(param1["appupdate"],appupdateFinished);
      }
      
      private function appupdateFinished(param1:Boolean = false) : void
      {
         log("appupdateFinished");
         if(param1)
         {
            this.reload();
         }
         else
         {
            this.startPreloader();
         }
      }
      
      private function initPreloader() : void
      {
         var _loc1_:Image = null;
         log("initPreloader");
         if(!isReloading)
         {
            _loc1_ = new Image(assets.getTexture("trans"));
            _loc1_.height = config.stageHeight;
            _loc1_.width = config.stageWidth;
            _loc1_.visible = false;
            _loc1_.color = 0;
            addChild(_loc1_);
            if(config.resizeType == "resizeStatic")
            {
               this.width = stage.stageWidth;
               this.height = stage.stageHeight;
            }
            else
            {
               this.width = config.stageWidth;
               this.height = config.stageHeight;
            }
         }
         if(!isReloading)
         {
            dbPatcher = new DBPatcher(initModelStart);
         }
         else
         {
            initModelStart();
         }
      }
      
      public function reloadFiles(param1:Function) : void
      {
         var cb:Function = param1;
         var language:String = settingsModel.getLangugeString();
         assets.removeTextureAtlas("avatars_0");
         assets.removeTextureAtlas("avatars_de_0");
         assets.removeTextureAtlas("avatars_en_0");
         assets.removeTextureAtlas("avatars_fr_0");
         assets.enqueue(File.applicationDirectory.resolvePath("assets/graphics/content/avatars/default"),File.applicationDirectory.resolvePath("assets/graphics/content/avatars/" + language));
         assets.loadQueue((function():*
         {
            var onComplete:Function;
            return onComplete = function():void
            {
               if(cb != null)
               {
                  cb();
               }
            };
         })(),null);
      }
      
      private function startPreloader() : void
      {
         var language:String;
         log("startPreloader");
         if(this.preloader != null)
         {
            this.removeOverlay(this.preloader);
            this.preloader.dispose();
            this.preloader = null;
         }
         this.preloader = new Preloader();
         this.addOverlay(this.preloader);
         language = settingsModel.getLangugeString();
         log("startPreloader " + language);
         if(isReloading)
         {
            assets.removeTextureAtlas("avatars_de_0");
            assets.removeTextureAtlas("avatars_en_0");
            assets.removeTextureAtlas("avatars_fr_0");
         }
         assets.enqueue(File.applicationDirectory.resolvePath("assets/graphics/content/main/main/"),File.applicationDirectory.resolvePath("assets/graphics/content/main/stickers/"),File.applicationDirectory.resolvePath("assets/graphics/content/main/smileys/"),File.applicationDirectory.resolvePath("assets/graphics/content/endscreen/"),File.applicationDirectory.resolvePath("assets/graphics/content/bgs/"),File.applicationDirectory.resolvePath("assets/graphics/content/avatars/default"),File.applicationDirectory.resolvePath("assets/graphics/content/avatars/" + language),File.applicationDirectory.resolvePath("assets/particles/bomb_particle/"),File.applicationDirectory.resolvePath("assets/picture/flimmerpicture_1.jpg"),File.applicationDirectory.resolvePath("assets/animations/writing/"),File.applicationDirectory.resolvePath("assets/animations/stift_loeschen/"),File.applicationDirectory.resolvePath("assets/animations/stift_schreiben/"));
         assets.enqueue(File.applicationDirectory.resolvePath("assets/sound/"));
         assets.enqueue(File.applicationDirectory.resolvePath("assets/picture/episodeinfo_bg.png"),File.applicationDirectory.resolvePath("assets/picture/episodeinfo2_bg.png"),File.applicationDirectory.resolvePath("assets/picture/episodeinfo3_bg.png"),File.applicationDirectory.resolvePath("assets/picture/episodeinfo4_bg.png"),File.applicationDirectory.resolvePath("assets/picture/episodeinfo5_bg.png"));
         assets.loadQueue((function():*
         {
            var onComplete:Function;
            return onComplete = function():void
            {
               prepareApp();
            };
         })(),null,(function():*
         {
            var onProgress:Function;
            return onProgress = function(param1:Number):void
            {
            };
         })());
      }
      
      private function prepareAudioPlayer() : void
      {
         var _loc1_:int = 0;
         this.audioPlayers = [];
         _loc1_ = 0;
         while(_loc1_ <= 6)
         {
            this.audioPlayers.push(new MyAudioPlayer());
            _loc1_++;
         }
      }
      
      private function getAudioPlayer() : MyAudioPlayer
      {
         var _loc1_:int = 0;
         var _loc2_:MyAudioPlayer = null;
         _loc1_ = 0;
         while(_loc1_ < this.audioPlayers.length)
         {
            _loc2_ = this.audioPlayers[_loc1_];
            if(_loc2_.state == "idle")
            {
               break;
            }
            _loc1_++;
         }
         return _loc2_;
      }
      
      public function dispatchAvatarClicked(param1:Object, param2:Object) : void
      {
         this.dispatchEventWith("avatarClicked",false,{
            "chatType":param1,
            "chatTypeChapter":param2
         });
      }
      
      private function prepareApp() : void
      {
         stopLoading();
         NativeApplication.nativeApplication.systemIdleMode = "keepAwake";
         FeathersControl.defaultTextRendererFactory = function():ITextRenderer
         {
            var _loc1_:BitmapFontTextRenderer = new BitmapFontTextRenderer();
            var _loc2_:DistanceFieldStyle = new DistanceFieldStyle(0.45,0.5);
            _loc2_.multiChannel = true;
            _loc1_.style = _loc2_;
            return _loc1_;
         };
         if(this.variablesOverlay == null && false)
         {
            this.variablesOverlay = new VariablesOverlay();
            this._topLayer.addChild(this.variablesOverlay);
         }
         else if(this.variablesOverlay != null && !this._topLayer.contains(this.variablesOverlay))
         {
            this._topLayer.addChild(this.variablesOverlay);
         }
         if(this.testOverlay == null && false)
         {
            this.testOverlay = new TestOverlay();
            this._topLayer.addChild(this.testOverlay);
            this.testOverlay.x = 0;
            this.testOverlay.y = 0;
         }
         else if(this.testOverlay != null && !this._topLayer.contains(this.testOverlay))
         {
            this._topLayer.addChild(this.testOverlay);
         }
         if(this.preloader != null)
         {
            this.removeOverlay(this.preloader);
            this.preloader.dispose();
            this.preloader = null;
         }
         if(!isReloading)
         {
            NativeApplication.nativeApplication.addEventListener("activate",onAppActivate);
            NativeApplication.nativeApplication.addEventListener("deactivate",onAppDeactivate);
         }
         firstStart = false;
         isReloading = false;
         if(backgroundLoader == null)
         {
            backgroundLoader = new Backgroundloader();
         }
         this.checkLanguage();
      }
      
      private function checkLanguage() : void
      {
         var bgloading:Boolean;
         var genderVar:Object;
         log("checkLanguage " + String(settingsModel.getSetting("language")));
         bgloading = false;
         if(String(settingsModel.getSetting("language")) != "" && (settingsModel.getSetting("app_id") != "null" && String(settingsModel.getSetting("app_id")).length > 1))
         {
            genderVar = variablesModel.getVariableByName("geschlecht");
            if(genderVar != null && genderVar.value != "")
            {
               bgloading = this.checkBackgroundload();
               log("checkBackgroundload " + bgloading);
            }
            if(!bgloading)
            {
               log("startApp #3");
               this.startApp();
            }
         }
         else
         {
            log("startApp #2");
            startApp(false);
            setTimeout(function():void
            {
               languageChoice = new LanguageChoice();
               bottomLayer.addChild(languageChoice);
            },25);
         }
      }
      
      public function checkLanguageFinished() : void
      {
         if(this.languageChoice != null)
         {
            bottomLayer.removeChild(this.languageChoice);
            this.languageChoice = null;
         }
         this.checkLanguage();
      }
      
      private function checkBackgroundload() : Boolean
      {
         var current_day:int = int(settingsModel.getSetting("current_day"));
         var current_day_finished:Boolean = backgroundloadsModel.hasDayFinishedLoading(current_day);
         log("checkBackgroundload " + current_day + " ; " + current_day_finished);
         if(!current_day_finished)
         {
            showBgloadWrapper();
            return true;
         }
         TweenMax.to(this,0,{
            "delay":10,
            "onComplete":function():void
            {
               backgroundLoader.startLoadingInBackground();
            }
         });
         return false;
      }
      
      public function restartBgload(param1:int) : void
      {
         log("restartBgload");
         var _loc2_:int = int(settingsModel.getSetting("current_day"));
         if(param1 == _loc2_)
         {
            this.showBgloadWrapper();
         }
         else
         {
            log("Try showing latest node (FadeText)");
            this.forceTriggerNextMessage();
         }
      }
      
      public function showBgloadWrapper() : void
      {
         if(bgloadWrapper != null)
         {
            if(this.contains(bgloadWrapper))
            {
               this.removeChild(bgloadWrapper);
            }
            bgloadWrapper = null;
         }
         bgloadWrapper = new BgloadWrapper(int(settingsModel.getSetting("current_day")),"default",bgloadWrapperFinished);
         addChild(bgloadWrapper);
         TweenMax.fromTo(bgloadWrapper,0.4,{"alpha":0},{
            "alpha":1,
            "onComplete":bgloadWrapper.startBgload
         });
      }
      
      public function dispatchFixPosition(param1:Object = null) : void
      {
         this.dispatchEventWith(" fixChatPosition",false,param1);
      }
      
      private function bgloadWrapperFinished(param1:Boolean) : void
      {
         if(!param1)
         {
            this.dispatchEventWith("bgloadIsNeeded",false,{"day":int(settingsModel.getSetting("current_day"))});
         }
         else
         {
            this.dispatchEventWith("bgloadIsNeeded");
         }
         TweenMax.fromTo(bgloadWrapper,0.4,{"alpha":1},{
            "alpha":0,
            "onComplete":bgloadWrapperHidden,
            "onCompleteParams":[param1]
         });
      }
      
      private function bgloadWrapperHidden(param1:Boolean) : void
      {
         log("bgloadWrapperHidden");
         if(bgloadWrapper != null)
         {
            if(this.contains(bgloadWrapper))
            {
               this.removeChild(bgloadWrapper);
            }
            bgloadWrapper = null;
         }
         if(this._popup == null)
         {
            log("startApp #1");
            startApp();
         }
         else if(param1)
         {
            this.reload();
         }
      }
      
      public function showPopupSavegame() : void
      {
         var _loc1_:PopupSavegame = new PopupSavegame();
         showPopupSprite(_loc1_,"info",null,{"btn_ok":langModel.getLang("schließen")});
      }
      
      public function startGenerateSavegame() : void
      {
         hidePopup();
         savegamesModel.saveGame(generateSavegameFinished);
      }
      
      private function generateSavegameFinished(param1:Object) : void
      {
         log("generateSavegameFinished " + JSON.stringify(param1));
         if(param1 != null && param1["savegame_token"] != null)
         {
            showPopup(langModel.getLang("savegame_generate_success").replace("%s",param1["savegame_token"]));
         }
      }
      
      public function revertSavegameCode() : void
      {
         hidePopup();
         showPopup("Aktiven Code entfernen?\n\nDer gespeicherte Spielstand, inkl. Bics und Premium ist danach nicht mehr übertragbar.\nDu kannst diesen Code zur Wiederherstellung auch auf deinem alten Gerät eingeben.\n\nCode trotzdem entfernen?","choice",resetDecision);
      }
      
      private function resetDecision(param1:Boolean) : void
      {
         if(param1)
         {
            savegamesModel.removeActiveCode(resetDecisionFinish);
         }
      }
      
      private function resetDecisionFinish(param1:Object = null) : void
      {
      }
      
      public function enterSavegameCode() : void
      {
         hidePopup();
         setTimeout(function():void
         {
            var _loc1_:PopupSavegameEnter = new PopupSavegameEnter();
            showPopupSprite(_loc1_,"info",null,{"btn_ok":langModel.getLang("Abbrechen")});
         },500);
      }
      
      public function enterSavegameCodeStart(param1:String) : void
      {
         savegamesModel.applySavegame(param1,enterSavegameCodeFinish);
      }
      
      public function enterSavegameCodeFinish(param1:Object) : void
      {
      }
      
      public function pushContactDetails(param1:Object) : void
      {
         var _loc3_:String = "";
         if(int(tutorialsModel.getStatusByKind("first_minigame")) == 1)
         {
            _loc3_ = "first_minigame";
         }
         else if(int(tutorialsModel.getStatusByKind("first_chatcode")) == 1)
         {
            _loc3_ = "first_chatcode";
         }
         else if(int(tutorialsModel.getStatusByKind("first_call")) == 1)
         {
            _loc3_ = "first_call";
         }
         else if(int(tutorialsModel.getStatusByKind("chatdetails")) == 1)
         {
            _loc3_ = "chatdetails";
         }
         if(int(tutorialsModel.getStatusByKind("first_chapterend")) == 1)
         {
            _loc3_ = "first_chapterend";
         }
         if(_loc3_ != "")
         {
            this.showTutCircle(_loc3_);
         }
         else
         {
            this.hideTutCircle();
         }
         var _loc2_:ContactDetails = new ContactDetails(param1);
         contactDetailStack.push(_loc2_);
         _bottomLayer.addChild(_loc2_);
         _loc2_.show("left");
      }
      
      public function popContactDetails() : void
      {
         var _loc1_:ContactDetails = null;
         if(contactDetailStack != null && contactDetailStack.length > 0)
         {
            _loc1_ = ContactDetails(contactDetailStack.pop());
            if(_loc1_ != null && bottomLayer.contains(_loc1_))
            {
               _loc1_.hide("right");
            }
         }
      }
      
      private function startApp(param1:Boolean = true) : void
      {
         log("startApp");
         if(containerPage == null)
         {
            containerPage = new ContainerPage();
            _bottomLayer.addChild(containerPage);
         }
         chats = {};
         if(this.volumeUtil != null && config.os != "win")
         {
            this.volumeUtil.setupEvents();
         }
         if(this.updateUtil == null)
         {
         }
         if(this.fbUtil == null && config.os != "win")
         {
            this.fbUtil = new FbUtil();
         }
         if(this.pushService == null && config.os != "win")
         {
            this.pushService = new PushService();
         }
         if(config.os != "win")
         {
            this.applicationUtil.setStatusBar();
         }
         if(int(settingsModel.getSetting("game_playing")) == 1)
         {
            this.changeLifes(-1);
            settingsModel.setSetting("game_playing",0);
         }
         if(int(settingsModel.getSetting("currency")) >= 999999)
         {
            settingsModel.setSetting("has_flatrate",1);
         }
         if(param1)
         {
            chatTypesModel.addEventListener("chatTypeNowActive",onChatTypeActivate);
            chatTypesModel.addEventListener("chatTypeNowAvailable",onChatTypeAvailable);
            if(contactAdd == null)
            {
               contactAdd = new ContactAdd();
               _bottomLayer.addChild(contactAdd);
            }
            if(contactCall == null)
            {
               contactCall = new ContactCall();
               _bottomLayer.addChild(contactCall);
            }
            if(_gallery == null)
            {
               _gallery = new Gallery();
               _bottomLayer.addChild(_gallery);
            }
            if(settings == null)
            {
               settings = new Settings();
               _bottomLayer.addChild(settings);
            }
            if(minigame == null)
            {
               minigame = new Minigame();
               _bottomLayer.addChild(minigame);
            }
            this.loadFirstPage();
         }
         if(this.alpha < 1)
         {
            this.transitionIn();
         }
      }
      
      public function playFiltereffect(param1:Object, param2:Function) : void
      {
         var blur:RadialBlurFilter;
         var sine:SineWaveFilter;
         var pixelate:PixelateFilter;
         var line:LineGlitchFilter;
         var node:Object = param1;
         var cb:Function = param2;
         var ablauftest:Boolean = ablauftestActive();
         switch(node.nodePayload.effect)
         {
            case "blur":
               blur = new RadialBlurFilter(0,0,0);
               this.filter = blur;
               TweenMax.fromTo(blur,ablauftest ? 0.1 : 1.4,{
                  "angle":0,
                  "x":0,
                  "y":0
               },{
                  "angle":5,
                  "x":0.5,
                  "y":0.5,
                  "repeat":(ablauftest ? 1 : node.nodePayload.effect_duration),
                  "yoyo":true,
                  "onComplete":function():void
                  {
                     filter = null;
                     if(cb != null)
                     {
                        cb(node);
                     }
                  }
               });
               break;
            case "sine":
               sine = new SineWaveFilter();
               this.filter = sine;
               TweenMax.fromTo(sine,ablauftest ? 0.1 : 3.4,{
                  "amplitude":0,
                  "frequency":0,
                  "ticker":0
               },{
                  "amplitude":5,
                  "frequency":160,
                  "ticker":11,
                  "repeat":(ablauftest ? 1 : node.nodePayload.effect_duration),
                  "yoyo":true,
                  "onComplete":function():void
                  {
                     filter = null;
                     if(cb != null)
                     {
                        cb(node);
                     }
                  }
               });
               break;
            case "pixelate":
               pixelate = new PixelateFilter();
               this.filter = pixelate;
               TweenMax.fromTo(pixelate,ablauftest ? 0.1 : 0.4,{
                  "sizeX":1,
                  "sizeY":1
               },{
                  "sizeX":17,
                  "sizeY":17,
                  "repeat":(ablauftest ? 1 : node.nodePayload.effect_duration),
                  "yoyo":true,
                  "onComplete":function():void
                  {
                     filter = null;
                     if(cb != null)
                     {
                        cb(node);
                     }
                  }
               });
               break;
            case "line":
               line = new LineGlitchFilter();
               this.filter = line;
               TweenMax.fromTo(line,ablauftest ? 0.1 : 2.4,{
                  "angle":0,
                  "distance":0,
                  "size":0
               },{
                  "angle":0.1,
                  "distance":0.004,
                  "size":1,
                  "repeat":(ablauftest ? 1 : node.nodePayload.effect_duration),
                  "yoyo":true,
                  "onComplete":function():void
                  {
                     filter = null;
                     if(cb != null)
                     {
                        cb(node);
                     }
                  }
               });
               break;
            default:
               if(cb != null)
               {
                  cb(node);
               }
         }
      }
      
      public function checkChapterGroupState() : void
      {
         log("checkChapterGroupState");
         var _loc3_:Array = nodesModel.getCurrentNodes(null);
         log("checkChapterGroupState currentNodes " + _loc3_.length);
         if(_loc3_ == null || _loc3_.length <= 0)
         {
            return;
         }
         var _loc1_:Object = chaptersModel.getChapterBySort(_loc3_[0].chapter_id);
         var _loc2_:Array = nodesModel.getNextNodesToOpen(_loc1_);
         log("checkChapterGroupState chapter " + JSON.stringify(_loc1_));
         log("checkChapterGroupState nodesToOpen " + _loc2_.length);
         if(_loc2_ == null || _loc2_.length <= 0)
         {
            return;
         }
         nodesModel.continueChapterGroupOpen(_loc2_);
      }
      
      public function refreshNodeEntry(param1:Object, param2:Object, param3:Function) : void
      {
         var _loc4_:Chat = null;
         for(var _loc5_:String in chats)
         {
            _loc4_ = Chat(chats[_loc5_]);
            if(_loc4_.chatType.id == param1.chat_type_id)
            {
               _loc4_.chatContainer.refreshNodeEntry(param1);
               break;
            }
         }
         if(Boolean(param3))
         {
            TweenLite.to(this,0,{
               "delay":0.1,
               "onComplete":param3,
               "onCompleteParams":[param2]
            });
         }
      }
      
      public function replaceNode(param1:Object, param2:ChatMessageRemoved, param3:Object, param4:Function) : void
      {
         var _loc5_:Chat = null;
         log("app replaceNode " + param1.chat_type_id);
         for(var _loc6_:String in chats)
         {
            _loc5_ = Chat(chats[_loc6_]);
            if(_loc5_.chatType.id == param1.chat_type_id)
            {
               _loc5_.chatContainer.replaceNode(param1,param2,param3,param4);
               break;
            }
         }
      }
      
      public function checkStuckState() : Boolean
      {
         var _loc1_:Array = nodesModel.getCurrentNodes(null);
         var _loc2_:Object = nodesModel.getLatestNode();
         if(_loc1_ != null && _loc1_.length > 0)
         {
            if(_loc2_ != null && _loc2_.chapter_id >= 5835)
            {
               resolveMoerderChoiceGameover();
            }
            return false;
         }
         if(_loc2_ == null)
         {
            return false;
         }
         if(_loc2_ != null && _loc2_.chapter_id >= 5835)
         {
            resolveMoerderChoiceGameover();
         }
         if(_loc2_.type == "chapterend")
         {
            log("gotoChapter checkStuckState [" + _loc2_.id + "|" + _loc2_.status + "]");
            nodesModel.gotoChapter(_loc2_,[]);
         }
         else
         {
            log("getNextNodes checkStuckState [" + _loc2_.id + "|" + _loc2_.status + "]");
            nodesModel.getNextNodes(_loc2_,null);
         }
         return true;
      }
      
      public function forceTriggerNextMessage() : void
      {
         var _loc2_:Chat = null;
         var _loc1_:Array = nodesModel.getCurrentNodes(null);
         if(_loc1_ != null && _loc1_.length > 0)
         {
            for(var _loc3_:String in chats)
            {
               _loc2_ = Chat(chats[_loc3_]);
               if(_loc2_.chatType.id == _loc1_[0].chat_type_id)
               {
                  _loc2_.loadCurrentMessage(_loc1_[0],false);
                  break;
               }
            }
         }
      }
      
      public function forceNextMessage(param1:Object) : void
      {
         var _loc2_:Chat = null;
         for(var _loc3_:String in chats)
         {
            _loc2_ = Chat(chats[_loc3_]);
            if(_loc2_.chatType.id == param1.chat_type_id)
            {
               _loc2_.getNextNode(param1);
               break;
            }
         }
      }
      
      public function prepareChat(param1:int, param2:Function = null) : void
      {
         var chatTypeId:int = param1;
         var cb:Function = param2;
         if(chats[chatTypeId] != null)
         {
            if(cb != null)
            {
               cb(chatTypeId);
               return;
            }
         }
         setTimeout(function():void
         {
            var _loc2_:Object = chatTypesModel.getTypeById(chatTypeId);
            if(_loc2_ == null || _loc2_.chatlist_show != 1)
            {
               if(cb != null)
               {
                  cb(0);
                  return;
               }
            }
            var _loc1_:Chat = new Chat(_loc2_);
            _loc1_.visible = false;
            _bottomLayer.addChild(_loc1_);
            chats[_loc2_.id] = _loc1_;
            if(cb != null)
            {
               cb(_loc2_.id);
            }
         },20);
      }
      
      public function askPushPermissions() : void
      {
         var _loc1_:String = String(settingsModel.getSetting("push_auth"));
         var _loc2_:String = String(settingsModel.getSetting("push_id"));
         if(_loc1_ == "authorized" && _loc2_ != null && _loc2_ != "")
         {
            log("askPushPermissions already authorized");
            return;
         }
         this.showPopup(langModel.getLang("ask_push_permission_popup"),"choice",askPushPermissionsFinish);
      }
      
      private function askPushPermissionsFinish(param1:Boolean) : void
      {
         this.savePushPermission(param1);
      }
      
      public function savePushPermission(param1:Boolean) : void
      {
         if(param1)
         {
            this.settingsModel.setSetting("push_auth","authorized");
            this.pushService.checkAuth();
         }
         else
         {
            this.settingsModel.setSetting("push_auth","denied");
         }
      }
      
      public function setLifeNotifications() : void
      {
         var _loc1_:Number = NaN;
         var _loc3_:String = String(settingsModel.getSetting("push_auth"));
         var _loc5_:String = String(settingsModel.getSetting("push_id"));
         if(_loc3_ == "denied" || _loc5_ == null || _loc5_ == "")
         {
            return;
         }
         notificationsModel.cancelNotifications();
         var _loc2_:Number = Number(settingsModel.getSetting("lifes"));
         var _loc6_:Number = Number(settingsModel.getSetting("lifes_max"));
         var _loc4_:Number = Number(settingsModel.getSetting("lifes_cd"));
         if(_loc2_ < _loc6_)
         {
            _loc1_ = _loc4_ * (_loc6_ - _loc2_);
            notificationsModel.sendNotification(1,langModel.getLang("TheSign"),langModel.getLang("TheSign"),langModel.getLang("hearts_filledup"),{},null,_loc1_,false);
         }
      }
      
      public function adsActive() : Boolean
      {
         var _loc1_:int = int(settingsModel.getSetting("ads_ironsource_active"));
         if(_loc1_ == 1 && advertsAds != null)
         {
            return true;
         }
         return false;
      }
      
      public function playAd(param1:String, param2:Boolean = false) : Boolean
      {
         var _loc3_:int = int(settingsModel.getSetting("ads_ironsource_active"));
         if(_loc3_ != 1)
         {
            showPopup(langModel.getLang("ads_novideo"));
            return false;
         }
         if(advertsAds == null || !advertsAds.isAdReady(param1))
         {
            showPopup(langModel.getLang("ads_loading"));
            return false;
         }
         if(param2 && getAdCountdown() > 0)
         {
            showPopup(langModel.getLang("ads_nextvideo_unavailable"));
            return false;
         }
         settingsModel.saveEvent({
            "kind":"play_add",
            "network":"ironsource"
         });
         advertsAds.playRewardedVideo(param1,playAdFinished);
         this.adIsPlaying = true;
         return true;
      }
      
      public function prepareAds() : void
      {
      }
      
      public function isAdReady(param1:String) : Boolean
      {
         var _loc2_:int = int(settingsModel.getSetting("ads_ironsource_active"));
         if(_loc2_ == 1 && advertsAds != null && advertsAds.isAdReady(param1))
         {
            return true;
         }
         return false;
      }
      
      public function adIsReady(param1:String) : void
      {
         this.dispatchEventWith("adIsReady",false,{"type":param1});
      }
      
      private function playAdFinished(param1:String, param2:String = "", param3:String = "") : void
      {
         var result:String = param1;
         var network:String = param2;
         var type:String = param3;
         this.adIsPlaying = false;
         setTimeout(function():void
         {
            dispatchEventWith("adHasBeenFinished",false,{"result":result});
         },300);
         if(result == "notAvailable")
         {
            settingsModel.saveEvent({
               "kind":"play_add_error",
               "network":network,
               "reason":"notAvailable",
               "type":type
            });
         }
         else if(result == "success")
         {
            settingsModel.saveEvent({
               "kind":"play_add_finished",
               "network":network,
               "reason":"success",
               "type":type
            });
         }
         else
         {
            settingsModel.saveEvent({
               "kind":"play_add_finished",
               "network":network,
               "reason":"no_success",
               "type":type
            });
         }
      }
      
      public function loadBannerad() : void
      {
         var _loc1_:Number = Number(settingsModel.getSetting("bannerads_active"));
         if(_loc1_ == 1 && advertsAds != null)
         {
            advertsAds.fetchBanner(onBanneradsLoaded,onBanneradsError);
         }
      }
      
      private function onBanneradsLoaded() : void
      {
         banneradReady = false;
         advertsAds.showBanner();
      }
      
      private function onBanneradsError() : void
      {
         setTimeout(function():void
         {
            checkBannerads();
         },2000);
      }
      
      public function checkBannerads(param1:Number = 0) : void
      {
         var _loc5_:Number = Number(settingsModel.getSetting("bannerads_active"));
         var _loc2_:Number = Number(settingsModel.getSetting("bannerads_node_first"));
         var _loc6_:Number = Number(settingsModel.getSetting("bannerads_node_interval"));
         var _loc4_:Number = Number(settingsModel.getSetting("bannerads_node_count"));
         var _loc3_:Number = Number(settingsModel.getSetting("bannerads_start_reached"));
         var _loc7_:Boolean = false;
         if(_loc5_ != 1)
         {
            return;
         }
         if(_loc3_ == 0 && param1 != _loc2_)
         {
            return;
         }
         if(param1 == _loc2_)
         {
            log("checkBannerads. Start reached!");
            _loc3_ = 1;
            _loc7_ = true;
            settingsModel.setSetting("bannerads_start_reached",1);
         }
         if(_loc3_ == 0)
         {
            return;
         }
         _loc4_ += 1;
         settingsModel.setSetting("bannerads_node_count",_loc4_);
         if(!_loc7_ && _loc4_ < _loc6_)
         {
            return;
         }
         settingsModel.setSetting("bannerads_node_count",0);
         if(currentPageName == "Chat")
         {
            loadBannerad();
         }
         else
         {
            banneradReady = true;
         }
      }
      
      public function getAdCountdown() : Number
      {
         var _loc3_:Number = Number(settingsModel.getSetting("latest_ad"));
         var _loc1_:Date = new Date();
         var _loc4_:Number = _loc1_.time;
         return _loc3_ - _loc4_;
      }
      
      public function loadFirstPage() : void
      {
         var startChapter:Object;
         var genderchoice:int;
         var tutEpisode:Object;
         var bgloading:Boolean;
         var current_chatkind:Number;
         var initVideoPlayed:Object = tutorialsModel.getTutorialByKind("video_firststart");
         if(initVideoPlayed.status != 2)
         {
            initVideoPlayed.status = 2;
            tutorialsModel.saveTutorial(initVideoPlayed,{"status":2});
            startChapter = chaptersModel.getStartingChapter();
            if(startChapter != null)
            {
               if(startChapter.time_start != null && startChapter.time_start != "null" && startChapter.time_start != "")
               {
                  settingsModel.setSetting("node_time",startChapter.time_start);
               }
            }
            this.playVideo("intromitsound.mp4",function():void
            {
               log("loadFirstPage intro");
               loadFirstPage();
            },true,false,false);
            return;
         }
         genderchoice = int(settingsModel.getSetting("genderchoice"));
         if(genderchoice == 0)
         {
            this.addPage("GenderChoice",null,"left");
            return;
         }
         tutEpisode = _tutorialsModel.getTutorialByKind("episodeinfo");
         if(tutEpisode && tutEpisode.status == 0)
         {
            this.addPage("Episodeinfo",null,"left",{"episode":1});
            return;
         }
         bgloading = this.checkBackgroundload();
         if(bgloading)
         {
            return;
         }
         setTimeout(function():void
         {
            try
            {
               if(advertsAds == null && config.os != "win")
               {
                  advertsAds = new AdvertAds();
               }
            }
            catch(e:Error)
            {
            }
         },30);
         current_chatkind = Number(settingsModel.getSetting("current_chatkind"));
         if(current_chatkind > 0)
         {
            this.showChatkind(current_chatkind);
         }
         else
         {
            this.addPage("ContainerPage",null,"left");
            TweenMax.fromTo(bottomLayer,0.6,{"alpha":0},{"alpha":1});
         }
         if(false && this.testOverlay != null)
         {
            this.dispatchAblauftestUpdate({"kind":"app_ready"});
         }
         this.checkStuckState();
         reflinkTimeout = setTimeout(reflinksModel.fetchReflinks,25000);
      }
      
      public function getStoreLink(param1:String) : String
      {
         var _loc2_:String = settingsModel.getLangugeString();
         if(param1 != "android" && this.config.os == "ios" || param1 == "ios")
         {
            if(_loc2_ == "de")
            {
               return "https://itunes.apple.com/de/app/the-sign/id1523027135?action=write-review";
            }
            return "https://itunes.apple.com/de/app/the-sign/id1523027135?action=write-review";
         }
         return "https://play.google.com/store/apps/details?id=air.de.sponsorads.thesign";
      }
      
      public function getAgbLink() : String
      {
         return "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/";
      }
      
      public function getDatenschutzLink() : String
      {
         var _loc1_:String = settingsModel.getLangugeString();
         if(_loc1_ == "de")
         {
            return "https://www.reality-games.com/datenschutz.php";
         }
         return "https://www.reality-games.com/en/datenschutz.php";
      }
      
      public function gotoStore(param1:String = null) : void
      {
         navigateToURL(new URLRequest(this.getStoreLink(param1)));
      }
      
      public function playParticleAnimation(param1:String, param2:Number = 0, param3:Number = 0, param4:Number = 1, param5:Number = -1) : void
      {
         var name:String = param1;
         var x:Number = param2;
         var y:Number = param3;
         var scale:Number = param4;
         var duration:Number = param5;
         var ps:PDParticleSystem = new PDParticleSystem(assets.getXml(name),assets.getTexture(name));
         addChild(ps);
         ps.alignPivot("center","center");
         ps.x = x;
         ps.y = y;
         ps.scaleX = scale;
         ps.scaleY = scale;
         Starling.juggler.add(ps);
         if(duration > 0)
         {
            ps.start(duration);
            TweenLite.to(ps,0,{
               "delay":duration,
               "onComplete":function():void
               {
                  Starling.juggler.remove(ps);
                  removeChild(ps);
                  ps = null;
               }
            });
         }
      }
      
      public function getPendingPurchase(param1:String) : Object
      {
         var _loc2_:int = 0;
         if(this.pending_purchases != null && this.pending_purchases.length > 0)
         {
            _loc2_ = 0;
            while(_loc2_ < this.pending_purchases.length)
            {
               if(this.pending_purchases[_loc2_].kind == param1)
               {
                  return this.pending_purchases[_loc2_];
               }
               _loc2_++;
            }
         }
         return null;
      }
      
      public function addPendingPurchase(param1:String, param2:Number, param3:Number, param4:Function = null) : void
      {
         this.pending_purchases.push({
            "kind":param1,
            "amount":param2,
            "price":param3,
            "cb":param4
         });
      }
      
      public function resolvePendingPurchases(param1:Boolean = true) : void
      {
         var _loc2_:Function = null;
         var _loc3_:int = 0;
         var _loc4_:Object = null;
         if(this.pending_purchases != null && this.pending_purchases.length > 0)
         {
            _loc3_ = 0;
            while(_loc3_ < this.pending_purchases.length)
            {
               if(this.pending_purchases[_loc3_].cb != null)
               {
                  _loc2_ = this.pending_purchases[_loc3_].cb;
               }
               switch(this.pending_purchases[_loc3_].kind)
               {
                  case "currency":
                     break;
                  case "hearts":
                     if(param1)
                     {
                        if(this.changeCurrency(this.pending_purchases[_loc3_].price * -1,true))
                        {
                           if(_loc2_ != null)
                           {
                              _loc2_(true);
                           }
                           this.changeLifes(this.pending_purchases[_loc3_].amount);
                           settingsModel.saveEvent({
                              "kind":"hearts_bought",
                              "heart_amount":int(this.pending_purchases[_loc3_].amount),
                              "price":int(this.pending_purchases[_loc3_].price)
                           });
                        }
                        else if(_loc2_ != null)
                        {
                           _loc2_(false);
                        }
                     }
                     else if(_loc2_ != null)
                     {
                        _loc2_(false);
                     }
                     break;
                  case "key":
                  case "block":
                  case "bomb":
                     if(param1)
                     {
                        if(this.changeCurrency(this.pending_purchases[_loc3_].price * -1,true))
                        {
                           if(_loc2_ != null)
                           {
                              _loc2_(true);
                           }
                           settingsModel.saveEvent({
                              "kind":"boost_bought",
                              "boost_kind":this.pending_purchases[_loc3_].kind,
                              "boost_amount":this.pending_purchases[_loc3_].amount,
                              "price":this.pending_purchases[_loc3_].price
                           });
                           this.changeBoostAmount(this.pending_purchases[_loc3_].kind,this.pending_purchases[_loc3_].amount);
                        }
                        else if(_loc2_ != null)
                        {
                           _loc2_(false);
                        }
                     }
                     else if(_loc2_ != null)
                     {
                        _loc2_(false);
                     }
                     break;
                  case "moerder_choice":
                     this.showMoerderPopup();
                     break;
                  case "gamecategory_skip":
                     if(param1)
                     {
                        _loc4_ = gamecategoriesModel.getActiveCategory();
                        if(_loc4_ != null && this.changeCurrency(this.pending_purchases[_loc3_].price * -1,true))
                        {
                           gamecategoriesModel.resolveActiveCategory(true);
                           if(_loc2_ != null)
                           {
                              _loc2_(true);
                           }
                        }
                        else if(_loc2_ != null)
                        {
                           _loc2_(false);
                        }
                     }
                     else if(_loc2_ != null)
                     {
                        _loc2_(false);
                     }
                     break;
                  default:
                     if(_loc2_ != null)
                     {
                        _loc2_(param1);
                     }
               }
               _loc3_++;
            }
            this.pending_purchases = [];
         }
      }
      
      public function showPaymentOverlay(param1:String = "default", param2:Boolean = false) : void
      {
         var kind:String = param1;
         var onlypremium:Boolean = param2;
         log("showPaymentOverlay " + kind);
         if(assets.getTextureAtlas("paymentscreen_0") == null)
         {
            assets.enqueue(File.applicationDirectory.resolvePath("assets/graphics/content/paymentscreen"));
            assets.loadQueue((function():*
            {
               var onComplete:Function;
               return onComplete = function():void
               {
                  showPaymentOverlayFinish(kind,onlypremium);
               };
            })());
         }
         else
         {
            showPaymentOverlayFinish(kind,onlypremium);
         }
      }
      
      private function showPaymentOverlayFinish(param1:String = "default", param2:Boolean = false) : void
      {
         switch(param1)
         {
            case "flatrateinfo":
               showFlatrateOverlay();
               break;
            case "premiuminfo":
               showPremiumOverlay();
               break;
            default:
               showPayments(param2);
         }
      }
      
      private function showFlatrateOverlay() : void
      {
         if(this.flatrateOverlay && this._middleLayer.contains(this.flatrateOverlay))
         {
            this.removeOverlay(this.flatrateOverlay);
            this.flatrateOverlay = null;
         }
         log("showFlatrateOverlay");
         flatrateOverlay = new PaymentFlatrateOverlay();
         addOverlay(flatrateOverlay);
      }
      
      private function showPremiumOverlay() : void
      {
         if(this.premiumOverlay && this._middleLayer.contains(this.premiumOverlay))
         {
            this.removeOverlay(this.premiumOverlay);
            this.premiumOverlay = null;
         }
         log("showPremiumOverlay");
         premiumOverlay = new PaymentPremiumOverlay();
         addOverlay(premiumOverlay);
      }
      
      public function hidePaymentOverlays() : void
      {
         if(this.premiumOverlay && this._middleLayer.contains(this.premiumOverlay))
         {
            this.removeOverlay(this.premiumOverlay);
            this.premiumOverlay = null;
         }
         if(this.flatrateOverlay && this._middleLayer.contains(this.flatrateOverlay))
         {
            this.removeOverlay(this.flatrateOverlay);
            this.flatrateOverlay = null;
         }
         if(this.paymentOverlay && this._middleLayer.contains(this.paymentOverlay))
         {
            this.removeOverlay(this.paymentOverlay);
            this.paymentOverlay = null;
         }
      }
      
      private function showPayments(param1:Boolean = false) : void
      {
         var onlypremium:Boolean = param1;
         if(this.paymentOverlay && this._middleLayer.contains(this.paymentOverlay))
         {
            this.removeOverlay(this.paymentOverlay);
            this.paymentOverlay = null;
         }
         inAppModel.fetchPaymentInfo(function(param1:Boolean):void
         {
            if(param1)
            {
               dispatchEventWith("paymentOpened");
               paymentOverlay = new PaymentOverlay(onlypremium);
               addOverlay(paymentOverlay);
            }
            else
            {
               showPopup(langModel.getLang("con_error_5786"));
            }
         },true,false);
      }
      
      public function showLifesOverlay() : void
      {
         if(this.lifesOverlay && this._middleLayer.contains(this.lifesOverlay))
         {
            this.removeOverlay(this.lifesOverlay);
            this.lifesOverlay = null;
         }
         this.lifesOverlay = new LifesOverlay();
         this.addOverlay(this.lifesOverlay);
      }
      
      public function showBoostKeyOverlay() : void
      {
         if(this.boostKeyOverlay && this._middleLayer.contains(this.boostKeyOverlay))
         {
            this.removeOverlay(this.boostKeyOverlay);
            this.boostKeyOverlay = null;
         }
         this.boostKeyOverlay = new KeyBoostOverlay();
         this.addOverlay(this.boostKeyOverlay);
      }
      
      public function showBoostBombOverlay() : void
      {
         if(this.boostBombOverlay && this._middleLayer.contains(this.boostBombOverlay))
         {
            this.removeOverlay(this.boostBombOverlay);
            this.boostBombOverlay = null;
         }
         this.boostBombOverlay = new BombBoostOverlay();
         this.addOverlay(this.boostBombOverlay);
      }
      
      public function showBoostBlockOverlay() : void
      {
         if(this.boostBlockOverlay && this._middleLayer.contains(this.boostBlockOverlay))
         {
            this.removeOverlay(this.boostBlockOverlay);
            this.boostBlockOverlay = null;
         }
         this.boostBlockOverlay = new BlockBoostOverlay();
         this.addOverlay(this.boostBlockOverlay);
      }
      
      public function showChatkind(param1:int) : void
      {
         log("showChatkind " + param1);
         if(this.chatkind != null && this.bottomLayer.contains(this.chatkind))
         {
            if(this.chatkind.chatKind.id == param1)
            {
               return;
            }
            this.bottomLayer.removeChild(this.chatkind);
         }
         settingsModel.setSetting("current_chatkind",param1);
         var _loc3_:Object = chatKindsModel.getKindById(param1);
         var _loc2_:FadeText = new FadeText({"nodePayload":{"text_id":_loc3_.text_id}},false);
         addOverlay(_loc2_);
         _loc2_.addEventListener("fadetextHasBeenHidden",fadeTextFinished);
         setTimeout(showChatkindFinished,1000);
      }
      
      private function showChatkindFinished() : void
      {
         var _loc1_:Object = chatTypesModel.getActiveChatType();
         if(this.currentPage != null)
         {
            this.currentPage.hide();
         }
         this.chatkind = new Chat(_loc1_);
         bottomLayer.addChild(this.chatkind);
         if(this.currentPage != null)
         {
            this.currentPage.hide();
         }
         this.currentPage = this.chatkind;
         this.currentPage.show();
      }
      
      public function shake(param1:Number = 0.04, param2:Number = 25, param3:Number = 3) : void
      {
         TweenMax.fromTo(this,param1,{"x":param3 * -1},{
            "x":param3,
            "yoyo":true,
            "repeat":param2
         });
         TweenMax.fromTo(this,param1,{"y":param3},{
            "y":param3 * -1,
            "yoyo":true,
            "repeat":param2,
            "onComplete":shakeFinish
         });
      }
      
      private function shakeFinish() : void
      {
         TweenMax.to(this,0.04,{
            "x":0,
            "y":0
         });
      }
      
      private function fadeTextFinished(param1:starling.events.Event = null) : void
      {
         var _loc2_:FadeText = FadeText(param1.currentTarget);
         _loc2_.removeEventListener("fadetextHasBeenHidden",showChatkindFinished);
         removeOverlay(_loc2_);
         _loc2_ = null;
      }
      
      public function hideChatkind() : void
      {
         if(this.chatkind != null && this.bottomLayer.contains(this.chatkind))
         {
            this.addPage("ContainerPage");
            bottomLayer.setChildIndex(this.chatkind,bottomLayer.numChildren - 1);
            TweenLite.to(this.chatkind,1,{
               "alpha":0,
               "onComplete":hideChatkindFinished
            });
         }
         else
         {
            hideChatkindFinished();
         }
      }
      
      private function hideChatkindFinished() : void
      {
         this.bottomLayer.removeChild(this.chatkind);
         this.chatkind = null;
         settingsModel.setSetting("current_chatkind",0);
      }
      
      public function fbShareFinished(param1:Boolean = false) : void
      {
         this.dispatchEventWith("fbShareFinished",false,{"success":param1});
      }
      
      public function shareForLifes() : void
      {
         if(this.fbUtil == null)
         {
            return;
         }
         this.addEventListener("fbShareFinished",onLifeShareFinished);
         this.fbUtil.shareLink(this.langModel.getLang("fb_share_link"),this.langModel.getLang("fb_share_title"),this.langModel.getLang("fb_share_description"));
      }
      
      private function onLifeShareFinished(param1:starling.events.Event) : void
      {
         var _loc3_:Number = NaN;
         this.removeEventListener("fbShareFinished",onLifeShareFinished);
         var _loc2_:Boolean = param1.data && param1.data.success && param1.data.success === true ? true : false;
         if(_loc2_)
         {
            if(Number(this.settingsModel.getSetting("share_heart_finished")) === 0)
            {
               _loc3_ = Number(this.settingsModel.getSetting("share_heart_reward"));
               settingsModel.saveEvent({
                  "kind":"share",
                  "type":"facebook",
                  "amount":_loc3_
               });
               this.settingsModel.setSetting("share_heart_finished",1);
               this.changeLifes(_loc3_);
            }
         }
         else
         {
            this.showPopup(this.langModel.getLang("share_failed"));
         }
      }
      
      public function shareWhatsappForLifes() : void
      {
         navigateToURL(new URLRequest("whatsapp://send?text=" + this.langModel.getLang("whatsapp_share_text")));
         setTimeout(function():void
         {
            var _loc1_:Number = NaN;
            if(Number(settingsModel.getSetting("share_heart_whatsapp_finished")) === 0)
            {
               _loc1_ = Number(settingsModel.getSetting("share_heart_whatsapp_reward"));
               settingsModel.saveEvent({
                  "kind":"share",
                  "type":"whatsapp",
                  "amount":_loc1_
               });
               settingsModel.setSetting("share_heart_whatsapp_finished",1);
               changeLifes(_loc1_);
            }
         },2500);
      }
      
      public function changeCurrency(param1:Number, param2:Boolean = false) : Boolean
      {
         var amountMissing:Number;
         var popupBics:PopupBics;
         var amount:Number = param1;
         var silent:Boolean = param2;
         var currency:Number = Number(settingsModel.getSetting("currency"));
         var has_flatrate:Boolean = settingsModel.hasFlat();
         if(!has_flatrate)
         {
            if(amount < 0 && currency < Math.abs(amount))
            {
               if(!silent)
               {
                  amountMissing = Math.abs(amount) - currency;
                  popupBics = new PopupBics(amountMissing);
                  this.showPopupSprite(popupBics,"choice",function(param1:Boolean):void
                  {
                     if(param1)
                     {
                        showPaymentOverlay();
                     }
                     else
                     {
                        resolvePendingPurchases(false);
                     }
                  });
               }
               return false;
            }
            settingsModel.setSetting("currency",Math.max(0,currency + amount));
         }
         if(has_flatrate || amount > 0)
         {
            this.resolvePendingPurchases(true);
         }
         dispatchCurrencyChange();
         return true;
      }
      
      public function dispatchGalleryFlatUpdate() : void
      {
         this.dispatchEventWith("galleryFlatAvailable");
      }
      
      public function dispatchPremiumUpdate() : void
      {
         this.dispatchEventWith("premiumAvailable");
      }
      
      public function dispatchBgLoadFinished() : void
      {
         this.dispatchEventWith("galleryBgloadFinished");
      }
      
      public function dispatchCurrencyChange() : void
      {
         this.dispatchEventWith("currencyHasChanged");
      }
      
      public function dispatchLifesChange(param1:String = "sub") : void
      {
         this.dispatchEventWith("lifeHasChanged",false,{"kind":param1});
      }
      
      public function dispatchWritingFinished(param1:int, param2:int) : void
      {
         log("dispatchWritingFinished " + param1);
         this.dispatchEventWith("writingIsFinished",false,{
            "node_id":param1,
            "chat_type_id":param2
         });
      }
      
      public function showMainMenu() : void
      {
         if(this.mainMenuOverlay != null)
         {
            removeOverlay(this.mainMenuOverlay);
            this.mainMenuOverlay = null;
         }
         this.mainMenuOverlay = new MenuOverlay();
         addOverlay(this.mainMenuOverlay);
         this.mainMenuOverlay.show();
      }
      
      public function showFlimmerPicture(param1:Object, param2:Function = null) : void
      {
         var filename:String;
         var filenameOrig:String;
         var language:String;
         var fileStorage:File;
         var node:Object = param1;
         var cb:Function = param2;
         log("showFlimmerPicture " + node.id);
         flimmerpictureNode = node;
         flimmerpictureCb = cb;
         if(flimmerPicture != null)
         {
            TweenMax.killTweensOf(flimmerPicture);
            removeOverlay(flimmerPicture);
         }
         filename = flimmerpictureNode.nodePayload["filename"];
         filenameOrig = filename;
         if(assets.checkStandaloneTextureName(filename))
         {
            log("showFlimmerPicture #2");
            showFlimmerPictureStart();
         }
         else
         {
            language = settingsModel.getLangugeString();
            if(language != "de")
            {
               filename = filename + "_" + language;
               fileStorage = File.applicationStorageDirectory.resolvePath("assets/picture/" + language + "/" + filename + ".png");
            }
            if(language == "de" || fileStorage == null || !fileStorage.exists)
            {
               filename = filenameOrig;
               fileStorage = File.applicationStorageDirectory.resolvePath("assets/picture/" + filename + ".png");
            }
            if(!fileStorage.exists)
            {
               log("flimmerPicture not found! #1");
               flimmerPictureFinish();
               return;
            }
            log("showFlimmerPicture #3");
            assets.enqueue(fileStorage);
            assets.loadQueue((function():*
            {
               var onComplete:Function;
               return onComplete = function():void
               {
                  try
                  {
                     log("showFlimmerPicture #4");
                     showFlimmerPictureStart();
                  }
                  catch(e:Error)
                  {
                  }
               };
            })());
         }
      }
      
      public function loadPicture(param1:String, param2:Function = null, param3:Object = null) : void
      {
         var texturePath:String;
         var filePngLocal:File;
         var fileJpgLocal:File;
         var filePng:File;
         var fileJpg:File;
         var filename:String = param1;
         var cb:Function = param2;
         var cbOptions:Object = param3;
         var filenameOrig:String = filename;
         var language:String = settingsModel.getLangugeString();
         if(language != "de")
         {
            filename = filename + "_" + language;
         }
         if(assets.checkStandaloneTextureName(filename) === true)
         {
            if(cb != null)
            {
               cb(cbOptions);
            }
         }
         else
         {
            filePngLocal = null;
            fileJpgLocal = null;
            filePng = null;
            fileJpg = null;
            if(filename != "" && filename != null)
            {
               if(language != "de")
               {
                  filename = filenameOrig + "_" + language;
                  texturePath = "assets/picture/" + language + "/";
                  filePng = File.applicationStorageDirectory.resolvePath(texturePath + filename + ".png");
                  fileJpg = File.applicationStorageDirectory.resolvePath(texturePath + filename + ".jpg");
                  filePngLocal = File.applicationDirectory.resolvePath(texturePath + filename + ".png");
                  fileJpgLocal = File.applicationDirectory.resolvePath(texturePath + filename + ".jpg");
               }
               if(language == "de" || (filePng == null || !filePng.exists) && (fileJpg == null || !fileJpg.exists) && (filePngLocal == null || !filePngLocal.exists) && (fileJpgLocal == null || !fileJpgLocal.exists))
               {
                  filename = filenameOrig;
                  texturePath = "assets/picture/";
                  filePng = File.applicationStorageDirectory.resolvePath(texturePath + filename + ".png");
                  fileJpg = File.applicationStorageDirectory.resolvePath(texturePath + filename + ".jpg");
                  filePngLocal = File.applicationDirectory.resolvePath(texturePath + filename + ".png");
                  fileJpgLocal = File.applicationDirectory.resolvePath(texturePath + filename + ".jpg");
               }
            }
            if(assets.checkStandaloneTextureName(filename) === true)
            {
               if(cb != null)
               {
                  cb(cbOptions);
               }
            }
            else
            {
               if(filePng && filePng.exists)
               {
                  assets.enqueue(filePng);
               }
               if(fileJpg && fileJpg.exists)
               {
                  assets.enqueue(fileJpg);
               }
               if(filePngLocal && filePngLocal.exists)
               {
                  assets.enqueue(filePngLocal);
               }
               if(fileJpgLocal && fileJpgLocal.exists)
               {
                  assets.enqueue(fileJpgLocal);
               }
               assets.loadQueue((function():*
               {
                  var onComplete:Function;
                  return onComplete = function():void
                  {
                     try
                     {
                        if(cb != null)
                        {
                           cb(cbOptions);
                        }
                     }
                     catch(e:Error)
                     {
                     }
                  };
               })());
            }
         }
      }
      
      private function showFlimmerPictureStart() : void
      {
         var _loc4_:String = settingsModel.getLangugeString();
         var _loc1_:String = flimmerpictureNode.nodePayload["filename"];
         if(_loc4_ != "de" && assets.checkStandaloneTextureName(_loc1_ + "_" + _loc4_))
         {
            _loc1_ = _loc1_ + "_" + _loc4_;
         }
         flimmerPicture = new Sprite();
         var _loc5_:Image = assets.getTextureAsImage(_loc1_);
         if(_loc5_ == null)
         {
            log("flimmerPicture not found! #2");
         }
         _loc5_.x = 0;
         _loc5_.y = (config.stageHeight - 739 * config.stageScaleY) / 2;
         _loc5_.width = config.stageWidth;
         _loc5_.height = config.stageWidth + 311 * config.stageScaleX;
         flimmerPicture.addChild(_loc5_);
         _loc5_.alignPivot("center","center");
         _loc5_.x = config.stageWidth * 0.5;
         _loc5_.y = config.stageHeight * 0.5;
         addOverlay(flimmerPicture);
         flimmerPicture.alpha = 0;
         var _loc6_:Boolean = ablauftestActive();
         var _loc2_:Number = _loc6_ ? 0 : 3;
         var _loc7_:Number = _loc6_ ? 0 : 0.1;
         var _loc3_:TimelineMax = new TimelineMax({
            "repeat":_loc2_,
            "repeatDelay":_loc7_,
            "onComplete":flimmerPictureFinish
         });
         _loc3_.to(flimmerPicture,0.05,{
            "alpha":1,
            "ease":Sine.easeInOut
         });
         _loc3_.to(flimmerPicture,0.05,{
            "alpha":0,
            "ease":Sine.easeInOut
         });
         _loc3_.to(flimmerPicture,0.05,{
            "alpha":0.3,
            "ease":Sine.easeInOut
         });
         _loc3_.to(flimmerPicture,0.1,{
            "alpha":0,
            "ease":Sine.easeInOut
         });
      }
      
      public function flimmerPictureFinish() : void
      {
         if(flimmerPicture != null)
         {
            TweenMax.killTweensOf(flimmerPicture);
            removeOverlay(flimmerPicture);
         }
         if(flimmerpictureCb != null)
         {
            flimmerpictureCb(flimmerpictureNode);
            flimmerpictureNode = null;
            flimmerpictureCb = null;
         }
      }
      
      public function explode(param1:Number = 0, param2:Number = 0) : void
      {
         if(skull != null)
         {
            return;
         }
         skull = assets.getTextureAsImage("skull");
         _middleLayer.addChild(skull);
         skull.alignPivot("center","center");
         skull.color = 0;
         skull.touchable = false;
         skull.x = param1;
         skull.y = param2;
         skull.visible = true;
         TweenMax.fromTo(skull,1.2,{
            "alpha":0,
            "scaleX":0,
            "scaleY":0
         },{
            "alpha":1,
            "scaleX":1.8,
            "scaleY":1.8,
            "x":config.stageWidth * 0.5,
            "y":config.stageHeight * 0.5,
            "onComplete":explodeFinish
         });
         this.playSound("alarm");
      }
      
      private function explodeFinish() : void
      {
         TweenMax.to(skull,0.2,{
            "alpha":0,
            "onComplete":hideSkull
         });
      }
      
      private function hideSkull() : void
      {
         skull.visible = false;
         this._middleLayer.removeChild(skull);
         skull = null;
      }
      
      public function changeBoostAmount(param1:String, param2:int) : Boolean
      {
         var _loc3_:Object = gameboostsModel.getBoostByType(param1);
         if(_loc3_ == null)
         {
            return false;
         }
         if(param2 < 0 && _loc3_.amount < Math.abs(param2))
         {
            return false;
         }
         _loc3_.amount = Math.max(0,_loc3_.amount + param2);
         gameboostsModel.saveBoost(_loc3_,{"amount":_loc3_.amount});
         gameboostsModel.dispatchBoostChange();
         return true;
      }
      
      public function changeLifes(param1:Number) : Boolean
      {
         var _loc2_:int = int(settingsModel.getSetting("lifes"));
         var _loc3_:int = int(settingsModel.getSetting("heart_flatrate"));
         if(_loc3_ != 1 && param1 < 0 && _loc2_ < Math.abs(param1))
         {
            showLifesOverlay();
            return false;
         }
         if(_loc3_ != 1)
         {
            settingsModel.setSetting("lifes",_loc2_ + param1);
         }
         dispatchLifesChange(param1 > 0 ? "add" : "sub");
         return true;
      }
      
      public function lifeUsed() : void
      {
         var _loc2_:int = int(settingsModel.getSetting("lifes_max"));
         var _loc1_:int = int(settingsModel.getSetting("lifes"));
         if(_loc1_ > 0)
         {
            settingsModel.setSetting("lifes",_loc1_ - 1);
            settingsModel.saveLifeUsed(lifeUsedFinish,_loc2_,_loc1_);
         }
      }
      
      private function lifeUsedFinish(param1:Object) : void
      {
         var _loc2_:int = int(settingsModel.getSetting("lifes"));
         var _loc3_:int = int(settingsModel.getSetting("lifes_max"));
         if(param1 != null && param1["life_cd"] != null)
         {
            if(param1["new_life"] != null && param1["new_life"] > 0)
            {
               _loc2_ = Math.min(_loc2_ + param1["new_life"],_loc3_);
               settingsModel.setSetting("lifes",_loc2_);
            }
         }
         this.dispatchLifesChange("sub");
      }
      
      public function startAudioplayer(param1:Object) : void
      {
         if(this.audioPlayer == null)
         {
            this.audioPlayer = new ChatAudioPlayer();
            addOverlay(audioPlayer);
         }
         audioPlayer.setNode(param1);
         audioPlayer.show();
      }
      
      public function startPhoneCall(param1:Object) : void
      {
         if(this.phoneCall == null)
         {
            this.phoneCall = new PhoneCall();
            addOverlay(phoneCall);
         }
         phoneCall.setNode(param1);
         phoneCall.show();
      }
      
      public function startPhoneCallWithData(param1:String = "", param2:String = "", param3:String = "", param4:String = "eingehend") : void
      {
         if(this.phoneCall == null)
         {
            this.phoneCall = new PhoneCall();
            addOverlay(phoneCall);
         }
         phoneCall.setInfos(param1,param2,param3,param4);
         phoneCall.show();
      }
      
      public function showPopup(param1:String = "", param2:String = "info", param3:Function = null, param4:Object = null, param5:String = "default") : void
      {
         if(this._popup == null)
         {
            this._popup = new Popup();
            this.topLayer.addChild(this._popup);
         }
         if(this._popup != null)
         {
            this._popup.setColorMode(param5);
            this._popup.show(param1,param2,param3,param4);
         }
      }
      
      public function showPopupSprite(param1:Sprite, param2:String = "info", param3:Function = null, param4:Object = null, param5:String = "default") : void
      {
         if(this._popup == null)
         {
            this._popup = new Popup();
            this.topLayer.addChild(this._popup);
         }
         if(this._popup != null)
         {
            this._popup.setColorMode(param5);
            this._popup.showSprite(param1,param2,param3,param4);
         }
      }
      
      public function hidePopup() : void
      {
         if(this._popup != null)
         {
            this._popup.hideFinished();
         }
      }
      
      public function ablauftestActive() : Boolean
      {
         if(false && testOverlay != null && testOverlay.status == "running")
         {
            return true;
         }
         return false;
      }
      
      public function showFullscreenPicture(param1:Object, param2:Number, param3:Number) : void
      {
         log("showFullscreenPicture " + JSON.stringify(param1));
         var _loc4_:PictureShow = new PictureShow(param1,param2,param3);
         _middleLayer.addChild(_loc4_);
         if(ablauftestActive())
         {
            setTimeout(_loc4_.hide,10);
         }
      }
      
      private function onChatTypeActivate(param1:starling.events.Event) : void
      {
         log("app.onChatTypeActivate");
         var _loc4_:Object = param1.data;
         if(_loc4_ == null || _loc4_.active == 0 || _loc4_.chatlist_show == 0)
         {
            return;
         }
         var _loc2_:Boolean = false && testOverlay != null && testOverlay.status == "running";
         var _loc3_:Object = nodesModel.getCurrentNodes(_loc4_);
         if(_loc2_)
         {
            if(_loc3_ != null && _loc3_.length > 0)
            {
               log("app.onChatTypeActivate dispatchAblauftestUpdate new_chapter");
               this.dispatchAblauftestUpdate({
                  "kind":"new_chapter",
                  "chatType":_loc4_
               });
            }
         }
         log("app.onChatTypeActivate #2");
         if(!_loc2_ && _loc3_ != null && _loc3_.length > 0)
         {
            log("app.onChatTypeActivate #3");
            if(_loc4_ != null)
            {
               log("app.onChatTypeActivate #4");
               this.toast.setChatType(_loc4_);
               this.toast.show();
            }
         }
      }
      
      private function onChatTypeAvailable(param1:starling.events.Event) : void
      {
         var _loc2_:Object = param1.data;
         if(_loc2_ == null)
         {
            return;
         }
      }
      
      public function showMoerderPopupStart() : void
      {
         var tut:Object;
         this.removeMoerderPopup();
         settingsModel.setSetting("moerder_choice_active",1);
         tut = tutorialsModel.getTutorialByKind("moerder_tipp");
         if(tut)
         {
            if(tut.status > 1)
            {
               this.showMoerderPopup();
            }
            else if(!ablauftestActive())
            {
               this.showPopup(langModel.getLang("murder_popup_start"),"info",function():void
               {
                  tut.status = 2;
                  tutorialsModel.saveTutorial(tut,{"status":2});
                  showMoerderPopup();
               });
            }
            else
            {
               tut.status = 2;
               tutorialsModel.saveTutorial(tut,{"status":2});
               showMoerderPopup();
            }
         }
      }
      
      private function showMoerderPopup() : void
      {
         if(!ablauftestActive())
         {
            this.moerderPopup = new PopupMoerder();
            this.addOverlay(this.moerderPopup);
            this.moerderPopup.show(moerderPopupResult);
         }
         else
         {
            moerderPopupResult("belassen");
         }
      }
      
      public function removeMoerderPopup() : void
      {
         if(this.moerderPopup)
         {
            this.removeOverlay(this.moerderPopup);
            this.moerderPopup = null;
         }
      }
      
      private function moerderPopupResult(param1:String) : void
      {
         switch(param1)
         {
            case "payment":
               addPendingPurchase("moerder_choice",1,0);
               break;
            case "belassen":
            case "tippen":
               this.moerderPopupResolve(true);
         }
      }
      
      private function moerderPopupResolve(param1:Boolean = true) : void
      {
         settingsModel.setSetting("moerder_choice_latest",int(settingsModel.getSetting("current_day")) + 1);
         settingsModel.setSetting("moerder_choice_active",0);
         var _loc2_:Array = nodesModel.getCurrentNodes(null);
         if(_loc2_ != null && _loc2_.length > 0)
         {
            this.forceNextMessage(_loc2_[0]);
         }
      }
      
      public function resolveMoerderChoiceGameover() : void
      {
         log("resolveMoerderChoiceGameover");
         var _loc2_:Array = reflinksModel.getReflinks();
         var _loc1_:Array = backgroundloadsModel.getUnfinishedReflinkFiles();
         if(_loc2_.length > 0)
         {
            if(_loc1_.length > 0)
            {
               backgroundLoader.startLoadingReflinks(true);
            }
            else if(_loc2_.length > 0)
            {
               addPage("Reflinks",null,"left");
            }
         }
      }
      
      private function resolveMoerderChoiceGameoverCb(param1:Boolean) : void
      {
         var _loc2_:String = null;
         var _loc4_:Boolean = false;
         var _loc3_:String = null;
         var _loc5_:String = null;
         if(param1)
         {
            _loc2_ = String(settingsModel.getSetting("moerder_tipp_current"));
            _loc4_ = _loc2_ == "HANS";
            _loc3_ = settingsModel.getLangugeString();
            _loc5_ = "https://sieben-game.de/info.php";
            if(_loc3_ != "de")
            {
               if(_loc3_ == "fre")
               {
                  _loc5_ = "https://sieben-game.de/info_fr.php";
               }
               else
               {
                  _loc5_ = "https://sieben-game.de/info_e.php";
               }
            }
            if(_loc4_)
            {
               _loc5_ += "?cor=1568";
            }
            navigateToURL(new URLRequest(_loc5_));
         }
      }
      
      public function openResolvedEnterContact() : void
      {
         showPopup(langModel.getLang("murder_popup_inputheader"),"info_entercontact",null,null);
      }
      
      public function rewardLevelWin(param1:Object, param2:Number) : void
      {
         var _loc3_:Number = this.gamelevelsModel.getLevelWins(param1);
         _loc3_ = Math.round(_loc3_ * param2);
         this.changeCurrency(_loc3_);
      }
      
      public function playSound(param1:String) : void
      {
         var _loc2_:MyAudioPlayer = null;
         if(!isSoundActive())
         {
            return;
         }
         if(this.audioPlayers == null || this.audioPlayers.length == 0)
         {
            this.prepareAudioPlayer();
         }
         if(MediaPlayer.isSupported)
         {
            _loc2_ = this.getAudioPlayer();
            _loc2_.playSound(param1);
         }
         else
         {
            assets.playSound(param1);
         }
      }
      
      private function onAppDeactivate(param1:flash.events.Event) : void
      {
         if(config.os != "win")
         {
            NativeApplication.nativeApplication.systemIdleMode = "normal";
         }
         if(this.notificationsModel != null)
         {
            this.notificationsModel.setupNotifications();
         }
         this.appActive = false;
         if(this.config.os != "win")
         {
            clearTimeout(this.activateTimeout);
            clearTimeout(this.activateTimeout2);
            Starling.current.skipUnchangedFrames = false;
            Starling.current.stop(true);
         }
         if(this.volumeUtil != null)
         {
            volumeUtil.removeEvents();
         }
         if(this.videoContainer)
         {
            this.videoContainer.pauseVideo();
         }
      }
      
      private function onAppActivate(param1:flash.events.Event) : void
      {
         var evt:flash.events.Event = param1;
         if(this.notificationsModel != null)
         {
            this.notificationsModel.cancelNotifications();
         }
         if(this.latestAppStart == null || this.config.getNumberOfDay(this.latestAppStart) > 0)
         {
            onFetchSettings();
         }
         if(this.volumeUtil != null)
         {
            this.volumeUtil.setupEvents();
         }
         if(this.transitionOutTween != null)
         {
            this.transitionOutTween = null;
            this.transitionOut(this.transition_cb);
         }
         else if(this.transitionInTween != null)
         {
            this.transitionInTween = null;
            this.transitionIn(this.transition_cb);
         }
         if(this.config.os != "win")
         {
            Starling.current.start();
            clearTimeout(this.activateTimeout);
            clearTimeout(this.activateTimeout2);
            this.activateTimeout = setTimeout(function():void
            {
               Starling.current.render();
               if(applicationUtil)
               {
                  applicationUtil.setStatusBar();
               }
            },750);
            this.activateTimeout2 = setTimeout(function():void
            {
               NativeApplication.nativeApplication.systemIdleMode = "keepAwake";
               Starling.current.skipUnchangedFrames = true;
            },5000);
         }
         if(this.appActive)
         {
         }
         if(this.videoContainer)
         {
            this.videoContainer.startVideo();
         }
         this.appActive = true;
      }
      
      private function onFetchSettings(param1:Function = null) : void
      {
         log("onFetchSettings");
         clearTimeout(fetchSettingsTimeout);
         try
         {
            settingsModel.deviceSaveStart(param1);
         }
         catch(e:Error)
         {
            log("ERRRRRRR " + e);
         }
         var _loc2_:int = Math.max(60000,int(settingsModel.getSetting("timeout_settings")) * 1000);
         fetchSettingsTimeout = setTimeout(onFetchSettings,_loc2_);
      }
      
      public function isSoundActive() : Boolean
      {
         if(this.adIsPlaying || !this.appActive || !Starling.current.isStarted || int(settingsModel.getSetting("sound")) != 1 || this.volumeUtil != null && this.volumeUtil.isMuted())
         {
            return false;
         }
         return true;
      }
      
      public function startLoading(param1:Object = null) : void
      {
         if(_loading == null)
         {
            _loading = new LoadingView();
            this.addChild(_loading);
         }
         param1 = {"mode":"black"};
         _loading.setLoading(true,param1);
      }
      
      public function stopLoading() : void
      {
         if(_loading == null)
         {
            return;
         }
         _loading.setLoading(false);
      }
      
      public function setLoadingProgress(param1:String = "", param2:Number = -1) : void
      {
         if(_loading == null)
         {
            return;
         }
         this._loading.setProgress(param1,param2);
      }
      
      public function showLoadingError() : void
      {
         if(_loading == null)
         {
            return;
         }
         this._loading.showLoadingError();
      }
      
      public function gotoContactForm() : void
      {
         var _loc2_:Object = null;
         var _loc4_:String = settingsModel.getLangugeString();
         var _loc5_:String = "https://reality-games.com/contact.php";
         if(_loc4_ != "de")
         {
            _loc5_ = "https://reality-games.com/en/contact.php";
         }
         var _loc3_:Number = int(settingsModel.getSetting("node_sort"));
         var _loc1_:String = "identifier=TheSign&os=" + config.os + "&app_id=" + String(settingsModel.getSetting("app_id")) + "&db_version=" + String(settingsModel.getSetting("version")) + "&app_version=" + "1.4.2" + "&latest_sort=" + _loc3_;
         if(nodesModel != null)
         {
            _loc2_ = nodesModel.getLatestNodeBySort();
            if(_loc2_ != null)
            {
               _loc1_ += "&latest_node_id=" + _loc2_.id + "&latest_node_chapter_id=" + _loc2_.chapter_id + "&latest_node_sort=" + _loc2_.sort;
            }
         }
         _loc1_ = Base64.encode(_loc1_);
         settingsModel.saveEvent({"kind":"contact_clicked"});
         navigateToURL(new URLRequest(_loc5_ + "?data=" + _loc1_));
      }
      
      public function addOverlay(param1:DisplayObject) : void
      {
         _middleLayer.addChild(param1);
      }
      
      public function removeOverlay(param1:DisplayObject) : void
      {
         if(_middleLayer != null)
         {
            _middleLayer.removeChild(param1);
         }
      }
      
      public function playVideo(param1:String, param2:Function = null, param3:Boolean = false, param4:Boolean = false, param5:Boolean = false, param6:String = null) : void
      {
         var path:String = param1;
         var cbFinish:Function = param2;
         var fadeout:Boolean = param3;
         var isStream:Boolean = param4;
         var showControls:Boolean = param5;
         var filepath:String = param6;
         if(videoContainer != null)
         {
            videoContainer.stopVideo();
            this.removeOverlay(videoContainer);
            videoContainer.dispose();
            videoContainer = null;
         }
         if(!isStream)
         {
            if(path.indexOf("http://") >= 0 || path.indexOf("https://") >= 0)
            {
               isStream = true;
               showControls = true;
            }
         }
         videoContainer = new VideoContainer(function():void
         {
            if(videoContainer != null)
            {
               removeOverlay(videoContainer);
               videoContainer.dispose();
               videoContainer = null;
            }
            if(cbFinish != null)
            {
               cbFinish();
            }
         },fadeout);
         addOverlay(videoContainer);
         videoContainer.playVideo(path,isStream,showControls,filepath);
         if(ablauftestActive())
         {
         }
      }
      
      public function addPage(param1:String, param2:Object = null, param3:String = "left", param4:Object = null) : void
      {
         var activeTutorial:String;
         var latestPageName:String;
         var name:String = param1;
         var chatType:Object = param2;
         var hideCurrent:String = param3;
         var options:Object = param4;
         log("addPage " + name);
         if(hideCurrent != "" && hideCurrent != null && this.currentPage != null)
         {
            this.currentPage.hide(hideCurrent);
            if(currentPage == episodeinfo || currentPage == genderChoice)
            {
               bottomLayer.setChildIndex(DisplayObject(currentPage),0);
            }
         }
         activeTutorial = "";
         latestPageName = this.currentPageName;
         this.currentPageName = name;
         switch(name)
         {
            case "gameover":
               this.currentPage = this.gameover;
               this.currentPage.show();
               break;
            case "Episodeinfo":
               bottomLayer.setChildIndex(this.episodeinfo,Math.max(0,bottomLayer.numChildren - 1));
               this.episodeinfo.setEpisode(options.episode,options.node);
               this.currentPage = this.episodeinfo;
               this.currentPage.show();
               break;
            case "Episodewait":
               bottomLayer.setChildIndex(this.episodewait,Math.max(0,bottomLayer.numChildren - 1));
               this.episodewait.setEpisode(options != null && options.episode != null ? options.episode : 1);
               this.currentPage = this.episodewait;
               this.currentPage.show();
               break;
            case "GenderChoice":
               bottomLayer.setChildIndex(this.genderChoice,Math.max(0,bottomLayer.numChildren - 1));
               this.currentPage = this.genderChoice;
               this.currentPage.show();
               break;
            case "Reflinks":
               if(reflinks == null)
               {
                  reflinks = new Reflinks();
                  bottomLayer.addChildAt(reflinks,0);
               }
               else
               {
                  bottomLayer.setChildIndex(this.reflinks,0);
               }
               this.currentPage = this.reflinks;
               this.currentPage.show();
               break;
            case "ContainerPage":
               if(int(tutorialsModel.getStatusByKind("first_minigame")) == 1)
               {
                  activeTutorial = "first_minigame";
               }
               else if(int(tutorialsModel.getStatusByKind("first_chatcode")) == 1)
               {
                  activeTutorial = "first_chatcode";
               }
               else if(int(tutorialsModel.getStatusByKind("first_call")) == 1)
               {
                  activeTutorial = "first_call";
               }
               else if(int(tutorialsModel.getStatusByKind("first_chapterend")) == 1)
               {
                  activeTutorial = "first_chapterend";
               }
               bottomLayer.setChildIndex(this.containerPage,0);
               this.currentPage = this.containerPage;
               if(options != null && options.subpage != null)
               {
                  ContainerPage(this.currentPage).showSubPage(options.subpage);
               }
               else if(latestPageName == "Chat")
               {
                  ContainerPage(this.currentPage).showSubPage("chats");
               }
               this.currentPage.show();
               break;
            case "ContactAdd":
               if(int(tutorialsModel.getStatusByKind("first_minigame")) == 1)
               {
                  activeTutorial = "first_minigame";
               }
               bottomLayer.setChildIndex(this.contactAdd,0);
               this.currentPage = this.contactAdd;
               this.currentPage.show();
               break;
            case "ContactCall":
               bottomLayer.setChildIndex(this.contactCall,0);
               this.currentPage = this.contactCall;
               this.currentPage.show();
               break;
            case "Gallery":
               bottomLayer.setChildIndex(this._gallery,0);
               this.currentPage = this._gallery;
               this.currentPage.show();
               break;
            case "Settings":
               bottomLayer.setChildIndex(this.settings,0);
               this.currentPage = this.settings;
               this.currentPage.show();
               break;
            case "Minigame":
               bottomLayer.setChildIndex(this.minigame,0);
               this.currentPage = this.minigame;
               this.currentPage.show();
               break;
            case "chat_alternative":
               bottomLayer.setChildIndex(this.chatkind,0);
               this.currentPage = this.chatkind;
               this.currentPage.show();
               break;
            case "Chat":
               if(int(tutorialsModel.getStatusByKind("first_minigame")) == 1)
               {
                  activeTutorial = "first_minigame";
               }
               else if(int(tutorialsModel.getStatusByKind("chatdetails")) == 1)
               {
                  activeTutorial = "chatdetails";
               }
               else if(int(tutorialsModel.getStatusByKind("first_chatcode")) == 1)
               {
                  activeTutorial = "first_chatcode";
               }
               else if(int(tutorialsModel.getStatusByKind("first_call")) == 1)
               {
                  activeTutorial = "first_call";
               }
               if(int(tutorialsModel.getStatusByKind("first_chapterend")) == 1)
               {
                  activeTutorial = "first_chapterend";
               }
               prepareChat(chatType.id,function(param1:int = 0):void
               {
                  var _loc2_:Chat = Chat(chats[param1]);
                  bottomLayer.setChildIndex(_loc2_,0);
                  currentPage = _loc2_;
                  currentPage.show();
               });
         }
         if(activeTutorial != "")
         {
            this.showTutCircle(activeTutorial);
         }
         else
         {
            this.hideTutCircle();
         }
      }
      
      public function showTutCircle(param1:String) : void
      {
         var _loc2_:Number = NaN;
         var _loc3_:Number = NaN;
         if(this.tutCircle == null)
         {
            this.tutCircle = new TutCircle();
            this.addOverlay(this.tutCircle);
         }
         var _loc5_:Number = 1.5;
         var _loc4_:Number = 1.5;
         switch(param1)
         {
            case "block_unlock":
               _loc2_ = config.stageWidth * 0.5;
               _loc3_ = config.stageHeight - 120 * config.stageScaleY;
               break;
            case "first_minigame":
               switch(this.currentPageName)
               {
                  case "ContactAdd":
                  case "Chat":
                  case "ContactDetails":
                     _loc2_ = 105 * config.stageScaleX;
                     _loc3_ = 50 * config.stageScaleY + config.getSafeSpace();
                     break;
                  case "ContainerPage":
                     _loc2_ = ContainerPage(this.currentPage).subheader.btnApps.x + ContainerPage(this.currentPage).subheader.btnApps.width * 0.5;
                     _loc3_ = 140 * config.stageScaleY + config.getSafeSpace();
                     break;
                  default:
                     this.hideTutCircle();
               }
               break;
            case "first_chatcode":
               switch(this.currentPageName)
               {
                  case "Chat":
                  case "ContactDetails":
                  case "ContainerPage":
                     _loc2_ = 65 * config.stageScaleX;
                     _loc3_ = 50 * config.stageScaleY + config.getSafeSpace();
                     break;
                  default:
                     this.hideTutCircle();
               }
               break;
            case "first_call":
               switch(this.currentPageName)
               {
                  case "Chat":
                  case "ContactDetails":
                     _loc2_ = 65 * config.stageScaleX;
                     _loc3_ = 50 * config.stageScaleY + config.getSafeSpace();
                     break;
                  case "ContainerPage":
                     _loc2_ = 130 * config.stageScaleY;
                     _loc3_ = 50 * config.stageScaleY + config.getSafeSpace();
                     break;
                  default:
                     this.hideTutCircle();
               }
               break;
            case "chatdetails":
               var _loc6_:String = this.currentPageName;
               if("Chat" !== _loc6_)
               {
                  this.hideTutCircle();
               }
               else
               {
                  _loc2_ = config.stageWidth * 0.5;
                  _loc3_ = 50 * config.stageScaleY + config.getSafeSpace();
               }
               break;
            case "first_chapterend":
               switch(this.currentPageName)
               {
                  case "ContactDetails":
                  case "Chat":
                     _loc2_ = _loc2_ = 65 * config.stageScaleY;
                     _loc3_ = 50 * config.stageScaleY + config.getSafeSpace();
                     break;
                  default:
                     this.hideTutCircle();
               }
               break;
            case "like":
               _loc6_ = this.currentPageName;
               if("ContactDetails" !== _loc6_)
               {
                  this.hideTutCircle();
               }
               else
               {
                  _loc2_ = config.stageWidth - 120 * config.stageScaleY;
                  _loc3_ = 250 * config.stageScaleY + config.getSafeSpace();
               }
               break;
            default:
               this.hideTutCircle();
         }
         if(this.tutCircle.visible == true)
         {
            TweenLite.to(tutCircle,0.3,{
               "alpha":0,
               "onComplete":startTutCircle,
               "onCompleteParams":[_loc2_,_loc3_,_loc5_,_loc4_]
            });
         }
         else
         {
            this.startTutCircle(_loc2_,_loc3_,_loc5_,_loc4_);
         }
      }
      
      private function startTutCircle(param1:Number, param2:Number, param3:Number, param4:Number) : void
      {
         TweenMax.killTweensOf(tutCircle);
         this.tutCircle.visible = true;
         this.tutCircle.alpha = 0;
         this.tutCircle.x = param1;
         this.tutCircle.y = param2;
         TweenLite.to(tutCircle,0.8,{"alpha":1});
         TweenMax.fromTo(tutCircle,0.8,{
            "scaleX":0.2,
            "scaleY":0.2
         },{
            "scaleX":param3,
            "scaleY":param4,
            "repeat":-1,
            "yoyo":true
         });
      }
      
      public function hideTutCircle() : void
      {
         if(tutCircle == null || tutCircle.visible == false)
         {
            return;
         }
         TweenLite.to(tutCircle,0.3,{
            "alpha":0,
            "onComplete":function():void
            {
               TweenMax.killTweensOf(tutCircle);
               tutCircle.visible = false;
            }
         });
      }
      
      public function uploadOnlineStatus(param1:Object) : void
      {
         var _loc2_:Chat = null;
         for(var _loc3_:String in chats)
         {
            _loc2_ = Chat(chats[_loc3_]);
            if(_loc2_.chatType.id == param1.id)
            {
               _loc2_.setOnlineStatus();
               break;
            }
         }
      }
      
      public function updateChatlist(param1:Object) : void
      {
         var _loc2_:Chat = null;
         for(var _loc3_:String in chats)
         {
            _loc2_ = Chat(chats[_loc3_]);
            if(_loc2_.chatType.id == param1.id)
            {
               _loc2_.chatContainer.fixPositions();
               break;
            }
         }
      }
      
      public function transl(param1:String) : String
      {
         return langModel.getLang(param1);
      }
      
      public function log(param1:String, param2:Boolean = true) : void
      {
      }
      
      public function dispatchAblauftestUpdate(param1:Object) : void
      {
         this.dispatchEventWith("ablauftestUpdate",false,param1);
      }
      
      public function dispatchLogMessage(param1:String) : void
      {
         this.dispatchEventWith("logMessageReceived",false,{"message":param1});
      }
      
      public function get settingsModel() : SettingsModel
      {
         return _settingsModel;
      }
      
      public function set settingsModel(param1:SettingsModel) : void
      {
         _settingsModel = param1;
      }
      
      public function get langModel() : LanguageModel
      {
         return _langModel;
      }
      
      public function set langModel(param1:LanguageModel) : void
      {
         _langModel = param1;
      }
      
      public function get notificationsModel() : NotificationsModel
      {
         return _notificationsModel;
      }
      
      public function get nodesModel() : NodesModel
      {
         return _nodesModel;
      }
      
      public function get variablesModel() : VariablesModel
      {
         return _variablesModel;
      }
      
      public function get chatTypesModel() : ChatTypesModel
      {
         return _chatTypesModel;
      }
      
      public function get topLayer() : Sprite
      {
         return _topLayer;
      }
      
      public function get bottomLayer() : Sprite
      {
         return _bottomLayer;
      }
      
      public function get logsModel() : LogsModel
      {
         return _logsModel;
      }
      
      public function set logsModel(param1:LogsModel) : void
      {
         _logsModel = param1;
      }
      
      public function get gallery() : Gallery
      {
         return _gallery;
      }
      
      public function set gallery(param1:Gallery) : void
      {
         _gallery = param1;
      }
      
      public function get dateUtil() : DateUtil
      {
         return _dateUtil;
      }
      
      public function set dateUtil(param1:DateUtil) : void
      {
         _dateUtil = param1;
      }
      
      public function get chaptersModel() : ChaptersModel
      {
         return _chaptersModel;
      }
      
      public function set chaptersModel(param1:ChaptersModel) : void
      {
         _chaptersModel = param1;
      }
      
      public function get chatKindsModel() : ChatKindsModel
      {
         return _chatKindsModel;
      }
      
      public function set chatKindsModel(param1:ChatKindsModel) : void
      {
         _chatKindsModel = param1;
      }
      
      public function get mediaModel() : MediaModel
      {
         return _mediaModel;
      }
      
      public function set mediaModel(param1:MediaModel) : void
      {
         _mediaModel = param1;
      }
      
      public function get gamecategoriesModel() : GamecategoriesModel
      {
         return _gamecategoriesModel;
      }
      
      public function set gamecategoriesModel(param1:GamecategoriesModel) : void
      {
         _gamecategoriesModel = param1;
      }
      
      public function get gamelevelsModel() : GamelevelsModel
      {
         return _gamelevelsModel;
      }
      
      public function set gamelevelsModel(param1:GamelevelsModel) : void
      {
         _gamelevelsModel = param1;
      }
      
      public function get inAppModel() : InAppModel
      {
         return _inAppModel;
      }
      
      public function set inAppModel(param1:InAppModel) : void
      {
         _inAppModel = param1;
      }
      
      public function get iapsLifesModel() : IapsLifesModel
      {
         return _iapsLifesModel;
      }
      
      public function set iapsLifesModel(param1:IapsLifesModel) : void
      {
         _iapsLifesModel = param1;
      }
      
      public function get gameboostsModel() : GameboostsModel
      {
         return _gameboostsModel;
      }
      
      public function set gameboostsModel(param1:GameboostsModel) : void
      {
         _gameboostsModel = param1;
      }
      
      public function get tutorialsModel() : TutorialsModel
      {
         return _tutorialsModel;
      }
      
      public function set tutorialsModel(param1:TutorialsModel) : void
      {
         _tutorialsModel = param1;
      }
      
      public function get chapterGroupsModel() : ChapterGroupsModel
      {
         return _chapterGroupsModel;
      }
      
      public function set chapterGroupsModel(param1:ChapterGroupsModel) : void
      {
         _chapterGroupsModel = param1;
      }
      
      public function get backgroundloadsModel() : BackgroundloadsModel
      {
         return _backgroundloadsModel;
      }
      
      public function set backgroundloadsModel(param1:BackgroundloadsModel) : void
      {
         _backgroundloadsModel = param1;
      }
      
      public function get galleriesModel() : GalleriesModel
      {
         return _galleriesModel;
      }
      
      public function set galleriesModel(param1:GalleriesModel) : void
      {
         _galleriesModel = param1;
      }
      
      public function get notesModel() : NotesModel
      {
         return _notesModel;
      }
      
      public function set notesModel(param1:NotesModel) : void
      {
         _notesModel = param1;
      }
      
      public function get linksModel() : LinksModel
      {
         return _linksModel;
      }
      
      public function set linksModel(param1:LinksModel) : void
      {
         _linksModel = param1;
      }
      
      public function get adunitsModel() : AdunitsModel
      {
         return _adunitsModel;
      }
      
      public function set adunitsModel(param1:AdunitsModel) : void
      {
         _adunitsModel = param1;
      }
      
      public function get reflinksModel() : ReflinksModel
      {
         return _reflinksModel;
      }
      
      public function set reflinksModel(param1:ReflinksModel) : void
      {
         _reflinksModel = param1;
      }
      
      public function get savegamesModel() : SavegamesModel
      {
         return _savegamesModel;
      }
      
      public function set savegamesModel(param1:SavegamesModel) : void
      {
         _savegamesModel = param1;
      }
      
      public function get episodesettingsModel() : EpisodesettingsModel
      {
         return _episodesettingsModel;
      }
      
      public function set episodesettingsModel(param1:EpisodesettingsModel) : void
      {
         _episodesettingsModel = param1;
      }
      
      public function get toast() : Toast
      {
         if(this._toast == null)
         {
            this._toast = new Toast();
            this.topLayer.addChild(this._toast);
         }
         return _toast;
      }
      
      public function get episodeinfo() : Episodeinfo
      {
         if(this._episodeinfo == null)
         {
            this._episodeinfo = new Episodeinfo();
            _bottomLayer.addChild(this._episodeinfo);
         }
         return _episodeinfo;
      }
      
      public function get episodewait() : EpisodeWaitEN
      {
         if(this._episodewait == null)
         {
            this._episodewait = new EpisodeWaitEN();
            _bottomLayer.addChild(this._episodewait);
         }
         return _episodewait;
      }
      
      public function get genderChoice() : GenderChoice
      {
         if(this._genderChoice != null && _bottomLayer.contains(_genderChoice))
         {
            _bottomLayer.removeChild(this._genderChoice);
            this._genderChoice = null;
         }
         this._genderChoice = new GenderChoice();
         _bottomLayer.addChild(this._genderChoice);
         return _genderChoice;
      }
      
      public function get gameover() : GameOver
      {
         if(this._gameover == null)
         {
            this._gameover = new GameOver();
            _bottomLayer.addChild(this._gameover);
         }
         return _gameover;
      }
   }
}

