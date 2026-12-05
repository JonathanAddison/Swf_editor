package starling.rendering
{
   import flash.display3D.Context3D;
   import flash.display3D.IndexBuffer3D;
   import flash.display3D.VertexBuffer3D;
   import flash.events.Event;
   import flash.geom.Matrix3D;
   import flash.utils.Dictionary;
   import flash.utils.getQualifiedClassName;
   import starling.core.Starling;
   import starling.errors.MissingContextError;
   import starling.utils.execute;
   
   public class Effect
   {
      
      public static const VERTEX_FORMAT:VertexDataFormat = VertexDataFormat.fromString("position:float2");
      
      private static var sProgramNameCache:Dictionary = new Dictionary();
      
      private var _vertexBuffer:VertexBuffer3D;
      
      private var _vertexBufferSize:int;
      
      private var _indexBuffer:IndexBuffer3D;
      
      private var _indexBufferSize:int;
      
      private var _indexBufferUsesQuadLayout:Boolean;
      
      private var _mvpMatrix3D:Matrix3D;
      
      private var _onRestore:Function;
      
      private var _programBaseName:String;
      
      public function Effect()
      {
         super();
         _mvpMatrix3D = new Matrix3D();
         _programBaseName = getQualifiedClassName(this);
         Starling.current.stage3D.addEventListener("context3DCreate",onContextCreated,false,20,true);
      }
      
      public function dispose() : void
      {
         Starling.current.stage3D.removeEventListener("context3DCreate",onContextCreated);
         purgeBuffers();
      }
      
      private function onContextCreated(event:Event) : void
      {
         purgeBuffers();
         execute(_onRestore,this);
      }
      
      public function purgeBuffers(vertexBuffer:Boolean = true, indexBuffer:Boolean = true) : void
      {
         if(_vertexBuffer && vertexBuffer)
         {
            try
            {
               _vertexBuffer.dispose();
            }
            catch(e:Error)
            {
            }
            _vertexBuffer = null;
         }
         if(_indexBuffer && indexBuffer)
         {
            try
            {
               _indexBuffer.dispose();
            }
            catch(e:Error)
            {
            }
            _indexBuffer = null;
         }
      }
      
      public function uploadIndexData(indexData:IndexData, bufferUsage:String = "staticDraw") : void
      {
         var numIndices:int = indexData.numIndices;
         var isQuadLayout:Boolean = indexData.useQuadLayout;
         var wasQuadLayout:Boolean = _indexBufferUsesQuadLayout;
         if(_indexBuffer)
         {
            if(numIndices <= _indexBufferSize)
            {
               if(!isQuadLayout || !wasQuadLayout)
               {
                  indexData.uploadToIndexBuffer(_indexBuffer);
                  _indexBufferUsesQuadLayout = isQuadLayout && numIndices == _indexBufferSize;
               }
            }
            else
            {
               purgeBuffers(false,true);
            }
         }
         if(_indexBuffer == null)
         {
            _indexBuffer = indexData.createIndexBuffer(true,bufferUsage);
            _indexBufferSize = numIndices;
            _indexBufferUsesQuadLayout = isQuadLayout;
         }
      }
      
      public function uploadVertexData(vertexData:VertexData, bufferUsage:String = "staticDraw") : void
      {
         if(_vertexBuffer)
         {
            if(vertexData.size <= _vertexBufferSize)
            {
               vertexData.uploadToVertexBuffer(_vertexBuffer);
            }
            else
            {
               purgeBuffers(true,false);
            }
         }
         if(_vertexBuffer == null)
         {
            _vertexBuffer = vertexData.createVertexBuffer(true,bufferUsage);
            _vertexBufferSize = vertexData.size;
         }
      }
      
      public function render(firstIndex:int = 0, numTriangles:int = -1) : void
      {
         if(numTriangles < 0)
         {
            numTriangles = _indexBufferSize / 3;
         }
         if(numTriangles == 0)
         {
            return;
         }
         var context:Context3D = Starling.context;
         if(context == null)
         {
            throw new MissingContextError();
         }
         beforeDraw(context);
         context.drawTriangles(indexBuffer,firstIndex,numTriangles);
         afterDraw(context);
      }
      
      protected function beforeDraw(context:Context3D) : void
      {
         program.activate(context);
         vertexFormat.setVertexBufferAt(0,vertexBuffer,"position");
         context.setProgramConstantsFromMatrix("vertex",0,mvpMatrix3D,true);
      }
      
      protected function afterDraw(context:Context3D) : void
      {
         context.setVertexBufferAt(0,null);
      }
      
      protected function createProgram() : Program
      {
         var vertexShader:String = ["m44 op, va0, vc0","sge v0, va0, va0"].join("\n");
         var fragmentShader:String = "mov oc, v0";
         return Program.fromSource(vertexShader,fragmentShader);
      }
      
      protected function get programVariantName() : uint
      {
         return 0;
      }
      
      protected function get programBaseName() : String
      {
         return _programBaseName;
      }
      
      protected function set programBaseName(value:String) : void
      {
         _programBaseName = value;
      }
      
      protected function get programName() : String
      {
         var baseName:String = this.programBaseName;
         var variantName:uint = this.programVariantName;
         var nameCache:Dictionary = sProgramNameCache[baseName];
         if(nameCache == null)
         {
            nameCache = new Dictionary();
            sProgramNameCache[baseName] = nameCache;
         }
         var name:String = nameCache[variantName];
         if(name == null)
         {
            if(variantName)
            {
               name = baseName + "#" + variantName.toString(16);
            }
            else
            {
               name = baseName;
            }
            nameCache[variantName] = name;
         }
         return name;
      }
      
      protected function get program() : Program
      {
         var name:String = this.programName;
         var painter:Painter = Starling.painter;
         var program:Program = painter.getProgram(name);
         if(program == null)
         {
            program = createProgram();
            painter.registerProgram(name,program);
         }
         return program;
      }
      
      public function get onRestore() : Function
      {
         return _onRestore;
      }
      
      public function set onRestore(value:Function) : void
      {
         _onRestore = value;
      }
      
      public function get vertexFormat() : VertexDataFormat
      {
         return VERTEX_FORMAT;
      }
      
      public function get mvpMatrix3D() : Matrix3D
      {
         return _mvpMatrix3D;
      }
      
      public function set mvpMatrix3D(value:Matrix3D) : void
      {
         _mvpMatrix3D.copyFrom(value);
      }
      
      protected function get indexBuffer() : IndexBuffer3D
      {
         return _indexBuffer;
      }
      
      protected function get indexBufferSize() : int
      {
         return _indexBufferSize;
      }
      
      protected function get vertexBuffer() : VertexBuffer3D
      {
         return _vertexBuffer;
      }
      
      protected function get vertexBufferSize() : int
      {
         return _vertexBufferSize;
      }
   }
}

