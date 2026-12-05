package de.sponsorads.thesign.view.components.minigame.blocks
{
   import com.greensock.TweenMax;
   import com.greensock.easing.Back;
   import de.sponsorads.thesign.view.components.minigame.*;
   import flash.geom.Point;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class PlayingBlock extends Sprite
   {
      
      public static const CLICK_SIZE_W:Number = 350;
      
      public static const CLICK_SIZE_H:Number = 360;
      
      protected var app:App;
      
      public var status:String;
      
      public var mode:String = "playingblock";
      
      public var options:Array;
      
      public var color:uint;
      
      private var size:Number;
      
      private var padding:Number;
      
      public var listIndex:int;
      
      private var bg:Image;
      
      private var gesperrt:Image;
      
      private var blockSprite:Sprite;
      
      private var bombIcon:Image;
      
      public var oScaleX:Number;
      
      public var oScaleY:Number;
      
      public function PlayingBlock(options:Array, color:uint, status:String, listIndex:int)
      {
         super();
         this.app = App.getInstance();
         this.options = options;
         this.color = color;
         this.status = status;
         this.size = 56 * app.config.stageScaleY;
         this.padding = 3 * app.config.stageScaleY;
         this.listIndex = listIndex;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         var block:PlayingBlockPart = null;
         var j:int = 0;
         this.removeEventListener("addedToStage",onAddedToStage);
         bg = app.assets.getTextureAsImage("trans_white");
         bg.alpha = 0;
         bg.color = 15132390;
         this.addChild(bg);
         blockSprite = new Sprite();
         this.addChild(blockSprite);
         gesperrt = app.assets.getTextureAsImage("block_gesperrt");
         gesperrt.width = 153 * app.config.stageScaleY;
         gesperrt.height = 153 * app.config.stageScaleY;
         gesperrt.x = 0;
         gesperrt.y = 0;
         this.addChild(gesperrt);
         var i:int = 0;
         while(i < options.length)
         {
            for(j = 0; j < options[i].length; )
            {
               if(options[i][j] == 1)
               {
                  block = new PlayingBlockPart(color);
                  block.x = (size + padding) * j;
                  block.y = (size + padding) * i;
                  blockSprite.addChild(block);
               }
               j++;
            }
            i++;
         }
         bg.width = 350 * app.config.stageScaleX;
         bg.height = 360 * app.config.stageScaleY;
         bg.x = 0;
         bg.y = 0;
         blockSprite.x = bg.width * 0.5 - blockSprite.width * 0.5;
         blockSprite.y = bg.height * 0.5 - blockSprite.height * 0.5;
         if(bg.width > gesperrt.width)
         {
            gesperrt.x = bg.width * 0.5 - gesperrt.width * 0.5;
         }
         if(bg.height > gesperrt.height)
         {
            gesperrt.y = bg.height * 0.5 - gesperrt.height * 0.5;
         }
         if(status == "closed")
         {
            gesperrt.visible = true;
            blockSprite.visible = false;
         }
         else
         {
            gesperrt.visible = false;
            blockSprite.visible = true;
         }
         this.oScaleX = this.scaleX;
         this.oScaleY = this.scaleY;
      }
      
      public function getInternalBlockPosY() : Number
      {
         return blockSprite.y + blockSprite.height * 0.5;
      }
      
      public function getInternalBlockBottom() : Number
      {
         return blockSprite.y + blockSprite.height;
      }
      
      public function setColor(color:uint) : void
      {
         var block:PlayingBlockPart = null;
         var i:int = 0;
         this.color = color;
         for(i = 0; i < blockSprite.numChildren; )
         {
            block = PlayingBlockPart(blockSprite.getChildAt(i));
            block.color = this.color;
            i++;
         }
      }
      
      public function setMode(newMode:String) : void
      {
         if(this.mode != "bomb" && newMode == "bomb")
         {
            blockSprite.visible = false;
            if(bombIcon == null || !this.contains(bombIcon))
            {
               bombIcon = app.assets.getTextureAsImage("boost_bomb_icon");
               bombIcon.width = 60 * app.config.stageScaleY;
               bombIcon.height = 60 * app.config.stageScaleY;
               this.addChild(bombIcon);
            }
            this.positionBombIcon();
         }
         else if(this.mode != "playingblock" && newMode == "playingblock")
         {
            if(bombIcon != null && this.contains(bombIcon))
            {
               this.removeChild(bombIcon);
               bombIcon = null;
            }
         }
         this.mode = newMode;
      }
      
      private function positionBombIcon() : void
      {
         if(bombIcon != null && this.contains(bombIcon))
         {
            bombIcon.alignPivot("center","center");
            bombIcon.x = blockSprite.x + blockSprite.width * 0.5;
            bombIcon.y = blockSprite.y + blockSprite.height * 0.5;
         }
      }
      
      public function getCenterY() : Number
      {
         return this.height * 0.5;
      }
      
      public function getBlockCoords() : Array
      {
         var i:int = 0;
         var block:PlayingBlockPart = null;
         var globalCoords:Point = null;
         var coords:Array = [];
         for(i = 0; i < blockSprite.numChildren; )
         {
            block = PlayingBlockPart(blockSprite.getChildAt(i));
            globalCoords = blockSprite.localToGlobal(new Point(block.x + block.width * 0.5,block.y + block.height * 0.5));
            coords.push(globalCoords);
            i++;
         }
         return coords;
      }
      
      public function getBlockAmount() : int
      {
         var j:int = 0;
         var amount:int = 0;
         var i:int = 0;
         while(i < options.length)
         {
            for(j = 0; j < options[i].length; )
            {
               amount += options[i][j];
               j++;
            }
            i++;
         }
         return amount;
      }
      
      public function setStatus(newStatus:String) : void
      {
         var xTo:Number = NaN;
         var yTo:Number = NaN;
         if(this.status == "closed" && newStatus == "open")
         {
            this.status = newStatus;
            xTo = gesperrt.x + gesperrt.width * 0.5;
            yTo = gesperrt.y + gesperrt.height * 0.5;
            TweenMax.fromTo(gesperrt,0.5,{},{
               "scaleX":0,
               "scaleY":0,
               "x":xTo,
               "y":yTo,
               "ease":Back.easeIn,
               "onComplete":setStatusFinish
            });
         }
      }
      
      private function setStatusFinish() : void
      {
         blockSprite.visible = true;
         var xTo:Number = blockSprite.x;
         var yTo:Number = blockSprite.y;
         var xFrom:Number = blockSprite.x + blockSprite.width * 0.5;
         var yFrom:Number = blockSprite.y + blockSprite.height * 0.5;
         TweenMax.fromTo(blockSprite,0.5,{
            "scaleX":0,
            "scaleY":0,
            "x":xFrom,
            "y":yFrom
         },{
            "scaleX":this.oScaleX,
            "scaleY":this.oScaleY,
            "x":xTo,
            "y":yTo,
            "ease":Back.easeOut
         });
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         TweenMax.killTweensOf(blockSprite);
         TweenMax.killTweensOf(gesperrt);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

