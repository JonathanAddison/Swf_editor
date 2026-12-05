package de.sponsorads.thesign.view.components.minigame
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Button;
   import starling.display.Image;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   
   public class ChoiceListArrow extends MainView
   {
      
      public static const ARROW_CLICKED:String = "choiceListArrowClicked";
      
      public var direction:String;
      
      private var bg:Image;
      
      private var btn:Button;
      
      public function ChoiceListArrow(direction:String)
      {
         super();
         this.direction = direction;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         bg = app.assets.getTextureAsImage("trans_white");
         bg.width = 90 * app.config.stageScaleY;
         bg.height = 78 * app.config.stageScaleY;
         bg.x = 0;
         bg.y = 0;
         bg.alpha = 0;
         this.addChild(bg);
         btn = new Button();
         btn.width = 34 * app.config.stageScaleY;
         btn.height = 132 * app.config.stageScaleY;
         if(this.direction == "bwd")
         {
            btn.defaultSkin = app.assets.getTextureAsImage("arrow_bwd");
         }
         else
         {
            btn.defaultSkin = app.assets.getTextureAsImage("arrow_fwd");
         }
         addChild(btn);
         btn.alignPivot("center","center");
         btn.x = bg.width * 0.5;
         btn.y = bg.height * 0.5;
         this.addEventListener("touch",onArrowClicked);
      }
      
      private function onArrowClicked(evt:TouchEvent) : void
      {
         var touch:Touch = evt.getTouch(this);
         if(touch != null && touch.phase == "ended")
         {
            this.dispatchEventWith("choiceListArrowClicked",false,{"direction":this.direction});
         }
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

