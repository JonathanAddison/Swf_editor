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
            trace(e);
         }
      }
      
      public function updateTrackingFlags() : void
      {
         var trackingEnabled:Boolean = true;
         Facebook.instance.setAdvertiserIDCollectionEnabled(trackingEnabled);
         Facebook.instance.setAdvertiserTrackingEnabled(trackingEnabled);
      }
      
      public function logAppEvent(payload:Object) : void
      {
         if(!Facebook.isSupported)
         {
            return;
         }
         var event:AppEvent = new AppEvent().setEventName(payload.kind);
         for(var i:String in payload)
         {
            if(i != "kind")
            {
               event.setParameter(i,payload[i]);
            }
            if(i == "revenue")
            {
               event.valueToSum = Number(payload[i]);
            }
         }
         Facebook.instance.appEventsLogger.namespace1::logEvent(event);
      }
      
      public function shareLink(link:String, title:String, description:String) : void
      {
         var builder:ShareLinkContentBuilder = new ShareLinkContentBuilder();
         builder.setContentUrl(link);
         this.setupShareEvents();
         FacebookShare.service.shareDialog.namespace2::show(builder.build());
      }
      
      public function onShareCompleted(event:ShareDialogEvent) : void
      {
         app.log("onShareCompleted");
         this.removeShareEvents();
         app.fbShareFinished(true);
      }
      
      public function onShareCancelled(event:ShareDialogEvent) : void
      {
         app.log("onShareCancelled");
         this.removeShareEvents();
         app.fbShareFinished(false);
      }
      
      public function onShareError(event:ShareDialogEvent) : void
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
