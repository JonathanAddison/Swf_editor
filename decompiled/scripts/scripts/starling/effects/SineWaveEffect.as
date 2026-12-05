package starling.effects
{
   import flash.display3D.Context3D;
   
   public class SineWaveEffect extends BaseFilterEffect
   {
      
      private var fc0:Vector.<Number> = new <Number>[1,1,1,1];
      
      private var fc1:Vector.<Number> = new <Number>[1,1,1,1];
      
      public var _amplitude:Number;
      
      public var _ticker:Number;
      
      public var _frequency:Number;
      
      public var _isHorizontal:Boolean;
      
      public var _alpha:Number;
      
      public function SineWaveEffect()
      {
         super();
      }
      
      override protected function createShaders() : void
      {
         this.fragmentShader = <![CDATA[
                mov ft0, v0
                sub ft1.xy, v0.xy, fc0.zz
                mul ft1.xy, ft1.xy, fc0.ww
                sin ft1.xy, ft1.xy
                mul ft1.xy, ft1.xy, fc0.yy
                
                // horizontal
                mul ft2.x, ft1.y, fc1.x
                add ft0.x, ft0.x, ft2.x
                
                // vertical
                mul ft2.x, ft1.x, fc1.y
                add ft0.y, ft0.y, ft2.x
            ]]> + tex("ft3","ft0",0,this.texture) + (<![CDATA[
                // multiply by alpha
                mul ft3, ft3, fc1.z
                mov oc, ft3
            ]]>);
      }
      
      override protected function beforeDraw(context:Context3D) : void
      {
         super.beforeDraw(context);
         this.fc0[1] = this._amplitude / this.texture.height;
         this.fc0[2] = this._ticker;
         this.fc0[3] = this._frequency;
         this.fc1[0] = int(this._isHorizontal);
         this.fc1[1] = int(!this._isHorizontal);
         this.fc1[2] = this._alpha;
         context.setProgramConstantsFromVector("fragment",0,this.fc0,1);
         context.setProgramConstantsFromVector("fragment",1,this.fc1,1);
      }
   }
}

