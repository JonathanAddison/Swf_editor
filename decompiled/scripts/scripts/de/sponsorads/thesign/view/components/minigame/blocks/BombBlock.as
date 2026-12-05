package de.sponsorads.thesign.view.components.minigame.blocks
{
   import com.greensock.TweenMax;
   import de.sponsorads.thesign.view.components.minigame.*;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import flash.geom.Point;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class BombBlock extends Sprite
   {
      
      protected var app:App;
      
      public var gameSettings:Object;
      
      private var size:Number;
      
      private var padding:Number;
      
      public var currentValue:Number;
      
      private var block:Image;
      
      private var blockLabel:Label;
      
      public function BombBlock(gameSettings:Object)
      {
         super();
         this.app = App.getInstance();
         this.gameSettings = gameSettings;
         this.size = 56 * app.config.stageScaleY;
         this.padding = 3 * app.config.stageScaleY;
         this.currentValue = gameSettings.value;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         block = app.assets.getTextureAsImage("bombblock_bg");
         block.width = size;
         block.height = size;
         block.x = 0;
         block.y = 0;
         addChild(block);
         blockLabel = new Label();
         blockLabel.width = size;
         blockLabel.x = 0;
         blockLabel.text = "";
         blockLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",30 * app.config.stageScaleY,0,"center",-4);
         blockLabel.textRendererProperties.wordWrap = false;
         addChild(blockLabel);
         this.updateText();
      }
      
      public function explode() : void
      {
         TweenMax.to(block,0.3,{"alpha":0});
         TweenMax.to(blockLabel,0.3,{
            "alpha":0,
            "onComplete":explodeFinish
         });
         var globalPoint:Point = parent.localToGlobal(new Point(this.x,this.y));
         app.explode(globalPoint.x,globalPoint.y);
      }
      
      private function explodeFinish() : void
      {
         block.visible = false;
         blockLabel.visible = false;
      }
      
      public function decrTimer() : Number
      {
         this.currentValue = Math.max(0,currentValue - 1);
         this.updateText();
         return this.currentValue;
      }
      
      public function setColor(color:uint) : void
      {
      }
      
      private function updateText() : void
      {
         blockLabel.text = this.currentValue > 0 ? String(this.currentValue) : "";
         blockLabel.validate();
         blockLabel.alignPivot("center","center");
         blockLabel.x = size * 0.5;
         blockLabel.y = size * 0.5 - 3 * app.config.stageScaleY;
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
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         TweenMax.killTweensOf(block);
         TweenMax.killTweensOf(blockLabel);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

