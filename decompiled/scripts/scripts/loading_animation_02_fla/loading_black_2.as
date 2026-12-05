package loading_animation_02_fla
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol8")]
   public dynamic class loading_black_2 extends MovieClip
   {
      
      public function loading_black_2()
      {
         super();
         addFrameScript(32,this.frame33);
      }
      
      internal function frame33() : *
      {
         gotoAndPlay(1);
      }
   }
}

