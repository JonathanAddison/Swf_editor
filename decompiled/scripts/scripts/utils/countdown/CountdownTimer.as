package utils.countdown
{
   import flash.events.EventDispatcher;
   import flash.events.TimerEvent;
   import flash.utils.Timer;
   
   public class CountdownTimer extends EventDispatcher
   {
      
      private var _countdownTimer:Timer;
      
      private var _endDate:Date;
      
      private var _days:String;
      
      private var _hours:String;
      
      private var _minutes:String;
      
      private var _seconds:String;
      
      private var _time:String;
      
      private var _remaining:Number;
      
      public function CountdownTimer(param1:Number)
      {
         super();
         _countdownTimer = new Timer(1000);
         _endDate = new Date(param1);
         setupListeners();
         _countdownTimer.start();
         this.updateTime();
      }
      
      public function updateEndDate(param1:Number) : void
      {
         _endDate = new Date(param1);
         if(!_countdownTimer.hasEventListener("timer"))
         {
            _countdownTimer.addEventListener("timer",updateTime);
         }
         if(!_countdownTimer.running)
         {
            _countdownTimer.start();
         }
      }
      
      public function stop() : void
      {
         _countdownTimer.removeEventListener("timer",updateTime);
         _countdownTimer = null;
      }
      
      private function updateTime(param1:TimerEvent = null) : void
      {
         var _loc5_:Date = new Date();
         var _loc7_:Number = _endDate.getTime() - _loc5_.getTime();
         if(_loc7_ <= 0)
         {
            _countdownTimer.removeEventListener("timer",updateTime);
            _countdownTimer.stop();
            dispatchEvent(new CountdownEvent("countdownComplete"));
            return;
         }
         var _loc2_:Number = Math.floor(_loc7_ / 1000);
         var _loc3_:Number = Math.floor(_loc2_ / 60);
         var _loc6_:Number = Math.floor(_loc3_ / 60);
         var _loc4_:Number = Math.floor(_loc6_ / 24);
         _loc2_ %= 60;
         _loc3_ %= 60;
         _loc6_ %= 24;
         _seconds = _loc2_.toString();
         _minutes = _loc3_.toString();
         _hours = _loc6_.toString();
         _days = _loc4_.toString();
         if(_seconds.length < 2)
         {
            _seconds = "0" + _seconds;
         }
         if(_minutes.length < 2)
         {
            _minutes = "0" + _minutes;
         }
         if(_hours.length < 2)
         {
            _hours = "0" + _hours;
         }
         dispatchEvent(new CountdownEvent("countdownUpdate"));
         _time = _days + ":" + _hours + ":" + _minutes + ":" + _seconds;
         _remaining = _loc7_;
      }
      
      private function setupListeners() : void
      {
         _countdownTimer.addEventListener("timer",updateTime);
      }
      
      public function get days() : String
      {
         return _days;
      }
      
      public function get hours() : String
      {
         return _hours;
      }
      
      public function get seconds() : String
      {
         return _seconds;
      }
      
      public function get minutes() : String
      {
         return _minutes;
      }
      
      public function get time() : String
      {
         return _time;
      }
      
      public function get remaining() : Number
      {
         return _remaining;
      }
   }
}

