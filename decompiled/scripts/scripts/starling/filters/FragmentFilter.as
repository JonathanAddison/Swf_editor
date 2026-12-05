package starling.filters
{
   import flash.errors.IllegalOperationError;
   import flash.geom.Matrix3D;
   import flash.geom.Rectangle;
   import starling.core.Starling;
   import starling.core.starling_internal;
   import starling.display.DisplayObject;
   import starling.display.Stage;
   import starling.events.Event;
   import starling.events.EventDispatcher;
   import starling.rendering.FilterEffect;
   import starling.rendering.IndexData;
   import starling.rendering.Painter;
   import starling.rendering.VertexData;
   import starling.textures.Texture;
   import starling.utils.MatrixUtil;
   import starling.utils.Padding;
   import starling.utils.Pool;
   import starling.utils.RectangleUtil;
   
   use namespace starling_internal;
   
   public class FragmentFilter extends EventDispatcher
   {
      
      private static var sMatrix3D:Matrix3D = new Matrix3D();
      
      private var _quad:FilterQuad;
      
      private var _target:DisplayObject;
      
      private var _effect:FilterEffect;
      
      private var _vertexData:VertexData;
      
      private var _indexData:IndexData;
      
      private var _padding:Padding;
      
      private var _helper:FilterHelper;
      
      private var _resolution:Number;
      
      private var _antiAliasing:int;
      
      private var _textureFormat:String;
      
      private var _textureSmoothing:String;
      
      private var _alwaysDrawToBackBuffer:Boolean;
      
      private var _maintainResolutionAcrossPasses:Boolean;
      
      private var _cacheRequested:Boolean;
      
      private var _cached:Boolean;
      
      public function FragmentFilter()
      {
         super();
         _resolution = 1;
         _textureFormat = "bgra";
         _textureSmoothing = "bilinear";
         Starling.current.stage3D.addEventListener("context3DCreate",onContextCreated,false,0,true);
      }
      
      public function dispose() : void
      {
         Starling.current.stage3D.removeEventListener("context3DCreate",onContextCreated);
         if(_helper)
         {
            _helper.dispose();
         }
         if(_effect)
         {
            _effect.dispose();
         }
         if(_quad)
         {
            _quad.dispose();
         }
         _effect = null;
         _quad = null;
      }
      
      private function onContextCreated(event:Object) : void
      {
         setRequiresRedraw();
      }
      
      public function render(painter:Painter) : void
      {
         if(_target == null)
         {
            throw new IllegalOperationError("Cannot render filter without target");
         }
         if(_target.is3D)
         {
            _cached = _cacheRequested = false;
         }
         if(!_cached || _cacheRequested)
         {
            renderPasses(painter,_cacheRequested);
            _cacheRequested = false;
         }
         else if(_quad.visible)
         {
            _quad.render(painter);
         }
      }
      
      private function renderPasses(painter:Painter, forCache:Boolean) : void
      {
         var stageBounds:Rectangle = null;
         var output:Texture = null;
         if(_helper == null)
         {
            _helper = new FilterHelper(_textureFormat);
         }
         if(_quad == null)
         {
            _quad = new FilterQuad(_textureSmoothing);
         }
         else
         {
            _helper.putTexture(_quad.texture);
            _quad.texture = null;
         }
         var bounds:Rectangle = Pool.getRectangle();
         var drawLastPassToBackBuffer:Boolean = false;
         var origResolution:Number = _resolution;
         var renderSpace:DisplayObject = _target.stage || _target.parent;
         var isOnStage:Boolean = renderSpace is Stage;
         var stage:Stage = Starling.current.stage;
         if(!forCache && (_alwaysDrawToBackBuffer || _target.requiresRedraw))
         {
            drawLastPassToBackBuffer = painter.state.alpha == 1 && (!_maintainResolutionAcrossPasses || _resolution == 1);
            painter.excludeFromCache(_target);
         }
         if(_target == Starling.current.root)
         {
            stage.getStageBounds(_target,bounds);
         }
         else
         {
            _target.getBounds(renderSpace,bounds);
            if(!forCache && isOnStage)
            {
               stageBounds = stage.getStageBounds(null,Pool.getRectangle());
               RectangleUtil.intersect(bounds,stageBounds,bounds);
               Pool.putRectangle(stageBounds);
            }
         }
         _quad.visible = !bounds.isEmpty();
         if(!_quad.visible)
         {
            Pool.putRectangle(bounds);
            return;
         }
         if(_padding)
         {
            RectangleUtil.extend(bounds,_padding.left,_padding.right,_padding.top,_padding.bottom);
         }
         RectangleUtil.extendToWholePixels(bounds,Starling.contentScaleFactor);
         _helper.textureScale = Starling.contentScaleFactor * _resolution;
         _helper.projectionMatrix3D = painter.state.projectionMatrix3D;
         _helper.renderTarget = painter.state.renderTarget;
         _helper.clipRect = painter.state.clipRect;
         _helper.targetBounds = bounds;
         _helper.target = _target;
         _helper.start(numPasses,drawLastPassToBackBuffer);
         _quad.setBounds(bounds);
         _resolution = 1;
         var wasCacheEnabled:Boolean = painter.cacheEnabled;
         var input:Texture = _helper.getTexture();
         painter.cacheEnabled = false;
         painter.pushState();
         painter.state.alpha = 1;
         painter.state.clipRect = null;
         painter.state.setRenderTarget(input,true,_antiAliasing);
         painter.state.setProjectionMatrix(bounds.x,bounds.y,input.root.width,input.root.height,stage.stageWidth,stage.stageHeight,stage.cameraPosition);
         _target.render(painter);
         painter.finishMeshBatch();
         painter.state.setModelviewMatricesToIdentity();
         output = process(painter,_helper,input);
         painter.popState();
         painter.cacheEnabled = wasCacheEnabled;
         if(output)
         {
            painter.pushState();
            if(_target.is3D)
            {
               painter.state.setModelviewMatricesToIdentity();
            }
            else
            {
               _quad.moveVertices(renderSpace,_target);
            }
            _quad.texture = output;
            _quad.render(painter);
            painter.finishMeshBatch();
            painter.popState();
         }
         _helper.target = null;
         _helper.putTexture(input);
         _resolution = origResolution;
         Pool.putRectangle(bounds);
      }
      
      public function process(painter:Painter, helper:IFilterHelper, input0:Texture = null, input1:Texture = null, input2:Texture = null, input3:Texture = null) : Texture
      {
         var projectionMatrix:Matrix3D = null;
         var renderTarget:Texture = null;
         var effect:FilterEffect = this.effect;
         var output:Texture = helper.getTexture(_resolution);
         var bounds:Rectangle = null;
         if(output)
         {
            renderTarget = output;
            projectionMatrix = MatrixUtil.createPerspectiveProjectionMatrix(0,0,output.root.width / _resolution,output.root.height / _resolution,0,0,null,sMatrix3D);
         }
         else
         {
            bounds = helper.targetBounds;
            renderTarget = (helper as FilterHelper).renderTarget;
            projectionMatrix = (helper as FilterHelper).projectionMatrix3D;
            effect.textureSmoothing = _textureSmoothing;
            painter.state.clipRect = (helper as FilterHelper).clipRect;
            painter.state.projectionMatrix3D.copyFrom(projectionMatrix);
         }
         painter.state.renderTarget = renderTarget;
         painter.prepareToDraw();
         painter.drawCount += 1;
         input0.setupVertexPositions(vertexData,0,"position",bounds);
         input0.setupTextureCoordinates(vertexData);
         effect.texture = input0;
         effect.mvpMatrix3D = projectionMatrix;
         effect.uploadVertexData(vertexData);
         effect.uploadIndexData(indexData);
         effect.render(0,indexData.numTriangles);
         return output;
      }
      
      protected function createEffect() : FilterEffect
      {
         return new FilterEffect();
      }
      
      public function cache() : void
      {
         _cached = _cacheRequested = true;
         setRequiresRedraw();
      }
      
      public function clearCache() : void
      {
         _cached = _cacheRequested = false;
         setRequiresRedraw();
      }
      
      override public function addEventListener(type:String, listener:Function) : void
      {
         if(type == "enterFrame" && _target)
         {
            _target.addEventListener("enterFrame",onEnterFrame);
         }
         super.addEventListener(type,listener);
      }
      
      override public function removeEventListener(type:String, listener:Function) : void
      {
         if(type == "enterFrame" && _target)
         {
            _target.removeEventListener(type,onEnterFrame);
         }
         super.removeEventListener(type,listener);
      }
      
      private function onEnterFrame(event:Event) : void
      {
         dispatchEvent(event);
      }
      
      protected function get effect() : FilterEffect
      {
         if(_effect == null)
         {
            _effect = createEffect();
         }
         return _effect;
      }
      
      protected function get vertexData() : VertexData
      {
         if(_vertexData == null)
         {
            _vertexData = new VertexData(effect.vertexFormat,4);
         }
         return _vertexData;
      }
      
      protected function get indexData() : IndexData
      {
         if(_indexData == null)
         {
            _indexData = new IndexData(6);
            _indexData.addQuad(0,1,2,3);
         }
         return _indexData;
      }
      
      protected function setRequiresRedraw() : void
      {
         dispatchEventWith("change");
         if(_target)
         {
            _target.setRequiresRedraw();
         }
         if(_cached)
         {
            _cacheRequested = true;
         }
      }
      
      public function get numPasses() : int
      {
         return 1;
      }
      
      protected function onTargetAssigned(target:DisplayObject) : void
      {
      }
      
      public function get padding() : Padding
      {
         if(_padding == null)
         {
            _padding = new Padding();
            _padding.addEventListener("change",setRequiresRedraw);
         }
         return _padding;
      }
      
      public function set padding(value:Padding) : void
      {
         padding.copyFrom(value);
      }
      
      public function get isCached() : Boolean
      {
         return _cached;
      }
      
      public function get resolution() : Number
      {
         return _resolution;
      }
      
      public function set resolution(value:Number) : void
      {
         if(value != _resolution)
         {
            if(value <= 0)
            {
               throw new ArgumentError("resolution must be > 0");
            }
            _resolution = value;
            setRequiresRedraw();
         }
      }
      
      protected function get maintainResolutionAcrossPasses() : Boolean
      {
         return _maintainResolutionAcrossPasses;
      }
      
      protected function set maintainResolutionAcrossPasses(value:Boolean) : void
      {
         _maintainResolutionAcrossPasses = value;
      }
      
      public function get antiAliasing() : int
      {
         return _antiAliasing;
      }
      
      public function set antiAliasing(value:int) : void
      {
         if(value != _antiAliasing)
         {
            _antiAliasing = value;
            setRequiresRedraw();
         }
      }
      
      public function get textureSmoothing() : String
      {
         return _textureSmoothing;
      }
      
      public function set textureSmoothing(value:String) : void
      {
         if(value != _textureSmoothing)
         {
            _textureSmoothing = value;
            if(_quad)
            {
               _quad.textureSmoothing = value;
            }
            setRequiresRedraw();
         }
      }
      
      public function get textureFormat() : String
      {
         return _textureFormat;
      }
      
      public function set textureFormat(value:String) : void
      {
         if(value != _textureFormat)
         {
            _textureFormat = value;
            if(_helper)
            {
               _helper.textureFormat = value;
            }
            setRequiresRedraw();
         }
      }
      
      public function get alwaysDrawToBackBuffer() : Boolean
      {
         return _alwaysDrawToBackBuffer;
      }
      
      public function set alwaysDrawToBackBuffer(value:Boolean) : void
      {
         _alwaysDrawToBackBuffer = value;
      }
      
      starling_internal function setTarget(target:DisplayObject) : void
      {
         var prevTarget:DisplayObject = null;
         if(target != _target)
         {
            prevTarget = _target;
            _target = target;
            if(target == null)
            {
               if(_helper)
               {
                  _helper.purge();
               }
               if(_effect)
               {
                  _effect.purgeBuffers();
               }
               if(_quad)
               {
                  _quad.disposeTexture();
               }
            }
            if(prevTarget)
            {
               prevTarget.filter = null;
               prevTarget.removeEventListener("enterFrame",onEnterFrame);
            }
            if(target)
            {
               if(hasEventListener("enterFrame"))
               {
                  target.addEventListener("enterFrame",onEnterFrame);
               }
               onTargetAssigned(target);
            }
         }
      }
   }
}

import flash.geom.Matrix;
import flash.geom.Rectangle;
import starling.display.DisplayObject;
import starling.display.Mesh;
import starling.rendering.IndexData;
import starling.rendering.VertexData;
import starling.textures.Texture;

class FilterQuad extends Mesh
{
   
   private static var sMatrix:Matrix = new Matrix();
   
   public function FilterQuad(smoothing:String)
   {
      var vertexData:VertexData = new VertexData(null,4);
      vertexData.numVertices = 4;
      var indexData:IndexData = new IndexData(6);
      indexData.addQuad(0,1,2,3);
      super(vertexData,indexData);
      textureSmoothing = smoothing;
      pixelSnapping = false;
   }
   
   override public function dispose() : void
   {
      disposeTexture();
      super.dispose();
   }
   
   public function disposeTexture() : void
   {
      if(texture)
      {
         texture.dispose();
         texture = null;
      }
   }
   
   public function moveVertices(sourceSpace:DisplayObject, targetSpace:DisplayObject) : void
   {
      if(targetSpace.is3D)
      {
         throw new Error("cannot move vertices into 3D space");
      }
      if(sourceSpace != targetSpace)
      {
         targetSpace.getTransformationMatrix(sourceSpace,sMatrix).invert();
         vertexData.transformPoints("position",sMatrix);
      }
   }
   
   public function setBounds(bounds:Rectangle) : void
   {
      var vertexData:VertexData = this.vertexData;
      var attrName:String = "position";
      vertexData.setPoint(0,attrName,bounds.x,bounds.y);
      vertexData.setPoint(1,attrName,bounds.right,bounds.y);
      vertexData.setPoint(2,attrName,bounds.x,bounds.bottom);
      vertexData.setPoint(3,attrName,bounds.right,bounds.bottom);
   }
   
   override public function set texture(value:Texture) : void
   {
      super.texture = value;
      if(value)
      {
         value.setupTextureCoordinates(vertexData);
      }
   }
}
