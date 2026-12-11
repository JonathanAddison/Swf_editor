package de.sponsorads.thesign.view.components.header
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Button;
   import starling.display.Image;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   
   public class ContactAddButton extends MainView
   {
      
      public static const CONTACTADD_CLICKED:String = "contactAddClicked";
      
      private var bg:Image;
      
      private var btn:Button;
      
      public function ContactAddButton()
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
         btn = new Button();
         btn.width = 43 * app.config.stageScaleY;
         btn.height = 43 * app.config.stageScaleY;
         btn.x = 22 * app.config.stageScaleY;
         btn.y = 30 * app.config.stageScaleY;
         btn.name = "contactAdd";
         btn.defaultSkin = app.assets.getTextureAsImage("contact_add_button");
         addChild(btn);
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
            this.dispatchEventWith("contactAddClicked");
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

