package starling.text
{
   public class BitmapCharLocation
   {
      
      private static var sInstancePool:Vector.<BitmapCharLocation> = new Vector.<BitmapCharLocation>(0);
      
      private static var sVectorPool:Array = [];
      
      private static var sInstanceLoan:Vector.<BitmapCharLocation> = new Vector.<BitmapCharLocation>(0);
      
      private static var sVectorLoan:Array = [];
      
      public var char:BitmapChar;
      
      public var scale:Number;
      
      public var x:Number;
      
      public var y:Number;
      
      public var index:int;
      
      public function BitmapCharLocation(char:BitmapChar)
      {
         super();
         init(char);
      }
      
      public static function instanceFromPool(char:BitmapChar) : BitmapCharLocation
      {
         var instance:BitmapCharLocation = sInstancePool.length > 0 ? sInstancePool.pop() : new BitmapCharLocation(char);
         instance.init(char);
         sInstanceLoan[sInstanceLoan.length] = instance;
         return instance;
      }
      
      public static function vectorFromPool() : Vector.<BitmapCharLocation>
      {
         var vector:Vector.<BitmapCharLocation> = sVectorPool.length > 0 ? sVectorPool.pop() : new Vector.<BitmapCharLocation>(0);
         vector.length = 0;
         sVectorLoan[sVectorLoan.length] = vector;
         return vector;
      }
      
      public static function rechargePool() : void
      {
         var instance:BitmapCharLocation = null;
         var vector:Vector.<BitmapCharLocation> = undefined;
         while(sInstanceLoan.length > 0)
         {
            instance = sInstanceLoan.pop();
            instance.char = null;
            sInstancePool[sInstancePool.length] = instance;
         }
         while(sVectorLoan.length > 0)
         {
            vector = sVectorLoan.pop();
            vector.length = 0;
            sVectorPool[sVectorPool.length] = vector;
         }
      }
      
      private function init(char:BitmapChar) : BitmapCharLocation
      {
         this.char = char;
         return this;
      }
   }
}

