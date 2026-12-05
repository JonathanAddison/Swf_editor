package de.sponsorads.thesign.view.components.chat.entries
{
   import com.greensock.TweenLite;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import flash.geom.Rectangle;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class ChatMessageStatus extends ChatEntry implements IChatEntry
   {
      
      private var _status:String;
      
      private var _inactiveEntry:Boolean = false;
      
      private var initialized:Boolean = false;
      
      private var transitionTween:TweenLite;
      
      private var bubbleSprite:Sprite;
      
      private var bubble:Image;
      
      private var bubble_label:Label;
      
      public function ChatMessageStatus(node:Object)
      {
         super();
         this._type = "textstatus";
         this.node = node;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         bubbleSprite = new Sprite();
         bubbleSprite.x = 0;
         bubbleSprite.y = 0;
         addChild(bubbleSprite);
         bubble = app.assets.getTextureAsImage("dayentry_bg");
         bubble.width = app.config.stageWidth * 0.3;
         bubble.height = 85 * app.config.stageScaleY;
         bubble.x = 0;
         bubble.y = 0;
         bubble.scale9Grid = new Rectangle(15,15,15,15);
         bubble.alignPivot("left","top");
         bubbleSprite.addChild(bubble);
         bubble_label = new Label();
         bubble_label.height = 30 * app.config.stageScaleY;
         bubble_label.x = 16 * app.config.stageScaleX;
         bubble_label.y = 12 * app.config.stageScaleY;
         bubble_label.text = "";
         bubble_label.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",25 * app.config.stageScaleY,16777215,"right",-4);
         bubble_label.textRendererProperties.wordWrap = false;
         bubble_label.textRendererProperties.textFormat.align = "center";
         bubble_label.alignPivot("left","top");
         bubbleSprite.addChild(bubble_label);
         setBubbleText(app.langModel.getLang(node.nodePayload["text_id"]));
         this.touchable = false;
      }
      
      public function setBubbleText(text:String) : void
      {
         bubble_label.text = text;
         bubble_label.validate();
         bubble_label.alignPivot("left","top");
         bubble.width = bubble_label.x * 2 + bubble_label.width + 2;
         bubble.height = bubble_label.y * 2 + bubble_label.height - 9;
         this.alignPivot("center","top");
         this.x = app.config.stageWidth * 0.5;
      }
      
      public function updateTime(day:int) : void
      {
      }
      
      public function show() : void
      {
         var delay:Number = NaN;
         this.status = "listEntryIsVisible";
         if(this.initialized)
         {
            delay = 0;
         }
         else
         {
            delay = 0;
         }
         if(delay > 0)
         {
            if(this.transitionTween != null)
            {
               this.transitionTween.kill();
            }
            this.alpha = 0;
            this.transitionTween = TweenLite.to(this,delay,{"alpha":1});
         }
         else
         {
            this.alpha = 1;
         }
         if(!this.initialized)
         {
            this.initialized = true;
         }
         this.visible = true;
      }
      
      public function hide() : void
      {
         this.status = "listEntryIsHidden";
         if(this.initialized)
         {
            if(false)
            {
               if(this.transitionTween != null)
               {
                  this.transitionTween.kill();
               }
               this.transitionTween = TweenLite.to(this,0,{
                  "alpha":0,
                  "onComplete":hideFinished
               });
            }
            else
            {
               this.alpha = 0;
               this.hideFinished();
            }
         }
         else
         {
            this.hideFinished();
         }
      }
      
      private function hideFinished() : void
      {
         this.visible = false;
      }
      
      public function get status() : String
      {
         return this._status;
      }
      
      public function set status(value:String) : void
      {
         this._status = value;
      }
      
      public function get inactiveEntry() : Boolean
      {
         return this._inactiveEntry;
      }
      
      public function set inactiveEntry(value:Boolean) : void
      {
         this._inactiveEntry = value;
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         if(this.transitionTween != null)
         {
            this.transitionTween = null;
            TweenLite.killTweensOf(this);
         }
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
      
      public function refreshContent() : void
      {
      }
   }
}

