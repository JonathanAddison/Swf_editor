package feathers.utils.keyboard
{
   import feathers.core.IFocusDisplayObject;
   
   public class KeyToTrigger extends KeyToEvent
   {
      
      public function KeyToTrigger(target:IFocusDisplayObject = null, keyCode:uint = 32)
      {
         super(target,keyCode,"triggered");
      }
   }
}

