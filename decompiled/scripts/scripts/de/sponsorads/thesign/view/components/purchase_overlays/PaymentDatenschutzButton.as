package de.sponsorads.thesign.view.components.purchase_overlays
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import flash.net.URLRequest;
   import flash.net.navigateToURL;
   import starling.display.Image;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   
   public class PaymentDatenschutzButton extends MainView
   {
      
      private var bg:Image;
      
      private var textLabel:Label;
      
      public function PaymentDatenschutzButton()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         bg = app.assets.getTextureAsImage("trans");
         bg.x = 0;
         bg.y = 0;
         addChild(bg);
         bg.alpha = 0;
         textLabel = new Label();
         textLabel.x = 25 * app.config.stageScaleY;
         textLabel.y = 25 * app.config.stageScaleY;
         textLabel.text = app.langModel.getLang("Datenschutz");
         textLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",28 * app.config.stageScaleY,16777215,"center",-4);
         textLabel.textRendererProperties.wordWrap = false;
         addChild(textLabel);
         textLabel.validate();
         bg.width = textLabel.width + textLabel.x * 2;
         bg.height = textLabel.height + textLabel.y * 2;
         addEventListener("touch",onDatenschutz);
      }
      
      private function onDatenschutz(param1:TouchEvent) : void
      {
         var _loc2_:Touch = param1.getTouch(this);
         if(_loc2_ != null && _loc2_.phase == "ended")
         {
            navigateToURL(new URLRequest(app.getDatenschutzLink()));
         }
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

