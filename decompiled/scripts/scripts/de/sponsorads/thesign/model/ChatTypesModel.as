package de.sponsorads.thesign.model
{
   public final class ChatTypesModel extends MainModel
   {
      
      public static const UPDATE:String = "modelWasUpdated";
      
      public static const INIT:String = "modelWasInitiated";
      
      public static const CHATTYPE_AVAILABLE:String = "chatTypeNowAvailable";
      
      public static const CHATTYPE_ACTIVE:String = "chatTypeNowActive";
      
      public static const CHATTYPE_CHANGED:String = "chatTypeHasBeenChanged";
      
      public static const CHATTYPE_AVATAR_CHANGED:String = "chatTypeAvatarHasBeenChanged";
      
      public static const CHATTYPE_RESET:String = "chatTypesReset";
      
      private var _chatTypes:Array;
      
      public function ChatTypesModel()
      {
         super();
         app.db.query("SELECT * FROM chat_types ORDER BY sort ASC",init);
      }
      
      public function init(param1:Array) : void
      {
         _chatTypes = param1;
         dispatchEventWith("modelWasInitiated");
      }
      
      public function onExecFinish(param1:int = 0) : void
      {
         dispatchEventWith("modelWasUpdated");
      }
      
      public function getTypeById(param1:int) : Object
      {
         var _loc2_:int = 0;
         while(_loc2_ < _chatTypes.length)
         {
            if(_chatTypes[_loc2_].id == param1)
            {
               return _chatTypes[_loc2_];
            }
            _loc2_++;
         }
         return null;
      }
      
      public function getTypeByGalleryGroupId(param1:int) : Object
      {
         var _loc2_:int = 0;
         while(_loc2_ < _chatTypes.length)
         {
            if(_chatTypes[_loc2_].is_available == 1 && _chatTypes[_loc2_].gallery_group_id == param1)
            {
               return _chatTypes[_loc2_];
            }
            _loc2_++;
         }
         return null;
      }
      
      public function getActiveChatType() : Object
      {
         var _loc1_:int = 0;
         while(_loc1_ < _chatTypes.length)
         {
            if(_chatTypes[_loc1_].active == 1)
            {
               return _chatTypes[_loc1_];
            }
            _loc1_++;
         }
         return null;
      }
      
      public function getAvailableChatTypes() : Array
      {
         var _loc2_:Array = [];
         var _loc1_:int = 0;
         while(_loc1_ < _chatTypes.length)
         {
            if(_chatTypes[_loc1_].is_available == 1 && _chatTypes[_loc1_].chatlist_show == 1)
            {
               _loc2_.push(_chatTypes[_loc1_]);
            }
            _loc1_++;
         }
         return _loc2_;
      }
      
      public function saveLikeByGalleryGroupId(param1:int, param2:int, param3:String) : void
      {
         var _loc4_:Object = null;
         var _loc5_:int = 0;
         while(_loc5_ < _chatTypes.length)
         {
            if(_chatTypes[_loc5_].gallery_group_id == param1)
            {
               _chatTypes[_loc5_]["like_" + param2] = param3;
               _loc4_ = {};
               _loc4_["like_" + param2] = _chatTypes[_loc5_]["like_" + param2];
               this.saveChatType(_chatTypes[_loc5_],_loc4_);
            }
            _loc5_++;
         }
      }
      
      public function removeAllPastTypes() : void
      {
         var _loc1_:int = 0;
         _loc1_ = 0;
         while(_loc1_ < this._chatTypes.length)
         {
            this._chatTypes[_loc1_].is_available = 0;
            _loc1_++;
         }
         app.db.query("UPDATE chat_types SET is_available = 0");
         this.dispatchEventWith("chatTypesReset");
      }
      
      public function checkUsernameBlacklist(param1:String) : Boolean
      {
         var _loc4_:int = 0;
         var _loc3_:String = null;
         var _loc2_:String = param1.toLowerCase().replace(/^\s+|\s+$/g,"");
         var _loc5_:Array = ["carsten","daniel","tim"];
         _loc4_ = 0;
         while(_loc4_ < this.chatTypes.length)
         {
            _loc3_ = app.langModel.getLang(chatTypes[_loc4_].name).toLowerCase();
            if(chatTypes[_loc4_].name != "%username%")
            {
               if(_loc5_.indexOf(_loc2_) == -1 && _loc2_ == _loc3_)
               {
                  return false;
               }
            }
            _loc4_++;
         }
         return true;
      }
      
      public function setStarttype(param1:int) : void
      {
         var _loc2_:int = 0;
         app.log("setStarttype chat_type_id " + param1);
         _loc2_ = 0;
         while(_loc2_ < this.chatTypes.length)
         {
            if(this.chatTypes[_loc2_].id != param1 && (this.chatTypes[_loc2_].online_status_list == 1 || this.chatTypes[_loc2_].active == 1))
            {
               this.chatTypes[_loc2_].online_status_list = 0;
               this.chatTypes[_loc2_].active = 0;
               this.chatTypes[_loc2_].active_default = 0;
               this.chatTypes[_loc2_].is_available = 0;
               this.saveChatType(this.chatTypes[_loc2_],{
                  "online_status_list":0,
                  "active":0,
                  "active_default":0,
                  "is_available":0
               });
            }
            else if(this.chatTypes[_loc2_].id == param1)
            {
               this.chatTypes[_loc2_].online_status_list = 1;
               this.chatTypes[_loc2_].online_status = 1;
               this.chatTypes[_loc2_].active = 1;
               this.chatTypes[_loc2_].active_default = 1;
               this.chatTypes[_loc2_].is_available = 1;
               this.saveChatType(this.chatTypes[_loc2_],{
                  "online_status_list":1,
                  "active":1,
                  "active_default":1,
                  "is_available":1
               });
            }
            _loc2_++;
         }
      }
      
      public function setTypeAvailable(param1:Number, param2:Array) : void
      {
         var _loc3_:Object = null;
         var _loc5_:Boolean = false;
         var _loc4_:int = 0;
         while(_loc4_ < _chatTypes.length)
         {
            if(_chatTypes[_loc4_].id == param1)
            {
               _loc3_ = _chatTypes[_loc4_];
               if(_loc3_.is_available == 0)
               {
                  _loc5_ = true;
               }
               _chatTypes[_loc4_].is_available = 1;
               _chatTypes[_loc4_].active = 1;
               _chatTypes[_loc4_].online_status_list = 1;
               this.saveChatType(_chatTypes[_loc4_],{
                  "is_available":1,
                  "active":1,
                  "online_status_list":1
               });
            }
            else if(param2.indexOf(_chatTypes[_loc4_].id) == -1 && _chatTypes[_loc4_].active == 1)
            {
               _chatTypes[_loc4_].active = 0;
               _chatTypes[_loc4_].online_status_list = 0;
               this.saveChatType(_chatTypes[_loc4_],{
                  "active":0,
                  "online_status_list":0
               });
            }
            _loc4_++;
         }
         if(_loc5_)
         {
            this.dispatchEventWith("chatTypeNowAvailable",false,_loc3_);
         }
         app.log("dispach CHATTYPE_ACTIVE");
         this.dispatchEventWith("chatTypeNowActive",false,_loc3_);
      }
      
      public function setTypesUnavailable() : void
      {
         var _loc1_:int = 0;
         while(_loc1_ < _chatTypes.length)
         {
            _chatTypes[_loc1_].active = 0;
            _chatTypes[_loc1_].online_status_list = 0;
            _loc1_++;
         }
         app.db.exec("UPDATE chat_types SET online_status_list = \'0\', active = \'0\'");
      }
      
      public function setTypeUnavailable(param1:Number) : void
      {
         var _loc2_:int = 0;
         while(_loc2_ < _chatTypes.length)
         {
            if(_chatTypes[_loc2_].id == param1)
            {
               _chatTypes[_loc2_].active = 0;
               _chatTypes[_loc2_].online_status_list = 0;
               this.saveChatType(_chatTypes[_loc2_],{
                  "active":0,
                  "online_status_list":0
               });
               break;
            }
            _loc2_++;
         }
      }
      
      public function setTypeOfflineList(param1:Number) : void
      {
         app.log("setTypeOfflineList " + param1);
         var _loc2_:int = 0;
         while(_loc2_ < _chatTypes.length)
         {
            if(_chatTypes[_loc2_].id == param1 && _chatTypes[_loc2_].online_status_list != 0)
            {
               _chatTypes[_loc2_].online_status_list = 0;
               this.saveChatType(_chatTypes[_loc2_],{"online_status_list":0});
               break;
            }
            _loc2_++;
         }
      }
      
      public function setTypeOnlineList(param1:Number) : void
      {
         var _loc2_:int = 0;
         while(_loc2_ < _chatTypes.length)
         {
            if(_chatTypes[_loc2_].id == param1)
            {
               _chatTypes[_loc2_].online_status_list = 1;
               this.saveChatType(_chatTypes[_loc2_],{"online_status_list":1});
               break;
            }
            _loc2_++;
         }
      }
      
      public function saveChatType(param1:Object, param2:Object) : void
      {
         this.dispatchEventWith("chatTypeHasBeenChanged",false,{"chattype_id":param1.id});
         var _loc5_:String = "UPDATE chat_types SET ";
         var _loc4_:Boolean = false;
         for(var _loc3_:String in param2)
         {
            if(_loc4_)
            {
               _loc5_ += ", ";
            }
            if(param1[_loc3_] != null)
            {
               if(_loc3_ == "avatar")
               {
                  this.dispatchEventWith("chatTypeAvatarHasBeenChanged",false,{"chattype_id":param1.id});
               }
               param1[_loc3_] = param2[_loc3_];
            }
            _loc5_ += _loc3_ + " = \'" + param2[_loc3_] + "\'";
            _loc4_ = true;
         }
         _loc5_ += " WHERE id = " + param1.id;
         app.db.query(_loc5_);
      }
      
      public function get chatTypes() : Array
      {
         return _chatTypes;
      }
      
      public function set chatTypes(param1:Array) : void
      {
         _chatTypes = param1;
      }
   }
}

