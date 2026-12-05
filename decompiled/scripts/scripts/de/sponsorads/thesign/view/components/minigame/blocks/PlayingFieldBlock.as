package de.sponsorads.thesign.view.components.minigame.blocks
{
   import com.greensock.TweenLite;
   import com.greensock.TweenMax;
   import com.greensock.easing.Back;
   import de.sponsorads.thesign.view.MainView;
   import de.sponsorads.thesign.view.components.minigame.*;
   import flash.geom.Point;
   import starling.display.DisplayObject;
   import starling.display.Image;
   import starling.events.Event;
   
   public class PlayingFieldBlock extends MainView
   {
      
      public static const BLOCK_ANIMATE_TIME:Number = 0.4;
      
      private var bg:Image;
      
      private var playingBlock:PlayingBlockPart;
      
      private var lineBlock:LineBlock;
      
      public var bombBlock:BombBlock;
      
      public var numBlock:NumBlock;
      
      public var perkBlock:PerkBlock;
      
      public var tresorBlock:TresorBlock;
      
      public var highlightBlock:HighlightBlock;
      
      public var option:String;
      
      public var activeType:String = "fieldblock";
      
      public var blockSettings:Object;
      
      public var color:uint;
      
      private var size:Number;
      
      public function PlayingFieldBlock(option:String)
      {
         super();
         this.option = option;
         this.size = 56 * app.config.stageScaleY;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         bg = app.assets.getTextureAsImage("game_block_bg");
         bg.width = size;
         bg.height = size;
         bg.x = 0;
         bg.y = 0;
         this.addChild(bg);
         if(option == "0" || option == "")
         {
            bg.visible = false;
         }
         highlightBlock = new HighlightBlock();
         highlightBlock.x = 0;
         highlightBlock.y = 0;
         highlightBlock.touchable = false;
         highlightBlock.visible = false;
         this.addChild(highlightBlock);
      }
      
      public function setBlock(blockSettings:Object, animate:Boolean = false) : void
      {
         var block:DisplayObject = null;
         this.blockSettings = blockSettings;
         if(this.blockSettings.color != null)
         {
            this.color = this.blockSettings.color;
         }
         switch(blockSettings.kind)
         {
            case "playingblock":
               this.activeType = "playingblock";
               playingBlock = new PlayingBlockPart(this.color);
               playingBlock.alpha = 1;
               this.addChild(playingBlock);
               playingBlock.alignPivot("center","center");
               playingBlock.x = playingBlock.width * 0.5;
               playingBlock.y = playingBlock.height * 0.5;
               block = playingBlock;
               break;
            case "lineblock":
               this.activeType = "lineblock";
               lineBlock = new LineBlock(blockSettings);
               this.addChild(lineBlock);
               lineBlock.alignPivot("center","center");
               lineBlock.x = lineBlock.width * 0.5;
               lineBlock.y = lineBlock.height * 0.5;
               block = lineBlock;
               break;
            case "bomb":
               this.activeType = "bomb";
               bombBlock = new BombBlock(blockSettings);
               this.addChild(bombBlock);
               bombBlock.alignPivot("center","center");
               bombBlock.x = bombBlock.width * 0.5;
               bombBlock.y = bombBlock.height * 0.5;
               block = bombBlock;
               break;
            case "tresor":
               this.activeType = "tresor";
               tresorBlock = new TresorBlock(blockSettings);
               this.addChild(tresorBlock);
               tresorBlock.alignPivot("center","center");
               tresorBlock.x = tresorBlock.width * 0.5;
               tresorBlock.y = tresorBlock.height * 0.5;
               block = tresorBlock;
               break;
            case "numblock":
               this.activeType = "numblock";
               numBlock = new NumBlock(blockSettings);
               this.addChild(numBlock);
               numBlock.alignPivot("center","center");
               numBlock.x = numBlock.width * 0.5;
               numBlock.y = numBlock.height * 0.5;
               block = numBlock;
               break;
            case "perk_bomb":
            case "perk_key":
            case "perk_lightning":
               this.activeType = "perk";
               bg.visible = false;
               perkBlock = new PerkBlock(blockSettings);
               this.addChild(perkBlock);
               perkBlock.alignPivot("center","center");
               perkBlock.x = perkBlock.width * 0.5;
               perkBlock.y = perkBlock.height * 0.5 - size * 0.5;
               block = perkBlock;
               this.color = perkBlock.color;
         }
         removeChild(highlightBlock);
         addChild(highlightBlock);
         if(animate)
         {
            TweenMax.fromTo(block,0.4,{
               "scaleX":0,
               "scaleY":0
            },{
               "scaleX":1,
               "scaleY":1,
               "ease":Back.easeOut
            });
         }
      }
      
      public function showHighlight() : void
      {
         highlightBlock.visible = true;
      }
      
      public function hideHighlight() : void
      {
         highlightBlock.visible = false;
      }
      
      public function setColor(color:uint) : void
      {
         if(blockSettings == null)
         {
            return;
         }
         this.color = this.blockSettings.color = color;
         switch(blockSettings.kind)
         {
            case "playingblock":
               if(playingBlock != null)
               {
                  playingBlock.setColor(this.color);
               }
               break;
            case "lineblock":
               if(lineBlock != null)
               {
                  lineBlock.setColor(this.color);
               }
               break;
            case "bomb":
               if(bombBlock != null)
               {
                  bombBlock.setColor(this.color);
               }
               break;
            case "tresor":
               if(tresorBlock != null)
               {
                  tresorBlock.setColor(this.color);
               }
               break;
            case "numblock":
               if(numBlock != null)
               {
                  numBlock.setColor(this.color);
               }
         }
      }
      
      public function removeBlock(mode:String = "playingblock") : Boolean
      {
         var block:DisplayObject = null;
         if(mode == "bomb")
         {
            playExplosion();
         }
         if(blockSettings == null)
         {
            return false;
         }
         switch(blockSettings.kind)
         {
            case "playingblock":
               block = playingBlock;
               this.removeBlockStart(block,mode);
               return true;
            case "lineblock":
               block = lineBlock;
               lineBlock.decrementAmount();
               if(lineBlock.currentAmount < 1)
               {
                  this.removeBlockStart(block,mode);
                  return true;
               }
               §§goto(addr01a8);
            case "bomb":
               block = bombBlock;
               this.removeBlockStart(block,mode);
               return true;
            case "numblock":
               block = numBlock;
               this.removeBlockStart(block,mode);
               return true;
            case "tresor":
               block = tresorBlock;
               this.removeBlockStart(block,mode);
               return true;
            case "perk_bomb":
            case "perk_key":
            case "perk_lightning":
               break;
            default:
               addr01a8:
               return false;
         }
         block = perkBlock;
         this.removeBlockStart(block,mode);
         return true;
      }
      
      private function removeBlockStart(block:DisplayObject, mode:String) : void
      {
         if(blockSettings != null)
         {
            blockSettings.isRemoved = true;
         }
         if(option != "0" && option != "" && mode != "numblock" && mode != "tresor")
         {
            bg.visible = true;
         }
         this.activeType = "fieldblock";
         if(block != null)
         {
            TweenLite.killTweensOf(block);
            TweenLite.to(block,0.4,{
               "scaleX":0,
               "scaleY":0,
               "ease":Back.easeIn,
               "onComplete":removeBlockFinish
            });
         }
         else
         {
            removeBlockFinish();
         }
      }
      
      private function removeBlockFinish() : void
      {
         switch(blockSettings.kind)
         {
            case "playingblock":
               this.removeChild(playingBlock);
               this.playingBlock = null;
               break;
            case "lineblock":
               this.removeChild(lineBlock);
               this.lineBlock = null;
               break;
            case "bomb":
               this.removeChild(bombBlock);
               this.bombBlock = null;
               break;
            case "numblock":
               this.removeChild(numBlock);
               this.numBlock = null;
               break;
            case "tresor":
               this.removeChild(tresorBlock);
               this.tresorBlock = null;
               break;
            case "perk_bomb":
            case "perk_key":
            case "perk_lightning":
               this.removeChild(perkBlock);
               this.perkBlock = null;
         }
         this.color = 0;
         this.blockSettings = null;
      }
      
      public function playExplosion() : void
      {
         var globalCoords:Point = parent.localToGlobal(new Point(this.x + this.width * 0.5,this.y + this.height * 0.5));
         app.playParticleAnimation("bomb_particle",globalCoords.x,globalCoords.y,0.4,0.5);
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
      }
      
      override public function dispose() : void
      {
         super.dispose();
         if(playingBlock != null)
         {
            playingBlock = null;
         }
         if(lineBlock != null)
         {
            lineBlock = null;
         }
         if(bombBlock != null)
         {
            bombBlock = null;
         }
         if(numBlock != null)
         {
            numBlock = null;
         }
         if(perkBlock != null)
         {
            perkBlock = null;
         }
         if(tresorBlock != null)
         {
            tresorBlock = null;
         }
      }
   }
}

