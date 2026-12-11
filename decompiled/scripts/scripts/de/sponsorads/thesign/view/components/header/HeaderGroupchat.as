package de.sponsorads.thesign.view.components.header
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.events.Event;
   
   public class HeaderGroupchat extends MainView
   {
      
      private const CHAR_LIMIT:int = 20;
      
      private var avatar:Image;
      
      private var nameLabel:Label;
      
      private var statusLabel:Label;
      
      private var chatType:Object;
      
      private var members:Array;
      
      public function HeaderGroupchat(param1:Object)
      {
         super();
         this.chatType = param1;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         this.members = app.nodesModel.getGroupMembers(chatType,true);
         this.setAvatar();
         nameLabel = new Label();
         nameLabel.x = avatar.x + avatar.width + 10 * app.config.stageScaleY;
         nameLabel.y = 13 * app.config.stageScaleY;
         nameLabel.text = "............";
         nameLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32 * app.config.stageScaleY,16777215,"left",-4);
         nameLabel.textRendererProperties.wordWrap = false;
         addChild(nameLabel);
         nameLabel.validate();
         statusLabel = new Label();
         statusLabel.x = nameLabel.x;
         statusLabel.y = nameLabel.y + nameLabel.height - 0 * app.config.stageScaleY;
         statusLabel.text = app.nodesModel.getGroupchatTitle(chatType);
         statusLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",25 * app.config.stageScaleY,14342874,"left",-4);
         statusLabel.textRendererProperties.wordWrap = false;
         addChild(statusLabel);
         statusLabel.validate();
         app.chatTypesModel.addEventListener("chatTypeAvatarHasBeenChanged",setAvatar);
      }
      
      public function addMember(param1:int) : void
      {
         if(this.members.indexOf(param1) > -1)
         {
            return;
         }
         this.members.push(param1);
         setMemberLabel();
      }
      
      private function setMemberLabel() : void
      {
         var _loc1_:int = 0;
         var _loc3_:Object = null;
         var _loc2_:String = "";
         _loc1_ = 0;
         while(_loc1_ < members.length)
         {
            _loc3_ = app.chatTypesModel.getTypeById(members[_loc1_]);
            if(_loc3_ != null)
            {
               if(_loc1_ > 0)
               {
                  _loc2_ += ", ";
               }
               _loc2_ += app.langModel.getLang(_loc3_.name);
            }
            _loc1_++;
         }
         if(_loc2_.length > 20)
         {
            _loc2_ = _loc2_.slice(0,20) + "...";
         }
         statusLabel.text = _loc2_;
      }
      
      public function setMaxWidth(param1:Number) : void
      {
         nameLabel.width = param1;
         statusLabel.width = param1;
         nameLabel.validate();
         statusLabel.validate();
      }
      
      public function setAvatar(param1:Event = null) : void
      {
         if(param1 && param1.data.chattype_id != this.chatType.id)
         {
            return;
         }
         if(param1)
         {
            setAvatarFinished();
         }
         else
         {
            setAvatarFinished();
         }
      }
      
      private function setAvatarFinished() : void
      {
         if(avatar && this.contains(avatar))
         {
            this.removeChild(avatar);
         }
         avatar = app.assets.getTextureAsImage("avatar_" + this.chatType.avatar);
         avatar.width = 90 * app.config.stageScaleY;
         avatar.height = 90 * app.config.stageScaleY;
         avatar.x = 0;
         avatar.y = 0;
         addChild(avatar);
      }
      
      public function setName(param1:String) : void
      {
         nameLabel.text = app.langModel.getLang(param1);
         nameLabel.validate();
         var _loc2_:Number = 180 * app.config.stageScaleY;
         if(nameLabel.width > _loc2_)
         {
            nameLabel.width = _loc2_;
            nameLabel.validate();
         }
      }
      
      public function isOnline(param1:Boolean) : void
      {
         if(param1)
         {
            statusLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",25 * app.config.stageScaleY,16777215,"left",-4);
            statusLabel.text = app.langModel.getLang("Online");
         }
         else
         {
            statusLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",25 * app.config.stageScaleY,16726843,"left",-4);
            statusLabel.text = app.langModel.getLang("Offline");
         }
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         app.chatTypesModel.removeEventListener("chatTypeAvatarHasBeenChanged",setAvatar);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

