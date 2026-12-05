package de.sponsorads.thesign.view.components.purchase_overlays
{
   import com.greensock.TweenLite;
   import com.greensock.easing.Back;
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.controls.ScrollBar;
   import feathers.controls.ScrollContainer;
   import feathers.text.BitmapFontTextFormat;
   import flash.utils.setTimeout;
   import starling.display.DisplayObject;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   
   public class PaymentOverlay extends MainView
   {
      
      private const ANIMATION_SPEED:Number = 0.2;
      
      private var bg:Image;
      
      private var bg_container:Image;
      
      private var overlaySprite:Sprite;
      
      private var itemContainer:ScrollContainer;
      
      private var itemsSprite:Sprite;
      
      private var onlypremium:Boolean;
      
      private var infoText:Label;
      
      private var infoText2:Label;
      
      private var scrollimage:Image;
      
      private var closeBtn:PaymentOverlayCloseButton;
      
      public function PaymentOverlay(onlypremium:Boolean = false)
      {
         super();
         this.onlypremium = onlypremium;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         bg = app.assets.getTextureAsImage("trans");
         bg.width = app.config.stageWidth;
         bg.height = app.config.stageHeight;
         bg.x = 0;
         bg.y = 0;
         bg.alpha = 0.7;
         bg.color = 0;
         addChild(bg);
         overlaySprite = new Sprite();
         addChild(overlaySprite);
         closeBtn = new PaymentOverlayCloseButton();
         addChild(closeBtn);
         closeBtn.alignPivot("left","top");
         closeBtn.x = app.config.stageWidth - closeBtn.width;
         closeBtn.y = 20 * app.config.stageScaleY;
         closeBtn.addEventListener("purchaseOverlayCloseClicked",onHide);
         scrollimage = app.assets.getTextureAsImage("scrollbar");
         scrollimage.width = 7 * app.config.stageScaleX;
         scrollimage.height = 169 * app.config.stageScaleY;
         bg_container = app.assets.getTextureAsImage("trans_white");
         bg_container.width = app.config.stageWidth;
         bg_container.height = app.config.stageHeight - (closeBtn.y + closeBtn.height) - app.config.getSafeSpace();
         bg_container.x = 0;
         bg_container.y = 0;
         bg_container.alpha = 1;
         bg_container.color = 0;
         overlaySprite.addChild(bg_container);
         itemContainer = new ScrollContainer();
         itemContainer.isChildFocusEnabled = true;
         itemContainer.decelerationRate = 0.99;
         itemContainer.hasElasticEdges = true;
         itemContainer.minimumDragDistance = 0.34;
         itemContainer.minimumPageThrowVelocity = 3;
         itemContainer.throwElasticity = 0.05;
         itemContainer.width = bg_container.width;
         itemContainer.height = bg_container.height;
         itemContainer.x = 0;
         itemContainer.y = bg_container.y;
         itemContainer.horizontalScrollPolicy = "off";
         itemContainer.verticalScrollPolicy = "on";
         itemContainer.verticalScrollBarFactory = function():ScrollBar
         {
            var scrollBar:ScrollBar = new ScrollBar();
            scrollBar.direction = "vertical";
            scrollBar.trackLayoutMode = "single";
            scrollBar.thumbProperties.defaultSkin = scrollimage;
            scrollBar.thumbProperties.downSkin = scrollimage;
            scrollBar.thumbProperties.height = scrollimage.height;
            return scrollBar;
         };
         overlaySprite.addChild(itemContainer);
         this.setupItemsStart();
         this.visible = false;
         bg.addEventListener("touch",touchHandlerBg);
      }
      
      private function touchHandlerBg(evt:TouchEvent) : void
      {
         var touch:Touch = evt.getTouch(this);
         if(touch != null && touch.phase == "ended")
         {
            app.resolvePendingPurchases(false);
            this.hide();
         }
      }
      
      private function onHide(evt:Event) : void
      {
         app.resolvePendingPurchases(false);
         this.hide();
      }
      
      private function setupItemsStart() : void
      {
         app.startLoading();
         app.inAppModel.getIaps(setupItems);
      }
      
      private function setupItems(items:Array) : void
      {
         var paymentOverlayEntry:PaymentOverlayEntry = null;
         var flatItem:PaymentFlatrateInfo = null;
         var premium:PaymentPremiumInfo = null;
         var itemCount:Number = NaN;
         var paymentAd:PaymentOverlayEntryAd = null;
         var i:int = 0;
         var premiuminfo1:PaymentOverlayPremiuminfo = null;
         var premiuminfo2:PaymentOverlayPremiuminfo = null;
         var premiuminfo3:PaymentOverlayPremiuminfo = null;
         if(items == null || items.length == 0)
         {
            return;
         }
         var x:Number = 0;
         var y:Number = 5 * app.config.stageScaleY;
         itemsSprite = new Sprite();
         itemsSprite.y = y;
         itemContainer.addChild(itemsSprite);
         var hasPremium:Boolean = app.settingsModel.hasPremium();
         var hasFlatrate:Boolean = app.settingsModel.hasFlat();
         if(!hasFlatrate)
         {
            flatItem = new PaymentFlatrateInfo();
            flatItem.y = y;
            itemsSprite.addChild(flatItem);
            flatItem.x = x;
            flatItem.y = y;
            flatItem.addEventListener("touch",onFlatrateInfoClicked);
            y += flatItem.height + 15 * app.config.stageScaleY;
         }
         if(!hasPremium && !hasFlatrate)
         {
            if(!hasPremium)
            {
               premium = new PaymentPremiumInfo();
               premium.y = y;
               itemsSprite.addChild(premium);
               premium.x = x;
               premium.addEventListener("touch",onPremiumInfoClicked);
               y += premium.height + 15 * app.config.stageScaleY;
            }
         }
         if(!onlypremium)
         {
            itemCount = 0;
            if(app.settingsModel.isBicAdsActive() && app.adsActive())
            {
               if(int(app.settingsModel.getSetting("ad_bics_noad")) == 1 || app.isAdReady("bics"))
               {
                  paymentAd = new PaymentOverlayEntryAd();
                  itemsSprite.addChild(paymentAd);
                  paymentAd.x = x;
                  paymentAd.y = y;
                  paymentAd.addEventListener("touch",onItemClickedAd);
                  itemCount += 1;
                  x += paymentAd.width + 15 * app.config.stageScaleY;
               }
            }
            for(i = 0; i < items.length; )
            {
               if(items[i].iap_type == "iap")
               {
                  if(!(items[i].premium == 1 || items[i].special == 1))
                  {
                     if(items[i].quantity < 999999)
                     {
                        paymentOverlayEntry = new PaymentOverlayEntry(items[i]);
                        itemsSprite.addChild(paymentOverlayEntry);
                        paymentOverlayEntry.x = x;
                        paymentOverlayEntry.y = y;
                        paymentOverlayEntry.addEventListener("touch",onItemClicked);
                        if((itemCount + 1) % 3 == 0)
                        {
                           y += paymentOverlayEntry.height + 15 * app.config.stageScaleY;
                           x = 0;
                        }
                        else
                        {
                           x += paymentOverlayEntry.width + 15 * app.config.stageScaleY;
                        }
                        itemCount++;
                     }
                  }
               }
               i++;
            }
            y = itemsSprite.y + itemsSprite.height + 46 * app.config.stageScaleY;
         }
         itemsSprite.alignPivot("center","top");
         itemsSprite.x = bg.width * 0.5;
         if(!onlypremium)
         {
            infoText = new Label();
            infoText.width = bg.width;
            infoText.x = 0;
            infoText.y = y;
            infoText.text = app.langModel.getLang("premium_info_bottom");
            infoText.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",26 * app.config.stageScaleY,16777215,"center",4);
            infoText.textRendererProperties.wordWrap = true;
            itemContainer.addChild(infoText);
            y += 80 * app.config.stageScaleY;
         }
         if(onlypremium)
         {
            premiuminfo1 = new PaymentOverlayPremiuminfo("premiuminfo_1");
            itemContainer.addChild(premiuminfo1);
            premiuminfo1.alignPivot("center","top");
            premiuminfo1.x = app.config.stageWidth * 0.5;
            premiuminfo1.y = itemsSprite.y + itemsSprite.height + 35 * app.config.stageScaleY;
            premiuminfo2 = new PaymentOverlayPremiuminfo("premiuminfo_2");
            itemContainer.addChild(premiuminfo2);
            premiuminfo2.alignPivot("center","top");
            premiuminfo2.x = app.config.stageWidth * 0.5;
            premiuminfo2.y = premiuminfo1.y + premiuminfo1.height + 25 * app.config.stageScaleY;
            premiuminfo3 = new PaymentOverlayPremiuminfo("premiuminfo_3");
            itemContainer.addChild(premiuminfo3);
            premiuminfo3.alignPivot("center","top");
            premiuminfo3.x = app.config.stageWidth * 0.5;
            premiuminfo3.y = premiuminfo2.y + premiuminfo2.height + 25 * app.config.stageScaleY;
            y = premiuminfo3.y + premiuminfo3.height + 60 * app.config.stageScaleY;
         }
         var agbBtn:PaymentAGBButton = new PaymentAGBButton();
         itemContainer.addChild(agbBtn);
         agbBtn.alignPivot("left","top");
         agbBtn.x = 25 * app.config.stageScaleY;
         agbBtn.y = y;
         y += 80 * app.config.stageScaleY;
         var datenschutzBtn:PaymentDatenschutzButton = new PaymentDatenschutzButton();
         itemContainer.addChild(datenschutzBtn);
         datenschutzBtn.alignPivot("left","top");
         datenschutzBtn.x = 25 * app.config.stageScaleY;
         datenschutzBtn.y = y;
         y += 80 * app.config.stageScaleY;
         var restoreBtn:PaymentRestoreButton = new PaymentRestoreButton();
         itemContainer.addChild(restoreBtn);
         restoreBtn.alignPivot("right","top");
         restoreBtn.x = app.config.stageWidth - 25 * app.config.stageScaleY;
         restoreBtn.y = y;
         restoreBtn.addEventListener("touch",onRestoreStarted);
         overlaySprite.alignPivot("left","top");
         overlaySprite.x = 0;
         overlaySprite.y = closeBtn.y + closeBtn.height + 5 * app.config.stageScaleY;
         app.stopLoading();
         this.show();
      }
      
      private function onRestoreStarted(evt:TouchEvent) : void
      {
         if(itemContainer.isScrolling)
         {
            return;
         }
         var touch:Touch = evt.getTouch(this);
         var target:PaymentRestoreButton = PaymentRestoreButton(evt.currentTarget);
         if(touch != null && touch.phase == "ended")
         {
            app.startLoading();
            app.inAppModel.startRestore(onRestoreFinished);
         }
      }
      
      private function onRestoreFinished(success:Boolean) : void
      {
         if(!success)
         {
            app.showPopup(app.langModel.getLang("restore_failed"));
         }
         else
         {
            app.showPopup(app.langModel.getLang("restore_success"));
         }
         app.stopLoading();
         this.hide();
      }
      
      private function onItemClickedAd(evt:TouchEvent) : void
      {
         var adLimit:int = 0;
         var adCount:int = 0;
         if(itemContainer.isScrolling)
         {
            return;
         }
         var touch:Touch = evt.getTouch(this);
         var target:PaymentOverlayEntryAd = PaymentOverlayEntryAd(evt.currentTarget);
         if(touch != null && touch.phase == "ended")
         {
            if(!app.adsActive() || !app.isAdReady("bics"))
            {
               app.showPopup(app.langModel.getLang("ads_error_novideo"));
               return;
            }
            if(!app.settingsModel.isBicAdsActive())
            {
               return;
            }
            adLimit = int(app.settingsModel.getSetting("ad_bics_limit"));
            adCount = int(app.settingsModel.getSetting("ad_bics_count"));
            if(adLimit > 0 && adLimit <= adCount)
            {
               app.showPopup(app.langModel.getLang("ad_bics_limit"));
               return;
            }
            if(app.playAd("bics"))
            {
               app.addEventListener("adHasBeenFinished",rewardAdView);
            }
            else
            {
               app.showPopup(app.langModel.getLang("ads_error_notloaded"));
            }
            this.hide();
         }
      }
      
      private function rewardAdView(evt:Event) : void
      {
         var adReward:int;
         var adCount:int;
         app.removeEventListener("adHasBeenFinished",rewardAdView);
         if(evt.data != null && evt.data.result != null && evt.data.result == "success")
         {
            adReward = int(app.settingsModel.getSetting("ad_bics"));
            adCount = int(app.settingsModel.getSetting("ad_bics_count"));
            app.settingsModel.setSetting("ad_bics_count",adCount + 1);
            app.settingsModel.saveEvent({
               "kind":"bics_ad",
               "amount":adReward
            });
            setTimeout(function():void
            {
               var adReward:int = int(app.settingsModel.getSetting("ad_bics"));
               app.changeCurrency(adReward);
            },2500);
         }
      }
      
      private function onPremiumInfoClicked(evt:TouchEvent) : void
      {
         if(itemContainer.isScrolling)
         {
            return;
         }
         var touch:Touch = evt.getTouch(this);
         var target:PaymentPremiumInfo = PaymentPremiumInfo(evt.currentTarget);
         if(touch != null && touch.phase == "ended")
         {
            app.showPaymentOverlay("premiuminfo");
         }
      }
      
      private function onFlatrateInfoClicked(evt:TouchEvent) : void
      {
         if(itemContainer.isScrolling)
         {
            return;
         }
         var touch:Touch = evt.getTouch(this);
         var target:PaymentFlatrateInfo = PaymentFlatrateInfo(evt.currentTarget);
         if(touch != null && touch.phase == "ended")
         {
            app.showPaymentOverlay("flatrateinfo");
         }
      }
      
      private function onItemClicked(evt:TouchEvent) : void
      {
         if(itemContainer.isScrolling)
         {
            return;
         }
         var touch:Touch = evt.getTouch(this);
         var target:IPaymentOverlayEntry = IPaymentOverlayEntry(evt.currentTarget);
         if(touch != null && touch.phase == "ended")
         {
            app.inAppModel.initPurchase(target.getItem().identifier,onPurchaseFinished);
            this.hide();
         }
      }
      
      private function onPurchaseFinished(success:Boolean) : void
      {
         if(!success)
         {
            app.resolvePendingPurchases(false);
         }
      }
      
      public function show() : void
      {
         var i:Number = NaN;
         var child:DisplayObject = null;
         TweenLite.killTweensOf(this);
         this.visible = true;
         TweenLite.to(bg,0.4,{"alpha":0.6});
         var delay:Number = 0;
         for(i = 0; i < itemContainer.numChildren; )
         {
            child = itemContainer.getChildAt(i);
            TweenLite.fromTo(child,0.3,{"alpha":0},{
               "delay":delay,
               "alpha":1,
               "ease":Back.easeInOut
            });
            delay += 0.05;
            i++;
         }
         if(itemsSprite != null)
         {
            for(i = 0; i < itemsSprite.numChildren; )
            {
               child = itemsSprite.getChildAt(i);
               TweenLite.fromTo(child,0.3,{
                  "scaleX":0,
                  "scaleY":0,
                  "alpha":0
               },{
                  "delay":delay,
                  "scaleX":1,
                  "scaleY":1,
                  "alpha":1,
                  "ease":Back.easeInOut
               });
               delay += 0.05;
               i++;
            }
         }
         TweenLite.fromTo(closeBtn,0.4,{"alpha":0},{
            "delay":delay,
            "alpha":1
         });
      }
      
      public function hide() : void
      {
         TweenLite.killTweensOf(this);
         TweenLite.to(bg,0.4,{"alpha":0});
         TweenLite.to(closeBtn,0.1,{"alpha":0});
         TweenLite.to(overlaySprite,0.2,{
            "y":app.config.stageHeight + overlaySprite.height,
            "onComplete":hideFinished
         });
      }
      
      private function hideFinished() : void
      {
         this.visible = false;
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         bg.removeEventListener("touch",touchHandlerBg);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

