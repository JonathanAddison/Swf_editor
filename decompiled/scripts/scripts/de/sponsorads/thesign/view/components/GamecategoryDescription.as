package de.sponsorads.thesign.view.components
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.events.Event;
   
   public class GamecategoryDescription extends MainView
   {
      
      private var categoryFinishedIcon:Image;
      
      private var titleLabel:Label;
      
      public var category:Object;
      
      public function GamecategoryDescription(category:Object)
      {
         super();
         this.category = category;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         app.log("GamecategoryDescription onAddedToStage");
         this.removeEventListener("addedToStage",onAddedToStage);
         categoryFinishedIcon = app.assets.getTextureAsImage("minigame_abgeschlossen");
         categoryFinishedIcon.width = 120 * app.config.stageScaleY;
         categoryFinishedIcon.height = 120 * app.config.stageScaleY;
         categoryFinishedIcon.alignPivot("center","top");
         addChild(categoryFinishedIcon);
         categoryFinishedIcon.x = app.config.stageWidth * 0.5;
         categoryFinishedIcon.y = 0;
         titleLabel = new Label();
         titleLabel.width = app.config.stageWidth - 40 * app.config.stageScaleY;
         titleLabel.x = 20 * app.config.stageScaleY;
         titleLabel.y = categoryFinishedIcon.y + categoryFinishedIcon.height + 20 * app.config.stageScaleY;
         titleLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",24 * app.config.stageScaleY,13544701,"center",2);
         titleLabel.textRendererProperties.wordWrap = true;
         titleLabel.text = app.langModel.getLang(this.category.name);
         addChild(titleLabel);
         titleLabel.validate();
         checkCategoryState();
      }
      
      public function checkCategoryState() : void
      {
         if(category.active == 0)
         {
            categoryFinishedIcon.visible = true;
         }
         else
         {
            categoryFinishedIcon.visible = false;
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

