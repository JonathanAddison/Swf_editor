package de.sponsorads.thesign.view.components.chat
{
   import de.sponsorads.thesign.view.MainView;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class WritingAvatar extends MainView
   {
      
      public static const AVATAR_SIZE:Number = 48;
      
      public var chatType:Object;
      
      private var avatarSprite:Sprite;
      
      private var avatar:Image;
      
      public function WritingAvatar(chatType:Object)
      {
         super();
         this.chatType = chatType;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         avatarSprite = new Sprite();
         avatarSprite.x = 10 * app.config.stageScaleY;
         avatarSprite.y = 0;
         addChild(avatarSprite);
         avatar = app.assets.getTextureAsImage("avatar_" + this.chatType.avatar);
         if(avatar == null)
         {
            app.log("Avatar nicht gefunden: " + this.chatType.avatar);
         }
         avatar.width = 48 * app.config.stageScaleY;
         avatar.height = 48 * app.config.stageScaleY;
         avatar.x = 0;
         avatar.y = 0;
         avatarSprite.addChild(avatar);
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

