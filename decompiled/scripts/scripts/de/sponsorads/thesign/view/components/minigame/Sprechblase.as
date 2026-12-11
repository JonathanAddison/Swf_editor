package de.sponsorads.thesign.view.components.minigame
{
   import com.greensock.TweenMax;
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import flash.geom.Rectangle;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class Sprechblase extends MainView
   {
      
      public static const MAX_WIDTH:Number = 300;
      
      public static const PADDING_LABEL_X:Number = 10;
      
      public static const PADDING_LABEL_Y:Number = 20;
      
      private var direction:String;
      
      private var defaultScaleX:Number;
      
      private var defaultScaleY:Number;
      
      private var defaultSpriteWidth:Number;
      
      private var sprechblaseSprite:Sprite;
      
      private var bg:Image;
      
      private var arrow:Image;
      
      private var textLabel:Label;
      
      public function Sprechblase(param1:String)
      {
         super();
         this.direction = param1;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         sprechblaseSprite = new Sprite();
         sprechblaseSprite.x = 0;
         sprechblaseSprite.y = 0;
         addChild(sprechblaseSprite);
         bg = app.assets.getTextureAsImage("sprechblase_bg");
         bg.width = 130 * app.config.stageScaleY;
         bg.height = 68 * app.config.stageScaleY;
         bg.x = 0;
         bg.y = 0;
         bg.scale9Grid = new Rectangle(15,15,15,15);
         sprechblaseSprite.addChild(bg);
         if(this.direction == "right")
         {
            arrow = app.assets.getTextureAsImage("sprechblase_pfeil_rechts");
         }
         else
         {
            arrow = app.assets.getTextureAsImage("sprechblase_pfeil_links");
         }
         arrow.width = 18 * app.config.stageScaleY;
         arrow.height = 22 * app.config.stageScaleY;
         arrow.x = 0;
         arrow.y = 0;
         sprechblaseSprite.addChild(arrow);
         arrow.scaleY *= -1;
         arrow.alignPivot("left","center");
         textLabel = new Label();
         textLabel.text = "";
         textLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",20 * app.config.stageScaleY,0,"center",2);
         textLabel.textRendererProperties.wordWrap = true;
         sprechblaseSprite.addChild(textLabel);
         if(this.direction == "right")
         {
            bg.x = 0;
            bg.y = 0;
            arrow.x = bg.x + bg.width - 1 * app.config.stageScaleY;
            arrow.y = bg.height * 0.5;
            sprechblaseSprite.alignPivot("right","top");
            sprechblaseSprite.x = sprechblaseSprite.width;
         }
         else
         {
            arrow.x = 0;
            arrow.y = bg.height * 0.5;
            bg.x = arrow.x + arrow.width - 3 * app.config.stageScaleY;
            bg.y = 0;
            sprechblaseSprite.alignPivot("left","top");
            sprechblaseSprite.x = 0;
         }
         textLabel.x = bg.x + 10 * app.config.stageScaleY;
         textLabel.y = bg.y + 20 * app.config.stageScaleY;
         sprechblaseSprite.visible = false;
         this.touchable = false;
         defaultScaleX = this.scaleX;
         defaultScaleY = this.scaleY;
         defaultSpriteWidth = sprechblaseSprite.width;
      }
      
      public function show(param1:String) : void
      {
         textLabel.text = param1;
         textLabel.validate();
         bg.width = Math.min((300 + 10 * 2) * app.config.stageScaleY,textLabel.width + 10 * 2 * app.config.stageScaleY);
         textLabel.width = bg.width - 10 * 2 * app.config.stageScaleY;
         textLabel.validate();
         bg.height = textLabel.height + 20 * 2 * app.config.stageScaleY;
         if(this.direction == "right")
         {
            arrow.x = bg.x + bg.width - 1 * app.config.stageScaleY;
         }
         TweenMax.killTweensOf(sprechblaseSprite);
         sprechblaseSprite.visible = true;
         TweenMax.fromTo(sprechblaseSprite,0.6,{
            "width":0,
            "alpha":0
         },{
            "width":defaultSpriteWidth,
            "alpha":1
         });
         TweenMax.to(sprechblaseSprite,0,{
            "delay":6,
            "onComplete":hide
         });
      }
      
      public function hide() : void
      {
         TweenMax.to(sprechblaseSprite,0.6,{
            "width":0,
            "alpha":0,
            "onComplete":hideFinished
         });
      }
      
      private function hideFinished() : void
      {
         sprechblaseSprite.visible = false;
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         TweenMax.killTweensOf(sprechblaseSprite);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

