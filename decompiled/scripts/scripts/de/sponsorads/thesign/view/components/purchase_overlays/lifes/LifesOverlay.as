package de.sponsorads.thesign.view.components.purchase_overlays.lifes
{
   import com.greensock.TweenLite;
   import com.greensock.easing.Back;
   import de.sponsorads.thesign.view.MainView;
   import de.sponsorads.thesign.view.components.chat.entries.EmptySpace;
   import de.sponsorads.thesign.view.components.purchase_overlays.*;
   import feathers.controls.ScrollBar;
   import feathers.controls.ScrollContainer;
   import flash.utils.setTimeout;
   import starling.display.DisplayObject;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   
   public class LifesOverlay extends MainView
   {
      
      private const ANIMATION_SPEED:Number = 0.2;
      
      private var bg:Image;
      
      private var bg_container:Image;
      
      private var overlaySprite:Sprite;
      
      private var itemContainer:ScrollContainer;
      
      private var itemsSprite:Sprite;
      
      private var scrollimage:Image;
      
      private var closeBtn:PaymentOverlayCloseButton;
      
      public function LifesOverlay()
      {
         super();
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
            this.hide();
         }
      }
      
      private function onHide(evt:Event) : void
      {
         this.hide();
      }
      
      private function setupItemsStart() : void
      {
         app.startLoading();
         app.iapsLifesModel.getIaps(setupItems,"herzen");
      }
      
      private function setupItems(items:Array) : void
      {
         var special:LifesOverlayEntryFlatrate = null;
         var lifesOverlayEntry:LifesOverlayEntry = null;
         var i:int = 0;
         if(items == null || items.length == 0)
         {
            return;
         }
         var flatrate:Object = app.inAppModel.getHeartFlatrate();
         var x:Number = 0;
         var y:Number = 5 * app.config.stageScaleY;
         if(flatrate != null)
         {
            special = new LifesOverlayEntryFlatrate(flatrate);
            special.y = y;
            itemContainer.addChild(special);
            special.alignPivot("center","top");
            special.x = app.config.stageWidth * 0.5;
            special.addEventListener("touch",onItemFlatrateClicked);
            y += special.height + 15 * app.config.stageScaleY;
         }
         itemsSprite = new Sprite();
         itemsSprite.y = y;
         itemContainer.addChild(itemsSprite);
         var itemCount:Number = 0;
         for(i = 0; i < items.length; )
         {
            lifesOverlayEntry = new LifesOverlayEntry(items[i]);
            itemsSprite.addChild(lifesOverlayEntry);
            lifesOverlayEntry.alignPivot("center","top");
            lifesOverlayEntry.x = x;
            lifesOverlayEntry.y = y;
            lifesOverlayEntry.addEventListener("touch",onItemClicked);
            if((itemCount + 1) % 3 == 0)
            {
               y += lifesOverlayEntry.height + 15 * app.config.stageScaleY;
               x = 0;
            }
            else
            {
               x += lifesOverlayEntry.width + 15 * app.config.stageScaleY;
            }
            itemCount++;
            i++;
         }
         itemsSprite.alignPivot("center","top");
         itemsSprite.x = bg.width * 0.5;
         var restoreBtn:PaymentRestoreButton = new PaymentRestoreButton();
         restoreBtn.x = 0;
         restoreBtn.y = y;
         itemContainer.addChild(restoreBtn);
         restoreBtn.addEventListener("touch",onRestoreStarted);
         y += restoreBtn.height;
         var emptySpace:EmptySpace = new EmptySpace();
         emptySpace.width = 1;
         emptySpace.height = 50 * app.config.stageScaleY;
         emptySpace.x = 0;
         emptySpace.y = y;
         itemContainer.addChild(emptySpace);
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
      
      private function onItemFlatrateClicked(evt:TouchEvent) : void
      {
         var touch:Touch;
         var target:LifesOverlayEntryFlatrate;
         var item:Object;
         if(itemContainer.isScrolling)
         {
            return;
         }
         touch = evt.getTouch(this);
         target = LifesOverlayEntryFlatrate(evt.currentTarget);
         if(touch != null && touch.phase == "ended")
         {
            item = target.getItem();
            app.inAppModel.fetchPaymentInfo(function(success:Boolean):void
            {
               if(success)
               {
                  app.startLoading();
                  setTimeout(function():void
                  {
                     app.inAppModel.initPurchase(item.identifier,onPurchaseFinished);
                  },320);
               }
               else
               {
                  app.showPopup(app.langModel.getLang("con_error_5786"));
               }
            },true);
            this.hide();
         }
      }
      
      private function onPurchaseFinished(success:Boolean = true) : void
      {
         if(success)
         {
            app.dispatchLifesChange();
         }
      }
      
      private function onItemShareClicked(evt:TouchEvent) : void
      {
         if(itemContainer.isScrolling)
         {
            return;
         }
         var touch:Touch = evt.getTouch(this);
         var target:LifesOverlayEntryShare = LifesOverlayEntryShare(evt.currentTarget);
         if(touch != null && touch.phase == "ended")
         {
            if(int(app.settingsModel.getSetting("share_heart_finished")) == 1)
            {
               app.showPopup(app.langModel.getLang("hearts_already_shared"));
            }
            else
            {
               app.shareForLifes();
            }
            this.hide();
         }
      }
      
      private function onItemShareWhatsappClicked(evt:TouchEvent) : void
      {
         if(itemContainer.isScrolling)
         {
            return;
         }
         var touch:Touch = evt.getTouch(this);
         var target:LifesOverlayEntryWhatsapp = LifesOverlayEntryWhatsapp(evt.currentTarget);
         if(touch != null && touch.phase == "ended")
         {
            if(int(app.settingsModel.getSetting("share_heart_whatsapp_finished")) == 1)
            {
               app.showPopup(app.langModel.getLang("hearts_already_shared"));
            }
            else
            {
               app.shareWhatsappForLifes();
            }
            this.hide();
         }
      }
      
      private function onItemAdsClicked(evt:TouchEvent) : void
      {
         if(itemContainer.isScrolling)
         {
            return;
         }
         var touch:Touch = evt.getTouch(this);
         var target:LifesOverlayEntryAds = LifesOverlayEntryAds(evt.currentTarget);
         if(touch != null && touch.phase == "ended")
         {
            if(int(app.settingsModel.getSetting("lifes_max")) <= int(app.settingsModel.getSetting("lifes")))
            {
               app.showPopup(app.langModel.getLang("hearts_full"));
            }
            else if(app.adsActive())
            {
               if(app.playAd("heart",true))
               {
                  app.addEventListener("adHasBeenFinished",rewardHeartAfterAd);
               }
            }
            this.hide();
         }
      }
      
      private function rewardHeartAfterAd(evt:Event = null) : void
      {
         app.removeEventListener("adHasBeenFinished",rewardHeartAfterAd);
         if(evt != null)
         {
            if(evt.data != null && evt.data.result != null && evt.data.result != "success")
            {
               return;
            }
         }
         var current_date:Date = new Date();
         app.settingsModel.setSetting("latest_ad",current_date.time + Number(app.settingsModel.getSetting("ads_time_between")));
         app.settingsModel.saveEvent({"kind":"heart_ad"});
         app.changeLifes(1);
      }
      
      private function onItemClicked(evt:TouchEvent) : void
      {
         if(itemContainer.isScrolling)
         {
            return;
         }
         var touch:Touch = evt.getTouch(this);
         var target:LifesOverlayEntry = LifesOverlayEntry(evt.currentTarget);
         if(touch != null && touch.phase == "ended")
         {
            if(app.changeCurrency(int(target.item.price) * -1))
            {
               app.changeLifes(int(target.item.quantity));
               app.settingsModel.saveEvent({
                  "kind":"hearts_bought",
                  "heart_amount":int(target.item.quantity),
                  "price":int(target.item.price)
               });
            }
            else
            {
               app.addPendingPurchase("hearts",target.item.quantity,int(target.item.price));
            }
            this.hide();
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
         app.removeEventListener("adHasBeenFinished",rewardHeartAfterAd);
         bg.removeEventListener("touch",touchHandlerBg);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

