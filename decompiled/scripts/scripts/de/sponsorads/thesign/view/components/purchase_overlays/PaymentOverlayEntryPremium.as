package de.sponsorads.thesign.view.components.purchase_overlays
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class PaymentOverlayEntryPremium extends MainView
   {
      
      private var bg:Image;
      
      private var watchIcon:Image;
      
      private var priceSprite:Sprite;
      
      private var priceBg:Image;
      
      private var priceLabel:Label;
      
      private var titleLabel:Label;
      
      private var descLabel:Label;
      
      private var item:Object;
      
      public function PaymentOverlayEntryPremium(param1:Object)
      {
         super();
         this.item = param1;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         bg = app.assets.getTextureAsImage("payments_premiumbg");
         bg.width = 620 * app.config.stageScaleY;
         bg.height = 188 * app.config.stageScaleY;
         bg.x = 0;
         bg.y = 0;
         addChild(bg);
         titleLabel = new Label();
         titleLabel.text = app.langModel.getLang("inapp_premium_title");
         titleLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",40 * app.config.stageScaleY,4020860,"center",-4);
         titleLabel.textRendererProperties.wordWrap = false;
         addChild(titleLabel);
         titleLabel.validate();
         descLabel = new Label();
         descLabel.width = bg.width - 60 * app.config.stageScaleY;
         descLabel.text = app.langModel.getLang("inapp_premium_desc");
         descLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",24 * app.config.stageScaleY,5594204,"left",-2);
         descLabel.textRendererProperties.wordWrap = true;
         addChild(descLabel);
         watchIcon = app.assets.getTextureAsImage("payments_starbig");
         watchIcon.width = 100 * app.config.stageScaleY;
         watchIcon.height = 98 * app.config.stageScaleY;
         addChild(watchIcon);
         priceSprite = new Sprite();
         addChild(priceSprite);
         priceBg = app.assets.getTextureAsImage("payments_pricebg_1");
         priceBg.width = 180 * app.config.stageScaleY;
         priceBg.height = 66 * app.config.stageScaleY;
         priceBg.x = 0;
         priceBg.y = 0;
         priceSprite.addChild(priceBg);
         priceLabel = new Label();
         priceLabel.width = priceBg.width;
         priceLabel.text = app.inAppModel.prices[item.identifier] ?? item.price;
         priceLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",36 * app.config.stageScaleY,16777215,"center",-4);
         priceLabel.textRendererProperties.wordWrap = false;
         priceSprite.addChild(priceLabel);
         priceLabel.validate();
         priceLabel.alignPivot("left","center");
         priceLabel.y = priceBg.height * 0.5 + 3 * app.config.stageScaleY;
         priceSprite.alignPivot("right","bottom");
         priceSprite.x = bg.width - 50 * app.config.stageScaleY;
         priceSprite.y = bg.height + 25 * app.config.stageScaleY;
         watchIcon.x = 0;
         watchIcon.y = -(10 * app.config.stageScaleY);
         titleLabel.x = watchIcon.x + watchIcon.width + 10 * app.config.stageScaleY;
         titleLabel.y = 23 * app.config.stageScaleY;
         descLabel.x = titleLabel.x - 20 * app.config.stageScaleY;
         descLabel.y = titleLabel.y + titleLabel.height + 4 * app.config.stageScaleY;
         descLabel.width = bg.width - descLabel.x * 2;
      }
      
      public function getItem() : Object
      {
         return this.item;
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

