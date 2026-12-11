package de.sponsorads.thesign.view.components.contactdetails
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class NotesDetails extends MainView
   {
      
      private var noteContent:Sprite;
      
      private var noteTitle:Label;
      
      private var noteNone:Label;
      
      private var noteLine:Image;
      
      private var notes:Array;
      
      private var is_clickable:Boolean = true;
      
      private var chatType:Object;
      
      public function NotesDetails()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         noteTitle = new Label();
         noteTitle.width = app.config.stageWidth;
         noteTitle.x = 30 * app.config.stageScaleX;
         noteTitle.y = 0;
         noteTitle.text = app.langModel.getLang("Notizen");
         noteTitle.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",34 * app.config.stageScaleY,16777215,"left",-4);
         noteTitle.textRendererProperties.wordWrap = false;
         noteTitle.touchable = false;
         addChild(noteTitle);
         noteContent = new Sprite();
         noteContent.x = 0;
         noteContent.y = 0;
         addChild(noteContent);
         noteLine = app.assets.getTextureAsImage("line_white");
         noteLine.width = app.config.stageWidth - 40 * app.config.stageScaleY;
         noteLine.height = 2 * app.config.stageScaleY;
         noteLine.x = 20 * app.config.stageScaleY;
         noteLine.color = 2236962;
         addChild(noteLine);
      }
      
      public function setChatType(param1:Object) : void
      {
         this.chatType = param1;
         setNotes();
      }
      
      public function unloadContent() : void
      {
         while(noteContent.numChildren > 0)
         {
            noteContent.removeChildAt(0);
         }
      }
      
      public function setNotes() : void
      {
         var _loc1_:NotesEntryDetails = null;
         var _loc4_:Number = NaN;
         this.unloadContent();
         notes = app.notesModel.getNoteByChatTypeId(chatType.id);
         var _loc3_:Number = 0;
         var _loc2_:Number = 0;
         _loc4_ = 0;
         while(_loc4_ < notes.length)
         {
            _loc1_ = new NotesEntryDetails(notes[_loc4_]);
            _loc1_.x = _loc2_;
            _loc1_.y = _loc3_;
            _loc1_.addEventListener("noteEntryClicked",onNoteListEntryClicked);
            noteContent.addChild(_loc1_);
            _loc3_ += _loc1_.height + 10 * app.config.stageScaleX;
            _loc4_++;
         }
         if(noteContent.numChildren == 0)
         {
            noteNone = new Label();
            noteNone.width = app.config.stageWidth;
            noteNone.x = 0;
            noteNone.y = 0;
            noteNone.text = app.langModel.getLang("Keine Notizen gefunden");
            noteNone.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",24 * app.config.stageScaleY,16777215,"left",-4);
            noteNone.textRendererProperties.wordWrap = false;
            noteNone.touchable = false;
            noteContent.addChild(noteNone);
         }
         app.dispatchBgLoadFinished();
      }
      
      public function positionItems() : void
      {
         noteContent.x = 30 * app.config.stageScaleX;
         noteContent.y = noteTitle.y + noteTitle.height + 15 * app.config.stageScaleY;
         noteLine.y = noteContent.y + noteContent.height + 30 * app.config.stageScaleY;
      }
      
      private function onNoteListEntryClicked(param1:Event) : void
      {
         if(!this.is_clickable)
         {
            return;
         }
         app.playSound("click");
         var _loc3_:int = int(app.settingsModel.getSetting("premium_notes"));
         var _loc4_:Boolean = app.settingsModel.hasPremium();
         var _loc2_:NotesEntryDetails = NotesEntryDetails(param1.currentTarget);
         if(_loc3_ == 1 && _loc2_.note.is_premium != 0 && !_loc4_)
         {
            app.showPaymentOverlay("default",true);
         }
         else
         {
            _loc2_.showContent();
         }
      }
      
      public function setClickable(param1:Boolean) : void
      {
         this.is_clickable = param1;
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

