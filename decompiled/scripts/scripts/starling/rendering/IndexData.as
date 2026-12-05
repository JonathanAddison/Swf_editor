package starling.rendering
{
   import flash.display3D.Context3D;
   import flash.display3D.IndexBuffer3D;
   import flash.errors.EOFError;
   import flash.utils.ByteArray;
   import starling.core.Starling;
   import starling.errors.MissingContextError;
   import starling.utils.StringUtil;
   
   public class IndexData
   {
      
      private static const INDEX_SIZE:int = 2;
      
      private static var sQuadDataNumIndices:uint = 0;
      
      private static var sQuadData:ByteArray = new ByteArray();
      
      private static var sVector:Vector.<uint> = new Vector.<uint>(0);
      
      private static var sTrimData:ByteArray = new ByteArray();
      
      private var _rawData:ByteArray;
      
      private var _numIndices:int;
      
      private var _initialCapacity:int;
      
      private var _useQuadLayout:Boolean;
      
      public function IndexData(initialCapacity:int = 48)
      {
         super();
         _numIndices = 0;
         _initialCapacity = initialCapacity;
         _useQuadLayout = true;
      }
      
      private static function getBasicQuadIndexAt(indexID:int) : int
      {
         var offset:int = 0;
         var quadID:int = indexID / 6;
         var posInQuad:int = indexID - quadID * 6;
         if(posInQuad == 0)
         {
            offset = 0;
         }
         else if(posInQuad == 1 || posInQuad == 3)
         {
            offset = 1;
         }
         else if(posInQuad == 2 || posInQuad == 5)
         {
            offset = 2;
         }
         else
         {
            offset = 3;
         }
         return quadID * 4 + offset;
      }
      
      public function clear() : void
      {
         if(_rawData)
         {
            _rawData.clear();
         }
         _numIndices = 0;
         _useQuadLayout = true;
      }
      
      public function clone() : IndexData
      {
         var clone:IndexData = new IndexData(_numIndices);
         if(!_useQuadLayout)
         {
            clone.switchToGenericData();
            clone._rawData.writeBytes(_rawData);
         }
         clone._numIndices = _numIndices;
         return clone;
      }
      
      public function copyTo(target:IndexData, targetIndexID:int = 0, offset:int = 0, indexID:int = 0, numIndices:int = -1) : void
      {
         var targetData:ByteArray = null;
         var sourceData:ByteArray = null;
         var keepsQuadLayout:Boolean = false;
         var distance:int = 0;
         var distanceInQuads:int = 0;
         var offsetInQuads:int = 0;
         var i:int = 0;
         var indexAB:uint = 0;
         var indexA:uint = 0;
         var indexB:uint = 0;
         if(numIndices < 0 || indexID + numIndices > _numIndices)
         {
            numIndices = _numIndices - indexID;
         }
         var newNumIndices:int = targetIndexID + numIndices;
         if(target._numIndices < newNumIndices)
         {
            target._numIndices = newNumIndices;
            if(sQuadDataNumIndices < newNumIndices)
            {
               ensureQuadDataCapacity(newNumIndices);
            }
         }
         if(_useQuadLayout)
         {
            if(target._useQuadLayout)
            {
               keepsQuadLayout = true;
               distance = targetIndexID - indexID;
               distanceInQuads = distance / 6;
               offsetInQuads = offset / 4;
               if(distanceInQuads == offsetInQuads && (offset & 3) == 0 && distanceInQuads * 6 == distance)
               {
                  keepsQuadLayout = true;
               }
               else if(numIndices > 2)
               {
                  keepsQuadLayout = false;
               }
               else
               {
                  i = 0;
                  while(i < numIndices)
                  {
                     if(keepsQuadLayout)
                     {
                        keepsQuadLayout = getBasicQuadIndexAt(indexID + i) + offset == getBasicQuadIndexAt(targetIndexID + i);
                     }
                     i++;
                  }
               }
               if(keepsQuadLayout)
               {
                  return;
               }
               target.switchToGenericData();
            }
            sourceData = sQuadData;
            targetData = target._rawData;
            if((offset & 3) == 0)
            {
               indexID += 6 * offset / 4;
               offset = 0;
               ensureQuadDataCapacity(indexID + numIndices);
            }
         }
         else
         {
            if(target._useQuadLayout)
            {
               target.switchToGenericData();
            }
            sourceData = _rawData;
            targetData = target._rawData;
         }
         targetData.position = targetIndexID * 2;
         if(offset == 0)
         {
            targetData.writeBytes(sourceData,indexID * 2,numIndices * 2);
         }
         else
         {
            sourceData.position = indexID * 2;
            while(numIndices > 1)
            {
               indexAB = sourceData.readUnsignedInt();
               indexA = ((indexAB & 0xFFFF0000) >> 16) + offset;
               indexB = (indexAB & 0xFFFF) + offset;
               targetData.writeUnsignedInt(indexA << 16 | indexB);
               numIndices -= 2;
            }
            if(numIndices)
            {
               targetData.writeShort(sourceData.readUnsignedShort() + offset);
            }
         }
      }
      
      public function setIndex(indexID:int, index:uint) : void
      {
         if(_numIndices < indexID + 1)
         {
            numIndices = indexID + 1;
         }
         if(_useQuadLayout)
         {
            if(getBasicQuadIndexAt(indexID) == index)
            {
               return;
            }
            switchToGenericData();
         }
         _rawData.position = indexID * 2;
         _rawData.writeShort(index);
      }
      
      public function getIndex(indexID:int) : int
      {
         if(_useQuadLayout)
         {
            if(indexID < _numIndices)
            {
               return getBasicQuadIndexAt(indexID);
            }
            throw new EOFError();
         }
         _rawData.position = indexID * 2;
         return _rawData.readUnsignedShort();
      }
      
      public function offsetIndices(offset:int, indexID:int = 0, numIndices:int = -1) : void
      {
         var i:int = 0;
         if(numIndices < 0 || indexID + numIndices > _numIndices)
         {
            numIndices = _numIndices - indexID;
         }
         var endIndex:int = indexID + numIndices;
         for(i = indexID; i < endIndex; )
         {
            setIndex(i,getIndex(i) + offset);
            i++;
         }
      }
      
      public function addTriangle(a:uint, b:uint, c:uint) : void
      {
         var oddTriangleID:Boolean = false;
         var evenTriangleID:Boolean = false;
         if(_useQuadLayout)
         {
            if(a == getBasicQuadIndexAt(_numIndices))
            {
               oddTriangleID = (_numIndices & 1) != 0;
               evenTriangleID = !oddTriangleID;
               if(evenTriangleID && b == a + 1 && c == b + 1 || oddTriangleID && c == a + 1 && b == c + 1)
               {
                  _numIndices += 3;
                  ensureQuadDataCapacity(_numIndices);
                  return;
               }
            }
            switchToGenericData();
         }
         _rawData.position = _numIndices * 2;
         _rawData.writeShort(a);
         _rawData.writeShort(b);
         _rawData.writeShort(c);
         _numIndices += 3;
      }
      
      public function addQuad(a:uint, b:uint, c:uint, d:uint) : void
      {
         if(_useQuadLayout)
         {
            if(a == getBasicQuadIndexAt(_numIndices) && b == a + 1 && c == b + 1 && d == c + 1)
            {
               _numIndices += 6;
               ensureQuadDataCapacity(_numIndices);
               return;
            }
            switchToGenericData();
         }
         _rawData.position = _numIndices * 2;
         _rawData.writeShort(a);
         _rawData.writeShort(b);
         _rawData.writeShort(c);
         _rawData.writeShort(b);
         _rawData.writeShort(d);
         _rawData.writeShort(c);
         _numIndices += 6;
      }
      
      public function toVector(out:Vector.<uint> = null) : Vector.<uint>
      {
         var i:int = 0;
         if(out == null)
         {
            out = new Vector.<uint>(_numIndices);
         }
         else
         {
            out.length = _numIndices;
         }
         var rawData:ByteArray = _useQuadLayout ? sQuadData : _rawData;
         rawData.position = 0;
         for(i = 0; i < _numIndices; )
         {
            out[i] = rawData.readUnsignedShort();
            i++;
         }
         return out;
      }
      
      public function toString() : String
      {
         var string:String = StringUtil.format("[IndexData numIndices={0} indices=\"{1}\"]",_numIndices,toVector(sVector).join());
         sVector.length = 0;
         return string;
      }
      
      private function switchToGenericData() : void
      {
         if(_useQuadLayout)
         {
            _useQuadLayout = false;
            if(_rawData == null)
            {
               _rawData = new ByteArray();
               _rawData.endian = "littleEndian";
               _rawData.length = _initialCapacity * 2;
               _rawData.length = _numIndices * 2;
            }
            if(_numIndices)
            {
               _rawData.writeBytes(sQuadData,0,_numIndices * 2);
            }
         }
      }
      
      private function ensureQuadDataCapacity(numIndices:int) : void
      {
         var i:int = 0;
         if(sQuadDataNumIndices >= numIndices)
         {
            return;
         }
         var oldNumQuads:int = sQuadDataNumIndices / 6;
         var newNumQuads:int = Math.ceil(numIndices / 6);
         sQuadData.endian = "littleEndian";
         sQuadData.position = sQuadData.length;
         sQuadDataNumIndices = newNumQuads * 6;
         for(i = oldNumQuads; i < newNumQuads; )
         {
            sQuadData.writeShort(4 * i);
            sQuadData.writeShort(4 * i + 1);
            sQuadData.writeShort(4 * i + 2);
            sQuadData.writeShort(4 * i + 1);
            sQuadData.writeShort(4 * i + 3);
            sQuadData.writeShort(4 * i + 2);
            i++;
         }
      }
      
      public function createIndexBuffer(upload:Boolean = false, bufferUsage:String = "staticDraw") : IndexBuffer3D
      {
         var context:Context3D = Starling.context;
         if(context == null)
         {
            throw new MissingContextError();
         }
         if(_numIndices == 0)
         {
            return null;
         }
         var buffer:IndexBuffer3D = context.createIndexBuffer(_numIndices,bufferUsage);
         if(upload)
         {
            uploadToIndexBuffer(buffer);
         }
         return buffer;
      }
      
      public function uploadToIndexBuffer(buffer:IndexBuffer3D, indexID:int = 0, numIndices:int = -1) : void
      {
         if(numIndices < 0 || indexID + numIndices > _numIndices)
         {
            numIndices = _numIndices - indexID;
         }
         if(numIndices > 0)
         {
            buffer.uploadFromByteArray(rawData,0,indexID,numIndices);
         }
      }
      
      public function trim() : void
      {
         if(_useQuadLayout)
         {
            return;
         }
         sTrimData.length = _rawData.length;
         sTrimData.position = 0;
         sTrimData.writeBytes(_rawData);
         _rawData.clear();
         _rawData.length = sTrimData.length;
         _rawData.writeBytes(sTrimData);
         sTrimData.clear();
      }
      
      public function get numIndices() : int
      {
         return _numIndices;
      }
      
      public function set numIndices(value:int) : void
      {
         if(value != _numIndices)
         {
            if(_useQuadLayout)
            {
               ensureQuadDataCapacity(value);
            }
            else
            {
               _rawData.length = value * 2;
            }
            if(value == 0)
            {
               _useQuadLayout = true;
            }
            _numIndices = value;
         }
      }
      
      public function get numTriangles() : int
      {
         return _numIndices / 3;
      }
      
      public function set numTriangles(value:int) : void
      {
         numIndices = value * 3;
      }
      
      public function get numQuads() : int
      {
         return _numIndices / 6;
      }
      
      public function set numQuads(value:int) : void
      {
         numIndices = value * 6;
      }
      
      public function get indexSizeInBytes() : int
      {
         return 2;
      }
      
      public function get useQuadLayout() : Boolean
      {
         return _useQuadLayout;
      }
      
      public function set useQuadLayout(value:Boolean) : void
      {
         if(value != _useQuadLayout)
         {
            if(value)
            {
               ensureQuadDataCapacity(_numIndices);
               _rawData.length = 0;
               _useQuadLayout = true;
            }
            else
            {
               switchToGenericData();
            }
         }
      }
      
      public function get rawData() : ByteArray
      {
         if(_useQuadLayout)
         {
            return sQuadData;
         }
         return _rawData;
      }
   }
}

