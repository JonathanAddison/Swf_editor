package de.sponsorads.thesign.view.components
{
   import com.greensock.TweenMax;
   import com.greensock.easing.Back;
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Button;
   import feathers.controls.Label;
   import feathers.controls.ScrollBar;
   import feathers.controls.ScrollContainer;
   import feathers.controls.TextInput;
   import feathers.controls.text.BitmapFontTextRenderer;
   import feathers.controls.text.TextFieldTextEditor;
   import feathers.core.ITextEditor;
   import feathers.core.ITextRenderer;
   import feathers.text.BitmapFontTextFormat;
   import flash.geom.Rectangle;
   import flash.net.URLRequest;
   import flash.net.navigateToURL;
   import starling.display.Image;
   import starling.display.Quad;
   import starling.display.Sprite;
   import starling.events.Event;
   import starling.text.TextFormat;
   
   public class Popup extends MainView
   {
      
      private var stageScale:Number = 0.5;
      
      private var MAX_CONTENT_HEIGHT:Number = 700;
      
      private var trans:Image;
      
      private var content:Sprite;
      
      private var options:Sprite;
      
      private var options_info:Sprite;
      
      private var options_win:Sprite;
      
      private var scrollimage:Image;
      
      private var contentContainer:ScrollContainer;
      
      private var contentSpriteContainer:ScrollContainer;
      
      private var bg:Image;
      
      private var animStreifen:AnimationStreifen;
      
      private var options_bg:Image;
      
      private var options_info_bg:Image;
      
      private var options_win_bg:Image;
      
      private var label_content:Label;
      
      private var btn_ok:Button;
      
      private var btn_confirm:Button;
      
      private var btn_close:Button;
      
      private var spriteToShow:Sprite;
      
      private var _cb_close:Function;
      
      private var _button_entercontact:Button;
      
      private var _button_skipentercontact:Button;
      
      private var _button_sendcontact:Button;
      
      private var _nameTextInput:TextInput;
      
      private var hideTween:TweenMax;
      
      private var _nameInputBGQuad:Quad;
      
      public function Popup()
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
         options_win = new Sprite();
         trans = app.assets.getTextureAsImage("trans");
         trans.width = app.config.stageWidth;
         trans.height = app.config.stageHeight;
         trans.x = 0;
         trans.y = 0;
         addChild(trans);
         animStreifen = new AnimationStreifen();
         animStreifen.x = trans.width * 0.5;
         animStreifen.y = trans.height * 0.5;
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
         options_bg.width = 432;
         options_bg.height = 60;
         options_bg.x = 4;
         options_bg.y = 0;
         options_bg.scale9Grid = new Rectangle(25,25,25,25);
         options_bg.color = 3615052;
         options.addChild(options_bg);
         options_info_bg = app.assets.getTextureAsImage("popup_bottom_info");
         options_info_bg.width = 420;
         options_info_bg.height = 70;
         options_info_bg.x = 20;
         options_info_bg.y = 0;
         options_info_bg.scale9Grid = new Rectangle(25,25,25,25);
         options_info_bg.color = 3615052;
         options_info.addChild(options_info_bg);
         options_win_bg = app.assets.getTextureAsImage("popup_bottom_info");
         options_win_bg.width = 436;
         options_win_bg.height = 70;
         options_win_bg.x = 2;
         options_win_bg.y = 0;
         options_win_bg.scale9Grid = new Rectangle(25,25,25,25);
         options_win_bg.color = 3615052;
         options_win.addChild(options_win_bg);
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
         contentSpriteContainer = new ScrollContainer();
         contentSpriteContainer.width = bg.width;
         contentSpriteContainer.height = 10;
         contentSpriteContainer.x = 0;
         contentSpriteContainer.y = 0;
         contentSpriteContainer.verticalScrollPolicy = "on";
         contentSpriteContainer.horizontalScrollPolicy = "off";
         contentSpriteContainer.horizontalScrollPolicy = "off";
         contentSpriteContainer.verticalScrollPolicy = "on";
         contentSpriteContainer.verticalScrollBarFactory = function():ScrollBar
         {
            var _loc1_:ScrollBar = new ScrollBar();
            _loc1_.direction = "vertical";
            _loc1_.trackLayoutMode = "single";
            _loc1_.thumbProperties.defaultSkin = scrollimage;
            _loc1_.thumbProperties.downSkin = scrollimage;
            _loc1_.thumbProperties.height = scrollimage.height;
            return _loc1_;
         };
         content.addChild(contentSpriteContainer);
         label_content = new Label();
         label_content.width = contentContainer.width - 60;
         label_content.x = 30;
         label_content.y = 20;
         label_content.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         label_content.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",28,16777215,"center",7);
         label_content.textRendererProperties.wordWrap = true;
         label_content.text = "";
         label_content.touchable = false;
         contentContainer.addChild(label_content);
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
         btn_ok.name = "confirm";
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
         content.addChild(options_win);
         options_win.alignPivot("left","bottom");
         options_win.visible = false;
         this.x = 0;
         this.y = 0;
         this.setColorMode("default");
         this.visible = false;
      }
      
      private function setupContactinput() : void
      {
         if(_button_entercontact != null)
         {
            return;
         }
         _button_entercontact = new Button();
         _button_entercontact.width = options_win_bg.width * 0.5;
         _button_entercontact.height = options_win_bg.height;
         _button_entercontact.x = 1;
         _button_entercontact.y = 10;
         _button_entercontact.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32,0,"center");
         _button_entercontact.defaultLabelProperties.wordWrap = false;
         _button_entercontact.label = app.langModel.getLang("murder_popup_accept");
         _button_entercontact.addEventListener("triggered",onEntercontactClicked);
         options_win.addChild(_button_entercontact);
         _button_skipentercontact = new Button();
         _button_skipentercontact.width = options_win_bg.width * 0.5;
         _button_skipentercontact.height = options_win_bg.height;
         _button_skipentercontact.x = options_win_bg.width * 0.5;
         _button_skipentercontact.y = 10;
         _button_skipentercontact.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32,0,"center");
         _button_skipentercontact.defaultLabelProperties.wordWrap = false;
         _button_skipentercontact.label = app.langModel.getLang("murder_popup_decline");
         _button_skipentercontact.addEventListener("triggered",hide);
         options_win.addChild(_button_skipentercontact);
         _button_sendcontact = new Button();
         _button_sendcontact.width = contentContainer.width * 0.8;
         _button_sendcontact.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32,0,"center");
         _button_sendcontact.defaultLabelProperties.wordWrap = false;
         _button_sendcontact.label = app.langModel.getLang("murder_popup_send");
         _nameTextInput = new TextInput();
         _nameTextInput.width = contentContainer.width * 0.8;
         _nameTextInput.x = contentContainer.width * 0.5 - _nameTextInput.width * 0.5;
         _nameTextInput.height = 50;
         _nameTextInput.maxChars = 20;
         _nameTextInput.visible = false;
         _nameTextInput.fontStyles = new TextFormat("RobotoTTF",32,0);
         _nameInputBGQuad = new Quad(contentContainer.width * 0.8,60,12895428);
         _nameTextInput.backgroundSkin = _nameInputBGQuad;
         _nameTextInput.textEditorFactory = function():ITextEditor
         {
            var _loc2_:TextFieldTextEditor = new TextFieldTextEditor();
            _loc2_.styleProvider = null;
            var _loc1_:TextFormat = new TextFormat("RobotoTTF",32,0);
            _loc2_.embedFonts = true;
            return _loc2_;
         };
         _nameTextInput.addEventListener("enter",onInputEnter);
         contentContainer.addChild(_nameTextInput);
      }
      
      public function setColorMode(param1:String) : void
      {
         var _loc2_:String = param1;
         if("minigame" !== _loc2_)
         {
            btn_close.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32,16777215,"center");
            btn_confirm.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32,16777215,"center");
            btn_ok.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32,16777215,"center");
            label_content.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",28,16777215,"center",7);
         }
         else
         {
            btn_close.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32,16777215,"center");
            btn_confirm.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32,16777215,"center");
            btn_ok.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32,16777215,"center");
            label_content.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",28,9237228,"center",7);
         }
      }
      
      private function onInputEnter(param1:Event) : void
      {
         sendContactInfo(null);
      }
      
      private function onEntercontactClicked(param1:Event) : void
      {
         hide(param1);
         app.openResolvedEnterContact();
      }
      
      private function sendContactInfo(param1:Event) : void
      {
         var _loc2_:Object = null;
         if(_nameTextInput.text.length > 0)
         {
            _loc2_ = {};
            _loc2_.username = _nameTextInput.text;
            app.settingsModel.saveUserinfo(_loc2_,sendContactDone);
         }
         else
         {
            _nameInputBGQuad.color = 12272708;
         }
      }
      
      public function sendContactDone(param1:Boolean = false, param2:String = null) : void
      {
         var _loc3_:String = null;
         var _loc4_:String = null;
         if(param1 && param2 != null)
         {
            app.settingsModel.setSetting("moerder_tipp_current","_finished_");
            _loc3_ = app.settingsModel.getLangugeString();
            _loc4_ = "https://the-sign.de/";
            if(_loc3_ != "de")
            {
               _loc4_ = "https://the-sign.de/";
            }
            navigateToURL(new URLRequest(_loc4_ + "credits/?u=" + param2));
         }
         hide();
      }
      
      public function show(param1:String = "", param2:String = "info", param3:Function = null, param4:Object = null) : void
      {
         _cb_close = param3;
         options_win.visible = false;
         options_info.visible = false;
         options.visible = false;
         btn_ok.visible = true;
         if(spriteToShow != null)
         {
            contentSpriteContainer.removeChild(spriteToShow);
            spriteToShow = null;
         }
         label_content.text = param1;
         label_content.validate();
         contentContainer.visible = true;
         contentSpriteContainer.visible = false;
         if(param2 == "info_win")
         {
            this.setupContactinput();
            bg.height = Math.min(MAX_CONTENT_HEIGHT,label_content.height + (options_info.height + 30) + _button_entercontact.height + _button_skipentercontact.height + 10);
            contentContainer.height = bg.height;
         }
         else if(param2 == "info_entercontact")
         {
            this.setupContactinput();
            bg.height = Math.min(MAX_CONTENT_HEIGHT,label_content.height + (options_info.height + 30) + _button_sendcontact.height + _nameTextInput.height + 30);
            contentContainer.height = bg.height - options_info.height;
         }
         else
         {
            bg.height = Math.min(MAX_CONTENT_HEIGHT,label_content.height + (options_info.height + 30));
            contentContainer.height = bg.height - options_info.height;
         }
         options_info.y = bg.y + bg.height;
         options.y = bg.y + bg.height;
         options_win.y = bg.y + bg.height;
         if(param2 == "info" || param2 == "info_win" || param2 == "info_entercontact")
         {
            if(param4 != null && param4.btn_ok != null)
            {
               btn_ok.label = param4.btn_ok;
            }
            else
            {
               btn_ok.label = app.langModel.getLang("Ok");
            }
            btn_ok.addEventListener("triggered",hide);
            removeButtons();
            if(param2 == "info_win")
            {
               options_win.visible = true;
            }
            else if(param2 == "info_entercontact")
            {
               options_info.visible = true;
               _nameTextInput.visible = true;
               _nameTextInput.y = label_content.height + 40;
               _nameTextInput.setFocus();
               options_info.addChild(_button_sendcontact);
               _button_sendcontact.x = contentContainer.width * 0.5 - _button_sendcontact.width * 0.5;
               _button_sendcontact.y = 25;
               _button_sendcontact.addEventListener("triggered",sendContactInfo);
               btn_ok.visible = false;
            }
            else
            {
               options_info.visible = true;
            }
         }
         else
         {
            options.visible = true;
            if(param4 != null && param4.btn_close != null)
            {
               btn_close.label = param4.btn_ok;
            }
            else
            {
               btn_close.label = app.langModel.getLang("Nein");
            }
            btn_close.label = app.langModel.getLang("Nein");
            btn_close.addEventListener("triggered",hide);
            btn_confirm.addEventListener("triggered",hide);
         }
         content.alignPivot("center","center");
         content.x = app.config.stageWidth * 0.5;
         content.y = app.config.stageHeight * 0.5;
         if(param4 != null && param4.sound != null)
         {
            app.playSound(param4.sound);
         }
         else if(param2 != "info_entercontact")
         {
            app.playSound("popup");
         }
         if(param4 != null && param4.streifenAnimation != null)
         {
            animStreifen.visible = true;
         }
         else
         {
            animStreifen.visible = false;
         }
         this.showFinish();
      }
      
      private function removeButtons() : void
      {
         if(options_info.contains(_button_sendcontact))
         {
            options_info.removeChild(_button_sendcontact);
         }
      }
      
      public function showSprite(param1:Sprite, param2:String = "info", param3:Function = null, param4:Object = null) : void
      {
         if(spriteToShow != null)
         {
            contentSpriteContainer.removeChild(spriteToShow);
            spriteToShow = null;
         }
         _cb_close = param3;
         spriteToShow = param1;
         contentContainer.visible = false;
         contentSpriteContainer.visible = true;
         contentSpriteContainer.addChild(param1);
         if(param2 == "info")
         {
            options.visible = false;
            options_info.visible = true;
            btn_ok.visible = true;
            if(param4 != null && param4.btn_ok != null)
            {
               btn_ok.label = param4.btn_ok;
            }
            else
            {
               btn_ok.label = app.langModel.getLang("Ok");
            }
            btn_ok.addEventListener("triggered",hide);
         }
         else
         {
            options.visible = true;
            options_info.visible = false;
            if(param4 != null && param4.btn_close != null)
            {
               btn_close.label = param4.btn_ok;
            }
            else
            {
               btn_close.label = app.langModel.getLang("Nein");
            }
            btn_close.addEventListener("triggered",hide);
            btn_confirm.addEventListener("triggered",hide);
         }
         bg.height = Math.min(MAX_CONTENT_HEIGHT,param1.height + (options_info.height + 30));
         contentSpriteContainer.height = bg.height - options_info.height;
         options_info.y = bg.y + bg.height;
         options.y = bg.y + bg.height;
         content.alignPivot("center","center");
         content.x = app.config.stageWidth * 0.5;
         content.y = app.config.stageHeight * 0.5;
         if(param4 != null && param4.streifenAnimation != null)
         {
            animStreifen.visible = true;
         }
         else
         {
            animStreifen.visible = false;
         }
         if(param4 != null && param4.sound != null)
         {
            app.playSound(param4.sound);
         }
         else
         {
            app.playSound("popup");
         }
         this.showFinish();
      }
      
      private function showFinish() : void
      {
         TweenMax.killTweensOf(trans);
         TweenMax.killTweensOf(content);
         this.visible = true;
         TweenMax.fromTo(trans,0.4,{"alpha":0},{"alpha":0.6});
         TweenMax.fromTo(animStreifen,0.4,{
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
         var _loc2_:Button = null;
         app.playSound("click");
         if(param1 != null)
         {
            _loc2_ = Button(param1.currentTarget);
         }
         TweenMax.to(trans,1,{"alpha":0});
         TweenMax.to(animStreifen,1,{
            "alpha":0,
            "scaleX":0,
            "scaleY":0
         });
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
         if(_button_entercontact != null && _button_entercontact.hasEventListener("triggered"))
         {
            _button_entercontact.removeEventListener("triggered",onEntercontactClicked);
         }
         if(_button_skipentercontact != null && _button_skipentercontact.hasEventListener("triggered"))
         {
            _button_skipentercontact.removeEventListener("triggered",hide);
         }
         if(_button_sendcontact != null && _button_sendcontact.hasEventListener("triggered"))
         {
            _button_sendcontact.removeEventListener("triggered",sendContactInfo);
         }
         if(_button_sendcontact != null && _button_sendcontact.hasEventListener("enter"))
         {
            _button_sendcontact.removeEventListener("enter",onInputEnter);
         }
         if(_cb_close != null)
         {
            if(_loc2_.name == "confirm")
            {
               _cb_close(true);
            }
            else
            {
               _cb_close(false);
            }
         }
      }
      
      public function hideFinished() : void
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
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

