package de.sponsorads.thesign.model
{
   public final class NotesModel extends MainModel
   {
      
      public static const UPDATE:String = "modelWasUpdated";
      
      public static const INIT:String = "modelWasInitiated";
      
      public static const NEW_NOTE:String = "newMediaAvailable";
      
      public static const NOTE_READ:String = "readMedia";
      
      private var _notes:Array;
      
      public function NotesModel()
      {
         super();
         app.db.query("SELECT * FROM notes ORDER BY id DESC",init);
      }
      
      public function init(data:Array) : void
      {
         _notes = data;
         dispatchEventWith("modelWasInitiated");
      }
      
      public function onExecFinish(id:int = 0) : void
      {
         dispatchEventWith("modelWasUpdated");
      }
      
      public function getNoteByChatTypeId(id:int) : Array
      {
         var notesFound:Array = [];
         var i:int = 0;
         while(i < _notes.length)
         {
            if(_notes[i].chat_type_id == id)
            {
               notesFound.push(_notes[i]);
            }
            i++;
         }
         return notesFound;
      }
      
      public function getNoteById(id:int) : Object
      {
         var i:int = 0;
         while(i < _notes.length)
         {
            if(_notes[i].id == id)
            {
               return _notes[i];
            }
            i++;
         }
         return null;
      }
      
      public function getLatestNote() : Object
      {
         if(_notes != null && notes.length > 0)
         {
            return _notes[0];
         }
         return null;
      }
      
      public function countActiveNotes() : Number
      {
         var i:int = 0;
         var counter:Number = 0;
         for(i = 0; i < this.notes.length; )
         {
            if(this.notes[i].read == 0)
            {
               counter += 1;
            }
            i++;
         }
         return counter;
      }
      
      public function setAllRead() : void
      {
         var i:int;
         for(i = 0; i < this.notes.length; )
         {
            this.notes[i].read = 1;
            i = i + 1;
         }
         app.db.exec("UPDATE notes SET read = 1",function(data:Number):void
         {
            dispatchEventWith("readMedia");
         });
      }
      
      public function getAllNotes() : Array
      {
         return this._notes;
      }
      
      public function addNote(data:Object) : void
      {
         app.db.exec("INSERT INTO notes (text_id, chat_type_id, filename, read, text_smiley, text_smileycount, is_premium) VALUES (\'" + data["text_id"] + "\', \'" + data["chat_type_id"] + "\', \'" + data["filename"] + "\', 0, \'" + data["text_smiley"] + "\', \'" + data["text_smileycount"] + "\', \'" + data["premium"] + "\')",addNoteFinish);
         var success:Boolean = app.toast.setNote(data["chat_type_id"]);
         if(success)
         {
            app.toast.show();
         }
      }
      
      private function addNoteFinish(data:Object) : void
      {
         app.db.query("SELECT * FROM notes ORDER BY id DESC",reloadFinished);
      }
      
      private function reloadFinished(data:Array) : void
      {
         _notes = data;
         dispatchEventWith("newMediaAvailable");
      }
      
      public function get notes() : Array
      {
         return _notes;
      }
      
      public function set notes(value:Array) : void
      {
         _notes = value;
      }
   }
}

