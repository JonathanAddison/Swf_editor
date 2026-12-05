package starling.rendering
{
   import flash.display3D.Context3D;
   import flash.display3D.VertexBuffer3D;
   import flash.errors.IllegalOperationError;
   import flash.geom.Matrix;
   import flash.geom.Matrix3D;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.geom.Vector3D;
   import flash.utils.ByteArray;
   import starling.core.Starling;
   import starling.errors.MissingContextError;
   import starling.styles.MeshStyle;
   import starling.utils.MathUtil;
   import starling.utils.MatrixUtil;
   import starling.utils.StringUtil;
   
   public class VertexData
   {
      
      private static var sHelperPoint:Point = new Point();
      
      private static var sHelperPoint3D:Vector3D = new Vector3D();
      
      private static var sBytes:ByteArray = new ByteArray();
      
      private var _rawData:ByteArray;
      
      private var _numVertices:int;
      
      private var _format:VertexDataFormat;
      
      private var _attributes:Vector.<VertexDataAttribute>;
      
      private var _numAttributes:int;
      
      private var _premultipliedAlpha:Boolean;
      
      private var _tinted:Boolean;
      
      private var _posOffset:int;
      
      private var _colOffset:int;
      
      private var _vertexSize:int;
      
      public function VertexData(format:* = null, initialCapacity:int = 32)
      {
         super();
         if(format == null)
         {
            _format = MeshStyle.VERTEX_FORMAT;
         }
         else if(format is VertexDataFormat)
         {
            _format = format;
         }
         else
         {
            if(!(format is String))
            {
               throw new ArgumentError("\'format\' must be String or VertexDataFormat");
            }
            _format = VertexDataFormat.fromString(format as String);
         }
         _attributes = _format.attributes;
         _numAttributes = _attributes.length;
         _posOffset = _format.hasAttribute("position") ? _format.getOffset("position") : 0;
         _colOffset = _format.hasAttribute("color") ? _format.getOffset("color") : 0;
         _vertexSize = _format.vertexSize;
         _numVertices = 0;
         _premultipliedAlpha = true;
         _rawData = new ByteArray();
         _rawData.endian = sBytes.endian = "littleEndian";
         _rawData.length = initialCapacity * _vertexSize;
         _rawData.length = 0;
      }
      
      private static function switchEndian(value:uint) : uint
      {
         return (value & 0xFF) << 24 | (value >> 8 & 0xFF) << 16 | (value >> 16 & 0xFF) << 8 | value >> 24 & 0xFF;
      }
      
      private static function premultiplyAlpha(rgba:uint) : uint
      {
         var factor:Number = NaN;
         var r:uint = 0;
         var g:uint = 0;
         var b:uint = 0;
         var alpha:uint = uint(rgba & 0xFF);
         if(alpha == 255)
         {
            return rgba;
         }
         factor = alpha / 255;
         r = (rgba >> 24 & 0xFF) * factor;
         g = (rgba >> 16 & 0xFF) * factor;
         b = (rgba >> 8 & 0xFF) * factor;
         return (r & 0xFF) << 24 | (g & 0xFF) << 16 | (b & 0xFF) << 8 | alpha;
      }
      
      private static function unmultiplyAlpha(rgba:uint) : uint
      {
         var factor:Number = NaN;
         var r:uint = 0;
         var g:uint = 0;
         var b:uint = 0;
         var alpha:uint = uint(rgba & 0xFF);
         if(alpha == 255 || alpha == 0)
         {
            return rgba;
         }
         factor = alpha / 255;
         r = (rgba >> 24 & 0xFF) / factor;
         g = (rgba >> 16 & 0xFF) / factor;
         b = (rgba >> 8 & 0xFF) / factor;
         return (r & 0xFF) << 24 | (g & 0xFF) << 16 | (b & 0xFF) << 8 | alpha;
      }
      
      public function clear() : void
      {
         _rawData.clear();
         _numVertices = 0;
         _tinted = false;
      }
      
      public function clone() : VertexData
      {
         var clone:VertexData = new VertexData(_format,_numVertices);
         clone._rawData.writeBytes(_rawData);
         clone._numVertices = _numVertices;
         clone._premultipliedAlpha = _premultipliedAlpha;
         clone._tinted = _tinted;
         return clone;
      }
      
      public function copyTo(target:VertexData, targetVertexID:int = 0, matrix:Matrix = null, vertexID:int = 0, numVertices:int = -1) : void
      {
         var targetRawData:ByteArray = null;
         var y:Number = NaN;
         var x:Number = NaN;
         var pos:int = 0;
         var endPos:int = 0;
         var i:int = 0;
         var srcAttr:VertexDataAttribute = null;
         var tgtAttr:VertexDataAttribute = null;
         if(numVertices < 0 || vertexID + numVertices > _numVertices)
         {
            numVertices = _numVertices - vertexID;
         }
         if(_format === target._format)
         {
            if(target._numVertices < targetVertexID + numVertices)
            {
               target._numVertices = targetVertexID + numVertices;
            }
            target._tinted ||= _tinted;
            targetRawData = target._rawData;
            targetRawData.position = targetVertexID * _vertexSize;
            targetRawData.writeBytes(_rawData,vertexID * _vertexSize,numVertices * _vertexSize);
            if(matrix)
            {
               pos = targetVertexID * _vertexSize + _posOffset;
               endPos = pos + numVertices * _vertexSize;
               while(pos < endPos)
               {
                  targetRawData.position = pos;
                  x = targetRawData.readFloat();
                  y = targetRawData.readFloat();
                  targetRawData.position = pos;
                  targetRawData.writeFloat(matrix.a * x + matrix.c * y + matrix.tx);
                  targetRawData.writeFloat(matrix.d * y + matrix.b * x + matrix.ty);
                  pos += _vertexSize;
               }
            }
         }
         else
         {
            if(target._numVertices < targetVertexID + numVertices)
            {
               target.numVertices = targetVertexID + numVertices;
            }
            for(i = 0; i < _numAttributes; )
            {
               srcAttr = _attributes[i];
               tgtAttr = target.getAttribute(srcAttr.name);
               if(tgtAttr)
               {
                  if(srcAttr.offset == _posOffset)
                  {
                     copyAttributeTo_internal(target,targetVertexID,matrix,srcAttr,tgtAttr,vertexID,numVertices);
                  }
                  else
                  {
                     copyAttributeTo_internal(target,targetVertexID,null,srcAttr,tgtAttr,vertexID,numVertices);
                  }
               }
               i++;
            }
         }
      }
      
      public function copyAttributeTo(target:VertexData, targetVertexID:int, attrName:String, matrix:Matrix = null, vertexID:int = 0, numVertices:int = -1) : void
      {
         var sourceAttribute:VertexDataAttribute = getAttribute(attrName);
         var targetAttribute:VertexDataAttribute = target.getAttribute(attrName);
         if(sourceAttribute == null)
         {
            throw new ArgumentError("Attribute \'" + attrName + "\' not found in source data");
         }
         if(targetAttribute == null)
         {
            throw new ArgumentError("Attribute \'" + attrName + "\' not found in target data");
         }
         if(sourceAttribute.isColor)
         {
            target._tinted ||= _tinted;
         }
         copyAttributeTo_internal(target,targetVertexID,matrix,sourceAttribute,targetAttribute,vertexID,numVertices);
      }
      
      private function copyAttributeTo_internal(target:VertexData, targetVertexID:int, matrix:Matrix, sourceAttribute:VertexDataAttribute, targetAttribute:VertexDataAttribute, vertexID:int, numVertices:int) : void
      {
         var j:int = 0;
         var x:Number = NaN;
         var y:Number = NaN;
         var i:int = 0;
         if(sourceAttribute.format != targetAttribute.format)
         {
            throw new IllegalOperationError("Attribute formats differ between source and target");
         }
         if(numVertices < 0 || vertexID + numVertices > _numVertices)
         {
            numVertices = _numVertices - vertexID;
         }
         if(target._numVertices < targetVertexID + numVertices)
         {
            target._numVertices = targetVertexID + numVertices;
         }
         var sourceData:ByteArray = _rawData;
         var targetData:ByteArray = target._rawData;
         var sourceDelta:int = _vertexSize - sourceAttribute.size;
         var targetDelta:int = target._vertexSize - targetAttribute.size;
         var attributeSizeIn32Bits:int = sourceAttribute.size / 4;
         sourceData.position = vertexID * _vertexSize + sourceAttribute.offset;
         targetData.position = targetVertexID * target._vertexSize + targetAttribute.offset;
         if(matrix)
         {
            for(i = 0; i < numVertices; )
            {
               x = sourceData.readFloat();
               y = sourceData.readFloat();
               targetData.writeFloat(matrix.a * x + matrix.c * y + matrix.tx);
               targetData.writeFloat(matrix.d * y + matrix.b * x + matrix.ty);
               sourceData.position += sourceDelta;
               targetData.position += targetDelta;
               i++;
            }
         }
         else
         {
            i = 0;
            while(i < numVertices)
            {
               for(j = 0; j < attributeSizeIn32Bits; )
               {
                  targetData.writeUnsignedInt(sourceData.readUnsignedInt());
                  j++;
               }
               sourceData.position += sourceDelta;
               targetData.position += targetDelta;
               i++;
            }
         }
      }
      
      public function trim() : void
      {
         var numBytes:int = _numVertices * _vertexSize;
         sBytes.length = numBytes;
         sBytes.position = 0;
         sBytes.writeBytes(_rawData,0,numBytes);
         _rawData.clear();
         _rawData.length = numBytes;
         _rawData.writeBytes(sBytes);
         sBytes.length = 0;
      }
      
      public function toString() : String
      {
         return StringUtil.format("[VertexData format=\"{0}\" numVertices={1}]",_format.formatString,_numVertices);
      }
      
      public function getUnsignedInt(vertexID:int, attrName:String) : uint
      {
         _rawData.position = vertexID * _vertexSize + getAttribute(attrName).offset;
         return _rawData.readUnsignedInt();
      }
      
      public function setUnsignedInt(vertexID:int, attrName:String, value:uint) : void
      {
         if(_numVertices < vertexID + 1)
         {
            numVertices = vertexID + 1;
         }
         _rawData.position = vertexID * _vertexSize + getAttribute(attrName).offset;
         _rawData.writeUnsignedInt(value);
      }
      
      public function getFloat(vertexID:int, attrName:String) : Number
      {
         _rawData.position = vertexID * _vertexSize + getAttribute(attrName).offset;
         return _rawData.readFloat();
      }
      
      public function setFloat(vertexID:int, attrName:String, value:Number) : void
      {
         if(_numVertices < vertexID + 1)
         {
            numVertices = vertexID + 1;
         }
         _rawData.position = vertexID * _vertexSize + getAttribute(attrName).offset;
         _rawData.writeFloat(value);
      }
      
      public function getPoint(vertexID:int, attrName:String, out:Point = null) : Point
      {
         if(out == null)
         {
            out = new Point();
         }
         var offset:int = attrName == "position" ? _posOffset : getAttribute(attrName).offset;
         _rawData.position = vertexID * _vertexSize + offset;
         out.x = _rawData.readFloat();
         out.y = _rawData.readFloat();
         return out;
      }
      
      public function setPoint(vertexID:int, attrName:String, x:Number, y:Number) : void
      {
         if(_numVertices < vertexID + 1)
         {
            numVertices = vertexID + 1;
         }
         var offset:int = attrName == "position" ? _posOffset : getAttribute(attrName).offset;
         _rawData.position = vertexID * _vertexSize + offset;
         _rawData.writeFloat(x);
         _rawData.writeFloat(y);
      }
      
      public function getPoint3D(vertexID:int, attrName:String, out:Vector3D = null) : Vector3D
      {
         if(out == null)
         {
            out = new Vector3D();
         }
         _rawData.position = vertexID * _vertexSize + getAttribute(attrName).offset;
         out.x = _rawData.readFloat();
         out.y = _rawData.readFloat();
         out.z = _rawData.readFloat();
         return out;
      }
      
      public function setPoint3D(vertexID:int, attrName:String, x:Number, y:Number, z:Number) : void
      {
         if(_numVertices < vertexID + 1)
         {
            numVertices = vertexID + 1;
         }
         _rawData.position = vertexID * _vertexSize + getAttribute(attrName).offset;
         _rawData.writeFloat(x);
         _rawData.writeFloat(y);
         _rawData.writeFloat(z);
      }
      
      public function getPoint4D(vertexID:int, attrName:String, out:Vector3D = null) : Vector3D
      {
         if(out == null)
         {
            out = new Vector3D();
         }
         _rawData.position = vertexID * _vertexSize + getAttribute(attrName).offset;
         out.x = _rawData.readFloat();
         out.y = _rawData.readFloat();
         out.z = _rawData.readFloat();
         out.w = _rawData.readFloat();
         return out;
      }
      
      public function setPoint4D(vertexID:int, attrName:String, x:Number, y:Number, z:Number, w:Number = 1) : void
      {
         if(_numVertices < vertexID + 1)
         {
            numVertices = vertexID + 1;
         }
         _rawData.position = vertexID * _vertexSize + getAttribute(attrName).offset;
         _rawData.writeFloat(x);
         _rawData.writeFloat(y);
         _rawData.writeFloat(z);
         _rawData.writeFloat(w);
      }
      
      public function getColor(vertexID:int, attrName:String = "color") : uint
      {
         var offset:int = attrName == "color" ? _colOffset : getAttribute(attrName).offset;
         _rawData.position = vertexID * _vertexSize + offset;
         var rgba:uint = switchEndian(_rawData.readUnsignedInt());
         if(_premultipliedAlpha)
         {
            rgba = unmultiplyAlpha(rgba);
         }
         return rgba >> 8 & 0xFFFFFF;
      }
      
      public function setColor(vertexID:int, attrName:String, color:uint) : void
      {
         if(_numVertices < vertexID + 1)
         {
            numVertices = vertexID + 1;
         }
         var alpha:Number = getAlpha(vertexID,attrName);
         colorize(attrName,color,alpha,vertexID,1);
      }
      
      public function getAlpha(vertexID:int, attrName:String = "color") : Number
      {
         var offset:int = attrName == "color" ? _colOffset : getAttribute(attrName).offset;
         _rawData.position = vertexID * _vertexSize + offset;
         var rgba:uint = switchEndian(_rawData.readUnsignedInt());
         return (rgba & 0xFF) / 255;
      }
      
      public function setAlpha(vertexID:int, attrName:String, alpha:Number) : void
      {
         if(_numVertices < vertexID + 1)
         {
            numVertices = vertexID + 1;
         }
         var color:uint = getColor(vertexID,attrName);
         colorize(attrName,color,alpha,vertexID,1);
      }
      
      public function getBounds(attrName:String = "position", matrix:Matrix = null, vertexID:int = 0, numVertices:int = -1, out:Rectangle = null) : Rectangle
      {
         var minX:Number = NaN;
         var minY:Number = NaN;
         var offset:int = 0;
         var position:int = 0;
         var y:Number = NaN;
         var i:int = 0;
         var x:Number = NaN;
         if(out == null)
         {
            out = new Rectangle();
         }
         if(numVertices < 0 || vertexID + numVertices > _numVertices)
         {
            numVertices = _numVertices - vertexID;
         }
         if(numVertices == 0)
         {
            if(matrix == null)
            {
               out.setEmpty();
            }
            else
            {
               MatrixUtil.transformCoords(matrix,0,0,sHelperPoint);
               out.setTo(sHelperPoint.x,sHelperPoint.y,0,0);
            }
         }
         else
         {
            minX = 1.7976931348623157e+308;
            var maxX:Number = -1.7976931348623157e+308;
            minY = 1.7976931348623157e+308;
            var maxY:Number = -1.7976931348623157e+308;
            offset = attrName == "position" ? _posOffset : getAttribute(attrName).offset;
            position = vertexID * _vertexSize + offset;
            if(matrix == null)
            {
               for(i = 0; i < numVertices; )
               {
                  _rawData.position = position;
                  x = _rawData.readFloat();
                  y = _rawData.readFloat();
                  position += _vertexSize;
                  if(minX > x)
                  {
                     minX = x;
                  }
                  if(maxX < x)
                  {
                     maxX = x;
                  }
                  if(minY > y)
                  {
                     minY = y;
                  }
                  if(maxY < y)
                  {
                     maxY = y;
                  }
                  i++;
               }
            }
            else
            {
               i = 0;
               while(i < numVertices)
               {
                  _rawData.position = position;
                  x = _rawData.readFloat();
                  y = _rawData.readFloat();
                  position += _vertexSize;
                  MatrixUtil.transformCoords(matrix,x,y,sHelperPoint);
                  if(minX > sHelperPoint.x)
                  {
                     minX = sHelperPoint.x;
                  }
                  if(maxX < sHelperPoint.x)
                  {
                     maxX = sHelperPoint.x;
                  }
                  if(minY > sHelperPoint.y)
                  {
                     minY = sHelperPoint.y;
                  }
                  if(maxY < sHelperPoint.y)
                  {
                     maxY = sHelperPoint.y;
                  }
                  i++;
               }
            }
            out.setTo(minX,minY,maxX - minX,maxY - minY);
         }
         return out;
      }
      
      public function getBoundsProjected(attrName:String, matrix:Matrix3D, camPos:Vector3D, vertexID:int = 0, numVertices:int = -1, out:Rectangle = null) : Rectangle
      {
         var minX:Number = NaN;
         var minY:Number = NaN;
         var offset:int = 0;
         var position:int = 0;
         var y:Number = NaN;
         var i:int = 0;
         var x:Number = NaN;
         if(out == null)
         {
            out = new Rectangle();
         }
         if(camPos == null)
         {
            throw new ArgumentError("camPos must not be null");
         }
         if(numVertices < 0 || vertexID + numVertices > _numVertices)
         {
            numVertices = _numVertices - vertexID;
         }
         if(numVertices == 0)
         {
            if(matrix)
            {
               MatrixUtil.transformCoords3D(matrix,0,0,0,sHelperPoint3D);
            }
            else
            {
               sHelperPoint3D.setTo(0,0,0);
            }
            MathUtil.intersectLineWithXYPlane(camPos,sHelperPoint3D,sHelperPoint);
            out.setTo(sHelperPoint.x,sHelperPoint.y,0,0);
         }
         else
         {
            minX = 1.7976931348623157e+308;
            var maxX:Number = -1.7976931348623157e+308;
            minY = 1.7976931348623157e+308;
            var maxY:Number = -1.7976931348623157e+308;
            offset = attrName == "position" ? _posOffset : getAttribute(attrName).offset;
            position = vertexID * _vertexSize + offset;
            for(i = 0; i < numVertices; )
            {
               _rawData.position = position;
               x = _rawData.readFloat();
               y = _rawData.readFloat();
               position += _vertexSize;
               if(matrix)
               {
                  MatrixUtil.transformCoords3D(matrix,x,y,0,sHelperPoint3D);
               }
               else
               {
                  sHelperPoint3D.setTo(x,y,0);
               }
               MathUtil.intersectLineWithXYPlane(camPos,sHelperPoint3D,sHelperPoint);
               if(minX > sHelperPoint.x)
               {
                  minX = sHelperPoint.x;
               }
               if(maxX < sHelperPoint.x)
               {
                  maxX = sHelperPoint.x;
               }
               if(minY > sHelperPoint.y)
               {
                  minY = sHelperPoint.y;
               }
               if(maxY < sHelperPoint.y)
               {
                  maxY = sHelperPoint.y;
               }
               i++;
            }
            out.setTo(minX,minY,maxX - minX,maxY - minY);
         }
         return out;
      }
      
      public function get premultipliedAlpha() : Boolean
      {
         return _premultipliedAlpha;
      }
      
      public function set premultipliedAlpha(value:Boolean) : void
      {
         setPremultipliedAlpha(value,false);
      }
      
      public function setPremultipliedAlpha(value:Boolean, updateData:Boolean) : void
      {
         var i:int = 0;
         var attribute:VertexDataAttribute = null;
         var pos:int = 0;
         var oldColor:uint = 0;
         var newColor:uint = 0;
         var j:int = 0;
         if(updateData && value != _premultipliedAlpha)
         {
            for(i = 0; i < _numAttributes; )
            {
               attribute = _attributes[i];
               if(attribute.isColor)
               {
                  pos = attribute.offset;
                  for(j = 0; j < _numVertices; )
                  {
                     _rawData.position = pos;
                     oldColor = switchEndian(_rawData.readUnsignedInt());
                     newColor = value ? premultiplyAlpha(oldColor) : unmultiplyAlpha(oldColor);
                     _rawData.position = pos;
                     _rawData.writeUnsignedInt(switchEndian(newColor));
                     pos += _vertexSize;
                     j++;
                  }
               }
               i++;
            }
         }
         _premultipliedAlpha = value;
      }
      
      public function updateTinted(attrName:String = "color") : Boolean
      {
         var i:int = 0;
         var pos:int = attrName == "color" ? _colOffset : getAttribute(attrName).offset;
         _tinted = false;
         for(i = 0; i < _numVertices; )
         {
            _rawData.position = pos;
            if(_rawData.readUnsignedInt() != 4294967295)
            {
               _tinted = true;
               break;
            }
            pos += _vertexSize;
            i++;
         }
         return _tinted;
      }
      
      public function transformPoints(attrName:String, matrix:Matrix, vertexID:int = 0, numVertices:int = -1) : void
      {
         var y:Number = NaN;
         var x:Number = NaN;
         if(numVertices < 0 || vertexID + numVertices > _numVertices)
         {
            numVertices = _numVertices - vertexID;
         }
         var offset:int = attrName == "position" ? _posOffset : getAttribute(attrName).offset;
         var pos:int = vertexID * _vertexSize + offset;
         var endPos:int = pos + numVertices * _vertexSize;
         while(pos < endPos)
         {
            _rawData.position = pos;
            x = _rawData.readFloat();
            y = _rawData.readFloat();
            _rawData.position = pos;
            _rawData.writeFloat(matrix.a * x + matrix.c * y + matrix.tx);
            _rawData.writeFloat(matrix.d * y + matrix.b * x + matrix.ty);
            pos += _vertexSize;
         }
      }
      
      public function translatePoints(attrName:String, deltaX:Number, deltaY:Number, vertexID:int = 0, numVertices:int = -1) : void
      {
         var y:Number = NaN;
         var x:Number = NaN;
         if(numVertices < 0 || vertexID + numVertices > _numVertices)
         {
            numVertices = _numVertices - vertexID;
         }
         var offset:int = attrName == "position" ? _posOffset : getAttribute(attrName).offset;
         var pos:int = vertexID * _vertexSize + offset;
         var endPos:int = pos + numVertices * _vertexSize;
         while(pos < endPos)
         {
            _rawData.position = pos;
            x = _rawData.readFloat();
            y = _rawData.readFloat();
            _rawData.position = pos;
            _rawData.writeFloat(x + deltaX);
            _rawData.writeFloat(y + deltaY);
            pos += _vertexSize;
         }
      }
      
      public function scaleAlphas(attrName:String, factor:Number, vertexID:int = 0, numVertices:int = -1) : void
      {
         var i:int = 0;
         var alpha:Number = NaN;
         var rgba:uint = 0;
         var alphaPos:int = 0;
         if(factor == 1)
         {
            return;
         }
         if(numVertices < 0 || vertexID + numVertices > _numVertices)
         {
            numVertices = _numVertices - vertexID;
         }
         _tinted = true;
         var offset:int = attrName == "color" ? _colOffset : getAttribute(attrName).offset;
         var colorPos:int = vertexID * _vertexSize + offset;
         for(i = 0; i < numVertices; )
         {
            alphaPos = colorPos + 3;
            alpha = _rawData[alphaPos] / 255 * factor;
            if(alpha > 1)
            {
               alpha = 1;
            }
            else if(alpha < 0)
            {
               alpha = 0;
            }
            if(alpha == 1 || !_premultipliedAlpha)
            {
               _rawData[alphaPos] = int(alpha * 255);
            }
            else
            {
               _rawData.position = colorPos;
               rgba = unmultiplyAlpha(switchEndian(_rawData.readUnsignedInt()));
               rgba = uint(rgba & 0xFFFFFF00 | int(alpha * 255) & 0xFF);
               rgba = premultiplyAlpha(rgba);
               _rawData.position = colorPos;
               _rawData.writeUnsignedInt(switchEndian(rgba));
            }
            colorPos += _vertexSize;
            i++;
         }
      }
      
      public function colorize(attrName:String = "color", color:uint = 16777215, alpha:Number = 1, vertexID:int = 0, numVertices:int = -1) : void
      {
         if(numVertices < 0 || vertexID + numVertices > _numVertices)
         {
            numVertices = _numVertices - vertexID;
         }
         var offset:int = attrName == "color" ? _colOffset : getAttribute(attrName).offset;
         var pos:int = vertexID * _vertexSize + offset;
         var endPos:int = pos + numVertices * _vertexSize;
         if(alpha > 1)
         {
            alpha = 1;
         }
         else if(alpha < 0)
         {
            alpha = 0;
         }
         var rgba:uint = uint(color << 8 & 0xFFFFFF00 | int(alpha * 255) & 0xFF);
         if(rgba == 4294967295 && numVertices == _numVertices)
         {
            _tinted = false;
         }
         else if(rgba != 4294967295)
         {
            _tinted = true;
         }
         if(_premultipliedAlpha && alpha != 1)
         {
            rgba = premultiplyAlpha(rgba);
         }
         _rawData.position = vertexID * _vertexSize + offset;
         _rawData.writeUnsignedInt(switchEndian(rgba));
         while(pos < endPos)
         {
            _rawData.position = pos;
            _rawData.writeUnsignedInt(switchEndian(rgba));
            pos += _vertexSize;
         }
      }
      
      public function getFormat(attrName:String) : String
      {
         return getAttribute(attrName).format;
      }
      
      public function getSize(attrName:String) : int
      {
         return getAttribute(attrName).size;
      }
      
      public function getSizeIn32Bits(attrName:String) : int
      {
         return getAttribute(attrName).size / 4;
      }
      
      public function getOffset(attrName:String) : int
      {
         return getAttribute(attrName).offset;
      }
      
      public function getOffsetIn32Bits(attrName:String) : int
      {
         return getAttribute(attrName).offset / 4;
      }
      
      public function hasAttribute(attrName:String) : Boolean
      {
         return getAttribute(attrName) != null;
      }
      
      public function createVertexBuffer(upload:Boolean = false, bufferUsage:String = "staticDraw") : VertexBuffer3D
      {
         var context:Context3D = Starling.context;
         if(context == null)
         {
            throw new MissingContextError();
         }
         if(_numVertices == 0)
         {
            return null;
         }
         var buffer:VertexBuffer3D = context.createVertexBuffer(_numVertices,_vertexSize / 4,bufferUsage);
         if(upload)
         {
            uploadToVertexBuffer(buffer);
         }
         return buffer;
      }
      
      public function uploadToVertexBuffer(buffer:VertexBuffer3D, vertexID:int = 0, numVertices:int = -1) : void
      {
         if(numVertices < 0 || vertexID + numVertices > _numVertices)
         {
            numVertices = _numVertices - vertexID;
         }
         if(numVertices > 0)
         {
            buffer.uploadFromByteArray(_rawData,0,vertexID,numVertices);
         }
      }
      
      final private function getAttribute(attrName:String) : VertexDataAttribute
      {
         var attribute:VertexDataAttribute = null;
         var i:int = 0;
         for(i = 0; i < _numAttributes; )
         {
            attribute = _attributes[i];
            if(attribute.name == attrName)
            {
               return attribute;
            }
            i++;
         }
         return null;
      }
      
      public function get numVertices() : int
      {
         return _numVertices;
      }
      
      public function set numVertices(value:int) : void
      {
         var oldLength:int = 0;
         var newLength:int = 0;
         var i:int = 0;
         var attribute:VertexDataAttribute = null;
         var pos:int = 0;
         var j:int = 0;
         if(value > _numVertices)
         {
            oldLength = _numVertices * vertexSize;
            newLength = value * _vertexSize;
            if(_rawData.length > oldLength)
            {
               _rawData.position = oldLength;
               while(_rawData.bytesAvailable)
               {
                  _rawData.writeUnsignedInt(0);
               }
            }
            if(_rawData.length < newLength)
            {
               _rawData.length = newLength;
            }
            for(i = 0; i < _numAttributes; )
            {
               attribute = _attributes[i];
               if(attribute.isColor)
               {
                  pos = _numVertices * _vertexSize + attribute.offset;
                  for(j = _numVertices; j < value; )
                  {
                     _rawData.position = pos;
                     _rawData.writeUnsignedInt(4294967295);
                     pos += _vertexSize;
                     j++;
                  }
               }
               i++;
            }
         }
         if(value == 0)
         {
            _tinted = false;
         }
         _numVertices = value;
      }
      
      public function get rawData() : ByteArray
      {
         return _rawData;
      }
      
      public function get format() : VertexDataFormat
      {
         return _format;
      }
      
      public function set format(value:VertexDataFormat) : void
      {
         var i:int = 0;
         var pos:int = 0;
         var a:int = 0;
         var tgtAttr:VertexDataAttribute = null;
         var srcAttr:VertexDataAttribute = null;
         if(_format == value)
         {
            return;
         }
         var srcVertexSize:int = _format.vertexSize;
         var tgtVertexSize:int = value.vertexSize;
         var numAttributes:int = value.numAttributes;
         sBytes.length = value.vertexSize * _numVertices;
         for(a = 0; a < numAttributes; )
         {
            tgtAttr = value.attributes[a];
            srcAttr = getAttribute(tgtAttr.name);
            if(srcAttr)
            {
               pos = tgtAttr.offset;
               for(i = 0; i < _numVertices; )
               {
                  sBytes.position = pos;
                  sBytes.writeBytes(_rawData,srcVertexSize * i + srcAttr.offset,srcAttr.size);
                  pos += tgtVertexSize;
                  i++;
               }
            }
            else if(tgtAttr.isColor)
            {
               pos = tgtAttr.offset;
               for(i = 0; i < _numVertices; )
               {
                  sBytes.position = pos;
                  sBytes.writeUnsignedInt(4294967295);
                  pos += tgtVertexSize;
                  i++;
               }
            }
            a++;
         }
         if(value.vertexSize > _format.vertexSize)
         {
            _rawData.clear();
         }
         _rawData.position = 0;
         _rawData.length = sBytes.length;
         _rawData.writeBytes(sBytes);
         sBytes.length = 0;
         _format = value;
         _attributes = _format.attributes;
         _numAttributes = _attributes.length;
         _vertexSize = _format.vertexSize;
         _posOffset = _format.hasAttribute("position") ? _format.getOffset("position") : 0;
         _colOffset = _format.hasAttribute("color") ? _format.getOffset("color") : 0;
      }
      
      public function get tinted() : Boolean
      {
         return _tinted;
      }
      
      public function set tinted(value:Boolean) : void
      {
         _tinted = value;
      }
      
      public function get formatString() : String
      {
         return _format.formatString;
      }
      
      public function get vertexSize() : int
      {
         return _vertexSize;
      }
      
      public function get vertexSizeIn32Bits() : int
      {
         return _vertexSize / 4;
      }
      
      public function get size() : int
      {
         return _numVertices * _vertexSize;
      }
      
      public function get sizeIn32Bits() : int
      {
         return _numVertices * _vertexSize / 4;
      }
   }
}

