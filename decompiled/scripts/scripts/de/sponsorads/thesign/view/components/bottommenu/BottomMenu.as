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
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         bg = app.assets.getTextureAsImage("bottom_bg");
         bg.width = app.config.stageWidth;
         bg.height = 90 * app.config.stageScaleY;
         bg.x = 0;
         bg.y = 0;
         addChild(bg);
         var x:Number = 10;
         chatBtn = new BottomMenuButton("ContactList");
         chatBtn.x = x;
         chatBtn.y = 1;
         addChild(chatBtn);
         chatBtn.addEventListener("bottomButtonClicked",onButtonClicked);
         chatBtn.setIcon("menu_chat_icon");
         chatBtn.setTitle(app.langModel.getLang("Chat"));
         x += chatBtn.width + 20 * app.config.stageScaleX;
         minigameBtn = new BottomMenuButton("MinigameOverview");
         minigameBtn.x = x;
         minigameBtn.y = 1;
         addChild(minigameBtn);
         minigameBtn.addEventListener("bottomButtonClicked",onButtonClicked);
         minigameBtn.setIcon("menu_chat_icon");
         minigameBtn.setTitle(app.langModel.getLang("Spiel"));
         x += minigameBtn.width + 20 * app.config.stageScaleX;
         settingsBtn = new BottomMenuButton("Settings");
         settingsBtn.x = x;
         settingsBtn.y = 1;
         addChild(settingsBtn);
         settingsBtn.addEventListener("bottomButtonClicked",onButtonClicked);
         settingsBtn.setIcon("menu_chat_icon");
         settingsBtn.setTitle(app.langModel.getLang("Einstellungen"));
      }
      
      private function onButtonClicked(evt:Event) : void
      {
         var btn:BottomMenuButton = BottomMenuButton(evt.currentTarget);
         if(currentPage == btn.viewName)
         {
            return;
         }
         currentPage = btn.viewName;
         app.addPage(btn.viewName);
         this.dispatchEventWith("bottomButtonClicked");
      }
      
      public function setCurrentPage(name:String) : void
      {
         this.currentPage = name;
      }
      
      private function onRemovedFromStage(event:Event) : void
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

