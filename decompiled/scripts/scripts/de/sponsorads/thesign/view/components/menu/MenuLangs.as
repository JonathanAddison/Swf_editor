package de.sponsorads.thesign.view.components.menu
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Button;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class MenuLangs extends MainView
   {
      
      private var line:Image;
      
      private var langsSprite:Sprite;
      
      private var currentLang:String;
      
      private var chosenLang:String;
      
      public function MenuLangs()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         this.currentLang = String(app.settingsModel.getSetting("language"));
         this.setupLangButtons();
         line = app.assets.getTextureAsImage("seperator");
         line.width = app.config.stageWidth;
         line.height = 2 * app.config.stageScaleY;
         line.x = 0;
         line.y = this.height + 20 * app.config.stageScaleY;
         line.color = 4079166;
         addChild(line);
      }
      
      private function setupLangButtons() : void
      {
         var _loc3_:int = 0;
         var _loc6_:Button = null;
         var _loc1_:Image = null;
         this.langsSprite = new Sprite();
         var _loc5_:Array = app.settingsModel.getSupportedLanguages();
         if(_loc5_.length <= 1)
         {
            return;
         }
         var _loc2_:int = 0;
         var _loc4_:int = 0;
         _loc3_ = 0;
         while(_loc3_ < _loc5_.length)
         {
            _loc6_ = new Button();
            _loc6_.width = 64 * app.config.stageScaleY;
            _loc6_.height = 64 * app.config.stageScaleY;
            _loc6_.x = _loc2_;
            _loc6_.y = _loc4_;
            _loc6_.name = _loc5_[_loc3_].lang;
            _loc6_.defaultSkin = app.assets.getTextureAsImage(_loc5_[_loc3_].icon);
            _loc6_.addEventListener("triggered",onLangClicked);
            this.langsSprite.addChild(_loc6_);
            if(currentLang == _loc5_[_loc3_]["lang"])
            {
               _loc1_ = app.assets.getTextureAsImage("icon_tick");
               _loc1_.width = 23 * app.config.stageScaleY;
               _loc1_.height = 19 * app.config.stageScaleY;
               this.langsSprite.addChild(_loc1_);
               _loc1_.alignPivot("right","bottom");
               _loc1_.x = _loc6_.x + _loc6_.width;
               _loc1_.y = _loc6_.y + _loc6_.height;
            }
            _loc2_ += _loc6_.width + 25 * app.config.stageScaleX;
            _loc3_++;
         }
         this.addChild(this.langsSprite);
         this.langsSprite.alignPivot("center","top");
         this.langsSprite.x = app.config.stageWidth * 0.5;
      }
      
      private function onLangClicked(param1:Event) : void
      {
         var _loc2_:Button = Button(param1.currentTarget);
         chosenLang = _loc2_.name;
         app.showPopup(app.langModel.getLang("restart_reset_warning"),"choice",onChoiceConfirmedFinish);
      }
      
      private function onChoiceConfirmedFinish(param1:Boolean) : void
      {
         if(!param1)
         {
            return;
         }
         app.settingsModel.switchLanguage(chosenLang);
         app.settingsModel.saveEvent({
            "kind":"language_choice_menu",
            "language":chosenLang
         });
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

