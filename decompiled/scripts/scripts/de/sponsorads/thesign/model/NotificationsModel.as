package de.sponsorads.thesign.model
{
   import com.distriqt.extension.notifications.Notifications;
   import com.distriqt.extension.notifications.Service;
   import com.distriqt.extension.notifications.builders.ActionBuilder;
   import com.distriqt.extension.notifications.builders.CategoryBuilder;
   import com.distriqt.extension.notifications.builders.ChannelBuilder;
   import com.distriqt.extension.notifications.builders.NotificationBuilder;
   import com.distriqt.extension.notifications.events.AuthorisationEvent;
   import com.distriqt.extension.notifications.events.NotificationEvent;
   import com.distriqt.extension.notifications.events.NotificationGroupEvent;
   import flash.globalization.DateTimeFormatter;
   
   public class NotificationsModel extends MainModel
   {
      
      public static const UPDATE:String = "modelWasUpdated";
      
      public static const INIT:String = "modelWasInitiated";
      
      private var push_texts:Array;
      
      public function NotificationsModel()
      {
         super();
         app.db.query("SELECT * FROM push_texts",init);
      }
      
      private function init(param1:Array = null) : void
      {
         var _loc2_:Service = null;
         this.push_texts = param1;
         if(app.config.os != "win")
         {
            try
            {
               Notifications.init();
               if(Notifications.isSupported)
               {
                  Notifications.service.addEventListener("authorisation:changed",onAuthorisationChanged);
                  Notifications.service.addEventListener("notification:notification",onNotification);
                  Notifications.service.addEventListener("notification:notification:selected",onNotification);
                  Notifications.service.addEventListener("notification:action",onActionHandler);
                  Notifications.service.addEventListener("notification:group:selected",onGroupSelected);
                  _loc2_ = new Service();
                  _loc2_.channels.push(new ChannelBuilder().setId("defaultChanel").setName("Default Channel").build());
                  _loc2_.enableNotificationsWhenActive = false;
                  _loc2_.categories.push(new CategoryBuilder().setIdentifier("DECISION").addAction(new ActionBuilder().setTitle("Antworten").setIdentifier("ANSWER_IDENTIFIER").setIcon("ic_stat_favorite").build()).build());
                  Notifications.service.setup(_loc2_);
               }
               app.log("Notifications.isSupported:     " + Notifications.isSupported);
               app.log("Notifications.service.version: " + Notifications.service.version);
            }
            catch(e:Error)
            {
            }
         }
         dispatchEventWith("modelWasInitiated");
      }
      
      public function isSupported() : Boolean
      {
         return Notifications.isSupported;
      }
      
      public function authStatus() : String
      {
         return Notifications.service.authorisationStatus();
      }
      
      public function checkAuth() : void
      {
         if(!this.isSupported())
         {
            return;
         }
         switch(Notifications.service.authorisationStatus())
         {
            case "authorised":
               Notifications.service.register();
               break;
            case "not_determined":
               Notifications.service.requestAuthorisation();
               break;
            case "denied":
         }
      }
      
      public function sendNotification(param1:int = -1, param2:String = "", param3:String = "", param4:String = "", param5:Object = null, param6:String = null, param7:Number = 0, param8:Boolean = false) : void
      {
         if(!this.isSupported())
         {
            app.log("sendNotification not supported");
            return;
         }
         if(param2 == "")
         {
            param2 = app.langModel.getLang("TheSign");
         }
         app.log("sendNotification (" + param1 + ") " + param2 + " delay: " + param7 + " category " + param6 + " ; " + param3 + " ; " + param4);
         if(param3.length == 0 || param4.length == 0)
         {
            return;
         }
         var _loc9_:NotificationBuilder = new NotificationBuilder();
         _loc9_.setAlert(param2).setTitle(param3).setBody(param4).setIcon("ic_stat_favorite").setLargeIcon("ic_stat_favorite");
         if(param1 > -1)
         {
            _loc9_.setId(param1);
         }
         if(param6 != null)
         {
            _loc9_.setCategory(param6);
         }
         if(param5 != null)
         {
            _loc9_.setPayload(JSON.stringify(param5));
         }
         _loc9_.setDelay(param7);
         if(param8)
         {
            _loc9_.setRepeatInterval(2);
         }
         Notifications.service.notify(_loc9_.build());
      }
      
      private function getPushTexts() : Array
      {
         var _loc2_:int = 0;
         var _loc3_:Object = app.gamecategoriesModel.getActiveCategory();
         var _loc1_:Array = [];
         _loc2_ = 0;
         while(_loc2_ < this.push_texts.length)
         {
            if(this.push_texts[_loc2_].gamecategory_id <= 0 || _loc3_ != null && this.push_texts[_loc2_].gamecategory_id == _loc3_.id)
            {
               _loc1_.push(this.push_texts[_loc2_]);
            }
            _loc2_++;
         }
         _loc1_.sort(sortTextsToSend);
         return _loc1_;
      }
      
      public function sortTextsToSend(param1:*, param2:*) : Number
      {
         if(param1["gamecategory_id"] > 0)
         {
            return 1;
         }
         if(param2["gamecategory_id"] > 0)
         {
            return -1;
         }
         if(Math.random() < 0.5)
         {
            return -1;
         }
         return 1;
      }
      
      public function setupNotifications() : void
      {
         var _loc4_:String = null;
         var _loc3_:int = 0;
         var _loc5_:String = null;
         var _loc13_:String = null;
         var _loc9_:int = 0;
         var _loc10_:Date = null;
         if(!this.isSupported())
         {
            app.log("sendNotification not supported");
            return;
         }
         var _loc1_:String = String(app.settingsModel.getSetting("push_auth"));
         var _loc12_:String = String(app.settingsModel.getSetting("push_id"));
         if(_loc1_ == "denied" || _loc12_ == null || _loc12_ == "")
         {
            return;
         }
         var _loc7_:Array = this.getPushTexts();
         var _loc2_:Date = new Date();
         var _loc6_:Number = _loc2_.time;
         var _loc11_:DateTimeFormatter = new DateTimeFormatter("de_DE");
         _loc11_.setDateTimePattern("yyyy/MM/dd");
         _loc4_ = _loc11_.format(_loc2_);
         var _loc8_:Array = [];
         _loc3_ = 0;
         while(_loc3_ < _loc7_.length)
         {
            if(_loc7_[_loc3_].target_time != null && _loc7_[_loc3_].target_time != "")
            {
               if(_loc8_.indexOf(_loc7_[_loc3_].target_time) < 0)
               {
                  _loc10_ = new Date();
                  _loc10_.setTime(Date.parse(_loc4_ + " " + _loc7_[_loc3_].target_time));
                  _loc9_ = _loc10_.valueOf() - _loc6_.valueOf();
                  if(_loc9_ > 0)
                  {
                     _loc8_.push(_loc7_[_loc3_].target_time);
                     _loc9_ = Math.round(_loc9_ / 1000);
                     _loc5_ = app.langModel.getLang(_loc7_[_loc3_].title_token);
                     _loc13_ = app.langModel.getLang(_loc7_[_loc3_].text_token);
                     this.sendNotification(_loc7_[_loc3_].id,_loc5_,_loc5_,_loc13_,{
                        "id":_loc7_[_loc3_].id,
                        "text_token":_loc7_[_loc3_].text_token
                     },null,_loc9_,false);
                     _loc7_.splice(_loc3_,1);
                  }
               }
            }
            _loc3_++;
         }
         _loc3_ = 0;
         while(_loc3_ < _loc7_.length)
         {
            if(_loc7_[_loc3_].time_intervall != null && _loc7_[_loc3_].time_intervall != "")
            {
               _loc7_[_loc3_].time_intervall = _loc7_[_loc3_].time_intervall.replace(",",".");
               if(_loc8_.indexOf(_loc7_[_loc3_].time_intervall) < 0)
               {
                  _loc8_.push(_loc7_[_loc3_].time_intervall);
                  _loc9_ = Math.round(Number(_loc7_[_loc3_].time_intervall) * 60 * 60);
                  if(_loc9_ > 0)
                  {
                     _loc5_ = app.langModel.getLang(_loc7_[_loc3_].title_token);
                     _loc13_ = app.langModel.getLang(_loc7_[_loc3_].text_token);
                     this.sendNotification(_loc7_[_loc3_].id,_loc5_,_loc5_,_loc13_,{
                        "id":_loc7_[_loc3_].id,
                        "text_token":_loc7_[_loc3_].text_token
                     },null,_loc9_,false);
                  }
               }
            }
            _loc3_++;
         }
      }
      
      public function cancelNotifications() : void
      {
         if(!this.isSupported())
         {
            return;
         }
         Notifications.service.cancelAll();
      }
      
      public function cancelNotification(param1:int) : void
      {
         if(!this.isSupported())
         {
            return;
         }
         Notifications.service.cancel(param1);
      }
      
      private function onAuthorisationChanged(param1:AuthorisationEvent) : void
      {
         app.log("onAuthorisationChanged: [" + param1.type + "] state=" + param1.status);
         if(param1.status == "authorised")
         {
            this.app.settingsModel.setSetting("push_auth","authorized");
            if(app.nodesModel != null && app.config.os == "ios")
            {
            }
         }
         else
         {
            this.app.settingsModel.setSetting("push_auth","denied");
            cancelNotifications();
         }
      }
      
      private function onNotification(param1:NotificationEvent) : void
      {
         var _loc2_:Object = null;
         if(param1.type == "notification:notification:selected")
         {
            _loc2_ = JSON.parse(param1.payload);
            _loc2_.kind = "notification_clicked";
            app.settingsModel.saveEvent(_loc2_);
         }
      }
      
      private function onActionHandler(param1:NotificationEvent) : void
      {
      }
      
      private function onGroupSelected(param1:NotificationGroupEvent) : void
      {
         for each(var _loc2_:String in param1.payloads)
         {
         }
      }
      
      public function softDispose() : void
      {
         if(Notifications.isSupported)
         {
            Notifications.service.removeEventListener("authorisation:changed",onAuthorisationChanged);
            Notifications.service.removeEventListener("notification:notification",onNotification);
            Notifications.service.removeEventListener("notification:notification:selected",onNotification);
            Notifications.service.removeEventListener("notification:action",onActionHandler);
            Notifications.service.removeEventListener("notification:group:selected",onGroupSelected);
         }
      }
   }
}

