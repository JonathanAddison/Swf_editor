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
      
      public function Decision(param1:Object)
      {
         super();
         this.node = param1;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         var _loc2_:Image = null;
         var _loc3_:uint = 0;
         this.removeEventListener("addedToStage",onAddedToStage);
         _loc2_ = app.assets.getTextureAsImage("bg_chat");
         _loc2_.width = app.config.stageWidth;
         _loc2_.height = 1;
         _loc2_.x = 0;
         _loc2_.y = 0;
         _loc2_.alpha = 0;
         _loc2_.touchable = false;
         this.addChild(_loc2_);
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
               _loc3_ = 16777215;
            }
            else
            {
               _loc3_ = 16777215;
            }
            decision_label = new Label();
            decision_label.x = 20 * app.config.stageScaleY;
            decision_label.y = bubble.y + 20 * app.config.stageScaleY;
            decision_label.text = "";
            decision_label.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",29 * app.config.stageScaleY,_loc3_,"left",2);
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
      
      private function setSmileys(param1:Boolean) : void
      {
         var _loc3_:int = 0;
         var _loc5_:Image = null;
         var _loc2_:int = 0;
         var _loc4_:int = 0;
         if(node.nodePayload["text_smiley"] != null && node.nodePayload["text_smiley"] != "null" && node.nodePayload["text_smiley"] != "")
         {
            smileySprite = new Sprite();
            bubbleSprite.addChild(smileySprite);
            _loc3_ = 1;
            if(node.nodePayload["text_smileycount"] != null && node.nodePayload["text_smileycount"] != "null" && node.nodePayload["text_smileycount"] != "")
            {
               _loc3_ = int(node.nodePayload["text_smileycount"]);
            }
            _loc2_ = 0;
            _loc4_ = 0;
            while(_loc4_ < _loc3_)
            {
               _loc5_ = app.assets.getTextureAsImage(node.nodePayload["text_smiley"]);
               if(_loc3_ == 1 && param1)
               {
                  _loc5_.width = 92 * app.config.stageScaleY;
                  _loc5_.height = 92 * app.config.stageScaleY;
               }
               else
               {
                  _loc5_.width = 46 * app.config.stageScaleY;
                  _loc5_.height = 46 * app.config.stageScaleY;
               }
               _loc5_.x = _loc2_;
               _loc5_.y -= 10 * app.config.stageScaleY;
               smileySprite.addChild(_loc5_);
               _loc2_ = _loc5_.x + _loc5_.width + 4 * app.config.stageScaleY;
               _loc4_++;
            }
         }
      }
      
      public function setDecisionText(param1:String) : void
      {
         param1 = StringUtil.trim(param1);
         var _loc3_:String = "";
         if(param1 != "")
         {
            _loc3_ = app.langModel.getLang(param1,true);
         }
         setSmileys(_loc3_ == "");
         decision_label.text = _loc3_;
         decision_label.alignPivot("left","top");
         decision_label.validate();
         var _loc4_:Number = 0;
         var _loc2_:Number = decision_label.width;
         if(smileySprite != null)
         {
            _loc4_ = smileySprite.x + smileySprite.width;
            _loc2_ += _loc4_;
         }
         if(_loc2_ < bubble.width)
         {
            bubble.width = _loc2_ + 40 * app.config.stageScaleX;
         }
         else if(_loc2_ > bubble.width)
         {
            decision_label.width = bubble.width - 40 * app.config.stageScaleX;
         }
         if(smileySprite != null)
         {
            smileySprite.x = decision_label.x + decision_label.width + 5 * app.config.stageScaleY;
            smileySprite.y = decision_label.y - 2 * app.config.stageScaleY;
         }
         decision_label.validate();
         var _loc5_:Number = decision_label.y * 2 + decision_label.height;
         if(smileySprite && smileySprite.y + smileySprite.height > _loc5_)
         {
            _loc5_ = smileySprite.y + smileySprite.height;
         }
         bubble.height = _loc5_;
         bubbleSprite.alignPivot("right","top");
         bubbleSprite.x = app.config.stageWidth - (24 * app.config.stageScaleY + 7);
         bubbleSprite.y = 12 * app.config.stageScaleY;
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

