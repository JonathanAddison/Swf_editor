package starling.display
{
   import flash.display.BitmapData;
   import flash.errors.IllegalOperationError;
   import flash.geom.Matrix;
   import flash.geom.Matrix3D;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.geom.Vector3D;
   import flash.system.Capabilities;
   import flash.ui.Mouse;
   import flash.utils.getQualifiedClassName;
   import starling.core.Starling;
   import starling.core.starling_internal;
   import starling.errors.AbstractClassError;
   import starling.errors.AbstractMethodError;
   import starling.events.Event;
   import starling.events.EventDispatcher;
   import starling.events.TouchEvent;
   import starling.filters.FragmentFilter;
   import starling.rendering.BatchToken;
   import starling.rendering.Painter;
   import starling.utils.Color;
   import starling.utils.MathUtil;
   import starling.utils.MatrixUtil;
   import starling.utils.Pool;
   import starling.utils.SystemUtil;
   import starling.utils.execute;
   
   use namespace starling_internal;
   
   public class DisplayObject extends EventDispatcher
   {
      
      private static var sMaskWarningShown:Boolean = false;
      
      private static var sAncestors:Vector.<DisplayObject> = new Vector.<DisplayObject>(0);
      
      private static var sHelperPoint:Point = new Point();
      
      private static var sHelperPoint3D:Vector3D = new Vector3D();
      
      private static var sHelperPointAlt3D:Vector3D = new Vector3D();
      
      private static var sHelperRect:Rectangle = new Rectangle();
      
      private static var sHelperMatrix:Matrix = new Matrix();
      
      private static var sHelperMatrixAlt:Matrix = new Matrix();
      
      private static var sHelperMatrix3D:Matrix3D = new Matrix3D();
      
      private static var sHelperMatrixAlt3D:Matrix3D = new Matrix3D();
      
      private var _x:Number;
      
      private var _y:Number;
      
      private var _pivotX:Number;
      
      private var _pivotY:Number;
      
      private var _scaleX:Number;
      
      private var _scaleY:Number;
      
      private var _skewX:Number;
      
      private var _skewY:Number;
      
      private var _rotation:Number;
      
      private var _alpha:Number;
      
      private var _visible:Boolean;
      
      private var _touchable:Boolean;
      
      private var _blendMode:String;
      
      private var _name:String;
      
      private var _useHandCursor:Boolean;
      
      private var _transformationMatrix:Matrix;
      
      private var _transformationMatrix3D:Matrix3D;
      
      private var _transformationChanged:Boolean;
      
      private var _is3D:Boolean;
      
      private var _maskee:DisplayObject;
      
      private var _maskInverted:Boolean = false;
      
      internal var _parent:DisplayObjectContainer;
      
      internal var _lastParentOrSelfChangeFrameID:uint;
      
      internal var _lastChildChangeFrameID:uint;
      
      internal var _tokenFrameID:uint;
      
      internal var _pushToken:BatchToken = new BatchToken();
      
      internal var _popToken:BatchToken = new BatchToken();
      
      internal var _hasVisibleArea:Boolean;
      
      internal var _filter:FragmentFilter;
      
      internal var _mask:DisplayObject;
      
      public function DisplayObject()
      {
         super();
         if(Capabilities.isDebugger && getQualifiedClassName(this) == "starling.display::DisplayObject")
         {
            throw new AbstractClassError();
         }
         _x = _y = _pivotX = _pivotY = _rotation = _skewX = _skewY = 0;
         _scaleX = _scaleY = _alpha = 1;
         _visible = _touchable = _hasVisibleArea = true;
         _blendMode = "auto";
         _transformationMatrix = new Matrix();
      }
      
      private static function findCommonParent(object1:DisplayObject, object2:DisplayObject) : DisplayObject
      {
         var currentObject:DisplayObject = object1;
         while(currentObject)
         {
            sAncestors[sAncestors.length] = currentObject;
            currentObject = currentObject._parent;
         }
         currentObject = object2;
         while(currentObject && sAncestors.indexOf(currentObject) == -1)
         {
            currentObject = currentObject._parent;
         }
         sAncestors.length = 0;
         if(currentObject)
         {
            return currentObject;
         }
         throw new ArgumentError("Object not connected to target");
      }
      
      public function dispose() : void
      {
         if(_filter)
         {
            _filter.dispose();
         }
         if(_mask)
         {
            _mask.dispose();
         }
         removeEventListeners();
         mask = null;
      }
      
      public function removeFromParent(dispose:Boolean = false) : void
      {
         if(_parent)
         {
            _parent.removeChild(this,dispose);
         }
         else if(dispose)
         {
            this.dispose();
         }
      }
      
      public function getTransformationMatrix(targetSpace:DisplayObject, out:Matrix = null) : Matrix
      {
         var commonParent:DisplayObject = null;
         var currentObject:DisplayObject = null;
         if(out)
         {
            out.identity();
         }
         else
         {
            out = new Matrix();
         }
         if(targetSpace == this)
         {
            return out;
         }
         if(targetSpace == _parent || targetSpace == null && _parent == null)
         {
            out.copyFrom(transformationMatrix);
            return out;
         }
         if(targetSpace == null || targetSpace == base)
         {
            currentObject = this;
            while(currentObject != targetSpace)
            {
               out.concat(currentObject.transformationMatrix);
               currentObject = currentObject._parent;
            }
            return out;
         }
         if(targetSpace._parent == this)
         {
            targetSpace.getTransformationMatrix(this,out);
            out.invert();
            return out;
         }
         commonParent = findCommonParent(this,targetSpace);
         currentObject = this;
         while(currentObject != commonParent)
         {
            out.concat(currentObject.transformationMatrix);
            currentObject = currentObject._parent;
         }
         if(commonParent == targetSpace)
         {
            return out;
         }
         sHelperMatrix.identity();
         currentObject = targetSpace;
         while(currentObject != commonParent)
         {
            sHelperMatrix.concat(currentObject.transformationMatrix);
            currentObject = currentObject._parent;
         }
         sHelperMatrix.invert();
         out.concat(sHelperMatrix);
         return out;
      }
      
      public function getBounds(targetSpace:DisplayObject, out:Rectangle = null) : Rectangle
      {
         throw new AbstractMethodError();
      }
      
      public function hitTest(localPoint:Point) : DisplayObject
      {
         if(!_visible || !_touchable)
         {
            return null;
         }
         if(_mask && !hitTestMask(localPoint))
         {
            return null;
         }
         if(getBounds(this,sHelperRect).containsPoint(localPoint))
         {
            return this;
         }
         return null;
      }
      
      public function hitTestMask(localPoint:Point) : Boolean
      {
         var helperPoint:Point = null;
         var isMaskHit:Boolean = false;
         if(_mask)
         {
            if(_mask.stage)
            {
               getTransformationMatrix(_mask,sHelperMatrixAlt);
            }
            else
            {
               sHelperMatrixAlt.copyFrom(_mask.transformationMatrix);
               sHelperMatrixAlt.invert();
            }
            helperPoint = localPoint == sHelperPoint ? new Point() : sHelperPoint;
            MatrixUtil.transformPoint(sHelperMatrixAlt,localPoint,helperPoint);
            isMaskHit = _mask.hitTest(helperPoint) != null;
            return _maskInverted ? !isMaskHit : isMaskHit;
         }
         return true;
      }
      
      public function localToGlobal(localPoint:Point, out:Point = null) : Point
      {
         if(is3D)
         {
            sHelperPoint3D.setTo(localPoint.x,localPoint.y,0);
            return local3DToGlobal(sHelperPoint3D,out);
         }
         getTransformationMatrix(base,sHelperMatrixAlt);
         return MatrixUtil.transformPoint(sHelperMatrixAlt,localPoint,out);
      }
      
      public function globalToLocal(globalPoint:Point, out:Point = null) : Point
      {
         if(is3D)
         {
            globalToLocal3D(globalPoint,sHelperPoint3D);
            stage.getCameraPosition(this,sHelperPointAlt3D);
            return MathUtil.intersectLineWithXYPlane(sHelperPointAlt3D,sHelperPoint3D,out);
         }
         getTransformationMatrix(base,sHelperMatrixAlt);
         sHelperMatrixAlt.invert();
         return MatrixUtil.transformPoint(sHelperMatrixAlt,globalPoint,out);
      }
      
      public function render(painter:Painter) : void
      {
         throw new AbstractMethodError();
      }
      
      public function alignPivot(horizontalAlign:String = "center", verticalAlign:String = "center") : void
      {
         var bounds:Rectangle = getBounds(this,sHelperRect);
         if(horizontalAlign == "left")
         {
            pivotX = bounds.x;
         }
         else if(horizontalAlign == "center")
         {
            pivotX = bounds.x + bounds.width / 2;
         }
         else
         {
            if(horizontalAlign != "right")
            {
               throw new ArgumentError("Invalid horizontal alignment: " + horizontalAlign);
            }
            pivotX = bounds.x + bounds.width;
         }
         if(verticalAlign == "top")
         {
            pivotY = bounds.y;
         }
         else if(verticalAlign == "center")
         {
            pivotY = bounds.y + bounds.height / 2;
         }
         else
         {
            if(verticalAlign != "bottom")
            {
               throw new ArgumentError("Invalid vertical alignment: " + verticalAlign);
            }
            pivotY = bounds.y + bounds.height;
         }
      }
      
      public function drawToBitmapData(out:BitmapData = null, color:uint = 0, alpha:Number = 0) : BitmapData
      {
         var projectionY:Number = NaN;
         var projectionX:Number = NaN;
         var bounds:Rectangle = null;
         var stepX:Number = NaN;
         var painter:Painter = Starling.painter;
         var stage:Stage = Starling.current.stage;
         var viewPort:Rectangle = Starling.current.viewPort;
         var stageWidth:Number = stage.stageWidth;
         var stageHeight:Number = stage.stageHeight;
         var scaleX:Number = viewPort.width / stageWidth;
         var scaleY:Number = viewPort.height / stageHeight;
         var backBufferScale:Number = painter.backBufferScaleFactor;
         var totalScaleX:Number = scaleX * backBufferScale;
         var totalScaleY:Number = scaleY * backBufferScale;
         if(this is Stage)
         {
            projectionX = viewPort.x < 0 ? -viewPort.x / scaleX : 0;
            projectionY = viewPort.y < 0 ? -viewPort.y / scaleY : 0;
            if(!out)
            {
               out = new BitmapData(painter.backBufferWidth * backBufferScale,painter.backBufferHeight * backBufferScale);
            }
         }
         else
         {
            bounds = getBounds(_parent,sHelperRect);
            projectionX = bounds.x;
            projectionY = bounds.y;
            if(!out)
            {
               out = new BitmapData(Math.ceil(bounds.width * totalScaleX),Math.ceil(bounds.height * totalScaleY));
            }
         }
         color = Color.multiply(color,alpha);
         painter.pushState();
         painter.setupContextDefaults();
         painter.state.renderTarget = null;
         painter.state.setModelviewMatricesToIdentity();
         painter.setStateTo(transformationMatrix);
         var stepY:Number = projectionY;
         var stepWidth:Number = painter.backBufferWidth / scaleX;
         var stepHeight:Number = painter.backBufferHeight / scaleY;
         var positionInBitmap:Point = Pool.getPoint(0,0);
         var boundsInBuffer:Rectangle = Pool.getRectangle(0,0,painter.backBufferWidth * backBufferScale,painter.backBufferHeight * backBufferScale);
         while(positionInBitmap.y < out.height)
         {
            stepX = projectionX;
            positionInBitmap.x = 0;
            while(positionInBitmap.x < out.width)
            {
               painter.clear(color,alpha);
               painter.state.setProjectionMatrix(stepX,stepY,stepWidth,stepHeight,stageWidth,stageHeight,stage.cameraPosition);
               if(_mask)
               {
                  painter.drawMask(mask,this);
               }
               if(_filter)
               {
                  _filter.render(painter);
               }
               else
               {
                  render(painter);
               }
               if(_mask)
               {
                  painter.eraseMask(mask,this);
               }
               painter.finishMeshBatch();
               execute(painter.context.drawToBitmapData,out,boundsInBuffer,positionInBitmap);
               stepX += stepWidth;
               positionInBitmap.x += stepWidth * totalScaleX;
            }
            stepY += stepHeight;
            positionInBitmap.y += stepHeight * totalScaleY;
         }
         painter.popState();
         Pool.putRectangle(boundsInBuffer);
         Pool.putPoint(positionInBitmap);
         return out;
      }
      
      public function getTransformationMatrix3D(targetSpace:DisplayObject, out:Matrix3D = null) : Matrix3D
      {
         var commonParent:DisplayObject = null;
         var currentObject:DisplayObject = null;
         if(out)
         {
            out.identity();
         }
         else
         {
            out = new Matrix3D();
         }
         if(targetSpace == this)
         {
            return out;
         }
         if(targetSpace == _parent || targetSpace == null && _parent == null)
         {
            out.copyFrom(transformationMatrix3D);
            return out;
         }
         if(targetSpace == null || targetSpace == base)
         {
            currentObject = this;
            while(currentObject != targetSpace)
            {
               out.append(currentObject.transformationMatrix3D);
               currentObject = currentObject._parent;
            }
            return out;
         }
         if(targetSpace._parent == this)
         {
            targetSpace.getTransformationMatrix3D(this,out);
            out.invert();
            return out;
         }
         commonParent = findCommonParent(this,targetSpace);
         currentObject = this;
         while(currentObject != commonParent)
         {
            out.append(currentObject.transformationMatrix3D);
            currentObject = currentObject._parent;
         }
         if(commonParent == targetSpace)
         {
            return out;
         }
         sHelperMatrix3D.identity();
         currentObject = targetSpace;
         while(currentObject != commonParent)
         {
            sHelperMatrix3D.append(currentObject.transformationMatrix3D);
            currentObject = currentObject._parent;
         }
         sHelperMatrix3D.invert();
         out.append(sHelperMatrix3D);
         return out;
      }
      
      public function local3DToGlobal(localPoint:Vector3D, out:Point = null) : Point
      {
         var stage:Stage = this.stage;
         if(stage == null)
         {
            throw new IllegalOperationError("Object not connected to stage");
         }
         getTransformationMatrix3D(stage,sHelperMatrixAlt3D);
         MatrixUtil.transformPoint3D(sHelperMatrixAlt3D,localPoint,sHelperPoint3D);
         return MathUtil.intersectLineWithXYPlane(stage.cameraPosition,sHelperPoint3D,out);
      }
      
      public function globalToLocal3D(globalPoint:Point, out:Vector3D = null) : Vector3D
      {
         var stage:Stage = this.stage;
         if(stage == null)
         {
            throw new IllegalOperationError("Object not connected to stage");
         }
         getTransformationMatrix3D(stage,sHelperMatrixAlt3D);
         sHelperMatrixAlt3D.invert();
         return MatrixUtil.transformCoords3D(sHelperMatrixAlt3D,globalPoint.x,globalPoint.y,0,out);
      }
      
      starling_internal function setParent(value:DisplayObjectContainer) : void
      {
         var ancestor:DisplayObject = value;
         while(ancestor != this && ancestor != null)
         {
            ancestor = ancestor._parent;
         }
         if(ancestor == this)
         {
            throw new ArgumentError("An object cannot be added as a child to itself or one of its children (or children\'s children, etc.)");
         }
         _parent = value;
      }
      
      internal function setIs3D(value:Boolean) : void
      {
         _is3D = value;
      }
      
      internal function get isMask() : Boolean
      {
         return _maskee != null;
      }
      
      public function setRequiresRedraw() : void
      {
         var parent:DisplayObject = _parent || _maskee;
         var frameID:int = int(Starling.frameID);
         _lastParentOrSelfChangeFrameID = frameID;
         _hasVisibleArea = _alpha != 0 && _visible && _maskee == null && _scaleX != 0 && _scaleY != 0;
         while(parent && parent._lastChildChangeFrameID != frameID)
         {
            parent._lastChildChangeFrameID = frameID;
            parent = parent._parent || parent._maskee;
         }
      }
      
      public function get requiresRedraw() : Boolean
      {
         var frameID:uint = Starling.frameID;
         return _lastParentOrSelfChangeFrameID == frameID || _lastChildChangeFrameID == frameID;
      }
      
      starling_internal function excludeFromCache() : void
      {
         var object:DisplayObject = this;
         var max:Number = 4294967295;
         while(object && object._tokenFrameID != max)
         {
            object._tokenFrameID = max;
            object = object._parent;
         }
      }
      
      starling_internal function setTransformationChanged() : void
      {
         _transformationChanged = true;
         setRequiresRedraw();
      }
      
      starling_internal function updateTransformationMatrices(x:Number, y:Number, pivotX:Number, pivotY:Number, scaleX:Number, scaleY:Number, skewX:Number, skewY:Number, rotation:Number, out:Matrix, out3D:Matrix3D) : void
      {
         var cos:Number = NaN;
         var sin:Number = NaN;
         var a:Number = NaN;
         var b:Number = NaN;
         var c:Number = NaN;
         var d:Number = NaN;
         var tx:Number = NaN;
         var ty:Number = NaN;
         if(skewX == 0 && skewY == 0)
         {
            if(rotation == 0)
            {
               out.setTo(scaleX,0,0,scaleY,x - pivotX * scaleX,y - pivotY * scaleY);
            }
            else
            {
               cos = Math.cos(rotation);
               sin = Math.sin(rotation);
               a = scaleX * cos;
               b = scaleX * sin;
               c = scaleY * -sin;
               d = scaleY * cos;
               tx = x - pivotX * a - pivotY * c;
               ty = y - pivotX * b - pivotY * d;
               out.setTo(a,b,c,d,tx,ty);
            }
         }
         else
         {
            out.identity();
            out.scale(scaleX,scaleY);
            MatrixUtil.skew(out,skewX,skewY);
            out.rotate(rotation);
            out.translate(x,y);
            if(pivotX != 0 || pivotY != 0)
            {
               out.tx = x - out.a * pivotX - out.c * pivotY;
               out.ty = y - out.b * pivotX - out.d * pivotY;
            }
         }
         if(out3D)
         {
            MatrixUtil.convertTo3D(out,out3D);
         }
      }
      
      override public function dispatchEvent(event:Event) : void
      {
         if(event.type == "removedFromStage" && stage == null)
         {
            return;
         }
         super.dispatchEvent(event);
      }
      
      override public function addEventListener(type:String, listener:Function) : void
      {
         if(type == "enterFrame" && !hasEventListener(type))
         {
            addEventListener("addedToStage",addEnterFrameListenerToStage);
            addEventListener("removedFromStage",removeEnterFrameListenerFromStage);
            if(this.stage)
            {
               addEnterFrameListenerToStage();
            }
         }
         super.addEventListener(type,listener);
      }
      
      override public function removeEventListener(type:String, listener:Function) : void
      {
         super.removeEventListener(type,listener);
         if(type == "enterFrame" && !hasEventListener(type))
         {
            removeEventListener("addedToStage",addEnterFrameListenerToStage);
            removeEventListener("removedFromStage",removeEnterFrameListenerFromStage);
            removeEnterFrameListenerFromStage();
         }
      }
      
      override public function removeEventListeners(type:String = null) : void
      {
         if((type == null || type == "enterFrame") && hasEventListener("enterFrame"))
         {
            removeEventListener("addedToStage",addEnterFrameListenerToStage);
            removeEventListener("removedFromStage",removeEnterFrameListenerFromStage);
            removeEnterFrameListenerFromStage();
         }
         super.removeEventListeners(type);
      }
      
      private function addEnterFrameListenerToStage() : void
      {
         Starling.current.stage.addEnterFrameListener(this);
      }
      
      private function removeEnterFrameListenerFromStage() : void
      {
         Starling.current.stage.removeEnterFrameListener(this);
      }
      
      public function get transformationMatrix() : Matrix
      {
         if(_transformationChanged)
         {
            _transformationChanged = false;
            if(_transformationMatrix3D == null && _is3D)
            {
               _transformationMatrix3D = new Matrix3D();
            }
            updateTransformationMatrices(_x,_y,_pivotX,_pivotY,_scaleX,_scaleY,_skewX,_skewY,_rotation,_transformationMatrix,_transformationMatrix3D);
         }
         return _transformationMatrix;
      }
      
      public function set transformationMatrix(matrix:Matrix) : void
      {
         var _loc2_:Number = NaN;
         _loc2_ = 0.7853981633974483;
         setRequiresRedraw();
         _transformationChanged = false;
         _transformationMatrix.copyFrom(matrix);
         _pivotX = _pivotY = 0;
         _x = matrix.tx;
         _y = matrix.ty;
         _skewX = Math.atan(-matrix.c / matrix.d);
         _skewY = Math.atan(matrix.b / matrix.a);
         if(_skewX != _skewX)
         {
            _skewX = 0;
         }
         if(_skewY != _skewY)
         {
            _skewY = 0;
         }
         _scaleY = _skewX > -0.7853981633974483 && _skewX < 0.7853981633974483 ? matrix.d / Math.cos(_skewX) : -matrix.c / Math.sin(_skewX);
         _scaleX = _skewY > -0.7853981633974483 && _skewY < 0.7853981633974483 ? matrix.a / Math.cos(_skewY) : matrix.b / Math.sin(_skewY);
         if(MathUtil.isEquivalent(_skewX,_skewY))
         {
            _rotation = _skewX;
            _skewX = _skewY = 0;
         }
         else
         {
            _rotation = 0;
         }
      }
      
      public function get transformationMatrix3D() : Matrix3D
      {
         if(_transformationMatrix3D == null)
         {
            _transformationMatrix3D = MatrixUtil.convertTo3D(_transformationMatrix);
         }
         if(_transformationChanged)
         {
            _transformationChanged = false;
            updateTransformationMatrices(_x,_y,_pivotX,_pivotY,_scaleX,_scaleY,_skewX,_skewY,_rotation,_transformationMatrix,_transformationMatrix3D);
         }
         return _transformationMatrix3D;
      }
      
      public function get is3D() : Boolean
      {
         return _is3D;
      }
      
      public function get useHandCursor() : Boolean
      {
         return _useHandCursor;
      }
      
      public function set useHandCursor(value:Boolean) : void
      {
         if(value == _useHandCursor)
         {
            return;
         }
         _useHandCursor = value;
         if(_useHandCursor)
         {
            addEventListener("touch",onTouch);
         }
         else
         {
            removeEventListener("touch",onTouch);
         }
      }
      
      private function onTouch(event:TouchEvent) : void
      {
         Mouse.cursor = event.interactsWith(this) ? "button" : "auto";
      }
      
      public function get bounds() : Rectangle
      {
         return getBounds(_parent);
      }
      
      public function get width() : Number
      {
         return getBounds(_parent,sHelperRect).width;
      }
      
      public function set width(value:Number) : void
      {
         var actualWidth:Number = NaN;
         var scaleIsNaN:Boolean = _scaleX != _scaleX;
         var scaleIsZero:Boolean = _scaleX < 1e-8 && _scaleX > -1e-8;
         if(scaleIsZero || scaleIsNaN)
         {
            scaleX = 1;
            actualWidth = width;
         }
         else
         {
            actualWidth = Math.abs(width / _scaleX);
         }
         if(actualWidth)
         {
            scaleX = value / actualWidth;
         }
      }
      
      public function get height() : Number
      {
         return getBounds(_parent,sHelperRect).height;
      }
      
      public function set height(value:Number) : void
      {
         var actualHeight:Number = NaN;
         var scaleIsNaN:Boolean = _scaleY != _scaleY;
         var scaleIsZero:Boolean = _scaleY < 1e-8 && _scaleY > -1e-8;
         if(scaleIsZero || scaleIsNaN)
         {
            scaleY = 1;
            actualHeight = height;
         }
         else
         {
            actualHeight = Math.abs(height / _scaleY);
         }
         if(actualHeight)
         {
            scaleY = value / actualHeight;
         }
      }
      
      public function get x() : Number
      {
         return _x;
      }
      
      public function set x(value:Number) : void
      {
         if(_x != value)
         {
            _x = value;
            setTransformationChanged();
         }
      }
      
      public function get y() : Number
      {
         return _y;
      }
      
      public function set y(value:Number) : void
      {
         if(_y != value)
         {
            _y = value;
            setTransformationChanged();
         }
      }
      
      public function get pivotX() : Number
      {
         return _pivotX;
      }
      
      public function set pivotX(value:Number) : void
      {
         if(_pivotX != value)
         {
            _pivotX = value;
            setTransformationChanged();
         }
      }
      
      public function get pivotY() : Number
      {
         return _pivotY;
      }
      
      public function set pivotY(value:Number) : void
      {
         if(_pivotY != value)
         {
            _pivotY = value;
            setTransformationChanged();
         }
      }
      
      public function get scaleX() : Number
      {
         return _scaleX;
      }
      
      public function set scaleX(value:Number) : void
      {
         if(_scaleX != value)
         {
            _scaleX = value;
            setTransformationChanged();
         }
      }
      
      public function get scaleY() : Number
      {
         return _scaleY;
      }
      
      public function set scaleY(value:Number) : void
      {
         if(_scaleY != value)
         {
            _scaleY = value;
            setTransformationChanged();
         }
      }
      
      public function get scale() : Number
      {
         return scaleX;
      }
      
      public function set scale(value:Number) : void
      {
         scaleX = scaleY = value;
      }
      
      public function get skewX() : Number
      {
         return _skewX;
      }
      
      public function set skewX(value:Number) : void
      {
         value = MathUtil.normalizeAngle(value);
         if(_skewX != value)
         {
            _skewX = value;
            setTransformationChanged();
         }
      }
      
      public function get skewY() : Number
      {
         return _skewY;
      }
      
      public function set skewY(value:Number) : void
      {
         value = MathUtil.normalizeAngle(value);
         if(_skewY != value)
         {
            _skewY = value;
            setTransformationChanged();
         }
      }
      
      public function get rotation() : Number
      {
         return _rotation;
      }
      
      public function set rotation(value:Number) : void
      {
         value = MathUtil.normalizeAngle(value);
         if(_rotation != value)
         {
            _rotation = value;
            setTransformationChanged();
         }
      }
      
      internal function get isRotated() : Boolean
      {
         return _rotation != 0 || _skewX != 0 || _skewY != 0;
      }
      
      public function get alpha() : Number
      {
         return _alpha;
      }
      
      public function set alpha(value:Number) : void
      {
         if(value != _alpha)
         {
            _alpha = value < 0 ? 0 : (value > 1 ? 1 : value);
            setRequiresRedraw();
         }
      }
      
      public function get visible() : Boolean
      {
         return _visible;
      }
      
      public function set visible(value:Boolean) : void
      {
         if(value != _visible)
         {
            _visible = value;
            setRequiresRedraw();
         }
      }
      
      public function get touchable() : Boolean
      {
         return _touchable;
      }
      
      public function set touchable(value:Boolean) : void
      {
         _touchable = value;
      }
      
      public function get blendMode() : String
      {
         return _blendMode;
      }
      
      public function set blendMode(value:String) : void
      {
         if(value != _blendMode)
         {
            _blendMode = value;
            setRequiresRedraw();
         }
      }
      
      public function get name() : String
      {
         return _name;
      }
      
      public function set name(value:String) : void
      {
         _name = value;
      }
      
      public function get filter() : FragmentFilter
      {
         return _filter;
      }
      
      public function set filter(value:FragmentFilter) : void
      {
         if(value != _filter)
         {
            if(_filter)
            {
               _filter.setTarget(null);
            }
            if(value)
            {
               value.setTarget(this);
            }
            _filter = value;
            setRequiresRedraw();
         }
      }
      
      public function get mask() : DisplayObject
      {
         return _mask;
      }
      
      public function set mask(value:DisplayObject) : void
      {
         if(_mask != value)
         {
            if(!sMaskWarningShown)
            {
               if(!SystemUtil.supportsDepthAndStencil)
               {
                  trace("[Starling] Full mask support requires \'depthAndStencil\' to be enabled in the application descriptor.");
               }
               sMaskWarningShown = true;
            }
            if(_mask)
            {
               _mask._maskee = null;
            }
            if(value)
            {
               value._maskee = this;
               value._hasVisibleArea = false;
            }
            _mask = value;
            setRequiresRedraw();
         }
      }
      
      public function get maskInverted() : Boolean
      {
         return _maskInverted;
      }
      
      public function set maskInverted(value:Boolean) : void
      {
         _maskInverted = value;
      }
      
      public function get parent() : DisplayObjectContainer
      {
         return _parent;
      }
      
      public function get base() : DisplayObject
      {
         var currentObject:DisplayObject = this;
         while(currentObject._parent)
         {
            currentObject = currentObject._parent;
         }
         return currentObject;
      }
      
      public function get root() : DisplayObject
      {
         var currentObject:DisplayObject = this;
         while(currentObject._parent)
         {
            if(currentObject._parent is Stage)
            {
               return currentObject;
            }
            currentObject = currentObject.parent;
         }
         return null;
      }
      
      public function get stage() : Stage
      {
         return this.base as Stage;
      }
   }
}

