package
{
   import flash.system.Capabilities;
   import flash.utils.ByteArray;
   
   public class Config
   {
      
      private static var instance:Config;
      
      public static const RESIZE_STATIC:String = "resizeStatic";
      
      public static const RESIZE_DYNAMIC:String = "resizeDynamic";
      
      public const DEBUG:int = 0;
      
      public const VERSION:int = 36;
      
      public const ABLAUFTEST:int = 0;
      
      public const VARIABLES_VIEW:int = 0;
      
      public const IMPORT_VIEW:int = 0;
      
      public const UNLOCK_LEVELS:int = 0;
      
      public const PAYMENTS_DEBUG:int = 0;
      
      public const SHOW_STATS:int = 0;
      
      public const APP_VERSION:String = "1.6.0";
      
      public const ABTEST_ENV:String = "prod";
      
      public const ENV:String = "prod";
      
      public const DB_ENV:String = "prod";
      
      public const DEFAULT_FONT_LIGHT:String = "Roboto-Light";
      
      public const DEFAULT_FONT_REG:String = "Roboto-Regular";
      
      public const DEFAULT_FONT_BOLD:String = "Roboto-Bold";
      
      public var RATIO_THESHOLD:Number = 1.9;
      
      public var resizeType:String;
      
      public var defaultWidth:Number = 640;
      
      public var defaultHeight:Number = 1136;
      
      public var deviceWidth:Number = 640;
      
      public var deviceHeight:Number = 1136;
      
      public var stageWidth:Number = 640;
      
      public var stageHeight:Number = 960;
      
      public var aspectratio:Number = 1;
      
      public var scaleFactor:Number = 1;
      
      public var stageScaleX:Number = 1;
      
      public var stageScaleY:Number = 1;
      
      public var stageScaleOriginalX:Number = 1;
      
      public var stageScaleOriginalY:Number = 1;
      
      public const URL_DEV:String = "https://themessenger.dev.spielwerk.eu";
      
      public const URL_LIVE:String = "https://api.the-sign.de";
      
      public const URL_PAYMENTS_DEV:String = "https://dev.payments.the-sign.de";
      
      public const URL_PAYMENTS_LIVE:String = "https://api.payments.the-sign.de";
      
      public const URL_BACKGROUNDLOADS:String = "https://backgroundloads.reality-games.com/thesign";
      
      public const API_PATH:String = "/";
      
      public const CONTACT_PAGE:String = "https://reality-games.com/contact.php";
      
      public const CONTACT_PAGE_EN:String = "https://reality-games.com/en/contact.php";
      
      public const DISTRIQT_DEV_KEY:String = "043836b073692dcb390727be9737f5da49af7eb9dMGfKc8YpUmfv1MvcTV6vjDXustfN4bGzc2htoWTMiYZvu19TVd/FqB2TDspqkM0YaiN1FgwmeL3rU5I1Zu2q1hnyU8k2HikiiK+PhZvSBBypYBM/aq9u74G/Is5jxteSF0Tju/j9j8DXELo9NGYp+y+Tnast4iJ3zwFbYlfKjnC9sLzBQ616sXbYMKsKvs6feLvkI1pchfiQ/eMCGulz+nNqRTLMPz5OZOGJd68KJilqZIAmXbt2RlqR3ddnlwQErgOt+BOyNbnZJf0Qj64RJqAKju44mXwau++1tI8zF/gfv6H2ilxfTRbLfXoeeP/AgWCut3P/yEyfThQvtde3w==";
      
      public const GOOGLE_PLAY_INAPP_BILLING_KEY:String = "MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEA3PqJ0A74dWO9l/LZwFokp1DXrfRkmA/oyQZf/o2aSGs5giFzDgyJDt4rY0+2JnRXIQSI9+SeZmjBeyJW47lzLXGGA9i4TY3IQ6UJ/7B8x08Zy0CQ46ubByANgDlE79jEDKBAOH8Gxa9FDesLfdFRKaibqWMReRazPKw40PxdcBkeRgy5B+XEDAyNrDZgX5K63zJkm9D6WzjRk7h3dbLmJ0fPUsetHf4tEtXJD/gRTBNWMkZ1HGaENaayMj+fS1Me/Tt4v+inhC0TmcTHb8kbF4rLoAc7vYd03rWLGK3++q/LTcT/ofAL4QFd83D+QON+AEsKESbO+QEa4jDqe8j6fQIDAQAB";
      
      public const FB_ID:String = "2375033129468195";
      
      public const ADJUST_TOKEN_IOS:String = "tsfesfrayg3k";
      
      public const ADJUST_TOKEN_ANDROID:String = "b5juqn1by9ds";
      
      public const GCM_SENDER_ID:String = "952442948769";
      
      public const IRONSOURCE_ANDROID_APP_ID:String = "997b5f2d";
      
      public const IRONSOURCE_IOS_APP_ID:String = "997b25a5";
      
      public const APPLOVIN_ADUNIT_INTERSTITIAL_ANDROID:String = "ff9da662cca8401b";
      
      public const APPLOVIN_ADUNIT_REWARDED_ANDROID:String = "8ebf32c602260386";
      
      public const APPLOVIN_ADUNIT_INTERSTITIAL_IOS:String = "551d64c6d5ec1b08";
      
      public const APPLOVIN_ADUNIT_REWARDED_IOS:String = "964f488b94813524";
      
      public const ADMOB_PUBLISHER_ID:String = "pub-2034735234990098";
      
      public const ADMOB_ANDROID_APP_ID:String = "ca-app-pub-2034735234990098~5624378186";
      
      public const ADMOB_IOS_APP_ID:String = "ca-app-pub-2034735234990098~6564449984";
      
      public const ADMOB_IOS_ADUNIT_ID:String = "ca-app-pub-2034735234990098/2625204977";
      
      public const ADMOB_IOS_BANNER_ADUNIT_ID:String = "ca-app-pub-2034735234990098/2777352444";
      
      public const ADMOB_ANDROID_ADUNIT_ID:String = "ca-app-pub-2034735234990098/3536151337";
      
      public const ADMOB_ANDROID_BANNER_ADUNIT_ID:String = "ca-app-pub-2034735234990098/3515719040";
      
      public const STAR_UNLOCK_COST:Number = 10;
      
      public const STAR_UNLOCK_MOD:Number = 1;
      
      public const STAR_UNLOCK_SHOW:Number = 3;
      
      public const STAR_UNLOCK_MIN_WITH_ADS:Number = 1;
      
      public const NODE_REPLACE_DELAY:Number = 0.1;
      
      public const DB_DEBUG:String = "TheSignDBDebug.db";
      
      public const DB_PROD:String = "TheSignDB.db";
      
      public const DB_PASS:String = "f4G2cvJtFEB2vQT!";
      
      public var langs:Array = [{
         "lang":"de",
         "icon":"flag_de"
      },{
         "lang":"en",
         "icon":"flag_en"
      },{
         "lang":"fr",
         "icon":"flag_fr"
      }];
      
      public function Config()
      {
         super();
         init();
      }
      
      public static function getInstance() : Config
      {
         if(instance == null)
         {
            instance = new Config();
         }
         return instance;
      }
      
      private function init() : void
      {
      }
      
      public function get url() : String
      {
         return "https://api.the-sign.de";
      }
      
      public function get url_payments() : String
      {
         return "https://api.payments.the-sign.de";
      }
      
      public function get os() : String
      {
         if(Capabilities.os.indexOf("Windows") >= 0)
         {
            return "win";
         }
         if(Capabilities.os.indexOf("Mac") >= 0)
         {
            return "win";
         }
         if(Capabilities.os.indexOf("iPhone") >= 0 || Capabilities.os.indexOf("iPad") >= 0)
         {
            return "ios";
         }
         return "android";
      }
      
      public function get applovinInterstitialAdUnit() : String
      {
         if(os == "ios")
         {
            return "551d64c6d5ec1b08";
         }
         return "ff9da662cca8401b";
      }
      
      public function get applovinRewardedAdUnit() : String
      {
         if(os == "ios")
         {
            return "964f488b94813524";
         }
         return "8ebf32c602260386";
      }
      
      public function get ironsourceAppId() : String
      {
         if(this.os == "android")
         {
            return "997b5f2d";
         }
         if(this.os == "ios")
         {
            return "997b25a5";
         }
         return "";
      }
      
      public function get admobAppId() : String
      {
         if(this.os == "android")
         {
            return "ca-app-pub-2034735234990098~5624378186";
         }
         if(this.os == "ios")
         {
            return "ca-app-pub-2034735234990098~6564449984";
         }
         return "";
      }
      
      public function get admobAdunitId() : String
      {
         if(this.os == "android")
         {
            return "ca-app-pub-2034735234990098/3536151337";
         }
         if(this.os == "ios")
         {
            return "ca-app-pub-2034735234990098/2625204977";
         }
         return "";
      }
      
      public function get admobBannerAdunitId() : String
      {
         if(this.os == "android")
         {
            return "ca-app-pub-2034735234990098/3515719040";
         }
         if(this.os == "ios")
         {
            return "ca-app-pub-2034735234990098/2777352444";
         }
         return "";
      }
      
      public function get device_string() : String
      {
         return Capabilities.manufacturer + " ; " + Capabilities.os;
      }
      
      public function get device_lang() : String
      {
         return Capabilities.language;
      }
      
      public function get fb_id() : String
      {
         if(false)
         {
            return "2375033129468195";
         }
         return "2375033129468195";
      }
      
      public function randomRange(minNum:Number, maxNum:Number) : Number
      {
         return Math.floor(Math.random() * (maxNum - minNum + 1)) + minNum;
      }
      
      public function capitaliseWords(strData:String) : String
      {
         var strArray:Array = strData.split(" ");
         var newArray:Array = [];
         for(var str:String in strArray)
         {
            newArray.push(strArray[str].charAt(0).toUpperCase() + strArray[str].slice(1));
         }
         return newArray.join(" ");
      }
      
      public function getNumberOfDay(testDate:Date) : int
      {
         var millisecondsPerDay:int = 86400000;
         var currentDate:Date = new Date();
         return int(Math.ceil((testDate.getTime() - currentDate.getTime()) / millisecondsPerDay));
      }
      
      public function cloneObject(source:Object) : *
      {
         var copier:ByteArray = new ByteArray();
         copier.writeObject(source);
         copier.position = 0;
         return copier.readObject();
      }
      
      public function randomSort(a:*, b:*) : Number
      {
         if(Math.random() < 0.5)
         {
            return -1;
         }
         return 1;
      }
      
      public function getSafeSpace() : Number
      {
         var safeSpace:Number = 0;
         if(this.aspectratio >= this.RATIO_THESHOLD)
         {
            safeSpace = 50 * stageScaleY;
         }
         return safeSpace;
      }
      
      public function degreesToRadians(degrees:Number) : Number
      {
         return degrees * 3.141592653589793 / 180;
      }
      
      public function radiansToDegrees(radians:Number) : Number
      {
         return radians * 180 / 3.141592653589793;
      }
   }
}

