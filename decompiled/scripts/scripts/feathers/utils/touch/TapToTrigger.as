package feathers.utils.touch
{
   import starling.display.DisplayObject;
   
   public class TapToTrigger extends TapToEvent
   {
      
      public function TapToTrigger(target:DisplayObject = null)
      {
         super(target,"triggered");
      }
   }
}

