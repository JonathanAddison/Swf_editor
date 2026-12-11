package de.sponsorads.thesign.view.components.menu
{
   import de.sponsorads.thesign.view.MainView;
   import de.sponsorads.thesign.view.components.Loading;
   import feathers.controls.Label;
   import feathers.controls.text.BitmapFontTextRenderer;
   import feathers.core.ITextRenderer;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class MenuSavegameButton extends MainView
   {
      
      public var menuType:String = "savegame";
      
      public var activeCode:String = null;
      
      private var contentSprite:Sprite;
      
      private var line:Image;
      
      private var codeLabel:Label;
      
      private var textLabel:Label;
      
      private var loading:Loading;
      
      public function MenuSavegameButton()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         var bg:Image;
         var event:Event = param1;
         this.removeEventListener("addedToStage",onAddedToStage);
         contentSprite = new Sprite();
         addChild(contentSprite);
         bg = app.assets.getTextureAsImage("bg_clear");
         bg.x = 0;
         bg.y = 0;
         bg.width = 1;
         bg.height = 75 * app.config.stageScaleY;
         bg.alpha = 0;
         contentSprite.addChild(bg);
         textLabel = new Label();
         textLabel.y = 0;
         textLabel.width = app.config.stageWidth;
         textLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         textLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",28 * app.config.stageScaleY,16777215,"center",7);
         textLabel.textRendererProperties.wordWrap = false;
         textLabel.text = "  ";
         contentSprite.addChild(textLabel);
         textLabel.validate();
         codeLabel = new Label();
         codeLabel.y = 0;
         codeLabel.width = app.config.stageWidth;
         codeLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         codeLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",30 * app.config.stageScaleY,16777215,"center",7);
         codeLabel.textRendererProperties.wordWrap = false;
         codeLabel.text = "";
         contentSprite.addChild(codeLabel);
         codeLabel.validate();
         loading = new Loading(0,0,0.3);
         contentSprite.addChild(loading);
         loading.alignPivot("center","center");
         loading.x = app.config.stageWidth * 0.5;
         loading.y = 20 * app.config.stageScaleY;
         line = app.assets.getTextureAsImage("seperator");
         line.width = app.config.stageWidth;
         line.height = 2 * app.config.stageScaleY;
         line.x = 0;
         line.y = bg.y + bg.height;
         line.color = 4079166;
         contentSprite.addChild(line);
         checkActivecode();
      }
      
      private function setButtonState() : void
      {
         if(activeCode != null && activeCode != "")
         {
            contentSprite.y = -15 * app.config.stageScaleY;
            textLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",26 * app.config.stageScaleY,16777215,"center",7);
            textLabel.text = app.langModel.getLang("Gib diesen Code auf deinem neuen Gerät ein");
            textLabel.validate();
            codeLabel.y = textLabel.y + textLabel.height + 5 * app.config.stageScaleY;
            codeLabel.text = activeCode;
            codeLabel.visible = true;
            codeLabel.validate();
         }
         else
         {
            contentSprite.y = 0;
            textLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",30 * app.config.stageScaleY,16777215,"center",7);
            textLabel.text = app.langModel.getLang("Spielstand übertragen");
            codeLabel.y = textLabel.y;
            codeLabel.text = "";
            codeLabel.visible = false;
         }
      }
      
      private function checkActivecode() : void
      {
         loading.startLoading("white");
         app.savegamesModel.getActiveCode(checkActivecodeFinish);
      }
      
      private function checkActivecodeFinish(param1:Object) : void
      {
         app.log("checkActivecodeFinish " + JSON.stringify(param1));
         loading.stopLoading();
         if(param1 != null && param1["savegame_token"] != null)
         {
            activeCode = param1["savegame_token"];
         }
         setButtonState();
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

