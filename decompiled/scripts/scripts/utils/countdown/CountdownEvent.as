package utils.countdown
{
   import flash.events.Event;
   
   public class CountdownEvent extends Event
   {
      
      public static const COUNTDOWN_UPDATE:String = "countdownUpdate";
      
      public static const COUNTDOWN_COMPLETE:String = "countdownComplete";
      
      public function CountdownEvent(param1:String, param2:Boolean = false, param3:Boolean = false)
      {
         super(param1,param2,param3);
      }
      
      override public function clone() : Event
      {
         return new CountdownEvent(type,bubbles,cancelable);
      }
      
      override public function toString() : String
      {
         return formatToString("CountdownEvent","type","bubbles","cancelable","eventPhase");
      }
   }
}

