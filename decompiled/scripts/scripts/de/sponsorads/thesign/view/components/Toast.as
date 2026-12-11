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
      
      private function onAddedToStage(param1:Event) : void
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
      
      public function setChatType(param1:Object) : void
      {
         var _loc2_:String = null;
         if(param1 == null)
         {
            this.chatType = null;
            return;
         }
         this.modus = "chattype";
         this.chatType = param1;
         var _loc3_:Object = null;
         nextNodeText = app.nodesModel.getCurrentNodes(param1);
         if(nextNodeText != null && nextNodeText.length > 0 && nextNodeText[0].nodePayload.chat_type_id != null)
         {
            _loc3_ = app.chatTypesModel.getTypeById(nextNodeText[0].nodePayload.chat_type_id);
            if(nextNodeText[0].type == "decision")
            {
               this.chatType = null;
               return;
            }
            if(avatar && this.contains(avatar))
            {
               this.removeChild(avatar);
            }
            if(_loc3_ == null)
            {
               avatar = app.assets.getTextureAsImage("avatar_" + this.chatType.avatar);
            }
            else
            {
               avatar = app.assets.getTextureAsImage("avatar_" + _loc3_.avatar);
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
            if(_loc3_ == null)
            {
               title.text = app.langModel.getLang(param1.name);
            }
            else
            {
               title.text = app.langModel.getLang(param1.name) + " (" + app.langModel.getLang(_loc3_.name) + ")";
            }
            title.validate();
            if(nextNodeText != null && nextNodeText.length > 0)
            {
               _loc2_ = "";
               if(nextNodeText[0].type == "text")
               {
                  _loc2_ = app.langModel.getLang(nextNodeText[0].nodePayload["text_id"]);
               }
               else if(nextNodeText[0].type == "image")
               {
                  if(nextNodeText[0].nodePayload.type == "video")
                  {
                     _loc2_ = app.langModel.getLang("Du hast ein Video erhalten");
                  }
                  else if(nextNodeText[0].nodePayload.type == "image")
                  {
                     _loc2_ = app.langModel.getLang("Du hast ein Bild erhalten");
                  }
                  else
                  {
                     _loc2_ = app.langModel.getLang("Du hast eine Datei erhalten");
                  }
               }
               else
               {
                  _loc2_ = app.langModel.getLang("Neue Nachricht erhalten");
               }
               setSmileys(nextNodeText[0].nodePayload["text_smileycount"],nextNodeText[0].nodePayload["text_smiley"],_loc2_ == "");
               setDesc(_loc2_);
            }
            bg.color = 0;
            safeSpaceBg.color = 0;
            return;
         }
         this.chatType = null;
      }
      
      private function setDesc(param1:String) : void
      {
         var _loc2_:Number = Number(smileySprite != null ? Math.max(10,40 - smileySprite.numChildren * 4) : 40);
         if(param1.length > _loc2_)
         {
            param1 = param1.slice(0,_loc2_);
            param1 += "...";
         }
         desc.text = param1;
         desc.y = title.y + title.height + 3 * app.config.stageScaleY;
         desc.validate();
         if(smileySprite != null)
         {
            smileySprite.x = desc.x + desc.width + 3 * app.config.stageScaleY;
            smileySprite.y = desc.y - 5 * app.config.stageScaleY;
         }
      }
      
      public function setSmileys(param1:String, param2:String, param3:Boolean) : void
      {
         var _loc5_:int = 0;
         var _loc7_:Image = null;
         var _loc4_:int = 0;
         var _loc6_:int = 0;
         if(smileySprite != null)
         {
            removeChild(smileySprite);
         }
         if(nextNodeText != null && nextNodeText.length > 0 && param2 != null && param2 != "null" && param2 != "")
         {
            smileySprite = new Sprite();
            addChild(smileySprite);
            _loc5_ = 1;
            if(param1 != null && param1 != "null" && param1 != "")
            {
               _loc5_ = int(param1);
            }
            _loc4_ = 0;
            _loc6_ = 0;
            while(_loc6_ < _loc5_)
            {
               _loc7_ = app.assets.getTextureAsImage(param2);
               if(_loc5_ == 1 && param3)
               {
                  _loc7_.width = 92 * app.config.stageScaleY;
                  _loc7_.height = 92 * app.config.stageScaleY;
               }
               else
               {
                  _loc7_.width = 46 * app.config.stageScaleY;
                  _loc7_.height = 46 * app.config.stageScaleY;
               }
               _loc7_.x = _loc4_;
               _loc7_.y = 0;
               smileySprite.addChild(_loc7_);
               _loc4_ = _loc7_.x + _loc7_.width + 2 * app.config.stageScaleY;
               _loc6_++;
            }
         }
      }
      
      public function setCustom(param1:Object) : Boolean
      {
         this.currentData = param1;
         this.chatType = app.chatTypesModel.getTypeById(param1.chat_type_id);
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
         var _loc2_:String = app.langModel.getLang(param1.title_id,true);
         title.text = _loc2_ ? _loc2_ : app.langModel.getLang(chatType.name);
         title.validate();
         var _loc3_:String = app.langModel.getLang(param1.text_id,true);
         setDesc(_loc3_);
         setSmileys(param1.text_smileycount,param1.text_smiley,_loc3_ == null);
         return true;
      }
      
      public function setCountdown(param1:Object) : Boolean
      {
         this.currentData = param1;
         this.chatType = app.chatTypesModel.getTypeById(param1.chat_type_id);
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
         var _loc2_:Date = new Date();
         var _loc3_:Number = _loc2_.time + param1.node.nodePayload["countdown_start"] * 1000;
         countdown = new CountdownTimer(_loc3_);
         countdown.addEventListener("countdownUpdate",onCountdownUpdate,false,0,true);
         countdown.addEventListener("countdownComplete",onCountdownComplete,false,0,true);
         setTimeout(hideCountdownToast,param1.node.nodePayload["countdown_duration"] * 1000);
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
      
      public function setGallery(param1:Object) : Boolean
      {
         this.modus = "gallery";
         this.gallery = param1;
         this.chatType = app.chatTypesModel.getTypeByGalleryGroupId(param1.gallery_group_id);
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
      
      public function setLink(param1:Number) : Boolean
      {
         this.modus = "link";
         this.chatType = app.chatTypesModel.getTypeById(param1);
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
      
      public function setNote(param1:Number) : Boolean
      {
         this.modus = "note";
         this.chatType = app.chatTypesModel.getTypeById(param1);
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
      
      public function onCountdownUpdate(param1:CountdownEvent) : void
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
      
      public function onCountdownComplete(param1:CountdownEvent) : void
      {
         this.removeCdCountdown();
      }
      
      private function touchHandler(param1:TouchEvent) : void
      {
         var _loc3_:Image = null;
         var _loc2_:Touch = param1.getTouch(this);
         if(_loc2_ != null)
         {
            if(_loc2_.phase == "ended")
            {
               if(this.modus == "chattype" || this.modus == "gallery")
               {
                  this.hide();
                  _loc3_ = app.assets.getTextureAsImage("trans");
                  _loc3_.width = app.config.stageWidth;
                  _loc3_.height = app.config.stageHeight;
                  _loc3_.x = 0;
                  _loc3_.y = 0;
                  _loc3_.alpha = 0;
                  app.topLayer.addChild(_loc3_);
                  TweenMax.to(_loc3_,0.2,{
                     "alpha":1,
                     "onComplete":hideOverlay,
                     "onCompleteParams":[_loc3_]
                  });
               }
            }
         }
      }
      
      private function hideOverlay(param1:Image) : void
      {
         var _loc2_:Object = null;
         app.log("toast hideOverlay " + this.modus);
         if(this.modus == "chattype")
         {
            if(int(app.tutorialsModel.getStatusByKind("first_chapterend")) == 1)
            {
               _loc2_ = app.tutorialsModel.getTutorialByKind("first_chapterend");
               _loc2_.status = 2;
               app.tutorialsModel.saveTutorial(_loc2_,{"status":2});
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
            TweenMax.to(param1,0.2,{
               "alpha":0,
               "onComplete":hideOverlayFinish,
               "onCompleteParams":[param1]
            });
         }
      }
      
      private function hideOverlayFinish(param1:Image) : void
      {
         app.topLayer.removeChild(param1);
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
      
      private function onRemovedFromStage(param1:Event) : void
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

