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
      
      public function ContactListEntry(chatType:Object)
      {
         super();
         this.chatType = chatType;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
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
      
      public function setAvatar(evt:Event = null) : void
      {
         if(evt && evt.data.chattype_id != this.chatType.id)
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
         var latestTextNode:Object = setLatestMessage();
         var maxDescWidth:Number = app.config.stageWidth * 0.61;
         if(smileySprite != null)
         {
            maxDescWidth -= smileySprite.width;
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
            desc.width = desc.width > maxDescWidth ? maxDescWidth : desc.width;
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
            desc.width = desc.width > maxDescWidth ? maxDescWidth : desc.width;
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
         var countNodes:Number = NaN;
         var newText:String = null;
         var latestText:String = "";
         var latestDescX:Number = title.x;
         if(desc && this.contains(desc))
         {
            latestText = desc.text;
            latestDescX = desc.x;
            this.removeChild(desc);
            desc = null;
         }
         if(this.title_avatar)
         {
            removeChild(title_avatar);
            title_avatar = null;
         }
         desc = new Label();
         desc.x = latestDescX;
         desc.text = latestText;
         desc.touchable = false;
         addChild(desc);
         var latestTextNode:Object = app.nodesModel.getLatestTextNode(chatType);
         if(latestTextNode == null)
         {
            desc.text = app.langModel.getLang("new_contact_added");
            time.text = app.nodesModel.getNextNodeDate(null,5);
         }
         else
         {
            if(latestTextNode.nodePayload.chat_type_id != null)
            {
               this.chatTypeChapter = app.chatTypesModel.getTypeById(latestTextNode.nodePayload.chat_type_id);
            }
            if(chatType.securechat == 1 && (latestTextNode.status == "start" || latestTextNode.status == "finished" || latestTextNode.status == "chosen"))
            {
               desc.text = app.langModel.getLang("securechat_desc");
               time.text = "";
            }
            else
            {
               countNodes = app.nodesModel.countNodesCurrentChapter(latestTextNode.chapter_id);
               newText = "";
               if(latestTextNode.type != "decision" && latestTextNode.status == "writing")
               {
                  title_status.text = app.langModel.getLang("writing");
               }
               else if(latestTextNode.type == "decision" && latestTextNode.status == "open")
               {
                  if(countNodes >= 1)
                  {
                     title_status.text = app.langModel.getLang("waiting");
                  }
                  else
                  {
                     title_status.text = "";
                  }
               }
               else if(latestTextNode.type == "image")
               {
                  if(latestTextNode.nodePayload.type == "video")
                  {
                     newText = app.langModel.getLang("Du hast ein Video erhalten");
                  }
                  else if(latestTextNode.nodePayload.type == "image")
                  {
                     newText = app.langModel.getLang("Du hast ein Bild erhalten");
                  }
                  else
                  {
                     newText = app.langModel.getLang("Du hast eine Datei erhalten");
                  }
               }
               else if(latestTextNode.type == "decision" && (latestTextNode.status == "finished" || latestTextNode.status == "chosen") || latestTextNode.type != "decision" && (latestTextNode.status == "open" || latestTextNode.status == "finished" || latestTextNode.status == "start"))
               {
                  title_status.text = "";
                  newText = app.langModel.getLang(latestTextNode.nodePayload.text_id,true);
               }
               if(this.chatType.is_groupchat == 1 && chatTypeChapter != null)
               {
                  if(latestTextNode.type != "decision")
                  {
                     title_avatar = app.assets.getTextureAsImage("avatar_" + this.chatTypeChapter.avatar);
                     title_avatar.width = 36 * app.config.stageScaleY;
                     title_avatar.height = 36 * app.config.stageScaleY;
                     addChild(title_avatar);
                     positionTitleAvatar();
                  }
               }
               if(newText == "")
               {
                  latestTextNode = app.nodesModel.getLatestTextNodeFinished(chatType);
                  if(latestTextNode != null)
                  {
                     if(latestTextNode.type == "image")
                     {
                        if(latestTextNode.nodePayload.type == "video")
                        {
                           newText = app.langModel.getLang("Du hast ein Video erhalten");
                        }
                        else if(latestTextNode.nodePayload.type == "image")
                        {
                           newText = app.langModel.getLang("Du hast ein Bild erhalten");
                        }
                        else
                        {
                           newText = app.langModel.getLang("Du hast eine Datei erhalten");
                        }
                     }
                     else
                     {
                        newText = app.langModel.getLang(latestTextNode.nodePayload["text_id"],true);
                     }
                  }
               }
               setSmileys(latestTextNode);
               if(StringUtil.trim(newText) != "" || smileySprite != null)
               {
                  desc.text = newText;
                  if(latestTextNode.type == "decision" && latestTextNode.status != "open")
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
                  time.text = app.nodesModel.getChatEntryTime(latestTextNode,int(app.settingsModel.getSetting("current_day")));
               }
            }
         }
         return latestTextNode;
      }
      
      private function setSmileys(node:Object) : void
      {
         var smileyCount:int = 0;
         var smiley:Image = null;
         var smileyX:int = 0;
         var i:int = 0;
         if(smileySprite != null)
         {
            removeChild(smileySprite);
            smileySprite = null;
         }
         if(node != null && node.nodePayload["text_smiley"] != null && node.nodePayload["text_smiley"] != "null" && node.nodePayload["text_smiley"] != "")
         {
            smileyCount = 0;
            if(node.nodePayload["text_smileycount"] != null && node.nodePayload["text_smileycount"] != "null" && node.nodePayload["text_smileycount"] != "")
            {
               smileyCount = int(node.nodePayload["text_smileycount"]);
            }
            if(smileyCount <= 0)
            {
               return;
            }
            smileySprite = new Sprite();
            addChild(smileySprite);
            smileyX = 0;
            for(i = 0; i < smileyCount; )
            {
               smiley = app.assets.getTextureAsImage(node.nodePayload["text_smiley"]);
               smiley.width = 36 * app.config.stageScaleY;
               smiley.height = 36 * app.config.stageScaleY;
               smiley.x = smileyX;
               smiley.y = 0;
               smileySprite.addChild(smiley);
               smileyX = smiley.x + smiley.width + 4 * app.config.stageScaleY;
               i++;
            }
         }
      }
      
      private function touchHandler(evt:TouchEvent) : void
      {
         var touch:Touch = evt.getTouch(this);
         if(touch != null)
         {
            if(touch.phase != "hover")
            {
               if(touch.phase == "ended")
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
      
      private function onRemovedFromStage(event:Event) : void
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

