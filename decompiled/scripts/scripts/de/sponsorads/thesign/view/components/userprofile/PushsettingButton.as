package de.sponsorads.thesign.view.components.userprofile
{
   import com.greensock.TweenMax;
   import de.sponsorads.thesign.view.MainView;
   import starling.display.Image;
   import starling.events.Event;
   
   public class PushsettingButton extends MainView
   {
      
      private var bg_on:Image;
      
      private var bg_off:Image;
      
      private var thumb:Image;
      
      public function PushsettingButton()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         bg_on = app.assets.getTextureAsImage("togglebtn_bg");
         bg_on.width = 70 * app.config.stageScaleY;
         bg_on.height = 40 * app.config.stageScaleY;
         bg_on.x = 0;
         bg_on.y = 0;
         bg_on.color = 3067739;
         addChild(bg_on);
         bg_off = app.assets.getTextureAsImage("togglebtn_bg");
         bg_off.width = 70 * app.config.stageScaleY;
         bg_off.height = 40 * app.config.stageScaleY;
         bg_off.x = 0;
         bg_off.y = 0;
         bg_off.color = 10263194;
         addChild(bg_off);
         thumb = app.assets.getTextureAsImage("togglebtn_thumb");
         thumb.width = 36 * app.config.stageScaleY;
         thumb.height = 36 * app.config.stageScaleY;
         thumb.x = 0;
         thumb.y = bg_on.height * 0.5;
         thumb.alignPivot("center","center");
         addChild(thumb);
         setActive(false);
      }
      
      public function setActive(isActive:Boolean) : void
      {
         TweenMax.killTweensOf(thumb);
         TweenMax.killTweensOf(bg_on);
         TweenMax.killTweensOf(bg_off);
         if(isActive)
         {
            TweenMax.to(bg_on,0.2,{"alpha":1});
            TweenMax.to(bg_off,0.2,{"alpha":0});
            TweenMax.to(thumb,0.2,{"x":thumb.width * 0.5 + 3 * app.config.stageScaleY});
         }
         else
         {
            TweenMax.to(bg_on,0.2,{"alpha":0});
            TweenMax.to(bg_off,0.2,{"alpha":1});
            TweenMax.to(thumb,0.2,{"x":bg_on.width - thumb.width * 0.5 - 3 * app.config.stageScaleY});
         }
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

