package starling.filters
{
   import starling.rendering.FilterEffect;
   
   public class FilterUtil
   {
      
      public function FilterUtil()
      {
         super();
      }
      
      public static function applyEffectProperty(param1:String, param2:*, param3:FilterEffect, param4:Function) : void
      {
         if(param3 == null)
         {
            return;
         }
         try
         {
            param3[param1] = param2;
            param4();
         }
         catch(e:Error)
         {
         }
      }
   }
}

