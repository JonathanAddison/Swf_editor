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
      
      private function onAddedToStage(param1:Event) : void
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
         var _loc1_:Object = app.chatTypesModel.getActiveChatType();
         if(_loc1_ != null && _loc1_.online_status_list > 0)
         {
            btnChats.setBadge("1");
         }
      }
      
      private function onCategoryActivated(param1:Event) : void
      {
         btnApps.setBadge("1");
      }
      
      private function onCategoryFinished(param1:Event) : void
      {
         btnApps.setBadge("");
      }
      
      private function onChatTypeActive(param1:Event) : void
      {
         var _loc2_:Object = app.chatTypesModel.getActiveChatType();
         if(_loc2_ == null || _loc2_.online_status_list == 0)
         {
            btnChats.setBadge("");
         }
         else
         {
            btnChats.setBadge("1");
         }
      }
      
      private function onNewMedia(param1:Event) : void
      {
      }
      
      private function touchHandler(param1:TouchEvent) : void
      {
         var _loc3_:SubheaderButton = SubheaderButton(param1.currentTarget);
         var _loc2_:Touch = param1.getTouch(_loc3_);
         if(_loc2_ != null && _loc2_.phase == "ended")
         {
            dispatchEventWith("menuButtonClicked",false,_loc3_.name);
            btnChats.setActive(false);
            btnApps.setActive(false);
            btnMedia.setActive(false);
            _loc3_.setActive(true);
            TweenLite.killTweensOf(btnLine);
            TweenLite.to(btnLine,0.2,{
               "x":_loc3_.getRealX(),
               "width":_loc3_.getRealWidth()
            });
         }
      }
      
      public function setButtonActive(param1:String) : void
      {
         var _loc4_:uint = 0;
         var _loc6_:uint = 0;
         var _loc2_:uint = 0;
         var _loc7_:uint = 0;
         var _loc5_:uint = 0;
         var _loc9_:uint = 0;
         var _loc3_:uint = 0;
         var _loc8_:SubheaderButton = null;
         btnChats.setActive(false);
         btnApps.setActive(false);
         btnMedia.setActive(false);
         switch(param1)
         {
            case "chats":
               _loc8_ = btnChats;
               _loc4_ = 1644825;
               _loc6_ = 3451612;
               _loc2_ = 11908533;
               _loc7_ = 3719171;
               _loc5_ = 3719171;
               _loc9_ = 16777215;
               _loc3_ = 16777215;
               break;
            case "apps":
               _loc8_ = btnApps;
               _loc4_ = 1644825;
               _loc6_ = 3451612;
               _loc2_ = 11908533;
               _loc7_ = 3719171;
               _loc5_ = 3719171;
               _loc9_ = 16777215;
               _loc3_ = 16777215;
               break;
            case "media":
               _loc8_ = btnMedia;
               _loc4_ = 1644825;
               _loc6_ = 3451612;
               _loc2_ = 11908533;
               _loc7_ = 3719171;
               _loc5_ = 3719171;
               _loc9_ = 16777215;
               _loc3_ = 16777215;
         }
         bg.color = _loc4_;
         btnMedia.setColor(_loc6_,_loc2_);
         btnMedia.badge.setColor(_loc7_,_loc5_,_loc9_,_loc3_);
         btnApps.setColor(_loc6_,_loc2_);
         btnApps.badge.setColor(_loc7_,_loc5_,_loc9_,_loc3_);
         btnChats.setColor(_loc6_,_loc2_);
         btnChats.badge.setColor(_loc7_,_loc5_,_loc9_,_loc3_);
         if(_loc8_ != null)
         {
            btnChats.setActive(false);
            btnApps.setActive(false);
            btnMedia.setActive(false);
            _loc8_.setActive(true);
            TweenLite.killTweensOf(btnLine);
            TweenLite.to(btnLine,0.2,{
               "x":_loc8_.getRealX(),
               "width":_loc8_.getRealWidth()
            });
         }
      }
      
      private function onMenuBtnClicked(param1:TouchEvent) : void
      {
         var _loc3_:SubheaderMenuButton = SubheaderMenuButton(param1.currentTarget);
         var _loc2_:Touch = param1.getTouch(_loc3_);
         if(_loc2_ != null && _loc2_.phase == "ended")
         {
            app.playSound("click");
            app.showMainMenu();
         }
      }
      
      private function onRemovedFromStage(param1:Event) : void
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

