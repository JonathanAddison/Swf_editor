package de.sponsorads.thesign.model
{
   public final class LinksModel extends MainModel
   {
      
      public static const UPDATE:String = "modelWasUpdated";
      
      public static const INIT:String = "modelWasInitiated";
      
      public static const NEW_NOTE:String = "newMediaAvailable";
      
      public static const NOTE_READ:String = "readMedia";
      
      private var _links:Array;
      
      public function LinksModel()
      {
         super();
         app.db.query("SELECT * FROM links ORDER BY id DESC",init);
      }
      
      public function init(data:Array) : void
      {
         _links = data;
         dispatchEventWith("modelWasInitiated");
      }
      
      public function onExecFinish(id:int = 0) : void
      {
         dispatchEventWith("modelWasUpdated");
      }
      
      public function getLinkByChatTypeId(id:int) : Array
      {
         var linksFound:Array = [];
         var i:int = 0;
         while(i < _links.length)
         {
            if(_links[i].chat_type_id == id)
            {
               linksFound.push(_links[i]);
            }
            i++;
         }
         return linksFound;
      }
      
      public function getLinkById(id:int) : Object
      {
         var i:int = 0;
         while(i < _links.length)
         {
            if(_links[i].id == id)
            {
               return _links[i];
            }
            i++;
         }
         return null;
      }
      
      public function getLatestLink() : Object
      {
         if(_links != null && links.length > 0)
         {
            return _links[0];
         }
         return null;
      }
      
      public function countActiveLinks() : Number
      {
         var i:int = 0;
         var counter:Number = 0;
         for(i = 0; i < this.links.length; )
         {
            if(this.links[i].read == 0)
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
         for(i = 0; i < this.links.length; )
         {
            this.links[i].read = 1;
            i = i + 1;
         }
         app.db.exec("UPDATE links SET read = 1",function(data:Number):void
         {
            dispatchEventWith("readMedia");
         });
      }
      
      public function getAllLinks() : Array
      {
         return this._links;
      }
      
      public function addLink(data:Object) : void
      {
         app.db.exec("INSERT INTO links (text_id, chat_type_id, link_url, read, text_smiley, text_smileycount, is_premium) VALUES (\'" + data["text_id"] + "\', \'" + data["chat_type_id"] + "\', \'" + data["link_url"] + "\', 0, \'" + data["text_smiley"] + "\', \'" + data["text_smileycount"] + "\', \'" + data["premium"] + "\')",addLinkFinish);
         var success:Boolean = app.toast.setLink(data["chat_type_id"]);
         if(success)
         {
            app.toast.show();
         }
      }
      
      private function addLinkFinish(data:Object) : void
      {
         app.db.query("SELECT * FROM links ORDER BY id DESC",reloadFinished);
      }
      
      private function reloadFinished(data:Array) : void
      {
         _links = data;
         dispatchEventWith("newMediaAvailable");
      }
      
      public function get links() : Array
      {
         return _links;
      }
      
      public function set links(value:Array) : void
      {
         _links = value;
      }
   }
}

