package de.sponsorads.thesign.model
{
   public final class ChatKindsModel extends MainModel
   {
      
      public static const UPDATE:String = "modelWasUpdated";
      
      public static const INIT:String = "modelWasInitiated";
      
      private var _chatKinds:Array;
      
      public function ChatKindsModel()
      {
         super();
         app.db.query("SELECT * FROM chat_kinds",init);
      }
      
      public function init(data:Array) : void
      {
         _chatKinds = data;
         dispatchEventWith("modelWasInitiated");
      }
      
      public function onExecFinish(id:int = 0) : void
      {
         dispatchEventWith("modelWasUpdated");
      }
      
      public function getKindById(id:int) : Object
      {
         var i:int = 0;
         while(i < _chatKinds.length)
         {
            if(_chatKinds[i].id == id)
            {
               return _chatKinds[i];
            }
            i++;
         }
         return null;
      }
      
      public function get chatTypes() : Array
      {
         return _chatKinds;
      }
      
      public function set chatTypes(value:Array) : void
      {
         _chatKinds = value;
      }
   }
}

