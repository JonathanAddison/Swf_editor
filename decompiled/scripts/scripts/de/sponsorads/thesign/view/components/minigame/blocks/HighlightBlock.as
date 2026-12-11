package de.sponsorads.thesign.view.components.minigame.blocks
{
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class HighlightBlock extends Sprite
   {
      
      protected var app:App;
      
      private var size:Number;
      
      private var padding:Number;
      
      private var oScaleX:Number;
      
      private var oScaleY:Number;
      
      private var block:Image;
      
      public function HighlightBlock()
      {
         super();
         this.app = App.getInstance();
         this.size = 56 * app.config.stageScaleY;
         this.padding = 3 * app.config.stageScaleY;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         block = app.assets.getTextureAsImage("block_highlight");
         block.width = size;
         block.height = size;
         addChild(block);
         block.alignPivot("center","center");
         block.x = size * 0.5;
         block.y = size * 0.5;
         this.oScaleX = block.scaleX;
         this.oScaleY = block.scaleY;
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

