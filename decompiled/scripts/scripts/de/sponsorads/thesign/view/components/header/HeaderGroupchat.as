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
      
      public function HeaderGroupchat(chatType:Object)
      {
         super();
         this.chatType = chatType;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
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
      
      public function addMember(chatTypeId:int) : void
      {
         if(this.members.indexOf(chatTypeId) > -1)
         {
            return;
         }
         this.members.push(chatTypeId);
         setMemberLabel();
      }
      
      private function setMemberLabel() : void
      {
         var i:int = 0;
         var chatTypeMember:Object = null;
         var membersText:String = "";
         for(i = 0; i < members.length; )
         {
            chatTypeMember = app.chatTypesModel.getTypeById(members[i]);
            if(chatTypeMember != null)
            {
               if(i > 0)
               {
                  membersText += ", ";
               }
               membersText += app.langModel.getLang(chatTypeMember.name);
            }
            i++;
         }
         if(membersText.length > 20)
         {
            membersText = membersText.slice(0,20) + "...";
         }
         statusLabel.text = membersText;
      }
      
      public function setMaxWidth(maxWidth:Number) : void
      {
         nameLabel.width = maxWidth;
         statusLabel.width = maxWidth;
         nameLabel.validate();
         statusLabel.validate();
      }
      
      public function setAvatar(evt:Event = null) : void
      {
         if(evt && evt.data.chattype_id != this.chatType.id)
         {
            return;
         }
         if(evt)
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
      
      public function setName(name:String) : void
      {
         nameLabel.text = app.langModel.getLang(name);
         nameLabel.validate();
         var maxWidth:Number = 180 * app.config.stageScaleY;
         if(nameLabel.width > maxWidth)
         {
            nameLabel.width = maxWidth;
            nameLabel.validate();
         }
      }
      
      public function isOnline(bool:Boolean) : void
      {
         if(bool)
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
      
      private function onRemovedFromStage(event:Event) : void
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

