package de.sponsorads.thesign.view.components.popups
{
   import com.greensock.TweenMax;
   import com.greensock.easing.Back;
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Button;
   import feathers.controls.Label;
   import feathers.controls.ScrollBar;
   import feathers.controls.ScrollContainer;
   import feathers.text.BitmapFontTextFormat;
   import flash.geom.Rectangle;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   
   public class PopupGalleryWrapper extends MainView
   {
      
      private var stageScale:Number = 0.5;
      
      private var MAX_CONTENT_HEIGHT:Number = 700;
      
      private var trans:Image;
      
      private var content:Sprite;
      
      private var scrollimage:Image;
      
      private var contentContainer:ScrollContainer;
      
      private var extraSprite:Sprite;
      
      private var restoreButton:Button;
      
      private var adSprite:Sprite;
      
      private var adSpriteContent:Sprite;
      
      private var adIcon:Image;
      
      private var adLabel:Label;
      
      private var bg:Image;
      
      private var spriteToShow:PopupGallery;
      
      private var _cb_close:Function;
      
      private var hideTween:TweenMax;
      
      public function PopupGalleryWrapper()
      {
         super();
         app = App.getInstance();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         var restoreButtonSkin:Image;
         this.removeEventListener("addedToStage",onAddedToStage);
         this.stageScale = app.config.stageScaleY;
         content = new Sprite();
         trans = app.assets.getTextureAsImage("trans");
         trans.width = app.config.stageWidth;
         trans.height = app.config.stageHeight;
         trans.x = 0;
         trans.y = 0;
         addChild(trans);
         bg = app.assets.getTextureAsImage("popup_bg");
         bg.width = 600;
         bg.height = 350;
         bg.x = 0;
         bg.y = 0;
         bg.scale9Grid = new Rectangle(25,25,25,25);
         bg.color = 3615052;
         content.addChild(bg);
         scrollimage = app.assets.getTextureAsImage("scrollbar");
         scrollimage.width = 7 * app.config.stageScaleX;
         scrollimage.height = 169;
         contentContainer = new ScrollContainer();
         contentContainer.width = bg.width;
         contentContainer.height = 10;
         contentContainer.x = 0;
         contentContainer.y = 0;
         contentContainer.verticalScrollPolicy = "on";
         contentContainer.horizontalScrollPolicy = "off";
         contentContainer.horizontalScrollPolicy = "off";
         contentContainer.verticalScrollPolicy = "off";
         contentContainer.verticalScrollBarFactory = function():ScrollBar
         {
            var scrollBar:ScrollBar = new ScrollBar();
            scrollBar.direction = "vertical";
            scrollBar.trackLayoutMode = "single";
            scrollBar.thumbProperties.defaultSkin = scrollimage;
            scrollBar.thumbProperties.downSkin = scrollimage;
            scrollBar.thumbProperties.height = scrollimage.height;
            return scrollBar;
         };
         content.addChild(contentContainer);
         extraSprite = new Sprite();
         extraSprite.x = 0;
         content.addChild(extraSprite);
         this.setAdSprite();
         if(adSprite != null)
         {
            adSprite.addEventListener("touch",onViewAd);
         }
         restoreButtonSkin = app.assets.getTextureAsImage("popup_footerbtn_bg");
         restoreButtonSkin.scale9Grid = new Rectangle(40,40,25,25);
         restoreButtonSkin.color = 5396831;
         restoreButton = new Button();
         restoreButton.width = bg.width;
         restoreButton.height = 50;
         restoreButton.x = 0;
         restoreButton.y = adSprite.y + adSprite.height + 20;
         restoreButton.name = "";
         restoreButton.defaultSkin = restoreButtonSkin;
         restoreButton.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",22,13553358,"center");
         restoreButton.defaultLabelProperties.wordWrap = false;
         restoreButton.label = app.langModel.getLang("Kauf wiederherstellen");
         restoreButton.addEventListener("triggered",onStartRestore);
         extraSprite.addChild(restoreButton);
         if(app.config.os == "android")
         {
            restoreButton.visible = false;
         }
         this.addChild(content);
         this.x = 0;
         this.y = 0;
         this.visible = false;
      }
      
      private function setAdSprite() : void
      {
         this.adSprite = new Sprite();
         this.adSprite.x = 0;
         this.adSprite.y = 0;
         extraSprite.addChild(this.adSprite);
         var unlockBg:Image = app.assets.getTextureAsImage("starunlock_info_bg");
         unlockBg.width = bg.width;
         unlockBg.height = 77;
         unlockBg.x = 0;
         unlockBg.y = 0;
         unlockBg.scale9Grid = new Rectangle(25,25,25,25);
         adSprite.addChild(unlockBg);
         adSpriteContent = new Sprite();
         adSprite.addChild(adSpriteContent);
         adIcon = app.assets.getTextureAsImage("videoicon");
         adIcon.width = 72;
         adIcon.height = 48;
         adIcon.x = 30;
         adIcon.y = 12;
         adSpriteContent.addChild(adIcon);
         adLabel = new Label();
         adLabel.width = unlockBg.width - adIcon.x - adIcon.width - 20;
         adLabel.x = adIcon.x + adIcon.width + 10;
         adLabel.y = 20;
         adLabel.text = app.langModel.getLang("Bild für 1x Werbung freischalten");
         adLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",28,3355443,"left",1);
         adLabel.textRendererProperties.wordWrap = true;
         adSpriteContent.addChild(adLabel);
         adLabel.validate();
         adSpriteContent.alignPivot("center","top");
         adSpriteContent.x = unlockBg.width * 0.5;
         adSpriteContent.y = 15;
      }
      
      private function onStartBuy(evt:Event) : void
      {
         app.playSound("click");
         this.hideStart();
         _cb_close("buy");
      }
      
      private function onStartRestore(evt:Event) : void
      {
         app.playSound("click");
         this.hideStart();
         _cb_close("restore");
      }
      
      private function onViewAd(evt:TouchEvent) : void
      {
         var touch:Touch = evt.getTouch(this);
         if(touch != null && touch.phase == "ended")
         {
            app.playSound("click");
            this.hideStart();
            _cb_close("ad");
         }
      }
      
      private function onClosePopup(evt:Event) : void
      {
         app.playSound("click");
         this.hideStart();
         _cb_close("cancel");
      }
      
      public function show(sprite:PopupGallery, cb_close:Function = null, sound:String = "popup") : void
      {
         if(spriteToShow != null)
         {
            spriteToShow.removeEventListener("onClosePopup",onClosePopup);
            spriteToShow.removeEventListener("onStartBuyItem",onStartBuy);
            contentContainer.removeChild(spriteToShow);
            spriteToShow = null;
         }
         _cb_close = cb_close;
         spriteToShow = sprite;
         spriteToShow.addEventListener("onClosePopup",onClosePopup);
         spriteToShow.addEventListener("onStartBuyItem",onStartBuy);
         contentContainer.visible = true;
         contentContainer.addChild(sprite);
         bg.height = Math.min(MAX_CONTENT_HEIGHT,sprite.height);
         contentContainer.height = bg.height;
         extraSprite.y = contentContainer.y + contentContainer.height + 20;
         content.alignPivot("center","center");
         content.x = app.config.stageWidth * 0.5;
         content.y = app.config.stageHeight * 0.5;
         app.playSound(sound);
         this.showFinish();
      }
      
      private function showFinish() : void
      {
         TweenMax.killTweensOf(trans);
         TweenMax.killTweensOf(content);
         this.visible = true;
         TweenMax.fromTo(trans,0.4,{"alpha":0},{"alpha":0.6});
         TweenMax.fromTo(content,0.7,{
            "scaleX":0,
            "scaleY":0,
            "alpha":0
         },{
            "scaleX":this.stageScale,
            "scaleY":this.stageScale,
            "alpha":1,
            "ease":Back.easeInOut
         });
      }
      
      private function hideStart() : void
      {
         TweenMax.to(trans,1,{"alpha":0});
         hideTween = TweenMax.to(content,0.7,{
            "scaleX":0,
            "scaleY":0,
            "alpha":0,
            "ease":Back.easeInOut,
            "onComplete":hideFinished
         });
      }
      
      private function hideFinished() : void
      {
         this.visible = false;
         hideTween = null;
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         this._cb_close = null;
         TweenMax.killTweensOf(content);
         TweenMax.killTweensOf(trans);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

