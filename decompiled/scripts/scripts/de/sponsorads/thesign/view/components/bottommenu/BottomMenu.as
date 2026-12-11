package de.sponsorads.thesign.view.components.bottommenu
{
   import de.sponsorads.thesign.view.MainView;
   import starling.display.Image;
   import starling.events.Event;
   
   public class BottomMenu extends MainView
   {
      
      public static const BUTTON_CLICKED:String = "bottomButtonClicked";
      
      private var bg:Image;
      
      private var chatBtn:BottomMenuButton;
      
      private var minigameBtn:BottomMenuButton;
      
      private var settingsBtn:BottomMenuButton;
      
      private var currentPage:String = "";
      
      public function BottomMenu()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         bg = app.assets.getTextureAsImage("bottom_bg");
         bg.width = app.config.stageWidth;
         bg.height = 90 * app.config.stageScaleY;
         bg.x = 0;
         bg.y = 0;
         addChild(bg);
         var _loc2_:Number = 10;
         chatBtn = new BottomMenuButton("ContactList");
         chatBtn.x = _loc2_;
         chatBtn.y = 1;
         addChild(chatBtn);
         chatBtn.addEventListener("bottomButtonClicked",onButtonClicked);
         chatBtn.setIcon("menu_chat_icon");
         chatBtn.setTitle(app.langModel.getLang("Chat"));
         _loc2_ += chatBtn.width + 20 * app.config.stageScaleX;
         minigameBtn = new BottomMenuButton("MinigameOverview");
         minigameBtn.x = _loc2_;
         minigameBtn.y = 1;
         addChild(minigameBtn);
         minigameBtn.addEventListener("bottomButtonClicked",onButtonClicked);
         minigameBtn.setIcon("menu_chat_icon");
         minigameBtn.setTitle(app.langModel.getLang("Spiel"));
         _loc2_ += minigameBtn.width + 20 * app.config.stageScaleX;
         settingsBtn = new BottomMenuButton("Settings");
         settingsBtn.x = _loc2_;
         settingsBtn.y = 1;
         addChild(settingsBtn);
         settingsBtn.addEventListener("bottomButtonClicked",onButtonClicked);
         settingsBtn.setIcon("menu_chat_icon");
         settingsBtn.setTitle(app.langModel.getLang("Einstellungen"));
      }
      
      private function onButtonClicked(param1:Event) : void
      {
         var _loc2_:BottomMenuButton = BottomMenuButton(param1.currentTarget);
         if(currentPage == _loc2_.viewName)
         {
            return;
         }
         currentPage = _loc2_.viewName;
         app.addPage(_loc2_.viewName);
         this.dispatchEventWith("bottomButtonClicked");
      }
      
      public function setCurrentPage(param1:String) : void
      {
         this.currentPage = param1;
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         removeChild(chatBtn);
         chatBtn.dispose();
         chatBtn = null;
         removeChild(minigameBtn);
         minigameBtn.dispose();
         minigameBtn = null;
         removeChild(settingsBtn);
         settingsBtn.dispose();
         settingsBtn = null;
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

