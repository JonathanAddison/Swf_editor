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
   
   public class Sticker extends ChatEntry implements IChatEntry
   {
      
      private const NAME_PADDING:Number = 10;
      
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
      
      private var timeSprite:Sprite;
      
      private var nameSprite:Sprite;
      
      private var nameBubble:Image;
      
      private var nameArrow:Image;
      
      private var name_label:Label;
      
      private var avatar:ChatEntryAvatar;
      
      private var bubble:Image;
      
      private var time_label:Label;
      
      private var sticker:Image;
      
      public function Sticker(node:Object, sound:Boolean = true, showArrow:Boolean = true, gap:Number = 0)
      {
         super();
         this._type = "sticker";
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
         addChild(bubbleSprite);
         timeSprite = new Sprite();
         bubbleSprite.addChild(timeSprite);
         bubble = app.assets.getTextureAsImage("message_bg");
         bubble.width = 1;
         bubble.height = 1;
         bubble.x = 0;
         bubble.y = 0;
         bubble.scale9Grid = new Rectangle(25,25,25,25);
         bubble.alignPivot("left","top");
         timeSprite.addChild(bubble);
         if(node.nodePayload.side == null || node.nodePayload.side == "left")
         {
            if(this.chatType != null && this.chatTypeChapter.is_groupchat == "1")
            {
               nameSprite = new Sprite();
               nameSprite.x = 0;
               nameSprite.y = 0;
               bubbleSprite.addChild(nameSprite);
               nameArrow = app.assets.getTextureAsImage("bubble_arrow");
               nameArrow.width = 24 * app.config.stageScaleY;
               nameArrow.height = 20 * app.config.stageScaleY;
               nameArrow.x = 11;
               nameArrow.y = 10;
               nameSprite.addChild(nameArrow);
               nameBubble = app.assets.getTextureAsImage("message_bg");
               nameBubble.width = (app.config.stageWidth - nameSprite.x) * 0.85;
               nameBubble.height = 134;
               nameBubble.x = nameArrow.width + 7;
               nameBubble.y = 0;
               nameBubble.scale9Grid = new Rectangle(25,25,25,25);
               nameBubble.alignPivot("left","top");
               nameSprite.addChild(nameBubble);
               nameSprite.swapChildren(nameArrow,nameBubble);
               if(!this.showArrow)
               {
                  nameArrow.visible = false;
               }
               name_label_color = 12570728;
               if(chatType.color_groupchat != null && chatType.color_groupchat != "null" && chatType.color_groupchat != "")
               {
                  name_label_color = int(uint(chatType.color_groupchat));
               }
               name_label = new Label();
               name_label.x = nameBubble.x + 10 * app.config.stageScaleY;
               name_label.y = nameBubble.y + 10 * app.config.stageScaleY;
               name_label.text = app.langModel.getLang(this.chatType.name);
               name_label.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",26 * app.config.stageScaleY,name_label_color,"left",2);
               name_label.textRendererProperties.wordWrap = true;
               name_label.alignPivot("left","top");
               nameSprite.addChild(name_label);
               name_label.validate();
               if(name_label.width < nameBubble.width)
               {
                  nameBubble.width = Math.max(10 * 2 * app.config.stageScaleX,name_label.width + 10 * 2 * app.config.stageScaleX);
               }
               else if(name_label.width > nameBubble.width)
               {
                  name_label.width = nameBubble.width - 10 * 2 * app.config.stageScaleX;
               }
               nameBubble.height = name_label.height + name_label.y * 2;
            }
         }
         sticker = app.assets.getTextureAsImage(node.nodePayload.filename);
         sticker.width = 250 * app.config.stageScaleY;
         sticker.height = 250 * app.config.stageScaleY;
         if(nameSprite != null)
         {
            sticker.x = nameSprite.x + nameBubble.x;
            sticker.y = nameSprite.y + nameSprite.height + 5 * app.config.stageScaleY;
         }
         else
         {
            sticker.x = 0;
            sticker.y = 0;
         }
         bubbleSprite.addChild(sticker);
         if(node.nodePayload.side == null || node.nodePayload.side == "right")
         {
            bubbleSprite.alignPivot("right","top");
            if(avatar != null)
            {
               bubbleSprite.x = avatar.x - (avatar.width + 20 * app.config.stageScaleY);
            }
            else
            {
               bubbleSprite.x = app.config.stageWidth - 20 * app.config.stageScaleY;
            }
         }
         else if(this.chatType != null && this.chatTypeChapter.is_groupchat == "1")
         {
            bubbleSprite.x = 90 * app.config.stageScaleY;
         }
         else
         {
            bubbleSprite.x = 20 * app.config.stageScaleY;
         }
         bubbleSprite.y = 0;
         time_label = new Label();
         time_label.x = 5 * app.config.stageScaleY;
         time_label.y = 5 * app.config.stageScaleY;
         time_label.text = app.nodesModel.getChatEntryTime(this.node,int(app.settingsModel.getSetting("current_day")));
         time_label.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",20 * app.config.stageScaleY,8618885,"right",2);
         time_label.textRendererProperties.wordWrap = false;
         timeSprite.addChild(time_label);
         time_label.validate();
         bubble.width = time_label.width + time_label.x * 2;
         bubble.height = time_label.height + time_label.y * 2;
         if(node.nodePayload.side == null || node.nodePayload.side == "right")
         {
            timeSprite.alignPivot("right","top");
            timeSprite.x = sticker.width;
         }
         else
         {
            timeSprite.alignPivot("right","top");
            timeSprite.x = sticker.x + sticker.width;
         }
         timeSprite.y = bubbleSprite.y + bubbleSprite.height + 5 * app.config.stageScaleY;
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
      
      private function setAvatar() : void
      {
         if(node.nodePayload.side == null || node.nodePayload.side == "right")
         {
            return;
         }
         if(this.chatType == null || this.chatTypeChapter.is_groupchat != "1" || !this.showArrow)
         {
            return;
         }
         if(avatar && this.contains(avatar))
         {
            this.removeChild(avatar);
         }
         avatar = new ChatEntryAvatar(this.chatType,this.chatTypeChapter);
         addChild(avatar);
         if(node.nodePayload.side == null || node.nodePayload.side == "right")
         {
            avatar.alignPivot("right","top");
            avatar.x = app.config.stageWidth;
         }
         else
         {
            avatar.x = 0;
         }
         avatar.y = 0;
      }
      
      private function playSound() : void
      {
         if(sound)
         {
            app.playSound("message_annie");
         }
      }
      
      public function updateTime(day:int) : void
      {
         time_label.text = app.nodesModel.getChatEntryTime(this.node,day);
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
         this.dispatchEventWith("pictureIsReady",false,{"node":node});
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
      }
   }
}

