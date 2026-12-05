package de.sponsorads.thesign.view.components
{
   import com.greensock.TweenLite;
   import com.greensock.TweenMax;
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import flash.utils.setTimeout;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   import utils.countdown.CountdownEvent;
   import utils.countdown.CountdownTimer;
   
   public class Toast extends MainView
   {
      
      public static const DEFAULT_BGCOLOR:uint = 0;
      
      public static const MAX_DESC_LENGTH:int = 40;
      
      public static const MAX_DESC_LENGTH_SMILEYS:int = 40;
      
      private var bg:Image;
      
      private var safeSpaceBg:Image;
      
      private var avatar:Image;
      
      private var title:Label;
      
      private var desc:Label;
      
      private var countdownLabel:Label;
      
      private var currentData:Object;
      
      private var countdown:CountdownTimer;
      
      public var safeSpace:Number = 0;
      
      private var chatType:Object;
      
      private var gallery:Object;
      
      private var nextNodeText:Object;
      
      private var smileySprite:Sprite;
      
      private var modus:String;
      
      public function Toast()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         this.safeSpace = app.config.getSafeSpace();
         safeSpaceBg = app.assets.getTextureAsImage("trans_white");
         safeSpaceBg.width = app.config.stageWidth;
         safeSpaceBg.height = this.safeSpace;
         safeSpaceBg.x = 0;
         safeSpaceBg.y = 0;
         safeSpaceBg.color = 0;
         addChild(safeSpaceBg);
         bg = app.assets.getTextureAsImage("trans_white");
         bg.width = app.config.stageWidth;
         bg.height = 100 * app.config.stageScaleY;
         bg.x = 0;
         bg.y = safeSpaceBg.y + safeSpaceBg.height;
         bg.color = 0;
         addChild(bg);
         avatar = app.assets.getTextureAsImage("avatar_example");
         avatar.width = 70 * app.config.stageScaleY;
         avatar.height = 70 * app.config.stageScaleY;
         avatar.x = 20 * app.config.stageScaleY;
         avatar.y = bg.y + 15 * app.config.stageScaleY;
         addChild(avatar);
         title = new Label();
         title.x = avatar.x + avatar.width + (15 + app.config.stageScaleY);
         title.y = bg.y + 18 * app.config.stageScaleY;
         title.width = app.config.stageWidth - (title.x + 20 * app.config.stageScaleY);
         title.text = "";
         title.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",30 * app.config.stageScaleY,16777215,"left",0);
         title.textRendererProperties.wordWrap = false;
         title.touchable = false;
         addChild(title);
         desc = new Label();
         desc.x = title.x;
         desc.text = "";
         desc.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",30 * app.config.stageScaleY,16777215,"left",0);
         desc.textRendererProperties.wordWrap = false;
         desc.touchable = false;
         addChild(desc);
         countdownLabel = new Label();
         countdownLabel.text = "00:00:00";
         countdownLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",46 * app.config.stageScaleY,14745600,"left",0);
         countdownLabel.textRendererProperties.wordWrap = false;
         countdownLabel.touchable = false;
         addChild(countdownLabel);
         this.visible = false;
      }
      
      private function playSound() : void
      {
         app.playSound("popup_oben");
      }
      
      public function setChatType(chatType:Object) : void
      {
         var newText:String = null;
         if(chatType == null)
         {
            this.chatType = null;
            return;
         }
         this.modus = "chattype";
         this.chatType = chatType;
         var chatTypeNode:Object = null;
         nextNodeText = app.nodesModel.getCurrentNodes(chatType);
         if(nextNodeText != null && nextNodeText.length > 0 && nextNodeText[0].nodePayload.chat_type_id != null)
         {
            chatTypeNode = app.chatTypesModel.getTypeById(nextNodeText[0].nodePayload.chat_type_id);
            if(nextNodeText[0].type == "decision")
            {
               this.chatType = null;
               return;
            }
            if(avatar && this.contains(avatar))
            {
               this.removeChild(avatar);
            }
            if(chatTypeNode == null)
            {
               avatar = app.assets.getTextureAsImage("avatar_" + this.chatType.avatar);
            }
            else
            {
               avatar = app.assets.getTextureAsImage("avatar_" + chatTypeNode.avatar);
            }
            avatar.width = 70 * app.config.stageScaleY;
            avatar.height = 70 * app.config.stageScaleY;
            avatar.x = 20 * app.config.stageScaleY;
            avatar.y = bg.y + 15 * app.config.stageScaleY;
            addChild(avatar);
            title.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",30 * app.config.stageScaleY,16777215,"left",0);
            desc.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",30 * app.config.stageScaleY,16777215,"left",0);
            title.visible = true;
            desc.visible = true;
            countdownLabel.visible = false;
            if(chatTypeNode == null)
            {
               title.text = app.langModel.getLang(chatType.name);
            }
            else
            {
               title.text = app.langModel.getLang(chatType.name) + " (" + app.langModel.getLang(chatTypeNode.name) + ")";
            }
            title.validate();
            if(nextNodeText != null && nextNodeText.length > 0)
            {
               newText = "";
               if(nextNodeText[0].type == "text")
               {
                  newText = app.langModel.getLang(nextNodeText[0].nodePayload["text_id"]);
               }
               else if(nextNodeText[0].type == "image")
               {
                  if(nextNodeText[0].nodePayload.type == "video")
                  {
                     newText = app.langModel.getLang("Du hast ein Video erhalten");
                  }
                  else if(nextNodeText[0].nodePayload.type == "image")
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
                  newText = app.langModel.getLang("Neue Nachricht erhalten");
               }
               setSmileys(nextNodeText[0].nodePayload["text_smileycount"],nextNodeText[0].nodePayload["text_smiley"],newText == "");
               setDesc(newText);
            }
            bg.color = 0;
            safeSpaceBg.color = 0;
            return;
         }
         this.chatType = null;
      }
      
      private function setDesc(text:String) : void
      {
         var maxLength:Number = Number(smileySprite != null ? Math.max(10,40 - smileySprite.numChildren * 4) : 40);
         if(text.length > maxLength)
         {
            text = text.slice(0,maxLength);
            text += "...";
         }
         desc.text = text;
         desc.y = title.y + title.height + 3 * app.config.stageScaleY;
         desc.validate();
         if(smileySprite != null)
         {
            smileySprite.x = desc.x + desc.width + 3 * app.config.stageScaleY;
            smileySprite.y = desc.y - 5 * app.config.stageScaleY;
         }
      }
      
      public function setSmileys(count:String, text:String, notext:Boolean) : void
      {
         var smileyCount:int = 0;
         var smiley:Image = null;
         var smileyX:int = 0;
         var i:int = 0;
         if(smileySprite != null)
         {
            removeChild(smileySprite);
         }
         if(nextNodeText != null && nextNodeText.length > 0 && text != null && text != "null" && text != "")
         {
            smileySprite = new Sprite();
            addChild(smileySprite);
            smileyCount = 1;
            if(count != null && count != "null" && count != "")
            {
               smileyCount = int(count);
            }
            smileyX = 0;
            for(i = 0; i < smileyCount; )
            {
               smiley = app.assets.getTextureAsImage(text);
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
      
      public function setCustom(data:Object) : Boolean
      {
         this.currentData = data;
         this.chatType = app.chatTypesModel.getTypeById(data.chat_type_id);
         if(!this.chatType)
         {
            this.chatType = null;
            return false;
         }
         this.modus = "custom";
         if(avatar && this.contains(avatar))
         {
            this.removeChild(avatar);
         }
         avatar = app.assets.getTextureAsImage("avatar_" + this.chatType.avatar);
         avatar.width = 70 * app.config.stageScaleY;
         avatar.height = 70 * app.config.stageScaleY;
         avatar.x = 20 * app.config.stageScaleY;
         avatar.y = bg.y + 15 * app.config.stageScaleY;
         addChild(avatar);
         bg.color = 0;
         safeSpaceBg.color = 0;
         title.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",30 * app.config.stageScaleY,16777215,"left",0);
         desc.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",30 * app.config.stageScaleY,16777215,"left",0);
         title.visible = true;
         desc.visible = true;
         countdownLabel.visible = false;
         var titleContent:String = app.langModel.getLang(data.title_id,true);
         title.text = titleContent ? titleContent : app.langModel.getLang(chatType.name);
         title.validate();
         var descContent:String = app.langModel.getLang(data.text_id,true);
         setDesc(descContent);
         setSmileys(data.text_smileycount,data.text_smiley,descContent == null);
         return true;
      }
      
      public function setCountdown(data:Object) : Boolean
      {
         this.currentData = data;
         this.chatType = app.chatTypesModel.getTypeById(data.chat_type_id);
         if(!this.chatType)
         {
            this.chatType = null;
            return false;
         }
         this.modus = "countdown";
         if(avatar && this.contains(avatar))
         {
            this.removeChild(avatar);
         }
         avatar = app.assets.getTextureAsImage("avatar_" + this.chatType.avatar);
         avatar.width = 70 * app.config.stageScaleY;
         avatar.height = 70 * app.config.stageScaleY;
         avatar.x = 20 * app.config.stageScaleY;
         avatar.y = bg.y + 15 * app.config.stageScaleY;
         addChild(avatar);
         bg.color = 0;
         safeSpaceBg.color = 0;
         title.visible = false;
         desc.visible = false;
         countdownLabel.visible = true;
         countdownLabel.validate();
         countdownLabel.alignPivot("center","top");
         countdownLabel.x = bg.width * 0.5;
         countdownLabel.y = bg.y + 24 * app.config.stageScaleY;
         var date:Date = new Date();
         var endTime:Number = date.time + data.node.nodePayload["countdown_start"] * 1000;
         countdown = new CountdownTimer(endTime);
         countdown.addEventListener("countdownUpdate",onCountdownUpdate,false,0,true);
         countdown.addEventListener("countdownComplete",onCountdownComplete,false,0,true);
         setTimeout(hideCountdownToast,data.node.nodePayload["countdown_duration"] * 1000);
         return true;
      }
      
      private function hideCountdownToast() : void
      {
         app.log("hideCountdownToast");
         if(currentData && currentData["callback"] != null)
         {
            currentData["callback"](currentData.node);
            currentData = null;
         }
         TweenLite.to(this,0.4,{
            "y":this.height * -1,
            "onComplete":hideFinished
         });
      }
      
      public function setGallery(gallery:Object) : Boolean
      {
         this.modus = "gallery";
         this.gallery = gallery;
         this.chatType = app.chatTypesModel.getTypeByGalleryGroupId(gallery.gallery_group_id);
         if(!this.chatType)
         {
            this.chatType = null;
            return false;
         }
         if(avatar && this.contains(avatar))
         {
            this.removeChild(avatar);
         }
         avatar = app.assets.getTextureAsImage("avatar_" + this.chatType.avatar);
         avatar.width = 70 * app.config.stageScaleY;
         avatar.height = 70 * app.config.stageScaleY;
         avatar.x = 20 * app.config.stageScaleY;
         avatar.y = bg.y + 15 * app.config.stageScaleY;
         addChild(avatar);
         bg.color = 0;
         safeSpaceBg.color = 0;
         title.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",30 * app.config.stageScaleY,16777215,"left",0);
         desc.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",30 * app.config.stageScaleY,16777215,"left",0);
         title.visible = true;
         desc.visible = true;
         countdownLabel.visible = false;
         title.text = app.langModel.getLang("gallery_unlock_toast");
         title.validate();
         setDesc(app.langModel.getLang("gallery_unlock_toast_desc").replace("%s",app.langModel.getLang(chatType.name)));
         return true;
      }
      
      public function setLink(chat_type_id:Number) : Boolean
      {
         this.modus = "link";
         this.chatType = app.chatTypesModel.getTypeById(chat_type_id);
         if(!this.chatType)
         {
            this.chatType = null;
            return false;
         }
         if(avatar && this.contains(avatar))
         {
            this.removeChild(avatar);
         }
         avatar = app.assets.getTextureAsImage("avatar_" + this.chatType.avatar);
         avatar.width = 70 * app.config.stageScaleY;
         avatar.height = 70 * app.config.stageScaleY;
         avatar.x = 20 * app.config.stageScaleY;
         avatar.y = bg.y + 15 * app.config.stageScaleY;
         addChild(avatar);
         bg.color = 0;
         safeSpaceBg.color = 0;
         title.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",30 * app.config.stageScaleY,16777215,"left",0);
         desc.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",30 * app.config.stageScaleY,16777215,"left",0);
         title.visible = true;
         desc.visible = true;
         countdownLabel.visible = false;
         title.text = app.langModel.getLang(chatType.name);
         title.validate();
         setDesc(app.langModel.getLang("link_unlock_toast_desc").replace("%s",app.langModel.getLang(chatType.name)));
         return true;
      }
      
      public function setNote(chat_type_id:Number) : Boolean
      {
         this.modus = "note";
         this.chatType = app.chatTypesModel.getTypeById(chat_type_id);
         if(!this.chatType)
         {
            this.chatType = null;
            return false;
         }
         if(avatar && this.contains(avatar))
         {
            this.removeChild(avatar);
         }
         avatar = app.assets.getTextureAsImage("avatar_" + this.chatType.avatar);
         avatar.width = 70 * app.config.stageScaleY;
         avatar.height = 70 * app.config.stageScaleY;
         avatar.x = 20 * app.config.stageScaleY;
         avatar.y = bg.y + 15 * app.config.stageScaleY;
         addChild(avatar);
         bg.color = 0;
         safeSpaceBg.color = 0;
         title.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",30 * app.config.stageScaleY,16777215,"left",0);
         desc.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",30 * app.config.stageScaleY,16777215,"left",0);
         title.visible = true;
         desc.visible = true;
         countdownLabel.visible = false;
         title.text = app.langModel.getLang(chatType.name);
         title.validate();
         setDesc(app.langModel.getLang("note_unlock_toast_desc").replace("%s",app.langModel.getLang(chatType.name)));
         return true;
      }
      
      public function removeCdCountdown() : void
      {
         try
         {
            if(countdown != null)
            {
               countdown.removeEventListener("countdownUpdate",onCountdownUpdate);
               countdown.removeEventListener("countdownComplete",onCountdownComplete);
               countdown.stop();
               countdown = null;
            }
         }
         catch(e:Error)
         {
         }
      }
      
      public function onCountdownUpdate(evt:CountdownEvent) : void
      {
         if(countdownLabel != null && countdown != null)
         {
            try
            {
               countdownLabel.text = countdown.hours + ":" + countdown.minutes + ":" + countdown.seconds;
            }
            catch(e:Error)
            {
            }
         }
      }
      
      public function onCountdownComplete(evt:CountdownEvent) : void
      {
         this.removeCdCountdown();
      }
      
      private function touchHandler(evt:TouchEvent) : void
      {
         var trans:Image = null;
         var touch:Touch = evt.getTouch(this);
         if(touch != null)
         {
            if(touch.phase == "ended")
            {
               if(this.modus == "chattype" || this.modus == "gallery")
               {
                  this.hide();
                  trans = app.assets.getTextureAsImage("trans");
                  trans.width = app.config.stageWidth;
                  trans.height = app.config.stageHeight;
                  trans.x = 0;
                  trans.y = 0;
                  trans.alpha = 0;
                  app.topLayer.addChild(trans);
                  TweenMax.to(trans,0.2,{
                     "alpha":1,
                     "onComplete":hideOverlay,
                     "onCompleteParams":[trans]
                  });
               }
            }
         }
      }
      
      private function hideOverlay(trans:Image) : void
      {
         var tut:Object = null;
         app.log("toast hideOverlay " + this.modus);
         if(this.modus == "chattype")
         {
            if(int(app.tutorialsModel.getStatusByKind("first_chapterend")) == 1)
            {
               tut = app.tutorialsModel.getTutorialByKind("first_chapterend");
               tut.status = 2;
               app.tutorialsModel.saveTutorial(tut,{"status":2});
               app.hideTutCircle();
            }
            app.log("addPage Chat #4");
            app.addPage("Chat",chatType,"left");
         }
         else if(this.modus == "gallery")
         {
            if(chatType.gallery_group_id > 0 && chatType.like_5 != null && chatType.like_5 != "")
            {
               app.gallery.setChatType(chatType);
               app.addPage("Gallery",chatType,"left");
            }
            else
            {
               app.pushContactDetails(chatType);
            }
         }
         else if(!(this.modus == "link" || this.modus == "note"))
         {
            if(this.modus == "custom")
            {
            }
         }
         if(this.modus != "link" && this.modus != "note")
         {
            TweenMax.to(trans,0.2,{
               "alpha":0,
               "onComplete":hideOverlayFinish,
               "onCompleteParams":[trans]
            });
         }
      }
      
      private function hideOverlayFinish(trans:Image) : void
      {
         app.topLayer.removeChild(trans);
      }
      
      public function show() : void
      {
         if(this.chatType == null)
         {
            return;
         }
         this.y = this.height * -1;
         this.alpha = 1;
         this.visible = true;
         this.addEventListener("touch",touchHandler);
         this.playSound();
         TweenLite.killTweensOf(this);
         TweenLite.to(this,0.4,{"y":0});
         if(this.modus != "countdown")
         {
            TweenLite.to(this,0.4,{
               "delay":6,
               "y":this.height * -1,
               "onComplete":hideFinished
            });
         }
      }
      
      public function hide() : void
      {
         this.removeEventListener("touch",touchHandler);
         TweenLite.killTweensOf(this);
         TweenLite.to(this,0.2,{
            "alpha":0,
            "onComplete":hideFinished
         });
      }
      
      private function hideFinished() : void
      {
         this.visible = false;
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         this.removeEventListener("touch",touchHandler);
         try
         {
            if(countdown != null)
            {
               countdown.removeEventListener("countdownUpdate",onCountdownUpdate);
               countdown.removeEventListener("countdownComplete",onCountdownComplete);
               countdown.stop();
               countdown = null;
            }
         }
         catch(e:Error)
         {
         }
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

