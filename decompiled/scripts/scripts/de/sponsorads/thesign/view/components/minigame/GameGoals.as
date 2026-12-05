package de.sponsorads.thesign.view.components.minigame
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class GameGoals extends MainView
   {
      
      private var gameGoals:Array;
      
      private var bg:Image;
      
      private var goalsTitle:Label;
      
      private var goals:Sprite;
      
      private var titleHidden:Boolean = false;
      
      private var type:String = "game";
      
      public function GameGoals(gameGoals:Array, type:String = "game")
      {
         super();
         this.gameGoals = gameGoals;
         this.type = type;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         var gameGoal:GameGoal = null;
         var i:int = 0;
         this.removeEventListener("addedToStage",onAddedToStage);
         bg = app.assets.getTextureAsImage("minigame_bg_rahmen");
         bg.width = 345 * app.config.stageScaleX;
         bg.height = 215 * app.config.stageScaleY;
         bg.x = -150 * app.config.stageScaleX;
         bg.y = 0;
         bg.touchable = false;
         addChild(bg);
         if(this.type != "game")
         {
            bg.x = 0;
            bg.y = 0;
            bg.width = 1;
            bg.height = 1;
            bg.visible = false;
         }
         goalsTitle = new Label();
         goalsTitle.x = 0;
         goalsTitle.y = 10 * app.config.stageScaleY;
         goalsTitle.text = app.langModel.getLang("Ziele");
         goalsTitle.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",26 * app.config.stageScaleY,11916683,"left",-4);
         goalsTitle.textRendererProperties.wordWrap = false;
         goalsTitle.touchable = false;
         addChild(goalsTitle);
         if(this.titleHidden)
         {
            goalsTitle.visible = false;
         }
         goalsTitle.validate();
         goals = new Sprite();
         if(!this.titleHidden)
         {
            goals.y = goalsTitle.y + goalsTitle.height + 5 * app.config.stageScaleY;
         }
         addChild(goals);
         var currentY:Number = 10 * app.config.stageScaleY;
         for(i = 0; i < this.gameGoals.length; )
         {
            gameGoal = new GameGoal(this.gameGoals[i],this.type);
            gameGoal.x = 0;
            gameGoal.y = currentY;
            goals.addChild(gameGoal);
            currentY += gameGoal.height + 10 * app.config.stageScaleY;
            i++;
         }
      }
      
      public function hideTitle() : void
      {
         this.titleHidden = true;
         if(goalsTitle != null)
         {
            goalsTitle.visible = false;
            goals.y = 0;
         }
      }
      
      public function addToGoal(blockSetting:Object, amount:Number = 1) : void
      {
         var gameGoal:GameGoal = null;
         var i:int = 0;
         app.playSound("count_hoch");
         for(i = 0; i < goals.numChildren; )
         {
            gameGoal = GameGoal(goals.getChildAt(i));
            if(gameGoal.gameGoal.kind == "playingblock" && gameGoal.gameGoal.color == blockSetting.color || gameGoal.gameGoal.kind == blockSetting.kind)
            {
               gameGoal.addAmount(amount);
               break;
            }
            i++;
         }
      }
      
      public function incrGoal(blockSetting:Object) : void
      {
         var gameGoal:GameGoal = null;
         var i:int = 0;
         for(i = 0; i < goals.numChildren; )
         {
            gameGoal = GameGoal(goals.getChildAt(i));
            if(gameGoal.gameGoal.kind == "playingblock" && gameGoal.gameGoal.color == blockSetting.color || gameGoal.gameGoal.kind != "playingblock" && gameGoal.gameGoal.kind == blockSetting.kind)
            {
               gameGoal.incrAmount();
               break;
            }
            i++;
         }
      }
      
      public function checkGoalState() : Boolean
      {
         var gameGoal:GameGoal = null;
         var i:int = 0;
         var allGoalsReached:Boolean = true;
         for(i = 0; i < goals.numChildren; )
         {
            gameGoal = GameGoal(goals.getChildAt(i));
            if(!gameGoal.isGoalReached())
            {
               allGoalsReached = false;
               break;
            }
            i++;
         }
         return allGoalsReached;
      }
      
      public function incrRandomGoals(amount:Number = 0) : void
      {
         var gameGoal:GameGoal = null;
         var i:int = 0;
         app.playSound("count_hoch");
         var amountEach:Number = Math.round(amount / this.countOpenGoals("playingblock"));
         for(i = 0; i < goals.numChildren; )
         {
            gameGoal = GameGoal(goals.getChildAt(i));
            if(gameGoal.gameGoal.kind == "playingblock")
            {
               gameGoal.addAmount(amountEach);
            }
            i++;
         }
      }
      
      public function countOpenGoals(kind:String = null) : int
      {
         var gameGoal:GameGoal = null;
         var i:int = 0;
         var count:int = 0;
         for(i = 0; i < goals.numChildren; )
         {
            gameGoal = GameGoal(goals.getChildAt(i));
            if(!gameGoal.isGoalReached() && (kind == null || gameGoal.gameGoal.kind == kind))
            {
               count++;
            }
            i++;
         }
         return count;
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         this.gameGoals = null;
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

