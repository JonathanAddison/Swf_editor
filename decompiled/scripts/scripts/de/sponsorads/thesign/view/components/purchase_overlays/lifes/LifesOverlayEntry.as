package de.sponsorads.thesign.view.components.purchase_overlays.lifes
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.events.Event;
   
   public class LifesOverlayEntry extends MainView
   {
      
      public var item:Object;
      
      private var bg:Image;
      
      private var priceLabel:Label;
      
      private var descLabel:Label;
      
      public function LifesOverlayEntry(param1:Object)
      {
         super();
         this.item = param1;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         bg = app.assets.getTextureAsImage(app.iapsLifesModel.iapIcons[this.item.kind + "_" + this.item.sort]);
         bg.width = 200 * app.config.stageScaleY;
         bg.height = 243 * app.config.stageScaleY;
         bg.x = 0;
         bg.y = 0;
         addChild(bg);
         descLabel = new Label();
         descLabel.width = bg.width;
         descLabel.x = 0;
         descLabel.y = 25 * app.config.stageScaleY;
         if(item.quantity == 1)
         {
            descLabel.text = app.langModel.getLang("x Herz").replace("%s",item.quantity);
         }
         else
         {
            descLabel.text = app.langModel.getLang("x Herzen").replace("%s",item.quantity);
         }
         descLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",28 * app.config.stageScaleY,4020860,"center",-4);
         descLabel.textRendererProperties.wordWrap = false;
         addChild(descLabel);
         priceLabel = new Label();
         priceLabel.width = bg.width;
         priceLabel.text = item.price + " BicS";
         priceLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",30 * app.config.stageScaleY,16777215,"center",-4);
         priceLabel.textRendererProperties.wordWrap = false;
         addChild(priceLabel);
         priceLabel.validate();
         priceLabel.alignPivot("left","center");
         priceLabel.x = 0;
         priceLabel.y = bg.height - 30 * app.config.stageScaleY;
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

