package de.sponsorads.thesign.view.components.chat
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import flash.geom.Rectangle;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   import starling.utils.StringUtil;
   
   public class Decision extends MainView
   {
      
      private var bubbleSprite:Sprite;
      
      private var bubble:Image;
      
      private var arrow_left:Image;
      
      private var decision_label:Label;
      
      private var fileContainer:FileContainer;
      
      private var smileySprite:Sprite;
      
      public var node:Object;
      
      public function Decision(node:Object)
      {
         super();
         this.node = node;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         var img:Image = null;
         var textColor:uint = 0;
         this.removeEventListener("addedToStage",onAddedToStage);
         img = app.assets.getTextureAsImage("bg_chat");
         img.width = app.config.stageWidth;
         img.height = 1;
         img.x = 0;
         img.y = 0;
         img.alpha = 0;
         img.touchable = false;
         this.addChild(img);
         if(this.node.type == "decision" || this.node.type == "stop")
         {
            bubbleSprite = new Sprite();
            bubbleSprite.x = 0;
            bubbleSprite.y = 0;
            addChild(bubbleSprite);
            if(this.node.type == "decision")
            {
               bubble = app.assets.getTextureAsImage("message_right_bg");
            }
            else
            {
               bubble = app.assets.getTextureAsImage("message_stop_bg");
            }
            bubble.width = app.config.stageWidth * 0.85;
            bubble.x = 0;
            bubble.y = 0;
            bubble.scale9Grid = new Rectangle(25,25,25,25);
            bubble.alignPivot("left","top");
            bubbleSprite.addChild(bubble);
            if(this.node.type == "decision")
            {
               textColor = 16777215;
            }
            else
            {
               textColor = 16777215;
            }
            decision_label = new Label();
            decision_label.x = 20 * app.config.stageScaleY;
            decision_label.y = bubble.y + 20 * app.config.stageScaleY;
            decision_label.text = "";
            decision_label.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",29 * app.config.stageScaleY,textColor,"left",2);
            decision_label.textRendererProperties.wordWrap = true;
            decision_label.alignPivot("left","top");
            bubbleSprite.addChild(decision_label);
            if(this.node.type == "decision")
            {
               setDecisionText(node.nodePayload["text_id"]);
            }
            else
            {
               setDecisionText(node.nodePayload["text_token"]);
            }
         }
         else
         {
            fileContainer = new FileContainer(node);
            addChild(fileContainer);
            fileContainer.scaleX = 0.7;
            fileContainer.scaleY = 0.7;
            fileContainer.alignPivot("center","center");
            fileContainer.x = app.config.stageWidth * 0.5;
            fileContainer.y = 15 * app.config.stageScaleY;
         }
      }
      
      private function setSmileys(notext:Boolean) : void
      {
         var smileyCount:int = 0;
         var smiley:Image = null;
         var smileyX:int = 0;
         var i:int = 0;
         if(node.nodePayload["text_smiley"] != null && node.nodePayload["text_smiley"] != "null" && node.nodePayload["text_smiley"] != "")
         {
            smileySprite = new Sprite();
            bubbleSprite.addChild(smileySprite);
            smileyCount = 1;
            if(node.nodePayload["text_smileycount"] != null && node.nodePayload["text_smileycount"] != "null" && node.nodePayload["text_smileycount"] != "")
            {
               smileyCount = int(node.nodePayload["text_smileycount"]);
            }
            smileyX = 0;
            for(i = 0; i < smileyCount; )
            {
               smiley = app.assets.getTextureAsImage(node.nodePayload["text_smiley"]);
               if(smileyCount == 1 && notext)
               {
                  smiley.width = 92 * app.config.stageScaleY;
                  smiley.height = 92 * app.config.stageScaleY;
               }
               else
               {
                  smiley.width = 46 * app.config.stageScaleY;
                  smiley.height = 46 * app.config.stageScaleY;
               }
               smiley.x = smileyX;
               smiley.y -= 10 * app.config.stageScaleY;
               smileySprite.addChild(smiley);
               smileyX = smiley.x + smiley.width + 4 * app.config.stageScaleY;
               i++;
            }
         }
      }
      
      public function setDecisionText(text_id:String) : void
      {
         text_id = StringUtil.trim(text_id);
         var bubbleText:String = "";
         if(text_id != "")
         {
            bubbleText = app.langModel.getLang(text_id,true);
         }
         setSmileys(bubbleText == "");
         decision_label.text = bubbleText;
         decision_label.alignPivot("left","top");
         decision_label.validate();
         var smileyWidth:Number = 0;
         var bubbleContentWidth:Number = decision_label.width;
         if(smileySprite != null)
         {
            smileyWidth = smileySprite.x + smileySprite.width;
            bubbleContentWidth += smileyWidth;
         }
         if(bubbleContentWidth < bubble.width)
         {
            bubble.width = bubbleContentWidth + 40 * app.config.stageScaleX;
         }
         else if(bubbleContentWidth > bubble.width)
         {
            decision_label.width = bubble.width - 40 * app.config.stageScaleX;
         }
         if(smileySprite != null)
         {
            smileySprite.x = decision_label.x + decision_label.width + 5 * app.config.stageScaleY;
            smileySprite.y = decision_label.y - 2 * app.config.stageScaleY;
         }
         decision_label.validate();
         var bubble_height:Number = decision_label.y * 2 + decision_label.height;
         if(smileySprite && smileySprite.y + smileySprite.height > bubble_height)
         {
            bubble_height = smileySprite.y + smileySprite.height;
         }
         bubble.height = bubble_height;
         bubbleSprite.alignPivot("right","top");
         bubbleSprite.x = app.config.stageWidth - (24 * app.config.stageScaleY + 7);
         bubbleSprite.y = 12 * app.config.stageScaleY;
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

