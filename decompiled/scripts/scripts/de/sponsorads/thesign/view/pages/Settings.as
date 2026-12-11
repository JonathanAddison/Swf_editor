package de.sponsorads.thesign.view.pages
{
   import de.sponsorads.thesign.view.components.PageContent;
   import de.sponsorads.thesign.view.components.bottommenu.BottomMenu;
   import de.sponsorads.thesign.view.components.header.Header;
   import feathers.controls.Button;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import starling.core.Starling;
   import starling.display.Sprite;
   import starling.events.Event;
   import utils.ImportUtil;
   
   public class Settings extends Page implements IPage
   {
      
      private var header:Header;
      
      private var content:PageContent;
      
      private var bottomMenu:BottomMenu;
      
      private var headerTitle:Label;
      
      private var menuSprite:Sprite;
      
      private var fps_shown:Boolean = false;
      
      public function Settings()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         content = new PageContent();
         content.x = 0;
         content.y = 0;
         addChild(content);
         content.setBg("bg_chat",false,true);
         header = new Header();
         header.x = 0;
         header.y = 0;
         addChild(header);
         headerTitle = new Label();
         headerTitle.width = app.config.stageWidth;
         headerTitle.x = 0;
         headerTitle.y = header.safeSpace + 30 * app.config.stageScaleY;
         headerTitle.text = app.langModel.getLang("Einstellungen");
         headerTitle.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",40 * app.config.stageScaleY,16777215,"center",-4);
         headerTitle.textRendererProperties.wordWrap = false;
         headerTitle.touchable = false;
         header.addChild(headerTitle);
         content.y = header.y + header.height - 11 * app.config.stageScaleY;
         bottomMenu = new BottomMenu();
         addChild(bottomMenu);
         bottomMenu.x = 0;
         bottomMenu.y = app.config.stageHeight - bottomMenu.height;
         this.addEventListener("hideIsFinished",hideFinished);
         this.visible = false;
         this.setupDebugMenu();
      }
      
      public function setupDebugMenu() : void
      {
         var _loc1_:* = null;
         var _loc2_:* = null;
         var _loc3_:* = null;
      }
      
      private function onToggleFps(param1:Event) : void
      {
         this.fps_shown = !this.fps_shown;
         if(this.fps_shown)
         {
            Starling.current.showStatsAt("right","center",2);
         }
         else
         {
            Starling.current.showStats = false;
         }
      }
      
      private function onSendLog(param1:Event) : void
      {
         app.logsModel.sendLogs();
      }
      
      private function onStartImport(param1:Event) : void
      {
      }
      
      override public function show(param1:String = "none") : void
      {
         bottomMenu.setCurrentPage("Settings");
         bottomMenu.addEventListener("bottomButtonClicked",onBottomButtonClicked);
         super.show(param1);
      }
      
      override public function hide(param1:String = "none") : void
      {
         bottomMenu.removeEventListener("bottomButtonClicked",onBottomButtonClicked);
         super.hide(param1);
      }
      
      private function hideFinished(param1:Event) : void
      {
         this.visible = false;
      }
      
      private function onBottomButtonClicked(param1:Event) : void
      {
         hide();
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         removeChild(bottomMenu);
         bottomMenu.dispose();
         bottomMenu = null;
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

