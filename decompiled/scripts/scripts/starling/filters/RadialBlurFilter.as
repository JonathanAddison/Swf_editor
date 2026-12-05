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
      
      public function RadialBlurFilter(x:Number, y:Number, angle:Number, samples:int = 10, passes:int = 1)
      {
         super();
         this._x = x;
         this._y = y;
         this._angle = angle;
         this.samples = samples;
         this.passes = passes;
      }
      
      override public function get numPasses() : int
      {
         return this.passes;
      }
      
      override public function process(painter:Painter, helper:IFilterHelper, input0:Texture = null, input1:Texture = null, input2:Texture = null, input3:Texture = null) : Texture
      {
         var inTexture:Texture = null;
         var p:Number = this.numPasses;
         var outTexture:Texture = input0;
         while(p > 0)
         {
            inTexture = outTexture;
            outTexture = super.process(painter,helper,inTexture);
            p--;
            if(inTexture != input0)
            {
               helper.putTexture(inTexture);
            }
         }
         return outTexture;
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
      
      public function set x(value:Number) : void
      {
         this._x = value;
         applyProperty("cx",this._x);
      }
      
      public function get y() : Number
      {
         return this._y;
      }
      
      public function set y(value:Number) : void
      {
         this._y = value;
         applyProperty("cy",this._y);
      }
      
      public function get angle() : Number
      {
         return this._angle;
      }
      
      public function set angle(value:Number) : void
      {
         this._angle = value;
         applyProperty("angle",this._angle * 0.017453292519943295);
      }
      
      private function applyProperty(prop:String, value:*) : void
      {
         if(this.blurEffect == null)
         {
            return;
         }
         this.blurEffect[prop] = value;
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
   
   public function RadialBlurEffect(samples:int)
   {
      super();
      this.samples = samples;
   }
   
   override protected function createProgram() : Program
   {
      var agal:String = createShader();
      return Program.fromSource("m44 op, va0, vc0 \nmov v0, va1",agal);
   }
   
   override protected function beforeDraw(context:Context3D) : void
   {
      super.beforeDraw(context);
      this.fc0[3] = -this.samples * 0.5;
      this.fc1[0] = this.cx * this.texture.width / this.texture.root.nativeWidth;
      this.fc1[1] = this.cy * this.texture.height / this.texture.root.nativeHeight;
      this.fc1[2] = this.angle;
      this.fc1[3] = this.samples;
      context.setProgramConstantsFromVector("fragment",0,this.fc0,1);
      context.setProgramConstantsFromVector("fragment",1,this.fc1,1);
   }
   
   private function createShader() : String
   {
      var i:int = 0;
      var s:String = "";
      s += "mov ft1.xyzw, fc0.xxxx \n";
      s += "sub ft0.xy, v0.xy, fc1.xy \n";
      s += "mov ft0.z, fc0.w \n";
      for(i = 0; i < this.samples; )
      {
         s += "mov ft2.x, fc1.z \n";
         s += "div ft2.x, ft2.x, fc1.w \n";
         s += "mul ft2.x, ft2.x, ft0.z \n";
         s += "sin ft3.x, ft2.x \n";
         s += "cos ft3.y, ft2.x \n";
         s += "mul ft5.y, ft0.x, ft3.x \n";
         s += "mul ft5.z, ft0.y, ft3.y \n";
         s += "add ft5.y, ft5.y, ft5.z \n";
         s += "neg ft3.x, ft3.x \n";
         s += "mul ft5.x, ft0.x, ft3.y \n";
         s += "mul ft5.w, ft0.y, ft3.x \n";
         s += "add ft5.x, ft5.x, ft5.w \n";
         s += "add ft5.xy, ft5.xy, fc1.xy \n";
         s += "tex ft6, ft5.xy, fs0<2d, nomip, clamp> \n";
         s += "add ft1, ft1, ft6 \n";
         s += "add ft0.z, ft0.z, fc0.y \n";
         i++;
      }
      return s + "div oc, ft1.xyzw, fc1.wwww \n";
   }
}
