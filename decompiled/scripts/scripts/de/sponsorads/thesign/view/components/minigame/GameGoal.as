package de.sponsorads.thesign.view.components.minigame
{
   import com.greensock.TweenMax;
   import de.sponsorads.thesign.view.MainView;
   import de.sponsorads.thesign.view.components.minigame.blocks.LineBlock;
   import de.sponsorads.thesign.view.components.minigame.blocks.PlayingBlockPart;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import starling.events.Event;
   
   public class GameGoal extends MainView
   {
      
      private const FONT_SIZE:Number = 31;
      
      private const FONT_COLOR_POPUP:uint = 9237228;
      
      private const FONT_COLOR_GAME:uint = 12695274;
      
      private const FONT_COLOR_REACHED:uint = 43028;
      
      private const BLOCK_SCALE:Number = 0.8;
      
      public var font_color:uint;
      
      public var gameGoal:Object;
      
      public var currentAmount:Number = 0;
      
      private var nextAmount:Number = 0;
      
      private var type:String = "game";
      
      private var myScale:Number = 1;
      
      private var playingBlock:PlayingBlockPart;
      
      private var lineBlock:LineBlock;
      
      private var amountLabel:Label;
      
      public function GameGoal(param1:Object, param2:String = "game")
      {
         super();
         this.gameGoal = param1;
         this.type = param2;
         this.font_color = this.type == "popup" ? 9237228 : 12695274;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         var _loc2_:Number = 56 * 0.8 * app.config.stageScaleY;
         myScale = app.config.stageScaleY;
         if(this.type == "popup")
         {
            _loc2_ = 56 * 0.8;
            myScale = 1;
         }
         if(gameGoal.kind == "playingblock")
         {
            playingBlock = new PlayingBlockPart(gameGoal.color);
            playingBlock.x = 0;
            playingBlock.y = 0;
            playingBlock.scaleX = 0.8;
            playingBlock.scaleY = 0.8;
            this.addChild(playingBlock);
         }
         else if(gameGoal.kind == "lineblock")
         {
            lineBlock = new LineBlock({"value":-1});
            lineBlock.x = 0;
            lineBlock.y = 0;
            lineBlock.scaleX = 0.8;
            lineBlock.scaleY = 0.8;
            this.addChild(lineBlock);
         }
         amountLabel = new Label();
         amountLabel.x = _loc2_ + 10 * myScale;
         amountLabel.y = 0;
         amountLabel.text = "0/0";
         amountLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",31 * myScale,this.font_color,"left",-2);
         amountLabel.textRendererProperties.wordWrap = false;
         this.addChild(amountLabel);
         amountLabel.validate();
         amountLabel.alignPivot("left","center");
         if(gameGoal.kind == "playingblock")
         {
            amountLabel.x = playingBlock.x + playingBlock.width + 10 * myScale;
            amountLabel.y = playingBlock.y + playingBlock.height * 0.5;
         }
         else if(gameGoal.kind == "lineblock")
         {
            amountLabel.x = lineBlock.x + lineBlock.width + 10 * myScale;
            amountLabel.y = lineBlock.y + lineBlock.height * 0.5;
         }
         this.setAmount(0);
      }
      
      public function setAmount(param1:Number) : void
      {
         this.nextAmount = param1;
         this.updateAmountLabel();
      }
      
      public function addAmount(param1:Number) : void
      {
         this.nextAmount += param1;
         this.updateAmountLabel();
      }
      
      public function incrAmount() : void
      {
         this.nextAmount += 1;
         this.updateAmountLabel();
      }
      
      private function updateAmountLabel() : void
      {
         if(this.currentAmount >= this.gameGoal.amount)
         {
            return;
         }
         TweenMax.killTweensOf(amountLabel);
         TweenMax.killTweensOf(this);
         if(this.type != "popup")
         {
            TweenMax.to(amountLabel,0.3,{
               "scaleX":1.5,
               "scaleY":1.5
            });
            TweenMax.to(amountLabel,0.3,{
               "delay":0.3,
               "scaleX":1,
               "scaleY":1
            });
         }
         TweenMax.to(this,0.6,{
            "currentAmount":nextAmount,
            "roundProps":"currentAmount",
            "onUpdate":onUpdateAmount,
            "onComplete":onUpdateAmountFinish
         });
      }
      
      private function onUpdateAmount() : void
      {
         this.amountLabel.text = String(Math.min(this.gameGoal.amount,this.currentAmount)) + "/" + this.gameGoal.amount;
      }
      
      private function onUpdateAmountFinish() : void
      {
         if(this.gameGoal.amount <= this.currentAmount)
         {
            amountLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",31 * myScale,43028,"center",-2);
         }
         else
         {
            amountLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",31 * myScale,this.font_color,"center",-2);
         }
         amountLabel.validate();
      }
      
      public function isGoalReached() : Boolean
      {
         return this.gameGoal.amount <= this.nextAmount;
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         TweenMax.killTweensOf(amountLabel);
         TweenMax.killTweensOf(this);
      }
      
      override public function dispose() : void
      {
         super.dispose();
         if(playingBlock != null)
         {
            playingBlock = null;
         }
         if(lineBlock != null)
         {
            lineBlock = null;
         }
      }
   }
}

