package de.sponsorads.thesign.view.components.popups
{
   import com.greensock.TweenMax;
   import com.greensock.easing.Back;
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Button;
   import feathers.controls.Label;
   import feathers.controls.ScrollContainer;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class PopupSavegame extends MainView
   {
      
      private var stageScale:Number = 0.5;
      
      private var trans:Image;
      
      private var content:Sprite;
      
      private var contentSprite:Sprite;
      
      private var btn_generate:Button;
      
      private var btn_enter:Button;
      
      private var titleLabel:Label;
      
      private var descLabel:Label;
      
      private var contentContainer:ScrollContainer;
      
      private var _cb_close:Function;
      
      private var hideTween:TweenMax;
      
      public function PopupSavegame()
      {
         super();
         app = App.getInstance();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         this.stageScale = app.config.stageScaleY;
         var _loc2_:Array = app.backgroundloadsModel.getUnfinishedReflinkFiles();
         if(_loc2_.length > 0)
         {
            app.backgroundLoader.startLoadingReflinks(true);
            return;
         }
         var _loc5_:Number = 440;
         var _loc3_:Number = 500;
         var _loc6_:Image = app.assets.getTextureAsImage("trans_white");
         _loc6_.width = _loc5_;
         _loc6_.height = _loc3_;
         _loc6_.alpha = 0;
         addChild(_loc6_);
         content = new Sprite();
         contentSprite = new Sprite();
         descLabel = new Label();
         descLabel.width = _loc5_ - 20;
         descLabel.x = 10;
         descLabel.y = 20;
         descLabel.text = app.langModel.getLang("savegame_desc");
         descLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",23,16777215,"center");
         descLabel.textRendererProperties.wordWrap = true;
         contentSprite.addChild(descLabel);
         descLabel.validate();
         contentContainer = new ScrollContainer();
         contentContainer.width = _loc5_;
         contentContainer.height = _loc3_;
         contentContainer.x = 0;
         contentContainer.verticalScrollPolicy = "on";
         contentContainer.horizontalScrollPolicy = "off";
         contentContainer.snapToPages = false;
         content.addChild(contentContainer);
         this.addChild(content);
         contentContainer.addChild(contentSprite);
         var _loc4_:Image = app.assets.getTextureAsImage("trans_white");
         _loc4_.color = 4737096;
         btn_enter = new Button();
         btn_enter.width = _loc5_ - 40;
         btn_enter.height = 55;
         btn_enter.x = 20;
         btn_enter.y = descLabel.y + descLabel.height + 30;
         btn_enter.name = "enter";
         btn_enter.defaultSkin = _loc4_;
         btn_enter.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",22,16777215,"center");
         btn_enter.defaultLabelProperties.wordWrap = false;
         btn_enter.label = app.langModel.getLang("Code eingeben");
         btn_enter.addEventListener("triggered",onEnterCode);
         contentContainer.addChild(btn_enter);
         _loc4_ = app.assets.getTextureAsImage("trans_white");
         _loc4_.color = 4737096;
         btn_generate = new Button();
         btn_generate.width = _loc5_ - 40;
         btn_generate.height = 55;
         btn_generate.x = 20;
         btn_generate.y = btn_enter.y + btn_enter.height + 35;
         btn_generate.name = "generate";
         btn_generate.defaultSkin = _loc4_;
         btn_generate.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",22,16777215,"center");
         btn_generate.defaultLabelProperties.wordWrap = false;
         btn_generate.label = app.langModel.getLang("Spielstand übertragen");
         btn_generate.addEventListener("triggered",onStartGenerate);
         contentContainer.addChild(btn_generate);
         this.x = 0;
         this.y = 0;
         this.visible = true;
      }
      
      private function onStartGenerate(param1:Event) : void
      {
         app.startGenerateSavegame();
      }
      
      private function onEnterCode(param1:Event) : void
      {
         app.enterSavegameCode();
      }
      
      public function show(param1:Function = null, param2:String = "popup") : void
      {
         _cb_close = param1;
         content.alignPivot("center","center");
         content.x = app.config.stageWidth * 0.5;
         content.y = app.config.stageHeight * 0.5;
         app.playSound(param2);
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
      
      public function hide(param1:Event = null) : void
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
      
      private function onRemovedFromStage(param1:Event) : void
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

