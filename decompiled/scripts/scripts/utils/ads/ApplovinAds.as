package utils.ads
{
   import com.applovin.air.AdEventInfo;
   import com.applovin.air.AppLovinMAX;
   import com.applovin.air.AppLovinMAXEvents;
   import com.applovin.air.AppLovinMAXReward;
   import com.applovin.air.SdkConfiguration;
   import com.distriqt.extension.idfa.IDFA;
   import com.greensock.TweenMax;
   import de.sponsorads.thesign.view.components.popups.PopupAd;
   import flash.utils.setTimeout;
   
   public class ApplovinAds
   {
      
      public var app:App;
      
      private var _cb:Function;
      
      private var latestRequestedType:String;
      
      private var interstitialTween:TweenMax;
      
      public function ApplovinAds()
      {
         super();
         app = App.getInstance();
         app.log("ApplovinAds isSupported #1 " + AppLovinMAX.isSupported);
         if(AppLovinMAX.isSupported)
         {
            setTimeout(askIdfaConsent,300);
            AppLovinMAXEvents.setSdkInitializedEvent(onInit);
            AppLovinMAX.setHasUserConsent(true);
            AppLovinMAX.setIsAgeRestrictedUser(false);
            AppLovinMAX.setDoNotSell(false);
            AppLovinMAX.setVerboseLoggingEnabled(true);
            AppLovinMAX.initialize("FivkxPVNkgSL-8du0rFStI4A2sTDNcBcJ5LFUrcCV3TTBBMC0ceuvi2xZb8xCKTWPumviN6DQehcr2preSkXAm");
         }
      }
      
      public function askIdfaConsent() : void
      {
         var authorisationStatus:String;
         var popupAd:PopupAd;
         var askidfa:int = int(app.settingsModel.getSetting("ask_idfa"));
         if(askidfa != 1)
         {
            return;
         }
         if(IDFA.isSupported)
         {
            authorisationStatus = IDFA.service.authorisationStatus();
            switch(authorisationStatus)
            {
               case "not_determined":
                  popupAd = new PopupAd();
                  app.addOverlay(popupAd);
                  popupAd.show(function():void
                  {
                     app.removeOverlay(popupAd);
                     IDFA.service.requestAuthorisation(function(param1:String):void
                     {
                        if(param1 == "authorised")
                        {
                           app.settingsModel.setSetting("idfa_result",1);
                        }
                        else
                        {
                           app.settingsModel.setSetting("idfa_result",0);
                        }
                     });
                  });
                  break;
               case "authorised":
               case "denied":
               case "restricted":
            }
         }
      }
      
      public function isSupported() : Boolean
      {
         if(AppLovinMAX.isSupported && (app.config.os == "ios" || app.config.os == "android"))
         {
            return true;
         }
         return false;
      }
      
      private function onInit(param1:SdkConfiguration) : void
      {
         AppLovinMAXEvents.setRewardedAdLoadedEvent(onRewardedAdLoaded);
         AppLovinMAXEvents.setRewardedAdLoadFailedEvent(onRewardedAdFailedToLoad);
         AppLovinMAXEvents.setRewardedAdDisplayedEvent(onRewardedAdDisplayed);
         AppLovinMAXEvents.setRewardedAdReceivedRewardEvent(onRewardedAdReceivedReward);
         AppLovinMAXEvents.setRewardedAdHiddenEvent(onRewardedAdHidden);
         fetchRewardedAd("default");
      }
      
      private function onRewardedAdLoaded(param1:AdEventInfo) : void
      {
      }
      
      private function onRewardedAdFailedToLoad(param1:AdEventInfo) : void
      {
         fetchRewardedAd(latestRequestedType);
      }
      
      private function onRewardedAdDisplayed(param1:AdEventInfo) : void
      {
         if(_cb != null)
         {
            _cb("success","ironsource",latestRequestedType);
         }
      }
      
      private function onRewardedAdHidden(param1:AdEventInfo) : void
      {
         if(_cb != null)
         {
            _cb("success","ironsource",latestRequestedType);
         }
         fetchRewardedAd(latestRequestedType);
      }
      
      private function onRewardedAdReceivedReward(param1:AdEventInfo, param2:AppLovinMAXReward = null) : void
      {
         if(_cb != null)
         {
            _cb("success","ironsource",latestRequestedType);
            _cb = null;
         }
      }
      
      private function onInterstitialLoaded(param1:AdEventInfo) : void
      {
      }
      
      private function onInterstitialLoadFailed(param1:AdEventInfo) : void
      {
      }
      
      private function onInterstitialDisplayed(param1:AdEventInfo) : void
      {
      }
      
      private function onInterstitialHidden(param1:AdEventInfo) : void
      {
         fetchInterstitialAd();
      }
      
      public function isRewardedAdReady() : Boolean
      {
         if(!this.isSupported())
         {
            return false;
         }
         return AppLovinMAX.isRewardedAdReady(app.config.applovinRewardedAdUnit);
      }
      
      public function fetchRewardedAd(param1:String = "default") : void
      {
         if(!this.isSupported())
         {
            return;
         }
         latestRequestedType = param1;
         AppLovinMAX.loadRewardedAd(app.config.applovinRewardedAdUnit);
      }
      
      public function playRewardedAd(param1:String = "default", param2:Function = null) : Boolean
      {
         if(!this.isSupported())
         {
            return false;
         }
         _cb = param2;
         if(isRewardedAdReady())
         {
            latestRequestedType = param1;
            AppLovinMAX.showRewardedAd(app.config.applovinRewardedAdUnit);
            return true;
         }
         fetchRewardedAd(param1);
         _cb = null;
         return false;
      }
      
      public function isInterstitialAdReady() : Boolean
      {
         if(!this.isSupported())
         {
            return false;
         }
         if(!AppLovinMAX.isInterstitialReady(app.config.applovinInterstitialAdUnit))
         {
            return false;
         }
         return true;
      }
      
      public function fetchInterstitialAd() : void
      {
         if(!this.isSupported())
         {
            return;
         }
         AppLovinMAX.loadInterstitial(app.config.applovinInterstitialAdUnit);
      }
      
      public function playInterstitialAd() : void
      {
         stopInterstitialTimeout();
         if(isInterstitialAdReady())
         {
            app.settingsModel.saveEvent({"kind":"play_interstitial"});
            AppLovinMAX.showInterstitial(app.config.applovinInterstitialAdUnit);
         }
         else
         {
            startInterstitialTimeout();
         }
      }
      
      public function startInterstitialTimeout() : void
      {
         var _loc1_:int = int(app.settingsModel.getSetting("interstitial_timeout"));
         if(_loc1_ <= 0)
         {
            return;
         }
         stopInterstitialTimeout();
         fetchInterstitialAd();
         if(interstitialTween == null)
         {
            interstitialTween = TweenMax.to(this,_loc1_,{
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
   }
}

