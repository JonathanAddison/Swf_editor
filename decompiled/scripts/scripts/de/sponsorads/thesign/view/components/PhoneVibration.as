package de.sponsorads.thesign.view.components
{
   import flash.errors.IllegalOperationError;
   import flash.utils.clearInterval;
   import flash.utils.setInterval;
   
   public class PhoneVibration
   {
      
      private static var _instance:PhoneVibration;
      
      private static var _interval:uint = 0;
      
      private var _vbrDuration:Number;
      
      private var _pauseDuration:Number;
      
      private var _vibCount:int = 0;
      
      private var _vibMax:int = 15;
      
      public function PhoneVibration(param1:SingletonEnforcer)
      {
         super();
         if(!param1)
         {
            throw new IllegalOperationError("Singleton access error");
         }
      }
      
      public static function get instance() : PhoneVibration
      {
         if(!_instance)
         {
            _instance = new PhoneVibration(new SingletonEnforcer());
         }
         return _instance;
      }
      
      public function startVibration(param1:Number = 1.5, param2:Number = 3300) : void
      {
         if(_interval == 0)
         {
            _vibCount = 0;
            _vbrDuration = param1;
            _pauseDuration = param2;
            vibratePhone();
            _interval = setInterval(vibratePhone,_pauseDuration);
         }
      }
      
      private function vibratePhone() : void
      {
         _vibCount = _vibCount + 1;
         if(_vibCount > _vibMax)
         {
            stopVibration();
         }
      }
      
      public function stopVibration() : void
      {
         if(_interval)
         {
            clearInterval(_interval);
            _interval = 0;
         }
      }
   }
}

class SingletonEnforcer
{
   
   public function SingletonEnforcer()
   {
      super();
   }
}
