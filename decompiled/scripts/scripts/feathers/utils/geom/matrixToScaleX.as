package feathers.utils.geom
{
   import flash.geom.Matrix;
   
   public function matrixToScaleX(matrix:Matrix) : Number
   {
      var a:Number = matrix.a;
      var b:Number = matrix.b;
      return Math.sqrt(a * a + b * b);
   }
}

