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
      
      private function onAddedToStage(param1:Event) : void
      {
         var event:Event = param1;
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
            var _loc1_:ScrollBar = new ScrollBar();
            _loc1_.direction = "vertical";
            _loc1_.trackLayoutMode = "single";
            _loc1_.thumbProperties.defaultSkin = scrollimage;
            _loc1_.thumbProperties.downSkin = scrollimage;
            _loc1_.thumbProperties.height = scrollimage.height;
            return _loc1_;
         };
         overlaySprite.addChild(itemContainer);
         this.setupItemsStart();
         this.visible = false;
         bg.addEventListener("touch",touchHandlerBg);
      }
      
      private function touchHandlerBg(param1:TouchEvent) : void
      {
         var _loc2_:Touch = param1.getTouch(this);
         if(_loc2_ != null && _loc2_.phase == "ended")
         {
            this.hide();
         }
      }
      
      private function onHide(param1:Event) : void
      {
         this.hide();
      }
      
      private function setupItemsStart() : void
      {
         app.startLoading();
         app.iapsLifesModel.getIaps(setupItems,"herzen");
      }
      
      private function setupItems(param1:Array) : void
      {
         var _loc2_:LifesOverlayEntryFlatrate = null;
         var _loc3_:LifesOverlayEntry = null;
         var _loc7_:int = 0;
         if(param1 == null || param1.length == 0)
         {
            return;
         }
         var _loc9_:Object = app.inAppModel.getHeartFlatrate();
         var _loc5_:Number = 0;
         var _loc6_:Number = 5 * app.config.stageScaleY;
         if(_loc9_ != null)
         {
            _loc2_ = new LifesOverlayEntryFlatrate(_loc9_);
            _loc2_.y = _loc6_;
            itemContainer.addChild(_loc2_);
            _loc2_.alignPivot("center","top");
            _loc2_.x = app.config.stageWidth * 0.5;
            _loc2_.addEventListener("touch",onItemFlatrateClicked);
            _loc6_ += _loc2_.height + 15 * app.config.stageScaleY;
         }
         itemsSprite = new Sprite();
         itemsSprite.y = _loc6_;
         itemContainer.addChild(itemsSprite);
         var _loc10_:Number = 0;
         _loc7_ = 0;
         while(_loc7_ < param1.length)
         {
            _loc3_ = new LifesOverlayEntry(param1[_loc7_]);
            itemsSprite.addChild(_loc3_);
            _loc3_.alignPivot("center","top");
            _loc3_.x = _loc5_;
            _loc3_.y = _loc6_;
            _loc3_.addEventListener("touch",onItemClicked);
            if((_loc10_ + 1) % 3 == 0)
            {
               _loc6_ += _loc3_.height + 15 * app.config.stageScaleY;
               _loc5_ = 0;
            }
            else
            {
               _loc5_ += _loc3_.width + 15 * app.config.stageScaleY;
            }
            _loc10_++;
            _loc7_++;
         }
         itemsSprite.alignPivot("center","top");
         itemsSprite.x = bg.width * 0.5;
         var _loc4_:PaymentRestoreButton = new PaymentRestoreButton();
         _loc4_.x = 0;
         _loc4_.y = _loc6_;
         itemContainer.addChild(_loc4_);
         _loc4_.addEventListener("touch",onRestoreStarted);
         _loc6_ += _loc4_.height;
         var _loc8_:EmptySpace = new EmptySpace();
         _loc8_.width = 1;
         _loc8_.height = 50 * app.config.stageScaleY;
         _loc8_.x = 0;
         _loc8_.y = _loc6_;
         itemContainer.addChild(_loc8_);
         overlaySprite.alignPivot("left","top");
         overlaySprite.x = 0;
         overlaySprite.y = closeBtn.y + closeBtn.height + 5 * app.config.stageScaleY;
         app.stopLoading();
         this.show();
      }
      
      private function onRestoreStarted(param1:TouchEvent) : void
      {
         if(itemContainer.isScrolling)
         {
            return;
         }
         var _loc2_:Touch = param1.getTouch(this);
         var _loc3_:PaymentRestoreButton = PaymentRestoreButton(param1.currentTarget);
         if(_loc2_ != null && _loc2_.phase == "ended")
         {
            app.startLoading();
            app.inAppModel.startRestore(onRestoreFinished);
         }
      }
      
      private function onRestoreFinished(param1:Boolean) : void
      {
         if(!param1)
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
      
      private function onItemFlatrateClicked(param1:TouchEvent) : void
      {
         var touch:Touch;
         var target:LifesOverlayEntryFlatrate;
         var item:Object;
         var evt:TouchEvent = param1;
         if(itemContainer.isScrolling)
         {
            return;
         }
         touch = evt.getTouch(this);
         target = LifesOverlayEntryFlatrate(evt.currentTarget);
         if(touch != null && touch.phase == "ended")
         {
            item = target.getItem();
            app.inAppModel.fetchPaymentInfo(function(param1:Boolean):void
            {
               var success:Boolean = param1;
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
      
      private function onPurchaseFinished(param1:Boolean = true) : void
      {
         if(param1)
         {
            app.dispatchLifesChange();
         }
      }
      
      private function onItemShareClicked(param1:TouchEvent) : void
      {
         if(itemContainer.isScrolling)
         {
            return;
         }
         var _loc2_:Touch = param1.getTouch(this);
         var _loc3_:LifesOverlayEntryShare = LifesOverlayEntryShare(param1.currentTarget);
         if(_loc2_ != null && _loc2_.phase == "ended")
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
      
      private function onItemShareWhatsappClicked(param1:TouchEvent) : void
      {
         if(itemContainer.isScrolling)
         {
            return;
         }
         var _loc2_:Touch = param1.getTouch(this);
         var _loc3_:LifesOverlayEntryWhatsapp = LifesOverlayEntryWhatsapp(param1.currentTarget);
         if(_loc2_ != null && _loc2_.phase == "ended")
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
      
      private function onItemAdsClicked(param1:TouchEvent) : void
      {
         if(itemContainer.isScrolling)
         {
            return;
         }
         var _loc2_:Touch = param1.getTouch(this);
         var _loc3_:LifesOverlayEntryAds = LifesOverlayEntryAds(param1.currentTarget);
         if(_loc2_ != null && _loc2_.phase == "ended")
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
      
      private function rewardHeartAfterAd(param1:Event = null) : void
      {
         app.removeEventListener("adHasBeenFinished",rewardHeartAfterAd);
         if(param1 != null)
         {
            if(param1.data != null && param1.data.result != null && param1.data.result != "success")
            {
               return;
            }
         }
         var _loc2_:Date = new Date();
         app.settingsModel.setSetting("latest_ad",_loc2_.time + Number(app.settingsModel.getSetting("ads_time_between")));
         app.settingsModel.saveEvent({"kind":"heart_ad"});
         app.changeLifes(1);
      }
      
      private function onItemClicked(param1:TouchEvent) : void
      {
         if(itemContainer.isScrolling)
         {
            return;
         }
         var _loc2_:Touch = param1.getTouch(this);
         var _loc3_:LifesOverlayEntry = LifesOverlayEntry(param1.currentTarget);
         if(_loc2_ != null && _loc2_.phase == "ended")
         {
            if(app.changeCurrency(int(_loc3_.item.price) * -1))
            {
               app.changeLifes(int(_loc3_.item.quantity));
               app.settingsModel.saveEvent({
                  "kind":"hearts_bought",
                  "heart_amount":int(_loc3_.item.quantity),
                  "price":int(_loc3_.item.price)
               });
            }
            else
            {
               app.addPendingPurchase("hearts",_loc3_.item.quantity,int(_loc3_.item.price));
            }
            this.hide();
         }
      }
      
      public function show() : void
      {
         var _loc2_:Number = NaN;
         var _loc3_:DisplayObject = null;
         TweenLite.killTweensOf(this);
         this.visible = true;
         TweenLite.to(bg,0.4,{"alpha":0.6});
         var _loc1_:Number = 0;
         _loc2_ = 0;
         while(_loc2_ < itemContainer.numChildren)
         {
            _loc3_ = itemContainer.getChildAt(_loc2_);
            TweenLite.fromTo(_loc3_,0.3,{
               "scaleX":0,
               "scaleY":0,
               "alpha":0
            },{
               "delay":_loc1_,
               "scaleX":1,
               "scaleY":1,
               "alpha":1,
               "ease":Back.easeInOut
            });
            _loc1_ += 0.05;
            _loc2_++;
         }
         if(itemsSprite != null)
         {
            _loc2_ = 0;
            while(_loc2_ < itemsSprite.numChildren)
            {
               _loc3_ = itemsSprite.getChildAt(_loc2_);
               TweenLite.fromTo(_loc3_,0.3,{
                  "scaleX":0,
                  "scaleY":0,
                  "alpha":0
               },{
                  "delay":_loc1_,
                  "scaleX":1,
                  "scaleY":1,
                  "alpha":1,
                  "ease":Back.easeInOut
               });
               _loc1_ += 0.05;
               _loc2_++;
            }
         }
         TweenLite.fromTo(closeBtn,0.4,{"alpha":0},{
            "delay":_loc1_,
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
      
      private function onRemovedFromStage(param1:Event) : void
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

