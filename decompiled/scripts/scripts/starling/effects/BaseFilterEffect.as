package starling.effects
{
   import starling.rendering.FilterEffect;
   import starling.rendering.Program;
   import starling.utils.RenderUtil;
   
   public class BaseFilterEffect extends FilterEffect
   {
      
      protected var fragmentShader:String;
      
      protected var vertexShader:String = "m44 op, va0, vc0 \nmov v0, va1";
      
      public function BaseFilterEffect()
      {
         super();
      }
      
      override protected function createProgram() : Program
      {
         createShaders();
         return Program.fromSource(this.vertexShader,this.fragmentShader);
      }
      
      protected function createShaders() : void
      {
         this.fragmentShader = RenderUtil.createAGALTexOperation("oc","v0",0,this.texture);
      }
   }
}

