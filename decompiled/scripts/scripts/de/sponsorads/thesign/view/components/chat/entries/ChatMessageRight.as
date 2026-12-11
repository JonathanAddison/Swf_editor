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
   
   public class ChatMessageRight extends ChatEntry implements IChatEntry
   {
      
      private const NAME_PADDING:Number = 3;
      
      private const BUBBLE_PADDING:Number = 15;
      
      private var _status:String;
      
      private var _inactiveEntry:Boolean = false;
      
      private var initialized:Boolean = false;
      
      private var transitionTween:TweenLite;
      
      private var bubbleSprite:Sprite;
      
      private var chatKind:Object;
      
      private var chatType:Object;
      
      private var chatTypeChapter:Object;
      
      private var sound:Boolean;
      
      private var showArrow:Boolean;
      
      private var delay:Number;
      
      private var avatar:ChatEntryAvatar;
      
      private var bubble_arrow:Image;
      
      private var bubble:Image;
      
      private var beziehung_label:Label;
      
      private var name_label:Label;
      
      private var time_label:Label;
      
      private var bubble_label:Label;
      
      private var tick_sent:Image;
      
      private var tick_read:Image;
      
      private var smileySprite:Sprite;
      
      public function ChatMessageRight(param1:Object, param2:Boolean = true, param3:Boolean = true, param4:Number = 0, param5:Number = 0)
      {
         super();
         this._type = "messageright";
         this.node = param1;
         this.chatTypeChapter = app.chatTypesModel.getTypeById(this.node.chat_type_id);
         if(this.node.nodePayload.chat_type_id != null)
         {
            this.chatType = app.chatTypesModel.getTypeById(this.node.nodePayload.chat_type_id);
         }
         if(this.node.nodePayload.chat_type_id == null || this.chatType == null)
         {
            this.chatType = this.chatTypeChapter;
         }
         this.chatKind = app.chatKindsModel.getKindById(Number(app.settingsModel.getSetting("current_chatkind")));
         this.sound = param2;
         this.showArrow = param3;
         this.delay = param5;
         this._gap = param4;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         var _loc2_:Object = null;
         var _loc3_:String = null;
         this.removeEventListener("addedToStage",onAddedToStage);
         bubbleSprite = new Sprite();
         bubbleSprite.x = 0;
         bubbleSprite.y = 0;
         addChild(bubbleSprite);
         bubble_arrow = app.assets.getTextureAsImage("bubble_arrow_right");
         bubble_arrow.width = 24 * app.config.stageScaleY;
         bubble_arrow.height = 20 * app.config.stageScaleY;
         bubble_arrow.x = app.config.stageWidth - 11;
         bubble_arrow.y = 15;
         bubble_arrow.alignPivot("right","top");
         bubbleSprite.addChild(bubble_arrow);
         if(!this.showArrow)
         {
            bubble_arrow.visible = false;
         }
         bubble = app.assets.getTextureAsImage("message_right_bg");
         bubble.width = app.config.stageWidth * 0.85;
         bubble.height = 134;
         bubble.x = app.config.stageWidth - (bubble_arrow.width + 7);
         bubble.y = 0;
         bubble.scale9Grid = new Rectangle(25,25,25,25);
         bubble.alignPivot("right","top");
         bubbleSprite.addChild(bubble);
         bubbleSprite.swapChildren(bubble_arrow,bubble);
         if(this.chatKind != null)
         {
            bubble.width = (app.config.stageWidth - 90 * app.config.stageScaleY) * 0.85;
            bubble_arrow.x -= 90 * app.config.stageScaleY;
            bubble.x -= 90 * app.config.stageScaleY;
         }
         if(this.chatKind != null)
         {
            name_label = new Label();
            name_label.y = bubble.y + 15 * app.config.stageScaleY;
            name_label.text = "";
            name_label.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",26 * app.config.stageScaleY,12570728,"left",2);
            name_label.textRendererProperties.wordWrap = true;
            name_label.alignPivot("left","top");
            bubbleSprite.addChild(name_label);
         }
         bubble_label = new Label();
         if(this.chatKind != null)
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
         beziehung_label = new Label();
         beziehung_label.x = 0;
         beziehung_label.y = 0;
         if(node.nodePayload["beziehungsstatus"] == null || node.nodePayload["beziehungsstatus"] == 0)
         {
            beziehung_label.visible = false;
         }
         else
         {
            _loc2_ = null;
            _loc3_ = "";
            if(node.nodePayload["beziehungsstatus_chattypeid"])
            {
               _loc2_ = app.chatTypesModel.getTypeById(node.nodePayload["beziehungsstatus_chattypeid"]);
               if(_loc2_ != null)
               {
                  _loc3_ = app.langModel.getLang(_loc2_.name) + " ";
               }
            }
            beziehung_label.alpha = 0;
            if(node.nodePayload["beziehungsstatus_art"] == "additiv")
            {
               if(parseInt(node.nodePayload["beziehungsstatus"]) > 0)
               {
                  beziehung_label.text = _loc3_ + app.langModel.getLang("verbessert");
                  beziehung_label.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",24 * app.config.stageScaleY,48301,"right",-2);
               }
               else
               {
                  beziehung_label.text = _loc3_ + app.langModel.getLang("verschlechtert");
                  beziehung_label.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",24 * app.config.stageScaleY,16748915,"right",-2);
               }
            }
            TweenLite.to(beziehung_label,0.6,{
               "delay":1.4,
               "alpha":1
            });
         }
         beziehung_label.touchable = false;
         beziehung_label.textRendererProperties.wordWrap = false;
         bubbleSprite.addChild(beziehung_label);
         beziehung_label.alignPivot("left","bottom");
         time_label = new Label();
         time_label.x = 0;
         time_label.y = 0;
         time_label.text = app.nodesModel.getChatEntryTime(this.node,int(app.settingsModel.getSetting("current_day")));
         time_label.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",20 * app.config.stageScaleY,11200222,"right",-4);
         time_label.textRendererProperties.wordWrap = false;
         bubbleSprite.addChild(time_label);
         time_label.alignPivot("right","top");
         tick_sent = app.assets.getTextureAsImage("icon_tick");
         tick_sent.width = 17 * app.config.stageScaleY;
         tick_sent.height = 13 * app.config.stageScaleY;
         tick_sent.x = 50 * app.config.stageScaleY;
         tick_sent.y = 0;
         tick_sent.alpha = delay <= 0 ? 1 : 0;
         bubbleSprite.addChild(tick_sent);
         tick_read = app.assets.getTextureAsImage("icon_tick");
         tick_read.width = 17 * app.config.stageScaleY;
         tick_read.height = 13 * app.config.stageScaleY;
         tick_read.x = 70 * app.config.stageScaleY;
         tick_read.y = 0;
         tick_read.alpha = delay <= 0 ? 1 : 0;
         bubbleSprite.addChild(tick_read);
         setBubbleText(node.nodePayload["text_id"]);
         playSound();
         if(avatar != null)
         {
            this.touchable = true;
         }
         else
         {
            this.touchable = false;
         }
         this.hide();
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
               _loc5_.y = 0;
               smileySprite.addChild(_loc5_);
               _loc2_ = _loc5_.x + _loc5_.width + 2 * app.config.stageScaleY;
               _loc4_++;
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
            app.playSound("message_user");
         }
      }
      
      public function setBubbleText(param1:String) : void
      {
         var _loc3_:String = "";
         if(param1 != "")
         {
            _loc3_ = app.langModel.getLang(param1,true);
         }
         setSmileys(_loc3_ == "");
         bubble_label.text = _loc3_;
         bubble_label.validate();
         bubble_label.alignPivot("left","top");
         var _loc4_:Number = 0;
         var _loc2_:Number = bubble_label.width;
         if(smileySprite != null)
         {
            _loc4_ = smileySprite.x + smileySprite.width;
            _loc2_ += _loc4_;
         }
         if(_loc2_ < bubble.width)
         {
            bubble.width = Math.max(time_label.width + 40 * app.config.stageScaleX,_loc2_ + 40 * app.config.stageScaleX);
         }
         else if(_loc2_ > bubble.width)
         {
            bubble_label.width = bubble.width - _loc4_ - 40 * app.config.stageScaleX;
         }
         if(this.chatKind != null)
         {
            name_label.text = app.langModel.getLang(this.chatType.name);
            name_label.validate();
         }
         bubble_label.validate();
         time_label.validate();
         time_label.x = bubble_arrow.x - bubble_arrow.width - time_label.width - 50 * app.config.stageScaleX;
         if(smileySprite != null)
         {
            time_label.y = Math.max(bubble_label.y + bubble_label.height,smileySprite.y + smileySprite.height) + 3;
         }
         else
         {
            time_label.y = bubble_label.y + bubble_label.height + 3;
         }
         beziehung_label.x = bubble.x - bubble.width + 27 * app.config.stageScaleY;
         beziehung_label.y = time_label.y + time_label.height - 26 * app.config.stageScaleY;
         tick_sent.x = time_label.x + time_label.width + 5 * app.config.stageScaleY;
         tick_sent.y = time_label.y + 3 * app.config.stageScaleY;
         tick_read.x = tick_sent.x + tick_sent.width;
         tick_read.y = time_label.y + 3 * app.config.stageScaleY;
         if(this.chatKind != null)
         {
            name_label.x = bubble.x + 25 * app.config.stageScaleX;
            bubble_label.x = name_label.x;
            bubble_label.y = name_label.y + name_label.height + 3;
         }
         else
         {
            bubble_label.x = bubble.x - bubble.width + 25 * app.config.stageScaleX;
         }
         if(smileySprite != null)
         {
            smileySprite.x = bubble_label.x + bubble_label.width + 5 * app.config.stageScaleY;
            smileySprite.y = bubble_label.y - 12 * app.config.stageScaleY;
         }
         bubble.height = time_label.y + time_label.height + 10 * app.config.stageScaleY;
      }
      
      public function updateTime(param1:int) : void
      {
         time_label.text = app.nodesModel.getChatEntryTime(node,param1);
         setBubbleText(node.nodePayload["text_id"]);
      }
      
      public function show() : void
      {
         var _loc2_:Number = NaN;
         this.status = "listEntryIsVisible";
         var _loc1_:Boolean = app.settingsModel.isSkipDelayActive();
         if(_loc1_)
         {
            _loc2_ = 0;
         }
         else if(this.initialized)
         {
            _loc2_ = 0;
         }
         else
         {
            _loc2_ = 0;
         }
         if(_loc2_ > 0)
         {
            if(this.transitionTween != null)
            {
               this.transitionTween.kill();
            }
            this.alpha = 0;
            this.transitionTween = TweenLite.to(this,_loc2_,{"alpha":1});
         }
         else
         {
            this.alpha = 1;
         }
         if(!this.initialized)
         {
            if(this.sound && !app.ablauftestActive())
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
            if(this.node.nodePayload.zugestellt && this.node.nodePayload.zugestellt == 0)
            {
               if(this.sound && !_loc1_)
               {
                  TweenLite.to(tick_read,0.2,{
                     "delay":0.6,
                     "alpha":1
                  });
               }
               else
               {
                  tick_read.alpha = 1;
               }
            }
            else
            {
               if(this.sound && !_loc1_)
               {
                  TweenLite.to(tick_sent,0.2,{
                     "delay":0.4,
                     "alpha":1
                  });
               }
               else
               {
                  tick_sent.alpha = 1;
               }
               if(this.delay > 0 && !_loc1_)
               {
                  TweenLite.to(tick_read,0.2,{
                     "delay":0.6,
                     "alpha":1
                  });
               }
               else
               {
                  tick_read.alpha = 1;
               }
            }
            this.initialized = true;
         }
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
            if(false && !app.settingsModel.isSkipDelayActive())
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
      
      public function set status(param1:String) : void
      {
         this._status = param1;
      }
      
      public function get inactiveEntry() : Boolean
      {
         return this._inactiveEntry;
      }
      
      public function set inactiveEntry(param1:Boolean) : void
      {
         this._inactiveEntry = param1;
      }
      
      private function onRemovedFromStage(param1:Event) : void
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

