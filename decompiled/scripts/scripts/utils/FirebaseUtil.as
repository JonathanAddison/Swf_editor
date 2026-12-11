package utils
{
   import com.distriqt.extension.firebase.Firebase;
   import com.distriqt.extension.firebase.analytics.EventObject;
   
   public class FirebaseUtil
   {
      
      private var app:App;
      
      public function FirebaseUtil()
      {
         var _loc1_:Boolean = false;
         super();
         app = App.getInstance();
         try
         {
            Firebase.init("043836b073692dcb390727be9737f5da49af7eb9dMGfKc8YpUmfv1MvcTV6vjDXustfN4bGzc2htoWTMiYZvu19TVd/FqB2TDspqkM0YaiN1FgwmeL3rU5I1Zu2q1hnyU8k2HikiiK+PhZvSBBypYBM/aq9u74G/Is5jxteSF0Tju/j9j8DXELo9NGYp+y+Tnast4iJ3zwFbYlfKjnC9sLzBQ616sXbYMKsKvs6feLvkI1pchfiQ/eMCGulz+nNqRTLMPz5OZOGJd68KJilqZIAmXbt2RlqR3ddnlwQErgOt+BOyNbnZJf0Qj64RJqAKju44mXwau++1tI8zF/gfv6H2ilxfTRbLfXoeeP/AgWCut3P/yEyfThQvtde3w==");
            if(Firebase.isSupported)
            {
               _loc1_ = Boolean(Firebase.service.initialiseApp());
               if(!_loc1_)
               {
                  app.log("FirebaseUtil: Error loading config file");
                  return;
               }
               Firebase.service.analytics.namespace1::setUserID(String(app.settingsModel.getSetting("app_id")));
            }
            else
            {
               app.log("FirebaseUtil: not supported");
            }
         }
         catch(e:Error)
         {
            app.log("FirebaseUtil: Error init " + e);
         }
      }
      
      public function trackEvent(param1:String, param2:Object = null) : void
      {
         var _loc3_:EventObject = new EventObject();
         _loc3_.name = "add_to_cart";
         if(param2 != null)
         {
            if(param1 == "purchase" || param1 == "purchase_specialoffer")
            {
               _loc3_.params["price"] = param2.revenue;
               _loc3_.params["currency"] = "EUR";
            }
         }
         Firebase.service.analytics.namespace1::logEvent(_loc3_);
      }
   }
}

namespace namespace1 = "com.distriqt.extension.firebase.analytics:FirebaseAnalytics";
