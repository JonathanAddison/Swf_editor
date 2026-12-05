package feathers.utils.geom
{
   import flash.geom.Matrix;
   
   public function matrixToRotation(matrix:Matrix) : Number
   {
      var c:Number = matrix.c;
      var d:Number = matrix.d;
      return -Math.atan(c / d);
   }
}

