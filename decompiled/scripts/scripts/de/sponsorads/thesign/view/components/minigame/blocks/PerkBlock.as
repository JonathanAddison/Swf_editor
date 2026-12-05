package de.sponsorads.thesign.view.components.minigame.blocks
{
   import com.greensock.TweenMax;
   import com.greensock.easing.Elastic;
   import com.greensock.easing.Sine;
   import de.sponsorads.thesign.view.components.minigame.*;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class PerkBlock extends Sprite
   {
      
      protected var app:App;
      
      public var gameSettings:Object;
      
      private var size:Number;
      
      private var padding:Number;
      
      public var currentAmount:Number = 0;
      
      public var maxAmount:Number = 0;
      
      public var color:uint;
      
      public var isActive:Boolean = false;
      
      private var oScaleX:Number;
      
      private var oScaleY:Number;
      
      private var blockSprite:Sprite;
      
      private var blockLabelBg:Image;
      
      private var blockBg:Image;
      
      private var block:Image;
      
      private var blockLabel:Label;
      
      public function PerkBlock(gameSettings:Object)
      {
         super();
         this.app = App.getInstance();
         this.gameSettings = gameSettings;
         this.size = 56 * app.config.stageScaleY;
         this.padding = 3 * app.config.stageScaleY;
         this.color = app.minigame.getColorOption();
         this.maxAmount = this.gameSettings.value;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         blockSprite = new Sprite();
         blockSprite.x = 0;
         blockSprite.y = 0;
         addChild(blockSprite);
         blockBg = app.assets.getTextureAsImage("perk_bg");
         blockBg.width = size;
         blockBg.height = size;
         blockBg.x = 0;
         blockBg.y = 0;
         blockSprite.addChild(blockBg);
         switch(this.gameSettings.kind)
         {
            case "perk_bomb":
               block = app.assets.getTextureAsImage("perk_bomb");
               break;
            case "perk_key":
               block = app.assets.getTextureAsImage("perk_key");
               break;
            case "perk_lightning":
               block = app.assets.getTextureAsImage("perk_lightning");
         }
         block.width = size;
         block.height = size;
         blockSprite.addChild(block);
         block.alignPivot("center","center");
         block.x = size * 0.5;
         block.y = size * 0.5;
         blockLabelBg = app.assets.getTextureAsImage("perk_textbg");
         blockLabelBg.width = 64 * app.config.stageScaleY;
         blockLabelBg.height = 27 * app.config.stageScaleY;
         blockLabelBg.x = -2 * app.config.stageScaleY;
         blockLabelBg.y = -(blockLabelBg.height + 3 * app.config.stageScaleY);
         blockSprite.addChild(blockLabelBg);
         blockLabel = new Label();
         blockLabel.width = blockLabelBg.width;
         blockLabel.text = "0/0";
         blockLabel.textRendererProperties.wordWrap = false;
         blockLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",20 * app.config.stageScaleY,16777215,"center",-4);
         addChild(blockLabel);
         blockLabel.validate();
         blockLabel.alignPivot("center","center");
         blockLabel.x = blockLabelBg.x + blockLabelBg.width * 0.5;
         blockLabel.y = 6 * app.config.stageScaleY;
         blockSprite.y = blockLabel.height + 2 * app.config.stageScaleY;
         this.oScaleX = block.scaleX;
         this.oScaleY = block.scaleY;
         this.setColor(this.color);
         this.setAmount(0);
      }
      
      public function setColor(color:uint) : void
      {
         this.color = color;
         blockSprite.removeChild(blockLabelBg);
         var blockTexture:String = "perk_textbg";
         var labelColor:* = 16777215;
         if(this.color && Sevengame.COLORS[this.color] != null)
         {
            blockTexture = Sevengame.COLORS[this.color].perk_texture;
            labelColor = uint(Sevengame.COLORS[this.color].perk_title_color);
         }
         blockLabelBg = app.assets.getTextureAsImage(blockTexture);
         blockLabelBg.width = 64 * app.config.stageScaleY;
         blockLabelBg.height = 27 * app.config.stageScaleY;
         blockLabelBg.x = -2 * app.config.stageScaleY;
         blockLabelBg.y = -(blockLabelBg.height + 3 * app.config.stageScaleY);
         blockSprite.addChildAt(blockLabelBg,0);
         blockLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",20 * app.config.stageScaleY,labelColor,"center",-4);
      }
      
      public function incrAmount() : void
      {
         if(!isActive && this.currentAmount + 1 <= this.maxAmount)
         {
            this.setAmount(this.currentAmount + 1);
         }
      }
      
      public function decrAmount() : void
      {
         if(isActive && this.currentAmount - 1 >= 0)
         {
            this.setAmount(this.currentAmount - 1);
         }
      }
      
      public function used() : void
      {
         if(isActive)
         {
            this.setAmount(0);
         }
      }
      
      public function setAmount(amount:Number) : void
      {
         currentAmount = amount;
         blockLabel.text = this.currentAmount + "/" + this.maxAmount;
         TweenMax.killTweensOf(blockLabel);
         TweenMax.to(blockLabel,0.2,{
            "scaleX":1.6,
            "scaleY":1.6
         });
         TweenMax.to(blockLabel,0.2,{
            "delay":0.2,
            "scaleX":1,
            "scaleY":1
         });
         if(this.currentAmount == this.maxAmount)
         {
            app.gamelevelsModel.dispatchPerkActive(this.gameSettings.kind);
            this.isActive = true;
            this.startReadyAnimation();
         }
         else if(this.currentAmount == 0)
         {
            app.gamelevelsModel.dispatchPerkInactive(this.gameSettings.kind);
            isActive = false;
         }
      }
      
      private function startReadyAnimation() : void
      {
         if(!this.isActive)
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
                              "onComplete":startReadyAnimation
                           });
                        }
                     });
                  }
               });
            }
         });
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         TweenMax.killTweensOf(this);
         TweenMax.killTweensOf(blockLabel);
         TweenMax.killTweensOf(block);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

