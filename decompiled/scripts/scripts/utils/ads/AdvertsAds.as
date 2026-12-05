package utils.ads
{
   import com.distriqt.extension.admob.applovin.AdMobAppLovin;
   import com.distriqt.extension.admob.ironsource.AdMobIronSource;
   import com.distriqt.extension.admob.unityads.AdMobUnityAds;
   import com.distriqt.extension.adverts.AdSize;
   import com.distriqt.extension.adverts.AdView;
   import com.distriqt.extension.adverts.AdViewParams;
   import com.distriqt.extension.adverts.AdapterStatus;
   import com.distriqt.extension.adverts.Adverts;
   import com.distriqt.extension.adverts.InterstitialAd;
   import com.distriqt.extension.adverts.RequestConfiguration;
   import com.distriqt.extension.adverts.builders.AdRequestBuilder;
   import com.distriqt.extension.adverts.events.AdViewEvent;
   import com.distriqt.extension.adverts.events.AdvertsEvent;
   import com.distriqt.extension.adverts.events.ConsentEvent;
   import com.distriqt.extension.adverts.events.FullScreenContentEvent;
   import com.distriqt.extension.adverts.events.InterstitialAdEvent;
   import com.distriqt.extension.adverts.events.RewardedVideoAdEvent;
   import com.distriqt.extension.adverts.rewarded.RewardedVideoAd;
   import com.distriqt.extension.adverts.ump.ConsentDebugSettings;
   import com.distriqt.extension.adverts.ump.ConsentInformation;
   import com.distriqt.extension.adverts.ump.ConsentRequestParameters;
   import com.distriqt.extension.adverts.ump.events.ConsentInformationEvent;
   import com.distriqt.extension.adverts.ump.events.UserMessagingPlatformEvent;
   import com.distriqt.extension.idfa.IDFA;
   import com.greensock.TweenMax;
   import flash.utils.clearInterval;
   import flash.utils.clearTimeout;
   import flash.utils.setInterval;
   import flash.utils.setTimeout;
   
   public class AdvertsAds
   {
      
      public var app:App;
      
      private var _cb:Function;
      
      private var bannerLoadedCb:Function;
      
      private var bannerErrorCb:Function;
      
      private var isInitialized:Boolean = false;
      
      private var hiddenAdTimeout:uint;
      
      private var fetchAdTimeout:uint;
      
      private var intervallRef:uint;
      
      private var rewardedVideoAds:Array = [];
      
      private var interstitial:InterstitialAd;
      
      private var adView:AdView;
      
      private var latestRequestedType:String;
      
      private var allowPersonalizedAds:Boolean = true;
      
      private var _forceConsentShow:Boolean = false;
      
      private var interstitialTween:TweenMax;
      
      private var consentInformation:ConsentInformation;
      
      public function AdvertsAds()
      {
         super();
         app = App.getInstance();
         app.log("AdvertsAds isSupported #1 " + Adverts.isSupported);
         try
         {
            if(Adverts.isSupported)
            {
               Adverts.service.setup("admob");
               Adverts.service.addEventListener("adverts_initialised",initialisedHandler);
               Adverts.service.ump.addEventListener("consentFormDismissed",formDismissedHandler);
               Adverts.service.ump.addEventListener("consentFormLoadSuccess",loadFormSuccessHandler);
               Adverts.service.ump.addEventListener("consentFormLoadFailure",loadFormFailureHandler);
               setTimeout(askIdfaConsent,50);
            }
         }
         catch(e:Error)
         {
            app.log("AdvertsAds not supported! " + e.toString());
         }
      }
      
      private function initializeAdverts() : void
      {
         var adrating:String = null;
         if(this.isInitialized)
         {
            return;
         }
         app.log("AdvertsAds. initializeAdverts");
         var config:RequestConfiguration = Adverts.service.getRequestConfiguration().setTestDeviceIds(["CBE71F81FF8930A081EF516511EB120D","1e26dd6add5e6cda92efa5d2169c0c78"]);
         config.setTagForChildDirectedTreatment(0);
         config.setTagForUnderAgeOfConsent(0);
         if(app.config.os == "android")
         {
            adrating = String(app.settingsModel.getSetting("adrating"));
            if(adrating != null && adrating != "" && adrating.length > 0)
            {
               config.setMaxAdContentRating(adrating);
            }
         }
         Adverts.service.setRequestConfiguration(config);
         AdMobIronSource.instance.init();
         setConsentToMediations(allowPersonalizedAds);
         Adverts.service.initialise();
      }
      
      private function setConsentToMediations(personalized:Boolean = true) : void
      {
         allowPersonalizedAds = personalized;
         try
         {
            AdMobIronSource.instance.setConsent(allowPersonalizedAds);
            AdMobAppLovin.service.setHasUserConsent(allowPersonalizedAds);
            AdMobUnityAds.instance.setConsent(allowPersonalizedAds);
         }
         catch(e:Error)
         {
         }
      }
      
      private function checkConsentAndShowForm() : void
      {
         app.log("AdvertsAds. checkConsentAndShowForm");
         if(consentInformation != null)
         {
            if(_forceConsentShow || consentInformation.isConsentFormAvailable() && consentInformation.getConsentStatus() == 2)
            {
               showConsentForm();
            }
            else
            {
               app.log("AdvertsAds. checkConsentAndShowForm. consent form not available");
               allowPersonalizedAds = consentInformation.getConsentStatus() == 3;
               initializeAdverts();
               setConsentToMediations(allowPersonalizedAds);
            }
            return;
         }
         initConsentForm();
      }
      
      private function initConsentForm() : void
      {
         consentInformation = Adverts.service.ump.namespace1::getConsentInformation();
         consentInformation.addEventListener("consentInfoUpdateSuccess",consentUpdateSuccessHandler);
         consentInformation.addEventListener("consentInfoUpdateFailure",consentUpdateFailureHandler);
         var params:ConsentRequestParameters = new ConsentRequestParameters();
         consentInformation.requestConsentInfoUpdate(params);
      }
      
      public function showConsentForm(forceConsentShow:Boolean = false) : void
      {
         app.log("AdvertsAds. showConsentForm. #1");
         _forceConsentShow = forceConsentShow;
         if(consentInformation == null)
         {
            app.log("AdvertsAds. showConsentForm. consentInformation was null");
            initConsentForm();
            return;
         }
         if(!consentInformation.isConsentFormAvailable())
         {
            app.log("AdvertsAds. showConsentForm. consent form not available");
         }
         if(consentInformation != null && Boolean(consentInformation.isConsentFormAvailable()))
         {
            app.log("AdvertsAds. showConsentForm. loading form.");
            Adverts.service.ump.namespace1::loadConsentForm();
         }
         else
         {
            initializeAdverts();
         }
      }
      
      private function initialisedHandler(event:AdvertsEvent) : void
      {
         if(this.isInitialized)
         {
            return;
         }
         this.isInitialized = true;
         for each(var adapterStatus:AdapterStatus in event.adapterStatus)
         {
            app.log("AdvertsAds adapter: " + adapterStatus.name + " : " + adapterStatus.state + " [" + adapterStatus.latency + "] - " + adapterStatus.description);
            app.log("AdvertsAds [" + Adverts.service.version + "] isSupported " + Adverts.isSupported + " | " + Adverts.service.rewardedVideoAds.namespace2::isSupported);
            setConsentToMediations(allowPersonalizedAds);
            updateAdunits();
            startInterstitialTimeout();
         }
      }
      
      public function startInterstitialTimeout() : void
      {
         var interstitialTimeout:int = int(app.settingsModel.getSetting("interstitial_timeout"));
         if(interstitialTimeout <= 0)
         {
            return;
         }
         stopInterstitialTimeout();
         fetchInterstitialAd();
         if(interstitialTween == null)
         {
            interstitialTween = TweenMax.to(this,interstitialTimeout,{
               "repeat":-1,
               "onRepeat":interstitialTimeoutComplete
            });
         }
         else
         {
            interstitialTween.resume();
         }
      }
      
      public function interstitialTimeoutComplete() : void
      {
         playInterstitialAd();
      }
      
      public function stopInterstitialTimeout() : void
      {
         if(interstitialTween == null)
         {
            return;
         }
         interstitialTween.pause();
      }
      
      public function askIdfaConsent() : void
      {
         var authorisationStatus:String;
         var askidfa:int = int(app.settingsModel.getSetting("ask_idfa"));
         if(askidfa != 1 || !IDFA.isSupported)
         {
            checkConsentAndShowForm();
            return;
         }
         if(IDFA.isSupported)
         {
            authorisationStatus = IDFA.service.authorisationStatus();
            switch(authorisationStatus)
            {
               case "not_determined":
                  IDFA.service.requestAuthorisation(function(authorisationStatus:String):void
                  {
                     if(authorisationStatus == "authorised")
                     {
                        app.settingsModel.setSetting("idfa_result",1);
                        checkConsentAndShowForm();
                     }
                     else
                     {
                        setConsentToMediations(false);
                        app.settingsModel.setSetting("idfa_result",0);
                        initializeAdverts();
                     }
                  });
                  break;
               case "authorised":
                  setConsentToMediations(true);
                  app.settingsModel.setSetting("idfa_result",1);
                  checkConsentAndShowForm();
                  break;
               case "denied":
                  setConsentToMediations(false);
                  app.settingsModel.setSetting("idfa_result",0);
                  initializeAdverts();
                  break;
               case "restricted":
                  app.settingsModel.setSetting("idfa_result",0);
                  checkConsentAndShowForm();
            }
            if(app.fbUtil != null)
            {
               app.fbUtil.updateTrackingFlags();
            }
         }
      }
      
      private function checkIfAdsReady() : void
      {
         var i:int = 0;
         if(!isInitialized)
         {
            return;
         }
         i = 0;
         while(i < rewardedVideoAds.length)
         {
            if(isAdReady(rewardedVideoAds[i]["type"]))
            {
               app.adIsReady(rewardedVideoAds[i]["type"]);
            }
            i++;
         }
      }
      
      public function updateAdunits() : void
      {
         var i:int;
         var found:Boolean;
         var removed:Boolean;
         var j:int;
         var rewardedVideoAd:RewardedVideoAd;
         var interstitialAdunitId:String;
         var adunits:Array = app.adunitsModel.adunits;
         if(adunits == null || adunits.length == 0)
         {
            adunits = [];
            adunits.push({
               "type":"default",
               "adunit":getAdunitId()
            });
         }
         if(rewardedVideoAds == null)
         {
            rewardedVideoAds = [];
         }
         for(i = 0; i < adunits.length; )
         {
            found = false;
            removed = false;
            for(j = 0; j < rewardedVideoAds.length; )
            {
               if(rewardedVideoAds[j]["type"] == adunits[i]["type"])
               {
                  found = true;
                  if(rewardedVideoAds[j]["id"] != adunits[i]["adunit"])
                  {
                     rewardedVideoAds[j]["adunit"].destroy();
                     rewardedVideoAds.splice(j,1);
                     removed = true;
                  }
               }
               j = j + 1;
            }
            if(!(found && !removed))
            {
               try
               {
                  rewardedVideoAd = Adverts.service.rewardedVideoAds.namespace2::createRewardedVideoAd();
                  rewardedVideoAd.addEventListener("rewardedvideoad:loaded",loadedHandler);
                  rewardedVideoAd.addEventListener("rewardedvideoad:error",errorHandler);
                  rewardedVideoAd.addEventListener("fullscreencontent_show",openedHandler);
                  rewardedVideoAd.addEventListener("fullscreencontent_dismissed",closedHandler);
                  rewardedVideoAd.addEventListener("rewardedvideoad:reward",rewardHandler);
                  rewardedVideoAd.setAdUnitId(adunits[i]["adunit"]);
                  rewardedVideoAds.push({
                     "id":adunits[i]["adunit"],
                     "type":adunits[i]["type"],
                     "adunit":rewardedVideoAd
                  });
               }
               catch(e:*)
               {
               }
               fetchRewardedAd(adunits[i]["type"]);
            }
            i = i + 1;
         }
         clearInterval(this.intervallRef);
         this.intervallRef = setInterval(function():void
         {
            checkIfAdsReady();
         },20000);
         if(adView == null)
         {
            Adverts.service.createAdView(function(adViewNew:AdView):void
            {
               adView = adViewNew;
               adView.addEventListener("adview:loaded",onAdViewLoaded);
               adView.addEventListener("adview:error",onAdViewError);
               adView.addEventListener("adview:closed",onAdViewClosed);
               setTimeout(function():void
               {
                  adView.setAdUnitId(getAdunitBannerId());
               },50);
            });
         }
         if(Adverts.service.interstitials.namespace3::isSupported)
         {
            interstitialAdunitId = getInterstitialAdunitId();
            if(interstitialAdunitId != null && (interstitial == null || interstitial.getAdUnitId() != interstitialAdunitId))
            {
               if(interstitial != null)
               {
                  interstitial.removeEventListener("interstitial:loaded",interstitialLoadedHandler);
                  interstitial.removeEventListener("fullscreencontent_dismissed",onInterstitialClosed);
                  interstitial.removeEventListener("interstitial:error",interstitialErrorHandler);
                  interstitial.destroy();
               }
               interstitial = Adverts.service.interstitials.namespace3::createInterstitialAd();
               interstitial.setAdUnitId(interstitialAdunitId);
               interstitial.addEventListener("interstitial:loaded",interstitialLoadedHandler);
               interstitial.addEventListener("fullscreencontent_dismissed",onInterstitialClosed);
               interstitial.addEventListener("interstitial:error",interstitialErrorHandler);
            }
         }
      }
      
      private function getAdunitId() : String
      {
         var adunitId:* = null;
         return app.config.admobAdunitId;
      }
      
      private function getAdunitBannerId() : String
      {
         var adunitId:String = null;
         if(app.config.os == "ios")
         {
            adunitId = String(app.settingsModel.getSetting("adunit_banner_ios"));
         }
         else
         {
            adunitId = String(app.settingsModel.getSetting("adunit_banner_android"));
         }
         if(adunitId == null || adunitId == "null" || adunitId == "")
         {
            adunitId = app.config.admobBannerAdunitId;
         }
         return adunitId;
      }
      
      private function getInterstitialAdunitId() : String
      {
         var adunitId:String = null;
         if(app.config.os == "ios")
         {
            adunitId = String(app.settingsModel.getSetting("adunit_ios"));
         }
         else
         {
            adunitId = String(app.settingsModel.getSetting("adunit_android"));
         }
         if(adunitId == null || adunitId == "null" || adunitId == "")
         {
            adunitId = null;
         }
         return adunitId;
      }
      
      public function isSupported() : Boolean
      {
         if(Adverts.isSupported && (app.config.os == "ios" || app.config.os == "android"))
         {
            return true;
         }
         return false;
      }
      
      public function isAdReady(type:String) : Boolean
      {
         if(!this.isSupported() || !this.isInitialized)
         {
            return false;
         }
         var rewardedAd:RewardedVideoAd = getRewardedAd(type);
         if(this.isSupported() && rewardedAd != null && Boolean(rewardedAd.isLoaded()))
         {
            app.log("AdvertsAds isAdReady true");
            return true;
         }
         fetchRewardedAd(type);
         app.log("AdvertsAds isAdReady false");
         return false;
      }
      
      public function isInterstitialAdReady() : Boolean
      {
         if(!this.isSupported() || !this.isInitialized)
         {
            return false;
         }
         var isReady:Boolean = interstitial != null && Boolean(interstitial.isLoaded());
         if(!isReady)
         {
            fetchInterstitialAd();
         }
         return isReady;
      }
      
      public function fetchInterstitialAd() : void
      {
         var adRequestBuild:AdRequestBuilder = null;
         var adrating:String = null;
         if(!this.isSupported() || !this.isInitialized)
         {
            return;
         }
         if(interstitial != null)
         {
            adRequestBuild = new AdRequestBuilder();
            if(app.config.os == "android")
            {
               adrating = String(app.settingsModel.getSetting("adrating"));
               if(adrating != null && adrating != "" && adrating.length > 0)
               {
                  Adverts.service.setRequestConfiguration(new RequestConfiguration().setMaxAdContentRating(adrating));
               }
            }
            interstitial.load(adRequestBuild.build());
         }
      }
      
      public function playInterstitialAd() : void
      {
         stopInterstitialTimeout();
         if(interstitial != null)
         {
            if(isInterstitialAdReady())
            {
               app.settingsModel.saveEvent({"kind":"play_interstitial"});
               interstitial.show();
            }
            else
            {
               startInterstitialTimeout();
            }
         }
         else
         {
            startInterstitialTimeout();
         }
      }
      
      public function fetchRewardedAd(type:String) : void
      {
         var adRequestBuild:AdRequestBuilder = null;
         var adrating:String = null;
         if(!this.isSupported() || !this.isInitialized)
         {
            return;
         }
         app.log("AdvertsAds fetchRewardedAd");
         clearTimeout(fetchAdTimeout);
         var rewardedAd:RewardedVideoAd = getRewardedAd(type);
         if(rewardedAd != null)
         {
            latestRequestedType = type;
            adRequestBuild = new AdRequestBuilder().nonPersonalisedAds(!allowPersonalizedAds);
            if(app.config.os == "android")
            {
               adrating = String(app.settingsModel.getSetting("adrating"));
               if(adrating != null && adrating != "" && adrating.length > 0)
               {
                  Adverts.service.setRequestConfiguration(new RequestConfiguration().setMaxAdContentRating(adrating));
               }
            }
            rewardedAd.load(adRequestBuild.build());
         }
      }
      
      public function playRewardedVideo(type:String, cb:Function = null) : Boolean
      {
         var rewardedAd:RewardedVideoAd = null;
         if(!this.isSupported() || !this.isInitialized)
         {
            return false;
         }
         app.log("AdvertsAds playRewardedVideo");
         _cb = cb;
         if(isAdReady(type))
         {
            rewardedAd = getRewardedAd(type);
            if(rewardedAd != null)
            {
               latestRequestedType = type;
               rewardedAd.show();
               return true;
            }
            _cb = null;
            return false;
         }
         _cb = null;
         return false;
      }
      
      public function getRewardedAd(type:String) : RewardedVideoAd
      {
         var i:int = 0;
         for(i = 0; i < rewardedVideoAds.length; )
         {
            if(rewardedVideoAds[i]["type"] == type)
            {
               return rewardedVideoAds[i]["adunit"];
            }
            i++;
         }
         if(type != "default")
         {
            return getRewardedAd("default");
         }
         return null;
      }
      
      public function fetchBanner(bannerLoadedCb:Function = null, bannerErrorCb:Function = null) : void
      {
         if(!this.isSupported() || !this.isInitialized || adView == null)
         {
            return;
         }
         this.bannerLoadedCb = bannerLoadedCb;
         this.bannerErrorCb = bannerErrorCb;
         this.adView.load(new AdRequestBuilder().nonPersonalisedAds(!allowPersonalizedAds).build());
      }
      
      public function showBanner() : void
      {
         if(!this.isSupported() || !this.isInitialized || adView == null)
         {
            return;
         }
         this.adView.show();
         var params:AdViewParams = new AdViewParams();
         params.horizontalAlign = "center";
         params.verticalAlign = "bottom";
         this.adView.setViewParams(params);
         app.dispatchEventWith("adviewShow");
      }
      
      public function hideBanner() : void
      {
         if(!this.isSupported() || !this.isInitialized || adView == null)
         {
            return;
         }
         this.adView.hide();
         app.dispatchEventWith("adviewHide");
      }
      
      public function getBannersize() : Object
      {
         if(!this.isSupported() || !this.isInitialized || adView == null)
         {
            return {
               "width":0,
               "height":0
            };
         }
         var size:AdSize = adView.getAdSize();
         if(!size)
         {
            return {
               "width":0,
               "height":0
            };
         }
         return {
            "width":size.widthInPixels,
            "height":size.heightInPixels
         };
      }
      
      private function onAdViewLoaded(event:AdViewEvent) : void
      {
         app.log("onAdViewLoaded");
         if(Boolean(bannerLoadedCb))
         {
            bannerLoadedCb();
            bannerLoadedCb = null;
         }
      }
      
      private function onAdViewError(event:AdViewEvent) : void
      {
         app.log("onAdViewError " + event.errorCode);
         if(Boolean(bannerErrorCb))
         {
            bannerErrorCb();
            bannerErrorCb = null;
         }
      }
      
      private function onAdViewLeftApplication(event:AdViewEvent) : void
      {
         app.log("onAdViewLeftApplication");
         hideBanner();
      }
      
      private function onAdViewClosed(event:AdViewEvent) : void
      {
         app.log("onAdViewClosed");
         hideBanner();
      }
      
      private function loadedHandler(event:RewardedVideoAdEvent) : void
      {
         app.log("AdvertsAds loadedHandler");
      }
      
      private function errorHandler(event:RewardedVideoAdEvent) : void
      {
         app.log("AdvertsAds errorHandler [" + event.errorCode + "] " + event.errorMessage);
      }
      
      private function interstitialLoadedHandler(event:InterstitialAdEvent) : void
      {
         app.log("AdvertsAds interstitialLoadedHandler");
      }
      
      private function onInterstitialClosed(event:FullScreenContentEvent) : void
      {
         app.log("AdvertsAds onInterstitialClosed");
         startInterstitialTimeout();
      }
      
      private function onInterstitialLeftApplication(event:InterstitialAdEvent) : void
      {
         app.log("AdvertsAds onInterstitialLeftApplication");
      }
      
      private function interstitialErrorHandler(event:InterstitialAdEvent) : void
      {
         app.log("AdvertsAds interstitialErrorHandler " + event.errorCode);
      }
      
      private function openedHandler(event:FullScreenContentEvent) : void
      {
         app.log("AdvertsAds openedHandler");
      }
      
      private function videoStartedHandler(event:RewardedVideoAdEvent) : void
      {
         app.log("AdvertsAds videoStartedHandler");
      }
      
      private function leftApplicationHandler(event:RewardedVideoAdEvent) : void
      {
         app.log("AdvertsAds leftApplicationHandler");
      }
      
      private function closedHandler(event:FullScreenContentEvent) : void
      {
         app.log("AdvertsAds closedHandler");
         this.fetchRewardedAd(latestRequestedType);
         this.hiddenAdTimeout = setTimeout(function():void
         {
            if(_cb != null)
            {
               _cb("closed","ironsource",latestRequestedType);
               _cb = null;
            }
         },500);
      }
      
      private function rewardHandler(event:RewardedVideoAdEvent) : void
      {
         app.log("AdvertsAds rewardHandler");
         if(_cb != null)
         {
            _cb("success","ironsource",latestRequestedType);
            _cb = null;
         }
      }
      
      private function consentStatusUpdatedHandler(event:ConsentInformationEvent) : void
      {
         app.log("AdvertsAds consentStatusUpdatedHandler: " + consentInformation.getConsentStatus());
         if(consentInformation.getConsentStatus() == 2)
         {
            showConsentForm();
         }
         else
         {
            initializeAdverts();
         }
      }
      
      private function consentStatusErrorHandler(event:ConsentInformationEvent) : void
      {
         app.log("AdvertsAds consentStatusErrorHandler: " + event.error.message);
      }
      
      private function consentFormClosedHandler(event:ConsentEvent) : void
      {
         app.log("AdvertsAds consentFormClosedHandler: " + event.status + " inEea:" + event.inEeaOrUnknown + " adFree:" + event.userPrefersAdFree);
      }
      
      private function consentFormErrorHandler(event:ConsentEvent) : void
      {
         app.log("AdvertsAds consentFormErrorHandler: " + event.error);
      }
      
      private function consentUpdateSuccessHandler(event:ConsentInformationEvent) : void
      {
         app.log("AdvertsAds. consentUpdateSuccessHandler. consent information has been updated");
         checkConsentAndShowForm();
      }
      
      private function consentUpdateFailureHandler(event:ConsentInformationEvent) : void
      {
         app.log("AdvertsAds. consentUpdateFailureHandler. ERROR: [" + event.error.errorID + "] " + event.error.message);
         initializeAdverts();
      }
      
      private function loadFormSuccessHandler(event:UserMessagingPlatformEvent) : void
      {
         app.log("AdvertsAds. loadFormSuccessHandler. #1");
         Adverts.service.ump.namespace1::showConsentForm();
      }
      
      private function loadFormFailureHandler(event:UserMessagingPlatformEvent) : void
      {
         app.log("AdvertsAds. loadFormFailureHandler. #1. " + event.error.message);
         initializeAdverts();
      }
      
      private function formDismissedHandler(event:UserMessagingPlatformEvent) : void
      {
         app.log("AdvertsAds. formDismissedHandler. #1");
         initializeAdverts();
      }
   }
}

namespace namespace1 = "com.distriqt.extension.adverts.ump:UserMessagingPlatform";
namespace namespace2 = "com.distriqt.extension.adverts.rewarded:RewardedVideoAds";
namespace namespace3 = "com.distriqt.extension.adverts:Interstitials";
