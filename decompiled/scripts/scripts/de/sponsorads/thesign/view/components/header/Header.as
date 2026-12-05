package de.sponsorads.thesign.view.components.header
{
   import de.sponsorads.thesign.view.MainView;
   import starling.display.Image;
   import starling.events.Event;
   
   public class Header extends MainView
   {
      
      public static const HEADER_HEIGHT:Number = 115;
      
      private var bg:Image;
      
      private var safeSpaceBg:Image;
      
      public var bgColor:uint;
      
      public var safeSpace:Number = 0;
      
      public var headerHeight:Number = 0;
      
      public function Header(bgColor:uint = 657930)
      {
         super();
         this.bgColor = bgColor;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         this.headerHeight = 115 * app.config.stageScaleY;
         this.safeSpace = app.config.getSafeSpace();
         safeSpaceBg = app.assets.getTextureAsImage("trans_white");
         safeSpaceBg.width = app.config.stageWidth;
         safeSpaceBg.height = this.safeSpace;
         safeSpaceBg.x = 0;
         safeSpaceBg.y = 0;
         safeSpaceBg.color = this.bgColor;
         addChild(safeSpaceBg);
         bg = app.assets.getTextureAsImage("header_bg");
         bg.width = app.config.stageWidth;
         bg.height = headerHeight;
         bg.x = 0;
         bg.y = safeSpaceBg.y + safeSpaceBg.height - 2 * app.config.stageScaleY;
         bg.color = this.bgColor;
         addChild(bg);
      }
      
      public function setBgColor(newColor:uint) : void
      {
         this.bgColor = newColor;
         safeSpaceBg.color = newColor;
         bg.color = newColor;
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

