package de.sponsorads.thesign.view.components.purchase_overlays
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.events.Event;
   
   public class PaymentOverlayEntryAd extends MainView
   {
      
      public var bicsReward:int;
      
      public var adLimit:int;
      
      public var adCount:int;
      
      private var bg:Image;
      
      private var priceLabel:Label;
      
      private var descLabel:Label;
      
      public function PaymentOverlayEntryAd()
      {
         super();
         this.bicsReward = int(app.settingsModel.getSetting("ad_bics"));
         this.adLimit = int(app.settingsModel.getSetting("ad_bics_limit"));
         this.adCount = int(app.settingsModel.getSetting("ad_bics_count"));
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         var desc:String = null;
         var price:String = null;
         this.removeEventListener("addedToStage",onAddedToStage);
         bg = app.assets.getTextureAsImage("pay0");
         bg.width = 200 * app.config.stageScaleY;
         bg.height = 243 * app.config.stageScaleY;
         bg.x = 0;
         bg.y = 0;
         addChild(bg);
         if(this.bicsReward == 1)
         {
            desc = app.langModel.getLang("ad_bics");
         }
         else
         {
            desc = app.langModel.getLang("ad_bics_plural");
         }
         desc = desc.replace("%s1",String(this.bicsReward)).replace("%s2","");
         descLabel = new Label();
         descLabel.width = bg.width;
         descLabel.x = 0;
         descLabel.y = 25 * app.config.stageScaleY;
         descLabel.text = desc;
         descLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",28 * app.config.stageScaleY,4020860,"center",-4);
         descLabel.textRendererProperties.wordWrap = false;
         addChild(descLabel);
         if(adLimit <= 0)
         {
            price = desc.replace("%s2","");
         }
         else if(adLimit <= adCount)
         {
            price = app.langModel.getLang("ad_bics_limitreached");
         }
         else
         {
            price = String(this.adCount) + "/" + String(this.adLimit);
         }
         priceLabel = new Label();
         priceLabel.width = bg.width;
         priceLabel.text = price;
         priceLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",30 * app.config.stageScaleY,16777215,"center",-4);
         priceLabel.textRendererProperties.wordWrap = false;
         addChild(priceLabel);
         priceLabel.validate();
         priceLabel.alignPivot("left","center");
         priceLabel.x = 0;
         priceLabel.y = bg.height - 30 * app.config.stageScaleY;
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

