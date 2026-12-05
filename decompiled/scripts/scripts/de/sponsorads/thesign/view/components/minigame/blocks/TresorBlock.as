package de.sponsorads.thesign.view.components.minigame.blocks
{
   import com.greensock.TweenMax;
   import com.greensock.easing.Elastic;
   import com.greensock.easing.Sine;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class TresorBlock extends Sprite
   {
      
      protected var app:App;
      
      public var isAnimated:Boolean = false;
      
      public var gameSettings:Object;
      
      private var size:Number;
      
      private var padding:Number;
      
      private var oScaleX:Number;
      
      private var oScaleY:Number;
      
      private var block:Image;
      
      public function TresorBlock(gameSettings:Object)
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
         block = app.assets.getTextureAsImage("block_tresor");
         block.width = size;
         block.height = size;
         addChild(block);
         block.alignPivot("center","center");
         block.x = size * 0.5;
         block.y = size * 0.5;
         this.oScaleX = block.scaleX;
         this.oScaleY = block.scaleY;
      }
      
      public function setColor(color:uint) : void
      {
      }
      
      public function startAnimation() : void
      {
         this.isAnimated = true;
         this.animate();
      }
      
      private function animate() : void
      {
         if(!this.isAnimated)
         {
            return;
         }
         TweenMax.to(block,0.3,{
            "scaleX":oScaleX + 0.1,
            "scaleY":oScaleX + 0.1,
            "onComplete":function():void
            {
               TweenMax.fromTo(block,0.2,{"rotation":-0.2},{
                  "rotation":0.2,
                  "repeat":10,
                  "yoyo":true,
                  "ease":Sine.easeInOut,
                  "onComplete":function():void
                  {
                     TweenMax.to(block,1.5,{
                        "rotation":0,
                        "scaleX":oScaleX,
                        "scaleY":oScaleX,
                        "ease":Elastic.easeOut,
                        "onComplete":function():void
                        {
                           TweenMax.to(block,0,{
                              "delay":1.5,
                              "onComplete":animate
                           });
                        }
                     });
                  }
               });
            }
         });
      }
      
      public function stopAnimation() : void
      {
         this.isAnimated = false;
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         TweenMax.killTweensOf(block);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

