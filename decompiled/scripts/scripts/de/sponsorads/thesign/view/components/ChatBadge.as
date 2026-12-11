package de.sponsorads.thesign.view.components
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.events.Event;
   
   public class ChatBadge extends MainView
   {
      
      private var bg:Image;
      
      private var desc:Label;
      
      public function ChatBadge()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         bg = app.assets.getTextureAsImage("badge_bg");
         bg.width = 40 * app.config.stageScaleY;
         bg.height = 40 * app.config.stageScaleY;
         bg.x = 0;
         bg.y = 0;
         addChild(bg);
         desc = new Label();
         desc.width = bg.width;
         desc.x = -1;
         desc.y = 6 * app.config.stageScaleY;
         desc.text = "1";
         desc.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",26 * app.config.stageScaleY,16777215,"center",-4);
         desc.textRendererProperties.wordWrap = false;
         desc.touchable = false;
         addChild(desc);
      }
      
      public function setBadge(param1:String = "") : void
      {
         desc.text = param1;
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

