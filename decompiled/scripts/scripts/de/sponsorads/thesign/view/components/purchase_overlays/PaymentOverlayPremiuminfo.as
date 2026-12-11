package de.sponsorads.thesign.view.components.purchase_overlays
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.controls.text.BitmapFontTextRenderer;
   import feathers.core.ITextRenderer;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.events.Event;
   
   public class PaymentOverlayPremiuminfo extends MainView
   {
      
      private var bg:Image;
      
      private var descLabel:Label;
      
      private var desc:String;
      
      public function PaymentOverlayPremiuminfo(param1:String)
      {
         super();
         this.desc = param1;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         var event:Event = param1;
         this.removeEventListener("addedToStage",onAddedToStage);
         bg = app.assets.getTextureAsImage("premiuminfo_bg");
         bg.width = 560 * app.config.stageScaleY;
         bg.height = 116 * app.config.stageScaleY;
         bg.x = 0;
         bg.y = 0;
         addChild(bg);
         descLabel = new Label();
         descLabel.width = bg.width - 140 * app.config.stageScaleY;
         descLabel.x = 70 * app.config.stageScaleY;
         descLabel.y = 24 * app.config.stageScaleY;
         descLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         descLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",28 * app.config.stageScaleY,16777215,"left",0);
         descLabel.textRendererProperties.wordWrap = true;
         descLabel.text = app.langModel.getLang(desc);
         descLabel.touchable = false;
         addChild(descLabel);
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

