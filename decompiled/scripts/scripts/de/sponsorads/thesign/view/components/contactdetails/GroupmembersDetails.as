package de.sponsorads.thesign.view.components.contactdetails
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class GroupmembersDetails extends MainView
   {
      
      public static const SHOW_CHATTYPE:String = "show_chattype";
      
      private var content:Sprite;
      
      private var title:Label;
      
      private var subtitle:Label;
      
      private var none:Label;
      
      private var line:Image;
      
      private var members:Array;
      
      private var is_clickable:Boolean = true;
      
      private var chatType:Object;
      
      private var latestClickedEntry:GroupmembersEntryDetails;
      
      public function GroupmembersDetails()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         title = new Label();
         title.width = app.config.stageWidth;
         title.x = 30 * app.config.stageScaleX;
         title.y = 0;
         title.text = app.langModel.getLang("Teilnehmer");
         title.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",34 * app.config.stageScaleY,16777215,"left",-4);
         title.textRendererProperties.wordWrap = false;
         title.touchable = false;
         addChild(title);
         subtitle = new Label();
         subtitle.width = app.config.stageWidth;
         subtitle.x = title.x;
         subtitle.y = 34 * app.config.stageScaleY;
         subtitle.text = app.langModel.getLang("Teilnehmer2");
         subtitle.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",22 * app.config.stageScaleY,11447980,"left",-4);
         subtitle.textRendererProperties.wordWrap = false;
         subtitle.touchable = false;
         addChild(subtitle);
         content = new Sprite();
         content.x = 0;
         content.y = 0;
         addChild(content);
         line = app.assets.getTextureAsImage("line2");
         line.width = app.config.stageWidth - 40 * app.config.stageScaleY;
         line.height = 2 * app.config.stageScaleY;
         line.x = 20 * app.config.stageScaleY;
         addChild(line);
      }
      
      public function setChatType(param1:Object) : void
      {
         this.chatType = param1;
         this.setMembers();
      }
      
      public function setMembers() : void
      {
         var _loc1_:GroupmembersEntryDetails = null;
         var _loc4_:Number = NaN;
         this.members = app.nodesModel.getGroupMembers(chatType,true);
         if(members == null)
         {
            return;
         }
         app.log("members " + members.length);
         var _loc3_:Number = 0;
         var _loc2_:Number = 0;
         _loc4_ = 0;
         while(_loc4_ < members.length)
         {
            _loc1_ = new GroupmembersEntryDetails(members[_loc4_]);
            _loc1_.x = _loc2_;
            _loc1_.y = _loc3_;
            _loc1_.addEventListener("mediaEntryClicked",onEntryClicked);
            content.addChild(_loc1_);
            _loc2_ += _loc1_.width + 20 * app.config.stageScaleX;
            if((_loc4_ + 1) % 4 == 0)
            {
               _loc2_ = 0;
               _loc3_ += _loc1_.height + 20 * app.config.stageScaleX;
            }
            _loc4_++;
         }
         if(content.numChildren == 0)
         {
            none = new Label();
            none.width = app.config.stageWidth;
            none.x = 0;
            none.y = 0;
            none.text = app.langModel.getLang("Keine Teilnehmer gefunden");
            none.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",24 * app.config.stageScaleY,16777215,"left",-4);
            none.textRendererProperties.wordWrap = false;
            none.touchable = false;
            content.addChild(none);
         }
         app.dispatchBgLoadFinished();
      }
      
      public function positionItems() : void
      {
         content.x = 30 * app.config.stageScaleX;
         content.y = subtitle.y + subtitle.height + 15 * app.config.stageScaleY;
         line.y = content.y + content.height + 30 * app.config.stageScaleY;
      }
      
      private function onEntryClicked(param1:Event) : void
      {
         if(!this.is_clickable)
         {
            return;
         }
         var _loc2_:GroupmembersEntryDetails = GroupmembersEntryDetails(param1.currentTarget);
         this.dispatchEventWith("show_chattype",false,{"chatType":_loc2_.chatType});
      }
      
      public function setClickable(param1:Boolean) : void
      {
         this.is_clickable = param1;
      }
      
      public function unloadContent() : void
      {
         while(content.numChildren > 0)
         {
            content.removeChildAt(0);
         }
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

