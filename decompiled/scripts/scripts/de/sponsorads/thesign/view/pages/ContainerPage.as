package de.sponsorads.thesign.view.pages
{
   import com.greensock.TweenMax;
   import de.sponsorads.thesign.view.components.PageContent;
   import de.sponsorads.thesign.view.components.header.ContactAddButton;
   import de.sponsorads.thesign.view.components.header.ContactCallButton;
   import de.sponsorads.thesign.view.components.header.CurrencyShow;
   import de.sponsorads.thesign.view.components.header.Header;
   import de.sponsorads.thesign.view.components.header.LifesShow;
   import de.sponsorads.thesign.view.components.header.Subheader;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import flash.utils.setTimeout;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class ContainerPage extends Page implements IPage
   {
      
      private var bg:Image;
      
      private var header:Header;
      
      public var subheader:Subheader;
      
      private var content:PageContent;
      
      private var contactAddBtn:ContactAddButton;
      
      private var contactCallBtn:ContactCallButton;
      
      private var headerTitle:Label;
      
      private var currencyShow:CurrencyShow;
      
      private var lifesShow:LifesShow;
      
      private var containerSprite:Sprite;
      
      public var contactList:ContactList;
      
      private var apps:Apps;
      
      private var profile:UserProfile;
      
      private var currentSelection:String = "";
      
      private var bgloader:Sprite;
      
      private var bgloadBg:Image;
      
      private var bgloadLabel:Label;
      
      private var maxHeight:Number = 0;
      
      public function ContainerPage()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         bg = app.assets.getTextureAsImage("bg_clear");
         bg.width = app.config.stageWidth;
         bg.height = app.config.stageHeight;
         bg.x = 0;
         bg.y = 0;
         bg.alpha = 0;
         addChild(bg);
         content = new PageContent();
         content.x = 0;
         content.y = 0;
         addChild(content);
         content.setBg("bg_clear",false,true);
         content.pageBg.setColor(0);
         header = new Header();
         header.x = 0;
         header.y = 0;
         addChild(header);
         contactAddBtn = new ContactAddButton();
         contactAddBtn.x = 20;
         contactAddBtn.y = header.safeSpace;
         header.addChild(contactAddBtn);
         contactCallBtn = new ContactCallButton();
         contactCallBtn.x = contactAddBtn.x + contactAddBtn.width + 5 * app.config.stageScaleY;
         contactCallBtn.y = header.safeSpace;
         header.addChild(contactCallBtn);
         app.addEventListener("contactCallUpdate",onContactCallChange);
         var call_number:String = String(app.settingsModel.getSetting("activationcode_call"));
         if(call_number != null && call_number != "" && call_number != "null")
         {
            contactCallBtn.visible = true;
         }
         else
         {
            contactCallBtn.visible = false;
         }
         lifesShow = new LifesShow();
         lifesShow.x = 20;
         lifesShow.y = header.safeSpace + 25 * app.config.stageScaleY;
         header.addChild(lifesShow);
         headerTitle = new Label();
         headerTitle.width = app.config.stageWidth;
         headerTitle.x = 0;
         headerTitle.y = header.safeSpace + 27 * app.config.stageScaleY;
         headerTitle.text = app.langModel.getLang("Chat");
         headerTitle.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Light",44 * app.config.stageScaleY,16777215,"center",-4);
         headerTitle.textRendererProperties.wordWrap = false;
         headerTitle.touchable = false;
         header.addChild(headerTitle);
         currencyShow = new CurrencyShow("right");
         header.addChild(currencyShow);
         currencyShow.alignPivot("right","top");
         currencyShow.x = app.config.stageWidth - 15 * app.config.stageScaleY;
         currencyShow.y = header.safeSpace;
         subheader = new Subheader();
         subheader.x = 0;
         if(header.safeSpace > 0)
         {
            subheader.y = header.y + header.height - 17 * app.config.stageScaleY;
         }
         else
         {
            subheader.y = header.y + header.height - 19 * app.config.stageScaleY;
         }
         addChild(subheader);
         containerSprite = new Sprite();
         containerSprite.x = 0;
         containerSprite.y = subheader.y + subheader.height;
         addChild(containerSprite);
         maxHeight = app.config.stageHeight - (subheader.y + subheader.height);
         contactList = new ContactList();
         contactList.x = 0;
         contactList.y = 0;
         containerSprite.addChild(contactList);
         contactList.setMaxHeight(maxHeight);
         this.visible = false;
         this.swapChildren(header,this.getChildAt(this.numChildren - 2));
         this.swapChildren(subheader,this.getChildAt(this.numChildren - 1));
      }
      
      public function reloadContactList() : void
      {
         if(contactList != null)
         {
            contactList.reload();
         }
      }
      
      private function onSubMenuClicked(evt:Event) : void
      {
         var name:String = String(evt.data);
         this.playSound();
         showSubPage(name);
      }
      
      private function prepareApps() : void
      {
         if(apps == null)
         {
            apps = new Apps();
            containerSprite.addChild(apps);
            apps.setMaxHeight(maxHeight);
         }
         apps.addEventListener("levelWasClicked",onLevelClicked);
      }
      
      private function prepareProfile() : void
      {
         if(profile == null)
         {
            profile = new UserProfile();
            containerSprite.addChild(profile);
            profile.setMaxHeight(maxHeight);
         }
      }
      
      public function showSubPage(name:String) : void
      {
         var currentPage:Page = null;
         var nextPage:Page = null;
         var call_number:String = null;
         var tut:Object = null;
         var pageDiection:String = "none";
         if(currentSelection != "" && name != currentSelection)
         {
            switch(currentSelection)
            {
               case "chats":
                  currentPage = contactList;
                  break;
               case "apps":
                  prepareApps();
                  currentPage = apps;
                  break;
               case "media":
                  prepareProfile();
                  currentPage = profile;
            }
         }
         switch(name)
         {
            case "chats":
               header.setBgColor(657930);
               if(int(app.tutorialsModel.getStatusByKind("first_chatcode")) == 1)
               {
                  app.showTutCircle("first_chatcode");
               }
               else if(int(app.tutorialsModel.getStatusByKind("first_call")) == 1)
               {
                  app.showTutCircle("first_call");
               }
               nextPage = contactList;
               if(currentSelection != "" && name != currentSelection)
               {
                  pageDiection = "left";
               }
               lifesShow.visible = false;
               contactAddBtn.visible = true;
               call_number = String(app.settingsModel.getSetting("activationcode_call"));
               if(call_number != null && call_number != "" && call_number != "null")
               {
                  contactCallBtn.visible = true;
               }
               else
               {
                  contactCallBtn.visible = false;
               }
               headerTitle.text = app.langModel.getLang("Chat");
               break;
            case "apps":
               prepareApps();
               header.setBgColor(657930);
               if(int(app.tutorialsModel.getStatusByKind("first_minigame")) == 1)
               {
                  tut = app.tutorialsModel.getTutorialByKind("first_minigame");
                  tut.status = 2;
                  app.hideTutCircle();
                  app.tutorialsModel.saveTutorial(tut,{"status":2});
               }
               else if(int(app.tutorialsModel.getStatusByKind("first_chatcode")) == 1)
               {
                  app.hideTutCircle();
               }
               else if(int(app.tutorialsModel.getStatusByKind("first_call")) == 1)
               {
                  app.hideTutCircle();
               }
               nextPage = apps;
               if(currentSelection != "" && name != currentSelection)
               {
                  if(currentSelection == "chats")
                  {
                     pageDiection = "right";
                  }
                  else
                  {
                     pageDiection = "left";
                  }
               }
               lifesShow.visible = true;
               contactAddBtn.visible = false;
               contactCallBtn.visible = false;
               headerTitle.text = app.langModel.getLang("Apps");
               break;
            case "media":
               prepareProfile();
               header.setBgColor(657930);
               if(int(app.tutorialsModel.getStatusByKind("first_chatcode")) == 1)
               {
                  app.showTutCircle("first_chatcode");
               }
               else if(int(app.tutorialsModel.getStatusByKind("first_call")) == 1)
               {
                  app.showTutCircle("first_call");
               }
               nextPage = profile;
               if(currentSelection != "" && name != currentSelection)
               {
                  pageDiection = "right";
               }
               lifesShow.visible = false;
               contactAddBtn.visible = true;
               call_number = String(app.settingsModel.getSetting("activationcode_call"));
               if(call_number != null && call_number != "" && call_number != "null")
               {
                  contactCallBtn.visible = true;
               }
               else
               {
                  contactCallBtn.visible = false;
               }
               headerTitle.text = app.langModel.getLang("Medien");
         }
         if(currentPage)
         {
            TweenMax.killTweensOf(currentPage);
         }
         TweenMax.killTweensOf(nextPage);
         nextPage.show();
         switch(pageDiection)
         {
            case "left":
               if(currentPage)
               {
                  TweenMax.fromTo(currentPage,0.2,{"x":0},{
                     "x":app.config.stageWidth * -1,
                     "onComplete":showSubPageFinished,
                     "onCompleteParams":[currentPage]
                  });
               }
               TweenMax.fromTo(nextPage,0.2,{"x":app.config.stageWidth},{"x":0});
               break;
            case "right":
               if(currentPage)
               {
                  TweenMax.fromTo(currentPage,0.2,{"x":0},{
                     "x":app.config.stageWidth,
                     "onComplete":showSubPageFinished,
                     "onCompleteParams":[currentPage]
                  });
               }
               TweenMax.fromTo(nextPage,0.2,{"x":app.config.stageWidth * -1},{"x":0});
               break;
            default:
               if(currentPage)
               {
                  currentPage.x = app.config.stageWidth;
               }
               nextPage.x = 0;
         }
         currentSelection = name;
         this.subheader.setButtonActive(currentSelection);
      }
      
      private function showSubPageFinished(currentPage:Page) : void
      {
         currentPage.hide();
      }
      
      public function playSound() : void
      {
         app.playSound("click");
      }
      
      private function onGotoContactAdd(evt:Event) : void
      {
         app.addPage("ContactAdd");
         hide("right");
      }
      
      private function onGotoContactCall(evt:Event) : void
      {
         app.addPage("ContactCall");
         hide("right");
      }
      
      private function onLevelClicked(evt:Event) : void
      {
         var flatrate:int = int(app.settingsModel.getSetting("heart_flatrate"));
         var level:Object = evt.data;
         if(level.stars_max <= level.stars_earned)
         {
            app.showPopup(app.langModel.getLang("level_error_allstarsreached"),"info",null,null,"minigame");
         }
         else if(flatrate != 1 && int(app.settingsModel.getSetting("lifes")) <= 0)
         {
            app.showPopup(app.langModel.getLang("level_error_nolives"),"info",function(success:Boolean):void
            {
               app.showLifesOverlay();
            },null,"minigame");
         }
         else if(level.stars_needed > app.gamelevelsModel.countEarnedStarsByCatId(level.category_id))
         {
            if(level.stars_needed == 1)
            {
               app.showPopup(app.langModel.getLang("level_error_notenoughstars_singular"),"info",null,null,"minigame");
            }
            else
            {
               app.showPopup(app.langModel.getLang("level_error_notenoughstars_plural").replace("%s",level.stars_needed),"info",null,null,"minigame");
            }
         }
         else
         {
            app.minigame.setLevel(level);
            app.addPage("Minigame");
            hide("left");
         }
      }
      
      private function onContactListEntryClicked(evt:Event) : void
      {
         var chatType:Object = evt.data;
         app.addPage("Chat",chatType);
         hide("left");
      }
      
      override public function show(animation:String = "none") : void
      {
         subheader.addEventListener("menuButtonClicked",onSubMenuClicked);
         contactAddBtn.addEventListener("contactAddClicked",onGotoContactAdd);
         contactCallBtn.addEventListener("contactCallClicked",onGotoContactCall);
         contactList.addEventListener("listEntryClicked",onContactListEntryClicked);
         this.removeEventListener("hideIsFinished",hideFinished);
         if(this.currentSelection == "")
         {
            this.showSubPage("chats");
         }
         else
         {
            this.showSubPage(this.currentSelection);
         }
         super.show(animation);
         var popup_firststart:Object = app.tutorialsModel.getTutorialByKind("popup_firststart");
         if(popup_firststart.status != 2)
         {
            setTimeout(showFirststartPopup,50);
         }
      }
      
      private function showFirststartPopup() : void
      {
         var popup_firststart:Object = app.tutorialsModel.getTutorialByKind("popup_firststart");
         popup_firststart.status = 2;
         app.tutorialsModel.saveTutorial(popup_firststart,{"status":2});
         app.showPopup("\n" + app.langModel.getLang("new_message_popup") + "\n");
      }
      
      private function onContactCallChange(evt:Event) : void
      {
         if(evt.data && evt.data.nummer && evt.data.nummer != "")
         {
            this.contactCallBtn.visible = true;
         }
         else
         {
            this.contactCallBtn.visible = false;
         }
      }
      
      override public function hide(direction:String = "none") : void
      {
         this.addEventListener("hideIsFinished",hideFinished);
         contactAddBtn.removeEventListener("contactAddClicked",onGotoContactAdd);
         contactCallBtn.removeEventListener("contactCallClicked",onGotoContactCall);
         subheader.removeEventListener("menuButtonClicked",onSubMenuClicked);
         contactList.removeEventListener("listEntryClicked",onContactListEntryClicked);
         if(apps != null)
         {
            apps.removeEventListener("levelWasClicked",onLevelClicked);
         }
         super.hide(direction);
      }
      
      private function hideFinished(evt:Event) : void
      {
         this.removeEventListener("hideIsFinished",hideFinished);
         this.visible = false;
         contactList.hide();
         if(apps != null)
         {
            apps.hide();
         }
         if(profile != null)
         {
            profile.hide();
         }
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         subheader.removeEventListener("menuButtonClicked",onSubMenuClicked);
         contactAddBtn.removeEventListener("contactAddClicked",onGotoContactAdd);
         contactCallBtn.removeEventListener("contactCallClicked",onGotoContactCall);
         app.removeEventListener("contactCallUpdate",onContactCallChange);
         header.removeChild(contactAddBtn);
         contactAddBtn.dispose();
         contactAddBtn = null;
         header.removeChild(lifesShow);
         lifesShow.dispose();
         lifesShow = null;
         if(contactAddBtn != null)
         {
            header.removeChild(contactAddBtn);
            contactAddBtn.dispose();
            contactAddBtn = null;
         }
         if(currencyShow != null)
         {
            header.removeChild(currencyShow);
            currencyShow.dispose();
            currencyShow = null;
         }
         if(lifesShow != null)
         {
            header.removeChild(lifesShow);
            lifesShow.dispose();
            lifesShow = null;
         }
         if(header != null)
         {
            this.removeChild(header);
            header.dispose();
            header = null;
         }
         if(subheader != null)
         {
            this.removeChild(subheader);
            subheader.dispose();
            subheader = null;
         }
         this.removeChild(content);
         content.dispose();
         content = null;
         if(profile != null)
         {
            containerSprite.removeChild(profile);
            profile.dispose();
            profile = null;
         }
         containerSprite.removeChild(contactList);
         contactList.dispose();
         contactList = null;
         if(apps != null)
         {
            containerSprite.removeChild(apps);
            apps.dispose();
            apps = null;
         }
         this.removeChild(containerSprite);
         containerSprite.dispose();
         containerSprite = null;
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

