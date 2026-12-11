package de.sponsorads.thesign.view.components.header
{
   import de.sponsorads.thesign.view.MainView;
   import starling.display.Image;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   
   public class ContactDetailsButton extends MainView
   {
      
      public static const CONTACTDETAILS_CLICKED:String = "contactDetailsClicked";
      
      private var bg:Image;
      
      private var icon:Image;
      
      public function ContactDetailsButton()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         bg = app.assets.getTextureAsImage("bg_clear");
         bg.x = 0;
         bg.y = 0;
         bg.alpha = 0;
         addChild(bg);
         icon = app.assets.getTextureAsImage("gallerybtn");
         icon.width = 50 * app.config.stageScaleY;
         icon.height = 50 * app.config.stageScaleY;
         icon.x = 0;
         icon.y = 30 * app.config.stageScaleY;
         addChild(icon);
         this.setBgSize();
         this.addEventListener("touch",touchHandler);
      }
      
      public function playSound() : void
      {
         app.playSound("click");
      }
      
      private function setBgSize() : void
      {
         bg.width = this.width;
         bg.height = 115 * app.config.stageScaleY;
      }
      
      private function touchHandler(param1:TouchEvent) : void
      {
         var _loc2_:Touch = param1.getTouch(this);
         if(_loc2_ != null && _loc2_.phase == "ended")
         {
            this.playSound();
            this.dispatchEventWith("contactDetailsClicked");
         }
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

