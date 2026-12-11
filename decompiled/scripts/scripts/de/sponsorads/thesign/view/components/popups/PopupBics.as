package de.sponsorads.thesign.view.components.popups
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.controls.text.BitmapFontTextRenderer;
   import feathers.core.ITextRenderer;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.events.Event;
   
   public class PopupBics extends MainView
   {
      
      private var bics_needed:Number = 0;
      
      private var trans:Image;
      
      private var titleLabel:Label;
      
      private var textLabel:Label;
      
      public function PopupBics(param1:Number)
      {
         super();
         this.bics_needed = param1;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         var event:Event = param1;
         this.removeEventListener("addedToStage",onAddedToStage);
         trans = app.assets.getTextureAsImage("trans");
         trans.width = 440;
         trans.x = 0;
         trans.y = 0;
         trans.visible = false;
         addChild(trans);
         titleLabel = new Label();
         titleLabel.width = trans.width - 40;
         titleLabel.x = 20;
         titleLabel.y = 30 * app.config.stageScaleY;
         titleLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         titleLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",36,16777215,"center",7);
         titleLabel.textRendererProperties.wordWrap = true;
         titleLabel.text = app.langModel.getLang("bics_notenough");
         titleLabel.touchable = false;
         addChild(titleLabel);
         titleLabel.validate();
         textLabel = new Label();
         textLabel.width = trans.width - 40;
         textLabel.x = 20;
         textLabel.y = titleLabel.y + titleLabel.height + 30;
         textLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         textLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",26,16777215,"center",7);
         textLabel.textRendererProperties.wordWrap = true;
         textLabel.text = app.langModel.getLang("bics_missing").replace("%s",this.bics_needed);
         textLabel.touchable = false;
         addChild(textLabel);
         textLabel.validate();
         this.trans.height = this.height + 20 * app.config.stageScaleY;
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

