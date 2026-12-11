package de.sponsorads.thesign.view.components
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Button;
   import starling.display.Image;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   
   public class PurchaseOverlayCloseButton extends MainView
   {
      
      public static const BUTTON_CLICKED:String = "purchaseOverlayCloseClicked";
      
      private var bg:Image;
      
      private var closeBtn:Button;
      
      public function PurchaseOverlayCloseButton()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         bg = app.assets.getTextureAsImage("trans");
         bg.width = 121 * app.config.stageScaleY;
         bg.height = 76 * app.config.stageScaleY;
         bg.x = 0;
         bg.y = 0;
         bg.alpha = 0;
         addChild(bg);
         closeBtn = new Button();
         closeBtn.width = 31 * app.config.stageScaleY;
         closeBtn.height = 36 * app.config.stageScaleY;
         closeBtn.defaultSkin = app.assets.getTextureAsImage("btn_close");
         addChild(closeBtn);
         closeBtn.alignPivot("right","center");
         closeBtn.x = bg.width - 25 * app.config.stageScaleY;
         closeBtn.y = bg.height * 0.5;
         this.addEventListener("touch",touchHandlerBg);
      }
      
      private function touchHandlerBg(param1:TouchEvent) : void
      {
         var _loc2_:Touch = param1.getTouch(this);
         if(_loc2_ != null && _loc2_.phase == "ended")
         {
            this.dispatchEventWith("purchaseOverlayCloseClicked");
         }
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         bg.removeEventListener("touch",touchHandlerBg);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

