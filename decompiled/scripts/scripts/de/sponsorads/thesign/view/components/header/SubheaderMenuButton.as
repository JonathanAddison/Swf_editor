package de.sponsorads.thesign.view.components.header
{
   import de.sponsorads.thesign.view.MainView;
   import starling.display.Image;
   import starling.events.Event;
   
   public class SubheaderMenuButton extends MainView
   {
      
      private var bg:Image;
      
      private var fg:Image;
      
      public function SubheaderMenuButton()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         bg = app.assets.getTextureAsImage("bg");
         bg.width = 50 * app.config.stageScaleX;
         bg.height = 90 * app.config.stageScaleY - 15 * app.config.stageScaleY;
         bg.x = 0;
         bg.y = 0;
         bg.alpha = 0;
         addChild(bg);
         fg = app.assets.getTextureAsImage("subheader_menu_bg");
         fg.width = 80 * app.config.stageScaleY;
         fg.height = bg.height;
         fg.x = 0;
         fg.y = 0;
         addChild(fg);
         fg.alignPivot("right","top");
         fg.x = this.width;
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

