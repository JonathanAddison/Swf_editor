package starling.extensions.animate
{
   import starling.errors.AbstractClassError;
   
   internal class LoopMode
   {
      
      public static const LOOP:String = "loop";
      
      public static const PLAY_ONCE:String = "playonce";
      
      public static const SINGLE_FRAME:String = "singleframe";
      
      public function LoopMode()
      {
         super();
         throw new AbstractClassError();
      }
      
      public static function isValid(param1:String) : Boolean
      {
         return param1 == "loop" || param1 == "playonce" || param1 == "singleframe";
      }
      
      public static function parse(param1:String) : String
      {
         switch(param1)
         {
            case "LP":
            case "loop":
               break;
            case "PO":
            case "playonce":
               return "playonce";
            case "SF":
            case "singleframe":
               return "singleframe";
            default:
               throw new ArgumentError("Invalid loop mode: " + param1);
         }
         return "loop";
      }
   }
}

