package utils
{
   import com.distriqt.extension.pushnotifications.PushNotifications;
   import com.distriqt.extension.pushnotifications.Service;
   import com.distriqt.extension.pushnotifications.builders.ChannelBuilder;
   import com.distriqt.extension.pushnotifications.events.AuthorisationEvent;
   import com.distriqt.extension.pushnotifications.events.PushNotificationEvent;
   import com.distriqt.extension.pushnotifications.events.PushNotificationGroupEvent;
   import com.distriqt.extension.pushnotifications.events.RegistrationEvent;
   
   public class PushService
   {
      
      private var app:App;
      
      public function PushService()
      {
         super();
         app = App.getInstance();
         init();
      }
      
      private function init() : void
      {
         var _loc1_:String = null;
         var _loc2_:Service = null;
         try
         {
            PushNotifications.init();
            app.log("Push Supported: " + PushNotifications.isSupported);
            app.log("Push Version:   " + PushNotifications.service.version);
            if(PushNotifications.isSupported)
            {
               PushNotifications.service.addEventListener("registration:register:success",onRegisterSuccess);
               PushNotifications.service.addEventListener("registration:register:failed",onRegisterFailed);
               PushNotifications.service.addEventListener("registration:unregistered",onUnregisteredSuccess);
               PushNotifications.service.addEventListener("pushnotification:notification",onNotification);
               PushNotifications.service.addEventListener("pushnotification:notification:selected",onNotificationSelected);
               PushNotifications.service.addEventListener("pushnotification:action",onNotificationAction);
               PushNotifications.service.addEventListener("pushnotification:group:selected",onGroupSelected);
               PushNotifications.service.addEventListener("registration:error",onError);
               PushNotifications.service.addEventListener("registration:changed",onRegistrationChanged);
               PushNotifications.service.addEventListener("authorisation:changed",onAuthorisationChanged);
               _loc1_ = "default";
               _loc2_ = new Service(_loc1_);
               _loc2_.serviceId = "952442948769";
               _loc2_.sandboxMode = false;
               _loc2_.channels.push(new ChannelBuilder().setId("defaultChanel").setName("Default Channel").build());
               PushNotifications.service.setup(_loc2_);
               app.log("Push Supported: " + PushNotifications.isSupported);
               app.log("Push Version:   " + PushNotifications.service.version);
               app.log("Push token:   " + PushNotifications.service.getDeviceToken());
               if(!String(app.settingsModel.getSetting("push_id")))
               {
                  app.settingsModel.savePushId(PushNotifications.service.getDeviceToken());
               }
            }
            else
            {
               app.log("Push not supported");
            }
         }
         catch(e:Error)
         {
            app.log("Push init err " + e);
         }
      }
      
      public function checkAuth() : void
      {
         app.log("push checkAuth() " + this.isSupported());
         if(!this.isSupported())
         {
            return;
         }
         switch(PushNotifications.service.authorisationStatus())
         {
            case "authorised":
               PushNotifications.service.register();
               break;
            case "not_determined":
               PushNotifications.service.requestAuthorisation();
               break;
            case "denied":
         }
      }
      
      public function isSupported() : Boolean
      {
         return PushNotifications.isSupported;
      }
      
      public function authStatus() : String
      {
         return PushNotifications.service.authorisationStatus();
      }
      
      private function onAuthorisationChanged(param1:AuthorisationEvent) : void
      {
         app.log("push onAuthorisationChanged");
         this.checkAuth();
      }
      
      private function onRegistrationChanged(param1:RegistrationEvent) : void
      {
         app.log("push onRegistrationChanged");
         app.settingsModel.savePushId(param1.data);
      }
      
      private function onRegisterSuccess(param1:RegistrationEvent) : void
      {
         app.log("Push registration succeeded with reg ID: " + param1.data);
         app.settingsModel.savePushId(param1.data);
         app.notificationsModel.checkAuth();
      }
      
      private function onRegisterFailed(param1:RegistrationEvent) : void
      {
         app.log("Push registration failed");
      }
      
      private function onUnregisteredSuccess(param1:RegistrationEvent) : void
      {
         app.log("Push unregistration succeeded");
         app.settingsModel.setSetting("push_id","");
      }
      
      private function onNotification(param1:PushNotificationEvent) : void
      {
         app.log("Push Remote notification received!");
         app.log("Notification: [" + param1.type + "] state=" + param1.applicationState + " startup=" + param1.startup);
         app.log(param1.payload);
      }
      
      private function onNotificationSelected(param1:PushNotificationEvent) : void
      {
         app.log("Selected: [" + param1.type + "] identifier=" + param1.identifier + " state=" + param1.applicationState + " startup=" + param1.startup);
         app.log(param1.payload);
      }
      
      private function onNotificationAction(param1:PushNotificationEvent) : void
      {
         app.log("Action: [" + param1.type + "] identifier=" + param1.identifier + " state=" + param1.applicationState + " startup=" + param1.startup);
         app.log(param1.payload);
      }
      
      private function onGroupSelected(param1:PushNotificationGroupEvent) : void
      {
         app.log("Group Selected: [" + param1.type + "] groupKey=" + param1.groupKey + " state=" + param1.applicationState + " startup=" + param1.startup);
         for each(var _loc2_:String in param1.payloads)
         {
            app.log("PAYLOAD: " + _loc2_);
         }
      }
      
      private function onError(param1:RegistrationEvent) : void
      {
         app.log("Push ERROR::" + param1.data);
      }
   }
}

