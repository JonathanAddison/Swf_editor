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
      
      public function sendRequest(param1:String, param2:Object = null, param3:Function = null, param4:Boolean = true, param5:Boolean = true, param6:Boolean = false) : void
      {
         if(requestExists(param1) > 0)
         {
            return;
         }
         var _loc8_:Object = {
            "app_version":"1.4.2",
            "env":"prod",
            "abtest_env":"prod",
            "os":_conf.os,
            "lang":_app.settingsModel.getSetting("language"),
            "app_id":_app.settingsModel.getSetting("app_id"),
            "abtest_id":_app.settingsModel.getSetting("abtest_id"),
            "appupdate_id":_app.settingsModel.getSetting("appupdate_id"),
            "premium":_app.settingsModel.getSetting("premium")
         };
         var _loc7_:NetworkRequest = new NetworkRequest();
         _app.log("userinfo " + JSON.stringify(_loc8_));
         this.addRequest(param1);
         _loc7_.sendRequest(param1,param2,_loc8_,param3,param4,param5,param6);
      }
      
      private function addRequest(param1:String) : void
      {
         _active_requests.push(param1);
      }
      
      public function removeRequest(param1:String) : void
      {
         var _loc2_:int = requestExists(param1);
         if(_loc2_ > -1)
         {
            _active_requests.splice(_loc2_,1);
         }
      }
      
      private function requestExists(param1:String) : int
      {
         if(_active_requests != null && _active_requests.indexOf(param1) >= 0)
         {
            return _active_requests.indexOf(param1);
         }
         return -1;
      }
      
      public function log(param1:String, param2:Boolean = true) : void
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
      
      public function set url(param1:String) : void
      {
         _url = param1;
      }
      
      public function get app() : App
      {
         return _app;
      }
      
      public function set app(param1:App) : void
      {
         _app = param1;
      }
      
      public function get conf() : Config
      {
         return _conf;
      }
      
      public function set conf(param1:Config) : void
      {
         _conf = param1;
      }
   }
}

