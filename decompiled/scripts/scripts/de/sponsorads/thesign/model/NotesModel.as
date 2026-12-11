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
      
      public function init(param1:Array) : void
      {
         _notes = param1;
         dispatchEventWith("modelWasInitiated");
      }
      
      public function onExecFinish(param1:int = 0) : void
      {
         dispatchEventWith("modelWasUpdated");
      }
      
      public function getNoteByChatTypeId(param1:int) : Array
      {
         var _loc2_:Array = [];
         var _loc3_:int = 0;
         while(_loc3_ < _notes.length)
         {
            if(_notes[_loc3_].chat_type_id == param1)
            {
               _loc2_.push(_notes[_loc3_]);
            }
            _loc3_++;
         }
         return _loc2_;
      }
      
      public function getNoteById(param1:int) : Object
      {
         var _loc2_:int = 0;
         while(_loc2_ < _notes.length)
         {
            if(_notes[_loc2_].id == param1)
            {
               return _notes[_loc2_];
            }
            _loc2_++;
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
         var _loc1_:int = 0;
         var _loc2_:Number = 0;
         _loc1_ = 0;
         while(_loc1_ < this.notes.length)
         {
            if(this.notes[_loc1_].read == 0)
            {
               _loc2_ += 1;
            }
            _loc1_++;
         }
         return _loc2_;
      }
      
      public function setAllRead() : void
      {
         var i:int = 0;
         while(i < this.notes.length)
         {
            this.notes[i].read = 1;
            i = i + 1;
         }
         app.db.exec("UPDATE notes SET read = 1",function(param1:Number):void
         {
            dispatchEventWith("readMedia");
         });
      }
      
      public function getAllNotes() : Array
      {
         return this._notes;
      }
      
      public function addNote(param1:Object) : void
      {
         app.db.exec("INSERT INTO notes (text_id, chat_type_id, filename, read, text_smiley, text_smileycount, is_premium) VALUES (\'" + param1["text_id"] + "\', \'" + param1["chat_type_id"] + "\', \'" + param1["filename"] + "\', 0, \'" + param1["text_smiley"] + "\', \'" + param1["text_smileycount"] + "\', \'" + param1["premium"] + "\')",addNoteFinish);
         var _loc2_:Boolean = app.toast.setNote(param1["chat_type_id"]);
         if(_loc2_)
         {
            app.toast.show();
         }
      }
      
      private function addNoteFinish(param1:Object) : void
      {
         app.db.query("SELECT * FROM notes ORDER BY id DESC",reloadFinished);
      }
      
      private function reloadFinished(param1:Array) : void
      {
         _notes = param1;
         dispatchEventWith("newMediaAvailable");
      }
      
      public function get notes() : Array
      {
         return _notes;
      }
      
      public function set notes(param1:Array) : void
      {
         _notes = param1;
      }
   }
}

