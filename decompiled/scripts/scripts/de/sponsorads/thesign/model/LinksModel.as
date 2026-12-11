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
      
      public function init(param1:Array) : void
      {
         _links = param1;
         dispatchEventWith("modelWasInitiated");
      }
      
      public function onExecFinish(param1:int = 0) : void
      {
         dispatchEventWith("modelWasUpdated");
      }
      
      public function getLinkByChatTypeId(param1:int) : Array
      {
         var _loc3_:Array = [];
         var _loc2_:int = 0;
         while(_loc2_ < _links.length)
         {
            if(_links[_loc2_].chat_type_id == param1)
            {
               _loc3_.push(_links[_loc2_]);
            }
            _loc2_++;
         }
         return _loc3_;
      }
      
      public function getLinkById(param1:int) : Object
      {
         var _loc2_:int = 0;
         while(_loc2_ < _links.length)
         {
            if(_links[_loc2_].id == param1)
            {
               return _links[_loc2_];
            }
            _loc2_++;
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
         var _loc1_:int = 0;
         var _loc2_:Number = 0;
         _loc1_ = 0;
         while(_loc1_ < this.links.length)
         {
            if(this.links[_loc1_].read == 0)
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
         while(i < this.links.length)
         {
            this.links[i].read = 1;
            i = i + 1;
         }
         app.db.exec("UPDATE links SET read = 1",function(param1:Number):void
         {
            dispatchEventWith("readMedia");
         });
      }
      
      public function getAllLinks() : Array
      {
         return this._links;
      }
      
      public function addLink(param1:Object) : void
      {
         app.db.exec("INSERT INTO links (text_id, chat_type_id, link_url, read, text_smiley, text_smileycount, is_premium) VALUES (\'" + param1["text_id"] + "\', \'" + param1["chat_type_id"] + "\', \'" + param1["link_url"] + "\', 0, \'" + param1["text_smiley"] + "\', \'" + param1["text_smileycount"] + "\', \'" + param1["premium"] + "\')",addLinkFinish);
         var _loc2_:Boolean = app.toast.setLink(param1["chat_type_id"]);
         if(_loc2_)
         {
            app.toast.show();
         }
      }
      
      private function addLinkFinish(param1:Object) : void
      {
         app.db.query("SELECT * FROM links ORDER BY id DESC",reloadFinished);
      }
      
      private function reloadFinished(param1:Array) : void
      {
         _links = param1;
         dispatchEventWith("newMediaAvailable");
      }
      
      public function get links() : Array
      {
         return _links;
      }
      
      public function set links(param1:Array) : void
      {
         _links = param1;
      }
   }
}

