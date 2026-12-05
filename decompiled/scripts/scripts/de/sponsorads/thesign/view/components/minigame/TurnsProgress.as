package de.sponsorads.thesign.view.components.minigame
{
   import com.greensock.TweenLite;
   import de.sponsorads.thesign.view.MainView;
   import starling.display.Image;
   import starling.events.Event;
   
   public class TurnsProgress extends MainView
   {
      
      private const ANIMATION_SPEED:Number = 0.6;
      
      private const BG_COLOR:uint = 15690752;
      
      private var level:Object;
      
      private var turns_max:Number = 0;
      
      private var turnsImg:Image;
      
      public function TurnsProgress()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         turnsImg = app.assets.getTextureAsImage("trans_white");
         turnsImg.width = app.config.stageWidth;
         turnsImg.height = 5 * app.config.stageScaleY;
         turnsImg.x = 0;
         turnsImg.y = 0;
         turnsImg.color = 15690752;
         addChild(turnsImg);
      }
      
      private function setWarningColor() : void
      {
         turnsImg.color = 15925248;
      }
      
      private function removeWarningColor() : void
      {
         turnsImg.color = 15690752;
      }
      
      public function updateProgress() : void
      {
         if(level.turns_current < 0)
         {
            this.turns_max += Math.abs(level.turns_current);
            level.turns_current = 0;
         }
         TweenLite.killTweensOf(turnsImg);
         var pct:Number = level.turns_current / this.turns_max;
         var newWidth:Number = app.config.stageWidth - app.config.stageWidth * pct;
         TweenLite.to(turnsImg,0.6,{"width":newWidth});
         if(1 - pct <= 0.2)
         {
            this.setWarningColor();
         }
         else
         {
            this.removeWarningColor();
         }
      }
      
      public function setLevel(level:Object) : void
      {
         this.level = level;
         this.turns_max = app.gamelevelsModel.getTurnsMax(level);
         turnsImg.color = 15690752;
         this.updateProgress();
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         this.level = null;
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

