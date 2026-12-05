package de.sponsorads.thesign.view.components.minigame.popups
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
   
   public class PopupGoalWrapper extends MainView
   {
      
      private var stageScale:Number = 0.5;
      
      private var MAX_CONTENT_HEIGHT:Number = 700;
      
      private var trans:Image;
      
      private var content:Sprite;
      
      private var options:Sprite;
      
      private var scrollimage:Image;
      
      private var contentContainer:ScrollContainer;
      
      private var unlockSprite:Sprite;
      
      private var unlockLabel:Label;
      
      private var unlockLabel2:Label;
      
      private var unlockInfo:Button;
      
      private var adIcon:Image;
      
      private var bg:Image;
      
      private var options_bg:Image;
      
      private var btn_close:Button;
      
      private var btn_confirm:Button;
      
      private var spriteToShow:PopupGoal;
      
      private var _cb_close:Function;
      
      private var hideTween:TweenMax;
      
      public function PopupGoalWrapper()
      {
         super();
         app = App.getInstance();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         this.stageScale = app.config.stageScaleY;
         content = new Sprite();
         options = new Sprite();
         trans = app.assets.getTextureAsImage("trans");
         trans.width = app.config.stageWidth;
         trans.height = app.config.stageHeight;
         trans.x = 0;
         trans.y = 0;
         addChild(trans);
         bg = app.assets.getTextureAsImage("popup_bg");
         bg.width = 440;
         bg.height = 270;
         bg.x = 0;
         bg.y = 0;
         bg.scale9Grid = new Rectangle(25,25,25,25);
         bg.color = 3615052;
         content.addChild(bg);
         options_bg = app.assets.getTextureAsImage("popup_bottom");
         options_bg.width = 440;
         options_bg.height = 60;
         options_bg.x = 0;
         options_bg.y = 0;
         options_bg.scale9Grid = new Rectangle(25,25,25,25);
         options_bg.color = 3615052;
         options.addChild(options_bg);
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
         contentContainer.verticalScrollPolicy = "on";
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
         btn_confirm = new Button();
         btn_confirm.width = options_bg.width * 0.5;
         btn_confirm.height = options_bg.height;
         btn_confirm.x = options_bg.width * 0.5;
         btn_confirm.y = 10;
         btn_confirm.name = "start";
         btn_confirm.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32,16777215,"center");
         btn_confirm.defaultLabelProperties.wordWrap = false;
         btn_confirm.label = app.langModel.getLang("Ja");
         options.addChild(btn_confirm);
         btn_close = new Button();
         btn_close.width = options_bg.width * 0.5;
         btn_close.height = options_bg.height;
         btn_close.x = 0;
         btn_close.y = 10;
         btn_close.name = "close";
         btn_close.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32,16777215,"center");
         btn_close.defaultLabelProperties.wordWrap = false;
         btn_close.label = app.langModel.getLang("Nein");
         options.addChild(btn_close);
         this.addChild(content);
         content.addChild(options);
         options.alignPivot("left","bottom");
         options.y = bg.y + bg.height;
         this.x = 0;
         this.y = 0;
         this.visible = false;
      }
      
      private function setUnlockSprite() : void
      {
         var unlockCosts:Number = app.gamelevelsModel.getUnlockCost(this.spriteToShow.level);
         if(unlockCosts < 0)
         {
            return;
         }
         var ad_unlock:Number = Number(app.settingsModel.getSetting("ad_starunlock"));
         var showAdOption:Boolean = false;
         if(app.isAdReady("star") && unlockCosts <= 1 && ad_unlock == 1)
         {
            showAdOption = true;
         }
         if(ad_unlock == 1 && unlockCosts < 1)
         {
            unlockCosts = 1;
         }
         this.unlockSprite = new Sprite();
         this.unlockSprite.x = 0;
         this.unlockSprite.y = bg.y + bg.height + 20;
         content.addChild(this.unlockSprite);
         var unlockBg:Image = app.assets.getTextureAsImage("starunlock_info_bg");
         unlockBg.width = bg.width;
         unlockBg.height = 77;
         unlockBg.x = 0;
         unlockBg.y = 0;
         unlockBg.scale9Grid = new Rectangle(25,25,25,25);
         unlockSprite.addChild(unlockBg);
         if(showAdOption)
         {
            adIcon = app.assets.getTextureAsImage("videoicon");
            adIcon.width = 72;
            adIcon.height = 48;
            adIcon.x = 15;
            adIcon.y = 12;
            unlockSprite.addChild(adIcon);
         }
         var textFormat:String = "center";
         unlockLabel = new Label();
         if(showAdOption)
         {
            unlockLabel.width = unlockSprite.width - (adIcon.x + adIcon.width + 20);
            unlockLabel.x = adIcon.x + adIcon.width + 10;
            textFormat = "left";
         }
         else
         {
            unlockLabel.width = unlockSprite.width - 20;
            unlockLabel.x = 10;
         }
         if(ad_unlock == 1 && unlockCosts <= 1)
         {
            unlockLabel.y = 20;
         }
         else
         {
            unlockLabel.y = 10;
         }
         if(ad_unlock == 0 || !showAdOption && ad_unlock == 1)
         {
            unlockLabel.text = app.langModel.getLang("star_unlock").replace("%s",unlockCosts);
         }
         else if(ad_unlock == 1)
         {
            unlockLabel.text = app.langModel.getLang("star_unlock_ad");
         }
         else
         {
            unlockLabel.text = app.langModel.getLang("star_unlock_free");
         }
         unlockLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",28,3355443,textFormat,1);
         unlockLabel.textRendererProperties.wordWrap = true;
         unlockSprite.addChild(unlockLabel);
         unlockLabel.validate();
         if(ad_unlock == 0 && unlockCosts > 0 || ad_unlock == 1 && unlockCosts > 1)
         {
            unlockLabel2 = new Label();
            unlockLabel2.width = unlockSprite.width - 20;
            unlockLabel2.x = 10;
            unlockLabel2.y = unlockLabel.y + unlockLabel.height + 3 * app.config.stageScaleY;
            unlockLabel2.text = app.langModel.getLang("Wiederspielbonus").replace("%s",1);
            unlockLabel2.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",24,3355443,textFormat,1);
            unlockLabel2.textRendererProperties.wordWrap = true;
            unlockSprite.addChild(unlockLabel2);
         }
         unlockInfo = new Button();
         unlockInfo.width = 52;
         unlockInfo.height = 68;
         unlockInfo.x = unlockSprite.x + unlockSprite.width + 10;
         unlockInfo.y = unlockSprite.y + 5;
         unlockInfo.name = "unlock";
         unlockInfo.defaultSkin = app.assets.getTextureAsImage("starunlock_info_btn");
         content.addChild(unlockInfo);
      }
      
      private function showUnlockInfo() : void
      {
         app.showPopup(app.langModel.getLang("star_unlock_info"),"info",null,null,"minigame");
      }
      
      public function show(sprite:PopupGoal, cb_close:Function = null, sound:String = "popup") : void
      {
         if(spriteToShow != null)
         {
            contentContainer.removeChild(spriteToShow);
            spriteToShow = null;
         }
         _cb_close = cb_close;
         spriteToShow = sprite;
         contentContainer.visible = true;
         contentContainer.addChild(sprite);
         options.visible = true;
         btn_close.label = app.langModel.getLang("Nein");
         btn_close.addEventListener("triggered",hide);
         btn_confirm.addEventListener("triggered",hide);
         bg.height = Math.min(MAX_CONTENT_HEIGHT,sprite.height + (options.height + 30));
         contentContainer.height = bg.height - options.height;
         options.y = bg.y + bg.height;
         content.alignPivot("center","center");
         content.x = app.config.stageWidth * 0.5;
         content.y = app.config.stageHeight * 0.5;
         this.setUnlockSprite();
         if(unlockSprite != null)
         {
            unlockSprite.addEventListener("touch",touchHandler);
         }
         if(unlockInfo != null)
         {
            unlockInfo.addEventListener("triggered",showUnlockInfo);
         }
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
      
      private function touchHandler(evt:TouchEvent) : void
      {
         var touch:Touch = evt.getTouch(this);
         if(touch != null)
         {
            if(touch.phase == "ended")
            {
               this.hideStart();
               _cb_close("unlock");
            }
         }
      }
      
      public function hide(evt:Event = null) : void
      {
         app.playSound("click");
         var btn:Button = Button(evt.currentTarget);
         this.hideStart();
         if(_cb_close != null)
         {
            if(btn.name == "start")
            {
               _cb_close("start");
            }
            else
            {
               _cb_close("cancel");
            }
         }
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
         btn_close.removeEventListener("triggered",hide);
         btn_confirm.removeEventListener("triggered",hide);
         btn_close.removeEventListener("triggered",hide);
         if(unlockSprite != null)
         {
            unlockSprite.removeEventListener("touch",touchHandler);
         }
         if(unlockInfo != null)
         {
            unlockInfo.removeEventListener("triggered",showUnlockInfo);
         }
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
         btn_close.removeEventListener("triggered",hide);
         btn_confirm.removeEventListener("triggered",hide);
         btn_close.removeEventListener("triggered",hide);
         if(unlockSprite != null)
         {
            unlockSprite.removeEventListener("touch",touchHandler);
         }
         if(unlockInfo != null)
         {
            unlockInfo.removeEventListener("triggered",showUnlockInfo);
         }
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

