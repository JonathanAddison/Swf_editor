package de.sponsorads.thesign.view.components
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   
   public class LevelEntry extends MainView
   {
      
      public static const ENTRY_CLICKED:String = "levelEntryClicked";
      
      private var levelSprite:Sprite;
      
      private var bg:Image;
      
      private var skullIcon:Image;
      
      private var starsSprite:Sprite;
      
      private var descLabel:Label;
      
      private var difficultySprite:Sprite;
      
      private var difficultyIcon:Image;
      
      private var difficultyLabel:Label;
      
      public var level:Object;
      
      public function LevelEntry(param1:Object)
      {
         super();
         this.level = param1;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         levelSprite = new Sprite();
         addChild(levelSprite);
         bg = app.assets.getTextureAsImage("gamelevel_bg");
         bg.width = 175 * app.config.stageScaleY;
         bg.height = 145 * app.config.stageScaleY;
         bg.x = 0;
         bg.y = 0;
         levelSprite.addChild(bg);
         setIcon();
         setStars();
         this.addEventListener("touch",touchHandler);
      }
      
      private function setIcon() : void
      {
         if(skullIcon && levelSprite.contains(skullIcon))
         {
            levelSprite.removeChild(skullIcon);
         }
         var _loc1_:int = app.gamelevelsModel.countEarnedStarsByCatId(level.category_id);
         if(level.stars_needed > _loc1_)
         {
            skullIcon = app.assets.getTextureAsImage("gamelevel_schloss");
         }
         else
         {
            skullIcon = app.assets.getTextureAsImage("gamelevel_skull");
         }
         skullIcon.width = 40 * app.config.stageScaleY;
         skullIcon.height = 45 * app.config.stageScaleY;
         levelSprite.addChild(skullIcon);
         skullIcon.alignPivot("center","top");
         skullIcon.x = bg.width * 0.5;
         skullIcon.y = 10 * app.config.stageScaleY;
         if(descLabel == null)
         {
            descLabel = new Label();
            descLabel.width = bg.width;
            descLabel.x = 0;
            descLabel.y = skullIcon.y + skullIcon.height + 5 * app.config.stageScaleY;
            descLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",16 * app.config.stageScaleY,16777215,"center",-4);
            descLabel.textRendererProperties.wordWrap = false;
            levelSprite.addChild(descLabel);
         }
         if(level.stars_needed > _loc1_)
         {
            descLabel.text = app.langModel.getLang("gesperrt");
         }
         else if(level.stars_max <= this.level.stars_earned)
         {
            descLabel.text = app.langModel.getLang("abgeschlossen");
         }
         else
         {
            descLabel.text = app.langModel.getLang("jetzt hacken");
         }
      }
      
      private function setStars() : void
      {
         var _loc1_:Image = null;
         var _loc3_:int = 0;
         if(starsSprite && this.contains(starsSprite))
         {
            this.removeChild(starsSprite);
         }
         starsSprite = new Sprite();
         var _loc2_:Number = 0;
         _loc3_ = 0;
         while(_loc3_ < this.level.stars_max)
         {
            if(_loc3_ + 1 <= this.level.stars_earned)
            {
               _loc1_ = app.assets.getTextureAsImage("gamelevel_star_active");
            }
            else
            {
               _loc1_ = app.assets.getTextureAsImage("gamelevel_star_inactive");
            }
            _loc1_.width = 25 * app.config.stageScaleY;
            _loc1_.height = 25 * app.config.stageScaleY;
            _loc1_.x = _loc2_;
            _loc1_.y = 0;
            starsSprite.addChild(_loc1_);
            _loc2_ += _loc1_.width + 10 * app.config.stageScaleY;
            _loc3_++;
         }
         levelSprite.addChild(starsSprite);
         starsSprite.alignPivot("center","bottom");
         starsSprite.x = bg.width * 0.5;
         starsSprite.y = bg.height - 35 * app.config.stageScaleY;
         setDifficulty();
      }
      
      public function setDifficulty() : void
      {
         if(difficultySprite == null)
         {
            difficultySprite = new Sprite();
            addChild(difficultySprite);
         }
         var _loc1_:int = app.gamelevelsModel.countEarnedStarsByCatId(level.category_id);
         if(this.level.stars_earned >= this.level.stars_max || level.stars_needed > _loc1_)
         {
            difficultySprite.visible = false;
            return;
         }
         difficultySprite.visible = true;
         var _loc2_:Number = this.level.stars_earned / this.level.stars_max * 100;
         if(difficultyIcon != null && difficultySprite.contains(difficultyIcon))
         {
            difficultySprite.removeChild(difficultyIcon);
         }
         if(level.difficulty != null && level.difficulty != "null" && level.difficulty != "")
         {
            if(level.difficulty === "leicht")
            {
               difficultyIcon = app.assets.getTextureAsImage("minigame_leicht");
            }
            else if(level.difficulty === "mittel")
            {
               difficultyIcon = app.assets.getTextureAsImage("minigame_mittel");
            }
            else
            {
               difficultyIcon = app.assets.getTextureAsImage("minigame_schwer");
            }
         }
         else if(_loc2_ <= 33)
         {
            difficultyIcon = app.assets.getTextureAsImage("minigame_leicht");
         }
         else if(_loc2_ <= 66)
         {
            difficultyIcon = app.assets.getTextureAsImage("minigame_mittel");
         }
         else
         {
            difficultyIcon = app.assets.getTextureAsImage("minigame_schwer");
         }
         difficultyIcon.width = 28 * app.config.stageScaleY;
         difficultyIcon.height = 28 * app.config.stageScaleY;
         difficultyIcon.x = 0;
         difficultyIcon.y = 0;
         difficultySprite.addChild(difficultyIcon);
         if(difficultyLabel == null)
         {
            difficultyLabel = new Label();
            difficultyLabel.x = difficultyIcon.x + difficultyIcon.width + 5 * app.config.stageScaleY;
            difficultyLabel.y = 5 * app.config.stageScaleY;
            difficultyLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",16 * app.config.stageScaleY,0,"left",-4);
            difficultyLabel.textRendererProperties.wordWrap = false;
            difficultySprite.addChild(difficultyLabel);
         }
         if(level.difficulty != null && level.difficulty != "null" && level.difficulty != "")
         {
            if(level.difficulty === "leicht")
            {
               difficultyLabel.text = app.langModel.getLang("leicht");
            }
            else if(level.difficulty === "mittel")
            {
               difficultyLabel.text = app.langModel.getLang("mittel");
            }
            else
            {
               difficultyLabel.text = app.langModel.getLang("schwer");
            }
         }
         else if(_loc2_ <= 33)
         {
            difficultyLabel.text = app.langModel.getLang("leicht");
         }
         else if(_loc2_ <= 66)
         {
            difficultyLabel.text = app.langModel.getLang("mittel");
         }
         else
         {
            difficultyLabel.text = app.langModel.getLang("schwer");
         }
         difficultySprite.alignPivot("center","top");
         difficultySprite.x = bg.width * 0.5 - 10 * app.config.stageScaleY;
         difficultySprite.y = levelSprite.y + levelSprite.height - 10 * app.config.stageScaleY;
      }
      
      public function updateLevel() : void
      {
         setIcon();
         setStars();
      }
      
      private function touchHandler(param1:TouchEvent) : void
      {
         var _loc2_:Touch = param1.getTouch(this);
         if(_loc2_ != null)
         {
            if(_loc2_.phase != "hover")
            {
               if(_loc2_.phase == "ended")
               {
                  this.dispatchEventWith("levelEntryClicked",false,level);
               }
            }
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
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         this.removeEventListener("touch",touchHandler);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

