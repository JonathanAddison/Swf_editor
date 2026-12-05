package de.sponsorads.thesign.view.components.purchase_overlays
{
   import com.greensock.TweenLite;
   import com.greensock.easing.Back;
   import de.sponsorads.thesign.view.MainView;
   import de.sponsorads.thesign.view.components.chat.entries.EmptySpace;
   import feathers.controls.Label;
   import feathers.controls.ScrollBar;
   import feathers.controls.ScrollContainer;
   import starling.display.DisplayObject;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   
   public class PaymentPremiumOverlay extends MainView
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
      
      public function PaymentPremiumOverlay(onlypremium:Boolean = false)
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
         this.visible = false;
         setupItems();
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
      
      private function setupItems() : void
      {
         var subInfo:PaymentOverlayEntryPremiumSub = null;
         var itemInfo:PaymentOverlayEntryPremium = null;
         var specialItem:Object = null;
         var specialInfo:PaymentOverlayEntrySpecial = null;
         var x:Number = 0;
         var y:Number = 5 * app.config.stageScaleY;
         itemsSprite = new Sprite();
         itemsSprite.y = y;
         itemContainer.addChild(itemsSprite);
         var premiumItem:Object = app.inAppModel.getPremiumPayment();
         var premiumSub:Object = app.inAppModel.getPremiumSub();
         if(premiumSub != null)
         {
            subInfo = new PaymentOverlayEntryPremiumSub(premiumSub);
            subInfo.y = y;
            itemsSprite.addChild(subInfo);
            subInfo.x = x;
            subInfo.y = y;
            subInfo.addEventListener("touch",onItemClickedSub);
            y += subInfo.height + 15 * app.config.stageScaleY;
         }
         if(premiumItem != null)
         {
            itemInfo = new PaymentOverlayEntryPremium(premiumItem);
            itemInfo.y = y;
            itemsSprite.addChild(itemInfo);
            itemInfo.x = x;
            itemInfo.addEventListener("touch",onItemClicked);
            y += itemInfo.height + 15 * app.config.stageScaleY;
         }
         if(premiumSub == null)
         {
            specialItem = app.inAppModel.getSpecialPayment();
            if(specialItem != null)
            {
               specialInfo = new PaymentOverlayEntrySpecial(specialItem);
               specialInfo.y = y;
               itemsSprite.addChild(specialInfo);
               specialInfo.x = x;
               specialInfo.y = y;
               specialInfo.addEventListener("touch",onItemClickedSpecial);
               y += specialInfo.height + 15 * app.config.stageScaleY;
            }
         }
         itemsSprite.alignPivot("center","top");
         itemsSprite.x = bg.width * 0.5;
         var premiuminfo1:PaymentOverlayPremiuminfo = new PaymentOverlayPremiuminfo("premiuminfo_1");
         itemContainer.addChild(premiuminfo1);
         premiuminfo1.alignPivot("center","top");
         premiuminfo1.x = app.config.stageWidth * 0.5;
         premiuminfo1.y = itemsSprite.y + itemsSprite.height + 35 * app.config.stageScaleY;
         var premiuminfo2:PaymentOverlayPremiuminfo = new PaymentOverlayPremiuminfo("premiuminfo_2");
         itemContainer.addChild(premiuminfo2);
         premiuminfo2.alignPivot("center","top");
         premiuminfo2.x = app.config.stageWidth * 0.5;
         premiuminfo2.y = premiuminfo1.y + premiuminfo1.height + 25 * app.config.stageScaleY;
         var premiuminfo3:PaymentOverlayPremiuminfo = new PaymentOverlayPremiuminfo("premiuminfo_3");
         itemContainer.addChild(premiuminfo3);
         premiuminfo3.alignPivot("center","top");
         premiuminfo3.x = app.config.stageWidth * 0.5;
         premiuminfo3.y = premiuminfo2.y + premiuminfo2.height + 25 * app.config.stageScaleY;
         y = premiuminfo3.y + premiuminfo3.height + 60 * app.config.stageScaleY;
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
         var emptySpace:EmptySpace = new EmptySpace(1,60 * app.config.stageScaleY);
         emptySpace.y = y;
         itemContainer.addChild(emptySpace);
         overlaySprite.alignPivot("left","top");
         overlaySprite.x = 0;
         overlaySprite.y = closeBtn.y + closeBtn.height + 5 * app.config.stageScaleY;
         app.stopLoading();
         this.show();
      }
      
      private function onItemClicked(evt:TouchEvent) : void
      {
         if(itemContainer.isScrolling)
         {
            return;
         }
         var touch:Touch = evt.getTouch(this);
         var target:PaymentOverlayEntryPremium = PaymentOverlayEntryPremium(evt.currentTarget);
         if(touch != null && touch.phase == "ended")
         {
            app.inAppModel.initPurchase(target.getItem().identifier,onPurchaseFinished);
            this.hide();
         }
      }
      
      private function onItemClickedSpecial(evt:TouchEvent) : void
      {
         if(itemContainer.isScrolling)
         {
            return;
         }
         var touch:Touch = evt.getTouch(this);
         var target:PaymentOverlayEntrySpecial = PaymentOverlayEntrySpecial(evt.currentTarget);
         if(touch != null && touch.phase == "ended")
         {
            app.inAppModel.initPurchase(target.getItem().identifier,onPurchaseFinished);
            this.hide();
         }
      }
      
      private function onItemClickedSub(evt:TouchEvent) : void
      {
         if(itemContainer.isScrolling)
         {
            return;
         }
         var touch:Touch = evt.getTouch(this);
         var target:PaymentOverlayEntryPremiumSub = PaymentOverlayEntryPremiumSub(evt.currentTarget);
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
         else
         {
            app.hidePaymentOverlays();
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

