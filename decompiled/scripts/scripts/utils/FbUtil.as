package utils
{
   import com.distriqt.extension.facebook.appevents.AppEvent;
   import com.distriqt.extension.facebook.core.Facebook;
   import com.distriqt.extension.facebook.share.FacebookShare;
   import com.distriqt.extension.facebook.share.events.ShareDialogEvent;
   import com.distriqt.extension.facebook.share.model.ShareLinkContentBuilder;
   
   public class FbUtil
   {
      
      private var app:App;
      
      public function FbUtil()
      {
         super();
         app = App.getInstance();
         try
         {
            if(Facebook.isSupported)
            {
               Facebook.instance.initialise();
               Facebook.instance.setAdvertiserIDCollectionEnabled(true);
               Facebook.instance.setAdvertiserTrackingEnabled(true);
               app.log("Facebook.version " + Facebook.service.version + " ; SDKVersion: " + Facebook.service.getSDKVersion() + " ; nativeVersion: " + Facebook.service.nativeVersion);
            }
         }
         catch(e:Error)
         {
         }
      }
      
      public function logAppEvent(param1:Object) : void
      {
         if(!Facebook.isSupported)
         {
            return;
         }
         var _loc3_:AppEvent = new AppEvent().setEventName(param1.kind);
         for(var _loc2_:String in param1)
         {
            if(_loc2_ != "kind")
            {
               _loc3_.setParameter(_loc2_,param1[_loc2_]);
            }
            if(_loc2_ == "revenue")
            {
               _loc3_.valueToSum = Number(param1[_loc2_]);
            }
         }
         Facebook.instance.appEventsLogger.namespace1::logEvent(_loc3_);
      }
      
      public function shareLink(param1:String, param2:String, param3:String) : void
      {
         var _loc4_:ShareLinkContentBuilder = new ShareLinkContentBuilder();
         _loc4_.setContentUrl(param1);
         this.setupShareEvents();
         FacebookShare.service.shareDialog.namespace2::show(_loc4_.build());
      }
      
      public function onShareCompleted(param1:ShareDialogEvent) : void
      {
         app.log("onShareCompleted");
         this.removeShareEvents();
         app.fbShareFinished(true);
      }
      
      public function onShareCancelled(param1:ShareDialogEvent) : void
      {
         app.log("onShareCancelled");
         this.removeShareEvents();
         app.fbShareFinished(false);
      }
      
      public function onShareError(param1:ShareDialogEvent) : void
      {
         app.log("onShareError");
         this.removeShareEvents();
         app.fbShareFinished(false);
      }
      
      private function setupShareEvents() : void
      {
         FacebookShare.instance.shareDialog.addEventListener("facebook_share_dialog_complete",onShareCompleted);
         FacebookShare.instance.shareDialog.addEventListener("facebook_share_dialog_cancel",onShareCancelled);
         FacebookShare.instance.shareDialog.addEventListener("facebook_share_dialog_error",onShareError);
      }
      
      private function removeShareEvents() : void
      {
         FacebookShare.instance.shareDialog.removeEventListener("facebook_share_dialog_complete",onShareCompleted);
         FacebookShare.instance.shareDialog.removeEventListener("facebook_share_dialog_cancel",onShareCancelled);
         FacebookShare.instance.shareDialog.removeEventListener("facebook_share_dialog_error",onShareError);
      }
   }
}

namespace namespace1 = "com.distriqt.extension.facebook.appevents:AppEventsLogger";
namespace namespace2 = "com.distriqt.extension.facebook.share:ShareDialog";
