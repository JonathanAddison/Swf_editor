package de.sponsorads.thesign.view.components.contactdetails
{
   import com.greensock.TweenMax;
   import de.sponsorads.thesign.view.MainView;
   import starling.display.Image;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   
   public class GroupmembersEntryDetails extends MainView
   {
      
      public static const ENTRY_CLICKED:String = "mediaEntryClicked";
      
      public var chatTypeId:int;
      
      public var chatType:Object;
      
      private var avatar:Image;
      
      public function GroupmembersEntryDetails(param1:int)
      {
         super();
         this.chatTypeId = param1;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         chatType = app.chatTypesModel.getTypeById(chatTypeId);
         this.setPreview();
         this.addEventListener("touch",touchHandler);
      }
      
      private function setPreview() : void
      {
         if(avatar != null && contains(avatar))
         {
            removeChild(avatar);
         }
         avatar = app.assets.getTextureAsImage("avatar_" + this.chatType.avatar);
         avatar.width = 130 * app.config.stageScaleX;
         avatar.height = 130 * app.config.stageScaleX;
         addChild(avatar);
         TweenMax.fromTo(this,0.2,{"alpha":0},{
            "delay":0.2,
            "alpha":1
         });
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
                  this.dispatchEventWith("mediaEntryClicked",false,null);
               }
            }
         }
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         this.removeEventListener("touch",touchHandler);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

