package de.sponsorads.thesign.view.components.purchase_overlays.boosts
{
   import com.greensock.TweenLite;
   import de.sponsorads.thesign.view.MainView;
   import de.sponsorads.thesign.view.components.PurchaseOverlayCloseButton;
   import de.sponsorads.thesign.view.components.chat.entries.EmptySpace;
   import de.sponsorads.thesign.view.components.header.CurrencyShow;
   import feathers.controls.Label;
   import feathers.controls.ScrollBar;
   import feathers.controls.ScrollContainer;
   import feathers.controls.text.BitmapFontTextRenderer;
   import feathers.core.ITextRenderer;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   
   public class BombBoostOverlay extends MainView
   {
      
      private const ANIMATION_SPEED:Number = 0.2;
      
      private var bg:Image;
      
      private var bg_container:Image;
      
      private var overlaySprite:Sprite;
      
      private var headerSprite:Sprite;
      
      private var itemsSprite:Sprite;
      
      private var itemContainer:ScrollContainer;
      
      private var scrollimage:Image;
      
      private var currencyShow:CurrencyShow;
      
      private var headerLabel:Label;
      
      private var closeBtn:PurchaseOverlayCloseButton;
      
      public function BombBoostOverlay()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         var head_bg:Image;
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
         headerSprite = new Sprite();
         headerSprite.x = 0;
         headerSprite.y = 0;
         overlaySprite.addChild(headerSprite);
         head_bg = app.assets.getTextureAsImage("header_bg");
         head_bg.width = app.config.stageWidth;
         head_bg.height = 90 * app.config.stageScaleY;
         head_bg.x = 0;
         head_bg.y = 0;
         head_bg.color = 4342338;
         headerSprite.addChild(head_bg);
         this.currencyShow = new CurrencyShow("left");
         headerSprite.addChild(this.currencyShow);
         this.currencyShow.x = 13;
         this.currencyShow.y = 0;
         this.currencyShow.deactivateClickEvents();
         headerLabel = new Label();
         headerLabel.width = app.config.stageWidth;
         headerLabel.x = 0;
         headerLabel.y = 20 * app.config.stageScaleY;
         headerLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         headerLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",28 * app.config.stageScaleY,16777215,"center",7);
         headerLabel.textRendererProperties.wordWrap = true;
         headerLabel.text = app.langModel.getLang("Bomb-Boosts hinzufügen");
         headerLabel.touchable = false;
         headerSprite.addChild(headerLabel);
         headerLabel.validate();
         closeBtn = new PurchaseOverlayCloseButton();
         headerSprite.addChild(closeBtn);
         closeBtn.alignPivot("left","top");
         closeBtn.x = app.config.stageWidth - closeBtn.width;
         closeBtn.y = 0;
         closeBtn.addEventListener("purchaseOverlayCloseClicked",onHide);
         scrollimage = app.assets.getTextureAsImage("scrollbar");
         scrollimage.width = 7 * app.config.stageScaleX;
         scrollimage.height = 169 * app.config.stageScaleY;
         bg_container = app.assets.getTextureAsImage("trans_white");
         bg_container.width = app.config.stageWidth;
         bg_container.height = app.config.stageHeight - (headerSprite.y + headerSprite.height) - app.config.getSafeSpace();
         bg_container.x = 0;
         bg_container.y = headerSprite.y + headerSprite.height - 15 * app.config.stageScaleY;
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
         app.iapsLifesModel.getIaps(setupItems,"boost_bomb");
      }
      
      private function setupItems(items:Array) : void
      {
         var bombOverlayEntry:BombBoostEntry = null;
         var i:int = 0;
         var y:int = 15 * app.config.stageScaleY;
         for(i = 0; i < items.length; )
         {
            bombOverlayEntry = new BombBoostEntry(items[i]);
            itemContainer.addChild(bombOverlayEntry);
            bombOverlayEntry.alignPivot("center","top");
            bombOverlayEntry.x = app.config.stageWidth * 0.5;
            bombOverlayEntry.y = y;
            bombOverlayEntry.addEventListener("touch",onItemClicked);
            y += bombOverlayEntry.height + 15 * app.config.stageScaleY;
            i++;
         }
         var emptySpace:EmptySpace = new EmptySpace();
         emptySpace.width = 1;
         emptySpace.height = 50 * app.config.stageScaleY;
         emptySpace.x = 0;
         emptySpace.y = y;
         itemContainer.addChild(emptySpace);
         overlaySprite.alignPivot("left","bottom");
         overlaySprite.x = 0;
         overlaySprite.y = app.config.stageHeight + overlaySprite.height;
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
         var target:BombBoostEntry = BombBoostEntry(evt.currentTarget);
         if(touch != null && touch.phase == "ended")
         {
            if(app.changeCurrency(int(target.item.price) * -1))
            {
               app.settingsModel.saveEvent({
                  "kind":"boost_bought",
                  "boost_kind":"bomb",
                  "boost_amount":int(target.item.quantity),
                  "price":int(target.item.price)
               });
               app.changeBoostAmount("bomb",int(target.item.quantity));
            }
            else
            {
               app.addPendingPurchase("bomb",target.item.quantity,int(target.item.price));
            }
            this.hide();
         }
      }
      
      public function show() : void
      {
         TweenLite.killTweensOf(this);
         this.visible = true;
         TweenLite.to(bg,0.4,{"alpha":0.6});
         TweenLite.to(overlaySprite,0.2,{"y":app.config.stageHeight});
      }
      
      public function hide() : void
      {
         TweenLite.killTweensOf(this);
         TweenLite.to(bg,0.4,{"alpha":0});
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

