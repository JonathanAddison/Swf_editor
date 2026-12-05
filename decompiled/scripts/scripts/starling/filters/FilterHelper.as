package starling.filters
{
   import flash.geom.Matrix3D;
   import flash.geom.Rectangle;
   import starling.core.Starling;
   import starling.core.starling_internal;
   import starling.display.DisplayObject;
   import starling.textures.SubTexture;
   import starling.textures.Texture;
   import starling.utils.MathUtil;
   import starling.utils.Pool;
   
   use namespace starling_internal;
   
   internal class FilterHelper implements IFilterHelper
   {
      
      private var _width:Number;
      
      private var _height:Number;
      
      private var _nativeWidth:int;
      
      private var _nativeHeight:int;
      
      private var _pool:Vector.<Texture>;
      
      private var _usePotTextures:Boolean;
      
      private var _textureFormat:String;
      
      private var _preferredScale:Number;
      
      private var _scale:Number;
      
      private var _sizeStep:int;
      
      private var _numPasses:int;
      
      private var _projectionMatrix:Matrix3D;
      
      private var _renderTarget:Texture;
      
      private var _targetBounds:Rectangle;
      
      private var _target:DisplayObject;
      
      private var _clipRect:Rectangle;
      
      private var sRegion:Rectangle = new Rectangle();
      
      public function FilterHelper(textureFormat:String = "bgra")
      {
         super();
         _usePotTextures = Starling.current.profile == "baselineConstrained";
         _preferredScale = Starling.contentScaleFactor;
         _textureFormat = textureFormat;
         _sizeStep = 64;
         _pool = new Vector.<Texture>(0);
         _projectionMatrix = new Matrix3D();
         _targetBounds = new Rectangle();
         setSize(_sizeStep,_sizeStep);
      }
      
      public function dispose() : void
      {
         Pool.putRectangle(_clipRect);
         _clipRect = null;
         purge();
      }
      
      public function start(numPasses:int, drawLastPassToBackBuffer:Boolean) : void
      {
         _numPasses = drawLastPassToBackBuffer ? numPasses : -1;
      }
      
      public function getTexture(resolution:Number = 1) : Texture
      {
         var texture:Texture = null;
         var subTexture:SubTexture = null;
         if(_numPasses >= 0)
         {
            if(_numPasses-- == 0)
            {
               return null;
            }
         }
         if(_pool.length)
         {
            texture = _pool.pop();
         }
         else
         {
            texture = Texture.empty(_nativeWidth / _scale,_nativeHeight / _scale,true,false,true,_scale,_textureFormat);
         }
         if(!MathUtil.isEquivalent(texture.width,_width,0.1) || !MathUtil.isEquivalent(texture.height,_height,0.1) || !MathUtil.isEquivalent(texture.scale,_scale * resolution))
         {
            sRegion.setTo(0,0,_width * resolution,_height * resolution);
            subTexture = texture as SubTexture;
            if(subTexture)
            {
               subTexture.setTo(texture.root,sRegion,true,null,false,resolution);
            }
            else
            {
               texture = new SubTexture(texture.root,sRegion,true,null,false,resolution);
            }
         }
         texture.root.clear();
         return texture;
      }
      
      public function putTexture(texture:Texture) : void
      {
         if(texture)
         {
            if(texture.root.nativeWidth == _nativeWidth && texture.root.nativeHeight == _nativeHeight)
            {
               _pool.insertAt(_pool.length,texture);
            }
            else
            {
               texture.dispose();
            }
         }
      }
      
      public function purge() : void
      {
         var i:int = 0;
         var len:int = 0;
         i = 0;
         len = int(_pool.length);
         while(i < len)
         {
            _pool[i].dispose();
            i++;
         }
         _pool.length = 0;
      }
      
      private function setSize(width:Number, height:Number) : void
      {
         var factor:Number = NaN;
         var newScale:Number = _preferredScale;
         var maxNativeSize:int = Texture.getMaxSize(_textureFormat);
         var newNativeWidth:int = getNativeSize(width,newScale);
         var newNativeHeight:int = getNativeSize(height,newScale);
         if(newNativeWidth > maxNativeSize || newNativeHeight > maxNativeSize)
         {
            factor = maxNativeSize / Math.max(newNativeWidth,newNativeHeight);
            newNativeWidth *= factor;
            newNativeHeight *= factor;
            newScale *= factor;
         }
         if(_nativeWidth != newNativeWidth || _nativeHeight != newNativeHeight || _scale != newScale)
         {
            purge();
            _scale = newScale;
            _nativeWidth = newNativeWidth;
            _nativeHeight = newNativeHeight;
         }
         _width = width;
         _height = height;
      }
      
      private function getNativeSize(size:Number, textureScale:Number) : int
      {
         var nativeSize:Number = size * textureScale;
         if(_usePotTextures)
         {
            return nativeSize > _sizeStep ? MathUtil.getNextPowerOfTwo(nativeSize) : _sizeStep;
         }
         return Math.ceil(nativeSize / _sizeStep) * _sizeStep;
      }
      
      public function get projectionMatrix3D() : Matrix3D
      {
         return _projectionMatrix;
      }
      
      public function set projectionMatrix3D(value:Matrix3D) : void
      {
         _projectionMatrix.copyFrom(value);
      }
      
      public function get renderTarget() : Texture
      {
         return _renderTarget;
      }
      
      public function set renderTarget(value:Texture) : void
      {
         _renderTarget = value;
      }
      
      public function get clipRect() : Rectangle
      {
         return _clipRect;
      }
      
      public function set clipRect(value:Rectangle) : void
      {
         if(value)
         {
            if(_clipRect)
            {
               _clipRect.copyFrom(value);
            }
            else
            {
               _clipRect = Pool.getRectangle(value.x,value.y,value.width,value.height);
            }
         }
         else if(_clipRect)
         {
            Pool.putRectangle(_clipRect);
            _clipRect = null;
         }
      }
      
      public function get targetBounds() : Rectangle
      {
         return _targetBounds;
      }
      
      public function set targetBounds(value:Rectangle) : void
      {
         _targetBounds.copyFrom(value);
         setSize(value.width,value.height);
      }
      
      public function get target() : DisplayObject
      {
         return _target;
      }
      
      public function set target(value:DisplayObject) : void
      {
         _target = value;
      }
      
      public function get textureScale() : Number
      {
         return _preferredScale;
      }
      
      public function set textureScale(value:Number) : void
      {
         _preferredScale = value > 0 ? value : Starling.contentScaleFactor;
      }
      
      public function get textureFormat() : String
      {
         return _textureFormat;
      }
      
      public function set textureFormat(value:String) : void
      {
         _textureFormat = value;
      }
   }
}

