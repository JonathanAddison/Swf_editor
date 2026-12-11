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
      
      public function PaymentOverlay(param1:Boolean = false)
      {
         super();
         this.onlypremium = param1;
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
            app.resolvePendingPurchases(false);
            this.hide();
         }
      }
      
      private function onHide(param1:Event) : void
      {
         app.resolvePendingPurchases(false);
         this.hide();
      }
      
      private function setupItemsStart() : void
      {
         app.startLoading();
         app.inAppModel.getIaps(setupItems);
      }
      
      private function setupItems(param1:Array) : void
      {
         var _loc6_:PaymentOverlayEntry = null;
         var _loc3_:PaymentFlatrateInfo = null;
         var _loc10_:PaymentPremiumInfo = null;
         var _loc5_:Number = NaN;
         var _loc16_:PaymentOverlayEntryAd = null;
         var _loc4_:int = 0;
         var _loc7_:PaymentOverlayPremiuminfo = null;
         var _loc8_:PaymentOverlayPremiuminfo = null;
         var _loc9_:PaymentOverlayPremiuminfo = null;
         if(param1 == null || param1.length == 0)
         {
            return;
         }
         var _loc13_:Number = 0;
         var _loc15_:Number = 5 * app.config.stageScaleY;
         itemsSprite = new Sprite();
         itemsSprite.y = _loc15_;
         itemContainer.addChild(itemsSprite);
         var _loc11_:Boolean = app.settingsModel.hasPremium();
         var _loc14_:Boolean = app.settingsModel.hasFlat();
         if(!_loc14_)
         {
            _loc3_ = new PaymentFlatrateInfo();
            _loc3_.y = _loc15_;
            itemsSprite.addChild(_loc3_);
            _loc3_.x = _loc13_;
            _loc3_.y = _loc15_;
            _loc3_.addEventListener("touch",onFlatrateInfoClicked);
            _loc15_ += _loc3_.height + 15 * app.config.stageScaleY;
         }
         if(!_loc11_ && !_loc14_)
         {
            if(!_loc11_)
            {
               _loc10_ = new PaymentPremiumInfo();
               _loc10_.y = _loc15_;
               itemsSprite.addChild(_loc10_);
               _loc10_.x = _loc13_;
               _loc10_.addEventListener("touch",onPremiumInfoClicked);
               _loc15_ += _loc10_.height + 15 * app.config.stageScaleY;
            }
         }
         if(!onlypremium)
         {
            _loc5_ = 0;
            if(app.settingsModel.isBicAdsActive() && app.adsActive())
            {
               if(int(app.settingsModel.getSetting("ad_bics_noad")) == 1 || app.isAdReady("bics"))
               {
                  _loc16_ = new PaymentOverlayEntryAd();
                  itemsSprite.addChild(_loc16_);
                  _loc16_.x = _loc13_;
                  _loc16_.y = _loc15_;
                  _loc16_.addEventListener("touch",onItemClickedAd);
                  _loc5_ += 1;
                  _loc13_ += _loc16_.width + 15 * app.config.stageScaleY;
               }
            }
            _loc4_ = 0;
            while(_loc4_ < param1.length)
            {
               if(param1[_loc4_].iap_type == "iap")
               {
                  if(!(param1[_loc4_].premium == 1 || param1[_loc4_].special == 1))
                  {
                     if(param1[_loc4_].quantity < 999999)
                     {
                        _loc6_ = new PaymentOverlayEntry(param1[_loc4_]);
                        itemsSprite.addChild(_loc6_);
                        _loc6_.x = _loc13_;
                        _loc6_.y = _loc15_;
                        _loc6_.addEventListener("touch",onItemClicked);
                        if((_loc5_ + 1) % 3 == 0)
                        {
                           _loc15_ += _loc6_.height + 15 * app.config.stageScaleY;
                           _loc13_ = 0;
                        }
                        else
                        {
                           _loc13_ += _loc6_.width + 15 * app.config.stageScaleY;
                        }
                        _loc5_++;
                     }
                  }
               }
               _loc4_++;
            }
            _loc15_ = itemsSprite.y + itemsSprite.height + 46 * app.config.stageScaleY;
         }
         itemsSprite.alignPivot("center","top");
         itemsSprite.x = bg.width * 0.5;
         if(!onlypremium)
         {
            infoText = new Label();
            infoText.width = bg.width;
            infoText.x = 0;
            infoText.y = _loc15_;
            infoText.text = app.langModel.getLang("premium_info_bottom");
            infoText.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",26 * app.config.stageScaleY,16777215,"center",4);
            infoText.textRendererProperties.wordWrap = true;
            itemContainer.addChild(infoText);
            _loc15_ += 80 * app.config.stageScaleY;
         }
         if(onlypremium)
         {
            _loc7_ = new PaymentOverlayPremiuminfo("premiuminfo_1");
            itemContainer.addChild(_loc7_);
            _loc7_.alignPivot("center","top");
            _loc7_.x = app.config.stageWidth * 0.5;
            _loc7_.y = itemsSprite.y + itemsSprite.height + 35 * app.config.stageScaleY;
            _loc8_ = new PaymentOverlayPremiuminfo("premiuminfo_2");
            itemContainer.addChild(_loc8_);
            _loc8_.alignPivot("center","top");
            _loc8_.x = app.config.stageWidth * 0.5;
            _loc8_.y = _loc7_.y + _loc7_.height + 25 * app.config.stageScaleY;
            _loc9_ = new PaymentOverlayPremiuminfo("premiuminfo_3");
            itemContainer.addChild(_loc9_);
            _loc9_.alignPivot("center","top");
            _loc9_.x = app.config.stageWidth * 0.5;
            _loc9_.y = _loc8_.y + _loc8_.height + 25 * app.config.stageScaleY;
            _loc15_ = _loc9_.y + _loc9_.height + 60 * app.config.stageScaleY;
         }
         var _loc17_:PaymentAGBButton = new PaymentAGBButton();
         itemContainer.addChild(_loc17_);
         _loc17_.alignPivot("left","top");
         _loc17_.x = 25 * app.config.stageScaleY;
         _loc17_.y = _loc15_;
         _loc15_ += 80 * app.config.stageScaleY;
         var _loc12_:PaymentDatenschutzButton = new PaymentDatenschutzButton();
         itemContainer.addChild(_loc12_);
         _loc12_.alignPivot("left","top");
         _loc12_.x = 25 * app.config.stageScaleY;
         _loc12_.y = _loc15_;
         _loc15_ += 80 * app.config.stageScaleY;
         var _loc2_:PaymentRestoreButton = new PaymentRestoreButton();
         itemContainer.addChild(_loc2_);
         _loc2_.alignPivot("right","top");
         _loc2_.x = app.config.stageWidth - 25 * app.config.stageScaleY;
         _loc2_.y = _loc15_;
         _loc2_.addEventListener("touch",onRestoreStarted);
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
      
      private function onItemClickedAd(param1:TouchEvent) : void
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         if(itemContainer.isScrolling)
         {
            return;
         }
         var _loc2_:Touch = param1.getTouch(this);
         var _loc5_:PaymentOverlayEntryAd = PaymentOverlayEntryAd(param1.currentTarget);
         if(_loc2_ != null && _loc2_.phase == "ended")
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
            _loc3_ = int(app.settingsModel.getSetting("ad_bics_limit"));
            _loc4_ = int(app.settingsModel.getSetting("ad_bics_count"));
            if(_loc3_ > 0 && _loc3_ <= _loc4_)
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
      
      private function rewardAdView(param1:Event) : void
      {
         var adReward:int;
         var adCount:int;
         var evt:Event = param1;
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
               var _loc1_:int = int(app.settingsModel.getSetting("ad_bics"));
               app.changeCurrency(_loc1_);
            },2500);
         }
      }
      
      private function onPremiumInfoClicked(param1:TouchEvent) : void
      {
         if(itemContainer.isScrolling)
         {
            return;
         }
         var _loc2_:Touch = param1.getTouch(this);
         var _loc3_:PaymentPremiumInfo = PaymentPremiumInfo(param1.currentTarget);
         if(_loc2_ != null && _loc2_.phase == "ended")
         {
            app.showPaymentOverlay("premiuminfo");
         }
      }
      
      private function onFlatrateInfoClicked(param1:TouchEvent) : void
      {
         if(itemContainer.isScrolling)
         {
            return;
         }
         var _loc2_:Touch = param1.getTouch(this);
         var _loc3_:PaymentFlatrateInfo = PaymentFlatrateInfo(param1.currentTarget);
         if(_loc2_ != null && _loc2_.phase == "ended")
         {
            app.showPaymentOverlay("flatrateinfo");
         }
      }
      
      private function onItemClicked(param1:TouchEvent) : void
      {
         if(itemContainer.isScrolling)
         {
            return;
         }
         var _loc2_:Touch = param1.getTouch(this);
         var _loc3_:IPaymentOverlayEntry = IPaymentOverlayEntry(param1.currentTarget);
         if(_loc2_ != null && _loc2_.phase == "ended")
         {
            app.inAppModel.initPurchase(_loc3_.getItem().identifier,onPurchaseFinished);
            this.hide();
         }
      }
      
      private function onPurchaseFinished(param1:Boolean) : void
      {
         if(!param1)
         {
            app.resolvePendingPurchases(false);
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
            TweenLite.fromTo(_loc3_,0.3,{"alpha":0},{
               "delay":_loc1_,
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
         bg.removeEventListener("touch",touchHandlerBg);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

