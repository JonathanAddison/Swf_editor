package de.sponsorads.thesign.view.components
{
   import com.greensock.TweenMax;
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Button;
   import feathers.controls.Label;
   import feathers.controls.text.BitmapFontTextRenderer;
   import feathers.core.ITextRenderer;
   import feathers.text.BitmapFontTextFormat;
   import flash.desktop.NativeApplication;
   import flash.events.Event;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class Bgload extends MainView
   {
      
      private static const BGLOADBAR_WIDTH:int = 273;
      
      protected static const BadHandwriter:Class = BadHandwriter_ttf;
      
      protected static const CrimesTimesSix:Class = CrimesTimesSix_ttf$e0396b757270f5426e03a9448512fa78343363180;
      
      private var type:String;
      
      private var day:int;
      
      private var kind:String;
      
      private var callback:Function;
      
      private var bgloadSprite:Sprite;
      
      private var bgloadBg:Image;
      
      private var bgloadBar:ScrollImage;
      
      private var bgloadTitle:Image;
      
      private var bgloadProgress:Label;
      
      private var bgloadSpeed:Label;
      
      private var bgloadProgressfiles:Label;
      
      private var bgloadMessage:Label;
      
      private var bgloadCancel:Button;
      
      public function Bgload(day:int = -1, type:String = "default", cb:Function = null)
      {
         super();
         this.day = day;
         this.type = type;
         this.callback = cb;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:starling.events.Event) : void
      {
         var language:String;
         var bgloadTitleImage:String;
         var lang:String;
         var load_fiinished:Boolean = app.backgroundloadsModel.hasDayFinishedLoading(day);
         if(type == "gallery")
         {
            load_fiinished = app.backgroundloadsModel.hasGalleryFinishedLoading(day);
         }
         else
         {
            load_fiinished = app.backgroundloadsModel.hasDayFinishedLoading(day);
         }
         app.log("checkBackgroundload [" + type + "] " + day + " ; " + load_fiinished);
         if(load_fiinished)
         {
            this.bgloadDone();
            return;
         }
         language = String(app.settingsModel.getSetting("language"));
         bgloadTitleImage = language == "de" ? "bgload_de" : "bgload_en";
         bgloadSprite = new Sprite();
         bgloadTitle = app.assets.getTextureAsImage(bgloadTitleImage);
         bgloadTitle.x = 15 * app.config.stageScaleY;
         bgloadTitle.y = 0;
         bgloadTitle.width = 163 * app.config.stageScaleY;
         bgloadTitle.height = 35 * app.config.stageScaleY;
         bgloadSprite.addChild(bgloadTitle);
         bgloadBg = app.assets.getTextureAsImage("fadetext_load_bg");
         bgloadBg.width = 317 * app.config.stageScaleY;
         bgloadBg.height = 62 * app.config.stageScaleY;
         bgloadBg.x = 0;
         bgloadBg.y = bgloadTitle.y + bgloadTitle.height - 5 * app.config.stageScaleY;
         bgloadSprite.addChild(bgloadBg);
         bgloadBar = new ScrollImage(app.assets.getTexture("fadetext_load_bar"));
         bgloadBar.x = 25 * app.config.stageScaleY;
         bgloadBar.y = bgloadBg.y + 15 * app.config.stageScaleY;
         bgloadBar.width = 273 * app.config.stageScaleY;
         bgloadBar.height = 35 * app.config.stageScaleY;
         bgloadBar.clipMaskRight = 273;
         bgloadSprite.addChild(bgloadBar);
         bgloadProgressfiles = new Label();
         bgloadProgressfiles.text = "100MB/100MB";
         bgloadProgressfiles.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         bgloadProgressfiles.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",22 * app.config.stageScaleY,11786195,"left",-2);
         bgloadProgressfiles.textRendererProperties.wordWrap = false;
         bgloadSprite.addChild(bgloadProgressfiles);
         bgloadProgressfiles.validate();
         bgloadProgressfiles.alignPivot("left","top");
         bgloadProgressfiles.x = 15 * app.config.stageScaleY;
         bgloadProgressfiles.y = bgloadBg.y + bgloadBg.height - 4 * app.config.stageScaleY;
         bgloadSpeed = new Label();
         bgloadSpeed.text = "100.00 MB/s";
         bgloadSpeed.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         bgloadSpeed.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",22 * app.config.stageScaleY,11786195,"left",-2);
         bgloadSpeed.textRendererProperties.wordWrap = false;
         bgloadSprite.addChild(bgloadSpeed);
         bgloadSpeed.validate();
         bgloadSpeed.alignPivot("left","top");
         bgloadSpeed.x = 15 * app.config.stageScaleY;
         bgloadSpeed.y = bgloadProgressfiles.y + bgloadProgressfiles.height - 0 * app.config.stageScaleY;
         bgloadProgress = new Label();
         bgloadProgress.width = 100 * app.config.stageScaleY;
         bgloadProgress.text = "100%";
         bgloadProgress.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         bgloadProgress.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",22 * app.config.stageScaleY,11786195,"right",-2);
         bgloadProgress.textRendererProperties.wordWrap = false;
         bgloadSprite.addChild(bgloadProgress);
         bgloadProgress.validate();
         bgloadProgress.alignPivot("right","top");
         bgloadProgress.x = bgloadBg.x + bgloadBg.width - 15 * app.config.stageScaleY;
         bgloadProgress.y = bgloadBg.y + bgloadBg.height - 4 * app.config.stageScaleY;
         addChild(bgloadSprite);
         bgloadSprite.alignPivot("center","top");
         bgloadSprite.x = app.config.stageWidth * 0.5;
         bgloadMessage = new Label();
         bgloadMessage.width = app.config.stageWidth - 60 * app.config.stageScaleY;
         bgloadMessage.x = 30 * app.config.stageScaleY;
         bgloadMessage.y = bgloadSprite.y + bgloadSprite.height + 100 * app.config.stageScaleY;
         bgloadMessage.text = app.langModel.getLang("bgload_message_connection");
         bgloadMessage.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         bgloadMessage.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",42 * app.config.stageScaleY,11786195,"center",-2);
         bgloadMessage.textRendererProperties.wordWrap = true;
         addChild(bgloadMessage);
         bgloadMessage.validate();
         bgloadMessage.touchable = false;
         bgloadMessage.alpha = 0;
         lang = String(app.settingsModel.getSetting("language"));
         bgloadCancel = new Button();
         bgloadCancel.width = 218 * app.config.stageScaleY;
         bgloadCancel.height = 77 * app.config.stageScaleY;
         bgloadCancel.defaultSkin = app.assets.getTextureAsImage("bgload_cancel_" + lang);
         bgloadCancel.addEventListener("triggered",onCancelBgload);
         addChild(bgloadCancel);
         bgloadCancel.alignPivot("center","center");
         bgloadCancel.x = app.config.stageWidth * 0.5;
         bgloadCancel.y = bgloadMessage.y + bgloadMessage.height + 30 * app.config.stageScaleY;
         bgloadCancel.touchable = false;
         bgloadCancel.alpha = 0;
         bgloadProgress.text = "";
         bgloadProgressfiles.text = "";
         bgloadSpeed.text = "";
         bgloadBar.clipMaskRight = 0;
         NativeApplication.nativeApplication.addEventListener("activate",onAppActivate);
         NativeApplication.nativeApplication.addEventListener("deactivate",onAppDeactivate);
      }
      
      public function showCancel(delay:Number = 0) : void
      {
         bgloadCancel.y = bgloadMessage.y + bgloadMessage.height + 30 * app.config.stageScaleY;
         TweenMax.killTweensOf(bgloadCancel);
         TweenMax.to(bgloadCancel,0.2,{
            "delay":delay,
            "alpha":1,
            "onComplete":function():void
            {
               bgloadCancel.touchable = true;
            }
         });
      }
      
      public function hideCancel(delay:Number = 0) : void
      {
         if(bgloadCancel.alpha > 0)
         {
            TweenMax.killTweensOf(bgloadCancel);
            TweenMax.to(bgloadCancel,0.2,{
               "delay":delay,
               "alpha":0,
               "onComplete":function():void
               {
                  bgloadCancel.touchable = false;
               }
            });
         }
      }
      
      private function onCancelBgload(evt:starling.events.Event) : void
      {
         this.stopBgload();
         this.bgloadDone(false);
      }
      
      private function onAppActivate(evt:flash.events.Event) : void
      {
         this.startBgload(this.kind,this.day);
      }
      
      private function onAppDeactivate(evt:flash.events.Event) : void
      {
         this.stopBgload();
      }
      
      public function startBgload(kind:String = "default", day:int = -1, showCancelBtn:Boolean = false) : void
      {
         app.backgroundLoader.stopLoading();
         this.kind = kind;
         if(day >= 0)
         {
            this.day = day;
         }
         app.backgroundLoader.addEventListener("bgload_progress",onBgloadProgress);
         if(kind == "gallery")
         {
            app.backgroundLoader.startLoadingGallery(this.day);
         }
         else
         {
            app.backgroundLoader.startLoading(this.day);
         }
         if(showCancelBtn)
         {
            showCancel(1.5);
         }
      }
      
      public function stopBgload() : void
      {
         app.backgroundLoader.stopLoading();
         hideCancel();
      }
      
      private function bgloadDone(success:Boolean = true) : void
      {
         if(this.callback != null)
         {
            this.callback(success);
            this.callback = null;
         }
         hideCancel();
      }
      
      private function onBgloadProgress(evt:starling.events.Event) : void
      {
         switch(evt.data.kind)
         {
            case "start":
            case "next_file":
            case "file_progress":
            case "network_changed":
               try
               {
                  if(!evt.data.networkReachable)
                  {
                     bgloadProgressfiles.text = app.langModel.getLang("Verbindungsfehler");
                     bgloadProgress.text = "";
                     bgloadSpeed.text = "";
                     TweenMax.killTweensOf(bgloadMessage);
                     TweenMax.to(bgloadMessage,0.3,{"alpha":1});
                  }
                  else
                  {
                     bgloadProgressfiles.text = String(evt.data.files_count) + "/" + String(evt.data.files_max);
                     bgloadProgress.text = String(Math.min(100,evt.data.files_progress)) + "%";
                     bgloadBar.clipMaskRight = Math.min(273,273 * (evt.data.files_progress / 100));
                     if(bgloadMessage.alpha > 0)
                     {
                        TweenMax.killTweensOf(bgloadMessage);
                        TweenMax.to(bgloadMessage,0.3,{"alpha":0});
                     }
                  }
               }
               catch(e:*)
               {
               }
               break;
            case "finished":
               app.log("onBgloadProgress finished");
               bgloadDone(true);
         }
      }
      
      private function onRemovedFromStage(event:starling.events.Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         app.backgroundLoader.removeEventListener("bgload_progress",onBgloadProgress);
         NativeApplication.nativeApplication.removeEventListener("activate",onAppActivate);
         NativeApplication.nativeApplication.removeEventListener("deactivate",onAppDeactivate);
         TweenMax.killTweensOf(bgloadMessage);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

