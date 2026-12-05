package de.sponsorads.thesign.view.components.popups
{
   import com.greensock.TweenMax;
   import com.greensock.easing.Back;
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Button;
   import feathers.controls.Label;
   import feathers.controls.ScrollContainer;
   import feathers.controls.TextInput;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class PopupPromocodes extends MainView
   {
      
      private var stageScale:Number = 0.5;
      
      private var content:Sprite;
      
      private var contentSprite:Sprite;
      
      private var btn_enter:Button;
      
      private var descLabel:Label;
      
      private var codeInput:TextInput;
      
      private var inputBg:Image;
      
      private var contentContainer:ScrollContainer;
      
      private var _cb_close:Function;
      
      private var hideTween:TweenMax;
      
      public function PopupPromocodes()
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
         var spriteWidth:Number = 440;
         var spriteHeight:Number = 340;
         var trans:Image = app.assets.getTextureAsImage("trans_white");
         trans.width = spriteWidth;
         trans.height = spriteHeight;
         trans.alpha = 1;
         trans.color = 1842204;
         addChild(trans);
         content = new Sprite();
         contentSprite = new Sprite();
         descLabel = new Label();
         descLabel.width = spriteWidth - 20;
         descLabel.x = 10;
         descLabel.y = 20;
         descLabel.text = app.langModel.getLang("promocodes_enter_desc");
         descLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",23,16777215,"center");
         descLabel.textRendererProperties.wordWrap = true;
         contentSprite.addChild(descLabel);
         descLabel.validate();
         inputBg = app.assets.getTextureAsImage("trans_white");
         inputBg.width = trans.width - 60;
         inputBg.height = 50;
         inputBg.x = 30;
         inputBg.y = descLabel.y + descLabel.height + 40;
         inputBg.color = 16777215;
         contentSprite.addChild(inputBg);
         codeInput = new TextInput();
         codeInput.width = inputBg.width - 20;
         codeInput.x = inputBg.x + 10;
         codeInput.y = inputBg.y;
         codeInput.height = inputBg.height;
         codeInput.maxChars = 10;
         codeInput.textEditorProperties.fontSize = 34;
         codeInput.textEditorProperties.color = 0;
         codeInput.restrict = "A-Za-z0-9";
         contentSprite.addChild(codeInput);
         codeInput.addEventListener("enter",onEnterCode);
         var btnBg:Image = app.assets.getTextureAsImage("trans_white");
         btnBg.color = 4737096;
         btn_enter = new Button();
         btn_enter.width = spriteWidth - 40;
         btn_enter.height = 55;
         btn_enter.x = 20;
         btn_enter.y = inputBg.y + inputBg.height + 40;
         btn_enter.name = "enter";
         btn_enter.defaultSkin = btnBg;
         btn_enter.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",22,16777215,"center");
         btn_enter.defaultLabelProperties.wordWrap = false;
         btn_enter.label = app.langModel.getLang("Code einlösen");
         btn_enter.addEventListener("triggered",onEnterCode);
         contentSprite.addChild(btn_enter);
         contentContainer = new ScrollContainer();
         contentContainer.width = spriteWidth;
         contentContainer.height = spriteHeight;
         contentContainer.x = 0;
         contentContainer.verticalScrollPolicy = "on";
         contentContainer.horizontalScrollPolicy = "off";
         contentContainer.snapToPages = false;
         content.addChild(contentContainer);
         this.addChild(content);
         contentContainer.addChild(contentSprite);
         this.x = 0;
         this.y = 0;
         this.visible = true;
      }
      
      private function onEnterCode(evt:Event) : void
      {
         if(codeInput.text.length < 3)
         {
            return;
         }
         codeInput.clearFocus();
         app.settingsModel.checkPromotioncode(codeInput.text,checkPromotioncodeFinish);
      }
      
      private function checkPromotioncodeFinish(data:Object) : void
      {
         if(data == null || data["success"] == false)
         {
            this.hide();
         }
         else
         {
            codeInput.text = "";
         }
      }
      
      public function show(cb_close:Function = null, sound:String = "popup") : void
      {
         _cb_close = cb_close;
         content.alignPivot("center","center");
         content.x = app.config.stageWidth * 0.5;
         content.y = app.config.stageHeight * 0.5;
         app.playSound(sound);
         this.showFinish();
      }
      
      private function showFinish() : void
      {
         TweenMax.killTweensOf(content);
         visible = true;
         TweenMax.fromTo(content,0.7,{
            "scaleX":0,
            "scaleY":0,
            "alpha":0
         },{
            "scaleX":stageScale,
            "scaleY":stageScale,
            "alpha":1,
            "ease":Back.easeInOut
         });
      }
      
      public function hide(evt:Event = null) : void
      {
         this.hideStart();
      }
      
      private function hideStart() : void
      {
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
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

