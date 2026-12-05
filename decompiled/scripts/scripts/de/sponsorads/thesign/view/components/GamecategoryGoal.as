package de.sponsorads.thesign.view.components
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class GamecategoryGoal extends MainView
   {
      
      public static const ENTRY_CLICKED:String = "levelEntryClicked";
      
      private var barSprite:Sprite;
      
      private var barBg:Image;
      
      private var barFg:Image;
      
      private var maxBarWidth:Number;
      
      private var bg:Image;
      
      private var goalLabel:Label;
      
      private var progressSprite:Sprite;
      
      private var progressLabel:Label;
      
      private var progressIcon:Image;
      
      public var category:Object;
      
      public function GamecategoryGoal(category:Object)
      {
         super();
         this.category = category;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         bg = app.assets.getTextureAsImage("minigame_bgziel");
         bg.width = 560 * app.config.stageScaleY;
         bg.height = 80 * app.config.stageScaleY;
         bg.x = 0;
         bg.y = 0;
         addChild(bg);
         goalLabel = new Label();
         goalLabel.width = bg.width;
         goalLabel.x = 0;
         goalLabel.y = 10 * app.config.stageScaleY;
         goalLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",28 * app.config.stageScaleY,15919860,"center",-4);
         goalLabel.textRendererProperties.wordWrap = false;
         goalLabel.text = String(app.gamelevelsModel.getEarnedStarPctByCatId(category.id)) + " %";
         addChild(goalLabel);
         goalLabel.validate();
         barSprite = new Sprite();
         addChild(barSprite);
         if(category.type == "stars")
         {
            barSprite.visible = false;
         }
         barBg = app.assets.getTextureAsImage("hacks_balken_bg");
         barBg.width = bg.width - 40 * app.config.stageScaleY;
         barBg.height = 32 * app.config.stageScaleY;
         barBg.x = 0;
         barBg.y = 0;
         barSprite.addChild(barBg);
         barFg = app.assets.getTextureAsImage("hacks_balken_fg");
         barFg.width = barBg.width - 6 * app.config.stageScaleY;
         barFg.height = 18 * app.config.stageScaleY;
         barFg.x = 3 * app.config.stageScaleY;
         barFg.y = (barBg.height - barFg.height) * 0.5;
         barSprite.addChild(barFg);
         maxBarWidth = barFg.width;
         progressLabel = new Label();
         if(barSprite.visible)
         {
            progressLabel.width = barSprite.width;
         }
         else
         {
            progressLabel.width = bg.width;
         }
         progressLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",22 * app.config.stageScaleY,16777215,"center",-4);
         progressLabel.textRendererProperties.wordWrap = false;
         progressLabel.text = " ";
         addChild(progressLabel);
         progressLabel.validate();
         progressIcon = app.assets.getTextureAsImage("stars_icon");
         progressIcon.width = 15 * app.config.stageScaleY;
         progressIcon.height = 15 * app.config.stageScaleY;
         progressIcon.x = 0;
         progressIcon.y = 0;
         addChild(progressIcon);
         setProgress();
         barSprite.alignPivot("center","top");
         barSprite.x = bg.width * 0.5;
         barSprite.y = goalLabel.y + goalLabel.height + 2 * app.config.stageScaleY;
      }
      
      public function setProgress() : void
      {
         var earnedPct:Number = NaN;
         if(category.type == "stars")
         {
            if(category.active == 0)
            {
               goalLabel.text = app.langModel.getLang("bonus_collectallstars");
               progressLabel.text = app.langModel.getLang("Bisher erreicht").replace("%s1",app.gamelevelsModel.countEarnedStarsByCatId(this.category.id)).replace("%s2",app.gamelevelsModel.countMaxStarsByCatId(this.category.id));
            }
            else
            {
               if(this.category.goal == 1)
               {
                  goalLabel.text = app.langModel.getLang("star_needed");
               }
               else
               {
                  goalLabel.text = app.langModel.getLang("stars_needed").replace("%s",String(this.category.goal));
               }
               progressLabel.text = app.langModel.getLang("Bisher erreicht").replace("%s1",app.gamelevelsModel.countEarnedStarsByCatId(this.category.id)).replace("%s2",this.category.goal);
            }
            progressLabel.y = barSprite.y + barSprite.height - 27 * app.config.stageScaleY;
            progressLabel.validate();
            progressIcon.visible = false;
         }
         else
         {
            progressIcon.visible = false;
            earnedPct = app.gamelevelsModel.getEarnedStarPctByCatId(this.category.id);
            if(category.active == 0)
            {
               goalLabel.text = app.langModel.getLang("bonus_100pct_needed");
            }
            else
            {
               goalLabel.text = app.langModel.getLang("bonus_pct_needed").replace("%s",String(this.category.goal));
            }
            progressLabel.y = barSprite.y + barSprite.height - 27 * app.config.stageScaleY;
            progressLabel.text = app.langModel.getLang("pct_reached").replace("%s",earnedPct);
            barFg.width = Math.min(maxBarWidth,maxBarWidth * (earnedPct / 100));
         }
      }
      
      public function show() : void
      {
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

