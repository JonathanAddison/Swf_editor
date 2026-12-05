package de.sponsorads.thesign.view.components.header
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.events.Event;
   
   public class SubheaderBadge extends MainView
   {
      
      private var bgcolor_active:uint = 16777215;
      
      private var bgcolor_inactive:uint = 8301225;
      
      private var color_active:uint = 16777215;
      
      private var color_inactive:uint = 8301225;
      
      private var is_active:Boolean = false;
      
      private var bg:Image;
      
      private var desc:Label;
      
      public function SubheaderBadge()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         bg = app.assets.getTextureAsImage("badge_white");
         bg.width = 30 * app.config.stageScaleY;
         bg.height = 30 * app.config.stageScaleY;
         bg.x = 0;
         bg.y = 0;
         addChild(bg);
         desc = new Label();
         desc.width = bg.width - 5 * app.config.stageScaleY;
         desc.x = 1;
         desc.y = 4 * app.config.stageScaleY;
         desc.text = "2";
         desc.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",22 * app.config.stageScaleY,this.color_inactive,"center",-4);
         desc.textRendererProperties.wordWrap = false;
         desc.touchable = false;
         addChild(desc);
      }
      
      public function setActive(bool:Boolean) : void
      {
         this.is_active = bool;
         if(this.is_active)
         {
            desc.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",22 * app.config.stageScaleY,this.color_active,"center",-4);
            bg.color = this.bgcolor_active;
         }
         else
         {
            desc.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",22 * app.config.stageScaleY,this.color_inactive,"center",-4);
            bg.color = this.bgcolor_inactive;
         }
      }
      
      public function setColor(activeBgColor:uint, inactiveBgColor:uint, activeColor:uint, inactiveColor:uint) : void
      {
         this.bgcolor_active = activeBgColor;
         this.bgcolor_inactive = inactiveBgColor;
         this.color_active = activeColor;
         this.color_inactive = inactiveColor;
         this.setActive(this.is_active);
      }
      
      public function setBadge(text:String = "") : void
      {
         desc.text = text;
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

