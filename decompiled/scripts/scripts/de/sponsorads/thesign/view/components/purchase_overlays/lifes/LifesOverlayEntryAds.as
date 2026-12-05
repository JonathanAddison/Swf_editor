package de.sponsorads.thesign.view.components.purchase_overlays.lifes
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.events.Event;
   import utils.countdown.CountdownEvent;
   import utils.countdown.CountdownTimer;
   
   public class LifesOverlayEntryAds extends MainView
   {
      
      public var item:Object;
      
      private var itemBg:Image;
      
      private var itemBgIcon:Image;
      
      private var itemIcon:Image;
      
      private var itemFg:Image;
      
      private var itemDesc:Label;
      
      private var itemPrice:Label;
      
      private var countdown:CountdownTimer;
      
      public function LifesOverlayEntryAds()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         itemBg = app.assets.getTextureAsImage("item_buy_bg");
         itemBg.width = 600 * app.config.stageScaleY;
         itemBg.height = 178 * app.config.stageScaleY;
         itemBg.x = 0;
         itemBg.y = 0;
         addChild(itemBg);
         itemBgIcon = app.assets.getTextureAsImage("h1");
         itemBgIcon.width = 115 * app.config.stageScaleY;
         itemBgIcon.height = 115 * app.config.stageScaleY;
         itemBgIcon.x = 81 * app.config.stageScaleY;
         itemBgIcon.y = 34 * app.config.stageScaleY;
         addChild(itemBgIcon);
         itemFg = app.assets.getTextureAsImage("payitem_font-back");
         itemFg.width = 310 * app.config.stageScaleY;
         itemFg.height = 142 * app.config.stageScaleY;
         itemFg.color = 513;
         addChild(itemFg);
         itemFg.alignPivot("right","top");
         itemFg.x = itemBg.width;
         itemFg.y = 20 * app.config.stageScaleY;
         itemIcon = app.assets.getTextureAsImage("icon-movie");
         itemIcon.width = 59 * app.config.stageScaleY;
         itemIcon.height = 58 * app.config.stageScaleY;
         itemIcon.x = 250 * app.config.stageScaleY;
         itemIcon.y = 101 * app.config.stageScaleY;
         addChild(itemIcon);
         itemDesc = new Label();
         itemDesc.width = 260 * app.config.stageScaleY;
         itemDesc.text = app.langModel.getLang("1 Herz");
         itemDesc.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",46 * app.config.stageScaleY,59369,"center",-4);
         itemDesc.textRendererProperties.wordWrap = false;
         addChild(itemDesc);
         itemDesc.validate();
         itemDesc.alignPivot("right","top");
         itemDesc.x = itemBg.width - 10 * app.config.stageScaleY;
         itemDesc.y = 30 * app.config.stageScaleY;
         itemPrice = new Label();
         itemPrice.width = 260 * app.config.stageScaleY;
         itemPrice.text = "";
         itemPrice.textRendererProperties.wordWrap = false;
         addChild(itemPrice);
         setPriceText();
         app.addEventListener("adHasBeenFinished",onAdFinished);
         app.addEventListener("adIsReady",onAdFinished);
         this.setCountdown();
      }
      
      private function onAdFinished(evt:Event) : void
      {
         setPriceText();
         this.setCountdown();
      }
      
      private function setPriceText() : void
      {
         if(itemPrice != null)
         {
            if(app.getAdCountdown() > 0)
            {
               itemPrice.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",22 * app.config.stageScaleY,16776959,"center",-4);
            }
            else
            {
               itemPrice.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",28 * app.config.stageScaleY,16776959,"center",-4);
            }
            if(app.getAdCountdown() > 0)
            {
               itemPrice.text = app.langModel.getLang("heart_ads_cd").replace("%s","00:00:00");
               this.setCountdown();
            }
            else if(app.isAdReady("heart"))
            {
               itemPrice.text = app.langModel.getLang("Video anschauen");
            }
            else
            {
               itemPrice.text = app.langModel.getLang("Bitte warten");
            }
            itemPrice.validate();
            itemPrice.alignPivot("right","top");
            itemPrice.x = itemDesc.x;
            itemPrice.y = itemDesc.y + itemDesc.height + 37 * app.config.stageScaleY;
         }
      }
      
      private function setCountdown() : void
      {
         var nextCountdown:Number = app.getAdCountdown();
         if(nextCountdown < 0)
         {
            return;
         }
         var currentDate:Date = new Date();
         countdown = new CountdownTimer(currentDate.time + nextCountdown);
         countdown.addEventListener("countdownUpdate",onCountdownUpdate,false,0,true);
         countdown.addEventListener("countdownComplete",onCountdownComplete,false,0,true);
      }
      
      public function removeCountdown() : void
      {
         try
         {
            if(countdown != null)
            {
               countdown.removeEventListener("countdownUpdate",onCountdownUpdate);
               countdown.removeEventListener("countdownComplete",onCountdownComplete);
               countdown.stop();
               countdown = null;
            }
         }
         catch(e:Error)
         {
         }
         if(app.config.os != "win")
         {
            app.prepareAds();
         }
         setPriceText();
      }
      
      public function onCountdownUpdate(evt:CountdownEvent) : void
      {
         if(itemPrice != null && countdown != null)
         {
            try
            {
               itemPrice.text = app.langModel.getLang("heart_ads_cd").replace("%s",countdown.hours + ":" + countdown.minutes + ":" + countdown.seconds);
            }
            catch(e:Error)
            {
            }
         }
      }
      
      public function onCountdownComplete(evt:CountdownEvent) : void
      {
         this.removeCountdown();
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         app.removeEventListener("adHasBeenFinished",onAdFinished);
         if(countdown != null)
         {
            countdown.removeEventListener("countdownUpdate",onCountdownUpdate);
            countdown.removeEventListener("countdownComplete",onCountdownComplete);
            countdown.stop();
            countdown = null;
         }
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

