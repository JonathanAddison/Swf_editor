package de.sponsorads.thesign.view.components.minigame.popups
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.controls.text.BitmapFontTextRenderer;
   import feathers.core.ITextRenderer;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class PopupWin extends MainView
   {
      
      public var level:Object;
      
      public var extrablocks:Object;
      
      private var trans:Image;
      
      private var titleLabel:Label;
      
      private var rewardLabel:Label;
      
      private var starsLabel:Label;
      
      private var bicLabel:Label;
      
      private var starsIcon:Image;
      
      private var bicIcon:Image;
      
      private var rewardsSprite:Sprite;
      
      public function PopupWin(param1:Object)
      {
         super();
         this.level = param1;
         this.extrablocks = param1.extrablocks;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         var event:Event = param1;
         this.removeEventListener("addedToStage",onAddedToStage);
         trans = app.assets.getTextureAsImage("trans");
         trans.width = 440;
         trans.x = 0;
         trans.y = 0;
         trans.visible = false;
         addChild(trans);
         titleLabel = new Label();
         titleLabel.width = trans.width - 40;
         titleLabel.x = 20;
         titleLabel.y = 20 * app.config.stageScaleY;
         titleLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         titleLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32,16777215,"center",7);
         titleLabel.textRendererProperties.wordWrap = true;
         titleLabel.text = app.langModel.getLang("glueckwunsch");
         titleLabel.touchable = false;
         addChild(titleLabel);
         titleLabel.validate();
         rewardLabel = new Label();
         rewardLabel.width = trans.width - 40;
         rewardLabel.x = 20;
         rewardLabel.y = titleLabel.y + titleLabel.height + 30 * app.config.stageScaleY;
         rewardLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         rewardLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",26,9237228,"center",7);
         rewardLabel.textRendererProperties.wordWrap = true;
         rewardLabel.text = app.langModel.getLang("win_reward_title_popup");
         rewardLabel.touchable = false;
         addChild(rewardLabel);
         rewardLabel.validate();
         rewardsSprite = new Sprite();
         addChild(rewardsSprite);
         this.setupRewards();
         rewardsSprite.alignPivot("center","top");
         rewardsSprite.x = trans.width * 0.5;
         rewardsSprite.y = rewardLabel.y + rewardLabel.height + 30 * app.config.stageScaleY;
         this.trans.height = this.height + 20 * app.config.stageScaleY;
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
         starsIcon.width = 55 * app.config.stageScaleY;
         starsIcon.height = 52 * app.config.stageScaleY;
         starsIcon.x = 0;
         starsIcon.y = 0;
         starsSprite.addChild(starsIcon);
         starsLabel = new Label();
         starsLabel.x = 0;
         starsLabel.y = starsIcon.y + starsIcon.height + 5 * app.config.stageScaleY;
         starsLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         starsLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32,9237228,"center",7);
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
            bicSprite.x = starsSprite.x + starsSprite.width + 50 * app.config.stageScaleY;
            bicSprite.y = 0;
            rewardsSprite.addChild(bicSprite);
            bicIcon = app.assets.getTextureAsImage("bic_icon");
            bicIcon.width = 55 * app.config.stageScaleY;
            bicIcon.height = 52 * app.config.stageScaleY;
            bicIcon.x = 0;
            bicIcon.y = 0;
            bicSprite.addChild(bicIcon);
            earned_amount = app.gamelevelsModel.getLevelWins({"stars_earned":level.stars_earned});
            bicLabel = new Label();
            bicLabel.x = 0;
            bicLabel.y = bicIcon.y + bicIcon.height + 5 * app.config.stageScaleY;
            bicLabel.textRendererFactory = function():ITextRenderer
            {
               return new BitmapFontTextRenderer();
            };
            bicLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32,9237228,"center",7);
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

