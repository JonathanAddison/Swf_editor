package de.sponsorads.thesign.view.components
{
   import com.greensock.TweenMax;
   import com.greensock.easing.Linear;
   import de.sponsorads.thesign.view.MainView;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class AnimationStreifen extends MainView
   {
      
      private var animSprite:Sprite;
      
      public function AnimationStreifen()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         this.prepareAnimation();
      }
      
      private function prepareAnimation() : void
      {
         var streifen:Image = null;
         var i:int = 0;
         animSprite = new Sprite();
         addChild(animSprite);
         for(i = 0; i <= 39; )
         {
            streifen = app.assets.getTextureAsImage("streifen");
            streifen.width = 36 * app.config.stageScaleY;
            streifen.height = 345 * app.config.stageScaleY;
            streifen.scaleX = 1.7 + app.config.stageScaleY;
            streifen.scaleY = 1.7 + app.config.stageScaleY;
            streifen.rotation = app.config.degreesToRadians(9 * i);
            streifen.touchable = false;
            animSprite.addChild(streifen);
            streifen.alignPivot("center","bottom");
            streifen.x = 0;
            streifen.y = 0;
            i++;
         }
         animSprite.alignPivot("center","center");
         this.startAnimation();
      }
      
      public function startAnimation() : void
      {
         TweenMax.fromTo(animSprite,30,{"rotation":app.config.degreesToRadians(0)},{
            "rotation":app.config.degreesToRadians(360),
            "repeat":-1,
            "ease":Linear.easeNone
         });
      }
      
      public function stopAnimation() : void
      {
         TweenMax.killTweensOf(animSprite);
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

