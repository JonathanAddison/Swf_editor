package de.sponsorads.thesign.view
{
   import de.sponsorads.thesign.view.components.PreLoading;
   import feathers.controls.Label;
   import feathers.controls.text.BitmapFontTextRenderer;
   import feathers.core.ITextRenderer;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.events.Event;
   
   public class Preloader extends MainView
   {
      
      private var bg:Image;
      
      private var loading:PreLoading;
      
      private var progress_label:Label;
      
      public function Preloader()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         var event:Event = param1;
         this.removeEventListener("addedToStage",onAddedToStage);
         bg = app.assets.getTextureAsImage("trans");
         bg.width = app.config.stageWidth;
         bg.height = app.config.stageHeight;
         bg.x = 0;
         bg.y = 0;
         bg.color = 0;
         this.addChild(bg);
         loading = new PreLoading(210 * app.config.stageScaleX,500 * app.config.stageScaleY,0.6 * app.config.stageScaleY);
         loading.touchable = false;
         this.addChild(loading);
         loading.startLoading();
         progress_label = new Label();
         progress_label.width = app.config.stageWidth;
         progress_label.y = 550 * app.config.stageScaleY;
         progress_label.text = "";
         progress_label.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         progress_label.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",30 * app.config.stageScaleY,16777215,"center",-2);
         progress_label.textRendererProperties.wordWrap = false;
      }
      
      public function setPct(param1:Number) : void
      {
         this.progress_label.text = Math.round(param1 * 100) + " %";
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         if(loading != null)
         {
            removeChild(loading);
            this.loading.dispose();
            this.loading = null;
         }
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

