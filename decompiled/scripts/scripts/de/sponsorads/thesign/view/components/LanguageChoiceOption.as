package de.sponsorads.thesign.view.components
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.controls.text.BitmapFontTextRenderer;
   import feathers.core.ITextRenderer;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.events.Event;
   
   public class LanguageChoiceOption extends MainView
   {
      
      public var language:String;
      
      private var bg:Image;
      
      private var highlightBg:Image;
      
      private var textLabel:Label;
      
      private var _selected:Boolean = false;
      
      public function LanguageChoiceOption(param1:String)
      {
         super();
         this.language = param1;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         var event:Event = param1;
         this.removeEventListener("addedToStage",onAddedToStage);
         bg = app.assets.getTextureAsImage("flag_choice_" + language);
         bg.x = 11 * app.config.stageScaleY;
         bg.y = 11 * app.config.stageScaleY;
         bg.width = 280 * app.config.stageScaleY;
         bg.height = 171 * app.config.stageScaleY;
         addChild(bg);
         textLabel = new Label();
         textLabel.width = bg.width;
         textLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         textLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",36 * app.config.stageScaleY,16777215,"center",7);
         textLabel.textRendererProperties.wordWrap = true;
         if(this.language == "de")
         {
            textLabel.text = "DEUTSCH";
         }
         else if(this.language == "en")
         {
            textLabel.text = "ENGLISH";
         }
         else if(this.language == "fr")
         {
            textLabel.text = "FRANÇAIS";
         }
         else if(this.language == "es")
         {
            textLabel.text = "ESPAÑOL";
         }
         textLabel.touchable = false;
         addChild(textLabel);
         textLabel.validate();
         textLabel.alignPivot("left","bottom");
         textLabel.x = bg.x;
         textLabel.y = bg.y + bg.height - 3 * app.config.stageScaleY;
         highlightBg = app.assets.getTextureAsImage("flag_choice_marked");
         highlightBg.x = 0;
         highlightBg.y = 0;
         highlightBg.width = 300 * app.config.stageScaleY;
         highlightBg.height = 193 * app.config.stageScaleY;
         addChild(highlightBg);
         this.selected = false;
      }
      
      public function get selected() : Boolean
      {
         return this._selected;
      }
      
      public function set selected(param1:Boolean) : void
      {
         this._selected = param1;
         if(this._selected)
         {
            highlightBg.visible = true;
         }
         else
         {
            highlightBg.visible = false;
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

