package utils
{
   import flash.system.Capabilities;
   
   public class GUID
   {
      
      private static var counter:Number = 0;
      
      public function GUID()
      {
         super();
      }
      
      public static function create() : String
      {
         var dt:Date = new Date();
         var id1:Number = dt.getTime();
         var id2:Number = Math.random() * 1.7976931348623157e+308;
         var id3:String = Capabilities.serverString;
         var rawID:String = calculate(id1 + id3 + id2 + counter++).toUpperCase();
         return rawID.substring(0,8) + "-" + rawID.substring(8,12) + "-" + rawID.substring(12,16) + "-" + rawID.substring(16,20) + "-" + rawID.substring(20,32);
      }
      
      private static function calculate(src:String) : String
      {
         return hex_sha1(src);
      }
      
      private static function hex_sha1(src:String) : String
      {
         return binb2hex(core_sha1(str2binb(src),src.length * 8));
      }
      
      private static function core_sha1(x:Array, len:Number) : Array
      {
         var i:Number = NaN;
         var olda:Number = NaN;
         var oldc:Number = NaN;
         var j:Number = NaN;
         var t:Number = NaN;
         x[len >> 5] |= 128 << 24 - len % 32;
         x[(len + 64 >> 9 << 4) + 15] = len;
         var w:Array = new Array(80);
         var a:Number = 1732584193;
         var b:Number = -271733879;
         var c:Number = -1732584194;
         var d:Number = 271733878;
         var e:Number = -1009589776;
         for(i = 0; i < x.length; )
         {
            olda = a;
            var oldb:Number = b;
            oldc = c;
            var oldd:Number = d;
            var olde:Number = e;
            for(j = 0; j < 80; )
            {
               if(j < 16)
               {
                  w[j] = x[i + j];
               }
               else
               {
                  w[j] = rol(w[j - 3] ^ w[j - 8] ^ w[j - 14] ^ w[j - 16],1);
               }
               t = safe_add(safe_add(rol(a,5),sha1_ft(j,b,c,d)),safe_add(safe_add(e,w[j]),sha1_kt(j)));
               e = d;
               d = c;
               c = rol(b,30);
               b = a;
               a = t;
               j++;
            }
            a = safe_add(a,olda);
            b = safe_add(b,oldb);
            c = safe_add(c,oldc);
            d = safe_add(d,oldd);
            e = safe_add(e,olde);
            i += 16;
         }
         return new Array(a,b,c,d,e);
      }
      
      private static function sha1_ft(t:Number, b:Number, c:Number, d:Number) : Number
      {
         if(t < 20)
         {
            return b & c | ~b & d;
         }
         if(t < 40)
         {
            return b ^ c ^ d;
         }
         if(t < 60)
         {
            return b & c | b & d | c & d;
         }
         return b ^ c ^ d;
      }
      
      private static function sha1_kt(t:Number) : Number
      {
         return t < 20 ? 1518500249 : (t < 40 ? 1859775393 : (t < 60 ? -1894007588 : -899497514));
      }
      
      private static function safe_add(x:Number, y:Number) : Number
      {
         var lsw:Number = (x & 0xFFFF) + (y & 0xFFFF);
         var msw:Number = (x >> 16) + (y >> 16) + (lsw >> 16);
         return msw << 16 | lsw & 0xFFFF;
      }
      
      private static function rol(num:Number, cnt:Number) : Number
      {
         return num << cnt | num >>> 32 - cnt;
      }
      
      private static function str2binb(str:String) : Array
      {
         var i:Number = NaN;
         var bin:Array = [];
         var mask:Number = 255;
         for(i = 0; i < str.length * 8; )
         {
            var _loc5_:int = i >> 5;
            var _loc6_:int = bin[_loc5_] | (str.charCodeAt(i / 8) & mask) << 24 - i % 32;
            bin[_loc5_] = _loc6_;
            i += 8;
         }
         return bin;
      }
      
      private static function binb2hex(binarray:Array) : String
      {
         var i:Number = NaN;
         var str:String = new String("");
         var tab:String = new String("0123456789abcdef");
         for(i = 0; i < binarray.length * 4; )
         {
            str += tab.charAt(binarray[i >> 2] >> (3 - i % 4) * 8 + 4 & 0x0F) + tab.charAt(binarray[i >> 2] >> (3 - i % 4) * 8 & 0x0F);
            i++;
         }
         return str;
      }
   }
}

