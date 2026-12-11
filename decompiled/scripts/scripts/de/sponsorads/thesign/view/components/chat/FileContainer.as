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
      
      public function FileContainer(param1:Object)
      {
         super();
         this.node = param1;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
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
         var _loc3_:RadialBlurFilter = null;
         if(starIcon && this.contains(starIcon))
         {
            this.removeChild(starIcon);
            starIcon = null;
            bg.filter = null;
         }
         var _loc1_:int = int(app.settingsModel.getSetting("premium_media"));
         var _loc2_:Boolean = app.settingsModel.hasPremium();
         if(_loc1_ == 1 && node.nodePayload.premium != null && node.nodePayload.premium == 1)
         {
            starIcon = app.assets.getTextureAsImage("star_icon");
            starIcon.width = 36 * app.config.stageScaleY;
            starIcon.height = 36 * app.config.stageScaleY;
            addChild(starIcon);
            starIcon.alignPivot("right","bottom");
            starIcon.x = bg.x + bg.width - 5 * app.config.stageScaleY;
            starIcon.y = bg.y + bg.height - 5 * app.config.stageScaleY;
            if(!_loc2_)
            {
               _loc3_ = new RadialBlurFilter(10,10,0.35);
               bg.filter = _loc3_;
            }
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

