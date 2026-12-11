package de.sponsorads.thesign.view.components.popups
{
   import com.greensock.TweenMax;
   import com.greensock.easing.Back;
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Button;
   import feathers.controls.Label;
   import feathers.controls.text.BitmapFontTextRenderer;
   import feathers.core.ITextRenderer;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class PopupAd extends MainView
   {
      
      public static const CHANGE_PAGE:String = "changePageToChat";
      
      private var stageScale:Number = 0.5;
      
      private var trans:Image;
      
      private var content:Sprite;
      
      private var options_info:Sprite;
      
      private var bg:Image;
      
      private var options_bg:Sprite;
      
      private var btn_ok_bg:Image;
      
      private var btn_ok_Label:Button;
      
      private var rightTopIcon:Image;
      
      private var titleLabel:Label;
      
      private var descLabel2:Label;
      
      private var descLabel1:Label;
      
      private var _cb_close:Function;
      
      private var hideTween:TweenMax;
      
      public function PopupAd()
      {
         super();
         app = App.getInstance();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         var reason1Img:Image;
         var reason1:Label;
         var reason2Img:Image;
         var reason2:Label;
         var reason3Img:Image;
         var reason3:Label;
         var reason4Img:Image;
         var reason4:Label;
         var event:Event = param1;
         this.removeEventListener("addedToStage",onAddedToStage);
         this.stageScale = app.config.stageScaleY;
         content = new Sprite();
         options_info = new Sprite();
         trans = app.assets.getTextureAsImage("trans");
         trans.width = app.config.stageWidth;
         trans.height = app.config.stageHeight;
         trans.x = 0;
         trans.y = 0;
         addChild(trans);
         bg = app.assets.getTextureAsImage("popupad_bg");
         bg.width = 600;
         bg.height = 940;
         bg.x = 0;
         bg.y = 0;
         content.addChild(bg);
         rightTopIcon = app.assets.getTextureAsImage("popupad_check");
         rightTopIcon.width = 143;
         rightTopIcon.height = 128;
         content.addChild(rightTopIcon);
         rightTopIcon.alignPivot("right","top");
         rightTopIcon.x = bg.width - 26;
         rightTopIcon.y = 32;
         titleLabel = new Label();
         titleLabel.width = bg.width - 150;
         titleLabel.x = 30;
         titleLabel.y = 64;
         titleLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",36,16777215,"center",3);
         titleLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         titleLabel.textRendererProperties.wordWrap = true;
         titleLabel.text = app.langModel.getLang("popup.ad.headline");
         titleLabel.touchable = false;
         content.addChild(titleLabel);
         titleLabel.validate();
         descLabel1 = new Label();
         descLabel1.width = bg.width - 60;
         descLabel1.x = 30;
         descLabel1.y = 200;
         descLabel1.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         descLabel1.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",28,16777215,"center",7);
         descLabel1.textRendererProperties.wordWrap = true;
         descLabel1.text = app.langModel.getLang("popup.ad.text.1");
         descLabel1.touchable = false;
         content.addChild(descLabel1);
         descLabel1.validate();
         descLabel2 = new Label();
         descLabel2.width = bg.width - 60;
         descLabel2.x = 30;
         descLabel2.y = descLabel1.y + descLabel1.height + 32;
         descLabel2.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",28,16777215,"center",7);
         descLabel2.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         descLabel2.textRendererProperties.wordWrap = true;
         descLabel2.text = app.langModel.getLang("popup.ad.text.2");
         descLabel2.touchable = false;
         content.addChild(descLabel2);
         descLabel2.validate();
         reason1Img = app.assets.getTextureAsImage("popupad_book");
         reason1Img.width = 94;
         reason1Img.height = 108;
         reason1Img.x = 30;
         reason1Img.y = descLabel2.y + descLabel2.height + 32;
         content.addChild(reason1Img);
         reason1 = new Label();
         reason1.width = bg.width - 185;
         reason1.x = 135;
         reason1.y = reason1Img.y + 15;
         reason1.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",28,16777215,"left",7);
         reason1.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         reason1.textRendererProperties.wordWrap = true;
         reason1.text = app.langModel.getLang("popup.ad.reason.1");
         reason1.touchable = false;
         content.addChild(reason1);
         reason1.validate();
         reason2Img = app.assets.getTextureAsImage("popupad_present");
         reason2Img.width = 94;
         reason2Img.height = 108;
         reason2Img.x = 23;
         reason2Img.y = reason1.y + reason1.height + 22;
         content.addChild(reason2Img);
         reason2 = new Label();
         reason2.width = bg.width - 185;
         reason2.x = 135;
         reason2.y = reason2Img.y + 20;
         reason2.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",28,16777215,"left",7);
         reason2.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         reason2.textRendererProperties.wordWrap = true;
         reason2.text = app.langModel.getLang("popup.ad.reason.2");
         reason2.touchable = false;
         content.addChild(reason2);
         reason2.validate();
         reason3Img = app.assets.getTextureAsImage("popupad_person");
         reason3Img.width = 94;
         reason3Img.height = 108;
         reason3Img.x = 30;
         reason3Img.y = reason2.y + reason2.height + 12;
         content.addChild(reason3Img);
         reason3 = new Label();
         reason3.width = bg.width - 185;
         reason3.x = 135;
         reason3.y = reason3Img.y + 20;
         reason3.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",28,16777215,"left",7);
         reason3.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         reason3.textRendererProperties.wordWrap = true;
         reason3.text = app.langModel.getLang("popup.ad.reason.3");
         reason3.touchable = false;
         content.addChild(reason3);
         reason3.validate();
         reason4Img = app.assets.getTextureAsImage("popupad_star");
         reason4Img.width = 94;
         reason4Img.height = 108;
         reason4Img.x = 40;
         reason4Img.y = reason3.y + reason3.height + 6;
         content.addChild(reason4Img);
         reason4 = new Label();
         reason4.width = bg.width - 185;
         reason4.x = 135;
         reason4.y = reason4Img.y + 42;
         reason4.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",28,16777215,"left",7);
         reason4.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         reason4.textRendererProperties.wordWrap = true;
         reason4.text = app.langModel.getLang("popup.ad.reason.4");
         reason4.touchable = false;
         content.addChild(reason4);
         reason4.validate();
         options_bg = new Sprite();
         options_bg.width = 500;
         options_bg.height = 60;
         options_bg.x = 0;
         options_bg.y = 0;
         btn_ok_bg = app.assets.getTextureAsImage("popupad_btn");
         btn_ok_bg.width = 304;
         btn_ok_bg.height = 74;
         btn_ok_bg.x = 15;
         btn_ok_bg.y = 0;
         btn_ok_Label = new Button();
         btn_ok_Label.width = 304;
         btn_ok_Label.height = 74;
         btn_ok_Label.x = 15;
         btn_ok_Label.y = 5;
         btn_ok_Label.name = "btn_ok_Label";
         btn_ok_Label.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",28,16777215,"center",0);
         btn_ok_Label.defaultLabelProperties.wordWrap = false;
         btn_ok_Label.label = app.langModel.getLang("popup.ad.btntext");
         options_bg.addChild(btn_ok_bg);
         options_bg.addChild(btn_ok_Label);
         options_info.addChild(options_bg);
         this.addChild(content);
         content.addChild(options_info);
         options_info.alignPivot("center","bottom");
         options_info.y = bg.y + bg.height + options_info.height * 0.5;
         options_info.x = bg.width / 2;
         this.x = 0;
         this.y = 0;
         this.visible = false;
      }
      
      public function show(param1:Function = null, param2:String = "popup") : void
      {
         _cb_close = param1;
         btn_ok_Label.addEventListener("triggered",hide);
         options_info.y = bg.y + bg.height + options_info.height * 0.5;
         content.alignPivot("center","center");
         content.x = app.config.stageWidth * 0.5;
         content.y = app.config.stageHeight * 0.5;
         bg.height = bg.height;
         options_info.visible = true;
         app.playSound(param2);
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
      
      public function hideAndGoToChats(param1:Event = null) : void
      {
         app.playSound("click");
         var _loc2_:Button = Button(param1.currentTarget);
         this.hideStart();
         app.dispatchEventWith("changePageToChat",false);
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
         btn_ok_Label.removeEventListener("triggered",hideAndGoToChats);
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
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

