package de.sponsorads.thesign.view.components.chat
{
   import de.sponsorads.thesign.view.MainView;
   import starling.display.Image;
   import starling.events.Event;
   import starling.filters.RadialBlurFilter;
   
   public class FileContainer extends MainView
   {
      
      public var node:Object;
      
      public var bg:Image;
      
      public var fg:Image;
      
      public var starIcon:Image;
      
      public function FileContainer(node:Object)
      {
         super();
         this.node = node;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         if(node.nodePayload.type != null && node.nodePayload.type == "sticker")
         {
            bg = app.assets.getTextureAsImage(node.nodePayload.filename);
            bg.width = 150 * app.config.stageScaleY;
            bg.height = 150 * app.config.stageScaleY;
         }
         else
         {
            bg = app.assets.getTextureAsImage(node.nodePayload.preview);
            bg.width = 168 * app.config.stageScaleY;
            bg.height = 211 * app.config.stageScaleY;
         }
         bg.x = 0;
         bg.y = 0;
         this.addChild(bg);
         if(node.nodePayload.lock != null && node.nodePayload.lock != "normal")
         {
            fg = app.assets.getTextureAsImage(node.nodePayload.lock);
            fg.x = 0;
            fg.y = 0;
            fg.width = 168 * app.config.stageScaleY;
            fg.height = 211 * app.config.stageScaleY;
            this.addChild(fg);
         }
         setPremium();
      }
      
      public function setPremium() : void
      {
         var blurFilter:RadialBlurFilter = null;
         if(starIcon && this.contains(starIcon))
         {
            this.removeChild(starIcon);
            starIcon = null;
            bg.filter = null;
         }
         var premium_active:int = int(app.settingsModel.getSetting("premium_media"));
         var premium:Boolean = app.settingsModel.hasPremium();
         if(premium_active == 1 && node.nodePayload.premium != null && node.nodePayload.premium == 1)
         {
            starIcon = app.assets.getTextureAsImage("star_icon");
            starIcon.width = 36 * app.config.stageScaleY;
            starIcon.height = 36 * app.config.stageScaleY;
            addChild(starIcon);
            starIcon.alignPivot("right","bottom");
            starIcon.x = bg.x + bg.width - 5 * app.config.stageScaleY;
            starIcon.y = bg.y + bg.height - 5 * app.config.stageScaleY;
            if(!premium)
            {
               blurFilter = new RadialBlurFilter(10,10,0.35);
               bg.filter = blurFilter;
            }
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

