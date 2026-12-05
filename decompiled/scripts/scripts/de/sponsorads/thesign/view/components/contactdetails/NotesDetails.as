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
      
      private function onAddedToStage(event:Event) : void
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
      
      public function setChatType(chatType:Object) : void
      {
         this.chatType = chatType;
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
         var entry:NotesEntryDetails = null;
         var i:Number = NaN;
         this.unloadContent();
         notes = app.notesModel.getNoteByChatTypeId(chatType.id);
         var y:Number = 0;
         var x:Number = 0;
         for(i = 0; i < notes.length; )
         {
            entry = new NotesEntryDetails(notes[i]);
            entry.x = x;
            entry.y = y;
            entry.addEventListener("noteEntryClicked",onNoteListEntryClicked);
            noteContent.addChild(entry);
            y += entry.height + 10 * app.config.stageScaleX;
            i++;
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
      
      private function onNoteListEntryClicked(evt:Event) : void
      {
         if(!this.is_clickable)
         {
            return;
         }
         app.playSound("click");
         var premium_active:int = int(app.settingsModel.getSetting("premium_notes"));
         var premium:Boolean = app.settingsModel.hasPremium();
         var entry:NotesEntryDetails = NotesEntryDetails(evt.currentTarget);
         if(premium_active == 1 && entry.note.is_premium != 0 && !premium)
         {
            app.showPaymentOverlay("default",true);
         }
         else
         {
            entry.showContent();
         }
      }
      
      public function setClickable(bool:Boolean) : void
      {
         this.is_clickable = bool;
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

