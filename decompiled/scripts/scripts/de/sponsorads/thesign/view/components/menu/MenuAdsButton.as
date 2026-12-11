package de.sponsorads.thesign.view.components.menu
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.controls.text.BitmapFontTextRenderer;
   import feathers.core.ITextRenderer;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.events.Event;
   
   public class MenuAdsButton extends MainView
   {
      
      public var menuType:String = "ads";
      
      private var line:Image;
      
      private var textLabel:Label;
      
      public function MenuAdsButton()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         var event:Event = param1;
         this.removeEventListener("addedToStage",onAddedToStage);
         textLabel = new Label();
         textLabel.y = 0;
         textLabel.width = app.config.stageWidth;
         textLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         textLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",30 * app.config.stageScaleY,0,"center",7);
         textLabel.textRendererProperties.wordWrap = true;
         textLabel.text = "";
         addChild(textLabel);
         this.updateLabel();
         textLabel.validate();
         line = app.assets.getTextureAsImage("seperator");
         line.width = app.config.stageWidth;
         line.height = 2 * app.config.stageScaleY;
         line.x = 0;
         line.y = textLabel.y + textLabel.height + 30 * app.config.stageScaleY;
         line.color = 4079166;
         addChild(line);
         app.addEventListener("adIsReady",onAdReady);
         app.addEventListener("adHasBeenFinished",onAdFinished);
      }
      
      private function onAdFinished(param1:Event) : void
      {
         this.updateLabel();
      }
      
      private function onAdReady(param1:Event) : void
      {
         this.updateLabel();
      }
      
      private function updateLabel() : void
      {
         if(app.isAdReady("default"))
         {
            textLabel.text = "Werbung anschauen";
         }
         else
         {
            textLabel.text = "Bitte warten";
         }
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         app.removeEventListener("adIsReady",onAdReady);
         app.removeEventListener("adHasBeenFinished",onAdFinished);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

