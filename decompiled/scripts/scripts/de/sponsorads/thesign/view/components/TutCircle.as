package de.sponsorads.thesign.view.components
{
   import com.greensock.TweenLite;
   import de.sponsorads.thesign.view.MainView;
   import starling.display.Image;
   import starling.events.Event;
   
   public class TutCircle extends MainView
   {
      
      private var img:Image;
      
      public function TutCircle()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         img = app.assets.getTextureAsImage("tut_icon");
         img.width = 100 * app.config.stageScaleY;
         img.height = 100 * app.config.stageScaleY;
         img.x = 0;
         img.y = 0;
         addChild(img);
         this.alignPivot("center","center");
         this.visible = false;
         this.touchable = false;
      }
      
      public function show(param1:Number, param2:Number) : void
      {
         this.x = param1;
         this.y = param2;
         this.y = this.height * -1;
         this.alpha = 1;
         this.visible = true;
         TweenLite.killTweensOf(this);
         TweenLite.to(this,0.4,{"y":0});
         TweenLite.to(this,0.4,{
            "delay":4,
            "y":this.height * -1,
            "onComplete":hideFinished
         });
      }
      
      public function hide() : void
      {
         TweenLite.killTweensOf(this);
         TweenLite.to(this,0.2,{
            "alpha":0,
            "onComplete":hideFinished
         });
      }
      
      private function hideFinished() : void
      {
         this.visible = false;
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

