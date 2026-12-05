package starling.utils
{
   import flash.utils.ByteArray;
   import starling.errors.AbstractClassError;
   
   public class ByteArrayUtil
   {
      
      public function ByteArrayUtil()
      {
         super();
         throw new AbstractClassError();
      }
      
      public static function startsWithString(bytes:ByteArray, string:String) : Boolean
      {
         var i:int = 0;
         var byte:int = 0;
         var start:int = 0;
         var length:int = int(bytes.length);
         var wantedBytes:ByteArray = new ByteArray();
         wantedBytes.writeUTFBytes(string);
         if(length >= 4 && (bytes[0] == 0 && bytes[1] == 0 && bytes[2] == 254 && bytes[3] == 255) || bytes[0] == 255 && bytes[1] == 254 && bytes[2] == 0 && bytes[3] == 0)
         {
            start = 4;
         }
         else if(length >= 3 && bytes[0] == 239 && bytes[1] == 187 && bytes[2] == 191)
         {
            start = 3;
         }
         else if(length >= 2 && (bytes[0] == 254 && bytes[1] == 255) || bytes[0] == 255 && bytes[1] == 254)
         {
            start = 2;
         }
         for(i = start; i < length; )
         {
            byte = int(bytes[i]);
            if(byte != 0 && byte != 10 && byte != 13 && byte != 32)
            {
               return compareByteArrays(bytes,i,wantedBytes,0,wantedBytes.length);
            }
            i++;
         }
         return false;
      }
      
      public static function startsWithBytes(byteArray:ByteArray, firstBytes:Array) : Boolean
      {
         var i:int = 0;
         var len:int = 0;
         if(firstBytes.length > byteArray.length)
         {
            return false;
         }
         i = 0;
         len = int(firstBytes.length);
         while(i < len)
         {
            if(byteArray[i] != firstBytes[i])
            {
               return false;
            }
            i++;
         }
         return true;
      }
      
      public static function compareByteArrays(a:ByteArray, indexA:int, b:ByteArray, indexB:int, numBytes:int = -1) : Boolean
      {
         var i:int = 0;
         if(numBytes < 0)
         {
            numBytes = MathUtil.min(a.length - indexA,b.length - indexB);
         }
         else if(indexA + numBytes > a.length || indexB + numBytes > b.length)
         {
            throw new RangeError();
         }
         i = 0;
         while(i < numBytes)
         {
            if(a[indexA + i] != b[indexB + i])
            {
               return false;
            }
            i++;
         }
         return true;
      }
   }
}

