package utils
{
   import com.distriqt.extension.networkinfo.NetworkInfo;
   import com.distriqt.extension.networkinfo.events.NetworkInfoEvent;
   import starling.display.Sprite;
   
   public class NetworkUtil extends Sprite
   {
      
      public static const NETWORK_CHANGED:String = "networkHasChanged";
      
      public function NetworkUtil()
      {
         super();
         if(NetworkInfo.isSupported)
         {
            NetworkInfo.networkInfo.addEventListener("networkChange",onNetworkChanged);
         }
      }
      
      private function onNetworkChanged(evt:NetworkInfoEvent) : void
      {
         trace("isReachable=" + NetworkInfo.networkInfo.isReachable());
         trace("isWWAN=" + NetworkInfo.networkInfo.isWWAN());
         this.dispatchEventWith("networkHasChanged",false,{
            "isReachable":NetworkInfo.networkInfo.isReachable(),
            "isWWAN":NetworkInfo.networkInfo.isWWAN()
         });
      }
      
      public function getCarrierName() : String
      {
         if(!NetworkInfo.isSupported)
         {
            return "";
         }
         return NetworkInfo.service.telephony.namespace1::getNetworkOperatorName();
      }
      
      public function isReachable() : Boolean
      {
         if(!NetworkInfo.isSupported)
         {
            return false;
         }
         return NetworkInfo.networkInfo.isReachable();
      }
      
      public function isWWAN() : Boolean
      {
         if(!NetworkInfo.isSupported)
         {
            return false;
         }
         return NetworkInfo.networkInfo.isWWAN();
      }
   }
}

namespace namespace1 = "com.distriqt.extension.networkinfo.telephony:Telephony";
