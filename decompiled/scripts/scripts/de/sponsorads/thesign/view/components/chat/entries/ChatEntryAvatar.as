package de.sponsorads.thesign.view.components.chat.entries
{
   import de.sponsorads.thesign.view.MainView;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   
   public class ChatEntryAvatar extends MainView
   {
      
      public static const AVATAR_SIZE:Number = 90;
      
      private var chatType:Object;
      
      private var chatTypeChapter:Object;
      
      private var avatarSprite:Sprite;
      
      private var avatarBg:Image;
      
      private var avatar:Image;
      
      public function ChatEntryAvatar(chatType:Object, chatTypeChapter:Object = null)
      {
         super();
         this.chatType = chatType;
         this.chatTypeChapter = chatTypeChapter ? chatTypeChapter : chatType;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         this.setAvatar();
      }
      
      private function setAvatar() : void
      {
         if(this.chatType == null)
         {
            return;
         }
         if(avatarSprite && this.contains(avatarSprite))
         {
            this.removeChild(avatarSprite);
         }
         avatarSprite = new Sprite();
         avatarSprite.x = 10 * app.config.stageScaleY;
         avatarSprite.y = 0;
         addChild(avatarSprite);
         avatarBg = app.assets.getTextureAsImage("avatar_outline_details");
         avatarBg.width = (90 + 4) * app.config.stageScaleY;
         avatarBg.height = (90 + 4) * app.config.stageScaleY;
         avatarBg.x = 0;
         avatarBg.y = 0;
         avatarSprite.addChild(avatarBg);
         avatar = app.assets.getTextureAsImage("avatar_" + this.chatType.avatar);
         if(avatar == null)
         {
            app.log("Avatar nicht gefunden: " + this.chatType.avatar);
         }
         avatar.width = 90 * app.config.stageScaleY;
         avatar.height = 90 * app.config.stageScaleY;
         avatar.x = 2 * app.config.stageScaleY;
         avatar.y = 2 * app.config.stageScaleY;
         avatarSprite.addChild(avatar);
      }
      
      public function setTouchEvent(enabled:Boolean = true) : void
      {
         if(enabled)
         {
            this.addEventListener("touch",onTouchEvent);
         }
         else
         {
            this.removeEventListener("touch",onTouchEvent);
         }
      }
      
      private function onTouchEvent(evt:TouchEvent) : void
      {
         var touch:Touch = evt.getTouch(this);
         if(touch != null && touch.phase == "ended")
         {
            app.dispatchAvatarClicked(chatType,chatTypeChapter);
         }
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         this.removeEventListener("touch",onTouchEvent);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

