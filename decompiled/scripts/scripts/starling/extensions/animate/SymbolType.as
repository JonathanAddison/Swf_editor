package starling.extensions.animate
{
   import starling.errors.AbstractClassError;
   
   internal class SymbolType
   {
      
      public static const GRAPHIC:String = "graphic";
      
      public static const MOVIE_CLIP:String = "movieclip";
      
      public static const BUTTON:String = "button";
      
      public function SymbolType()
      {
         super();
         throw new AbstractClassError();
      }
      
      public static function isValid(param1:String) : Boolean
      {
         return param1 == "graphic" || param1 == "movieclip" || param1 == "button";
      }
      
      public static function parse(param1:String) : String
      {
         switch(param1)
         {
            case "G":
            case "graphic":
               break;
            case "MC":
            case "movieclip":
               return "movieclip";
            case "B":
            case "button":
               return "button";
            default:
               throw new ArgumentError("Invalid symbol type: " + param1);
         }
         return "graphic";
      }
   }
}

