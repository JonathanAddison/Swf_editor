package de.sponsorads.thesign.view.components.minigame.popups
{
   import com.greensock.TweenMax;
   import com.greensock.easing.Back;
   import de.sponsorads.thesign.view.MainView;
   import de.sponsorads.thesign.view.components.AnimationStreifen;
   import feathers.controls.Button;
   import feathers.controls.Label;
   import feathers.controls.ScrollBar;
   import feathers.controls.ScrollContainer;
   import feathers.text.BitmapFontTextFormat;
   import flash.geom.Rectangle;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class PopupWinWrapper extends MainView
   {
      
      private var stageScale:Number = 0.5;
      
      private var MAX_CONTENT_HEIGHT:Number = 700;
      
      private var trans:Image;
      
      private var content:Sprite;
      
      private var options:Sprite;
      
      private var options_info:Sprite;
      
      private var scrollimage:Image;
      
      private var contentContainer:ScrollContainer;
      
      private var adsTitleLabel:Label;
      
      private var bg:Image;
      
      private var animStreifen:AnimationStreifen;
      
      private var options_bg:Image;
      
      private var options_info_bg:Image;
      
      private var btn_ok:Button;
      
      private var btn_confirm:Button;
      
      private var btn_close:Button;
      
      private var spriteToShow:PopupWin;
      
      private var _cb_close:Function;
      
      private var hideTween:TweenMax;
      
      public function PopupWinWrapper()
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
         options_info = new Sprite();
         trans = app.assets.getTextureAsImage("trans");
         trans.width = app.config.stageWidth;
         trans.height = app.config.stageHeight;
         trans.x = 0;
         trans.y = 0;
         addChild(trans);
         animStreifen = new AnimationStreifen();
         animStreifen.x = trans.width * 0.5;
         animStreifen.y = trans.height * 0.5;
         animStreifen.visible = false;
         animStreifen.touchable = false;
         addChild(animStreifen);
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
         options_info_bg = app.assets.getTextureAsImage("0x8cf2ec");
         options_info_bg.width = 440;
         options_info_bg.height = 70;
         options_info_bg.x = 0;
         options_info_bg.y = 0;
         options_info_bg.scale9Grid = new Rectangle(25,25,25,25);
         options_info_bg.color = 3615052;
         options_info.addChild(options_info_bg);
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
         adsTitleLabel = new Label();
         adsTitleLabel.width = bg.width;
         adsTitleLabel.x = 0;
         adsTitleLabel.y = 0;
         adsTitleLabel.text = app.langModel.getLang("win_doublerewards_popup");
         adsTitleLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",24,4705554,"center",1);
         adsTitleLabel.textRendererProperties.wordWrap = true;
         contentContainer.addChild(adsTitleLabel);
         adsTitleLabel.validate();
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
         btn_ok = new Button();
         btn_ok.width = options_info_bg.width;
         btn_ok.height = options_info_bg.height;
         btn_ok.x = 10;
         btn_ok.y = 10;
         btn_ok.name = "ok";
         btn_ok.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32,16777215,"center");
         btn_ok.defaultLabelProperties.wordWrap = false;
         btn_ok.label = app.langModel.getLang("Ja");
         options_info.addChild(btn_ok);
         this.addChild(content);
         content.addChild(options);
         options.alignPivot("left","bottom");
         options.y = bg.y + bg.height;
         content.addChild(options_info);
         options_info.alignPivot("left","bottom");
         options_info.y = bg.y + bg.height;
         this.x = 0;
         this.y = 0;
         this.visible = false;
      }
      
      public function show(param1:PopupWin, param2:Function = null, param3:String = "popup") : void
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
         adsTitleLabel.y = spriteToShow.y + spriteToShow.height - 5;
         options.visible = true;
         btn_close.addEventListener("triggered",hide);
         btn_confirm.addEventListener("triggered",hide);
         bg.height = Math.min(MAX_CONTENT_HEIGHT,param1.height + (options.height + 30));
         contentContainer.height = bg.height - options.height;
         options.y = bg.y + bg.height;
         options_info.y = bg.y + bg.height;
         content.alignPivot("center","center");
         content.x = app.config.stageWidth * 0.5;
         content.y = app.config.stageHeight * 0.5;
         var _loc5_:Number = app.gamelevelsModel.getUnlockCost(spriteToShow.level);
         var _loc4_:int = int(app.settingsModel.getSetting("ad_double_rewards"));
         if(_loc4_ == 0 || (_loc5_ == 0 || !app.adsActive() || !app.isAdReady("reward")))
         {
            adsTitleLabel.visible = false;
            options.visible = false;
            options_info.visible = true;
            btn_ok.label = "Ok";
            btn_ok.addEventListener("triggered",hide);
         }
         else
         {
            adsTitleLabel.visible = true;
            options.visible = true;
            options_info.visible = false;
            btn_close.label = app.langModel.getLang("Nein");
            btn_close.addEventListener("triggered",hide);
            btn_confirm.addEventListener("triggered",hide);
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
         TweenMax.fromTo(animStreifen,0.3,{
            "alpha":0,
            "scaleX":0,
            "scaleY":0
         },{
            "alpha":1,
            "scaleX":1,
            "scaleY":1
         });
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
      
      public function hide(param1:Event = null) : void
      {
         app.playSound("click");
         var _loc2_:Button = Button(param1.currentTarget);
         this.hideStart();
         if(_loc2_.name == "confirm")
         {
            _cb_close(true);
         }
         else
         {
            _cb_close(false);
         }
      }
      
      private function hideStart() : void
      {
         TweenMax.to(trans,1,{"alpha":0});
         TweenMax.to(animStreifen,1,{"alpha":0});
         hideTween = TweenMax.to(content,0.7,{
            "scaleX":0,
            "scaleY":0,
            "alpha":0,
            "ease":Back.easeInOut,
            "onComplete":hideFinished
         });
         btn_close.removeEventListener("triggered",hide);
         btn_confirm.removeEventListener("triggered",hide);
         btn_ok.removeEventListener("triggered",hide);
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
         if(animStreifen != null)
         {
            animStreifen.stopAnimation();
         }
         TweenMax.killTweensOf(content);
         TweenMax.killTweensOf(trans);
         btn_confirm.removeEventListener("triggered",hide);
         btn_close.removeEventListener("triggered",hide);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

