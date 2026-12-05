package de.sponsorads.thesign.view.components.minigame.blocks
{
   import de.sponsorads.thesign.view.components.minigame.*;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class PlayingBlockPart extends Sprite
   {
      
      protected var app:App;
      
      public var color:uint;
      
      private var size:Number;
      
      private var padding:Number;
      
      private var block:Image;
      
      public function PlayingBlockPart(color:uint)
      {
         super();
         this.app = App.getInstance();
         this.color = color;
         this.size = 56 * app.config.stageScaleY;
         this.padding = 3 * app.config.stageScaleY;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         this.setFilter();
      }
      
      public function setColor(color:uint) : void
      {
         this.color = color;
         if(this.block != null)
         {
            block.color = this.color;
         }
      }
      
      private function setFilter() : void
      {
         var blockTexture:String = "game_block";
         if(this.color && Sevengame.COLORS[this.color] != null)
         {
            blockTexture = Sevengame.COLORS[this.color].block_texture;
         }
         block = app.assets.getTextureAsImage(blockTexture);
         if(block != null)
         {
            block.width = size;
            block.height = size;
            block.x = 0;
            block.y = 0;
            addChild(block);
         }
         else
         {
            this.color = 0;
            this.setFilter();
         }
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

