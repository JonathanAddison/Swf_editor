package de.sponsorads.thesign.view.components
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Button;
   import feathers.controls.Label;
   import feathers.controls.text.BitmapFontTextRenderer;
   import feathers.core.ITextRenderer;
   import feathers.text.BitmapFontTextFormat;
   import flash.globalization.DateTimeFormatter;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   import utils.connection.external.Network;
   
   public class LogOverlay extends MainView
   {
      
      public static const SEND_LOGS:String = "logs/receiveLogs";
      
      public static const LOG_ENTRY_MAX:int = 10000;
      
      private var bg:Image;
      
      private var overlay:Sprite;
      
      private var logContent:Label;
      
      private var btnOpen:Button;
      
      private var btnClose:Button;
      
      private var btnSend:Button;
      
      private var btnReset:Button;
      
      private var currentTextCount:int = 0;
      
      private var messages:Array = [];
      
      public function LogOverlay()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         var event:Event = param1;
         overlay = new Sprite();
         overlay.x = 0;
         overlay.y = 0;
         addChild(overlay);
         bg = app.assets.getTextureAsImage("trans2");
         bg.width = app.config.stageWidth;
         bg.height = app.config.stageHeight;
         bg.x = 0;
         bg.y = 0;
         overlay.addChild(bg);
         btnOpen = new Button();
         btnOpen.width = 100 * app.config.stageScaleY;
         btnOpen.height = 50 * app.config.stageScaleY;
         btnOpen.x = app.config.stageWidth - btnOpen.width - 10 * app.config.stageScaleY;
         btnOpen.y = app.config.stageHeight - btnOpen.height - 100 * app.config.stageScaleY;
         btnOpen.name = "3";
         btnOpen.defaultSkin = app.assets.getTextureAsImage("trans2");
         btnOpen.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",22 * app.config.stageScaleY,16777215,"center");
         btnOpen.defaultLabelProperties.wordWrap = false;
         btnOpen.label = "0";
         btnOpen.addEventListener("triggered",onOpen);
         addChild(btnOpen);
         btnClose = new Button();
         btnClose.width = 100 * app.config.stageScaleY;
         btnClose.height = 50 * app.config.stageScaleY;
         btnClose.x = app.config.stageWidth - btnClose.width - 10 * app.config.stageScaleY;
         btnClose.y = y;
         btnClose.name = "3";
         btnClose.defaultSkin = app.assets.getTextureAsImage("trans2");
         btnClose.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",22 * app.config.stageScaleY,16777215,"center");
         btnClose.defaultLabelProperties.wordWrap = false;
         btnClose.label = "close";
         btnClose.addEventListener("triggered",onClose);
         overlay.addChild(btnClose);
         btnSend = new Button();
         btnSend.width = 150 * app.config.stageScaleY;
         btnSend.height = 50 * app.config.stageScaleY;
         btnSend.x = 0;
         btnSend.y = app.config.stageHeight - btnSend.height - 10 * app.config.stageScaleY;
         btnSend.name = "3";
         btnSend.defaultSkin = app.assets.getTextureAsImage("trans2");
         btnSend.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",22 * app.config.stageScaleY,16777215,"center");
         btnSend.defaultLabelProperties.wordWrap = false;
         btnSend.label = "senden";
         btnSend.addEventListener("triggered",onSend);
         overlay.addChild(btnSend);
         btnReset = new Button();
         btnReset.width = 100 * app.config.stageScaleY;
         btnReset.height = 50 * app.config.stageScaleY;
         btnReset.x = btnSend.x + btnSend.width + 20 * app.config.stageScaleY;
         btnReset.y = btnSend.y;
         btnReset.name = "3";
         btnReset.defaultSkin = app.assets.getTextureAsImage("trans2");
         btnReset.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",22 * app.config.stageScaleY,16777215,"center");
         btnReset.defaultLabelProperties.wordWrap = false;
         btnReset.label = "reset";
         btnReset.addEventListener("triggered",onReset);
         overlay.addChild(btnReset);
         logContent = new Label();
         logContent.width = app.config.stageWidth;
         logContent.x = 0;
         logContent.y = btnClose.y + btnClose.height + 50 * app.config.stageScaleY;
         logContent.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         logContent.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32 * app.config.stageScaleY,16777215,"left",7);
         logContent.textRendererProperties.wordWrap = true;
         logContent.text = "";
         logContent.touchable = false;
         overlay.addChild(logContent);
         this.onClose();
         app.addEventListener("logMessageReceived",onLogReceived);
      }
      
      private function onLogReceived(param1:Event) : void
      {
         if(param1.data == null || param1.data.message == null)
         {
            return;
         }
         var _loc4_:Date = new Date();
         var _loc2_:DateTimeFormatter = new DateTimeFormatter("de_DE","short","short");
         _loc2_.setDateTimePattern("dd.MM.yyyy H:i:s");
         var _loc3_:String = _loc2_.format(_loc4_);
         this.currentTextCount++;
         this.messages.push(_loc3_ + ": " + param1.data.message);
         if(this.messages.length > 10000)
         {
            this.messages = this.messages.splice(this.messages.length - 10000,this.messages.length - (this.messages.length - 10000));
         }
         this.logContent.text = this.messages.length + " Log-Einträge";
         this.btnOpen.label = this.messages.length + "";
      }
      
      private function onOpen(param1:Event = null) : void
      {
         this.overlay.visible = true;
         this.btnOpen.visible = false;
      }
      
      private function onClose(param1:Event = null) : void
      {
         this.overlay.visible = false;
         this.btnOpen.visible = true;
      }
      
      private function onSend(param1:Event) : void
      {
         var _loc2_:Network = Network.getInstance();
         _loc2_.sendRequest("logs/receiveLogs",{"messages":this.messages},onSendFinished,true,false);
      }
      
      private function onSendFinished(param1:Object = null) : void
      {
         app.stopLoading();
      }
      
      private function onReset(param1:Event) : void
      {
         this.messages = [];
         this.currentTextCount = 0;
         this.logContent.text = "";
         btnOpen.label = "0";
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         app.removeEventListener("logMessageReceived",onLogReceived);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

