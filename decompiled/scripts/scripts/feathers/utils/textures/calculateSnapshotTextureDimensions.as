package feathers.utils.textures
{
   import flash.geom.Point;
   import starling.utils.MathUtil;
   
   public function calculateSnapshotTextureDimensions(width:Number, height:Number, maximum:Number, supportsRectangleTexture:Boolean, result:Point = null) : Point
   {
      var snapshotWidth:Number = width;
      var snapshotHeight:Number = height;
      if(!supportsRectangleTexture)
      {
         if(snapshotWidth > maximum)
         {
            snapshotWidth = int(snapshotWidth / maximum) * maximum + MathUtil.getNextPowerOfTwo(snapshotWidth % maximum);
         }
         else
         {
            snapshotWidth = MathUtil.getNextPowerOfTwo(snapshotWidth);
         }
      }
      else if(snapshotWidth > maximum)
      {
         snapshotWidth = int(snapshotWidth / maximum) * maximum + snapshotWidth % maximum;
      }
      if(!supportsRectangleTexture)
      {
         if(snapshotHeight > maximum)
         {
            snapshotHeight = int(snapshotHeight / maximum) * maximum + MathUtil.getNextPowerOfTwo(snapshotHeight % maximum);
         }
         else
         {
            snapshotHeight = MathUtil.getNextPowerOfTwo(snapshotHeight);
         }
      }
      else if(snapshotHeight > maximum)
      {
         snapshotHeight = int(snapshotHeight / maximum) * maximum + snapshotHeight % maximum;
      }
      if(result === null)
      {
         result = new Point(snapshotWidth,snapshotHeight);
      }
      else
      {
         result.setTo(snapshotWidth,snapshotHeight);
      }
      return result;
   }
}

