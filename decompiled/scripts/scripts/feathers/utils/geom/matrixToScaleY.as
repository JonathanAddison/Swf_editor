package feathers.utils.geom
{
   import flash.geom.Matrix;
   
   public function matrixToScaleY(matrix:Matrix) : Number
   {
      var c:Number = matrix.c;
      var d:Number = matrix.d;
      return Math.sqrt(c * c + d * d);
   }
}

