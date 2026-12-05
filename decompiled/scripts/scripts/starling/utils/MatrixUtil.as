package starling.utils
{
   import flash.geom.Matrix;
   import flash.geom.Matrix3D;
   import flash.geom.Point;
   import flash.geom.Vector3D;
   import starling.errors.AbstractClassError;
   
   public class MatrixUtil
   {
      
      private static var sRawData:Vector.<Number> = new <Number>[1,0,0,0,0,1,0,0,0,0,1,0,0,0,0,1];
      
      private static var sRawData2:Vector.<Number> = new Vector.<Number>(16,true);
      
      private static var sPoint3D:Vector3D = new Vector3D();
      
      private static var sMatrixData:Vector.<Number> = new <Number>[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0];
      
      public function MatrixUtil()
      {
         super();
         throw new AbstractClassError();
      }
      
      public static function convertTo3D(matrix:Matrix, out:Matrix3D = null) : Matrix3D
      {
         if(out == null)
         {
            out = new Matrix3D();
         }
         sRawData[0] = matrix.a;
         sRawData[1] = matrix.b;
         sRawData[4] = matrix.c;
         sRawData[5] = matrix.d;
         sRawData[12] = matrix.tx;
         sRawData[13] = matrix.ty;
         out.copyRawDataFrom(sRawData);
         return out;
      }
      
      public static function convertTo2D(matrix3D:Matrix3D, out:Matrix = null) : Matrix
      {
         if(out == null)
         {
            out = new Matrix();
         }
         matrix3D.copyRawDataTo(sRawData2);
         out.a = sRawData2[0];
         out.b = sRawData2[1];
         out.c = sRawData2[4];
         out.d = sRawData2[5];
         out.tx = sRawData2[12];
         out.ty = sRawData2[13];
         return out;
      }
      
      public static function isIdentity(matrix:Matrix) : Boolean
      {
         return matrix.a == 1 && matrix.b == 0 && matrix.c == 0 && matrix.d == 1 && matrix.tx == 0 && matrix.ty == 0;
      }
      
      public static function isIdentity3D(matrix:Matrix3D) : Boolean
      {
         var data:Vector.<Number> = sRawData2;
         matrix.copyRawDataTo(data);
         return data[0] == 1 && data[1] == 0 && data[2] == 0 && data[3] == 0 && data[4] == 0 && data[5] == 1 && data[6] == 0 && data[7] == 0 && data[8] == 0 && data[9] == 0 && data[10] == 1 && data[11] == 0 && data[12] == 0 && data[13] == 0 && data[14] == 0 && data[15] == 1;
      }
      
      public static function transformPoint(matrix:Matrix, point:Point, out:Point = null) : Point
      {
         return transformCoords(matrix,point.x,point.y,out);
      }
      
      public static function transformPoint3D(matrix:Matrix3D, point:Vector3D, out:Vector3D = null) : Vector3D
      {
         return transformCoords3D(matrix,point.x,point.y,point.z,out);
      }
      
      public static function transformCoords(matrix:Matrix, x:Number, y:Number, out:Point = null) : Point
      {
         if(out == null)
         {
            out = new Point();
         }
         out.x = matrix.a * x + matrix.c * y + matrix.tx;
         out.y = matrix.d * y + matrix.b * x + matrix.ty;
         return out;
      }
      
      public static function transformCoords3D(matrix:Matrix3D, x:Number, y:Number, z:Number, out:Vector3D = null) : Vector3D
      {
         if(out == null)
         {
            out = new Vector3D();
         }
         matrix.copyRawDataTo(sRawData2);
         out.x = x * sRawData2[0] + y * sRawData2[4] + z * sRawData2[8] + sRawData2[12];
         out.y = x * sRawData2[1] + y * sRawData2[5] + z * sRawData2[9] + sRawData2[13];
         out.z = x * sRawData2[2] + y * sRawData2[6] + z * sRawData2[10] + sRawData2[14];
         out.w = x * sRawData2[3] + y * sRawData2[7] + z * sRawData2[11] + sRawData2[15];
         return out;
      }
      
      public static function skew(matrix:Matrix, skewX:Number, skewY:Number) : void
      {
         var sinX:Number = Math.sin(skewX);
         var cosX:Number = Math.cos(skewX);
         var sinY:Number = Math.sin(skewY);
         var cosY:Number = Math.cos(skewY);
         matrix.setTo(matrix.a * cosY - matrix.b * sinX,matrix.a * sinY + matrix.b * cosX,matrix.c * cosY - matrix.d * sinX,matrix.c * sinY + matrix.d * cosX,matrix.tx * cosY - matrix.ty * sinX,matrix.tx * sinY + matrix.ty * cosX);
      }
      
      public static function prependMatrix(base:Matrix, prep:Matrix) : void
      {
         base.setTo(base.a * prep.a + base.c * prep.b,base.b * prep.a + base.d * prep.b,base.a * prep.c + base.c * prep.d,base.b * prep.c + base.d * prep.d,base.tx + base.a * prep.tx + base.c * prep.ty,base.ty + base.b * prep.tx + base.d * prep.ty);
      }
      
      public static function prependTranslation(matrix:Matrix, tx:Number, ty:Number) : void
      {
         matrix.tx += matrix.a * tx + matrix.c * ty;
         matrix.ty += matrix.b * tx + matrix.d * ty;
      }
      
      public static function prependScale(matrix:Matrix, sx:Number, sy:Number) : void
      {
         matrix.setTo(matrix.a * sx,matrix.b * sx,matrix.c * sy,matrix.d * sy,matrix.tx,matrix.ty);
      }
      
      public static function prependRotation(matrix:Matrix, angle:Number) : void
      {
         var sin:Number = Math.sin(angle);
         var cos:Number = Math.cos(angle);
         matrix.setTo(matrix.a * cos + matrix.c * sin,matrix.b * cos + matrix.d * sin,matrix.c * cos - matrix.a * sin,matrix.d * cos - matrix.b * sin,matrix.tx,matrix.ty);
      }
      
      public static function prependSkew(matrix:Matrix, skewX:Number, skewY:Number) : void
      {
         var sinX:Number = Math.sin(skewX);
         var cosX:Number = Math.cos(skewX);
         var sinY:Number = Math.sin(skewY);
         var cosY:Number = Math.cos(skewY);
         matrix.setTo(matrix.a * cosY + matrix.c * sinY,matrix.b * cosY + matrix.d * sinY,matrix.c * cosX - matrix.a * sinX,matrix.d * cosX - matrix.b * sinX,matrix.tx,matrix.ty);
      }
      
      public static function toString3D(matrix:Matrix3D, transpose:Boolean = true, precision:int = 3) : String
      {
         if(transpose)
         {
            matrix.transpose();
         }
         matrix.copyRawDataTo(sRawData2);
         if(transpose)
         {
            matrix.transpose();
         }
         return "[Matrix3D rawData=\n" + formatRawData(sRawData2,4,4,precision) + "\n]";
      }
      
      public static function toString(matrix:Matrix, precision:int = 3) : String
      {
         sRawData2[0] = matrix.a;
         sRawData2[1] = matrix.c;
         sRawData2[2] = matrix.tx;
         sRawData2[3] = matrix.b;
         sRawData2[4] = matrix.d;
         sRawData2[5] = matrix.ty;
         return "[Matrix rawData=\n" + formatRawData(sRawData2,3,2,precision) + "\n]";
      }
      
      private static function formatRawData(data:Vector.<Number>, numCols:int, numRows:int, precision:int, indent:String = "  ") : String
      {
         var valueString:String = null;
         var value:Number = NaN;
         var i:int = 0;
         var y:int = 0;
         var x:int = 0;
         var result:String = indent;
         var numValues:int = numCols * numRows;
         var highestValue:Number = 0;
         for(i = 0; i < numValues; )
         {
            value = Math.abs(data[i]);
            if(value > highestValue)
            {
               highestValue = value;
            }
            i++;
         }
         var numChars:int = highestValue.toFixed(precision).length + 1;
         for(y = 0; y < numRows; )
         {
            for(x = 0; x < numCols; )
            {
               value = data[numCols * y + x];
               valueString = value.toFixed(precision);
               while(valueString.length < numChars)
               {
                  valueString = " " + valueString;
               }
               result += valueString;
               if(x != numCols - 1)
               {
                  result += ", ";
               }
               x++;
            }
            if(y != numRows - 1)
            {
               result += "\n" + indent;
            }
            y++;
         }
         return result;
      }
      
      public static function snapToPixels(matrix:Matrix, pixelSize:Number) : void
      {
         var _loc6_:Number = NaN;
         _loc6_ = 0.0001;
         var bSq:Number = NaN;
         var cSq:Number = NaN;
         var dSq:Number = NaN;
         var aSq:Number = NaN;
         var doSnap:Boolean = false;
         if(matrix.b + 0.0001 > 0 && matrix.b - 0.0001 < 0 && matrix.c + 0.0001 > 0 && matrix.c - 0.0001 < 0)
         {
            aSq = matrix.a * matrix.a;
            dSq = matrix.d * matrix.d;
            doSnap = aSq + 0.0001 > 1 && aSq - 0.0001 < 1 && dSq + 0.0001 > 1 && dSq - 0.0001 < 1;
         }
         else if(matrix.a + 0.0001 > 0 && matrix.a - 0.0001 < 0 && matrix.d + 0.0001 > 0 && matrix.d - 0.0001 < 0)
         {
            bSq = matrix.b * matrix.b;
            cSq = matrix.c * matrix.c;
            doSnap = bSq + 0.0001 > 1 && bSq - 0.0001 < 1 && cSq + 0.0001 > 1 && cSq - 0.0001 < 1;
         }
         if(doSnap)
         {
            matrix.tx = Math.round(matrix.tx / pixelSize) * pixelSize;
            matrix.ty = Math.round(matrix.ty / pixelSize) * pixelSize;
         }
      }
      
      public static function createPerspectiveProjectionMatrix(x:Number, y:Number, width:Number, height:Number, stageWidth:Number = 0, stageHeight:Number = 0, cameraPos:Vector3D = null, out:Matrix3D = null) : Matrix3D
      {
         var _loc14_:Number = NaN;
         _loc14_ = 1;
         if(out == null)
         {
            out = new Matrix3D();
         }
         if(stageWidth <= 0)
         {
            stageWidth = width;
         }
         if(stageHeight <= 0)
         {
            stageHeight = height;
         }
         if(cameraPos == null)
         {
            cameraPos = sPoint3D;
            cameraPos.setTo(stageWidth / 2,stageHeight / 2,stageWidth / Math.tan(0.5) * 0.5);
         }
         var _loc15_:Number = Math.abs(cameraPos.z);
         var _loc9_:Number = cameraPos.x - stageWidth / 2;
         var _loc12_:Number = cameraPos.y - stageHeight / 2;
         var _loc13_:Number = _loc15_ * 20;
         var _loc10_:Number = stageWidth / width;
         var _loc11_:Number = stageHeight / height;
         sMatrixData[0] = 2 * _loc15_ / stageWidth;
         sMatrixData[5] = -2 * _loc15_ / stageHeight;
         sMatrixData[10] = _loc13_ / (_loc13_ - 1);
         sMatrixData[14] = -_loc13_ * 1 / (_loc13_ - 1);
         sMatrixData[11] = 1;
         sMatrixData[0] *= _loc10_;
         sMatrixData[5] *= _loc11_;
         sMatrixData[8] = _loc10_ - 1 - 2 * _loc10_ * (x - _loc9_) / stageWidth;
         sMatrixData[9] = -_loc11_ + 1 + 2 * _loc11_ * (y - _loc12_) / stageHeight;
         out.copyRawDataFrom(sMatrixData);
         out.prependTranslation(-stageWidth / 2 - _loc9_,-stageHeight / 2 - _loc12_,_loc15_);
         return out;
      }
      
      public static function createOrthographicProjectionMatrix(x:Number, y:Number, width:Number, height:Number, out:Matrix = null) : Matrix
      {
         if(out == null)
         {
            out = new Matrix();
         }
         out.setTo(2 / width,0,0,-2 / height,-(2 * x + width) / width,(2 * y + height) / height);
         return out;
      }
   }
}

