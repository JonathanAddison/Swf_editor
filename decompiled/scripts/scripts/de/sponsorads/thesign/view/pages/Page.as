package de.sponsorads.thesign.view.pages
{
   import com.greensock.TweenLite;
   import de.sponsorads.thesign.view.MainView;
   
   public class Page extends MainView
   {
      
      public static const HIDE_FINISHED:String = "hideIsFinished";
      
      public function Page()
      {
         super();
      }
      
      public function hide(direction:String = "none") : void
      {
         var x:Number = 0;
         if(direction == "left")
         {
            x = this.width * -1;
         }
         else if(direction == "right")
         {
            x = this.width;
         }
         if(direction == "fade")
         {
            TweenLite.to(this,0.4,{
               "delay":0,
               "alpha":0,
               "onComplete":onHideFinished
            });
         }
         else if(x == 0)
         {
            onHideFinished();
         }
         else
         {
            TweenLite.to(this,0.4,{
               "delay":0,
               "x":x,
               "onComplete":onHideFinished
            });
         }
      }
      
      private function onHideFinished() : void
      {
         this.dispatchEventWith("hideIsFinished");
      }
      
      public function show(animation:String = "none") : void
      {
         var hideTweens:Array = TweenLite.getTweensOf(this,true);
         if(hideTweens != null && hideTweens.length > 0)
         {
            TweenLite.killTweensOf(this);
            this.onHideFinished();
         }
         this.x = 0;
         this.y = 0;
         this.visible = true;
         if(animation == "fade")
         {
            this.alpha = 0;
            TweenLite.to(this,1,{
               "delay":0,
               "alpha":1
            });
         }
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

