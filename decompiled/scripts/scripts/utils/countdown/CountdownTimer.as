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
      
      public function CountdownTimer(endTime:Number)
      {
         super();
         _countdownTimer = new Timer(1000);
         _endDate = new Date(endTime);
         setupListeners();
         _countdownTimer.start();
         this.updateTime();
      }
      
      public function updateEndDate(endTime:Number) : void
      {
         _endDate = new Date(endTime);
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
      
      private function updateTime(e:TimerEvent = null) : void
      {
         var now:Date = new Date();
         var timeLeft:Number = _endDate.getTime() - now.getTime();
         if(timeLeft <= 0)
         {
            _countdownTimer.removeEventListener("timer",updateTime);
            _countdownTimer.stop();
            dispatchEvent(new CountdownEvent("countdownComplete"));
            return;
         }
         var sec:Number = Math.floor(timeLeft / 1000);
         var min:Number = Math.floor(sec / 60);
         var hrs:Number = Math.floor(min / 60);
         var d:Number = Math.floor(hrs / 24);
         sec %= 60;
         min %= 60;
         hrs %= 24;
         _seconds = sec.toString();
         _minutes = min.toString();
         _hours = hrs.toString();
         _days = d.toString();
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
         _remaining = timeLeft;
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

