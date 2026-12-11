package de.sponsorads.thesign.view.components.chat
{
   import com.greensock.TweenLite;
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Button;
   import starling.events.Event;
   
   public class ButtonTop extends MainView
   {
      
      public static const SCROLL_BOTTOM:String = "scrollToBottom";
      
      private var button:Button;
      
      public function ButtonTop()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         button = new Button();
         button.width = 115;
         button.height = 80;
         button.x = 0;
         button.y = 0;
         button.name = "top";
         button.defaultSkin = app.assets.getTextureAsImage("button_top");
         button.addEventListener("triggered",onGotoTop);
         addChild(button);
         this.scaleX = 1 * app.config.stageScaleY;
         this.scaleY = 1 * app.config.stageScaleY;
      }
      
      private function onGotoTop(param1:Event) : void
      {
         this.playSound();
         this.dispatchEventWith("scrollToBottom");
      }
      
      public function show(param1:Boolean) : void
      {
         if(param1 && !this.visible)
         {
            this.alpha = 0;
            this.visible = true;
            TweenLite.to(this,0.2,{"alpha":1});
         }
         else if(!param1 && this.visible)
         {
            TweenLite.to(this,0.2,{
               "alpha":0,
               "onComplete":onHideFinished
            });
         }
      }
      
      private function onHideFinished() : void
      {
         this.visible = false;
      }
      
      private function playSound() : void
      {
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

