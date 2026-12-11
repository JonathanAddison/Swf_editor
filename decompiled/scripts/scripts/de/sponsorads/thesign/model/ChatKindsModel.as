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
      
      public function init(param1:Array) : void
      {
         _chatKinds = param1;
         dispatchEventWith("modelWasInitiated");
      }
      
      public function onExecFinish(param1:int = 0) : void
      {
         dispatchEventWith("modelWasUpdated");
      }
      
      public function getKindById(param1:int) : Object
      {
         var _loc2_:int = 0;
         while(_loc2_ < _chatKinds.length)
         {
            if(_chatKinds[_loc2_].id == param1)
            {
               return _chatKinds[_loc2_];
            }
            _loc2_++;
         }
         return null;
      }
      
      public function get chatTypes() : Array
      {
         return _chatKinds;
      }
      
      public function set chatTypes(param1:Array) : void
      {
         _chatKinds = param1;
      }
   }
}

