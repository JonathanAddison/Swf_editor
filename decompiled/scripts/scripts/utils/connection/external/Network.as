package utils.connection.external
{
   public class Network
   {
      
      private static var instance:Network;
      
      private var _url:String;
      
      private var _url_payments:String;
      
      private var _app:App;
      
      private var _conf:Config;
      
      private var _active_requests:Array;
      
      public function Network()
      {
         super();
         _app = App.getInstance();
         _conf = Config.getInstance();
         _url = _conf.url + "/";
         _url_payments = _conf.url_payments + "/";
         _active_requests = [];
      }
      
      public static function getInstance() : Network
      {
         if(instance == null)
         {
            instance = new Network();
         }
         return instance;
      }
      
      public function sendRequest(path:String, data:Object = null, cb:Function = null, showLoader:Boolean = true, showError:Boolean = true, isPayment:Boolean = false) : void
      {
         if(requestExists(path) > 0)
         {
            return;
         }
         var userinfo:Object = {
            "app_version":"1.6.0",
            "env":"prod",
            "abtest_env":"prod",
            "os":_conf.os,
            "lang":_app.settingsModel.getSetting("language"),
            "app_id":_app.settingsModel.getSetting("app_id"),
            "abtest_id":_app.settingsModel.getSetting("abtest_id"),
            "appupdate_id":_app.settingsModel.getSetting("appupdate_id"),
            "premium":_app.settingsModel.getSetting("premium")
         };
         var nwReq:NetworkRequest = new NetworkRequest();
         _app.log("userinfo " + JSON.stringify(userinfo));
         this.addRequest(path);
         nwReq.sendRequest(path,data,userinfo,cb,showLoader,showError,isPayment);
      }
      
      private function addRequest(reqName:String) : void
      {
         _active_requests.push(reqName);
      }
      
      public function removeRequest(reqName:String) : void
      {
         var index:int = requestExists(reqName);
         if(index > -1)
         {
            _active_requests.splice(index,1);
         }
      }
      
      private function requestExists(reqName:String) : int
      {
         if(_active_requests != null && _active_requests.indexOf(reqName) >= 0)
         {
            return _active_requests.indexOf(reqName);
         }
         return -1;
      }
      
      public function log(message:String, log:Boolean = true) : void
      {
      }
      
      public function get url_payments() : String
      {
         return _url_payments;
      }
      
      public function get url() : String
      {
         return _url;
      }
      
      public function set url(value:String) : void
      {
         _url = value;
      }
      
      public function get app() : App
      {
         return _app;
      }
      
      public function set app(value:App) : void
      {
         _app = value;
      }
      
      public function get conf() : Config
      {
         return _conf;
      }
      
      public function set conf(value:Config) : void
      {
         _conf = value;
      }
   }
}

