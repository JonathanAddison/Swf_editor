package de.sponsorads.thesign.view.pages
{
   import de.sponsorads.thesign.view.MainView;
   import de.sponsorads.thesign.view.components.LanguageChoiceOption;
   import de.sponsorads.thesign.view.components.Loading;
   import feathers.controls.Button;
   import feathers.controls.Label;
   import feathers.controls.text.BitmapFontTextRenderer;
   import feathers.core.ITextRenderer;
   import feathers.text.BitmapFontTextFormat;
   import flash.utils.setTimeout;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   
   public class LanguageChoice extends MainView
   {
      
      private var langToken:Array;
      
      private var bg:Image;
      
      private var headerSprite:Sprite;
      
      private var headerBg:Image;
      
      private var headerText:Label;
      
      private var choiceSprite:Sprite;
      
      private var languageChoiceGerman:LanguageChoiceOption;
      
      private var languageChoiceEnglish:LanguageChoiceOption;
      
      private var languageChoiceFrench:LanguageChoiceOption;
      
      private var languageChoiceSpanish:LanguageChoiceOption;
      
      private var choiceBtn:Button;
      
      private var loading:Loading;
      
      public function LanguageChoice()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         var supportedLangs:Array;
         var i:int;
         var event:Event = param1;
         this.removeEventListener("addedToStage",onAddedToStage);
         supportedLangs = app.settingsModel.getSupportedLanguages();
         this.langToken = [];
         i = 0;
         while(i < supportedLangs.length)
         {
            langToken.push(supportedLangs[i]["lang"]);
            i = i + 1;
         }
         bg = app.assets.getTextureAsImage("bg_chat");
         addChild(bg);
         bg.alignPivot("center","top");
         if(bg.width < app.config.stageWidth)
         {
            bg.height += app.config.stageWidth - bg.width;
            bg.width = app.config.stageWidth;
         }
         if(bg.height < app.config.stageHeight)
         {
            bg.width += app.config.stageHeight - bg.height;
            bg.height = app.config.stageHeight;
         }
         bg.x = app.config.stageWidth * 0.5;
         bg.y = 0;
         headerSprite = new Sprite();
         headerSprite.x = 0;
         headerSprite.y = 60 * app.config.stageScaleY;
         addChild(headerSprite);
         headerBg = app.assets.getTextureAsImage("trans_white");
         headerBg.x = 0;
         headerBg.y = 0;
         headerBg.width = app.config.stageWidth;
         headerBg.height = 60 * app.config.stageScaleY;
         headerBg.alpha = 0.5;
         headerSprite.addChild(headerBg);
         headerText = new Label();
         headerText.width = app.config.stageWidth;
         headerText.x = 0;
         headerText.y = 13 * app.config.stageScaleY;
         headerText.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         headerText.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",36 * app.config.stageScaleY,0,"center",7);
         headerText.textRendererProperties.wordWrap = true;
         headerText.text = "SELECT A LANGUAGE";
         headerText.touchable = false;
         headerSprite.addChild(headerText);
         choiceSprite = new Sprite();
         choiceSprite.x = 0;
         choiceSprite.y = headerSprite.y + headerSprite.height + 20 * app.config.stageScaleY;
         addChild(choiceSprite);
         choiceBtn = new Button();
         choiceBtn.width = 140 * app.config.stageScaleY;
         choiceBtn.height = 140 * app.config.stageScaleY;
         choiceBtn.name = "3";
         choiceBtn.defaultSkin = app.assets.getTextureAsImage("flag_choice_btn_ok");
         choiceBtn.addEventListener("triggered",onChoiceConfirmed);
         addChild(choiceBtn);
         choiceBtn.visible = false;
         setupOptions();
         choiceBtn.alignPivot("center","top");
         choiceBtn.x = app.config.stageWidth * 0.5;
         choiceBtn.y = choiceSprite.y + choiceSprite.height + 20 * app.config.stageScaleY;
         loading = new Loading(0,0,0.5 * app.config.stageScaleY);
         addChild(loading);
         loading.alignPivot("center","top");
         loading.x = app.config.stageWidth * 0.5;
         loading.y = choiceBtn.y;
         loading.visible = false;
      }
      
      private function onChoiceConfirmed(param1:Event) : void
      {
         var languageChoice:String;
         var evt:Event = param1;
         choiceBtn.visible = false;
         loading.visible = true;
         loading.startLoading("white");
         languageChoice = "";
         if(languageChoiceGerman != null && languageChoiceGerman.selected)
         {
            languageChoice = "de";
         }
         else if(languageChoiceEnglish != null && languageChoiceEnglish.selected)
         {
            languageChoice = "en";
         }
         else if(languageChoiceFrench != null && languageChoiceFrench.selected)
         {
            languageChoice = "fr";
         }
         else if(languageChoiceSpanish != null && languageChoiceSpanish.selected)
         {
            languageChoice = "es";
         }
         app.settingsModel.saveEvent({
            "kind":"language_choice_init",
            "language":languageChoice
         });
         app.settingsModel.setLanguage(languageChoice);
         setTimeout(function():void
         {
            app.reloadFiles(function():void
            {
               app.langModel.reloadEntries(closeLanguageChoice);
            });
         },700);
      }
      
      private function closeLanguageChoice() : void
      {
         app.checkLanguageFinished();
      }
      
      private function setupOptions() : void
      {
         if(langToken.indexOf("de") >= 0)
         {
            languageChoiceGerman = new LanguageChoiceOption("de");
            languageChoiceGerman.addEventListener("touch",onOptionSelected);
            choiceSprite.addChild(languageChoiceGerman);
            languageChoiceGerman.alignPivot("center","top");
            languageChoiceGerman.x = app.config.stageWidth * 0.5;
            languageChoiceGerman.y = 0;
            if(app.config.device_lang == "de")
            {
               languageChoiceGerman.selected = true;
               choiceBtn.visible = true;
            }
         }
         if(langToken.indexOf("en") >= 0)
         {
            languageChoiceEnglish = new LanguageChoiceOption("en");
            languageChoiceEnglish.addEventListener("touch",onOptionSelected);
            choiceSprite.addChild(languageChoiceEnglish);
            languageChoiceEnglish.alignPivot("center","top");
            languageChoiceEnglish.x = app.config.stageWidth * 0.5;
            languageChoiceEnglish.y = languageChoiceGerman.y + languageChoiceGerman.height + 20 * app.config.stageScaleY;
            if(app.config.device_lang == "en")
            {
               languageChoiceEnglish.selected = true;
               choiceBtn.visible = true;
            }
         }
         if(langToken.indexOf("fr") >= 0)
         {
            languageChoiceFrench = new LanguageChoiceOption("fr");
            languageChoiceFrench.addEventListener("touch",onOptionSelected);
            choiceSprite.addChild(languageChoiceFrench);
            languageChoiceFrench.alignPivot("center","top");
            languageChoiceFrench.x = app.config.stageWidth * 0.5;
            languageChoiceFrench.y = languageChoiceEnglish.y + languageChoiceEnglish.height + 20 * app.config.stageScaleY;
            if(app.config.device_lang == "fr")
            {
               languageChoiceFrench.selected = true;
               choiceBtn.visible = true;
            }
         }
         if(langToken.indexOf("es") >= 0)
         {
            languageChoiceSpanish = new LanguageChoiceOption("es");
            languageChoiceSpanish.addEventListener("touch",onOptionSelected);
            choiceSprite.addChild(languageChoiceSpanish);
            languageChoiceSpanish.alignPivot("center","top");
            languageChoiceSpanish.x = app.config.stageWidth * 0.5;
            languageChoiceSpanish.y = languageChoiceFrench.y + languageChoiceFrench.height + 20 * app.config.stageScaleY;
            if(app.config.device_lang == "es")
            {
               languageChoiceSpanish.selected = true;
               choiceBtn.visible = true;
            }
         }
      }
      
      private function onOptionSelected(param1:TouchEvent) : void
      {
         var _loc2_:Touch = param1.getTouch(this);
         var _loc3_:LanguageChoiceOption = LanguageChoiceOption(param1.currentTarget);
         if(_loc2_ != null && _loc2_.phase == "ended")
         {
            _loc3_.selected = true;
            if(languageChoiceGerman != null && _loc3_ != languageChoiceGerman)
            {
               languageChoiceGerman.selected = false;
            }
            if(languageChoiceEnglish != null && _loc3_ != languageChoiceEnglish)
            {
               languageChoiceEnglish.selected = false;
            }
            if(languageChoiceFrench != null && _loc3_ != languageChoiceFrench)
            {
               languageChoiceFrench.selected = false;
            }
            if(languageChoiceSpanish != null && _loc3_ != languageChoiceSpanish)
            {
               languageChoiceSpanish.selected = false;
            }
            choiceBtn.visible = true;
         }
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         loading.stopLoading();
         loading = null;
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

