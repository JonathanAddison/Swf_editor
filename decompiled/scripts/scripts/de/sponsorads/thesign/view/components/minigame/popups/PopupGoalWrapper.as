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
      
      private function onAddedToStage(param1:Event) : void
      {
         var event:Event = param1;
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
            var _loc1_:ScrollBar = new ScrollBar();
            _loc1_.direction = "vertical";
            _loc1_.trackLayoutMode = "single";
            _loc1_.thumbProperties.defaultSkin = scrollimage;
            _loc1_.thumbProperties.downSkin = scrollimage;
            _loc1_.thumbProperties.height = scrollimage.height;
            return _loc1_;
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
         var _loc2_:Number = app.gamelevelsModel.getUnlockCost(this.spriteToShow.level);
         if(_loc2_ < 0)
         {
            return;
         }
         var _loc3_:Number = Number(app.settingsModel.getSetting("ad_starunlock"));
         var _loc4_:Boolean = false;
         if(app.isAdReady("star") && _loc2_ <= 1 && _loc3_ == 1)
         {
            _loc4_ = true;
         }
         if(_loc3_ == 1 && _loc2_ < 1)
         {
            _loc2_ = 1;
         }
         this.unlockSprite = new Sprite();
         this.unlockSprite.x = 0;
         this.unlockSprite.y = bg.y + bg.height + 20;
         content.addChild(this.unlockSprite);
         var _loc1_:Image = app.assets.getTextureAsImage("starunlock_info_bg");
         _loc1_.width = bg.width;
         _loc1_.height = 77;
         _loc1_.x = 0;
         _loc1_.y = 0;
         _loc1_.scale9Grid = new Rectangle(25,25,25,25);
         unlockSprite.addChild(_loc1_);
         if(_loc4_)
         {
            adIcon = app.assets.getTextureAsImage("videoicon");
            adIcon.width = 72;
            adIcon.height = 48;
            adIcon.x = 15;
            adIcon.y = 12;
            unlockSprite.addChild(adIcon);
         }
         var _loc5_:String = "center";
         unlockLabel = new Label();
         if(_loc4_)
         {
            unlockLabel.width = unlockSprite.width - (adIcon.x + adIcon.width + 20);
            unlockLabel.x = adIcon.x + adIcon.width + 10;
            _loc5_ = "left";
         }
         else
         {
            unlockLabel.width = unlockSprite.width - 20;
            unlockLabel.x = 10;
         }
         if(_loc3_ == 1 && _loc2_ <= 1)
         {
            unlockLabel.y = 20;
         }
         else
         {
            unlockLabel.y = 10;
         }
         if(_loc3_ == 0 || !_loc4_ && _loc3_ == 1)
         {
            unlockLabel.text = app.langModel.getLang("star_unlock").replace("%s",_loc2_);
         }
         else if(_loc3_ == 1)
         {
            unlockLabel.text = app.langModel.getLang("star_unlock_ad");
         }
         else
         {
            unlockLabel.text = app.langModel.getLang("star_unlock_free");
         }
         unlockLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",28,3355443,_loc5_,1);
         unlockLabel.textRendererProperties.wordWrap = true;
         unlockSprite.addChild(unlockLabel);
         unlockLabel.validate();
         if(_loc3_ == 0 && _loc2_ > 0 || _loc3_ == 1 && _loc2_ > 1)
         {
            unlockLabel2 = new Label();
            unlockLabel2.width = unlockSprite.width - 20;
            unlockLabel2.x = 10;
            unlockLabel2.y = unlockLabel.y + unlockLabel.height + 3 * app.config.stageScaleY;
            unlockLabel2.text = app.langModel.getLang("Wiederspielbonus").replace("%s",1);
            unlockLabel2.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",24,3355443,_loc5_,1);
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
      
      public function show(param1:PopupGoal, param2:Function = null, param3:String = "popup") : void
      {
         if(spriteToShow != null)
         {
            contentContainer.removeChild(spriteToShow);
            spriteToShow = null;
         }
         _cb_close = param2;
         spriteToShow = param1;
         contentContainer.visible = true;
         contentContainer.addChild(param1);
         options.visible = true;
         btn_close.label = app.langModel.getLang("Nein");
         btn_close.addEventListener("triggered",hide);
         btn_confirm.addEventListener("triggered",hide);
         bg.height = Math.min(MAX_CONTENT_HEIGHT,param1.height + (options.height + 30));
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
         app.playSound(param3);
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
      
      private function touchHandler(param1:TouchEvent) : void
      {
         var _loc2_:Touch = param1.getTouch(this);
         if(_loc2_ != null)
         {
            if(_loc2_.phase == "ended")
            {
               this.hideStart();
               _cb_close("unlock");
            }
         }
      }
      
      public function hide(param1:Event = null) : void
      {
         app.playSound("click");
         var _loc2_:Button = Button(param1.currentTarget);
         this.hideStart();
         if(_cb_close != null)
         {
            if(_loc2_.name == "start")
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
      
      private function onRemovedFromStage(param1:Event) : void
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

