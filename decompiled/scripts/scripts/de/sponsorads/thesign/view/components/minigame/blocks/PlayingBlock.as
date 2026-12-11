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
      
      public function PlayingBlock(param1:Array, param2:uint, param3:String, param4:int)
      {
         super();
         this.app = App.getInstance();
         this.options = param1;
         this.color = param2;
         this.status = param3;
         this.size = 56 * app.config.stageScaleY;
         this.padding = 3 * app.config.stageScaleY;
         this.listIndex = param4;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         var _loc3_:PlayingBlockPart = null;
         var _loc4_:int = 0;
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
         var _loc2_:int = 0;
         while(_loc2_ < options.length)
         {
            _loc4_ = 0;
            while(_loc4_ < options[_loc2_].length)
            {
               if(options[_loc2_][_loc4_] == 1)
               {
                  _loc3_ = new PlayingBlockPart(color);
                  _loc3_.x = (size + padding) * _loc4_;
                  _loc3_.y = (size + padding) * _loc2_;
                  blockSprite.addChild(_loc3_);
               }
               _loc4_++;
            }
            _loc2_++;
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
      
      public function setColor(param1:uint) : void
      {
         var _loc3_:PlayingBlockPart = null;
         var _loc2_:int = 0;
         this.color = param1;
         _loc2_ = 0;
         while(_loc2_ < blockSprite.numChildren)
         {
            _loc3_ = PlayingBlockPart(blockSprite.getChildAt(_loc2_));
            _loc3_.color = this.color;
            _loc2_++;
         }
      }
      
      public function setMode(param1:String) : void
      {
         if(this.mode != "bomb" && param1 == "bomb")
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
         else if(this.mode != "playingblock" && param1 == "playingblock")
         {
            if(bombIcon != null && this.contains(bombIcon))
            {
               this.removeChild(bombIcon);
               bombIcon = null;
            }
         }
         this.mode = param1;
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
         var _loc2_:int = 0;
         var _loc3_:PlayingBlockPart = null;
         var _loc1_:Point = null;
         var _loc4_:Array = [];
         _loc2_ = 0;
         while(_loc2_ < blockSprite.numChildren)
         {
            _loc3_ = PlayingBlockPart(blockSprite.getChildAt(_loc2_));
            _loc1_ = blockSprite.localToGlobal(new Point(_loc3_.x + _loc3_.width * 0.5,_loc3_.y + _loc3_.height * 0.5));
            _loc4_.push(_loc1_);
            _loc2_++;
         }
         return _loc4_;
      }
      
      public function getBlockAmount() : int
      {
         var _loc3_:int = 0;
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         while(_loc2_ < options.length)
         {
            _loc3_ = 0;
            while(_loc3_ < options[_loc2_].length)
            {
               _loc1_ += options[_loc2_][_loc3_];
               _loc3_++;
            }
            _loc2_++;
         }
         return _loc1_;
      }
      
      public function setStatus(param1:String) : void
      {
         var _loc2_:Number = NaN;
         var _loc3_:Number = NaN;
         if(this.status == "closed" && param1 == "open")
         {
            this.status = param1;
            _loc2_ = gesperrt.x + gesperrt.width * 0.5;
            _loc3_ = gesperrt.y + gesperrt.height * 0.5;
            TweenMax.fromTo(gesperrt,0.5,{},{
               "scaleX":0,
               "scaleY":0,
               "x":_loc2_,
               "y":_loc3_,
               "ease":Back.easeIn,
               "onComplete":setStatusFinish
            });
         }
      }
      
      private function setStatusFinish() : void
      {
         blockSprite.visible = true;
         var _loc1_:Number = blockSprite.x;
         var _loc2_:Number = blockSprite.y;
         var _loc4_:Number = blockSprite.x + blockSprite.width * 0.5;
         var _loc3_:Number = blockSprite.y + blockSprite.height * 0.5;
         TweenMax.fromTo(blockSprite,0.5,{
            "scaleX":0,
            "scaleY":0,
            "x":_loc4_,
            "y":_loc3_
         },{
            "scaleX":this.oScaleX,
            "scaleY":this.oScaleY,
            "x":_loc1_,
            "y":_loc2_,
            "ease":Back.easeOut
         });
      }
      
      private function onRemovedFromStage(param1:Event) : void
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

