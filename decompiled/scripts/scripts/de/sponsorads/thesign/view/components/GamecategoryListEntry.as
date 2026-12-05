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
      
      public function GamecategoryListEntry(category:Object)
      {
         super();
         this.category = category;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         var j:int = 0;
         var levelEntry:LevelEntry = null;
         this.removeEventListener("addedToStage",onAddedToStage);
         levels = app.gamelevelsModel.getLevelsByCategoryId(category.id);
         var yVal:int = 0;
         var xVal:int = 5 * app.config.stageScaleY;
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
         for(j = 0; j < levels.length; )
         {
            levelEntry = new LevelEntry(levels[j]);
            levelEntry.x = xVal;
            levelEntry.y = yVal;
            levelEntry.addEventListener("levelEntryClicked",onChooseLevel);
            levelSprite.addChild(levelEntry);
            if((j + 1) % 3 == 0)
            {
               xVal = 0;
               yVal += levelEntry.height + 40 * app.config.stageScaleY;
            }
            else
            {
               xVal += levelEntry.width + 30 * app.config.stageScaleY;
            }
            j++;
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
         var i:int = 0;
         var levelEntry:LevelEntry = null;
         for(i = 0; i < this.levelSprite.numChildren; )
         {
            levelEntry = LevelEntry(levelSprite.getChildAt(i));
            levelEntry.updateLevel();
            i++;
         }
         this.categoryEntry.updateCategory();
         this.categoryGoal.setProgress();
         this.categoryReward.checkForOpenReward();
         this.categoryDescription.checkCategoryState();
         categoryReward.alignPivot("center","top");
         categoryReward.x = app.config.stageWidth * 0.5;
         categoryReward.y = 50 * app.config.stageScaleY;
      }
      
      private function onChooseLevel(evt:Event) : void
      {
         var levelEntry:LevelEntry = LevelEntry(evt.currentTarget);
         var level:Object = levelEntry.level;
         if(level != null)
         {
            this.dispatchEventWith("levelHasBeenClicked",false,level);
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

