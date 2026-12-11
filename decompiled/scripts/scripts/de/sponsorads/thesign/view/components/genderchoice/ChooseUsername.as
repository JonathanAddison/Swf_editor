package de.sponsorads.thesign.view.components.genderchoice
{
   import de.sponsorads.thesign.view.MainView;
   import de.sponsorads.thesign.view.components.Loading;
   import feathers.controls.Button;
   import feathers.controls.Label;
   import feathers.controls.TextInput;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   import starling.text.TextFormat;
   
   public class ChooseUsername extends MainView
   {
      
      private var titleLabel:Label;
      
      private var usernameTitle:Label;
      
      private var usernameDesc:Label;
      
      private var inputSprite:Sprite;
      
      private var inputBg:Image;
      
      private var inputUsername:TextInput;
      
      private var submitBtn:Button;
      
      private var submitLoading:Loading;
      
      private var cb:Function;
      
      public function ChooseUsername(param1:Function)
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
         inputSprite = new Sprite();
         addChild(inputSprite);
         inputBg = app.assets.getTextureAsImage("username_input_bg");
         inputBg.width = 500 * app.config.stageScaleY;
         inputBg.height = 110 * app.config.stageScaleY;
         inputBg.x = 0;
         inputBg.y = 0;
         inputSprite.addChild(inputBg);
         inputUsername = new TextInput();
         inputUsername.width = inputBg.width;
         inputUsername.x = 0;
         inputUsername.y = 0;
         inputUsername.height = inputBg.height;
         inputUsername.maxChars = 20;
         inputUsername.fontStyles = new TextFormat("Arial",52 * app.config.stageScaleY,16777215);
         inputSprite.addChild(inputUsername);
         inputUsername.addEventListener("enter",onEnterClicked);
         inputSprite.alignPivot("center","top");
         inputSprite.x = app.config.stageWidth * 0.5;
         inputSprite.y = titleLabel.y + titleLabel.height + 200 * app.config.stageScaleY;
         usernameTitle = new Label();
         usernameTitle.width = app.config.stageWidth;
         usernameTitle.x = 0;
         usernameTitle.y = inputSprite.y + inputSprite.height + 150 * app.config.stageScaleY;
         usernameTitle.text = app.langModel.getLang("Dein Vorname");
         usernameTitle.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",53 * app.config.stageScaleY,14540766,"center",-4);
         usernameTitle.textRendererProperties.wordWrap = false;
         usernameTitle.touchable = false;
         addChild(usernameTitle);
         usernameTitle.validate();
         usernameDesc = new Label();
         usernameDesc.width = app.config.stageWidth - 120 * app.config.stageScaleY;
         usernameDesc.x = 30 * app.config.stageScaleY;
         usernameDesc.y = usernameTitle.y + 90 * app.config.stageScaleY;
         usernameDesc.text = app.langModel.getLang("usernamechoice_desc");
         usernameDesc.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",30 * app.config.stageScaleY,14540766,"left",8);
         usernameDesc.textRendererProperties.wordWrap = true;
         usernameDesc.touchable = false;
         addChild(usernameDesc);
         submitBtn = new Button();
         submitBtn.width = 300 * app.config.stageScaleY;
         submitBtn.height = 97 * app.config.stageScaleY;
         submitBtn.name = "confirm";
         submitBtn.defaultSkin = app.assets.getTextureAsImage("button_genderconfirm_bg");
         submitBtn.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32 * app.config.stageScaleY,13348069,"center");
         submitBtn.defaultLabelProperties.wordWrap = false;
         submitBtn.label = app.langModel.getLang("fertig");
         submitBtn.addEventListener("triggered",onSubmit);
         addChild(submitBtn);
         submitBtn.alignPivot("center","bottom");
         submitBtn.x = app.config.stageWidth * 0.5;
         submitBtn.y = app.config.stageHeight - 150 * app.config.stageScaleY;
         submitLoading = new Loading(0,0,0.6);
         addChild(submitLoading);
         submitLoading.alignPivot("center","bottom");
         submitLoading.x = submitBtn.x;
         submitLoading.y = submitBtn.y;
         var _loc2_:String = String(app.settingsModel.getSetting("username"));
         if(_loc2_ != null && _loc2_ != "null" && _loc2_ != "")
         {
            inputUsername.text = _loc2_;
         }
      }
      
      public function setInputFocus() : void
      {
         submitBtn.visible = true;
         submitLoading.visible = false;
         submitLoading.stopLoading();
      }
      
      private function onEnterClicked(param1:Event) : void
      {
         var _loc2_:TextInput = TextInput(param1.currentTarget);
         _loc2_.clearFocus();
      }
      
      private function onSubmit(param1:Event) : void
      {
         if(inputUsername.text == "")
         {
            app.showPopup(app.langModel.getLang("Benutzername eingeben"));
         }
         else if(!app.chatTypesModel.checkUsernameBlacklist(inputUsername.text))
         {
            app.showPopup(app.langModel.getLang("Benutzername nicht verfügbar"));
         }
         else
         {
            submitBtn.visible = false;
            submitLoading.visible = true;
            submitLoading.startLoading("white");
            if(cb != null)
            {
               cb(inputUsername.text);
            }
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

