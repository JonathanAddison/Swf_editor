package de.sponsorads.thesign.view.components
{
   import com.greensock.TweenMax;
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import flash.utils.clearInterval;
   import flash.utils.setInterval;
   import flash.utils.setTimeout;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   import starling.utils.StringUtil;
   
   public class ContactListEntry extends MainView
   {
      
      public static const COLOR_HOVER:uint = 15132390;
      
      public static const COLOR_NORMAL:uint = 16777215;
      
      public static const ENTRY_CLICKED:String = "contactListEntryClicked";
      
      private var bg:Image;
      
      private var avatar:Image;
      
      private var title:Label;
      
      private var title_status:Label;
      
      private var title_avatar:Image;
      
      private var desc:Label;
      
      private var time:Label;
      
      private var badge:ChatBadge;
      
      private var line:Image;
      
      private var tick_sent:Image;
      
      private var tick_read:Image;
      
      private var smileySprite:Sprite;
      
      private var currentColor:uint = 16777215;
      
      public var chatType:Object;
      
      private var chatTypeChapter:Object;
      
      private var avatarShakeInterval:uint;
      
      private var avatarOriginalScale:Number;
      
      private var avatarScaleShakeTarget:Number;
      
      public function ContactListEntry(param1:Object)
      {
         super();
         this.chatType = param1;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         app.log("ContactListEntry onAddedToStage");
         bg = app.assets.getTextureAsImage("bg_clear");
         bg.x = 0;
         bg.y = 0;
         bg.alpha = 0;
         addChild(bg);
         this.setAvatar();
         title = new Label();
         title.x = avatar.x + avatar.width * 0.5 + 20 * app.config.stageScaleY;
         title.text = app.langModel.getLang(this.chatType.name);
         title.textRendererProperties.wordWrap = false;
         title.touchable = false;
         addChild(title);
         title_status = new Label();
         title_status.text = "";
         title_status.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-bold",22 * app.config.stageScaleY,11908533,"left",-2);
         title_status.textRendererProperties.wordWrap = false;
         title_status.touchable = false;
         addChild(title_status);
         tick_sent = app.assets.getTextureAsImage("icon_tick");
         tick_sent.width = 23 * app.config.stageScaleY;
         tick_sent.height = 19 * app.config.stageScaleY;
         tick_sent.x = title.x;
         tick_sent.y = 0;
         tick_sent.alpha = 0;
         addChild(tick_sent);
         tick_read = app.assets.getTextureAsImage("icon_tick");
         tick_read.width = 23 * app.config.stageScaleY;
         tick_read.height = 19 * app.config.stageScaleY;
         tick_read.x = tick_sent.x + 15 * app.config.stageScaleY;
         tick_read.y = 0;
         tick_read.alpha = 0;
         addChild(tick_read);
         time = new Label();
         time.width = 100 * app.config.stageScaleY;
         time.x = app.config.stageWidth - time.width - 5 * app.config.stageScaleY;
         time.text = "00:00";
         time.textRendererProperties.wordWrap = false;
         time.touchable = false;
         addChild(time);
         badge = new ChatBadge();
         badge.x = time.x + time.width * 0.3;
         addChild(badge);
         line = app.assets.getTextureAsImage("line_white");
         line.width = 490 * app.config.stageScaleX;
         line.height = Math.max(1,1 * app.config.stageScaleY);
         line.x = title.x;
         line.y = avatar.y + avatar.height * 0.5 + 20 * app.config.stageScaleY;
         line.color = 2302755;
         addChild(line);
         bg.width = app.config.stageWidth;
         bg.height = height;
         bg.color = currentColor;
         this.addEventListener("touch",touchHandler);
         app.chatTypesModel.addEventListener("chatTypeAvatarHasBeenChanged",setAvatar);
         updateState();
      }
      
      public function startShake() : void
      {
         stopShake();
         avatarShakeInterval = setInterval(function():void
         {
            var rotationUsed:Number = 0.4;
            TweenMax.to(avatar,0.2,{
               "scaleX":avatarScaleShakeTarget,
               "scaleY":avatarScaleShakeTarget,
               "rotation":rotationUsed,
               "onComplete":function():void
               {
                  TweenMax.fromTo(avatar,0.1,{"rotation":rotationUsed},{
                     "rotation":rotationUsed * -1,
                     "repeat":20,
                     "yoyo":true,
                     "onComplete":function():void
                     {
                        TweenMax.to(avatar,0.3,{
                           "scaleX":avatarOriginalScale,
                           "scaleY":avatarOriginalScale,
                           "rotation":0
                        });
                     }
                  });
               }
            });
         },4000);
      }
      
      public function stopShake() : void
      {
         clearInterval(avatarShakeInterval);
         TweenMax.killTweensOf(avatar);
         avatar.scaleX = avatarOriginalScale;
         avatar.scaleY = avatarOriginalScale;
         avatar.rotation = 0;
      }
      
      public function setAvatar(param1:Event = null) : void
      {
         if(param1 && param1.data.chattype_id != this.chatType.id)
         {
            return;
         }
         setAvatarFinished();
      }
      
      private function setAvatarFinished() : void
      {
         if(avatar && this.contains(avatar))
         {
            this.removeChild(avatar);
         }
         avatar = app.assets.getTextureAsImage("avatar_" + this.chatType.avatar);
         if(avatar == null)
         {
            avatar = app.assets.getTextureAsImage("trans");
         }
         avatar.width = 100 * app.config.stageScaleY;
         avatar.height = 100 * app.config.stageScaleY;
         addChild(avatar);
         avatar.alignPivot("center","center");
         avatar.x = avatar.width * 0.5 + 20 * app.config.stageScaleY;
         avatar.y = avatar.height * 0.5 + 23 * app.config.stageScaleY;
         avatarOriginalScale = avatar.scaleY;
         avatarScaleShakeTarget = avatarOriginalScale + 0.05;
      }
      
      public function updateState() : void
      {
         var _loc2_:Object = setLatestMessage();
         var _loc1_:Number = app.config.stageWidth * 0.61;
         if(smileySprite != null)
         {
            _loc1_ -= smileySprite.width;
         }
         if(this.chatType.online_status_list == 1)
         {
            title_status.visible = true;
            badge.visible = true;
            title.y = 30 * app.config.stageScaleY;
            desc.y = title.y + 48 * app.config.stageScaleY;
            tick_read.y = desc.y + 7 * app.config.stageScaleY;
            tick_sent.y = desc.y + 7 * app.config.stageScaleY;
            desc.textRendererProperties.wordWrap = false;
            time.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",25 * app.config.stageScaleY,58155,"center",-2);
            desc.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",27 * app.config.stageScaleY,9605778,"left",-2);
            title.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-bold",35 * app.config.stageScaleY,16777215,"left",-2);
            title.validate();
            time.validate();
            desc.validate();
            desc.width = desc.width > _loc1_ ? _loc1_ : desc.width;
            title_status.x = title.x + title.width + 10 * app.config.stageScaleY;
            title_status.y = title.y + 10 * app.config.stageScaleY;
            time.y = title.y + 6 * app.config.stageScaleY;
            badge.y = time.y + time.height + 10 * app.config.stageScaleY;
            title_status.validate();
         }
         else
         {
            title_status.visible = false;
            badge.visible = false;
            title.y = 30 * app.config.stageScaleY;
            desc.y = title.y + 48 * app.config.stageScaleY;
            tick_read.y = desc.y + 7 * app.config.stageScaleY;
            tick_sent.y = desc.y + 7 * app.config.stageScaleY;
            time.y = title.y + 5 * app.config.stageScaleY;
            badge.y = time.y + time.height + 15 * app.config.stageScaleY;
            desc.textRendererProperties.wordWrap = false;
            time.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",25 * app.config.stageScaleY,9737364,"center",-2);
            desc.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",27 * app.config.stageScaleY,9605778,"left",-2);
            title.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-bold",35 * app.config.stageScaleY,16777215,"left",-2);
            desc.validate();
            desc.width = desc.width > _loc1_ ? _loc1_ : desc.width;
         }
         setTimeout(positionTitleAvatar,10);
         if(smileySprite != null)
         {
            if(StringUtil.trim(desc.text) == "")
            {
               smileySprite.x = desc.x;
            }
            else
            {
               smileySprite.x = desc.x + desc.width + 5 * app.config.stageScaleY;
            }
            smileySprite.y = desc.y - 5 * app.config.stageScaleY;
         }
      }
      
      private function positionTitleAvatar() : void
      {
         if(title_avatar != null && title != null)
         {
            this.title_avatar.x = title.x + title.width + 5 * app.config.stageScaleY;
            this.title_avatar.y = title.y;
            title_status.x = this.title_avatar.x + this.title_avatar.width + 5 * app.config.stageScaleY;
         }
      }
      
      public function setLatestMessage() : Object
      {
         var _loc4_:Number = NaN;
         var _loc3_:String = null;
         var _loc5_:String = "";
         var _loc2_:Number = title.x;
         if(desc && this.contains(desc))
         {
            _loc5_ = desc.text;
            _loc2_ = desc.x;
            this.removeChild(desc);
            desc = null;
         }
         if(this.title_avatar)
         {
            removeChild(title_avatar);
            title_avatar = null;
         }
         desc = new Label();
         desc.x = _loc2_;
         desc.text = _loc5_;
         desc.touchable = false;
         addChild(desc);
         var _loc1_:Object = app.nodesModel.getLatestTextNode(chatType);
         if(_loc1_ == null)
         {
            desc.text = app.langModel.getLang("new_contact_added");
            time.text = app.nodesModel.getNextNodeDate(null,5);
         }
         else
         {
            if(_loc1_.nodePayload.chat_type_id != null)
            {
               this.chatTypeChapter = app.chatTypesModel.getTypeById(_loc1_.nodePayload.chat_type_id);
            }
            if(chatType.securechat == 1 && (_loc1_.status == "start" || _loc1_.status == "finished" || _loc1_.status == "chosen"))
            {
               desc.text = app.langModel.getLang("securechat_desc");
               time.text = "";
            }
            else
            {
               _loc4_ = app.nodesModel.countNodesCurrentChapter(_loc1_.chapter_id);
               _loc3_ = "";
               if(_loc1_.type != "decision" && _loc1_.status == "writing")
               {
                  title_status.text = app.langModel.getLang("writing");
               }
               else if(_loc1_.type == "decision" && _loc1_.status == "open")
               {
                  if(_loc4_ >= 1)
                  {
                     title_status.text = app.langModel.getLang("waiting");
                  }
                  else
                  {
                     title_status.text = "";
                  }
               }
               else if(_loc1_.type == "image")
               {
                  if(_loc1_.nodePayload.type == "video")
                  {
                     _loc3_ = app.langModel.getLang("Du hast ein Video erhalten");
                  }
                  else if(_loc1_.nodePayload.type == "image")
                  {
                     _loc3_ = app.langModel.getLang("Du hast ein Bild erhalten");
                  }
                  else
                  {
                     _loc3_ = app.langModel.getLang("Du hast eine Datei erhalten");
                  }
               }
               else if(_loc1_.type == "decision" && (_loc1_.status == "finished" || _loc1_.status == "chosen") || _loc1_.type != "decision" && (_loc1_.status == "open" || _loc1_.status == "finished" || _loc1_.status == "start"))
               {
                  title_status.text = "";
                  _loc3_ = app.langModel.getLang(_loc1_.nodePayload.text_id,true);
               }
               if(this.chatType.is_groupchat == 1 && chatTypeChapter != null)
               {
                  if(_loc1_.type != "decision")
                  {
                     title_avatar = app.assets.getTextureAsImage("avatar_" + this.chatTypeChapter.avatar);
                     title_avatar.width = 36 * app.config.stageScaleY;
                     title_avatar.height = 36 * app.config.stageScaleY;
                     addChild(title_avatar);
                     positionTitleAvatar();
                  }
               }
               if(_loc3_ == "")
               {
                  _loc1_ = app.nodesModel.getLatestTextNodeFinished(chatType);
                  if(_loc1_ != null)
                  {
                     if(_loc1_.type == "image")
                     {
                        if(_loc1_.nodePayload.type == "video")
                        {
                           _loc3_ = app.langModel.getLang("Du hast ein Video erhalten");
                        }
                        else if(_loc1_.nodePayload.type == "image")
                        {
                           _loc3_ = app.langModel.getLang("Du hast ein Bild erhalten");
                        }
                        else
                        {
                           _loc3_ = app.langModel.getLang("Du hast eine Datei erhalten");
                        }
                     }
                     else
                     {
                        _loc3_ = app.langModel.getLang(_loc1_.nodePayload["text_id"],true);
                     }
                  }
               }
               setSmileys(_loc1_);
               if(StringUtil.trim(_loc3_) != "" || smileySprite != null)
               {
                  desc.text = _loc3_;
                  if(_loc1_.type == "decision" && _loc1_.status != "open")
                  {
                     tick_read.alpha = 1;
                     tick_sent.alpha = 1;
                     desc.x = tick_read.x + 30 * app.config.stageScaleY;
                  }
                  else
                  {
                     tick_read.alpha = 0;
                     tick_sent.alpha = 0;
                     desc.x = title.x;
                  }
                  time.text = app.nodesModel.getChatEntryTime(_loc1_,int(app.settingsModel.getSetting("current_day")));
               }
            }
         }
         return _loc1_;
      }
      
      private function setSmileys(param1:Object) : void
      {
         var _loc3_:int = 0;
         var _loc5_:Image = null;
         var _loc2_:int = 0;
         var _loc4_:int = 0;
         if(smileySprite != null)
         {
            removeChild(smileySprite);
            smileySprite = null;
         }
         if(param1 != null && param1.nodePayload["text_smiley"] != null && param1.nodePayload["text_smiley"] != "null" && param1.nodePayload["text_smiley"] != "")
         {
            _loc3_ = 0;
            if(param1.nodePayload["text_smileycount"] != null && param1.nodePayload["text_smileycount"] != "null" && param1.nodePayload["text_smileycount"] != "")
            {
               _loc3_ = int(param1.nodePayload["text_smileycount"]);
            }
            if(_loc3_ <= 0)
            {
               return;
            }
            smileySprite = new Sprite();
            addChild(smileySprite);
            _loc2_ = 0;
            _loc4_ = 0;
            while(_loc4_ < _loc3_)
            {
               _loc5_ = app.assets.getTextureAsImage(param1.nodePayload["text_smiley"]);
               _loc5_.width = 36 * app.config.stageScaleY;
               _loc5_.height = 36 * app.config.stageScaleY;
               _loc5_.x = _loc2_;
               _loc5_.y = 0;
               smileySprite.addChild(_loc5_);
               _loc2_ = _loc5_.x + _loc5_.width + 4 * app.config.stageScaleY;
               _loc4_++;
            }
         }
      }
      
      private function touchHandler(param1:TouchEvent) : void
      {
         var _loc2_:Touch = param1.getTouch(this);
         if(_loc2_ != null)
         {
            if(_loc2_.phase != "hover")
            {
               if(_loc2_.phase == "ended")
               {
                  this.dispatchEventWith("contactListEntryClicked",false,null);
               }
            }
         }
      }
      
      public function show() : void
      {
         this.visible = true;
      }
      
      public function hide() : void
      {
         this.visible = false;
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         app.chatTypesModel.removeEventListener("chatTypeAvatarHasBeenChanged",setAvatar);
         this.removeEventListener("touch",touchHandler);
         stopShake();
         badge = null;
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

