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
      
      public function GameGoals(param1:Array, param2:String = "game")
      {
         super();
         this.gameGoals = param1;
         this.type = param2;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         var _loc2_:GameGoal = null;
         var _loc3_:int = 0;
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
         var _loc4_:Number = 10 * app.config.stageScaleY;
         _loc3_ = 0;
         while(_loc3_ < this.gameGoals.length)
         {
            _loc2_ = new GameGoal(this.gameGoals[_loc3_],this.type);
            _loc2_.x = 0;
            _loc2_.y = _loc4_;
            goals.addChild(_loc2_);
            _loc4_ += _loc2_.height + 10 * app.config.stageScaleY;
            _loc3_++;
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
      
      public function addToGoal(param1:Object, param2:Number = 1) : void
      {
         var _loc3_:GameGoal = null;
         var _loc4_:int = 0;
         app.playSound("count_hoch");
         _loc4_ = 0;
         while(_loc4_ < goals.numChildren)
         {
            _loc3_ = GameGoal(goals.getChildAt(_loc4_));
            if(_loc3_.gameGoal.kind == "playingblock" && _loc3_.gameGoal.color == param1.color || _loc3_.gameGoal.kind == param1.kind)
            {
               _loc3_.addAmount(param2);
               break;
            }
            _loc4_++;
         }
      }
      
      public function incrGoal(param1:Object) : void
      {
         var _loc2_:GameGoal = null;
         var _loc3_:int = 0;
         _loc3_ = 0;
         while(_loc3_ < goals.numChildren)
         {
            _loc2_ = GameGoal(goals.getChildAt(_loc3_));
            if(_loc2_.gameGoal.kind == "playingblock" && _loc2_.gameGoal.color == param1.color || _loc2_.gameGoal.kind != "playingblock" && _loc2_.gameGoal.kind == param1.kind)
            {
               _loc2_.incrAmount();
               break;
            }
            _loc3_++;
         }
      }
      
      public function checkGoalState() : Boolean
      {
         var _loc2_:GameGoal = null;
         var _loc3_:int = 0;
         var _loc1_:Boolean = true;
         _loc3_ = 0;
         while(_loc3_ < goals.numChildren)
         {
            _loc2_ = GameGoal(goals.getChildAt(_loc3_));
            if(!_loc2_.isGoalReached())
            {
               _loc1_ = false;
               break;
            }
            _loc3_++;
         }
         return _loc1_;
      }
      
      public function incrRandomGoals(param1:Number = 0) : void
      {
         var _loc3_:GameGoal = null;
         var _loc4_:int = 0;
         app.playSound("count_hoch");
         var _loc2_:Number = Math.round(param1 / this.countOpenGoals("playingblock"));
         _loc4_ = 0;
         while(_loc4_ < goals.numChildren)
         {
            _loc3_ = GameGoal(goals.getChildAt(_loc4_));
            if(_loc3_.gameGoal.kind == "playingblock")
            {
               _loc3_.addAmount(_loc2_);
            }
            _loc4_++;
         }
      }
      
      public function countOpenGoals(param1:String = null) : int
      {
         var _loc2_:GameGoal = null;
         var _loc4_:int = 0;
         var _loc3_:int = 0;
         _loc4_ = 0;
         while(_loc4_ < goals.numChildren)
         {
            _loc2_ = GameGoal(goals.getChildAt(_loc4_));
            if(!_loc2_.isGoalReached() && (param1 == null || _loc2_.gameGoal.kind == param1))
            {
               _loc3_++;
            }
            _loc4_++;
         }
         return _loc3_;
      }
      
      private function onRemovedFromStage(param1:Event) : void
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

