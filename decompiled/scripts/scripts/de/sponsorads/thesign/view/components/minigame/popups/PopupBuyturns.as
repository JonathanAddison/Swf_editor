package de.sponsorads.thesign.view.components.minigame.popups
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.controls.text.BitmapFontTextRenderer;
   import feathers.core.ITextRenderer;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.events.Event;
   
   public class PopupBuyturns extends MainView
   {
      
      private var trans:Image;
      
      private var textLabel:Label;
      
      public function PopupBuyturns()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         var turns_amount:int;
         var turns_price:int;
         var event:Event = param1;
         this.removeEventListener("addedToStage",onAddedToStage);
         trans = app.assets.getTextureAsImage("trans");
         trans.width = 440;
         trans.x = 0;
         trans.y = 0;
         trans.visible = false;
         addChild(trans);
         turns_amount = int(app.settingsModel.getSetting("turns_buy_amount"));
         turns_price = int(app.settingsModel.getSetting("turns_buy_price"));
         textLabel = new Label();
         textLabel.width = trans.width - 40;
         textLabel.x = 20;
         textLabel.y = 30;
         textLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         textLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",28,9237228,"center",7);
         textLabel.textRendererProperties.wordWrap = true;
         textLabel.text = app.langModel.getLang("nomoreturns").replace("%s1",turns_amount).replace("%s2",turns_price);
         textLabel.touchable = false;
         addChild(textLabel);
         textLabel.validate();
         this.trans.height = this.height + 20;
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

