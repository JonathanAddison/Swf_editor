package de.sponsorads.thesign.view.components.header
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   
   public class BackButton extends MainView
   {
      
      public static const BACK_CLICKED:String = "backClicked";
      
      private var bg:Image;
      
      private var backIcon:Image;
      
      private var backIconActive:Image;
      
      private var backLabel:Label;
      
      public function BackButton()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         bg = app.assets.getTextureAsImage("bg_clear");
         bg.x = 0;
         bg.y = 0;
         bg.alpha = 0;
         addChild(bg);
         backIcon = app.assets.getTextureAsImage("backbtn");
         backIcon.width = 50 * app.config.stageScaleY;
         backIcon.height = 50 * app.config.stageScaleY;
         backIcon.x = -10;
         backIcon.y = 28 * app.config.stageScaleY;
         addChild(backIcon);
         backIconActive = app.assets.getTextureAsImage("backbtn_active");
         backIconActive.width = 50 * app.config.stageScaleY;
         backIconActive.height = 50 * app.config.stageScaleY;
         backIconActive.x = -10;
         backIconActive.y = 28 * app.config.stageScaleY;
         addChild(backIconActive);
         backIconActive.visible = false;
         backLabel = new Label();
         backLabel.x = 35 * app.config.stageScaleY;
         backLabel.y = 35 * app.config.stageScaleY;
         backLabel.text = "";
         backLabel.textRendererProperties.wordWrap = false;
         addChild(backLabel);
         this.setLabel(app.langModel.getLang(""),16777215);
         this.addEventListener("touch",touchHandler);
      }
      
      public function playSound() : void
      {
         app.playSound("click");
      }
      
      private function touchHandler(evt:TouchEvent) : void
      {
         var touch:Touch = evt.getTouch(this);
         if(touch != null && touch.phase == "ended")
         {
            this.dispatchEventWith("backClicked");
         }
      }
      
      private function setBgSize() : void
      {
         bg.width = this.width;
         bg.height = 115 * app.config.stageScaleY;
      }
      
      public function setLabel(text:String = "", color:uint = 0, is_active:Boolean = false) : void
      {
         backLabel.text = text;
         if(color != 0)
         {
            backLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",30 * app.config.stageScaleY,color,"left",-4);
         }
         backLabel.validate();
         if(is_active)
         {
            backIcon.visible = false;
            backIconActive.visible = true;
         }
         else
         {
            backIcon.visible = true;
            backIconActive.visible = false;
         }
         this.setBgSize();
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

