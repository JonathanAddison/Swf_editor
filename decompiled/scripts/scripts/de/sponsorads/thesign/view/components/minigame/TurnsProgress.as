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
      
      private function onAddedToStage(param1:Event) : void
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
         var _loc1_:Number = level.turns_current / this.turns_max;
         var _loc2_:Number = app.config.stageWidth - app.config.stageWidth * _loc1_;
         TweenLite.to(turnsImg,0.6,{"width":_loc2_});
         if(1 - _loc1_ <= 0.2)
         {
            this.setWarningColor();
         }
         else
         {
            this.removeWarningColor();
         }
      }
      
      public function setLevel(param1:Object) : void
      {
         this.level = param1;
         this.turns_max = app.gamelevelsModel.getTurnsMax(param1);
         turnsImg.color = 15690752;
         this.updateProgress();
      }
      
      private function onRemovedFromStage(param1:Event) : void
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

