package starling.filters
{
   import starling.rendering.FilterEffect;
   import starling.rendering.Painter;
   import starling.textures.Texture;
   
   public class RadialBlurFilter extends FragmentFilter
   {
      
      private static const RADIAN:Number = 0.017453292519943295;
      
      private var _x:Number;
      
      private var _y:Number;
      
      private var _angle:Number;
      
      private var samples:int;
      
      private var passes:int;
      
      private var blurEffect:RadialBlurEffect;
      
      public function RadialBlurFilter(param1:Number, param2:Number, param3:Number, param4:int = 10, param5:int = 1)
      {
         super();
         this._x = param1;
         this._y = param2;
         this._angle = param3;
         this.samples = param4;
         this.passes = param5;
      }
      
      override public function get numPasses() : int
      {
         return this.passes;
      }
      
      override public function process(param1:Painter, param2:IFilterHelper, param3:Texture = null, param4:Texture = null, param5:Texture = null, param6:Texture = null) : Texture
      {
         var _loc9_:Texture = null;
         var _loc7_:Number = this.numPasses;
         var _loc8_:Texture = param3;
         while(_loc7_ > 0)
         {
            _loc9_ = _loc8_;
            _loc8_ = super.process(param1,param2,_loc9_);
            _loc7_--;
            if(_loc9_ != param3)
            {
               param2.putTexture(_loc9_);
            }
         }
         return _loc8_;
      }
      
      override protected function createEffect() : FilterEffect
      {
         this.blurEffect = new RadialBlurEffect(this.samples);
         this.blurEffect.cx = this._x;
         this.blurEffect.cy = this._y;
         this.blurEffect.angle = this._angle * 0.017453292519943295;
         return this.blurEffect;
      }
      
      public function get x() : Number
      {
         return this._x;
      }
      
      public function set x(param1:Number) : void
      {
         this._x = param1;
         applyProperty("cx",this._x);
      }
      
      public function get y() : Number
      {
         return this._y;
      }
      
      public function set y(param1:Number) : void
      {
         this._y = param1;
         applyProperty("cy",this._y);
      }
      
      public function get angle() : Number
      {
         return this._angle;
      }
      
      public function set angle(param1:Number) : void
      {
         this._angle = param1;
         applyProperty("angle",this._angle * 0.017453292519943295);
      }
      
      private function applyProperty(param1:String, param2:*) : void
      {
         if(this.blurEffect == null)
         {
            return;
         }
         this.blurEffect[param1] = param2;
         setRequiresRedraw();
      }
   }
}

import flash.display3D.Context3D;
import starling.rendering.FilterEffect;
import starling.rendering.Program;

class RadialBlurEffect extends FilterEffect
{
   
   public var angle:Number;
   
   public var cx:Number;
   
   public var cy:Number;
   
   private var samples:int;
   
   private var fc0:Vector.<Number> = new <Number>[0,1,0,0];
   
   private var fc1:Vector.<Number> = new <Number>[1,1,1,1];
   
   public function RadialBlurEffect(param1:int)
   {
      super();
      this.samples = param1;
   }
   
   override protected function createProgram() : Program
   {
      var _loc1_:String = createShader();
      return Program.fromSource("m44 op, va0, vc0 \nmov v0, va1",_loc1_);
   }
   
   override protected function beforeDraw(param1:Context3D) : void
   {
      super.beforeDraw(param1);
      this.fc0[3] = -this.samples * 0.5;
      this.fc1[0] = this.cx * this.texture.width / this.texture.root.nativeWidth;
      this.fc1[1] = this.cy * this.texture.height / this.texture.root.nativeHeight;
      this.fc1[2] = this.angle;
      this.fc1[3] = this.samples;
      param1.setProgramConstantsFromVector("fragment",0,this.fc0,1);
      param1.setProgramConstantsFromVector("fragment",1,this.fc1,1);
   }
   
   private function createShader() : String
   {
      var _loc2_:int = 0;
      var _loc1_:String = "";
      _loc1_ += "mov ft1.xyzw, fc0.xxxx \n";
      _loc1_ += "sub ft0.xy, v0.xy, fc1.xy \n";
      _loc1_ += "mov ft0.z, fc0.w \n";
      _loc2_ = 0;
      while(_loc2_ < this.samples)
      {
         _loc1_ += "mov ft2.x, fc1.z \n";
         _loc1_ += "div ft2.x, ft2.x, fc1.w \n";
         _loc1_ += "mul ft2.x, ft2.x, ft0.z \n";
         _loc1_ += "sin ft3.x, ft2.x \n";
         _loc1_ += "cos ft3.y, ft2.x \n";
         _loc1_ += "mul ft5.y, ft0.x, ft3.x \n";
         _loc1_ += "mul ft5.z, ft0.y, ft3.y \n";
         _loc1_ += "add ft5.y, ft5.y, ft5.z \n";
         _loc1_ += "neg ft3.x, ft3.x \n";
         _loc1_ += "mul ft5.x, ft0.x, ft3.y \n";
         _loc1_ += "mul ft5.w, ft0.y, ft3.x \n";
         _loc1_ += "add ft5.x, ft5.x, ft5.w \n";
         _loc1_ += "add ft5.xy, ft5.xy, fc1.xy \n";
         _loc1_ += "tex ft6, ft5.xy, fs0<2d, nomip, clamp> \n";
         _loc1_ += "add ft1, ft1, ft6 \n";
         _loc1_ += "add ft0.z, ft0.z, fc0.y \n";
         _loc2_++;
      }
      return _loc1_ + "div oc, ft1.xyzw, fc1.wwww \n";
   }
}
