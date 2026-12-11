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
      
      public function hide(param1:String = "none") : void
      {
         var _loc2_:Number = 0;
         if(param1 == "left")
         {
            _loc2_ = this.width * -1;
         }
         else if(param1 == "right")
         {
            _loc2_ = this.width;
         }
         if(param1 == "fade")
         {
            TweenLite.to(this,0.4,{
               "delay":0,
               "alpha":0,
               "onComplete":onHideFinished
            });
         }
         else if(_loc2_ == 0)
         {
            onHideFinished();
         }
         else
         {
            TweenLite.to(this,0.4,{
               "delay":0,
               "x":_loc2_,
               "onComplete":onHideFinished
            });
         }
      }
      
      private function onHideFinished() : void
      {
         this.dispatchEventWith("hideIsFinished");
      }
      
      public function show(param1:String = "none") : void
      {
         var _loc2_:Array = TweenLite.getTweensOf(this,true);
         if(_loc2_ != null && _loc2_.length > 0)
         {
            TweenLite.killTweensOf(this);
            this.onHideFinished();
         }
         this.x = 0;
         this.y = 0;
         this.visible = true;
         if(param1 == "fade")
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

