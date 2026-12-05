package starling.filters
{
   import starling.rendering.FilterEffect;
   
   public class FilterUtil
   {
      
      public function FilterUtil()
      {
         super();
      }
      
      public static function applyEffectProperty(prop:String, value:*, effect:FilterEffect, update:Function) : void
      {
         if(effect == null)
         {
            return;
         }
         try
         {
            effect[prop] = value;
            update();
         }
         catch(e:Error)
         {
            trace("[FilterUtil] ERROR: Could not set (" + prop + ") to (" + value + ") on (" + effect + ")",e);
         }
      }
   }
}

