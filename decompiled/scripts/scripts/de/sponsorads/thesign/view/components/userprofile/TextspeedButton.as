package de.sponsorads.thesign.view.components.userprofile
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.controls.text.BitmapFontTextRenderer;
   import feathers.core.ITextRenderer;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.events.Event;
   
   public class TextspeedButton extends MainView
   {
      
      private var bg:Image;
      
      private var label:Label;
      
      private var labelText:String;
      
      public function TextspeedButton(param1:String)
      {
         super();
         this.labelText = param1;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         var event:Event = param1;
         bg = app.assets.getTextureAsImage("trans_white");
         bg.width = 50 * app.config.stageScaleY;
         bg.height = 40 * app.config.stageScaleY;
         bg.x = 0;
         bg.y = 0;
         bg.color = 0;
         addChild(bg);
         label = new Label();
         label.width = bg.width;
         label.y = 10 * app.config.stageScaleY;
         label.text = labelText;
         label.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         label.textRendererProperties.wordWrap = false;
         addChild(label);
      }
      
      public function setActive(param1:Boolean) : void
      {
         var _loc2_:uint = param1 ? 3391834 : 16777215;
         label.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",22 * app.config.stageScaleY,_loc2_,"center");
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

