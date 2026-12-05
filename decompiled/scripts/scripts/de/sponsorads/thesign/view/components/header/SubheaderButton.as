package de.sponsorads.thesign.view.components.header
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   
   public class SubheaderButton extends MainView
   {
      
      public static const BUTTON_CLICKED:String = "buttonWasClicked";
      
      private var color_active:uint = 0;
      
      private var color_inactive:uint = 8695979;
      
      private var is_active:Boolean = false;
      
      private var bg:Image;
      
      public var badge:SubheaderBadge;
      
      private var btnLabel:Label;
      
      private var bg_active:Image;
      
      private var btnSprite:Sprite;
      
      public function SubheaderButton()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         bg = app.assets.getTextureAsImage("trans_white");
         bg.alpha = 0;
         addChild(bg);
         btnSprite = new Sprite();
         btnSprite.x = 0;
         btnSprite.y = 0;
         addChild(btnSprite);
         bg_active = app.assets.getTextureAsImage("bg");
         bg_active.height = 90 * app.config.stageScaleY - 33 * app.config.stageScaleY;
         bg_active.x = 0;
         bg_active.y = 2;
         bg_active.alpha = 0;
         btnSprite.addChild(bg_active);
         btnLabel = new Label();
         btnLabel.y = 25 * app.config.stageScaleY;
         btnLabel.text = "";
         btnLabel.textRendererProperties.wordWrap = true;
         btnLabel.alignPivot("left","top");
         btnSprite.addChild(btnLabel);
         badge = new SubheaderBadge();
         badge.x = 0;
         badge.y = 25 * app.config.stageScaleY;
         btnSprite.addChild(badge);
         setActive(false);
      }
      
      public function getRealX() : Number
      {
         return this.x + btnSprite.x;
      }
      
      public function getRealWidth() : Number
      {
         if(badge.visible)
         {
            return badge.x + badge.width;
         }
         return btnLabel.x + btnLabel.width;
      }
      
      private function touchHandler(evt:TouchEvent) : void
      {
         var touch:Touch = evt.getTouch(this);
         if(touch != null)
         {
            if(touch.phase == "ended")
            {
               setActive(false);
            }
            else
            {
               setActive(true);
            }
         }
      }
      
      public function setActive(bool:Boolean) : void
      {
         this.is_active = bool;
         if(this.is_active)
         {
            btnLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",28 * app.config.stageScaleY,this.color_active,"center",-4);
         }
         else
         {
            btnLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",28 * app.config.stageScaleY,this.color_inactive,"center",-4);
         }
         badge.setActive(this.is_active);
      }
      
      public function setColor(activeColor:uint, inactiveColor:uint) : void
      {
         this.color_active = activeColor;
         this.color_inactive = inactiveColor;
         this.setActive(this.is_active);
      }
      
      public function setText(text:String) : void
      {
         btnLabel.text = text;
         btnLabel.validate();
         badge.x = btnLabel.width + 6 * app.config.stageScaleY;
         bg_active.width = badge.x + badge.width;
         bg.x = 0;
         bg.y = -10 * app.config.stageScaleY;
         bg.width = bg_active.width + 70 * app.config.stageScaleX;
         bg.height = 90 * app.config.stageScaleY;
         bg.alpha = 0;
         btnSprite.x = 35 * app.config.stageScaleX;
      }
      
      public function setBadge(text:String) : void
      {
         if(text == null || text == "")
         {
            badge.visible = false;
         }
         else
         {
            badge.setBadge(text);
            badge.visible = true;
         }
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         btnSprite.removeChild(badge);
         badge.dispose();
         badge = null;
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

