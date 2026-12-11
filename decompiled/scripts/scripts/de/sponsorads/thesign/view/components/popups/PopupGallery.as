package de.sponsorads.thesign.view.components.popups
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Button;
   import feathers.controls.Label;
   import feathers.controls.text.BitmapFontTextRenderer;
   import feathers.core.ITextRenderer;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.events.Event;
   
   public class PopupGallery extends MainView
   {
      
      public static const CLOSE_POPUP:String = "onClosePopup";
      
      public static const BUY_ITEM:String = "onStartBuyItem";
      
      private var trans:Image;
      
      private var titleImage:Image;
      
      private var titleLabel:Label;
      
      private var descLabel:Label;
      
      private var subtitleLabel:Label;
      
      private var priceLabel:Label;
      
      private var buyImage:Image;
      
      private var closeBtn:Button;
      
      private var buyBtn:Button;
      
      public function PopupGallery()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         var iap:Object;
         var closeImage:Image;
         var event:Event = param1;
         this.removeEventListener("addedToStage",onAddedToStage);
         iap = app.inAppModel.getGalleryFlatrate();
         trans = app.assets.getTextureAsImage("trans");
         trans.width = 600;
         trans.x = 0;
         trans.y = 0;
         trans.visible = false;
         addChild(trans);
         closeImage = app.assets.getTextureAsImage("btn_close");
         closeImage.color = 14935011;
         closeBtn = new Button();
         closeBtn.width = 20;
         closeBtn.height = 20;
         closeBtn.name = "3";
         closeBtn.defaultSkin = closeImage;
         closeBtn.addEventListener("triggered",onClose);
         addChild(closeBtn);
         closeBtn.alignPivot("right","top");
         closeBtn.x = trans.width - 20;
         closeBtn.y = 20;
         titleImage = app.assets.getTextureAsImage("payitem_star-gratis");
         titleImage.width = 30;
         titleImage.height = 30;
         titleImage.x = 20;
         titleImage.y = 20;
         addChild(titleImage);
         titleLabel = new Label();
         titleLabel.width = trans.width - 40;
         titleLabel.x = titleImage.x + titleImage.width + 10;
         titleLabel.y = 21;
         titleLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         titleLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",26,4277834,"left",7);
         titleLabel.textRendererProperties.wordWrap = true;
         titleLabel.text = app.langModel.getLang("PREMIUM PASS");
         titleLabel.touchable = false;
         addChild(titleLabel);
         titleLabel.validate();
         buyImage = app.assets.getTextureAsImage("gallery_unlock_popup");
         buyImage.width = 564;
         buyImage.height = 349;
         addChild(buyImage);
         buyImage.alignPivot("center","top");
         buyImage.x = trans.width * 0.5;
         buyImage.y = titleLabel.y + titleLabel.height + 10;
         descLabel = new Label();
         descLabel.width = trans.width;
         descLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         descLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",26,16777215,"center",7);
         descLabel.textRendererProperties.wordWrap = true;
         descLabel.text = app.langModel.getLang("Zugriff auf alle Galerie-Bilder und Videos");
         descLabel.touchable = false;
         addChild(descLabel);
         descLabel.validate();
         descLabel.alignPivot("left","bottom");
         descLabel.x = 0;
         descLabel.y = buyImage.y + buyImage.height - 20;
         titleLabel.validate();
         subtitleLabel = new Label();
         subtitleLabel.width = trans.width;
         subtitleLabel.x = 20;
         subtitleLabel.y = buyImage.y + buyImage.height + 20;
         subtitleLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         subtitleLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",22,4277834,"left",7);
         subtitleLabel.textRendererProperties.wordWrap = true;
         subtitleLabel.text = app.langModel.getLang("JETZT UPGRADEN!");
         subtitleLabel.touchable = false;
         addChild(subtitleLabel);
         titleLabel.validate();
         priceLabel = new Label();
         priceLabel.width = trans.width - 20;
         priceLabel.x = 0;
         priceLabel.y = buyImage.y + buyImage.height + 20;
         priceLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         priceLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",22,4277834,"right",7);
         priceLabel.textRendererProperties.wordWrap = true;
         if(iap != null)
         {
            priceLabel.text = app.langModel.getLang("Nur %s").replace("%s",iap.price);
         }
         else
         {
            priceLabel.text = app.langModel.getLang("Nur %s").replace("%s","1,99 €");
         }
         priceLabel.touchable = false;
         addChild(priceLabel);
         priceLabel.validate();
         this.trans.height = this.height + 20;
         buyBtn = new Button();
         buyBtn.width = 600;
         buyBtn.height = this.trans.height - buyImage.y;
         buyBtn.x = 0;
         buyBtn.y = buyImage.y;
         buyBtn.addEventListener("triggered",onBuy);
         addChild(buyBtn);
      }
      
      private function onBuy(param1:Event) : void
      {
         dispatchEventWith("onStartBuyItem");
      }
      
      private function onClose(param1:Event) : void
      {
         dispatchEventWith("onClosePopup");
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

