package de.sponsorads.thesign.view.pages
{
   import de.sponsorads.thesign.view.components.PageContent;
   import de.sponsorads.thesign.view.components.userprofile.PushsettingButton;
   import de.sponsorads.thesign.view.components.userprofile.TextspeedButton;
   import feathers.controls.Label;
   import feathers.controls.ScrollBar;
   import feathers.controls.ScrollContainer;
   import feathers.controls.TextInput;
   import feathers.controls.text.BitmapFontTextRenderer;
   import feathers.controls.text.TextFieldTextRenderer;
   import feathers.core.ITextRenderer;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   import starling.text.TextFormat;
   
   public class UserProfile extends Page implements IPage
   {
      
      private var smileyChocies:Object = {
         "female":["smiley5","smiley17","smiley18","smiley23","smiley71","smiley31","smiley33","smiley41","smiley98","smiley124","smiley125","smiley117","smiley92","smiley79","smiley80"],
         "male":["smiley5","smiley60","smiley18","smiley23","smiley25","smiley31","smiley33","smiley44","smiley32","smiley124","smiley125","smiley122","smiley92","smiley79","smiley80"]
      };
      
      private var content:PageContent;
      
      private var scrollimage:Image;
      
      public var scrollContainer:ScrollContainer;
      
      private var maxHeight:Number = 0;
      
      private var titleSprite:Sprite;
      
      private var titleBg:Image;
      
      private var titleLabel:Label;
      
      private var soundSprite:Sprite;
      
      private var soundBg:Image;
      
      private var soundLabel:Label;
      
      private var soundBtn:PushsettingButton;
      
      private var pushSprite:Sprite;
      
      private var pushBg:Image;
      
      private var pushLabel:Label;
      
      private var pushBtn:PushsettingButton;
      
      private var textspeedSprite:Sprite;
      
      private var textspeedButtonSprite:Sprite;
      
      private var textspeedBg:Image;
      
      private var textspeedLabel:Label;
      
      private var writingspeedButton1:TextspeedButton;
      
      private var writingspeedButton2:TextspeedButton;
      
      private var writingspeedButton3:TextspeedButton;
      
      private var infotitleSprite:Sprite;
      
      private var infotitleIcon:Image;
      
      private var infotitleLabel1:Label;
      
      private var infotitleLabel2:Label;
      
      private var infostatusSprite:Sprite;
      
      private var infostatusBg:Image;
      
      private var infostatusIcon:Image;
      
      private var infostatusLabel:Label;
      
      private var infostatusInput:TextInput;
      
      private var infofilmSprite:Sprite;
      
      private var infofilmBg:Image;
      
      private var infofilmIcon:Image;
      
      private var infofilmLabel:Label;
      
      private var infofilmInput:TextInput;
      
      private var infomusikSprite:Sprite;
      
      private var infomusikBg:Image;
      
      private var infomusikIcon:Image;
      
      private var infomusikLabel:Label;
      
      private var infomusikInput:TextInput;
      
      private var stimmungSprite:Sprite;
      
      private var stimmungIcon:Image;
      
      private var stimmungLabel:Label;
      
      private var stimmungCurrent:Image;
      
      private var stimmungen:Sprite;
      
      public function UserProfile()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         var username:Object;
         var soundSetting:int;
         var pushSetting:String;
         var inputBg:Image;
         var statusVar:Object;
         var filmVar:Object;
         var musikVar:Object;
         var event:Event = param1;
         this.removeEventListener("addedToStage",onAddedToStage);
         content = new PageContent();
         content.x = 0;
         content.y = -22 * app.config.stageScaleY;
         addChild(content);
         scrollimage = app.assets.getTextureAsImage("scrollbar");
         scrollimage.width = 7 * app.config.stageScaleX;
         scrollimage.height = 169 * app.config.stageScaleY;
         scrollContainer = new ScrollContainer();
         scrollContainer.isChildFocusEnabled = true;
         scrollContainer.decelerationRate = 0.99;
         scrollContainer.hasElasticEdges = true;
         scrollContainer.minimumDragDistance = 0.34;
         scrollContainer.minimumPageThrowVelocity = 3;
         scrollContainer.throwElasticity = 0.05;
         scrollContainer.width = app.config.stageWidth - 3;
         scrollContainer.x = 0;
         scrollContainer.y = -(19 * app.config.stageScaleY);
         scrollContainer.horizontalScrollPolicy = "off";
         scrollContainer.verticalScrollPolicy = "on";
         scrollContainer.verticalScrollBarFactory = function():ScrollBar
         {
            var _loc1_:ScrollBar = new ScrollBar();
            _loc1_.direction = "vertical";
            _loc1_.trackLayoutMode = "single";
            _loc1_.thumbProperties.defaultSkin = scrollimage;
            _loc1_.thumbProperties.downSkin = scrollimage;
            _loc1_.thumbProperties.height = scrollimage.height;
            return _loc1_;
         };
         content.addChild(scrollContainer);
         username = String(app.settingsModel.getSetting("username"));
         titleSprite = new Sprite();
         titleSprite.y = 20 * app.config.stageScaleY;
         scrollContainer.addChild(titleSprite);
         titleBg = app.assets.getTextureAsImage("trans_white");
         titleBg.width = app.config.stageWidth;
         titleBg.height = 75 * app.config.stageScaleY;
         titleBg.x = 0;
         titleBg.y = 0;
         titleBg.color = 1842206;
         titleSprite.addChild(titleBg);
         titleLabel = new Label();
         titleLabel.width = app.config.stageWidth;
         titleLabel.x = 20 * app.config.stageScaleY;
         titleLabel.y = 25 * app.config.stageScaleY;
         titleLabel.text = app.langModel.getLang("user_profile_title").replace("%s",username);
         titleLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         titleLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32 * app.config.stageScaleY,16777215,"left");
         titleLabel.textRendererProperties.wordWrap = false;
         titleSprite.addChild(titleLabel);
         soundSprite = new Sprite();
         soundSprite.y = titleSprite.y + titleSprite.height + 50 * app.config.stageScaleY;
         scrollContainer.addChild(soundSprite);
         soundBg = app.assets.getTextureAsImage("trans_white");
         soundBg.width = app.config.stageWidth;
         soundBg.height = 60 * app.config.stageScaleY;
         soundBg.x = 0;
         soundBg.y = 0;
         soundBg.color = 1842206;
         soundSprite.addChild(soundBg);
         soundLabel = new Label();
         soundLabel.width = app.config.stageWidth;
         soundLabel.x = 20 * app.config.stageScaleY;
         soundLabel.y = 15 * app.config.stageScaleY;
         soundLabel.text = app.langModel.getLang("Ton");
         soundLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         soundLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",26 * app.config.stageScaleY,16777215,"left");
         soundLabel.textRendererProperties.wordWrap = false;
         soundSprite.addChild(soundLabel);
         soundSetting = int(app.settingsModel.getSetting("sound"));
         soundBtn = new PushsettingButton();
         soundBtn.width = 60 * app.config.stageScaleY;
         soundSprite.addChild(soundBtn);
         soundBtn.addEventListener("touch",onSoundChange);
         soundBtn.alignPivot("right","center");
         soundBtn.x = app.config.stageWidth - 75 * app.config.stageScaleY;
         soundBtn.y = soundBg.height * 0.5;
         soundBtn.setActive(soundSetting == 1);
         pushSprite = new Sprite();
         pushSprite.y = soundSprite.y + soundSprite.height + 10 * app.config.stageScaleY;
         scrollContainer.addChild(pushSprite);
         pushBg = app.assets.getTextureAsImage("trans_white");
         pushBg.width = app.config.stageWidth;
         pushBg.height = 60 * app.config.stageScaleY;
         pushBg.x = 0;
         pushBg.y = 0;
         pushBg.color = 1842206;
         pushSprite.addChild(pushBg);
         pushLabel = new Label();
         pushLabel.width = app.config.stageWidth;
         pushLabel.x = 20 * app.config.stageScaleY;
         pushLabel.y = 15 * app.config.stageScaleY;
         pushLabel.text = app.langModel.getLang("Push-Nachrichten");
         pushLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         pushLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",26 * app.config.stageScaleY,16777215,"left");
         pushLabel.textRendererProperties.wordWrap = false;
         pushSprite.addChild(pushLabel);
         pushSetting = String(app.settingsModel.getSetting("push_auth"));
         pushBtn = new PushsettingButton();
         pushBtn.width = 60 * app.config.stageScaleY;
         pushSprite.addChild(pushBtn);
         pushBtn.addEventListener("touch",onPushChange);
         pushBtn.alignPivot("right","center");
         pushBtn.x = app.config.stageWidth - 75 * app.config.stageScaleY;
         pushBtn.y = pushBg.height * 0.5;
         pushBtn.setActive(pushSetting == "authorized");
         textspeedSprite = new Sprite();
         textspeedSprite.y = pushSprite.y + pushSprite.height + 10 * app.config.stageScaleY;
         scrollContainer.addChild(textspeedSprite);
         textspeedBg = app.assets.getTextureAsImage("trans_white");
         textspeedBg.width = app.config.stageWidth;
         textspeedBg.height = 60 * app.config.stageScaleY;
         textspeedBg.x = 0;
         textspeedBg.y = 0;
         textspeedBg.color = 1842206;
         textspeedSprite.addChild(textspeedBg);
         textspeedLabel = new Label();
         textspeedLabel.width = app.config.stageWidth;
         textspeedLabel.x = 20 * app.config.stageScaleY;
         textspeedLabel.y = 15 * app.config.stageScaleY;
         textspeedLabel.text = app.langModel.getLang("Textgeschwindigkeit");
         textspeedLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         textspeedLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",26 * app.config.stageScaleY,16777215,"left");
         textspeedLabel.textRendererProperties.wordWrap = false;
         textspeedSprite.addChild(textspeedLabel);
         textspeedButtonSprite = new Sprite();
         textspeedSprite.addChild(textspeedButtonSprite);
         setupTextspeedButtons();
         infotitleSprite = new Sprite();
         infotitleSprite.y = textspeedSprite.y + textspeedSprite.height + 20 * app.config.stageScaleY;
         scrollContainer.addChild(infotitleSprite);
         infotitleIcon = app.assets.getTextureAsImage("payments_starbig");
         infotitleIcon.width = 48 * app.config.stageScaleY;
         infotitleIcon.height = 48 * app.config.stageScaleY;
         infotitleIcon.x = 5 * app.config.stageScaleY;
         infotitleIcon.y = 0;
         infotitleSprite.addChild(infotitleIcon);
         infotitleLabel1 = new Label();
         infotitleLabel1.width = app.config.stageWidth;
         infotitleLabel1.x = infotitleIcon.x + infotitleIcon.width + 20 * app.config.stageScaleY;
         infotitleLabel1.y = 10 * app.config.stageScaleY;
         infotitleLabel1.text = app.langModel.getLang("Infos über dich");
         infotitleLabel1.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         infotitleLabel1.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32 * app.config.stageScaleY,16777215,"left");
         infotitleLabel1.textRendererProperties.wordWrap = false;
         infotitleSprite.addChild(infotitleLabel1);
         infotitleLabel1.validate();
         infotitleLabel2 = new Label();
         infotitleLabel2.width = app.config.stageWidth;
         infotitleLabel2.x = infotitleLabel1.x + infotitleLabel1.width + 10 * app.config.stageScaleY;
         infotitleLabel2.y = 0;
         infotitleLabel2.text = app.langModel.getLang("(beeinflussen das Spiel)");
         infotitleLabel2.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         infotitleLabel2.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",24 * app.config.stageScaleY,16777215,"left");
         infotitleLabel2.textRendererProperties.wordWrap = false;
         infotitleSprite.addChild(infotitleLabel2);
         infostatusSprite = new Sprite();
         infostatusSprite.y = infotitleSprite.y + infotitleSprite.height + 20 * app.config.stageScaleY;
         scrollContainer.addChild(infostatusSprite);
         infostatusBg = app.assets.getTextureAsImage("trans_white");
         infostatusBg.width = app.config.stageWidth;
         infostatusBg.height = 70 * app.config.stageScaleY;
         infostatusBg.x = 0;
         infostatusBg.y = 0;
         infostatusBg.color = 1842206;
         infostatusSprite.addChild(infostatusBg);
         infostatusIcon = app.assets.getTextureAsImage("icon_status");
         infostatusIcon.width = 42 * app.config.stageScaleY;
         infostatusIcon.height = 42 * app.config.stageScaleY;
         infostatusIcon.x = 15 * app.config.stageScaleY;
         infostatusIcon.y = 15 * app.config.stageScaleY;
         infostatusSprite.addChild(infostatusIcon);
         infostatusLabel = new Label();
         infostatusLabel.x = infostatusIcon.x + infostatusIcon.width + 20 * app.config.stageScaleY;
         infostatusLabel.y = 22 * app.config.stageScaleY;
         infostatusLabel.text = app.langModel.getLang("Status");
         infostatusLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         infostatusLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",28 * app.config.stageScaleY,16777215,"left");
         infostatusLabel.textRendererProperties.wordWrap = false;
         infostatusSprite.addChild(infostatusLabel);
         infostatusLabel.validate();
         inputBg = app.assets.getTextureAsImage("userprofile_textinput_bg");
         statusVar = app.variablesModel.getVariableByName("user_status");
         infostatusInput = new TextInput();
         infostatusInput.width = 450 * app.config.stageScaleY;
         infostatusInput.height = 50 * app.config.stageScaleY;
         infostatusInput.x = infostatusLabel.x + infostatusLabel.width + 20 * app.config.stageScaleY;
         infostatusInput.y = 10 * app.config.stageScaleY;
         infostatusInput.maxChars = 200;
         infostatusInput.paddingLeft = 10 * app.config.stageScaleY;
         infostatusInput.paddingRight = 10 * app.config.stageScaleY;
         infostatusInput.fontStyles = new TextFormat("Arial",32 * app.config.stageScaleY,16777215,"left");
         infostatusInput.promptFontStyles = new TextFormat("Arial",32 * app.config.stageScaleY,7500402,"left");
         infostatusInput.promptFactory = function():ITextRenderer
         {
            return new TextFieldTextRenderer();
         };
         infostatusInput.backgroundSkin = inputBg;
         infostatusInput.prompt = app.langModel.getLang("UserStatus");
         infostatusInput.text = statusVar.value;
         infostatusInput.verticalAlign = "middle";
         infostatusSprite.addChild(infostatusInput);
         infostatusInput.addEventListener("enter",onStatusEnterClicked);
         infostatusInput.addEventListener("focusOut",onStatusEnterClicked);
         infofilmSprite = new Sprite();
         infofilmSprite.y = infostatusSprite.y + infostatusSprite.height + 15 * app.config.stageScaleY;
         scrollContainer.addChild(infofilmSprite);
         infofilmBg = app.assets.getTextureAsImage("trans_white");
         infofilmBg.width = app.config.stageWidth;
         infofilmBg.height = 70 * app.config.stageScaleY;
         infofilmBg.x = 0;
         infofilmBg.y = 0;
         infofilmBg.color = 1842206;
         infofilmSprite.addChild(infofilmBg);
         infofilmIcon = app.assets.getTextureAsImage("icon_film");
         infofilmIcon.width = 42 * app.config.stageScaleY;
         infofilmIcon.height = 42 * app.config.stageScaleY;
         infofilmIcon.x = 15 * app.config.stageScaleY;
         infofilmIcon.y = 15 * app.config.stageScaleY;
         infofilmSprite.addChild(infofilmIcon);
         infofilmLabel = new Label();
         infofilmLabel.width = app.config.stageWidth;
         infofilmLabel.x = infofilmIcon.x + infofilmIcon.width + 20 * app.config.stageScaleY;
         infofilmLabel.y = 22 * app.config.stageScaleY;
         infofilmLabel.text = app.langModel.getLang("Film");
         infofilmLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         infofilmLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",28 * app.config.stageScaleY,16777215,"left");
         infofilmLabel.textRendererProperties.wordWrap = false;
         infofilmSprite.addChild(infofilmLabel);
         inputBg = app.assets.getTextureAsImage("userprofile_textinput_bg");
         filmVar = app.variablesModel.getVariableByName("user_film");
         infofilmInput = new TextInput();
         infofilmInput.width = 450 * app.config.stageScaleY;
         infofilmInput.height = 50 * app.config.stageScaleY;
         infofilmInput.x = infostatusLabel.x + infostatusLabel.width + 20 * app.config.stageScaleY;
         infofilmInput.y = 10 * app.config.stageScaleY;
         infofilmInput.maxChars = 200;
         infofilmInput.paddingLeft = 10 * app.config.stageScaleY;
         infofilmInput.paddingRight = 10 * app.config.stageScaleY;
         infofilmInput.fontStyles = new TextFormat("Arial",32 * app.config.stageScaleY,16777215,"left");
         infofilmInput.promptFontStyles = new TextFormat("Arial",32 * app.config.stageScaleY,7500402,"left");
         infofilmInput.promptFactory = function():ITextRenderer
         {
            return new TextFieldTextRenderer();
         };
         infofilmInput.backgroundSkin = inputBg;
         infofilmInput.prompt = app.langModel.getLang("Lieblingsfilm");
         infofilmInput.text = filmVar.value;
         infofilmInput.verticalAlign = "middle";
         infofilmSprite.addChild(infofilmInput);
         infofilmInput.addEventListener("enter",onFilmEnterClicked);
         infofilmInput.addEventListener("focusOut",onFilmEnterClicked);
         infomusikSprite = new Sprite();
         infomusikSprite.y = infofilmSprite.y + infofilmSprite.height + 15 * app.config.stageScaleY;
         scrollContainer.addChild(infomusikSprite);
         infomusikBg = app.assets.getTextureAsImage("trans_white");
         infomusikBg.width = app.config.stageWidth;
         infomusikBg.height = 70 * app.config.stageScaleY;
         infomusikBg.x = 0;
         infomusikBg.y = 0;
         infomusikBg.color = 1842206;
         infomusikSprite.addChild(infomusikBg);
         infomusikIcon = app.assets.getTextureAsImage("icon_musik");
         infomusikIcon.width = 42 * app.config.stageScaleY;
         infomusikIcon.height = 42 * app.config.stageScaleY;
         infomusikIcon.x = 15 * app.config.stageScaleY;
         infomusikIcon.y = 15 * app.config.stageScaleY;
         infomusikSprite.addChild(infomusikIcon);
         infomusikLabel = new Label();
         infomusikLabel.width = app.config.stageWidth;
         infomusikLabel.x = infomusikIcon.x + infomusikIcon.width + 20 * app.config.stageScaleY;
         infomusikLabel.y = 22 * app.config.stageScaleY;
         infomusikLabel.text = app.langModel.getLang("Musik");
         infomusikLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         infomusikLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",28 * app.config.stageScaleY,16777215,"left");
         infomusikLabel.textRendererProperties.wordWrap = false;
         infomusikSprite.addChild(infomusikLabel);
         inputBg = app.assets.getTextureAsImage("userprofile_textinput_bg");
         musikVar = app.variablesModel.getVariableByName("user_musik");
         infomusikInput = new TextInput();
         infomusikInput.width = 450 * app.config.stageScaleY;
         infomusikInput.height = 50 * app.config.stageScaleY;
         infomusikInput.x = infostatusLabel.x + infostatusLabel.width + 20 * app.config.stageScaleY;
         infomusikInput.y = 10 * app.config.stageScaleY;
         infomusikInput.maxChars = 200;
         infomusikInput.paddingLeft = 10 * app.config.stageScaleY;
         infomusikInput.paddingRight = 10 * app.config.stageScaleY;
         infomusikInput.fontStyles = new TextFormat("Arial",32 * app.config.stageScaleY,16777215,"left");
         infomusikInput.promptFontStyles = new TextFormat("Arial",32 * app.config.stageScaleY,7500402,"left");
         infomusikInput.promptFactory = function():ITextRenderer
         {
            return new TextFieldTextRenderer();
         };
         infomusikInput.backgroundSkin = inputBg;
         infomusikInput.prompt = app.langModel.getLang("Lieblingsmusik");
         infomusikInput.text = musikVar.value;
         infomusikInput.verticalAlign = "middle";
         infomusikSprite.addChild(infomusikInput);
         infomusikInput.addEventListener("enter",onMusikEnterClicked);
         infomusikInput.addEventListener("focusOut",onMusikEnterClicked);
         stimmungSprite = new Sprite();
         stimmungSprite.y = infomusikSprite.y + infomusikSprite.height + 45 * app.config.stageScaleY;
         scrollContainer.addChild(stimmungSprite);
         stimmungIcon = app.assets.getTextureAsImage("payments_starbig");
         stimmungIcon.width = 48 * app.config.stageScaleY;
         stimmungIcon.height = 48 * app.config.stageScaleY;
         stimmungIcon.x = 5 * app.config.stageScaleY;
         stimmungIcon.y = 0;
         stimmungSprite.addChild(stimmungIcon);
         stimmungLabel = new Label();
         stimmungLabel.x = stimmungIcon.x + stimmungIcon.width + 20 * app.config.stageScaleY;
         stimmungLabel.y = 10 * app.config.stageScaleY;
         stimmungLabel.text = app.langModel.getLang("Deine Stimmung");
         stimmungLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         stimmungLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32 * app.config.stageScaleY,16777215,"left");
         stimmungLabel.textRendererProperties.wordWrap = false;
         stimmungSprite.addChild(stimmungLabel);
         stimmungLabel.validate();
         stimmungen = new Sprite();
         stimmungen.y = 80 * app.config.stageScaleY;
         stimmungSprite.addChild(stimmungen);
         setStimmungChoices();
         setStimmungCurrent();
         this.visible = false;
      }
      
      private function onStatusEnterClicked(param1:Event) : void
      {
         var _loc2_:Object = app.variablesModel.getVariableByName("user_status");
         _loc2_.value = infostatusInput.text;
         app.variablesModel.saveVariable(_loc2_);
         infostatusInput.clearFocus();
      }
      
      private function onFilmEnterClicked(param1:Event) : void
      {
         var _loc2_:Object = app.variablesModel.getVariableByName("user_film");
         _loc2_.value = infofilmInput.text;
         app.variablesModel.saveVariable(_loc2_);
         infofilmInput.clearFocus();
      }
      
      private function onMusikEnterClicked(param1:Event) : void
      {
         var _loc2_:Object = app.variablesModel.getVariableByName("user_musik");
         _loc2_.value = infomusikInput.text;
         app.variablesModel.saveVariable(_loc2_);
         infomusikInput.clearFocus();
      }
      
      private function setupTextspeedButtons() : void
      {
         var _loc2_:String = String(app.settingsModel.getSetting("writingspeed"));
         var _loc1_:Number = 0;
         writingspeedButton1 = new TextspeedButton("1");
         writingspeedButton1.name = "normal";
         writingspeedButton1.x = _loc1_;
         textspeedButtonSprite.addChild(writingspeedButton1);
         writingspeedButton1.setActive(_loc2_ == "normal");
         writingspeedButton1.addEventListener("touch",onWritingspeedChange);
         _loc1_ += writingspeedButton1.width + 10 * app.config.stageScaleY;
         writingspeedButton2 = new TextspeedButton("2");
         writingspeedButton2.name = "faster";
         writingspeedButton2.x = _loc1_;
         textspeedButtonSprite.addChild(writingspeedButton2);
         writingspeedButton2.setActive(_loc2_ == "faster");
         writingspeedButton2.addEventListener("touch",onWritingspeedChange);
         _loc1_ += writingspeedButton2.width + 10 * app.config.stageScaleY;
         writingspeedButton3 = new TextspeedButton("3");
         writingspeedButton3.name = "fastest";
         writingspeedButton3.x = _loc1_;
         textspeedButtonSprite.addChild(writingspeedButton3);
         writingspeedButton3.setActive(_loc2_ == "fastest");
         writingspeedButton3.addEventListener("touch",onWritingspeedChange);
         textspeedButtonSprite.alignPivot("right","top");
         textspeedButtonSprite.x = app.config.stageWidth - 20 * app.config.stageScaleY;
         textspeedButtonSprite.y = 10 * app.config.stageScaleY;
         setTextspeedButtonStates();
      }
      
      private function onPushChange(param1:TouchEvent) : void
      {
         var _loc2_:String = null;
         if(scrollContainer.isScrolling)
         {
            return;
         }
         var _loc3_:Touch = param1.getTouch(this);
         if(_loc3_ != null && _loc3_.phase == "ended")
         {
            _loc2_ = String(app.settingsModel.getSetting("push_auth"));
            if(_loc2_ == "authorized")
            {
               app.settingsModel.setSetting("push_auth","denied");
               pushBtn.setActive(false);
            }
            else
            {
               app.settingsModel.setSetting("push_auth","authorized");
               pushBtn.setActive(true);
            }
         }
      }
      
      private function onSoundChange(param1:TouchEvent) : void
      {
         var _loc3_:int = 0;
         if(scrollContainer.isScrolling)
         {
            return;
         }
         var _loc2_:Touch = param1.getTouch(this);
         if(_loc2_ != null && _loc2_.phase == "ended")
         {
            _loc3_ = int(app.settingsModel.getSetting("sound"));
            if(_loc3_ == 1)
            {
               app.settingsModel.setSetting("sound",0);
               soundBtn.setActive(false);
            }
            else
            {
               app.settingsModel.setSetting("sound",1);
               soundBtn.setActive(true);
            }
         }
      }
      
      private function setTextspeedButtonStates() : void
      {
         var _loc1_:String = String(app.settingsModel.getSetting("writingspeed"));
         writingspeedButton1.setActive(_loc1_ == "normal");
         writingspeedButton2.setActive(_loc1_ == "faster");
         writingspeedButton3.setActive(_loc1_ == "fastest");
      }
      
      private function onWritingspeedChange(param1:TouchEvent) : void
      {
         var _loc3_:TextspeedButton = null;
         if(scrollContainer.isScrolling)
         {
            return;
         }
         var _loc2_:Touch = param1.getTouch(this);
         if(_loc2_ != null && _loc2_.phase == "ended")
         {
            _loc3_ = TextspeedButton(param1.currentTarget);
            app.settingsModel.setSetting("writingspeed",_loc3_.name);
            setTextspeedButtonStates();
         }
      }
      
      private function onStimmungChange(param1:TouchEvent) : void
      {
         var _loc4_:Image = null;
         var _loc2_:Object = null;
         if(scrollContainer.isScrolling)
         {
            return;
         }
         var _loc3_:Touch = param1.getTouch(this);
         if(_loc3_ != null && _loc3_.phase == "ended")
         {
            _loc4_ = Image(param1.currentTarget);
            _loc2_ = app.variablesModel.getVariableByName("user_stimmung");
            _loc2_.value = _loc4_.name;
            app.variablesModel.saveVariable(_loc2_);
            setStimmungCurrent();
         }
      }
      
      private function setStimmungCurrent() : void
      {
         if(stimmungCurrent != null)
         {
            stimmungSprite.removeChild(stimmungCurrent);
         }
         var _loc1_:Object = app.variablesModel.getVariableByName("user_stimmung");
         if(!_loc1_ || !_loc1_.value)
         {
            return;
         }
         stimmungCurrent = app.assets.getTextureAsImage(_loc1_.value);
         stimmungCurrent.width = 90 * app.config.stageScaleY;
         stimmungCurrent.height = 90 * app.config.stageScaleY;
         stimmungCurrent.x = stimmungLabel.x + stimmungLabel.width + 15 * app.config.stageScaleY;
         stimmungCurrent.y = -20 * app.config.stageScaleY;
         stimmungSprite.addChild(stimmungCurrent);
      }
      
      private function setStimmungChoices() : void
      {
         var _loc5_:Array = null;
         var _loc6_:Image = null;
         var _loc4_:int = 0;
         var _loc1_:Object = app.variablesModel.getVariableByName("geschlecht");
         if(_loc1_ != null && smileyChocies[_loc1_.value] != null)
         {
            _loc5_ = smileyChocies[_loc1_.value];
         }
         else
         {
            _loc5_ = smileyChocies["male"];
         }
         var _loc2_:Number = 0;
         var _loc3_:Number = 0;
         _loc4_ = 0;
         while(_loc4_ < _loc5_.length)
         {
            _loc6_ = app.assets.getTextureAsImage(_loc5_[_loc4_]);
            _loc6_.name = _loc5_[_loc4_];
            _loc6_.width = 96 * app.config.stageScaleY;
            _loc6_.height = 96 * app.config.stageScaleY;
            _loc6_.x = _loc2_;
            _loc6_.y = _loc3_;
            stimmungen.addChild(_loc6_);
            _loc6_.addEventListener("touch",onStimmungChange);
            if((_loc4_ + 1) % 5 == 0)
            {
               _loc3_ += _loc6_.height + 5 * app.config.stageScaleY;
               _loc2_ = 0;
            }
            else
            {
               _loc2_ += _loc6_.width + 5 * app.config.stageScaleY;
            }
            _loc4_++;
         }
         stimmungen.alignPivot("center","top");
         stimmungen.x = app.config.stageWidth * 0.5;
      }
      
      private function updateContentHeight(param1:Event = null) : void
      {
         content.y = 0;
         scrollContainer.y = -(21 * app.config.stageScaleY);
         scrollContainer.height = this.maxHeight - scrollContainer.y;
         scrollContainer.validate();
      }
      
      public function setMaxHeight(param1:Number) : void
      {
         this.maxHeight = param1;
         this.updateContentHeight();
      }
      
      override public function show(param1:String = "none") : void
      {
         app.mediaModel.setAllRead();
         this.visible = true;
      }
      
      override public function hide(param1:String = "none") : void
      {
         this.visible = false;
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

