package de.sponsorads.thesign.view.components.header
{
   import com.greensock.TweenLite;
   import de.sponsorads.thesign.view.MainView;
   import starling.display.Image;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   
   public class Subheader extends MainView
   {
      
      public static const HEADER_HEIGHT:Number = 90;
      
      public static const MENUBUTTON_CLICKED:String = "menuButtonClicked";
      
      private var bg:Image;
      
      public var btnChats:SubheaderButton;
      
      public var btnApps:SubheaderButton;
      
      public var btnMedia:SubheaderButton;
      
      public var btnMenu:SubheaderMenuButton;
      
      private var btnLine:Image;
      
      public function Subheader()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         bg = app.assets.getTextureAsImage("header_bg");
         bg.width = app.config.stageWidth;
         bg.height = 90 * app.config.stageScaleY;
         bg.x = 0;
         bg.y = 0;
         addChild(bg);
         btnChats = new SubheaderButton();
         btnChats.x = 0;
         btnChats.y = 0;
         btnChats.name = "chats";
         btnChats.addEventListener("touch",touchHandler);
         addChild(btnChats);
         btnChats.setText(app.langModel.getLang("CHATS"));
         btnChats.setActive(true);
         btnChats.setBadge("");
         btnApps = new SubheaderButton();
         btnApps.x = btnChats.x + btnChats.width;
         btnApps.y = 0;
         btnApps.name = "apps";
         btnApps.addEventListener("touch",touchHandler);
         addChild(btnApps);
         btnApps.setText(app.langModel.getLang("APPS"));
         btnApps.setActive(false);
         if(app.gamecategoriesModel.getActiveCategory() == null)
         {
            btnApps.setBadge("");
         }
         else
         {
            btnApps.setBadge("1");
         }
         btnMedia = new SubheaderButton();
         btnMedia.x = btnApps.x + btnApps.width;
         btnMedia.y = 0;
         btnMedia.name = "media";
         btnMedia.addEventListener("touch",touchHandler);
         addChild(btnMedia);
         btnMedia.setText(app.langModel.getLang("PROFIL"));
         btnMedia.setActive(false);
         btnMedia.setBadge("");
         btnMenu = new SubheaderMenuButton();
         btnMenu.name = "menu";
         btnMenu.addEventListener("touch",onMenuBtnClicked);
         addChild(btnMenu);
         btnMenu.alignPivot("right","top");
         btnMenu.x = app.config.stageWidth;
         btnMenu.y = 2;
         btnLine = app.assets.getTextureAsImage("btn_line");
         btnLine.width = 10;
         btnLine.height = 6 * app.config.stageScaleY;
         btnLine.x = 0;
         btnLine.y = bg.y + bg.height - btnLine.height - 11 * app.config.stageScaleY;
         addChild(btnLine);
         app.chatTypesModel.addEventListener("chatTypeNowActive",onChatTypeActive);
         app.chatTypesModel.addEventListener("chatTypeHasBeenChanged",onChatTypeActive);
         app.mediaModel.addEventListener("newMediaAvailable",onNewMedia);
         app.mediaModel.addEventListener("readMedia",onNewMedia);
         app.gamecategoriesModel.addEventListener("categoryActivated",onCategoryActivated);
         app.gamecategoriesModel.addEventListener("categoryFinished",onCategoryFinished);
         this.initBadges();
         btnLine.x = btnChats.getRealX();
         btnLine.width = btnChats.getRealWidth();
      }
      
      private function initBadges() : void
      {
         var activeChatType:Object = app.chatTypesModel.getActiveChatType();
         if(activeChatType != null && activeChatType.online_status_list > 0)
         {
            btnChats.setBadge("1");
         }
      }
      
      private function onCategoryActivated(evt:Event) : void
      {
         btnApps.setBadge("1");
      }
      
      private function onCategoryFinished(evt:Event) : void
      {
         btnApps.setBadge("");
      }
      
      private function onChatTypeActive(evt:Event) : void
      {
         var activeChatType:Object = app.chatTypesModel.getActiveChatType();
         if(activeChatType == null || activeChatType.online_status_list == 0)
         {
            btnChats.setBadge("");
         }
         else
         {
            btnChats.setBadge("1");
         }
      }
      
      private function onNewMedia(evt:Event) : void
      {
      }
      
      private function touchHandler(evt:TouchEvent) : void
      {
         var target:SubheaderButton = SubheaderButton(evt.currentTarget);
         var touch:Touch = evt.getTouch(target);
         if(touch != null && touch.phase == "ended")
         {
            dispatchEventWith("menuButtonClicked",false,target.name);
            btnChats.setActive(false);
            btnApps.setActive(false);
            btnMedia.setActive(false);
            target.setActive(true);
            TweenLite.killTweensOf(btnLine);
            TweenLite.to(btnLine,0.2,{
               "x":target.getRealX(),
               "width":target.getRealWidth()
            });
         }
      }
      
      public function setButtonActive(name:String) : void
      {
         var bgColor:uint = 0;
         var btnColorActive:uint = 0;
         var btnColorInactive:uint = 0;
         var badgeBgColorActive:uint = 0;
         var badgeBgColorInactive:uint = 0;
         var badgeColorActive:uint = 0;
         var badgeColorInactive:uint = 0;
         var target:SubheaderButton = null;
         btnChats.setActive(false);
         btnApps.setActive(false);
         btnMedia.setActive(false);
         switch(name)
         {
            case "chats":
               target = btnChats;
               bgColor = 1644825;
               btnColorActive = 3451612;
               btnColorInactive = 11908533;
               badgeBgColorActive = 3719171;
               badgeBgColorInactive = 3719171;
               badgeColorActive = 16777215;
               badgeColorInactive = 16777215;
               break;
            case "apps":
               target = btnApps;
               bgColor = 1644825;
               btnColorActive = 3451612;
               btnColorInactive = 11908533;
               badgeBgColorActive = 3719171;
               badgeBgColorInactive = 3719171;
               badgeColorActive = 16777215;
               badgeColorInactive = 16777215;
               break;
            case "media":
               target = btnMedia;
               bgColor = 1644825;
               btnColorActive = 3451612;
               btnColorInactive = 11908533;
               badgeBgColorActive = 3719171;
               badgeBgColorInactive = 3719171;
               badgeColorActive = 16777215;
               badgeColorInactive = 16777215;
         }
         bg.color = bgColor;
         btnMedia.setColor(btnColorActive,btnColorInactive);
         btnMedia.badge.setColor(badgeBgColorActive,badgeBgColorInactive,badgeColorActive,badgeColorInactive);
         btnApps.setColor(btnColorActive,btnColorInactive);
         btnApps.badge.setColor(badgeBgColorActive,badgeBgColorInactive,badgeColorActive,badgeColorInactive);
         btnChats.setColor(btnColorActive,btnColorInactive);
         btnChats.badge.setColor(badgeBgColorActive,badgeBgColorInactive,badgeColorActive,badgeColorInactive);
         if(target != null)
         {
            btnChats.setActive(false);
            btnApps.setActive(false);
            btnMedia.setActive(false);
            target.setActive(true);
            TweenLite.killTweensOf(btnLine);
            TweenLite.to(btnLine,0.2,{
               "x":target.getRealX(),
               "width":target.getRealWidth()
            });
         }
      }
      
      private function onMenuBtnClicked(evt:TouchEvent) : void
      {
         var target:SubheaderMenuButton = SubheaderMenuButton(evt.currentTarget);
         var touch:Touch = evt.getTouch(target);
         if(touch != null && touch.phase == "ended")
         {
            app.playSound("click");
            app.showMainMenu();
         }
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         app.chatTypesModel.removeEventListener("chatTypeNowActive",onChatTypeActive);
         app.chatTypesModel.removeEventListener("chatTypeHasBeenChanged",onChatTypeActive);
         app.mediaModel.removeEventListener("newMediaAvailable",onNewMedia);
         app.gamecategoriesModel.removeEventListener("categoryActivated",onCategoryActivated);
         app.gamecategoriesModel.removeEventListener("categoryFinished",onCategoryFinished);
         removeChild(btnChats);
         btnChats.dispose();
         btnChats = null;
         removeChild(btnApps);
         btnApps.dispose();
         btnApps = null;
         removeChild(btnMedia);
         btnMedia.dispose();
         btnMedia = null;
         removeChild(btnMenu);
         btnMenu.dispose();
         btnMenu = null;
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

