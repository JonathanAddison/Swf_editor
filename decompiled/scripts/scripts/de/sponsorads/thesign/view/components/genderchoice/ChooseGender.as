package de.sponsorads.thesign.view.components.genderchoice
{
   import com.greensock.TweenMax;
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Button;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   
   public class ChooseGender extends MainView
   {
      
      private var titleLabel:Label;
      
      private var genderTitle:Label;
      
      private var genderDesc:Label;
      
      private var genderchoice:Sprite;
      
      private var genderchoice_male:Sprite;
      
      private var genderchoice_male_icon:Image;
      
      private var genderchoice_female:Sprite;
      
      private var genderchoice_female_icon:Image;
      
      private var genderchoice_border:Image;
      
      private var submitBtn:Button;
      
      private var currentChoice:String = "male";
      
      private var cb:Function;
      
      public function ChooseGender(param1:Function)
      {
         super();
         this.cb = param1;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         titleLabel = new Label();
         titleLabel.width = app.config.stageWidth;
         titleLabel.x = 0;
         titleLabel.y = 50 * app.config.stageScaleY;
         titleLabel.text = app.langModel.getLang("Erstelle dein Profil");
         titleLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",55 * app.config.stageScaleY,14540766,"center",-4);
         titleLabel.textRendererProperties.wordWrap = false;
         titleLabel.touchable = false;
         addChild(titleLabel);
         titleLabel.validate();
         setGenderchoice();
         genderTitle = new Label();
         genderTitle.width = app.config.stageWidth;
         genderTitle.x = 0;
         genderTitle.y = genderchoice.y + genderchoice.height + 50 * app.config.stageScaleY;
         genderTitle.text = "";
         genderTitle.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",53 * app.config.stageScaleY,14540766,"center",-4);
         genderTitle.textRendererProperties.wordWrap = false;
         genderTitle.touchable = false;
         addChild(genderTitle);
         genderTitle.validate();
         genderDesc = new Label();
         genderDesc.width = app.config.stageWidth - 120 * app.config.stageScaleY;
         genderDesc.x = 30 * app.config.stageScaleY;
         genderDesc.y = genderTitle.y + 90 * app.config.stageScaleY;
         genderDesc.text = app.langModel.getLang("genderchoice_desc");
         genderDesc.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",30 * app.config.stageScaleY,14540766,"left",8);
         genderDesc.textRendererProperties.wordWrap = true;
         genderDesc.touchable = false;
         addChild(genderDesc);
         submitBtn = new Button();
         submitBtn.width = 300 * app.config.stageScaleY;
         submitBtn.height = 97 * app.config.stageScaleY;
         submitBtn.name = "confirm";
         submitBtn.defaultSkin = app.assets.getTextureAsImage("button_genderconfirm_bg");
         submitBtn.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32 * app.config.stageScaleY,13348069,"center");
         submitBtn.defaultLabelProperties.wordWrap = false;
         submitBtn.label = app.langModel.getLang("weiter");
         submitBtn.addEventListener("triggered",onSubmit);
         addChild(submitBtn);
         submitBtn.alignPivot("center","bottom");
         submitBtn.x = app.config.stageWidth * 0.5;
         submitBtn.y = app.config.stageHeight - 150 * app.config.stageScaleY;
         var _loc2_:Object = app.variablesModel.getVariableByName("geschlecht");
         if(_loc2_ != null && _loc2_.value != null && _loc2_.value != "null" && _loc2_.value != "")
         {
            this.currentChoice = _loc2_.value;
         }
         selectGender(this.currentChoice);
      }
      
      private function setGenderchoice() : void
      {
         if(genderchoice == null)
         {
            genderchoice = new Sprite();
            addChild(genderchoice);
            genderchoice_male = new Sprite();
            genderchoice.addChild(genderchoice_male);
            genderchoice_female = new Sprite();
            genderchoice.addChild(genderchoice_female);
            genderchoice_female_icon = app.assets.getTextureAsImage("gender_female");
            genderchoice_female_icon.width = 299 * app.config.stageScaleY;
            genderchoice_female_icon.height = 329 * app.config.stageScaleY;
            genderchoice_female.addChild(genderchoice_female_icon);
            genderchoice_male_icon = app.assets.getTextureAsImage("gender_male");
            genderchoice_male_icon.width = 299 * app.config.stageScaleY;
            genderchoice_male_icon.height = 329 * app.config.stageScaleY;
            genderchoice_male.addChild(genderchoice_male_icon);
            genderchoice_border = app.assets.getTextureAsImage("choice_border");
            genderchoice_border.width = 299 * app.config.stageScaleY;
            genderchoice_border.height = 329 * app.config.stageScaleY;
            genderchoice.addChild(genderchoice_border);
            genderchoice_border.touchable = false;
            genderchoice_female.addEventListener("touch",onFemaleSelected);
            genderchoice_male.addEventListener("touch",onMaleSelected);
            genderchoice_male.x = 15 * app.config.stageScaleY;
            genderchoice_male.y = 0;
            genderchoice_female.x = genderchoice_male.x + genderchoice_male.width + 5 * app.config.stageScaleY;
            genderchoice_female.y = 0;
            genderchoice.alignPivot("center","top");
            genderchoice.x = app.config.stageWidth * 0.5;
            genderchoice.y = titleLabel.y + 150 * app.config.stageScaleY;
            genderchoice_border.x = genderchoice_male.x;
            genderchoice_border.y = 0;
         }
      }
      
      private function setGenderText() : void
      {
         var _loc1_:String = "";
         if(currentChoice == "male")
         {
            _loc1_ = app.langModel.getLang("genderchoice_male_desc");
         }
         else
         {
            _loc1_ = app.langModel.getLang("genderchoice_female_desc");
         }
         genderTitle.text = _loc1_;
      }
      
      private function onFemaleSelected(param1:TouchEvent) : void
      {
         var _loc2_:Touch = param1.getTouch(this);
         var _loc3_:Sprite = Sprite(param1.currentTarget);
         if(_loc2_ != null && _loc2_.phase == "ended")
         {
            selectGender("female");
         }
      }
      
      private function onMaleSelected(param1:TouchEvent) : void
      {
         var _loc2_:Touch = param1.getTouch(this);
         var _loc3_:Sprite = Sprite(param1.currentTarget);
         if(_loc2_ != null && _loc2_.phase == "ended")
         {
            selectGender("male");
         }
      }
      
      private function selectGender(param1:String) : void
      {
         if(param1 == "male")
         {
            this.currentChoice = "male";
            TweenMax.killTweensOf(genderchoice_border);
            TweenMax.to(genderchoice_border,0.3,{"x":genderchoice_male.x});
            setGenderText();
         }
         else
         {
            this.currentChoice = "female";
            TweenMax.killTweensOf(genderchoice_border);
            TweenMax.to(genderchoice_border,0.3,{"x":genderchoice_female.x});
            setGenderText();
         }
      }
      
      private function onSubmit(param1:Event) : void
      {
         if(cb != null)
         {
            cb(this.currentChoice);
         }
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         if(genderchoice_female != null)
         {
            genderchoice_female.removeEventListener("touch",onFemaleSelected);
         }
         if(genderchoice_male != null)
         {
            genderchoice_male.removeEventListener("touch",onMaleSelected);
         }
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

