package de.sponsorads.thesign.view.components
{
   import com.greensock.TweenLite;
   import de.sponsorads.thesign.view.MainView;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class GamecategoryListEntry extends MainView
   {
      
      public static const LEVEL_CLICKED:String = "levelHasBeenClicked";
      
      public var category:Object;
      
      private var levels:Array;
      
      public var categoryDescription:GamecategoryDescription;
      
      private var categoryGoal:GamecategoryGoal;
      
      private var categoryReward:GamecategoryReward;
      
      private var categorySprite:Sprite;
      
      private var levelSprite:Sprite;
      
      private var categoryEntry:GamecategoryEntry;
      
      public function GamecategoryListEntry(param1:Object)
      {
         super();
         this.category = param1;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         var _loc4_:int = 0;
         var _loc3_:LevelEntry = null;
         this.removeEventListener("addedToStage",onAddedToStage);
         levels = app.gamelevelsModel.getLevelsByCategoryId(category.id);
         var _loc2_:int = 0;
         var _loc5_:int = 5 * app.config.stageScaleY;
         levelSprite = new Sprite();
         levelSprite.x = 0;
         levelSprite.y = 0;
         addChild(levelSprite);
         categorySprite = new Sprite();
         categorySprite.x = 0;
         categorySprite.y = 0;
         addChild(categorySprite);
         categoryEntry = new GamecategoryEntry(category);
         categorySprite.addChild(categoryEntry);
         categoryEntry.alignPivot("center","top");
         categoryEntry.x = app.config.stageWidth * 0.5;
         categoryEntry.y = 0;
         categoryReward = new GamecategoryReward(category);
         addChild(categoryReward);
         categoryReward.alignPivot("center","top");
         categoryReward.x = app.config.stageWidth * 0.5;
         categoryReward.y = 50 * app.config.stageScaleY;
         categoryGoal = new GamecategoryGoal(category);
         addChild(categoryGoal);
         categoryGoal.alignPivot("center","top");
         categoryGoal.x = app.config.stageWidth * 0.5;
         categoryGoal.y = categoryEntry.y + categoryEntry.height + 40 * app.config.stageScaleY;
         _loc4_ = 0;
         while(_loc4_ < levels.length)
         {
            _loc3_ = new LevelEntry(levels[_loc4_]);
            _loc3_.x = _loc5_;
            _loc3_.y = _loc2_;
            _loc3_.addEventListener("levelEntryClicked",onChooseLevel);
            levelSprite.addChild(_loc3_);
            if((_loc4_ + 1) % 3 == 0)
            {
               _loc5_ = 0;
               _loc2_ += _loc3_.height + 40 * app.config.stageScaleY;
            }
            else
            {
               _loc5_ += _loc3_.width + 30 * app.config.stageScaleY;
            }
            _loc4_++;
         }
         if(levels.length > 3)
         {
            levelSprite.alignPivot("left","top");
            levelSprite.y = categoryGoal.y + categoryGoal.height + 15 * app.config.stageScaleY;
         }
         else
         {
            levelSprite.alignPivot("left","center");
            levelSprite.y = app.config.stageHeight * 0.4;
         }
         levelSprite.x = (app.config.stageWidth - levelSprite.width) * 0.5;
         categoryDescription = new GamecategoryDescription(category);
         addChild(categoryDescription);
         categoryDescription.x = 0;
         categoryDescription.y = 0;
      }
      
      public function updateLevels() : void
      {
         var _loc1_:int = 0;
         var _loc2_:LevelEntry = null;
         _loc1_ = 0;
         while(_loc1_ < this.levelSprite.numChildren)
         {
            _loc2_ = LevelEntry(levelSprite.getChildAt(_loc1_));
            _loc2_.updateLevel();
            _loc1_++;
         }
         this.categoryEntry.updateCategory();
         this.categoryGoal.setProgress();
         this.categoryReward.checkForOpenReward();
         this.categoryDescription.checkCategoryState();
         categoryReward.alignPivot("center","top");
         categoryReward.x = app.config.stageWidth * 0.5;
         categoryReward.y = 50 * app.config.stageScaleY;
      }
      
      private function onChooseLevel(param1:Event) : void
      {
         var _loc3_:LevelEntry = LevelEntry(param1.currentTarget);
         var _loc2_:Object = _loc3_.level;
         if(_loc2_ != null)
         {
            this.dispatchEventWith("levelHasBeenClicked",false,_loc2_);
         }
      }
      
      public function show() : void
      {
         TweenLite.killTweensOf(this);
         this.visible = true;
      }
      
      public function hide() : void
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

