package de.sponsorads.thesign.view.components.contactdetails
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   
   public class NotesEntryDetails extends MainView
   {
      
      public static const ENTRY_CLICKED:String = "noteEntryClicked";
      
      private var noteIcon:Image;
      
      private var noteTitle:Label;
      
      private var noteRead:Image;
      
      private var smileySprite:Sprite;
      
      private var premium:Image;
      
      public var note:Object;
      
      public var chatType:Object;
      
      public function NotesEntryDetails(param1:Object)
      {
         super();
         this.note = param1;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         chatType = app.chatTypesModel.getTypeById(note.chat_type_id);
         var _loc2_:int = int(app.settingsModel.getSetting("premium_notes"));
         if(_loc2_ == 0 || note.is_premium != 1)
         {
            noteIcon = app.assets.getTextureAsImage("icon_notes");
            noteIcon.width = 32 * app.config.stageScaleY;
            noteIcon.height = 32 * app.config.stageScaleY;
            noteIcon.x += 4 * app.config.stageScaleX;
            noteIcon.y = 0;
            addChild(noteIcon);
         }
         else if(note.is_premium == 1)
         {
            premium = app.assets.getTextureAsImage("star_icon");
            premium.width = 36 * app.config.stageScaleY;
            premium.height = 36 * app.config.stageScaleY;
            premium.x = 0;
            premium.y -= 6 * app.config.stageScaleX;
            addChild(premium);
         }
         noteTitle = new Label();
         noteTitle.height = 46 * app.config.stageScaleY;
         if(_loc2_ != 1 || _loc2_ == 1 && note.is_premium != 1)
         {
            noteTitle.x = noteIcon.x + noteIcon.width + 15 * app.config.stageScaleX;
         }
         else if(_loc2_ == 1 && note.is_premium == 1)
         {
            noteTitle.x = premium.x + premium.width + 15 * app.config.stageScaleX;
         }
         noteTitle.y = 1 * app.config.stageScaleY;
         noteTitle.text = app.langModel.getLang(this.note.text_id);
         noteTitle.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",24 * app.config.stageScaleY,5223077,"left",-4);
         noteTitle.textRendererProperties.wordWrap = true;
         noteTitle.touchable = true;
         addChild(noteTitle);
         setSmileys();
         if(smileySprite != null)
         {
            noteTitle.validate();
            smileySprite.x = noteTitle.x + noteTitle.width + 5 * app.config.stageScaleY;
            smileySprite.y = -(6 * app.config.stageScaleY);
         }
         this.addEventListener("touch",touchHandler);
      }
      
      private function setSmileys() : void
      {
         var _loc2_:int = 0;
         var _loc4_:Image = null;
         var _loc1_:int = 0;
         var _loc3_:int = 0;
         if(note.text_smiley != null && note.text_smiley != "null" && note.text_smiley != "")
         {
            smileySprite = new Sprite();
            addChild(smileySprite);
            _loc2_ = 1;
            if(note.text_smileycount != null && note.text_smileycount != "null" && note.text_smileycount != "")
            {
               _loc2_ = int(note.text_smileycount);
            }
            _loc1_ = 0;
            _loc3_ = 0;
            while(_loc3_ < _loc2_)
            {
               _loc4_ = app.assets.getTextureAsImage(note.text_smiley);
               _loc4_.width = 46 * app.config.stageScaleY;
               _loc4_.height = 46 * app.config.stageScaleY;
               _loc4_.x = _loc1_;
               _loc4_.y = 0;
               smileySprite.addChild(_loc4_);
               _loc1_ = _loc4_.x + _loc4_.width + 2 * app.config.stageScaleY;
               _loc3_++;
            }
         }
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
                  this.dispatchEventWith("noteEntryClicked",false,null);
               }
            }
         }
      }
      
      public function showContent() : void
      {
         var _loc2_:Object = null;
         var _loc1_:String = app.langModel.getLang(note.filename);
         app.log("Notes showContent " + note.filename + "; " + _loc1_);
         if(_loc1_ != null && _loc1_ != "")
         {
            _loc2_ = {
               "filename":_loc1_,
               "scale_type":"vertical"
            };
            app.showFullscreenPicture(_loc2_,100,100);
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

