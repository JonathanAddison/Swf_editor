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
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         this.prepareAnimation();
      }
      
      private function prepareAnimation() : void
      {
         var _loc1_:Image = null;
         var _loc2_:int = 0;
         animSprite = new Sprite();
         addChild(animSprite);
         _loc2_ = 0;
         while(_loc2_ <= 39)
         {
            _loc1_ = app.assets.getTextureAsImage("streifen");
            _loc1_.width = 36 * app.config.stageScaleY;
            _loc1_.height = 345 * app.config.stageScaleY;
            _loc1_.scaleX = 1.7 + app.config.stageScaleY;
            _loc1_.scaleY = 1.7 + app.config.stageScaleY;
            _loc1_.rotation = app.config.degreesToRadians(9 * _loc2_);
            _loc1_.touchable = false;
            animSprite.addChild(_loc1_);
            _loc1_.alignPivot("center","bottom");
            _loc1_.x = 0;
            _loc1_.y = 0;
            _loc2_++;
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

