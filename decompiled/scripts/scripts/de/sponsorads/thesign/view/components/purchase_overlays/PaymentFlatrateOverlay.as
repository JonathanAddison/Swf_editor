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
   
   public class PaymentFlatrateOverlay extends MainView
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
      
      public function PaymentFlatrateOverlay(param1:Boolean = false)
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
         this.visible = false;
         setupItems();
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
      
      private function setupItems() : void
      {
         var _loc11_:PaymentOverlayEntryFlatrateSub = null;
         var _loc3_:PaymentOverlayEntryFlatrate = null;
         var _loc13_:Number = 0;
         var _loc14_:Number = 5 * app.config.stageScaleY;
         itemsSprite = new Sprite();
         itemsSprite.y = _loc14_;
         itemContainer.addChild(itemsSprite);
         var _loc4_:Object = app.inAppModel.getFlatratePayment();
         var _loc1_:Object = app.inAppModel.getFlatrateSub();
         if(_loc1_ != null)
         {
            _loc11_ = new PaymentOverlayEntryFlatrateSub(_loc1_);
            _loc11_.y = _loc14_;
            itemsSprite.addChild(_loc11_);
            _loc11_.x = _loc13_;
            _loc11_.y = _loc14_;
            _loc11_.addEventListener("touch",onItemClickedSub);
            _loc14_ += _loc11_.height + 15 * app.config.stageScaleY;
         }
         if(_loc4_ != null)
         {
            _loc3_ = new PaymentOverlayEntryFlatrate(_loc4_);
            _loc3_.y = _loc14_;
            itemsSprite.addChild(_loc3_);
            _loc3_.x = _loc13_;
            _loc3_.addEventListener("touch",onItemClicked);
            _loc14_ += _loc3_.height + 15 * app.config.stageScaleY;
         }
         itemsSprite.alignPivot("center","top");
         itemsSprite.x = bg.width * 0.5;
         var _loc7_:PaymentOverlayPremiuminfo = new PaymentOverlayPremiuminfo("premiuminfo_1");
         itemContainer.addChild(_loc7_);
         _loc7_.alignPivot("center","top");
         _loc7_.x = app.config.stageWidth * 0.5;
         _loc7_.y = itemsSprite.y + itemsSprite.height + 35 * app.config.stageScaleY;
         var _loc8_:PaymentOverlayPremiuminfo = new PaymentOverlayPremiuminfo("premiuminfo_2");
         itemContainer.addChild(_loc8_);
         _loc8_.alignPivot("center","top");
         _loc8_.x = app.config.stageWidth * 0.5;
         _loc8_.y = _loc7_.y + _loc7_.height + 25 * app.config.stageScaleY;
         var _loc9_:PaymentOverlayPremiuminfo = new PaymentOverlayPremiuminfo("premiuminfo_3");
         itemContainer.addChild(_loc9_);
         _loc9_.alignPivot("center","top");
         _loc9_.x = app.config.stageWidth * 0.5;
         _loc9_.y = _loc8_.y + _loc8_.height + 25 * app.config.stageScaleY;
         var _loc10_:PaymentOverlayPremiuminfo = new PaymentOverlayPremiuminfo("premiuminfo_4");
         itemContainer.addChild(_loc10_);
         _loc10_.alignPivot("center","top");
         _loc10_.x = app.config.stageWidth * 0.5;
         _loc10_.y = _loc9_.y + _loc9_.height + 25 * app.config.stageScaleY;
         var _loc5_:PaymentOverlayPremiuminfo = new PaymentOverlayPremiuminfo("premiuminfo_5");
         itemContainer.addChild(_loc5_);
         _loc5_.alignPivot("center","top");
         _loc5_.x = app.config.stageWidth * 0.5;
         _loc5_.y = _loc10_.y + _loc10_.height + 25 * app.config.stageScaleY;
         var _loc6_:PaymentOverlayPremiuminfo = new PaymentOverlayPremiuminfo("premiuminfo_6");
         itemContainer.addChild(_loc6_);
         _loc6_.alignPivot("center","top");
         _loc6_.x = app.config.stageWidth * 0.5;
         _loc6_.y = _loc5_.y + _loc5_.height + 25 * app.config.stageScaleY;
         _loc14_ = _loc6_.y + _loc6_.height + 60 * app.config.stageScaleY;
         var _loc15_:PaymentAGBButton = new PaymentAGBButton();
         itemContainer.addChild(_loc15_);
         _loc15_.alignPivot("left","top");
         _loc15_.x = 25 * app.config.stageScaleY;
         _loc15_.y = _loc14_;
         _loc14_ += 80 * app.config.stageScaleY;
         var _loc12_:PaymentDatenschutzButton = new PaymentDatenschutzButton();
         itemContainer.addChild(_loc12_);
         _loc12_.alignPivot("left","top");
         _loc12_.x = 25 * app.config.stageScaleY;
         _loc12_.y = _loc14_;
         _loc14_ += 80 * app.config.stageScaleY;
         var _loc2_:EmptySpace = new EmptySpace(1,60 * app.config.stageScaleY);
         _loc2_.y = _loc14_;
         itemContainer.addChild(_loc2_);
         overlaySprite.alignPivot("left","top");
         overlaySprite.x = 0;
         overlaySprite.y = closeBtn.y + closeBtn.height + 5 * app.config.stageScaleY;
         app.stopLoading();
         this.show();
      }
      
      private function onItemClicked(param1:TouchEvent) : void
      {
         if(itemContainer.isScrolling)
         {
            return;
         }
         var _loc2_:Touch = param1.getTouch(this);
         var _loc3_:PaymentOverlayEntryFlatrate = PaymentOverlayEntryFlatrate(param1.currentTarget);
         if(_loc2_ != null && _loc2_.phase == "ended")
         {
            app.inAppModel.initPurchase(_loc3_.getItem().identifier,onPurchaseFinished);
            this.hide();
         }
      }
      
      private function onItemClickedSub(param1:TouchEvent) : void
      {
         if(itemContainer.isScrolling)
         {
            return;
         }
         var _loc2_:Touch = param1.getTouch(this);
         var _loc3_:PaymentOverlayEntryFlatrateSub = PaymentOverlayEntryFlatrateSub(param1.currentTarget);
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
         else
         {
            app.hidePaymentOverlays();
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

