package de.sponsorads.thesign.model
{
   public final class ChapterGroupsModel extends MainModel
   {
      
      public static const UPDATE:String = "modelWasUpdated";
      
      public static const INIT:String = "modelWasInitiated";
      
      private var _chapter_groups:Array;
      
      public function ChapterGroupsModel()
      {
         super();
         app.db.query("SELECT * FROM chapter_groups",init);
      }
      
      public function init(data:Array) : void
      {
         _chapter_groups = data;
         dispatchEventWith("modelWasInitiated");
      }
      
      public function getChapterGroupById(chapter_group_id:Number) : Object
      {
         var i:int = 0;
         while(i < _chapter_groups.length)
         {
            if(_chapter_groups[i].id == chapter_group_id)
            {
               return _chapter_groups[i];
            }
            i++;
         }
         return null;
      }
      
      public function getNextChapterAfterGroup(chapter_group_id:Number) : Number
      {
         app.log("getNextChapterAfterGroup " + chapter_group_id);
         var i:int = 0;
         while(i < _chapter_groups.length)
         {
            if(_chapter_groups[i].id == chapter_group_id)
            {
               return _chapter_groups[i].next_chapter_id;
            }
            i++;
         }
         return -1;
      }
      
      public function save(entry:Object, cb:Function = null) : void
      {
         app.db.query("UPDATE galleries SET is_available = \'" + entry.is_available + "\', is_unlocked = \'" + entry.is_unlocked + "\' WHERE id = " + entry.id,cb);
      }
   }
}

