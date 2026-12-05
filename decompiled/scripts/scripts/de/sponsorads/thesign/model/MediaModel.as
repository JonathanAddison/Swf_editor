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
      
      public function init(data:Array) : void
      {
         _media = data;
         dispatchEventWith("modelWasInitiated");
      }
      
      public function onExecFinish(id:int = 0) : void
      {
         dispatchEventWith("modelWasUpdated");
      }
      
      public function getMediaByChatTypeId(id:int, profileonly:Boolean = false) : Array
      {
         var medias:Array = [];
         var i:int = 0;
         while(i < _media.length)
         {
            if(_media[i].chat_type_id == id && (!profileonly || profileonly && _media[i].showinprofile == 1))
            {
               medias.push(_media[i]);
            }
            i++;
         }
         return medias;
      }
      
      public function getMediaById(id:int) : Object
      {
         var i:int = 0;
         while(i < _media.length)
         {
            if(_media[i].id == id)
            {
               return _media[i];
            }
            i++;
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
         var i:int = 0;
         var counter:Number = 0;
         for(i = 0; i < this.media.length; )
         {
            if(this.media[i].read == 0)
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
         for(i = 0; i < this.media.length; )
         {
            this.media[i].read = 1;
            i = i + 1;
         }
         app.db.exec("UPDATE media SET read = 1",function(data:Number):void
         {
            dispatchEventWith("readMedia");
         });
      }
      
      public function getAllMedia() : Array
      {
         return this._media;
      }
      
      public function addMedia(data:Object) : void
      {
         if(data["showinprofile"] == null)
         {
            data["showinprofile"] = 0;
         }
         if(data["filename_preview"] == null)
         {
            data["filename_preview"] = "";
         }
         if(data["avatar_name"] == null)
         {
            data["avatar_name"] = "";
         }
         if(data["text_identifier"] == null)
         {
            data["text_identifier"] = "";
         }
         if(data["title_identifier"] == null)
         {
            data["title_identifier"] = "";
         }
         if(data["text_id"] == null)
         {
            data["text_id"] = 0;
         }
         if(data["premium"] == null)
         {
            data["premium"] = 0;
         }
         if(data["filename_to_replace"] != null && data["filename_to_replace"] != "")
         {
            app.db.exec("UPDATE media SET filename = \'" + data["filename"] + "\', filename_preview = \'" + data["filename_preview"] + "\', kind = \'" + data["type"] + "\', text_id = \'" + data["text_id"] + "\', name_anruf = \'" + data["name_anruf"] + "\', avatar_anruf = \'" + data["avatar_anruf"] + "\', showinprofile = \'" + data["showinprofile"] + "\', avatar_name = \'" + data["avatar_name"] + "\', text_identifier = \'" + data["text_identifier"] + "\', title_identifier = \'" + data["title_identifier"] + "\' WHERE filename = \'" + data["filename_to_replace"] + "\'",addMediaFinish);
         }
         else
         {
            app.db.exec("INSERT INTO media (kind, text_id, filename, name_anruf, avatar_anruf, chat_type_id, read, filename_preview, showinprofile, avatar_name, text_identifier, title_identifier, is_premium) VALUES (\'" + data["type"] + "\', \'" + data["text_id"] + "\', \'" + data["filename"] + "\', \'" + data["name_anruf"] + "\', \'" + data["avatar_anruf"] + "\', \'" + data["chat_type_id"] + "\', 0, \'" + data["filename_preview"] + "\', \'" + data["showinprofile"] + "\', \'" + data["avatar_name"] + "\', \'" + data["text_identifier"] + "\', \'" + data["title_identifier"] + "\', \'" + data["premium"] + "\')",addMediaFinish);
         }
      }
      
      private function addMediaFinish(data:Object = null) : void
      {
         app.db.query("SELECT * FROM media ORDER BY id DESC",reloadFinished);
      }
      
      private function reloadFinished(data:Array) : void
      {
         _media = data;
         dispatchEventWith("newMediaAvailable");
      }
      
      public function get media() : Array
      {
         return _media;
      }
      
      public function set media(value:Array) : void
      {
         _media = value;
      }
   }
}

