package de.sponsorads.thesign.view.components.chat.entries
{
   import com.greensock.TweenLite;
   import com.greensock.TweenMax;
   import de.sponsorads.thesign.view.components.Displaytext;
   import de.sponsorads.thesign.view.components.chat.FileContainer;
   import feathers.controls.Button;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import flash.geom.Rectangle;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class ChatDisplaytext extends ChatEntry implements IChatEntry
   {
      
      private const BUBBLE_PADDING:Number = 15;
      
      private var _status:String;
      
      private var initialized:Boolean = false;
      
      private var transitionTween:TweenLite;
      
      private var showArrow:Boolean;
      
      private var sound:Boolean;
      
      private var chatType:Object;
      
      private var chatTypeChapter:Object;
      
      private var bubbleSprite:Sprite;
      
      private var bubble_arrow:Image;
      
      private var bubble:Image;
      
      private var avatar:ChatEntryAvatar;
      
      private var name_label:Label;
      
      private var btn_show:Button;
      
      private var fileContainer:FileContainer;
      
      public function ChatDisplaytext(param1:Object, param2:Boolean = true, param3:Boolean = true, param4:Number = 0)
      {
         super();
         this._type = "displaytext";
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
         this.sound = param2;
         this.showArrow = param3;
         this._gap = param4;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         var _loc2_:int = 0;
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
            bubble.width = (app.config.stageWidth - bubbleSprite.x) * 0.91;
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
         if(this.chatType != null && this.chatTypeChapter.is_groupchat == "1")
         {
            _loc2_ = 12570728;
            if(chatType.color_groupchat != null && chatType.color_groupchat != "null" && chatType.color_groupchat != "")
            {
               _loc2_ = int(uint(chatType.color_groupchat));
            }
            name_label = new Label();
            name_label.text = app.langModel.getLang(this.chatType.name);
            name_label.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",26 * app.config.stageScaleY,_loc2_,"left",2);
            name_label.textRendererProperties.wordWrap = true;
            bubbleSprite.addChild(name_label);
            name_label.validate();
            name_label.alignPivot("left","top");
            name_label.x = bubble.x + 25 * app.config.stageScaleX;
            name_label.y = bubble.y + 15 * app.config.stageScaleY;
         }
         setupAsFile();
         playSound();
         this.hide();
      }
      
      private function setupAsFile() : void
      {
         fileContainer = new FileContainer(node);
         fileContainer.scaleX = 0.7;
         fileContainer.scaleY = 0.7;
         bubbleSprite.addChild(fileContainer);
         bubble.width = fileContainer.width + 20;
         bubble.height = fileContainer.height + 25;
         if(node.nodePayload.side == null || node.nodePayload.side == "left")
         {
            fileContainer.x = bubble.x + 10;
            fileContainer.y = bubble.y + 10;
         }
         else
         {
            fileContainer.x = bubble.x - bubble.width + 10;
         }
         if(name_label != null)
         {
            fileContainer.y = name_label.y + name_label.height + 2;
         }
         else
         {
            fileContainer.y = bubble.y + 10;
         }
         bubble.width = fileContainer.width + 20;
         bubble.height = fileContainer.height + fileContainer.y + 10;
         setBtnShow();
      }
      
      private function setBtnShow() : void
      {
         if(btn_show != null)
         {
            bubbleSprite.removeChild(btn_show);
         }
         btn_show = new Button();
         btn_show.width = bubble.width;
         btn_show.height = bubble.height;
         btn_show.x = bubble.x;
         btn_show.y = bubble.y;
         btn_show.name = "menu";
         btn_show.addEventListener("triggered",onShowDisplaytext);
         bubbleSprite.addChild(btn_show);
         if(node.nodePayload.side == null || node.nodePayload.side == "left")
         {
            btn_show.alignPivot("left","top");
         }
         else
         {
            btn_show.alignPivot("right","top");
         }
      }
      
      private function onShowDisplaytext(param1:Event) : void
      {
         app.playSound("click");
         var _loc2_:Displaytext = new Displaytext(node);
         app.addOverlay(_loc2_);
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
      
      public function show() : void
      {
         var _loc1_:Number = NaN;
         this.status = "listEntryIsVisible";
         if(this.initialized)
         {
            _loc1_ = 0;
         }
         else
         {
            _loc1_ = 0;
         }
         if(_loc1_ > 0)
         {
            if(this.transitionTween != null)
            {
               this.transitionTween.kill();
            }
            this.alpha = 0;
            this.transitionTween = TweenLite.to(this,_loc1_,{"alpha":1});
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
            }
            this.initialized = true;
         }
         this.visible = true;
      }
      
      public function hide() : void
      {
         this.status = "listEntryIsHidden";
         if(this.initialized)
         {
            this.alpha = 0;
            this.hideFinished();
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
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
      
      public function get inactiveEntry() : Boolean
      {
         return false;
      }
      
      public function set inactiveEntry(param1:Boolean) : void
      {
      }
      
      public function updateTime(param1:int) : void
      {
      }
      
      public function refreshContent() : void
      {
      }
   }
}

