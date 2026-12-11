package de.sponsorads.thesign.view
{
   import de.sponsorads.thesign.view.components.PreLoading;
   import feathers.controls.Button;
   import feathers.controls.Label;
   import feathers.controls.text.BitmapFontTextRenderer;
   import feathers.core.ITextRenderer;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class LoadingView extends MainView
   {
      
      private var trans:Image;
      
      private var loading:PreLoading;
      
      private var progress:Sprite;
      
      private var progress_label:Label;
      
      private var errorSprite:Sprite;
      
      private var errorLabel:Label;
      
      private var errorLabelAppid:Label;
      
      private var errorButton:Button;
      
      private var errorSkipButton:Button;
      
      public function LoadingView()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         var event:Event = param1;
         this.removeEventListener("addedToStage",onAddedToStage);
         trans = app.assets.getTextureAsImage("trans_white");
         trans.width = app.config.stageWidth;
         trans.height = app.config.stageHeight;
         trans.x = 0;
         trans.y = 0;
         trans.alpha = 0.8;
         trans.color = 0;
         addChild(trans);
         loading = new PreLoading(210 * app.config.stageScaleX,500 * app.config.stageScaleY,0.6 * app.config.stageScaleY);
         loading.touchable = false;
         addChild(loading);
         progress = new Sprite();
         progress.x = 0;
         progress.y = 550 * app.config.stageScaleY;
         addChild(progress);
         progress_label = new Label();
         progress_label.width = app.config.stageWidth;
         progress_label.x = 0;
         progress_label.y = loading.y + loading.height * 0.5 + 10 * app.config.stageScaleY;
         progress_label.text = "";
         progress_label.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         progress_label.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32 * app.config.stageScaleY,4753260,"center");
         progress_label.textRendererProperties.wordWrap = false;
         progress.addChild(progress_label);
         this.visible = false;
      }
      
      public function setLoading(param1:Boolean, param2:Object = null) : void
      {
         this.visible = param1;
         if(param1)
         {
            if(param2 != null)
            {
               if(param2.mode != null)
               {
                  if(param2.mode == "white" && trans.color != 16777215)
                  {
                     trans.color = 16777215;
                     trans.alpha = 0.8;
                     progress_label.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32 * app.config.stageScaleY,4753260,"center");
                  }
                  else if(param2.mode == "black" && trans.color != 0)
                  {
                     trans.color = 0;
                     trans.alpha = 1;
                     progress_label.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32 * app.config.stageScaleY,4753260,"center");
                  }
               }
            }
            progress_label.text = "";
            progress.visible = false;
            loading.startLoading();
         }
         else
         {
            progress.visible = false;
            loading.stopLoading();
         }
      }
      
      public function setProgress(param1:String, param2:Number) : void
      {
         if(param1 && param1 != "")
         {
            progress_label.text = param1 + "\n";
         }
         else
         {
            progress_label.text = "UPDATE\n";
         }
         if(param2 > -1)
         {
            progress_label.text += Math.round(param2 * 100) + "%";
         }
         if(!progress.visible)
         {
            progress.visible = true;
         }
      }
      
      public function showLoadingError() : void
      {
         var errorTxt:Object;
         var skipText:Object;
         var language:String;
         if(errorSprite == null)
         {
            errorSprite = new Sprite();
            addChild(errorSprite);
            errorTxt = {
               "DE":"Probleme beim Update?\nDrücke hier, um dem Support zu schreiben.\nWir schauen uns dein Problem schnellstmöglich an.",
               "EN":"Problems updating?\nTap here to write our support team.\nWe will look into your issue as soon as possible.",
               "FR":"Problèmes lors de la mise à jour ?\nClique ici pour écrire au support.\nNous nous occuperons de ton problème le plus rapidement possible."
            };
            skipText = {
               "DE":"Update überspringen",
               "EN":"Skip update",
               "FR":"Skip update"
            };
            language = app.settingsModel.getLangugeString();
            errorLabel = new Label();
            errorLabel.width = app.config.stageWidth - 100 * app.config.stageScaleY;
            errorLabel.x = 50 * app.config.stageScaleY;
            errorLabel.y = 0;
            errorLabel.text = errorTxt[language] ?? errorTxt["EN"];
            errorLabel.textRendererFactory = function():ITextRenderer
            {
               return new BitmapFontTextRenderer();
            };
            errorLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",32 * app.config.stageScaleY,4753260,"center");
            errorLabel.textRendererProperties.wordWrap = false;
            errorSprite.addChild(errorLabel);
            errorButton = new Button();
            errorButton.width = errorLabel.width;
            errorButton.height = 100 * app.config.stageScaleY;
            errorButton.name = "confirm";
            errorButton.labelFactory = function():ITextRenderer
            {
               return new BitmapFontTextRenderer();
            };
            errorButton.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32 * app.config.stageScaleY,4753260,"center");
            errorButton.defaultLabelProperties.wordWrap = false;
            errorButton.label = "";
            errorButton.addEventListener("triggered",onGotoContact);
            errorSprite.addChild(errorButton);
            errorButton.x = errorLabel.x;
            errorSkipButton = new Button();
            errorSkipButton.width = errorLabel.width;
            errorSkipButton.height = 180 * app.config.stageScaleY;
            errorSkipButton.name = "skip";
            errorSkipButton.labelFactory = function():ITextRenderer
            {
               return new BitmapFontTextRenderer();
            };
            errorSkipButton.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32 * app.config.stageScaleY,4753260,"center");
            errorSkipButton.defaultLabelProperties.wordWrap = false;
            errorSkipButton.label = skipText[language] ?? skipText["EN"];
            errorSkipButton.addEventListener("triggered",onSkipUpdate);
            errorSprite.addChild(errorSkipButton);
            errorSkipButton.x = errorButton.x;
            errorSkipButton.y = errorButton.y + errorButton.height + 20 * app.config.stageScaleY;
            errorLabelAppid = new Label();
            errorLabelAppid.width = errorLabel.width;
            errorLabelAppid.x = errorLabel.x;
            errorLabelAppid.y = errorSkipButton.y + errorSkipButton.height + 0 * app.config.stageScaleY;
            errorLabelAppid.text = String(app.settingsModel.getSetting("app_id"));
            errorLabelAppid.textRendererFactory = function():ITextRenderer
            {
               return new BitmapFontTextRenderer();
            };
            errorLabelAppid.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",32 * app.config.stageScaleY,4753260,"center");
            errorLabelAppid.textRendererProperties.wordWrap = false;
            errorSprite.addChild(errorLabelAppid);
            errorSprite.y = progress.y + progress.height + 120 * app.config.stageScaleY;
         }
         errorSprite.visible = true;
         loading.stopLoading();
      }
      
      private function onGotoContact(param1:Event) : void
      {
         app.log("onGotoContact");
         app.gotoContactForm();
      }
      
      private function onSkipUpdate(param1:Event) : void
      {
         if(errorSprite != null)
         {
            errorSprite.visible = false;
         }
         app.initModelStart();
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         removeChild(loading);
         loading.dispose();
         loading = null;
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

