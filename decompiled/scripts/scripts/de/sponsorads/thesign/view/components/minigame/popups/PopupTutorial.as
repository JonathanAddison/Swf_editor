package de.sponsorads.thesign.view.components.minigame.popups
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.controls.text.BitmapFontTextRenderer;
   import feathers.core.ITextRenderer;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.events.Event;
   
   public class PopupTutorial extends MainView
   {
      
      private var level:Object;
      
      private var trans:Image;
      
      private var img:Image;
      
      private var contentLabel:Label;
      
      public function PopupTutorial(param1:Object)
      {
         super();
         this.level = param1;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         var filename:String;
         var language:String;
         var event:Event = param1;
         this.removeEventListener("addedToStage",onAddedToStage);
         trans = app.assets.getTextureAsImage("trans");
         trans.width = 440;
         trans.x = 0;
         trans.y = 0;
         trans.visible = false;
         addChild(trans);
         filename = this.level.popup_image;
         if(filename != null && filename != "" && filename != "null")
         {
            language = app.settingsModel.getLangugeString();
            if(filename.indexOf("_de") >= 0 && language != "de")
            {
               filename = name.replace("_de","_" + language);
            }
            if(app.assets.getTexture(filename) != null)
            {
               img = app.assets.getTextureAsImage(filename);
               addChild(img);
               img.alignPivot("center","top");
               img.x = trans.width * 0.5;
               img.y = 10 * app.config.stageScaleY;
            }
         }
         contentLabel = new Label();
         contentLabel.width = trans.width - 40;
         contentLabel.x = 20;
         if(img == null)
         {
            contentLabel.y = 20;
         }
         else
         {
            contentLabel.y = img.y + img.height + 10;
         }
         contentLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         contentLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",26,9237228,"center",7);
         contentLabel.textRendererProperties.wordWrap = true;
         contentLabel.text = app.langModel.getLang(this.level.popup_content);
         contentLabel.touchable = false;
         addChild(contentLabel);
         contentLabel.validate();
         this.trans.height = this.height + 20 * app.config.stageScaleY;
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

