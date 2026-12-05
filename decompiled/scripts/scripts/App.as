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
   import utils.MyAssetManager;
   import utils.MyAudioPlayer;
   import utils.NetworkUtil;
   import utils.UpdateUtil;
   import utils.VolumeUtil;
   import utils.ZipUtil;
   import utils.ads.AdvertsAds;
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
      
      protected static const INPUTFONT:Class = §Roboto-Regular_ttf$537dfdfe93e7d518a89a346294bdc148-328244460§;
      
      protected static const lightitalic:Class = §ROBOTO-LIGHTITALIC_TTF$7a38ece25dd09f8eafcfeeadc5cfaa5f1721810812§;
      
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
      
      private var _dateUtil:DateUtil;
      
      public var advertsAds:AdvertsAds;
      
      public var fbUtil:FbUtil;
      
      public var zipUtil:ZipUtil;
      
      public var logOverlay:LogOverlay;
      
      public var variablesOverlay:VariablesOverlay;
      
      public var testOverlay:TestOverlay;
      
      public var backgroundLoader:Backgroundloader;
      
      public var networkUtil:NetworkUtil;
      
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
      
      public function uncaughtErrorHandler(event:UncaughtErrorEvent) : void
      {
         var errorText:String = null;
         var stack:String = null;
         if(event.error is Error)
         {
            errorText = (event.error as Error).message;
            stack = (event.error as Error).getStackTrace();
            if(stack != null)
            {
               errorText += stack;
            }
         }
         else if(event.error is ErrorEvent)
         {
            errorText = (event.error as ErrorEvent).text;
         }
         else
         {
            errorText = event.text;
         }
         event.preventDefault();
         log("Error: " + errorText + " " + event.error);
      }
      
      private function onAddedToStage(event:starling.events.Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         instance = this;
         FeathersControl.defaultTextRendererFactory = function():ITextRenderer
         {
            var textRenderer:TextFieldTextRenderer = new TextFieldTextRenderer();
            textRenderer.isHTML = true;
            return textRenderer;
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
      
      public function reload(data:Object = null) : void
      {
         var childDisplay:Sprite = null;
         var i:int = 0;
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
         for(i = 0; i < _bottomLayer.numChildren; )
         {
            childDisplay = Sprite(_bottomLayer.getChildAt(i));
            _bottomLayer.removeChild(childDisplay);
            childDisplay.dispose();
            i++;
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
         this._settingsModel = null;
         this._langModel = null;
         this._nodesModel = null;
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
      
      public function initSettingsModel(evt:starling.events.Event = null) : void
      {
         if(settingsModel.getSetting("app_id") == "null" || String(settingsModel.getSetting("app_id")).length <= 1)
         {
            firstStart = true;
         }
         _initCounter++;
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
      
      public function initModel(evt:starling.events.Event = null) : void
      {
         _initCounter++;
         if(_initCounter >= 24)
         {
            afterModelInit();
         }
      }
      
      public function afterModelInit() : void
      {
         log("afterModelInit");
         _langModel.removeEventListener("modelWasInitiated",initModel);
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
      
      private function transitionOut(cb_complete:Function = null) : void
      {
         log("transitionOut");
         this.transitionOutTween = null;
         this.transition_cb = cb_complete;
         this.transitionOutTween = TweenLite.to(this,2,{
            "delay":1.5,
            "alpha":0,
            "onComplete":this.transition_cb
         });
      }
      
      private function transitionIn(cb_complete:Function = null) : void
      {
         log("transitionIn");
         this.transition_cb = cb_complete;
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
      
      private function firstSettingsLoadFinished(data:Object) : void
      {
         log("firstSettingsLoadFinished");
         if(!this.isReloading && this.inAppModel.isReady == false)
         {
            this.inAppModel.setup();
         }
         if(data == null)
         {
            this.startPreloader();
            return;
         }
         if(data["appupdate"] == null)
         {
            log("no appupdate");
            this.startPreloader();
            return;
         }
         log("firstSettingsLoadFinished " + JSON.stringify(data["appupdate"]));
         this.appupdate.startUpdate(data["appupdate"],appupdateFinished);
      }
      
      private function appupdateFinished(success:Boolean = false) : void
      {
         log("appupdateFinished");
         if(success)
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
         var img:Image = null;
         log("initPreloader");
         if(!isReloading)
         {
            img = new Image(assets.getTexture("trans"));
            img.height = config.stageHeight;
            img.width = config.stageWidth;
            img.visible = false;
            img.color = 0;
            addChild(img);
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
      
      public function reloadFiles(cb:Function) : void
      {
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
            return onProgress = function(ratio:Number):void
            {
            };
         })());
      }
      
      private function prepareAudioPlayer() : void
      {
         var i:int = 0;
         this.audioPlayers = [];
         for(i = 0; i <= 6; )
         {
            this.audioPlayers.push(new MyAudioPlayer());
            i++;
         }
      }
      
      private function getAudioPlayer() : MyAudioPlayer
      {
         var i:int = 0;
         var player:MyAudioPlayer = null;
         for(i = 0; i < this.audioPlayers.length; )
         {
            player = this.audioPlayers[i];
            if(player.state == "idle")
            {
               break;
            }
            i++;
         }
         return player;
      }
      
      public function dispatchAvatarClicked(chatType:Object, chatTypeChapter:Object) : void
      {
         this.dispatchEventWith("avatarClicked",false,{
            "chatType":chatType,
            "chatTypeChapter":chatTypeChapter
         });
      }
      
      private function prepareApp() : void
      {
         stopLoading();
         NativeApplication.nativeApplication.systemIdleMode = "keepAwake";
         FeathersControl.defaultTextRendererFactory = function():ITextRenderer
         {
            var renderer:BitmapFontTextRenderer = new BitmapFontTextRenderer();
            var style:DistanceFieldStyle = new DistanceFieldStyle(0.45,0.5);
            style.multiChannel = true;
            renderer.style = style;
            return renderer;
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
      
      public function restartBgload(day:int) : void
      {
         log("restartBgload");
         var current_day:int = int(settingsModel.getSetting("current_day"));
         if(day == current_day)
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
      
      public function dispatchFixPosition(data:Object = null) : void
      {
         this.dispatchEventWith(" fixChatPosition",false,data);
      }
      
      private function bgloadWrapperFinished(success:Boolean) : void
      {
         if(!success)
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
            "onCompleteParams":[success]
         });
      }
      
      private function bgloadWrapperHidden(success:Boolean) : void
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
         else if(success)
         {
            this.reload();
         }
      }
      
      public function showPopupSavegame() : void
      {
         var popupSavegame:PopupSavegame = new PopupSavegame();
         showPopupSprite(popupSavegame,"info",null,{"btn_ok":langModel.getLang("schließen")});
      }
      
      public function startGenerateSavegame() : void
      {
         hidePopup();
         savegamesModel.saveGame(generateSavegameFinished);
      }
      
      private function generateSavegameFinished(data:Object) : void
      {
         log("generateSavegameFinished " + JSON.stringify(data));
         if(data != null && data["savegame_token"] != null)
         {
            showPopup(langModel.getLang("savegame_generate_success").replace("%s",data["savegame_token"]));
         }
      }
      
      public function revertSavegameCode() : void
      {
         hidePopup();
         showPopup("Aktiven Code entfernen?\n\nDer gespeicherte Spielstand, inkl. Bics und Premium ist danach nicht mehr übertragbar.\nDu kannst diesen Code zur Wiederherstellung auch auf deinem alten Gerät eingeben.\n\nCode trotzdem entfernen?","choice",resetDecision);
      }
      
      private function resetDecision(success:Boolean) : void
      {
         if(success)
         {
            savegamesModel.removeActiveCode(resetDecisionFinish);
         }
      }
      
      private function resetDecisionFinish(data:Object = null) : void
      {
      }
      
      public function enterSavegameCode() : void
      {
         hidePopup();
         setTimeout(function():void
         {
            var popupSavegame:PopupSavegameEnter = new PopupSavegameEnter();
            showPopupSprite(popupSavegame,"info",null,{"btn_ok":langModel.getLang("Abbrechen")});
         },500);
      }
      
      public function enterSavegameCodeStart(code:String) : void
      {
         savegamesModel.applySavegame(code,enterSavegameCodeFinish);
      }
      
      public function enterSavegameCodeFinish(data:Object) : void
      {
      }
      
      public function pushContactDetails(chatType:Object) : void
      {
         var activeTutorial:String = "";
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
         else if(int(tutorialsModel.getStatusByKind("chatdetails")) == 1)
         {
            activeTutorial = "chatdetails";
         }
         if(int(tutorialsModel.getStatusByKind("first_chapterend")) == 1)
         {
            activeTutorial = "first_chapterend";
         }
         if(activeTutorial != "")
         {
            this.showTutCircle(activeTutorial);
         }
         else
         {
            this.hideTutCircle();
         }
         var contactDetails:ContactDetails = new ContactDetails(chatType);
         contactDetailStack.push(contactDetails);
         _bottomLayer.addChild(contactDetails);
         contactDetails.show("left");
      }
      
      public function popContactDetails() : void
      {
         var contactDetails:ContactDetails = null;
         if(contactDetailStack != null && contactDetailStack.length > 0)
         {
            contactDetails = ContactDetails(contactDetailStack.pop());
            if(contactDetails != null && bottomLayer.contains(contactDetails))
            {
               contactDetails.hide("right");
            }
         }
      }
      
      private function startApp(loadFirstPage:Boolean = true) : void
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
         if(loadFirstPage)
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
      
      public function playFiltereffect(node:Object, cb:Function) : void
      {
         var blur:RadialBlurFilter;
         var sine:SineWaveFilter;
         var pixelate:PixelateFilter;
         var line:LineGlitchFilter;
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
         var currentNodes:Array = nodesModel.getCurrentNodes(null);
         log("checkChapterGroupState currentNodes " + currentNodes.length);
         if(currentNodes == null || currentNodes.length <= 0)
         {
            return;
         }
         var chapter:Object = chaptersModel.getChapterBySort(currentNodes[0].chapter_id);
         var nodesToOpen:Array = nodesModel.getNextNodesToOpen(chapter);
         log("checkChapterGroupState chapter " + JSON.stringify(chapter));
         log("checkChapterGroupState nodesToOpen " + nodesToOpen.length);
         if(nodesToOpen == null || nodesToOpen.length <= 0)
         {
            return;
         }
         nodesModel.continueChapterGroupOpen(nodesToOpen);
      }
      
      public function refreshNodeEntry(changedNode:Object, node:Object, cb:Function) : void
      {
         var chat:Chat = null;
         for(var chatIndex:String in chats)
         {
            chat = Chat(chats[chatIndex]);
            if(chat.chatType.id == changedNode.chat_type_id)
            {
               chat.chatContainer.refreshNodeEntry(changedNode);
               break;
            }
         }
         if(Boolean(cb))
         {
            TweenLite.to(this,0,{
               "delay":0.1,
               "onComplete":cb,
               "onCompleteParams":[node]
            });
         }
      }
      
      public function replaceNode(removedNode:Object, newRemovedEntry:ChatMessageRemoved, node:Object, cb:Function) : void
      {
         var chat:Chat = null;
         log("app replaceNode " + removedNode.chat_type_id);
         for(var chatIndex:String in chats)
         {
            chat = Chat(chats[chatIndex]);
            if(chat.chatType.id == removedNode.chat_type_id)
            {
               chat.chatContainer.replaceNode(removedNode,newRemovedEntry,node,cb);
               break;
            }
         }
      }
      
      public function checkStuckState() : Boolean
      {
         var currentNodes:Array = nodesModel.getCurrentNodes(null);
         var latestNode:Object = nodesModel.getLatestNode();
         if(currentNodes != null && currentNodes.length > 0)
         {
            if(latestNode != null && latestNode.chapter_id >= 5835)
            {
               resolveMoerderChoiceGameover();
            }
            return false;
         }
         if(latestNode == null)
         {
            return false;
         }
         if(latestNode != null && latestNode.chapter_id >= 5835)
         {
            resolveMoerderChoiceGameover();
         }
         if(latestNode.type == "chapterend")
         {
            log("gotoChapter checkStuckState [" + latestNode.id + "|" + latestNode.status + "]");
            nodesModel.gotoChapter(latestNode,[]);
         }
         else
         {
            log("getNextNodes checkStuckState [" + latestNode.id + "|" + latestNode.status + "]");
            nodesModel.getNextNodes(latestNode,null);
         }
         return true;
      }
      
      public function forceTriggerNextMessage() : void
      {
         var chat:Chat = null;
         var currentNodes:Array = nodesModel.getCurrentNodes(null);
         if(currentNodes != null && currentNodes.length > 0)
         {
            for(var chatIndex:String in chats)
            {
               chat = Chat(chats[chatIndex]);
               if(chat.chatType.id == currentNodes[0].chat_type_id)
               {
                  chat.loadCurrentMessage(currentNodes[0],false);
                  break;
               }
            }
         }
      }
      
      public function forceNextMessage(node:Object) : void
      {
         var chat:Chat = null;
         for(var chatIndex:String in chats)
         {
            chat = Chat(chats[chatIndex]);
            if(chat.chatType.id == node.chat_type_id)
            {
               chat.getNextNode(node);
               break;
            }
         }
      }
      
      public function prepareChat(chatTypeId:int, cb:Function = null) : void
      {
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
            var chatType:Object = chatTypesModel.getTypeById(chatTypeId);
            if(chatType == null || chatType.chatlist_show != 1)
            {
               if(cb != null)
               {
                  cb(0);
                  return;
               }
            }
            var chatPage:Chat = new Chat(chatType);
            chatPage.visible = false;
            _bottomLayer.addChild(chatPage);
            chats[chatType.id] = chatPage;
            if(cb != null)
            {
               cb(chatType.id);
            }
         },20);
      }
      
      public function askPushPermissions() : void
      {
         var auth:String = String(settingsModel.getSetting("push_auth"));
         var id:String = String(settingsModel.getSetting("push_id"));
         if(auth == "authorized" && id != null && id != "")
         {
            log("askPushPermissions already authorized");
            return;
         }
         this.showPopup(langModel.getLang("ask_push_permission_popup"),"choice",askPushPermissionsFinish);
      }
      
      private function askPushPermissionsFinish(result:Boolean) : void
      {
         this.savePushPermission(result);
      }
      
      public function savePushPermission(result:Boolean) : void
      {
         if(result)
         {
            this.settingsModel.setSetting("push_auth","authorized");
         }
         else
         {
            this.settingsModel.setSetting("push_auth","denied");
         }
      }
      
      public function adsActive() : Boolean
      {
         var ads_active:int = int(settingsModel.getSetting("ads_ironsource_active"));
         if(ads_active == 1 && advertsAds != null)
         {
            return true;
         }
         return false;
      }
      
      public function playAd(type:String, checkCd:Boolean = false) : Boolean
      {
         var ads_active:int = int(settingsModel.getSetting("ads_ironsource_active"));
         if(ads_active != 1)
         {
            showPopup(langModel.getLang("ads_novideo"));
            return false;
         }
         if(advertsAds == null || !advertsAds.isAdReady(type))
         {
            showPopup(langModel.getLang("ads_loading"));
            return false;
         }
         if(checkCd && getAdCountdown() > 0)
         {
            showPopup(langModel.getLang("ads_nextvideo_unavailable"));
            return false;
         }
         settingsModel.saveEvent({
            "kind":"play_add",
            "network":"ironsource"
         });
         advertsAds.playRewardedVideo(type,playAdFinished);
         this.adIsPlaying = true;
         return true;
      }
      
      public function prepareAds() : void
      {
      }
      
      public function isAdReady(type:String) : Boolean
      {
         var ads_active:int = int(settingsModel.getSetting("ads_ironsource_active"));
         if(ads_active == 1 && advertsAds != null && advertsAds.isAdReady(type))
         {
            return true;
         }
         return false;
      }
      
      public function adIsReady(type:String) : void
      {
         this.dispatchEventWith("adIsReady",false,{"type":type});
      }
      
      private function playAdFinished(result:String, network:String = "", type:String = "") : void
      {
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
         var isActive:Number = Number(settingsModel.getSetting("bannerads_active"));
         if(isActive == 1 && advertsAds != null)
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
      
      public function checkBannerads(node_id:Number = 0) : void
      {
         var isActive:Number = Number(settingsModel.getSetting("bannerads_active"));
         var nodeFirst:Number = Number(settingsModel.getSetting("bannerads_node_first"));
         var nodeInterval:Number = Number(settingsModel.getSetting("bannerads_node_interval"));
         var nodeCount:Number = Number(settingsModel.getSetting("bannerads_node_count"));
         var startReached:Number = Number(settingsModel.getSetting("bannerads_start_reached"));
         var startReachedNow:Boolean = false;
         if(isActive != 1)
         {
            return;
         }
         if(startReached == 0 && node_id != nodeFirst)
         {
            return;
         }
         if(node_id == nodeFirst)
         {
            log("checkBannerads. Start reached!");
            startReached = 1;
            startReachedNow = true;
            settingsModel.setSetting("bannerads_start_reached",1);
         }
         if(startReached == 0)
         {
            return;
         }
         nodeCount += 1;
         settingsModel.setSetting("bannerads_node_count",nodeCount);
         if(!startReachedNow && nodeCount < nodeInterval)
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
         var latest_ad:Number = Number(settingsModel.getSetting("latest_ad"));
         var current_date:Date = new Date();
         var current_time:Number = current_date.time;
         return latest_ad - current_time;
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
                  advertsAds = new AdvertsAds();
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
      
      public function getStoreLink(force:String) : String
      {
         var language:String = settingsModel.getLangugeString();
         if(force != "android" && this.config.os == "ios" || force == "ios")
         {
            if(language == "de")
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
         var language:String = settingsModel.getLangugeString();
         if(language == "de")
         {
            return "https://www.reality-games.com/datenschutz.php";
         }
         return "https://www.reality-games.com/en/datenschutz.php";
      }
      
      public function gotoStore(force:String = null) : void
      {
         navigateToURL(new URLRequest(this.getStoreLink(force)));
      }
      
      public function playParticleAnimation(name:String, x:Number = 0, y:Number = 0, scale:Number = 1, duration:Number = -1) : void
      {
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
      
      public function getPendingPurchase(kind:String) : Object
      {
         var i:int = 0;
         if(this.pending_purchases != null && this.pending_purchases.length > 0)
         {
            for(i = 0; i < this.pending_purchases.length; )
            {
               if(this.pending_purchases[i].kind == kind)
               {
                  return this.pending_purchases[i];
               }
               i++;
            }
         }
         return null;
      }
      
      public function addPendingPurchase(kind:String, amount:Number, price:Number, cb:Function = null) : void
      {
         this.pending_purchases.push({
            "kind":kind,
            "amount":amount,
            "price":price,
            "cb":cb
         });
      }
      
      public function resolvePendingPurchases(success:Boolean = true) : void
      {
         var purchase_cb:Function = null;
         var i:int = 0;
         var activeCategory:Object = null;
         if(this.pending_purchases != null && this.pending_purchases.length > 0)
         {
            for(i = 0; i < this.pending_purchases.length; )
            {
               if(this.pending_purchases[i].cb != null)
               {
                  purchase_cb = this.pending_purchases[i].cb;
               }
               switch(this.pending_purchases[i].kind)
               {
                  case "currency":
                     break;
                  case "hearts":
                     if(success)
                     {
                        if(this.changeCurrency(this.pending_purchases[i].price * -1,true))
                        {
                           if(purchase_cb != null)
                           {
                              purchase_cb(true);
                           }
                           this.changeLifes(this.pending_purchases[i].amount);
                           settingsModel.saveEvent({
                              "kind":"hearts_bought",
                              "heart_amount":int(this.pending_purchases[i].amount),
                              "price":int(this.pending_purchases[i].price)
                           });
                        }
                        else if(purchase_cb != null)
                        {
                           purchase_cb(false);
                        }
                     }
                     else if(purchase_cb != null)
                     {
                        purchase_cb(false);
                     }
                     break;
                  case "key":
                  case "block":
                  case "bomb":
                     if(success)
                     {
                        if(this.changeCurrency(this.pending_purchases[i].price * -1,true))
                        {
                           if(purchase_cb != null)
                           {
                              purchase_cb(true);
                           }
                           settingsModel.saveEvent({
                              "kind":"boost_bought",
                              "boost_kind":this.pending_purchases[i].kind,
                              "boost_amount":this.pending_purchases[i].amount,
                              "price":this.pending_purchases[i].price
                           });
                           this.changeBoostAmount(this.pending_purchases[i].kind,this.pending_purchases[i].amount);
                        }
                        else if(purchase_cb != null)
                        {
                           purchase_cb(false);
                        }
                     }
                     else if(purchase_cb != null)
                     {
                        purchase_cb(false);
                     }
                     break;
                  case "moerder_choice":
                     this.showMoerderPopup();
                     break;
                  case "gamecategory_skip":
                     if(success)
                     {
                        activeCategory = gamecategoriesModel.getActiveCategory();
                        if(activeCategory != null && this.changeCurrency(this.pending_purchases[i].price * -1,true))
                        {
                           gamecategoriesModel.resolveActiveCategory(true);
                           if(purchase_cb != null)
                           {
                              purchase_cb(true);
                           }
                        }
                        else if(purchase_cb != null)
                        {
                           purchase_cb(false);
                        }
                     }
                     else if(purchase_cb != null)
                     {
                        purchase_cb(false);
                     }
                     break;
                  default:
                     if(purchase_cb != null)
                     {
                        purchase_cb(success);
                     }
               }
               i++;
            }
            this.pending_purchases = [];
         }
      }
      
      public function showPaymentOverlay(kind:String = "default", onlypremium:Boolean = false) : void
      {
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
      
      private function showPaymentOverlayFinish(kind:String = "default", onlypremium:Boolean = false) : void
      {
         switch(kind)
         {
            case "flatrateinfo":
               showFlatrateOverlay();
               break;
            case "premiuminfo":
               showPremiumOverlay();
               break;
            default:
               showPayments(onlypremium);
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
      
      private function showPayments(onlypremium:Boolean = false) : void
      {
         if(this.paymentOverlay && this._middleLayer.contains(this.paymentOverlay))
         {
            this.removeOverlay(this.paymentOverlay);
            this.paymentOverlay = null;
         }
         inAppModel.fetchPaymentInfo(function(success:Boolean):void
         {
            if(success)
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
      
      public function showChatkind(chatkind_id:int) : void
      {
         log("showChatkind " + chatkind_id);
         if(this.chatkind != null && this.bottomLayer.contains(this.chatkind))
         {
            if(this.chatkind.chatKind.id == chatkind_id)
            {
               return;
            }
            this.bottomLayer.removeChild(this.chatkind);
         }
         settingsModel.setSetting("current_chatkind",chatkind_id);
         var chatkind:Object = chatKindsModel.getKindById(chatkind_id);
         var fadeText:FadeText = new FadeText({"nodePayload":{"text_id":chatkind.text_id}},false);
         addOverlay(fadeText);
         fadeText.addEventListener("fadetextHasBeenHidden",fadeTextFinished);
         setTimeout(showChatkindFinished,1000);
      }
      
      private function showChatkindFinished() : void
      {
         var activeChatType:Object = chatTypesModel.getActiveChatType();
         if(this.currentPage != null)
         {
            this.currentPage.hide();
         }
         this.chatkind = new Chat(activeChatType);
         bottomLayer.addChild(this.chatkind);
         if(this.currentPage != null)
         {
            this.currentPage.hide();
         }
         this.currentPage = this.chatkind;
         this.currentPage.show();
      }
      
      public function shake(duration:Number = 0.04, repeat:Number = 25, intensity:Number = 3) : void
      {
         TweenMax.fromTo(this,duration,{"x":intensity * -1},{
            "x":intensity,
            "yoyo":true,
            "repeat":repeat
         });
         TweenMax.fromTo(this,duration,{"y":intensity},{
            "y":intensity * -1,
            "yoyo":true,
            "repeat":repeat,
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
      
      private function fadeTextFinished(evt:starling.events.Event = null) : void
      {
         var fadeText:FadeText = FadeText(evt.currentTarget);
         fadeText.removeEventListener("fadetextHasBeenHidden",showChatkindFinished);
         removeOverlay(fadeText);
         fadeText = null;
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
      
      public function fbShareFinished(success:Boolean = false) : void
      {
         this.dispatchEventWith("fbShareFinished",false,{"success":success});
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
      
      private function onLifeShareFinished(evt:starling.events.Event) : void
      {
         var share_heart_amount:Number = NaN;
         this.removeEventListener("fbShareFinished",onLifeShareFinished);
         var success:Boolean = evt.data && evt.data.success && evt.data.success === true ? true : false;
         if(success)
         {
            if(Number(this.settingsModel.getSetting("share_heart_finished")) === 0)
            {
               share_heart_amount = Number(this.settingsModel.getSetting("share_heart_reward"));
               settingsModel.saveEvent({
                  "kind":"share",
                  "type":"facebook",
                  "amount":share_heart_amount
               });
               this.settingsModel.setSetting("share_heart_finished",1);
               this.changeLifes(share_heart_amount);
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
            var share_heart_amount:Number = NaN;
            if(Number(settingsModel.getSetting("share_heart_whatsapp_finished")) === 0)
            {
               share_heart_amount = Number(settingsModel.getSetting("share_heart_whatsapp_reward"));
               settingsModel.saveEvent({
                  "kind":"share",
                  "type":"whatsapp",
                  "amount":share_heart_amount
               });
               settingsModel.setSetting("share_heart_whatsapp_finished",1);
               changeLifes(share_heart_amount);
            }
         },2500);
      }
      
      public function changeCurrency(amount:Number, silent:Boolean = false) : Boolean
      {
         var amountMissing:Number;
         var popupBics:PopupBics;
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
                  this.showPopupSprite(popupBics,"choice",function(success:Boolean):void
                  {
                     if(success)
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
      
      public function dispatchLifesChange(kind:String = "sub") : void
      {
         this.dispatchEventWith("lifeHasChanged",false,{"kind":kind});
      }
      
      public function dispatchWritingFinished(node_id:int, chat_type_id:int) : void
      {
         log("dispatchWritingFinished " + node_id);
         this.dispatchEventWith("writingIsFinished",false,{
            "node_id":node_id,
            "chat_type_id":chat_type_id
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
      
      public function showFlimmerPicture(node:Object, cb:Function = null) : void
      {
         var filename:String;
         var filenameOrig:String;
         var language:String;
         var fileStorage:File;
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
      
      public function loadPicture(filename:String, cb:Function = null, cbOptions:Object = null) : void
      {
         var texturePath:String;
         var filePngLocal:File;
         var fileJpgLocal:File;
         var filePng:File;
         var fileJpg:File;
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
         var language:String = settingsModel.getLangugeString();
         var filename:String = flimmerpictureNode.nodePayload["filename"];
         if(language != "de" && assets.checkStandaloneTextureName(filename + "_" + language))
         {
            filename = filename + "_" + language;
         }
         flimmerPicture = new Sprite();
         var flimmerPictureImage:Image = assets.getTextureAsImage(filename);
         if(flimmerPictureImage == null)
         {
            log("flimmerPicture not found! #2");
         }
         flimmerPictureImage.x = 0;
         flimmerPictureImage.y = (config.stageHeight - 739 * config.stageScaleY) / 2;
         flimmerPictureImage.width = config.stageWidth;
         flimmerPictureImage.height = config.stageWidth + 311 * config.stageScaleX;
         flimmerPicture.addChild(flimmerPictureImage);
         flimmerPictureImage.alignPivot("center","center");
         flimmerPictureImage.x = config.stageWidth * 0.5;
         flimmerPictureImage.y = config.stageHeight * 0.5;
         addOverlay(flimmerPicture);
         flimmerPicture.alpha = 0;
         var abauftest:Boolean = ablauftestActive();
         var repeat:Number = abauftest ? 0 : 3;
         var repeatDelay:Number = abauftest ? 0 : 0.1;
         var tl:TimelineMax = new TimelineMax({
            "repeat":repeat,
            "repeatDelay":repeatDelay,
            "onComplete":flimmerPictureFinish
         });
         tl.to(flimmerPicture,0.05,{
            "alpha":1,
            "ease":Sine.easeInOut
         });
         tl.to(flimmerPicture,0.05,{
            "alpha":0,
            "ease":Sine.easeInOut
         });
         tl.to(flimmerPicture,0.05,{
            "alpha":0.3,
            "ease":Sine.easeInOut
         });
         tl.to(flimmerPicture,0.1,{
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
      
      public function explode(startX:Number = 0, startY:Number = 0) : void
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
         skull.x = startX;
         skull.y = startY;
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
      
      public function changeBoostAmount(type:String, amount:int) : Boolean
      {
         var boost:Object = gameboostsModel.getBoostByType(type);
         if(boost == null)
         {
            return false;
         }
         if(amount < 0 && boost.amount < Math.abs(amount))
         {
            return false;
         }
         boost.amount = Math.max(0,boost.amount + amount);
         gameboostsModel.saveBoost(boost,{"amount":boost.amount});
         gameboostsModel.dispatchBoostChange();
         return true;
      }
      
      public function changeLifes(amount:Number) : Boolean
      {
         var lifes:int = int(settingsModel.getSetting("lifes"));
         var flatrate:int = int(settingsModel.getSetting("heart_flatrate"));
         if(flatrate != 1 && amount < 0 && lifes < Math.abs(amount))
         {
            showLifesOverlay();
            return false;
         }
         if(flatrate != 1)
         {
            settingsModel.setSetting("lifes",lifes + amount);
         }
         dispatchLifesChange(amount > 0 ? "add" : "sub");
         return true;
      }
      
      public function lifeUsed() : void
      {
         var max_lifes:int = int(settingsModel.getSetting("lifes_max"));
         var current_lifes:int = int(settingsModel.getSetting("lifes"));
         if(current_lifes > 0)
         {
            settingsModel.setSetting("lifes",current_lifes - 1);
            settingsModel.saveLifeUsed(lifeUsedFinish,max_lifes,current_lifes);
         }
      }
      
      private function lifeUsedFinish(data:Object) : void
      {
         var lifes_current:int = int(settingsModel.getSetting("lifes"));
         var lifes_max:int = int(settingsModel.getSetting("lifes_max"));
         if(data != null && data["life_cd"] != null)
         {
            if(data["new_life"] != null && data["new_life"] > 0)
            {
               lifes_current = Math.min(lifes_current + data["new_life"],lifes_max);
               settingsModel.setSetting("lifes",lifes_current);
            }
         }
         this.dispatchLifesChange("sub");
      }
      
      public function startAudioplayer(node:Object) : void
      {
         if(this.audioPlayer == null)
         {
            this.audioPlayer = new ChatAudioPlayer();
            addOverlay(audioPlayer);
         }
         audioPlayer.setNode(node);
         audioPlayer.show();
      }
      
      public function startPhoneCall(node:Object) : void
      {
         if(this.phoneCall == null)
         {
            this.phoneCall = new PhoneCall();
            addOverlay(phoneCall);
         }
         phoneCall.setNode(node);
         phoneCall.show();
      }
      
      public function startPhoneCallWithData(filename:String = "", avatarFile:String = "", callerName:String = "", calltype:String = "eingehend") : void
      {
         if(this.phoneCall == null)
         {
            this.phoneCall = new PhoneCall();
            addOverlay(phoneCall);
         }
         phoneCall.setInfos(filename,avatarFile,callerName,calltype);
         phoneCall.show();
      }
      
      public function showPopup(text:String = "", mode:String = "info", cb:Function = null, settings:Object = null, colorMode:String = "default") : void
      {
         if(this._popup == null)
         {
            this._popup = new Popup();
            this.topLayer.addChild(this._popup);
         }
         if(this._popup != null)
         {
            this._popup.setColorMode(colorMode);
            this._popup.show(text,mode,cb,settings);
         }
      }
      
      public function showPopupSprite(sprite:Sprite, mode:String = "info", cb:Function = null, settings:Object = null, colorMode:String = "default") : void
      {
         if(this._popup == null)
         {
            this._popup = new Popup();
            this.topLayer.addChild(this._popup);
         }
         if(this._popup != null)
         {
            this._popup.setColorMode(colorMode);
            this._popup.showSprite(sprite,mode,cb,settings);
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
      
      public function showFullscreenPicture(pictureData:Object, contentWidth:Number, contentHeight:Number) : void
      {
         log("showFullscreenPicture " + JSON.stringify(pictureData));
         var picture:PictureShow = new PictureShow(pictureData,contentWidth,contentHeight);
         _middleLayer.addChild(picture);
         if(ablauftestActive())
         {
            setTimeout(picture.hide,10);
         }
      }
      
      private function onChatTypeActivate(evt:starling.events.Event) : void
      {
         log("app.onChatTypeActivate");
         var chatType:Object = evt.data;
         if(chatType == null || chatType.active == 0 || chatType.chatlist_show == 0)
         {
            return;
         }
         var ablauftestActive:Boolean = false && testOverlay != null && testOverlay.status == "running";
         var nextNode:Object = nodesModel.getCurrentNodes(chatType);
         if(ablauftestActive)
         {
            if(nextNode != null && nextNode.length > 0)
            {
               log("app.onChatTypeActivate dispatchAblauftestUpdate new_chapter");
               this.dispatchAblauftestUpdate({
                  "kind":"new_chapter",
                  "chatType":chatType
               });
            }
         }
         log("app.onChatTypeActivate #2");
         if(!ablauftestActive && nextNode != null && nextNode.length > 0)
         {
            log("app.onChatTypeActivate #3");
            if(chatType != null)
            {
               log("app.onChatTypeActivate #4");
               this.toast.setChatType(chatType);
               this.toast.show();
            }
         }
      }
      
      private function onChatTypeAvailable(evt:starling.events.Event) : void
      {
         var chatType:Object = evt.data;
         if(chatType == null)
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
      
      private function moerderPopupResult(result:String) : void
      {
         switch(result)
         {
            case "payment":
               addPendingPurchase("moerder_choice",1,0);
               break;
            case "belassen":
            case "tippen":
               this.moerderPopupResolve(true);
         }
      }
      
      private function moerderPopupResolve(success:Boolean = true) : void
      {
         settingsModel.setSetting("moerder_choice_latest",int(settingsModel.getSetting("current_day")) + 1);
         settingsModel.setSetting("moerder_choice_active",0);
         var currentNodes:Array = nodesModel.getCurrentNodes(null);
         if(currentNodes != null && currentNodes.length > 0)
         {
            this.forceNextMessage(currentNodes[0]);
         }
      }
      
      public function resolveMoerderChoiceGameover() : void
      {
         log("resolveMoerderChoiceGameover");
         var reflinks:Array = reflinksModel.getReflinks();
         var filesToLoad:Array = backgroundloadsModel.getUnfinishedReflinkFiles();
         if(reflinks.length > 0)
         {
            if(filesToLoad.length > 0)
            {
               backgroundLoader.startLoadingReflinks(true);
            }
            else if(reflinks.length > 0)
            {
               addPage("Reflinks",null,"left");
            }
         }
      }
      
      private function resolveMoerderChoiceGameoverCb(success:Boolean) : void
      {
         var current_choice:String = null;
         var answer_corred:Boolean = false;
         var language:String = null;
         var url:String = null;
         if(success)
         {
            current_choice = String(settingsModel.getSetting("moerder_tipp_current"));
            answer_corred = current_choice == "HANS";
            language = settingsModel.getLangugeString();
            url = "https://sieben-game.de/info.php";
            if(language != "de")
            {
               if(language == "fre")
               {
                  url = "https://sieben-game.de/info_fr.php";
               }
               else
               {
                  url = "https://sieben-game.de/info_e.php";
               }
            }
            if(answer_corred)
            {
               url += "?cor=1568";
            }
            navigateToURL(new URLRequest(url));
         }
      }
      
      public function openResolvedEnterContact() : void
      {
         showPopup(langModel.getLang("murder_popup_inputheader"),"info_entercontact",null,null);
      }
      
      public function rewardLevelWin(level:Object, bicsModifier:Number) : void
      {
         var earned_amount:Number = this.gamelevelsModel.getLevelWins(level);
         earned_amount = Math.round(earned_amount * bicsModifier);
         this.changeCurrency(earned_amount);
      }
      
      public function playSound(name:String) : void
      {
         var audioPlayer:MyAudioPlayer = null;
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
            audioPlayer = this.getAudioPlayer();
            audioPlayer.playSound(name);
         }
         else
         {
            assets.playSound(name);
         }
      }
      
      private function onAppDeactivate(evt:flash.events.Event) : void
      {
         if(config.os != "win")
         {
            NativeApplication.nativeApplication.systemIdleMode = "normal";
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
      
      private function onAppActivate(evt:flash.events.Event) : void
      {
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
      
      private function onFetchSettings(cb:Function = null) : void
      {
         log("onFetchSettings");
         clearTimeout(fetchSettingsTimeout);
         try
         {
            settingsModel.deviceSaveStart(cb);
         }
         catch(e:Error)
         {
            log("ERRRRRRR " + e);
         }
         var lifecd_intervall:int = Math.max(60000,int(settingsModel.getSetting("timeout_settings")) * 1000);
         fetchSettingsTimeout = setTimeout(onFetchSettings,lifecd_intervall);
      }
      
      public function isSoundActive() : Boolean
      {
         if(this.adIsPlaying || !this.appActive || !Starling.current.isStarted || int(settingsModel.getSetting("sound")) != 1 || this.volumeUtil != null && this.volumeUtil.isMuted())
         {
            return false;
         }
         return true;
      }
      
      public function startLoading(options:Object = null) : void
      {
         if(_loading == null)
         {
            _loading = new LoadingView();
            this.addChild(_loading);
         }
         options = {"mode":"black"};
         _loading.setLoading(true,options);
      }
      
      public function stopLoading() : void
      {
         if(_loading == null)
         {
            return;
         }
         _loading.setLoading(false);
      }
      
      public function setLoadingProgress(text:String = "", pct:Number = -1) : void
      {
         if(_loading == null)
         {
            return;
         }
         this._loading.setProgress(text,pct);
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
         var latestNode:Object = null;
         var language:String = settingsModel.getLangugeString();
         var url:String = "https://reality-games.com/contact.php";
         if(language != "de")
         {
            url = "https://reality-games.com/en/contact.php";
         }
         var node_sort:Number = int(settingsModel.getSetting("node_sort"));
         var contactParams:String = "identifier=TheSign&os=" + config.os + "&app_id=" + String(settingsModel.getSetting("app_id")) + "&db_version=" + String(settingsModel.getSetting("version")) + "&app_version=" + "1.6.0" + "&latest_sort=" + node_sort;
         if(nodesModel != null)
         {
            latestNode = nodesModel.getLatestNodeBySort();
            if(latestNode != null)
            {
               contactParams += "&latest_node_id=" + latestNode.id + "&latest_node_chapter_id=" + latestNode.chapter_id + "&latest_node_sort=" + latestNode.sort;
            }
         }
         contactParams = Base64.encode(contactParams);
         settingsModel.saveEvent({"kind":"contact_clicked"});
         navigateToURL(new URLRequest(url + "?data=" + contactParams));
      }
      
      public function addOverlay(view:DisplayObject) : void
      {
         _middleLayer.addChild(view);
      }
      
      public function removeOverlay(view:DisplayObject) : void
      {
         if(_middleLayer != null)
         {
            _middleLayer.removeChild(view);
         }
      }
      
      public function playVideo(path:String, cbFinish:Function = null, fadeout:Boolean = false, isStream:Boolean = false, showControls:Boolean = false, filepath:String = null) : void
      {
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
      
      public function addPage(name:String, chatType:Object = null, hideCurrent:String = "left", options:Object = null) : void
      {
         var activeTutorial:String;
         var latestPageName:String;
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
               prepareChat(chatType.id,function(chatTypeId:int = 0):void
               {
                  var chat:Chat = Chat(chats[chatTypeId]);
                  bottomLayer.setChildIndex(chat,0);
                  currentPage = chat;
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
      
      public function showTutCircle(kind:String) : void
      {
         var tX:Number = NaN;
         var tY:Number = NaN;
         if(this.tutCircle == null)
         {
            this.tutCircle = new TutCircle();
            this.addOverlay(this.tutCircle);
         }
         var tScaleX:Number = 1.5;
         var tScaleY:Number = 1.5;
         switch(kind)
         {
            case "block_unlock":
               tX = config.stageWidth * 0.5;
               tY = config.stageHeight - 120 * config.stageScaleY;
               break;
            case "first_minigame":
               switch(this.currentPageName)
               {
                  case "ContactAdd":
                  case "Chat":
                  case "ContactDetails":
                     tX = 105 * config.stageScaleX;
                     tY = 50 * config.stageScaleY + config.getSafeSpace();
                     break;
                  case "ContainerPage":
                     tX = ContainerPage(this.currentPage).subheader.btnApps.x + ContainerPage(this.currentPage).subheader.btnApps.width * 0.5;
                     tY = 140 * config.stageScaleY + config.getSafeSpace();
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
                     tX = 65 * config.stageScaleX;
                     tY = 50 * config.stageScaleY + config.getSafeSpace();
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
                     tX = 65 * config.stageScaleX;
                     tY = 50 * config.stageScaleY + config.getSafeSpace();
                     break;
                  case "ContainerPage":
                     tX = 130 * config.stageScaleY;
                     tY = 50 * config.stageScaleY + config.getSafeSpace();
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
                  tX = config.stageWidth * 0.5;
                  tY = 50 * config.stageScaleY + config.getSafeSpace();
               }
               break;
            case "first_chapterend":
               switch(this.currentPageName)
               {
                  case "ContactDetails":
                  case "Chat":
                     tX = tX = 65 * config.stageScaleY;
                     tY = 50 * config.stageScaleY + config.getSafeSpace();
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
                  tX = config.stageWidth - 120 * config.stageScaleY;
                  tY = 250 * config.stageScaleY + config.getSafeSpace();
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
               "onCompleteParams":[tX,tY,tScaleX,tScaleY]
            });
         }
         else
         {
            this.startTutCircle(tX,tY,tScaleX,tScaleY);
         }
      }
      
      private function startTutCircle(tX:Number, tY:Number, tScaleX:Number, tScaleY:Number) : void
      {
         TweenMax.killTweensOf(tutCircle);
         this.tutCircle.visible = true;
         this.tutCircle.alpha = 0;
         this.tutCircle.x = tX;
         this.tutCircle.y = tY;
         TweenLite.to(tutCircle,0.8,{"alpha":1});
         TweenMax.fromTo(tutCircle,0.8,{
            "scaleX":0.2,
            "scaleY":0.2
         },{
            "scaleX":tScaleX,
            "scaleY":tScaleY,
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
      
      public function uploadOnlineStatus(chatType:Object) : void
      {
         var chat:Chat = null;
         for(var chatIndex:String in chats)
         {
            chat = Chat(chats[chatIndex]);
            if(chat.chatType.id == chatType.id)
            {
               chat.setOnlineStatus();
               break;
            }
         }
      }
      
      public function updateChatlist(chatType:Object) : void
      {
         var chat:Chat = null;
         for(var chatIndex:String in chats)
         {
            chat = Chat(chats[chatIndex]);
            if(chat.chatType.id == chatType.id)
            {
               chat.chatContainer.fixPositions();
               break;
            }
         }
      }
      
      public function transl(key:String) : String
      {
         return langModel.getLang(key);
      }
      
      public function log(message:String, log:Boolean = true) : void
      {
      }
      
      public function dispatchAblauftestUpdate(data:Object) : void
      {
         this.dispatchEventWith("ablauftestUpdate",false,data);
      }
      
      public function dispatchLogMessage(message:String) : void
      {
         this.dispatchEventWith("logMessageReceived",false,{"message":message});
      }
      
      public function get settingsModel() : SettingsModel
      {
         return _settingsModel;
      }
      
      public function set settingsModel(value:SettingsModel) : void
      {
         _settingsModel = value;
      }
      
      public function get langModel() : LanguageModel
      {
         return _langModel;
      }
      
      public function set langModel(value:LanguageModel) : void
      {
         _langModel = value;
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
      
      public function set logsModel(value:LogsModel) : void
      {
         _logsModel = value;
      }
      
      public function get gallery() : Gallery
      {
         return _gallery;
      }
      
      public function set gallery(value:Gallery) : void
      {
         _gallery = value;
      }
      
      public function get dateUtil() : DateUtil
      {
         return _dateUtil;
      }
      
      public function set dateUtil(value:DateUtil) : void
      {
         _dateUtil = value;
      }
      
      public function get chaptersModel() : ChaptersModel
      {
         return _chaptersModel;
      }
      
      public function set chaptersModel(value:ChaptersModel) : void
      {
         _chaptersModel = value;
      }
      
      public function get chatKindsModel() : ChatKindsModel
      {
         return _chatKindsModel;
      }
      
      public function set chatKindsModel(value:ChatKindsModel) : void
      {
         _chatKindsModel = value;
      }
      
      public function get mediaModel() : MediaModel
      {
         return _mediaModel;
      }
      
      public function set mediaModel(value:MediaModel) : void
      {
         _mediaModel = value;
      }
      
      public function get gamecategoriesModel() : GamecategoriesModel
      {
         return _gamecategoriesModel;
      }
      
      public function set gamecategoriesModel(value:GamecategoriesModel) : void
      {
         _gamecategoriesModel = value;
      }
      
      public function get gamelevelsModel() : GamelevelsModel
      {
         return _gamelevelsModel;
      }
      
      public function set gamelevelsModel(value:GamelevelsModel) : void
      {
         _gamelevelsModel = value;
      }
      
      public function get inAppModel() : InAppModel
      {
         return _inAppModel;
      }
      
      public function set inAppModel(value:InAppModel) : void
      {
         _inAppModel = value;
      }
      
      public function get iapsLifesModel() : IapsLifesModel
      {
         return _iapsLifesModel;
      }
      
      public function set iapsLifesModel(value:IapsLifesModel) : void
      {
         _iapsLifesModel = value;
      }
      
      public function get gameboostsModel() : GameboostsModel
      {
         return _gameboostsModel;
      }
      
      public function set gameboostsModel(value:GameboostsModel) : void
      {
         _gameboostsModel = value;
      }
      
      public function get tutorialsModel() : TutorialsModel
      {
         return _tutorialsModel;
      }
      
      public function set tutorialsModel(value:TutorialsModel) : void
      {
         _tutorialsModel = value;
      }
      
      public function get chapterGroupsModel() : ChapterGroupsModel
      {
         return _chapterGroupsModel;
      }
      
      public function set chapterGroupsModel(value:ChapterGroupsModel) : void
      {
         _chapterGroupsModel = value;
      }
      
      public function get backgroundloadsModel() : BackgroundloadsModel
      {
         return _backgroundloadsModel;
      }
      
      public function set backgroundloadsModel(value:BackgroundloadsModel) : void
      {
         _backgroundloadsModel = value;
      }
      
      public function get galleriesModel() : GalleriesModel
      {
         return _galleriesModel;
      }
      
      public function set galleriesModel(value:GalleriesModel) : void
      {
         _galleriesModel = value;
      }
      
      public function get notesModel() : NotesModel
      {
         return _notesModel;
      }
      
      public function set notesModel(value:NotesModel) : void
      {
         _notesModel = value;
      }
      
      public function get linksModel() : LinksModel
      {
         return _linksModel;
      }
      
      public function set linksModel(value:LinksModel) : void
      {
         _linksModel = value;
      }
      
      public function get adunitsModel() : AdunitsModel
      {
         return _adunitsModel;
      }
      
      public function set adunitsModel(value:AdunitsModel) : void
      {
         _adunitsModel = value;
      }
      
      public function get reflinksModel() : ReflinksModel
      {
         return _reflinksModel;
      }
      
      public function set reflinksModel(value:ReflinksModel) : void
      {
         _reflinksModel = value;
      }
      
      public function get savegamesModel() : SavegamesModel
      {
         return _savegamesModel;
      }
      
      public function set savegamesModel(value:SavegamesModel) : void
      {
         _savegamesModel = value;
      }
      
      public function get episodesettingsModel() : EpisodesettingsModel
      {
         return _episodesettingsModel;
      }
      
      public function set episodesettingsModel(value:EpisodesettingsModel) : void
      {
         _episodesettingsModel = value;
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

