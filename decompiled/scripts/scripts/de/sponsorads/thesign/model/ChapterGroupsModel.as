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
      
      public function init(param1:Array) : void
      {
         _chapter_groups = param1;
         dispatchEventWith("modelWasInitiated");
      }
      
      public function getChapterGroupById(param1:Number) : Object
      {
         var _loc2_:int = 0;
         while(_loc2_ < _chapter_groups.length)
         {
            if(_chapter_groups[_loc2_].id == param1)
            {
               return _chapter_groups[_loc2_];
            }
            _loc2_++;
         }
         return null;
      }
      
      public function getNextChapterAfterGroup(param1:Number) : Number
      {
         app.log("getNextChapterAfterGroup " + param1);
         var _loc2_:int = 0;
         while(_loc2_ < _chapter_groups.length)
         {
            if(_chapter_groups[_loc2_].id == param1)
            {
               return _chapter_groups[_loc2_].next_chapter_id;
            }
            _loc2_++;
         }
         return -1;
      }
      
      public function save(param1:Object, param2:Function = null) : void
      {
         app.db.query("UPDATE galleries SET is_available = \'" + param1.is_available + "\', is_unlocked = \'" + param1.is_unlocked + "\' WHERE id = " + param1.id,param2);
      }
   }
}

