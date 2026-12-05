package de.sponsorads.thesign.view.components.minigame.blocks
{
   import com.greensock.TweenMax;
   import de.sponsorads.thesign.view.components.minigame.*;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class LineBlock extends Sprite
   {
      
      protected var app:App;
      
      public var gameSettings:Object;
      
      private var size:Number;
      
      private var padding:Number;
      
      public var currentAmount:Number = -1;
      
      private var block:Image;
      
      private var blockLabel:Label;
      
      public function LineBlock(gameSettings:Object)
      {
         super();
         this.app = App.getInstance();
         this.gameSettings = gameSettings;
         this.size = 56 * app.config.stageScaleY;
         this.padding = 3 * app.config.stageScaleY;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         block = app.assets.getTextureAsImage("linieback");
         block.width = size;
         block.height = size;
         block.x = 0;
         block.y = 0;
         addChild(block);
         blockLabel = new Label();
         blockLabel.width = size;
         blockLabel.x = 0;
         blockLabel.text = "";
         blockLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",32 * app.config.stageScaleY,14935550,"center",-4);
         blockLabel.textRendererProperties.wordWrap = false;
         addChild(blockLabel);
         this.setAmount(gameSettings.value);
      }
      
      public function setAmount(amount:Number) : void
      {
         currentAmount = amount;
         blockLabel.text = amount > 0 ? String(amount) : "";
         blockLabel.validate();
         blockLabel.alignPivot("center","center");
         if(amount == 1)
         {
            blockLabel.x = size * 0.5 - 1;
         }
         else
         {
            blockLabel.x = size * 0.5 + 1;
         }
         blockLabel.y = size * 0.5;
         TweenMax.to(blockLabel,0.2,{
            "scaleX":1.6,
            "scaleY":1.6
         });
         TweenMax.to(blockLabel,0.2,{
            "delay":0.2,
            "scaleX":1,
            "scaleY":1
         });
      }
      
      public function setColor(color:uint) : void
      {
      }
      
      public function decrementAmount() : void
      {
         this.setAmount(Math.max(0,currentAmount - 1));
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         TweenMax.killTweensOf(blockLabel);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

