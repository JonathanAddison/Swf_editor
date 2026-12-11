package utils
{
   import com.distriqt.extension.application.Application;
   
   public class ApplicationUtil
   {
      
      private var app:App;
      
      public function ApplicationUtil()
      {
         super();
         app = App.getInstance();
         try
         {
            Application.init("043836b073692dcb390727be9737f5da49af7eb9dMGfKc8YpUmfv1MvcTV6vjDXustfN4bGzc2htoWTMiYZvu19TVd/FqB2TDspqkM0YaiN1FgwmeL3rU5I1Zu2q1hnyU8k2HikiiK+PhZvSBBypYBM/aq9u74G/Is5jxteSF0Tju/j9j8DXELo9NGYp+y+Tnast4iJ3zwFbYlfKjnC9sLzBQ616sXbYMKsKvs6feLvkI1pchfiQ/eMCGulz+nNqRTLMPz5OZOGJd68KJilqZIAmXbt2RlqR3ddnlwQErgOt+BOyNbnZJf0Qj64RJqAKju44mXwau++1tI8zF/gfv6H2ilxfTRbLfXoeeP/AgWCut3P/yEyfThQvtde3w==");
            if(Application.isSupported)
            {
               this.printDeviceInfo();
               this.setStatusBar();
            }
            app.log("Application.isSupported:     " + Application.isSupported);
            app.log("Application.service.version: " + Application.service.version);
         }
         catch(e:Error)
         {
            app.log("ApplicationUtil " + e.message);
         }
      }
      
      public function isSupported() : Boolean
      {
         return Application.isSupported;
      }
      
      public function getUniqueIDd() : String
      {
         var _loc1_:String = "";
         if(Application.isSupported)
         {
            _loc1_ = Application.service.device.namespace1::uniqueId();
         }
         return _loc1_;
      }
      
      public function setStatusBar() : void
      {
         if(!Application.isSupported)
         {
            return;
         }
         Application.service.display.namespace2::setStatusBarHidden(true);
         Application.service.setDisplayMode("immersive");
      }
      
      public function statusBarHeight() : Number
      {
         if(app.config.os == "win" || !Application.isSupported)
         {
            return 0;
         }
         return Application.service.display.namespace2::getStatusBarHeight();
      }
      
      public function printDeviceInfo() : void
      {
         if(!Application.isSupported)
         {
            return;
         }
         app.log("DEVICE INFO ============================");
         app.log(" name:         " + Application.service.device.namespace1::name);
         app.log(" brand:        " + Application.service.device.namespace1::brand);
         app.log(" manufacturer: " + Application.service.device.namespace1::manufacturer);
         app.log(" device:       " + Application.service.device.namespace1::device);
         app.log(" model:        " + Application.service.device.namespace1::model);
         app.log(" product:      " + Application.service.device.namespace1::product);
         app.log("OPERATING SYSTEM =======================");
         app.log(" name:         " + Application.service.device.namespace1::os.name);
         app.log(" type:         " + Application.service.device.namespace1::os.type);
         app.log(" version:      " + Application.service.device.namespace1::os.version);
         app.log(" API Level:    " + Application.service.device.namespace1::os.api_level);
         app.log("DISPLAY METRICS ========================");
         app.log("densityDpi:   " + Application.service.device.namespace1::displayMetrics.namespace3::densityDpi);
         app.log("screenHeight: " + Application.service.device.namespace1::displayMetrics.namespace3::screenHeight);
         app.log("screenWidth:  " + Application.service.device.namespace1::displayMetrics.namespace3::screenWidth);
         app.log("xdpi:         " + Application.service.device.namespace1::displayMetrics.namespace3::xdpi);
         app.log("ydpi:         " + Application.service.device.namespace1::displayMetrics.namespace3::ydpi);
      }
      
      public function getUniqueId() : String
      {
         return Application.service.device.namespace1::uniqueId();
      }
   }
}

namespace namespace1 = "com.distriqt.extension.application:Device";
namespace namespace2 = "com.distriqt.extension.application.display:Display";
namespace namespace3 = "com.distriqt.extension.application:DisplayMetrics";
