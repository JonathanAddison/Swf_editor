package starling.effects
{
   import flash.display3D.Context3D;
   
   public class LineGlitchEffect extends BaseFilterEffect
   {
      
      private static const RADIAN:Number = 0.017453292519943295;
      
      private var fc0:Vector.<Number> = new <Number>[1,1,1,2];
      
      public var _size:Number;
      
      public var _angle:Number;
      
      public var _distance:Number;
      
      public function LineGlitchEffect()
      {
         super();
      }
      
      override protected function createShaders() : void
      {
         this.fragmentShader = <![CDATA[
                mov ft2.x, fc0.y
                cos ft2.x, ft2.x
                mov ft2.y, fc0.y
                sin ft2.y, ft2.y
                
                mul ft2.z, v0.x, ft2.x
                mul ft1.x, v0.y, ft2.y
                add ft1.x, ft1.x, ft2.z
                
                neg ft2.y, ft2.y
                mul ft3.x, fc0.z, ft2.y
                mul ft3.y, fc0.z, ft2.x
                
                mov ft4.x, fc0.x
                mul ft4.x, ft4.x, fc0.w
                
                div ft5.x, ft1.x, ft4.x
                frc ft5.x, ft5.x
                mul ft5.x, ft5.x, ft4.x
                
                sub ft1.xy, v0.xy, ft3.xy
            ]]>  + tex("ft1","ft1.xy",0,this.texture) + (<![CDATA[
                
                add ft2.xy, v0.xy, ft3.xy
                
            ]]> ) + tex("ft2","ft2.xy",0,this.texture) + (<![CDATA[
                sge ft6, fc0.x, ft5.x
                mul ft6, ft6, ft1
                
                slt ft4, fc0.x, ft5.x
                mul ft4, ft4, ft2
                
                add ft6, ft6, ft4
                mov oc, ft6
            ]]>);
      }
      
      override protected function beforeDraw(param1:Context3D) : void
      {
         super.beforeDraw(param1);
         var _loc2_:Number = (this.texture.width + this.texture.height) * 0.5;
         this.fc0[0] = this._size / _loc2_;
         this.fc0[1] = this._angle * 0.017453292519943295;
         this.fc0[2] = this._distance;
         param1.setProgramConstantsFromVector("fragment",0,this.fc0,1);
      }
   }
}

