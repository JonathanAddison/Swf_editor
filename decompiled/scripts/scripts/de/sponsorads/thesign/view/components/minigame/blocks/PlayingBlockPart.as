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
      
      public function PlayingBlockPart(param1:uint)
      {
         super();
         this.app = App.getInstance();
         this.color = param1;
         this.size = 56 * app.config.stageScaleY;
         this.padding = 3 * app.config.stageScaleY;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         this.setFilter();
      }
      
      public function setColor(param1:uint) : void
      {
         this.color = param1;
         if(this.block != null)
         {
            block.color = this.color;
         }
      }
      
      private function setFilter() : void
      {
         var _loc1_:String = "game_block";
         if(this.color && Sevengame.COLORS[this.color] != null)
         {
            _loc1_ = Sevengame.COLORS[this.color].block_texture;
         }
         block = app.assets.getTextureAsImage(_loc1_);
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

