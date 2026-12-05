package de.sponsorads.thesign.view.components.menu
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.controls.text.BitmapFontTextRenderer;
   import feathers.core.ITextRenderer;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.events.Event;
   
   public class MenuOverlayButton extends MainView
   {
      
      private var text:String;
      
      public var menuType:String;
      
      private var color:uint;
      
      private var line:Image;
      
      private var textLabel:Label;
      
      public function MenuOverlayButton(text:String, menuType:String, color:uint = 16777215)
      {
         super();
         this.text = text;
         this.menuType = menuType;
         this.color = color;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         textLabel = new Label();
         textLabel.y = 0;
         textLabel.width = app.config.stageWidth;
         textLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         textLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",30 * app.config.stageScaleY,this.color,"center",7);
         textLabel.textRendererProperties.wordWrap = true;
         textLabel.text = this.text;
         addChild(textLabel);
         textLabel.validate();
         line = app.assets.getTextureAsImage("seperator");
         line.width = app.config.stageWidth;
         line.height = 2 * app.config.stageScaleY;
         line.x = 0;
         line.y = textLabel.y + textLabel.height + 30 * app.config.stageScaleY;
         line.color = 4079166;
         addChild(line);
      }
      
      public function setText(newText:String) : void
      {
         this.text = newText;
         this.textLabel.text = this.text;
         textLabel.validate();
         line.y = textLabel.y + textLabel.height + 30 * app.config.stageScaleY;
      }
      
      public function setType(newType:String) : void
      {
         this.menuType = newType;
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

