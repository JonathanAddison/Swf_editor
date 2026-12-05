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
      
      private function onAddedToStage(event:Event) : void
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
         var i:int = 0;
         var btn:Button = null;
         var img:Image = null;
         this.langsSprite = new Sprite();
         var supportedLangs:Array = app.settingsModel.getSupportedLanguages();
         if(supportedLangs.length <= 1)
         {
            return;
         }
         var x:int = 0;
         var y:int = 0;
         for(i = 0; i < supportedLangs.length; )
         {
            btn = new Button();
            btn.width = 64 * app.config.stageScaleY;
            btn.height = 64 * app.config.stageScaleY;
            btn.x = x;
            btn.y = y;
            btn.name = supportedLangs[i].lang;
            btn.defaultSkin = app.assets.getTextureAsImage(supportedLangs[i].icon);
            btn.addEventListener("triggered",onLangClicked);
            this.langsSprite.addChild(btn);
            if(currentLang == supportedLangs[i]["lang"])
            {
               img = app.assets.getTextureAsImage("icon_tick");
               img.width = 23 * app.config.stageScaleY;
               img.height = 19 * app.config.stageScaleY;
               this.langsSprite.addChild(img);
               img.alignPivot("right","bottom");
               img.x = btn.x + btn.width;
               img.y = btn.y + btn.height;
            }
            x += btn.width + 25 * app.config.stageScaleX;
            i++;
         }
         this.addChild(this.langsSprite);
         this.langsSprite.alignPivot("center","top");
         this.langsSprite.x = app.config.stageWidth * 0.5;
      }
      
      private function onLangClicked(evt:Event) : void
      {
         var btn:Button = Button(evt.currentTarget);
         chosenLang = btn.name;
         app.showPopup(app.langModel.getLang("restart_reset_warning"),"choice",onChoiceConfirmedFinish);
      }
      
      private function onChoiceConfirmedFinish(success:Boolean) : void
      {
         if(!success)
         {
            return;
         }
         app.settingsModel.switchLanguage(chosenLang);
         app.settingsModel.saveEvent({
            "kind":"language_choice_menu",
            "language":chosenLang
         });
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

