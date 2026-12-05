package de.sponsorads.thesign.view.components.minigame.popups
{
   import de.sponsorads.thesign.view.MainView;
   import de.sponsorads.thesign.view.components.minigame.*;
   import feathers.controls.Label;
   import feathers.controls.text.BitmapFontTextRenderer;
   import feathers.core.ITextRenderer;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class PopupGoal extends MainView
   {
      
      public var level:Object;
      
      private var category:Object;
      
      public var extrablocks:Object;
      
      private var trans:Image;
      
      private var goalLabel:Label;
      
      private var rewardLabel:Label;
      
      private var starsLabel:Label;
      
      private var bicLabel:Label;
      
      private var starsIcon:Image;
      
      private var bicIcon:Image;
      
      private var seperator:Image;
      
      private var bonuszuegeLabel:Label;
      
      private var goalsSprite:Sprite;
      
      private var rewardsSprite:Sprite;
      
      private var gameGoals:GameGoals;
      
      public function PopupGoal(level:Object)
      {
         super();
         this.level = level;
         this.category = app.gamecategoriesModel.getCategoryById(this.level.category_id);
         this.extrablocks = level.extrablocks;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         trans = app.assets.getTextureAsImage("trans");
         trans.width = 440;
         trans.x = 0;
         trans.y = 0;
         trans.visible = false;
         addChild(trans);
         goalLabel = new Label();
         goalLabel.width = trans.width - 40;
         goalLabel.x = 20;
         goalLabel.y = 30;
         goalLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         goalLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",47,16777215,"center",7);
         goalLabel.textRendererProperties.wordWrap = true;
         goalLabel.text = app.langModel.getLang("Ziele");
         goalLabel.touchable = false;
         addChild(goalLabel);
         goalLabel.validate();
         goalsSprite = new Sprite();
         addChild(goalsSprite);
         seperator = app.assets.getTextureAsImage("seperator");
         seperator.width = 405;
         seperator.height = 4 * app.config.stageScaleY;
         seperator.color = 9237228;
         addChild(seperator);
         seperator.alignPivot("center","top");
         seperator.x = trans.width * 0.5;
         this.setupGoals();
         if(level.bonusturns > 0)
         {
            bonuszuegeLabel = new Label();
            bonuszuegeLabel.width = trans.width;
            bonuszuegeLabel.x = 0;
            bonuszuegeLabel.y = goalsSprite.y + goalsSprite.height + 30;
            bonuszuegeLabel.text = app.langModel.getLang("bonuszuege x").replace("%s",level.bonusturns);
            bonuszuegeLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",28,4705554,"center",1);
            bonuszuegeLabel.textRendererProperties.wordWrap = true;
            addChild(bonuszuegeLabel);
            bonuszuegeLabel.validate();
            seperator.y = bonuszuegeLabel.y + bonuszuegeLabel.height + 10;
         }
         else
         {
            seperator.y = goalsSprite.y + goalsSprite.height + 50;
         }
         rewardLabel = new Label();
         rewardLabel.width = trans.width;
         rewardLabel.x = 0;
         rewardLabel.y = seperator.y + seperator.height + 20;
         rewardLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         rewardLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",47,9237228,"center",7);
         rewardLabel.textRendererProperties.wordWrap = true;
         rewardLabel.text = app.langModel.getLang("Belohnung");
         rewardLabel.touchable = false;
         addChild(rewardLabel);
         rewardLabel.validate();
         rewardsSprite = new Sprite();
         addChild(rewardsSprite);
         this.setupRewards();
         rewardsSprite.alignPivot("center","top");
         rewardsSprite.x = trans.width * 0.5;
         rewardsSprite.y = rewardLabel.y + rewardLabel.height + 20;
         this.trans.height = this.height + 20;
      }
      
      private function setupGoals() : void
      {
         var i:int = 0;
         var goals:Array = [];
         for(i = 0; i < this.level.goals.length; )
         {
            this.level.goals[i].kind = "playingblock";
            goals.push(this.level.goals[i]);
            i++;
         }
         var linegoal:Object = {
            "kind":"lineblock",
            "amount":0
         };
         for(var blocktype:String in this.extrablocks)
         {
            for(var extrablock:String in this.extrablocks[blocktype])
            {
               if(blocktype == "lineblock")
               {
                  linegoal.amount += 1;
               }
            }
         }
         if(linegoal.amount > 0)
         {
            goals.push(linegoal);
         }
         this.gameGoals = new GameGoals(goals,"popup");
         this.gameGoals.x = 0;
         this.gameGoals.y = 0;
         goalsSprite.addChild(this.gameGoals);
         this.gameGoals.hideTitle();
         goalsSprite.alignPivot("center","top");
         goalsSprite.x = trans.width * 0.5;
         goalsSprite.y = goalLabel.y + goalLabel.height + 20;
      }
      
      private function setupRewards() : void
      {
         var bicSprite:Sprite;
         var earned_amount:Number;
         var unlockCosts:Number = app.gamelevelsModel.getUnlockCost(this.level);
         var starsSprite:Sprite = new Sprite();
         starsSprite.x = 0;
         starsSprite.y = 0;
         rewardsSprite.addChild(starsSprite);
         starsIcon = app.assets.getTextureAsImage("stars_icon");
         starsIcon.width = 35;
         starsIcon.height = 31;
         starsIcon.x = 0;
         starsIcon.y = 0;
         starsSprite.addChild(starsIcon);
         starsLabel = new Label();
         starsLabel.x = 0;
         starsLabel.y = starsIcon.y + starsIcon.height + 5;
         starsLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         starsLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",26,9237228,"center",7);
         starsLabel.textRendererProperties.wordWrap = true;
         starsLabel.text = app.langModel.getLang("Ein Stern");
         starsLabel.touchable = false;
         starsSprite.addChild(starsLabel);
         starsLabel.validate();
         starsIcon.alignPivot("center","top");
         starsIcon.x = starsLabel.width * 0.5;
         starsIcon.y = 0;
         if(unlockCosts != 0)
         {
            bicSprite = new Sprite();
            bicSprite.x = starsSprite.x + starsSprite.width + 50;
            bicSprite.y = 0;
            rewardsSprite.addChild(bicSprite);
            bicIcon = app.assets.getTextureAsImage("bic_icon");
            bicIcon.width = 33;
            bicIcon.height = 31;
            bicIcon.x = 0;
            bicIcon.y = 0;
            bicSprite.addChild(bicIcon);
            earned_amount = app.gamelevelsModel.getLevelWins({"stars_earned":level.stars_earned + 1});
            bicLabel = new Label();
            bicLabel.x = 0;
            bicLabel.y = bicIcon.y + bicIcon.height + 5;
            bicLabel.textRendererFactory = function():ITextRenderer
            {
               return new BitmapFontTextRenderer();
            };
            bicLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",26,9237228,"center",7);
            bicLabel.textRendererProperties.wordWrap = true;
            bicLabel.text = app.langModel.getLang(earned_amount + " BicS");
            bicLabel.touchable = false;
            bicSprite.addChild(bicLabel);
            bicLabel.validate();
            bicIcon.alignPivot("center","top");
            bicIcon.x = bicLabel.width * 0.5;
            bicIcon.y = 0;
         }
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         gameGoals = null;
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

