package de.sponsorads.thesign.model
{
   public final class ChaptersModel extends MainModel
   {
      
      public static const UPDATE:String = "modelWasUpdated";
      
      public static const INIT:String = "modelWasInitiated";
      
      public static const URL_CHECKSKIPCODE:String = "chapters/checkSkipcode";
      
      private var _chapters:Array;
      
      private var _cb_checkskipcode:Function;
      
      public function ChaptersModel()
      {
         super();
         app.db.query("SELECT * FROM chapters ORDER BY sort ASC",init);
      }
      
      public function init(param1:Array) : void
      {
         _chapters = param1;
         dispatchEventWith("modelWasInitiated");
      }
      
      public function onExecFinish(param1:int = 0) : void
      {
         dispatchEventWith("modelWasUpdated");
      }
      
      public function getStartingChapter() : Object
      {
         var _loc1_:int = 0;
         _loc1_ = 0;
         while(_loc1_ < this._chapters.length)
         {
            if(this._chapters[_loc1_].start == "true")
            {
               return this._chapters[_loc1_];
            }
            _loc1_++;
         }
         return null;
      }
      
      public function setStartchapter(param1:int) : void
      {
         var _loc3_:int = 0;
         app.log("setStartchapter chapter_id " + param1);
         var _loc2_:int = -1;
         _loc3_ = 0;
         while(_loc3_ < this._chapters.length)
         {
            if(this._chapters[_loc3_].sort != param1 && this._chapters[_loc3_].start == "true")
            {
               app.log("setStartchapter close " + this._chapters[_loc3_].sort);
               this._chapters[_loc3_].start = "false";
               this.saveChapter(this._chapters[_loc3_],{"start":"false"});
            }
            else if(this._chapters[_loc3_].sort == param1)
            {
               app.log("setStartchapter open " + this._chapters[_loc3_].sort);
               _loc2_ = int(this._chapters[_loc3_].chat_type_id);
               this._chapters[_loc3_].start = "true";
               this.saveChapter(this._chapters[_loc3_],{"start":"true"});
            }
            _loc3_++;
         }
         if(_loc2_ > 0)
         {
            app.chatTypesModel.setStarttype(_loc2_);
         }
      }
      
      public function checkSkipcode(param1:String, param2:Function) : void
      {
         this._cb_checkskipcode = param2;
         startUpdate(checkSkipcodeFinish,{"code":param1},"chapters/checkSkipcode",false,false);
      }
      
      private function checkSkipcodeFinish(param1:Object) : void
      {
         if(param1 == null || param1["success"] == false || param1["chapter_id"] == null)
         {
            if(_cb_checkskipcode != null)
            {
               _cb_checkskipcode(null);
               _cb_checkskipcode = null;
            }
            return;
         }
         if(_cb_checkskipcode != null)
         {
            _cb_checkskipcode(param1["chapter_id"]);
            _cb_checkskipcode = null;
         }
      }
      
      public function getActiveActivationcode() : Object
      {
         var _loc1_:int = 0;
         while(_loc1_ < _chapters.length)
         {
            if(_chapters[_loc1_].activationcode_active == 1 && _chapters[_loc1_].is_active == 0)
            {
               return _chapters[_loc1_];
            }
            _loc1_++;
         }
         return null;
      }
      
      public function getChapterSortsByGroupId(param1:Number) : Array
      {
         var _loc3_:Number = NaN;
         var _loc2_:Array = [];
         _loc3_ = 0;
         while(_loc3_ < this._chapters.length)
         {
            if(this._chapters[_loc3_].chapter_group_id == param1)
            {
               _loc2_.push(this._chapters[_loc3_].sort);
            }
            _loc3_++;
         }
         return _loc2_;
      }
      
      public function getAllChatTypesToChapterGroup(param1:Number) : Array
      {
         var _loc2_:Number = NaN;
         var _loc3_:Array = [];
         _loc2_ = 0;
         while(_loc2_ < _chapters.length)
         {
            if(_chapters[_loc2_].chapter_group_id == param1)
            {
               _loc3_.push(_chapters[_loc2_].chat_type_id);
            }
            _loc2_++;
         }
         return _loc3_;
      }
      
      public function skipToChapter(param1:Number) : void
      {
         var chapter:Object;
         var i:int;
         var nodeStart:Object;
         var stmts:Array;
         var chaptersToClose:Array;
         var chaptersToFinish:Array;
         var next_sort:Number;
         var currentTime:String;
         var chapter_id:Number = param1;
         app.log("skipToChapter " + chapter_id);
         app.backgroundLoader.stopLoading();
         app.startLoading();
         chapter = null;
         i = 0;
         while(i < this._chapters.length)
         {
            if(this._chapters[i].chapter_id == chapter_id)
            {
               chapter = this._chapters[i];
               break;
            }
            i = i + 1;
         }
         if(chapter == null)
         {
            app.log("skipToChapter Chapter not found");
            return;
         }
         nodeStart = app.nodesModel.getChapterstartNode(chapter.sort);
         if(nodeStart == null)
         {
            app.log("skipToChapter node start not found");
            return;
         }
         stmts = [];
         stmts.push("UPDATE chapters SET is_active = 0 WHERE is_active_default = 0 AND sort >= " + chapter.sort);
         stmts.push("UPDATE chapters SET is_active = 1 WHERE chapter_id = " + chapter_id);
         chaptersToClose = [];
         chaptersToFinish = [];
         i = 0;
         while(i < this._chapters.length)
         {
            if(this._chapters[i].sort >= chapter.sort)
            {
               chaptersToClose.push(this._chapters[i].sort);
            }
            if(this._chapters[i].sort < chapter.sort)
            {
               chaptersToFinish.push(this._chapters[i].sort);
            }
            if(chaptersToClose.length > 500)
            {
               stmts.push("UPDATE nodes SET status = \'closed\', sort = 0, date_start = -1, date_delay = -1 WHERE chapter_id IN (" + chaptersToClose.toString() + ")");
               chaptersToClose = [];
            }
            if(chaptersToFinish.length > 500)
            {
               stmts.push("UPDATE nodes SET status = \'finished\' WHERE status IN (\'open\', \'waiting\') AND chapter_id IN (" + chaptersToFinish.toString() + ")");
               chaptersToFinish = [];
            }
            i = i + 1;
         }
         if(chaptersToClose.length > 0)
         {
            stmts.push("UPDATE nodes SET status = \'closed\', sort = 0, date_start = -1, date_delay = -1 WHERE chapter_id IN (" + chaptersToClose.toString() + ")");
         }
         if(chaptersToFinish.length > 0)
         {
            stmts.push("UPDATE nodes SET status = \'finished\' WHERE status IN (\'open\', \'waiting\') AND chapter_id IN (" + chaptersToFinish.toString() + ")");
         }
         next_sort = int(app.settingsModel.getSetting("node_sort")) + 1;
         currentTime = app.nodesModel.getNextNodeDate(nodeStart.nodePayload["time"],5);
         stmts.push("UPDATE nodes SET status = \'open\', sort = " + next_sort + ", date_start = \'" + currentTime + "\' WHERE id = " + nodeStart.id);
         stmts.push("UPDATE chat_types SET online_status_list = 0 WHERE id != " + nodeStart.chat_type_id);
         stmts.push("UPDATE chat_types SET active = 1, is_available = 1, online_status_list = 1 WHERE id = " + nodeStart.chat_type_id);
         stmts.push("UPDATE settings SET node_sort = " + next_sort + ", current_day = " + nodeStart.day);
         app.db.transaction(stmts,function(param1:Boolean = true):void
         {
            app.reload();
         },true,15);
      }
      
      public function getChapterByChapterId(param1:Number) : Object
      {
         var _loc2_:int = 0;
         while(_loc2_ < _chapters.length)
         {
            if(_chapters[_loc2_].chapter_id == param1)
            {
               app.log("getChapterByChapterId " + _chapters[_loc2_].chapter_id + " == " + param1);
               return _chapters[_loc2_];
            }
            _loc2_++;
         }
         return null;
      }
      
      public function getChapterBySort(param1:Number) : Object
      {
         var _loc2_:int = 0;
         while(_loc2_ < _chapters.length)
         {
            if(_chapters[_loc2_].sort == param1)
            {
               return _chapters[_loc2_];
            }
            _loc2_++;
         }
         return null;
      }
      
      public function getChapterByActivationcode(param1:String) : Object
      {
         var _loc2_:int = 0;
         while(_loc2_ < _chapters.length)
         {
            if(_chapters[_loc2_].activationcode == param1)
            {
               return _chapters[_loc2_];
            }
            _loc2_++;
         }
         return null;
      }
      
      public function getNextChapterSort(param1:Number) : Number
      {
         var _loc2_:int = 0;
         while(_loc2_ < _chapters.length)
         {
            if(_chapters[_loc2_].individuelles_angebot == 0 && _chapters[_loc2_].sort > param1)
            {
               return _chapters[_loc2_].sort;
            }
            _loc2_++;
         }
         return -1;
      }
      
      public function saveChapter(param1:Object, param2:Object) : void
      {
         var _loc5_:String = "UPDATE chapters SET ";
         var _loc4_:Boolean = false;
         for(var _loc3_:String in param2)
         {
            if(_loc4_)
            {
               _loc5_ += ", ";
            }
            if(param1[_loc3_] != null)
            {
               param1[_loc3_] = param2[_loc3_];
            }
            _loc5_ += _loc3_ + " = \'" + param2[_loc3_] + "\'";
            _loc4_ = true;
         }
         _loc5_ += " WHERE id = " + param1.id;
         app.db.query(_loc5_);
      }
      
      public function startUpdate(param1:Function, param2:Object = null, param3:String = null, param4:Boolean = false, param5:Boolean = false) : void
      {
         if(param3 == null)
         {
            return;
         }
         con.sendRequest(param3,param2,param1,param4,param5);
      }
      
      public function get chapters() : Array
      {
         return _chapters;
      }
   }
}

