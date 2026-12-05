package starling.assets
{
   import flash.events.ErrorEvent;
   import flash.events.HTTPStatusEvent;
   import flash.events.ProgressEvent;
   import flash.net.URLLoader;
   import flash.net.URLRequest;
   import flash.utils.Dictionary;
   import starling.utils.execute;
   
   public class DataLoader
   {
      
      private static const HTTP_RESPONSE_STATUS:String = "httpResponseStatus";
      
      private var _urlLoaders:Dictionary;
      
      public function DataLoader()
      {
         super();
         _urlLoaders = new Dictionary(true);
      }
      
      private static function getHttpHeader(headers:Array, headerName:String) : String
      {
         if(headers)
         {
            for each(var header:Object in headers)
            {
               if(header.name == headerName)
               {
                  return header.value;
               }
            }
         }
         return null;
      }
      
      public function load(url:String, onComplete:Function, onError:Function, onProgress:Function = null) : void
      {
         var message:String;
         var onHttpResponseStatus:* = function(event:HTTPStatusEvent):void
         {
            httpStatus = event.status;
            mimeType = getHttpHeader(event["responseHeaders"],"Content-Type");
         };
         var onLoadError:* = function(event:ErrorEvent):void
         {
            cleanup();
            message = event.type + " - " + event.text;
            execute(onError,message);
         };
         var onLoadProgress:* = function(event:ProgressEvent):void
         {
            if(onProgress != null && event.bytesTotal > 0)
            {
               onProgress(event.bytesLoaded / event.bytesTotal);
            }
         };
         var onLoadComplete:* = function(event:Object):void
         {
            cleanup();
            if(httpStatus < 400)
            {
               execute(onComplete,loader.data,mimeType);
            }
            else
            {
               execute(onError,"Unexpected HTTP status \'" + httpStatus + "\'. URL: " + request.url,httpStatus);
            }
         };
         var cleanup:* = function():void
         {
            loader.removeEventListener("ioError",onLoadError);
            loader.removeEventListener("securityError",onLoadError);
            loader.removeEventListener("httpResponseStatus",onHttpResponseStatus);
            loader.removeEventListener("progress",onLoadProgress);
            loader.removeEventListener("complete",onLoadComplete);
            delete _urlLoaders[loader];
         };
         var mimeType:String = null;
         var httpStatus:int = 0;
         var request:URLRequest = new URLRequest(url);
         var loader:URLLoader = new URLLoader();
         loader.dataFormat = "binary";
         loader.addEventListener("ioError",onLoadError);
         loader.addEventListener("securityError",onLoadError);
         loader.addEventListener("httpResponseStatus",onHttpResponseStatus);
         loader.addEventListener("progress",onLoadProgress);
         loader.addEventListener("complete",onLoadComplete);
         loader.load(request);
         _urlLoaders[loader] = true;
      }
      
      public function close() : void
      {
         for(var loader in _urlLoaders)
         {
            try
            {
               loader.close();
            }
            catch(e:Error)
            {
            }
         }
         _urlLoaders = new Dictionary(true);
      }
   }
}

