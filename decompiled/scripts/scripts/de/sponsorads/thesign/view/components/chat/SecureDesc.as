package de.sponsorads.thesign.view.components.chat
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import starling.events.Event;
   
   public class SecureDesc extends MainView
   {
      
      private var desc_label:Label;
      
      public function SecureDesc()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         desc_label = new Label();
         desc_label.x = 16 * app.config.stageScaleX;
         desc_label.y = 0;
         desc_label.width = app.config.stageWidth;
         desc_label.text = app.langModel.getLang("securechat_desc_2lines");
         desc_label.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32 * app.config.stageScaleY,7499374,"center",-1);
         desc_label.textRendererProperties.wordWrap = true;
         desc_label.alignPivot("left","top");
         addChild(desc_label);
         desc_label.validate();
         this.touchable = false;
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

