package utils.connection.external
{
   import flash.events.Event;
   import flash.events.HTTPStatusEvent;
   import flash.events.IOErrorEvent;
   import flash.events.SecurityErrorEvent;
   import flash.net.URLLoader;
   import flash.net.URLRequest;
   import flash.net.URLVariables;
   
   public class NetworkRequest
   {
      
      private var _nw:Network;
      
      private var _loader:URLLoader;
      
      private var _request:URLRequest;
      
      private var _callback:Function;
      
      private var _showError:Boolean = true;
      
      private var _showLoader:Boolean = false;
      
      private var _isPayment:Boolean = false;
      
      private var _path:String;
      
      private var _url:String;
      
      public function NetworkRequest()
      {
         super();
         _nw = Network.getInstance();
      }
      
      public function sendRequest(param1:String, param2:Object = null, param3:Object = null, param4:Function = null, param5:Boolean = false, param6:Boolean = true, param7:Boolean = false) : void
      {
         var _loc8_:URLVariables = null;
         _path = param1;
         _showError = param6;
         _showLoader = param5;
         _isPayment = param7;
         if(param7)
         {
            _url = _nw.url_payments + param1;
         }
         else
         {
            _url = _nw.url + param1;
         }
         if(_showLoader)
         {
            _nw.app.startLoading();
         }
         _loader = new URLLoader();
         _request = new URLRequest(_url);
         _request.idleTimeout = 120000;
         _callback = param4;
         _nw.log("request path " + _url);
         _nw.log("SEND info: " + JSON.stringify(param3),false);
         _nw.log("SEND data: " + JSON.stringify(param2),false);
         _request.method = "POST";
         _loc8_ = new URLVariables();
         _loc8_.userdata = JSON.stringify(param3);
         if(param2 != null)
         {
            _loc8_.data = JSON.stringify(param2);
         }
         _request.data = _loc8_;
         _loader.addEventListener("complete",onReceiveAnswer);
         _loader.addEventListener("ioError",onIOError);
         _loader.addEventListener("securityError",onSecurityError);
         _loader.addEventListener("httpResponseStatus",onHTTPStatus);
         _loader.load(_request);
      }
      
      private function onHTTPStatus(param1:HTTPStatusEvent) : void
      {
      }
      
      private function onIOError(param1:IOErrorEvent) : void
      {
         _nw.log("onIOError: " + param1 + " Msg: " + param1.text);
         _loader.removeEventListener("complete",onReceiveAnswer);
         _loader.removeEventListener("ioError",onIOError);
         _loader.removeEventListener("securityError",onSecurityError);
         _nw.removeRequest(_path);
         if(_showError)
         {
            _nw.app.showPopup(_nw.app.langModel.getLang("con_error_1571") + " (1571)");
            if(_showLoader)
            {
               _nw.app.stopLoading();
            }
         }
         else if(_callback != null)
         {
            _callback({"con_error":1571});
         }
      }
      
      private function onSecurityError(param1:SecurityErrorEvent) : void
      {
         _nw.log("onSecurityError: " + param1 + " Msg: " + param1.text);
         _loader.removeEventListener("complete",onReceiveAnswer);
         _loader.removeEventListener("ioError",onIOError);
         _loader.removeEventListener("securityError",onSecurityError);
         _nw.removeRequest(_path);
         if(_showError)
         {
            _nw.app.showPopup(_nw.app.langModel.getLang("con_error_1571") + " (1561)");
            if(_showLoader)
            {
               _nw.app.stopLoading();
            }
         }
         else if(_callback != null)
         {
            _callback({"con_error":1561});
         }
      }
      
      private function onReceiveAnswer(param1:Event) : void
      {
         var _loc2_:Object = null;
         var _loc3_:String = null;
         _nw.log("onReceiveAnswer");
         _loader.removeEventListener("complete",onReceiveAnswer);
         _loader.removeEventListener("ioError",onIOError);
         _loader.removeEventListener("securityError",onSecurityError);
         _nw.removeRequest(_path);
         try
         {
            _loc3_ = param1.target.data;
            _loc2_ = JSON.parse(_loc3_);
         }
         catch(evt:SyntaxError)
         {
            if(_showError)
            {
               _nw.app.showPopup(_nw.app.langModel.getLang("con_error_1571") + " (1521)");
               if(_showLoader)
               {
                  _nw.app.stopLoading();
               }
            }
            else if(_callback != null)
            {
               _callback({"con_error":1521});
            }
            return;
         }
         try
         {
            if(_loc2_["success"] != true)
            {
               if(_loc2_["message"] != false && _showError)
               {
                  _nw.app.showPopup(_nw.app.langModel.getLang(_loc2_["message"]));
               }
               if(_showLoader)
               {
                  _nw.app.stopLoading();
               }
            }
            if(_callback != null && (_loc2_["success"] == false && _showError == false || _loc2_["success"] == true))
            {
               _callback(_loc2_);
            }
         }
         catch(evt:TypeError)
         {
            if(_showError)
            {
               _nw.app.showPopup(_nw.app.langModel.getLang("con_error_1571") + " (1551)");
               if(_showLoader)
               {
                  _nw.app.stopLoading();
               }
            }
            else if(_callback != null)
            {
               _callback({"con_error":1551});
            }
            _nw.log("1551 -> " + evt.message);
            return;
         }
      }
   }
}

