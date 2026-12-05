package starling.utils
{
   import starling.errors.AbstractClassError;
   
   public class StringUtil
   {
      
      public function StringUtil()
      {
         super();
         throw new AbstractClassError();
      }
      
      public static function format(format:String, ... args) : String
      {
         var i:int = 0;
         for(i = 0; i < args.length; )
         {
            format = format.replace(new RegExp("\\{" + i + "\\}","g"),args[i]);
            i++;
         }
         return format;
      }
      
      public static function clean(string:String) : String
      {
         return ("_" + string).substr(1);
      }
      
      public static function trimStart(string:String) : String
      {
         var pos:int = 0;
         var length:int = string.length;
         for(pos = 0; pos < length; )
         {
            if(string.charCodeAt(pos) > 32)
            {
               break;
            }
            pos++;
         }
         return string.substring(pos,length);
      }
      
      public static function trimEnd(string:String) : String
      {
         var pos:int = 0;
         for(pos = string.length - 1; pos >= 0; )
         {
            if(string.charCodeAt(pos) > 32)
            {
               break;
            }
            pos--;
         }
         return string.substring(0,pos + 1);
      }
      
      public static function trim(string:String) : String
      {
         var endPos:int = 0;
         var startPos:int = 0;
         var length:int = string.length;
         for(startPos = 0; startPos < length; )
         {
            if(string.charCodeAt(startPos) > 32)
            {
               break;
            }
            startPos++;
         }
         for(endPos = string.length - 1; endPos >= startPos; )
         {
            if(string.charCodeAt(endPos) > 32)
            {
               break;
            }
            endPos--;
         }
         return string.substring(startPos,endPos + 1);
      }
      
      public static function parseBoolean(value:String) : Boolean
      {
         return value == "true" || value == "TRUE" || value == "True" || value == "1";
      }
   }
}

