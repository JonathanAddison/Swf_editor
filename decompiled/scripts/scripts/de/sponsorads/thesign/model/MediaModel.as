package de.sponsorads.thesign.model
{
   public final class MediaModel extends MainModel
   {
      
      public static const UPDATE:String = "modelWasUpdated";
      
      public static const INIT:String = "modelWasInitiated";
      
      public static const NEW_MEDIA:String = "newMediaAvailable";
      
      public static const MEDIA_READ:String = "readMedia";
      
      private var _media:Array;
      
      public function MediaModel()
      {
         super();
         app.db.query("SELECT * FROM media ORDER BY id DESC",init);
      }
      
      public function init(param1:Array) : void
      {
         _media = param1;
         dispatchEventWith("modelWasInitiated");
      }
      
      public function onExecFinish(param1:int = 0) : void
      {
         dispatchEventWith("modelWasUpdated");
      }
      
      public function getMediaByChatTypeId(param1:int, param2:Boolean = false) : Array
      {
         var _loc3_:Array = [];
         var _loc4_:int = 0;
         while(_loc4_ < _media.length)
         {
            if(_media[_loc4_].chat_type_id == param1 && (!param2 || param2 && _media[_loc4_].showinprofile == 1))
            {
               _loc3_.push(_media[_loc4_]);
            }
            _loc4_++;
         }
         return _loc3_;
      }
      
      public function getMediaById(param1:int) : Object
      {
         var _loc2_:int = 0;
         while(_loc2_ < _media.length)
         {
            if(_media[_loc2_].id == param1)
            {
               return _media[_loc2_];
            }
            _loc2_++;
         }
         return null;
      }
      
      public function getLatestMedia() : Object
      {
         if(_media != null && media.length > 0)
         {
            return _media[0];
         }
         return null;
      }
      
      public function countActiveMedia() : Number
      {
         var _loc1_:int = 0;
         var _loc2_:Number = 0;
         _loc1_ = 0;
         while(_loc1_ < this.media.length)
         {
            if(this.media[_loc1_].read == 0)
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
         while(i < this.media.length)
         {
            this.media[i].read = 1;
            i = i + 1;
         }
         app.db.exec("UPDATE media SET read = 1",function(param1:Number):void
         {
            dispatchEventWith("readMedia");
         });
      }
      
      public function getAllMedia() : Array
      {
         return this._media;
      }
      
      public function addMedia(param1:Object) : void
      {
         if(param1["showinprofile"] == null)
         {
            param1["showinprofile"] = 0;
         }
         if(param1["filename_preview"] == null)
         {
            param1["filename_preview"] = "";
         }
         if(param1["avatar_name"] == null)
         {
            param1["avatar_name"] = "";
         }
         if(param1["text_identifier"] == null)
         {
            param1["text_identifier"] = "";
         }
         if(param1["title_identifier"] == null)
         {
            param1["title_identifier"] = "";
         }
         if(param1["text_id"] == null)
         {
            param1["text_id"] = 0;
         }
         if(param1["premium"] == null)
         {
            param1["premium"] = 0;
         }
         if(param1["filename_to_replace"] != null && param1["filename_to_replace"] != "")
         {
            app.db.exec("UPDATE media SET filename = \'" + param1["filename"] + "\', filename_preview = \'" + param1["filename_preview"] + "\', kind = \'" + param1["type"] + "\', text_id = \'" + param1["text_id"] + "\', name_anruf = \'" + param1["name_anruf"] + "\', avatar_anruf = \'" + param1["avatar_anruf"] + "\', showinprofile = \'" + param1["showinprofile"] + "\', avatar_name = \'" + param1["avatar_name"] + "\', text_identifier = \'" + param1["text_identifier"] + "\', title_identifier = \'" + param1["title_identifier"] + "\' WHERE filename = \'" + param1["filename_to_replace"] + "\'",addMediaFinish);
         }
         else
         {
            app.db.exec("INSERT INTO media (kind, text_id, filename, name_anruf, avatar_anruf, chat_type_id, read, filename_preview, showinprofile, avatar_name, text_identifier, title_identifier, is_premium) VALUES (\'" + param1["type"] + "\', \'" + param1["text_id"] + "\', \'" + param1["filename"] + "\', \'" + param1["name_anruf"] + "\', \'" + param1["avatar_anruf"] + "\', \'" + param1["chat_type_id"] + "\', 0, \'" + param1["filename_preview"] + "\', \'" + param1["showinprofile"] + "\', \'" + param1["avatar_name"] + "\', \'" + param1["text_identifier"] + "\', \'" + param1["title_identifier"] + "\', \'" + param1["premium"] + "\')",addMediaFinish);
         }
      }
      
      private function addMediaFinish(param1:Object = null) : void
      {
         app.db.query("SELECT * FROM media ORDER BY id DESC",reloadFinished);
      }
      
      private function reloadFinished(param1:Array) : void
      {
         _media = param1;
         dispatchEventWith("newMediaAvailable");
      }
      
      public function get media() : Array
      {
         return _media;
      }
      
      public function set media(param1:Array) : void
      {
         _media = param1;
      }
   }
}

