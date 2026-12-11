package utils.ads
{
   public class AdvertAds
   {
      
      private var applovinAds:ApplovinAds;
      
      public function AdvertAds()
      {
         super();
         applovinAds = new ApplovinAds();
      }
      
      public function updateAdunits() : void
      {
      }
      
      public function isAdReady(param1:String) : Boolean
      {
         if(applovinAds != null)
         {
            return applovinAds.isRewardedAdReady();
         }
         return false;
      }
      
      public function playRewardedVideo(param1:String = "default", param2:Function = null) : void
      {
         applovinAds.playRewardedAd(param1,param2);
      }
      
      public function fetchBanner(param1:Function = null, param2:Function = null) : void
      {
      }
      
      public function showBanner() : void
      {
      }
      
      public function startInterstitialTimeout() : void
      {
         if(applovinAds != null)
         {
            applovinAds.startInterstitialTimeout();
         }
      }
      
      public function stopInterstitialTimeout() : void
      {
         if(applovinAds != null)
         {
            applovinAds.stopInterstitialTimeout();
         }
      }
   }
}

