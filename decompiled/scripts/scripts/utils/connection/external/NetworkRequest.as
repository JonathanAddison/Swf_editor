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
      
      public function sendRequest(path:String, data:Object = null, userinfo:Object = null, cb:Function = null, showLoader:Boolean = false, showError:Boolean = true, isPayment:Boolean = false) : void
      {
         var urlvars:URLVariables = null;
         _path = path;
         _showError = showError;
         _showLoader = showLoader;
         _isPayment = isPayment;
         if(isPayment)
         {
            _url = _nw.url_payments + path;
         }
         else
         {
            _url = _nw.url + path;
         }
         if(_showLoader)
         {
            _nw.app.startLoading();
         }
         _loader = new URLLoader();
         _request = new URLRequest(_url);
         _request.idleTimeout = 120000;
         _callback = cb;
         _nw.log("request path " + _url);
         _nw.log("SEND info: " + JSON.stringify(userinfo),false);
         _nw.log("SEND data: " + JSON.stringify(data),false);
         _request.method = "POST";
         urlvars = new URLVariables();
         urlvars.userdata = JSON.stringify(userinfo);
         if(data != null)
         {
            urlvars.data = JSON.stringify(data);
         }
         _request.data = urlvars;
         _loader.addEventListener("complete",onReceiveAnswer);
         _loader.addEventListener("ioError",onIOError);
         _loader.addEventListener("securityError",onSecurityError);
         _loader.addEventListener("httpResponseStatus",onHTTPStatus);
         _loader.load(_request);
      }
      
      private function onHTTPStatus(evt:HTTPStatusEvent) : void
      {
      }
      
      private function onIOError(evt:IOErrorEvent) : void
      {
         _nw.log("onIOError: " + evt + " Msg: " + evt.text);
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
      
      private function onSecurityError(evt:SecurityErrorEvent) : void
      {
         _nw.log("onSecurityError: " + evt + " Msg: " + evt.text);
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
      
      private function onReceiveAnswer(evt:Event) : void
      {
         var result:Object = null;
         var data:String = null;
         _nw.log("onReceiveAnswer");
         _loader.removeEventListener("complete",onReceiveAnswer);
         _loader.removeEventListener("ioError",onIOError);
         _loader.removeEventListener("securityError",onSecurityError);
         _nw.removeRequest(_path);
         try
         {
            data = evt.target.data;
            result = JSON.parse(data);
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
            if(result["success"] != true)
            {
               if(result["message"] != false && _showError)
               {
                  _nw.app.showPopup(_nw.app.langModel.getLang(result["message"]));
               }
               if(_showLoader)
               {
                  _nw.app.stopLoading();
               }
            }
            if(_callback != null && (result["success"] == false && _showError == false || result["success"] == true))
            {
               _callback(result);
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

