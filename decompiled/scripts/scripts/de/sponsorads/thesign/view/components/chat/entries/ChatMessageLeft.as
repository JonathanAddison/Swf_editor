package de.sponsorads.thesign.view.components.chat.entries
{
   import com.greensock.TweenLite;
   import com.greensock.TweenMax;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import flash.geom.Rectangle;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   import starling.utils.StringUtil;
   
   public class ChatMessageLeft extends ChatEntry implements IChatEntry
   {
      
      private const NAME_PADDING:Number = 3;
      
      private const BUBBLE_PADDING:Number = 15;
      
      private var _status:String;
      
      private var _inactiveEntry:Boolean = false;
      
      private var initialized:Boolean = false;
      
      private var transitionTween:TweenLite;
      
      private var showArrow:Boolean;
      
      private var sound:Boolean;
      
      private var chatType:Object;
      
      private var chatTypeChapter:Object;
      
      private var bubbleSprite:Sprite;
      
      private var avatar:ChatEntryAvatar;
      
      private var bubble_arrow:Image;
      
      private var bubble:Image;
      
      private var name_label:Label;
      
      private var time_label:Label;
      
      private var bubble_label:Label;
      
      private var smileySprite:Sprite;
      
      public function ChatMessageLeft(node:Object, sound:Boolean = true, showArrow:Boolean = true, gap:Number = 0)
      {
         super();
         this._type = "message";
         this.node = node;
         this.chatTypeChapter = app.chatTypesModel.getTypeById(this.node.chat_type_id);
         if(this.node.nodePayload.chat_type_id != null)
         {
            this.chatType = app.chatTypesModel.getTypeById(this.node.nodePayload.chat_type_id);
         }
         if(this.node.nodePayload.chat_type_id == null || this.chatType == null)
         {
            this.chatType = this.chatTypeChapter;
         }
         this.sound = sound;
         this.showArrow = showArrow;
         this._gap = gap;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         var name_label_color:int = 0;
         this.removeEventListener("addedToStage",onAddedToStage);
         this.setAvatar();
         bubbleSprite = new Sprite();
         if(this.chatType != null && this.chatTypeChapter.is_groupchat == "1")
         {
            bubbleSprite.x = 90 * app.config.stageScaleY;
         }
         else
         {
            bubbleSprite.x = 0;
         }
         bubbleSprite.y = 0;
         addChild(bubbleSprite);
         bubble_arrow = app.assets.getTextureAsImage("bubble_arrow");
         bubble_arrow.width = 24 * app.config.stageScaleY;
         bubble_arrow.height = 20 * app.config.stageScaleY;
         bubble_arrow.x = 11;
         bubble_arrow.y = 15;
         bubbleSprite.addChild(bubble_arrow);
         if(!this.showArrow)
         {
            bubble_arrow.visible = false;
         }
         bubble = app.assets.getTextureAsImage("message_bg");
         if(this.chatType != null && this.chatTypeChapter.is_groupchat == "1")
         {
            bubble.width = (app.config.stageWidth - bubbleSprite.x) * 0.89;
         }
         else
         {
            bubble.width = (app.config.stageWidth - bubbleSprite.x) * 0.85;
         }
         bubble.height = 134;
         bubble.x = bubble_arrow.width + 7;
         bubble.y = 0;
         bubble.scale9Grid = new Rectangle(25,25,25,25);
         bubble.alignPivot("left","top");
         bubbleSprite.addChild(bubble);
         bubbleSprite.swapChildren(bubble_arrow,bubble);
         if(this.chatType != null && this.chatTypeChapter.is_groupchat == "1")
         {
            name_label_color = 12570728;
            if(chatType.color_groupchat != null && chatType.color_groupchat != "null" && chatType.color_groupchat != "")
            {
               name_label_color = int(uint(chatType.color_groupchat));
            }
            name_label = new Label();
            name_label.y = bubble.y + 15 * app.config.stageScaleY;
            name_label.text = "";
            name_label.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",26 * app.config.stageScaleY,name_label_color,"left",2);
            name_label.textRendererProperties.wordWrap = true;
            name_label.alignPivot("left","top");
            bubbleSprite.addChild(name_label);
         }
         bubble_label = new Label();
         if(name_label != null)
         {
            bubble_label.y = name_label.y + 3 * app.config.stageScaleY;
         }
         else
         {
            bubble_label.y = bubble.y + 15 * app.config.stageScaleY;
         }
         bubble_label.text = "";
         bubble_label.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",29 * app.config.stageScaleY,16777215,"left",4);
         bubble_label.textRendererProperties.wordWrap = true;
         bubble_label.alignPivot("left","top");
         bubbleSprite.addChild(bubble_label);
         time_label = new Label();
         time_label.x = 0;
         time_label.y = 0;
         time_label.text = app.nodesModel.getChatEntryTime(this.node,int(app.settingsModel.getSetting("current_day")));
         time_label.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",20 * app.config.stageScaleY,8618885,"right",2);
         time_label.textRendererProperties.wordWrap = false;
         bubbleSprite.addChild(time_label);
         time_label.alignPivot("right","top");
         setBubbleText(node.nodePayload["text_id"]);
         bubbleSprite.visible = false;
         if(avatar != null)
         {
            avatar.visible = false;
            this.touchable = true;
         }
         else
         {
            this.touchable = false;
         }
         playSound();
         this.hide();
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
               smiley.y = 0;
               smileySprite.addChild(smiley);
               smileyX = smiley.x + smiley.width + 2 * app.config.stageScaleY;
               i++;
            }
         }
      }
      
      private function setAvatar() : void
      {
         if(this.chatType == null || this.chatTypeChapter.is_groupchat != "1" || !this.showArrow)
         {
            return;
         }
         if(avatar && this.contains(avatar))
         {
            this.removeChild(avatar);
         }
         avatar = new ChatEntryAvatar(this.chatType,this.chatTypeChapter);
         avatar.x = 0;
         avatar.y = 0;
         addChild(avatar);
      }
      
      private function playSound() : void
      {
         if(sound)
         {
            app.playSound("message_annie");
         }
      }
      
      public function setBubbleText(text_id:String) : void
      {
         text_id = StringUtil.trim(text_id);
         var bubbleText:String = "";
         if(text_id != "")
         {
            bubbleText = app.langModel.getLang(text_id,true);
         }
         setSmileys(bubbleText == "");
         bubble_label.text = bubbleText;
         bubble_label.validate();
         bubble_label.alignPivot("left","top");
         var smileyWidth:Number = 0;
         var nameWidth:Number = 0;
         var bubbleContentWidth:Number = bubble_label.width;
         if(smileySprite != null)
         {
            smileyWidth = smileySprite.x + smileySprite.width;
            bubbleContentWidth += smileyWidth;
         }
         if(name_label != null)
         {
            name_label.text = app.langModel.getLang(this.chatType.name);
            name_label.validate();
            name_label.x = bubble.x + 25 * app.config.stageScaleX;
            nameWidth = name_label.x + name_label.width;
            if(nameWidth > bubbleContentWidth)
            {
               bubbleContentWidth = nameWidth;
            }
         }
         if(name_label != null)
         {
            bubble_label.x = name_label.x;
            bubble_label.y = name_label.y + name_label.height + 5;
         }
         else
         {
            bubble_label.x = bubble.x + 25 * app.config.stageScaleX;
         }
         if(bubbleContentWidth < bubble.width)
         {
            bubble.width = Math.max(time_label.width + 40 * app.config.stageScaleX,bubbleContentWidth + 40 * app.config.stageScaleX);
         }
         else if(bubbleContentWidth > bubble.width)
         {
            bubble_label.width = bubble.width - smileyWidth - 40 * app.config.stageScaleX;
         }
         bubble_label.validate();
         if(smileySprite != null)
         {
            smileySprite.x = bubble_label.x + bubble_label.width + 5 * app.config.stageScaleY;
            smileySprite.y = bubble_label.y - 8 * app.config.stageScaleY;
         }
         time_label.validate();
         time_label.x = bubble.x + bubble.width - time_label.width - 20 * app.config.stageScaleX;
         if(smileySprite != null)
         {
            time_label.y = Math.max(bubble_label.y + bubble_label.height,smileySprite.y + smileySprite.height) + 3;
            bubble.height = time_label.y + time_label.height + 16 * app.config.stageScaleY;
         }
         else
         {
            time_label.y = bubble_label.y + bubble_label.height + 3;
            bubble.height = time_label.y + time_label.height + 13 * app.config.stageScaleY;
         }
      }
      
      public function updateTime(day:int) : void
      {
         time_label.text = app.nodesModel.getChatEntryTime(this.node,day);
         setBubbleText(node.nodePayload["text_id"]);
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
            if(this.sound && !app.settingsModel.isSkipDelayActive())
            {
               TweenMax.fromTo(bubbleSprite,0.6,{"y":150 * app.config.stageScaleY},{
                  "delay":0,
                  "y":0
               });
               if(this.avatar != null)
               {
                  TweenMax.fromTo(avatar,0.6,{"y":150 * app.config.stageScaleY},{
                     "delay":0,
                     "y":0
                  });
               }
            }
            this.initialized = true;
         }
         this.bubbleSprite.visible = true;
         this.bubbleSprite.scaleY = 1;
         if(this.avatar != null)
         {
            this.avatar.visible = true;
            this.avatar.scaleY = 1;
            this.avatar.setTouchEvent(true);
         }
         this.visible = true;
      }
      
      public function hide() : void
      {
         this.status = "listEntryIsHidden";
         if(this.avatar != null)
         {
            this.avatar.setTouchEvent(false);
         }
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
         app.log("refreshContent (" + node.id + "). " + node.nodePayload["text_id"]);
         setBubbleText(node.nodePayload["text_id"]);
      }
   }
}

