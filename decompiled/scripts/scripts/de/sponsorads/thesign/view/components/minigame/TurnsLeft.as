package de.sponsorads.thesign.view.components.minigame
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import starling.events.Event;
   
   public class TurnsLeft extends MainView
   {
      
      private var level:Object;
      
      public var turns_max:Number = 0;
      
      private var turnsDescLabel:Label;
      
      private var turnsLabel:Label;
      
      public function TurnsLeft()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         turnsDescLabel = new Label();
         turnsDescLabel.x = 0;
         turnsDescLabel.y = 0;
         turnsDescLabel.text = app.langModel.getLang("turns");
         turnsDescLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",30 * app.config.stageScaleY,16777215,"left",2);
         turnsDescLabel.textRendererProperties.wordWrap = true;
         turnsDescLabel.alignPivot("left","top");
         addChild(turnsDescLabel);
         turnsDescLabel.validate();
         turnsLabel = new Label();
         turnsLabel.x = turnsDescLabel.width + 10 * app.config.stageScaleY;
         turnsLabel.y = 0;
         turnsLabel.text = "";
         turnsLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",30 * app.config.stageScaleY,16777215,"left",2);
         turnsLabel.textRendererProperties.wordWrap = true;
         turnsLabel.alignPivot("left","top");
         addChild(turnsLabel);
      }
      
      private function setWarningColor() : void
      {
         turnsDescLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",30 * app.config.stageScaleY,15925248,"left",2);
         turnsLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",30 * app.config.stageScaleY,15925248,"left",2);
      }
      
      private function removeWarningColor() : void
      {
         turnsDescLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",30 * app.config.stageScaleY,16777215,"left",2);
         turnsLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",30 * app.config.stageScaleY,16777215,"left",2);
      }
      
      public function setTurns() : void
      {
         if(level.turns_current < 0)
         {
            this.turns_max += Math.abs(level.turns_current);
            level.turns_current = 0;
         }
         var _loc1_:Number = level.turns_current / this.turns_max;
         turnsLabel.text = String(Math.max(0,this.turns_max - level.turns_current));
         turnsLabel.validate();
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
         turnsDescLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",30 * app.config.stageScaleY,16777215,"left",2);
         turnsLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",30 * app.config.stageScaleY,16777215,"left",2);
         this.setTurns();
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

