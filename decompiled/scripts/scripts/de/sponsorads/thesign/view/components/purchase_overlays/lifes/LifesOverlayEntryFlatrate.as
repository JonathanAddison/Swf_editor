package de.sponsorads.thesign.view.components.purchase_overlays.lifes
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class LifesOverlayEntryFlatrate extends MainView
   {
      
      private var bg:Image;
      
      private var watchIcon:Image;
      
      private var priceSprite:Sprite;
      
      private var priceBg:Image;
      
      private var priceLabel:Label;
      
      private var discountSprite:Sprite;
      
      private var discountBg:Image;
      
      private var discountLabel:Label;
      
      private var popularSprite:Sprite;
      
      private var popularBg:Image;
      
      private var popularLabel:Label;
      
      private var titleLabel:Label;
      
      private var descLabel:Label;
      
      private var descLabel2:Label;
      
      private var starIcon:Image;
      
      private var item:Object;
      
      public function LifesOverlayEntryFlatrate(param1:Object)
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
         titleLabel.text = app.langModel.getLang("UNENDLICH HERZEN");
         titleLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",36 * app.config.stageScaleY,4020860,"center",-4);
         titleLabel.textRendererProperties.wordWrap = false;
         addChild(titleLabel);
         titleLabel.validate();
         starIcon = app.assets.getTextureAsImage("payments_lifemall");
         starIcon.width = 40 * app.config.stageScaleY;
         starIcon.height = 39 * app.config.stageScaleY;
         starIcon.x = 0;
         starIcon.y = 0;
         addChild(starIcon);
         descLabel = new Label();
         descLabel.text = app.langModel.getLang("heart_flatrate_desc_1");
         descLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",24 * app.config.stageScaleY,5594204,"center",-4);
         descLabel.textRendererProperties.wordWrap = false;
         addChild(descLabel);
         descLabel.validate();
         descLabel2 = new Label();
         descLabel2.text = app.langModel.getLang("heart_flatrate_desc_2");
         descLabel2.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",24 * app.config.stageScaleY,5594204,"center",-4);
         descLabel2.textRendererProperties.wordWrap = false;
         addChild(descLabel2);
         descLabel2.validate();
         watchIcon = app.assets.getTextureAsImage("payments_hearticon");
         watchIcon.width = 107 * app.config.stageScaleY;
         watchIcon.height = 115 * app.config.stageScaleY;
         addChild(watchIcon);
         popularSprite = new Sprite();
         addChild(popularSprite);
         popularBg = app.assets.getTextureAsImage("payments_bubbleicon");
         popularBg.width = 110 * app.config.stageScaleY;
         popularBg.height = 44 * app.config.stageScaleY;
         popularBg.x = 0;
         popularBg.y = 0;
         popularSprite.addChild(popularBg);
         popularLabel = new Label();
         popularLabel.width = popularBg.width;
         popularLabel.x = 0;
         popularLabel.y = 0;
         popularLabel.text = app.langModel.getLang("beliebt");
         popularLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",19 * app.config.stageScaleY,16777215,"center",-4);
         popularLabel.textRendererProperties.wordWrap = false;
         popularSprite.addChild(popularLabel);
         popularLabel.validate();
         popularLabel.alignPivot("left","center");
         popularLabel.y = popularBg.height * 0.5 - 5 * app.config.stageScaleY;
         priceSprite = new Sprite();
         addChild(priceSprite);
         priceBg = app.assets.getTextureAsImage("payments_pricebg_1");
         priceBg.width = 200 * app.config.stageScaleY;
         priceBg.height = 75 * app.config.stageScaleY;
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
         popularSprite.alignPivot("right","top");
         popularSprite.x = bg.width - 40 * app.config.stageScaleY;
         popularSprite.y = 30 * app.config.stageScaleY;
         priceSprite.alignPivot("right","bottom");
         priceSprite.x = bg.width - 50 * app.config.stageScaleY;
         priceSprite.y = bg.height + 25 * app.config.stageScaleY;
         if(discountSprite != null)
         {
            discountSprite.alignPivot("right","bottom");
            discountSprite.x = priceSprite.x - priceSprite.width + 20 * app.config.stageScaleY;
            discountSprite.y = priceSprite.y - 3 * app.config.stageScaleY;
         }
         watchIcon.x = 0;
         watchIcon.y = -(20 * app.config.stageScaleY);
         titleLabel.x = watchIcon.x + watchIcon.width + 10 * app.config.stageScaleY;
         titleLabel.y = 23 * app.config.stageScaleY;
         starIcon.x = titleLabel.x - 20 * app.config.stageScaleY;
         starIcon.y = titleLabel.y + titleLabel.height + 10 * app.config.stageScaleY;
         descLabel.x = starIcon.x + starIcon.width + 5 * app.config.stageScaleY;
         descLabel.y = starIcon.y + 7 * app.config.stageScaleY;
         descLabel2.x = starIcon.x;
         descLabel2.y = descLabel.y + descLabel.height + 5 * app.config.stageScaleY;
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

