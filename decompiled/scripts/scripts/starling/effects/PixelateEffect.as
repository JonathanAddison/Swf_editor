package starling.effects
{
   import flash.display3D.Context3D;
   
   public class PixelateEffect extends BaseFilterEffect
   {
      
      private var fc0:Vector.<Number> = new <Number>[1,1,1,1];
      
      public var _sizeX:int;
      
      public var _sizeY:int;
      
      public function PixelateEffect()
      {
         super();
      }
      
      override protected function createShaders() : void
      {
         this.fragmentShader = <![CDATA[
                div ft0.xy, v0.xy, fc0.xy
                frc ft1.xy, ft0.xy
                sub ft0.xy, ft0.xy, ft1.xy
                mul ft0.xy, ft0.xy, fc0.xy
                add ft0.xy, ft0.xy, fc0.zw
            ]]>  + tex("oc","ft0.xy",0,this.texture);
      }
      
      override protected function beforeDraw(context:Context3D) : void
      {
         super.beforeDraw(context);
         this.fc0[0] = this._sizeX / this.texture.width;
         this.fc0[1] = this._sizeY / this.texture.height;
         this.fc0[2] = this.fc0[0] * 0.5;
         this.fc0[3] = this.fc0[1] * 0.5;
         context.setProgramConstantsFromVector("fragment",0,this.fc0,1);
      }
   }
}

