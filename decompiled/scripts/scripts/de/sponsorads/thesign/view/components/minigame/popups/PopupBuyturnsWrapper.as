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
   
   public class PopupBuyturnsWrapper extends MainView
   {
      
      private var stageScale:Number = 0.5;
      
      private var MAX_CONTENT_HEIGHT:Number = 700;
      
      private var trans:Image;
      
      private var content:Sprite;
      
      private var options:Sprite;
      
      private var scrollimage:Image;
      
      private var contentContainer:ScrollContainer;
      
      private var adSprite:Sprite;
      
      private var adIcon:Image;
      
      private var adLabel:Label;
      
      private var bg:Image;
      
      private var options_bg:Image;
      
      private var btn_close:Button;
      
      private var btn_confirm:Button;
      
      private var turnsByAds:int = 0;
      
      private var spriteToShow:PopupBuyturns;
      
      private var _cb_close:Function;
      
      private var hideTween:TweenMax;
      
      public function PopupBuyturnsWrapper()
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
         btn_confirm.name = "confirm";
         btn_confirm.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32,16777215,"center");
         btn_confirm.defaultLabelProperties.wordWrap = false;
         btn_confirm.label = app.langModel.getLang("Ja");
         options.addChild(btn_confirm);
         btn_close = new Button();
         btn_close.width = options_bg.width * 0.5;
         btn_close.height = options_bg.height;
         btn_close.x = 0;
         btn_close.y = 10;
         btn_close.name = "cancel";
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
      
      private function setAdSprite() : void
      {
         var _loc2_:Number = Number(app.settingsModel.getSetting("turns_adview"));
         var _loc3_:Number = Number(app.settingsModel.getSetting("turns_adview_limit"));
         if(_loc2_ <= 0 || _loc3_ <= this.turnsByAds || !app.isAdReady("bonusturns"))
         {
            return;
         }
         this.adSprite = new Sprite();
         this.adSprite.x = 0;
         this.adSprite.y = bg.y + bg.height + 20;
         content.addChild(this.adSprite);
         var _loc1_:Image = app.assets.getTextureAsImage("starunlock_info_bg");
         _loc1_.width = bg.width;
         _loc1_.height = 77;
         _loc1_.x = 0;
         _loc1_.y = 0;
         _loc1_.scale9Grid = new Rectangle(25,25,25,25);
         adSprite.addChild(_loc1_);
         adIcon = app.assets.getTextureAsImage("videoicon");
         adIcon.width = 72;
         adIcon.height = 48;
         adIcon.x = 15;
         adIcon.y = 12;
         adSprite.addChild(adIcon);
         adLabel = new Label();
         adLabel.width = adSprite.width - 20;
         adLabel.x = adIcon.x + adIcon.width + 10;
         adLabel.y = 20;
         if(_loc2_ == 1)
         {
            adLabel.text = app.langModel.getLang("Unlock turn through ads");
         }
         else
         {
            adLabel.text = app.langModel.getLang("Unlock turns through ads").replace("%s1",_loc2_);
         }
         adLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",28,3355443,"left",1);
         adLabel.textRendererProperties.wordWrap = true;
         adSprite.addChild(adLabel);
         adLabel.validate();
      }
      
      public function show(param1:PopupBuyturns, param2:int = 0, param3:Function = null, param4:String = "popup") : void
      {
         this.turnsByAds = param2;
         if(spriteToShow != null)
         {
            contentContainer.removeChild(spriteToShow);
            spriteToShow = null;
         }
         _cb_close = param3;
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
         this.setAdSprite();
         if(adSprite != null)
         {
            adSprite.addEventListener("touch",touchHandler);
         }
         app.playSound(param4);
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
               _cb_close("ad");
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
            if(_loc2_.name == "confirm")
            {
               _cb_close("purchase");
            }
            else
            {
               _cb_close("cancelled");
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
         if(adSprite != null)
         {
            adSprite.removeEventListener("touch",touchHandler);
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
         if(adSprite != null)
         {
            adSprite.removeEventListener("touch",touchHandler);
         }
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

