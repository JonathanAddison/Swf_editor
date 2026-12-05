package de.sponsorads.thesign.view.pages
{
   import com.greensock.TweenMax;
   import de.sponsorads.thesign.view.components.PageContent;
   import de.sponsorads.thesign.view.components.genderchoice.ChooseGender;
   import de.sponsorads.thesign.view.components.genderchoice.ChooseUsername;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   
   public class GenderChoice extends Page implements IPage
   {
      
      private var chooseGender:ChooseGender;
      
      private var chooseUsername:ChooseUsername;
      
      private var content:PageContent;
      
      private var indicatorSprite:Sprite;
      
      private var indicatorGender:Sprite;
      
      private var indicatorGenderOff:Image;
      
      private var indicatorGenderOn:Image;
      
      private var indicatorUsername:Sprite;
      
      private var indicatorUsernameOff:Image;
      
      private var indicatorUsernameOn:Image;
      
      private var chosenGender:String;
      
      private var chosenUsername:String;
      
      private var latestUsername:String;
      
      public function GenderChoice()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         content = new PageContent();
         content.x = 0;
         content.y = 0;
         addChild(content);
         content.setBg("bg_chat",false,true);
         chooseGender = new ChooseGender(onGenderChosen);
         chooseGender.x = 0;
         chooseGender.y = app.config.getSafeSpace();
         addChild(chooseGender);
         chooseUsername = new ChooseUsername(onUsernameChosen);
         chooseUsername.x = 0;
         chooseUsername.y = app.config.getSafeSpace();
         addChild(chooseUsername);
         chooseUsername.visible = false;
         latestUsername = String(app.settingsModel.getSetting("username"));
         setIndicators();
         this.visible = false;
      }
      
      private function setIndicators() : void
      {
         indicatorSprite = new Sprite();
         addChild(indicatorSprite);
         indicatorGender = new Sprite();
         indicatorGender.x = 0;
         indicatorGender.y = 0;
         indicatorSprite.addChild(indicatorGender);
         indicatorGenderOff = app.assets.getTextureAsImage("page_indicator_off");
         indicatorGenderOff.width = 24 * app.config.stageScaleY;
         indicatorGenderOff.height = 24 * app.config.stageScaleY;
         indicatorGenderOff.x = 0;
         indicatorGenderOff.y = 0;
         indicatorGender.addChild(indicatorGenderOff);
         indicatorGenderOn = app.assets.getTextureAsImage("page_indicator_on");
         indicatorGenderOn.width = 24 * app.config.stageScaleY;
         indicatorGenderOn.height = 24 * app.config.stageScaleY;
         indicatorGenderOn.x = 0;
         indicatorGenderOn.y = 0;
         indicatorGender.addChild(indicatorGenderOn);
         indicatorUsername = new Sprite();
         indicatorUsername.x = indicatorGender.x + indicatorGender.width + 20 * app.config.stageScaleY;
         indicatorUsername.y = 0;
         indicatorSprite.addChild(indicatorUsername);
         indicatorUsernameOff = app.assets.getTextureAsImage("page_indicator_off");
         indicatorUsernameOff.width = 24 * app.config.stageScaleY;
         indicatorUsernameOff.height = 24 * app.config.stageScaleY;
         indicatorUsernameOff.x = 0;
         indicatorUsernameOff.y = 0;
         indicatorUsername.addChild(indicatorUsernameOff);
         indicatorUsernameOn = app.assets.getTextureAsImage("page_indicator_on");
         indicatorUsernameOn.width = 24 * app.config.stageScaleY;
         indicatorUsernameOn.height = 24 * app.config.stageScaleY;
         indicatorUsernameOn.x = 0;
         indicatorUsernameOn.y = 0;
         indicatorUsername.addChild(indicatorUsernameOn);
         indicatorSprite.alignPivot("center","bottom");
         indicatorSprite.x = app.config.stageWidth * 0.5;
         indicatorSprite.y = app.config.stageHeight - 50 * app.config.stageScaleY;
         indicatorGender.addEventListener("touch",onGotoGender);
         indicatorUsername.addEventListener("touch",onGotoUsername);
      }
      
      private function onGotoUsername(evt:TouchEvent) : void
      {
         var touch:Touch = evt.getTouch(this);
         var target:Sprite = Sprite(evt.currentTarget);
         if(touch != null && touch.phase == "ended")
         {
            gotoUsername();
         }
      }
      
      private function onGotoGender(evt:TouchEvent) : void
      {
         var touch:Touch = evt.getTouch(this);
         var target:Sprite = Sprite(evt.currentTarget);
         if(touch != null && touch.phase == "ended")
         {
            gotoGender();
         }
      }
      
      private function gotoGender() : void
      {
         indicatorGenderOff.visible = false;
         indicatorGenderOn.visible = true;
         indicatorUsernameOff.visible = true;
         indicatorUsernameOn.visible = false;
         TweenMax.killTweensOf(chooseGender);
         TweenMax.killTweensOf(chooseUsername);
         TweenMax.to(chooseGender,0.4,{"x":0});
         TweenMax.to(chooseUsername,0.4,{
            "x":app.config.stageWidth,
            "onComplete":function():void
            {
               chooseUsername.visible = false;
            }
         });
         chooseGender.visible = true;
      }
      
      private function gotoUsername() : void
      {
         indicatorGenderOff.visible = true;
         indicatorGenderOn.visible = false;
         indicatorUsernameOff.visible = false;
         indicatorUsernameOn.visible = true;
         TweenMax.killTweensOf(chooseGender);
         TweenMax.killTweensOf(chooseUsername);
         TweenMax.to(chooseUsername,0.4,{"x":0});
         TweenMax.to(chooseGender,0.4,{
            "x":app.config.stageWidth * -1,
            "onComplete":function():void
            {
               chooseGender.visible = false;
               chooseUsername.setInputFocus();
            }
         });
         chooseUsername.visible = true;
      }
      
      private function onGenderChosen(gender:String) : void
      {
         chosenGender = gender;
         gotoUsername();
      }
      
      private function onUsernameChosen(username:String) : void
      {
         chosenUsername = username;
         if(!chosenGender || chosenGender == "")
         {
            gotoGender();
         }
         else
         {
            finishChoices();
         }
      }
      
      private function finishChoices() : void
      {
         var startChapter:int = 0;
         var startNode:int = 0;
         var variable:Object = app.variablesModel.getVariableByName("geschlecht");
         if(variable != null)
         {
            variable.value = chosenGender;
            variable.value_default = chosenGender;
            app.variablesModel.saveVariable(variable);
         }
         chosenUsername = chosenUsername.toLowerCase();
         chosenUsername = chosenUsername.charAt(0).toUpperCase() + chosenUsername.slice(1);
         app.settingsModel.setSetting("username",chosenUsername);
         app.settingsModel.setSetting("genderchoice",1);
         if(latestUsername == null || latestUsername == "null" || latestUsername == "")
         {
            latestUsername = "%username%";
         }
         if(!app.contentImported)
         {
            app.settingsModel.setSetting("current_day",1);
            startChapter = chosenGender == "male" ? 10 : 20;
            startNode = chosenGender == "male" ? 1451 : 1546;
            app.nodesModel.setStartpoint(startChapter,startNode);
         }
         app.langModel.setUsername(latestUsername,chosenUsername,finishChoicesFinished);
      }
      
      private function finishChoicesFinished(data:Object = null) : void
      {
         app.containerPage.reloadContactList();
         app.loadFirstPage();
      }
      
      override public function show(animation:String = "none") : void
      {
         this.removeEventListener("hideIsFinished",hideFinished);
         gotoGender();
         super.show(animation);
      }
      
      override public function hide(direction:String = "none") : void
      {
         this.addEventListener("hideIsFinished",hideFinished);
         super.hide(direction);
      }
      
      private function hideFinished(evt:Event) : void
      {
         this.removeEventListener("hideIsFinished",hideFinished);
         this.visible = false;
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         indicatorGender.removeEventListener("touch",onGotoUsername);
         indicatorUsername.removeEventListener("touch",onGotoGender);
         chooseGender = null;
         chooseUsername = null;
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

