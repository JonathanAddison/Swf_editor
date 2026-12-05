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
      
      public function init(data:Array) : void
      {
         _chapters = data;
         dispatchEventWith("modelWasInitiated");
      }
      
      public function onExecFinish(id:int = 0) : void
      {
         dispatchEventWith("modelWasUpdated");
      }
      
      public function getStartingChapter() : Object
      {
         var i:int = 0;
         for(i = 0; i < this._chapters.length; )
         {
            if(this._chapters[i].start == "true")
            {
               return this._chapters[i];
            }
            i++;
         }
         return null;
      }
      
      public function setStartchapter(chapter_id:int) : void
      {
         var i:int = 0;
         app.log("setStartchapter chapter_id " + chapter_id);
         var chat_type_id:int = -1;
         for(i = 0; i < this._chapters.length; )
         {
            if(this._chapters[i].sort != chapter_id && this._chapters[i].start == "true")
            {
               app.log("setStartchapter close " + this._chapters[i].sort);
               this._chapters[i].start = "false";
               this.saveChapter(this._chapters[i],{"start":"false"});
            }
            else if(this._chapters[i].sort == chapter_id)
            {
               app.log("setStartchapter open " + this._chapters[i].sort);
               chat_type_id = int(this._chapters[i].chat_type_id);
               this._chapters[i].start = "true";
               this.saveChapter(this._chapters[i],{"start":"true"});
            }
            i++;
         }
         if(chat_type_id > 0)
         {
            app.chatTypesModel.setStarttype(chat_type_id);
         }
      }
      
      public function checkSkipcode(code:String, cb:Function) : void
      {
         this._cb_checkskipcode = cb;
         startUpdate(checkSkipcodeFinish,{"code":code},"chapters/checkSkipcode",false,false);
      }
      
      private function checkSkipcodeFinish(data:Object) : void
      {
         if(data == null || data["success"] == false || data["chapter_id"] == null)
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
            _cb_checkskipcode(data["chapter_id"]);
            _cb_checkskipcode = null;
         }
      }
      
      public function getActiveActivationcode() : Object
      {
         var i:int = 0;
         while(i < _chapters.length)
         {
            if(_chapters[i].activationcode_active == 1 && _chapters[i].is_active == 0)
            {
               return _chapters[i];
            }
            i++;
         }
         return null;
      }
      
      public function getChapterSortsByGroupId(chapter_group_id:Number) : Array
      {
         var i:Number = NaN;
         var chapterSorts:Array = [];
         for(i = 0; i < this._chapters.length; )
         {
            if(this._chapters[i].chapter_group_id == chapter_group_id)
            {
               chapterSorts.push(this._chapters[i].sort);
            }
            i++;
         }
         return chapterSorts;
      }
      
      public function getAllChatTypesToChapterGroup(chapter_group_id:Number) : Array
      {
         var i:Number = NaN;
         var chatTypeIds:Array = [];
         for(i = 0; i < _chapters.length; )
         {
            if(_chapters[i].chapter_group_id == chapter_group_id)
            {
               chatTypeIds.push(_chapters[i].chat_type_id);
            }
            i++;
         }
         return chatTypeIds;
      }
      
      public function skipToChapter(chapter_id:Number) : void
      {
         var chapter:Object;
         var i:int;
         var nodeStart:Object;
         var stmts:Array;
         var chaptersToClose:Array;
         var chaptersToFinish:Array;
         var next_sort:Number;
         var currentTime:String;
         app.log("skipToChapter " + chapter_id);
         app.backgroundLoader.stopLoading();
         app.startLoading();
         chapter = null;
         for(i = 0; i < this._chapters.length; )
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
         for(i = 0; i < this._chapters.length; )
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
         app.db.transaction(stmts,function(success:Boolean = true):void
         {
            app.reload();
         },true,15);
      }
      
      public function getChapterByChapterId(var_id:Number) : Object
      {
         var i:int = 0;
         while(i < _chapters.length)
         {
            if(_chapters[i].chapter_id == var_id)
            {
               app.log("getChapterByChapterId " + _chapters[i].chapter_id + " == " + var_id);
               return _chapters[i];
            }
            i++;
         }
         return null;
      }
      
      public function getChapterBySort(sort:Number) : Object
      {
         var i:int = 0;
         while(i < _chapters.length)
         {
            if(_chapters[i].sort == sort)
            {
               return _chapters[i];
            }
            i++;
         }
         return null;
      }
      
      public function getChapterByActivationcode(code:String) : Object
      {
         var i:int = 0;
         while(i < _chapters.length)
         {
            if(_chapters[i].activationcode == code)
            {
               return _chapters[i];
            }
            i++;
         }
         return null;
      }
      
      public function getNextChapterSort(sort:Number) : Number
      {
         var i:int = 0;
         while(i < _chapters.length)
         {
            if(_chapters[i].individuelles_angebot == 0 && _chapters[i].sort > sort)
            {
               return _chapters[i].sort;
            }
            i++;
         }
         return -1;
      }
      
      public function saveChapter(chapter:Object, data:Object) : void
      {
         var stmt:String = "UPDATE chapters SET ";
         var started:Boolean = false;
         for(var dIndex:String in data)
         {
            if(started)
            {
               stmt += ", ";
            }
            if(chapter[dIndex] != null)
            {
               chapter[dIndex] = data[dIndex];
            }
            stmt += dIndex + " = \'" + data[dIndex] + "\'";
            started = true;
         }
         stmt += " WHERE id = " + chapter.id;
         app.db.query(stmt);
      }
      
      public function startUpdate(callback:Function, data:Object = null, url:String = null, showLoader:Boolean = false, showError:Boolean = false) : void
      {
         if(url == null)
         {
            return;
         }
         con.sendRequest(url,data,callback,showLoader,showError);
      }
      
      public function get chapters() : Array
      {
         return _chapters;
      }
   }
}

