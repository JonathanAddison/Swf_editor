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
      
      public function init(data:Array) : void
      {
         _chatTypes = data;
         dispatchEventWith("modelWasInitiated");
      }
      
      public function onExecFinish(id:int = 0) : void
      {
         dispatchEventWith("modelWasUpdated");
      }
      
      public function getTypeById(id:int) : Object
      {
         var i:int = 0;
         while(i < _chatTypes.length)
         {
            if(_chatTypes[i].id == id)
            {
               return _chatTypes[i];
            }
            i++;
         }
         return null;
      }
      
      public function getTypeByGalleryGroupId(id:int) : Object
      {
         var i:int = 0;
         while(i < _chatTypes.length)
         {
            if(_chatTypes[i].is_available == 1 && _chatTypes[i].gallery_group_id == id)
            {
               return _chatTypes[i];
            }
            i++;
         }
         return null;
      }
      
      public function getActiveChatType() : Object
      {
         var i:int = 0;
         while(i < _chatTypes.length)
         {
            if(_chatTypes[i].active == 1)
            {
               return _chatTypes[i];
            }
            i++;
         }
         return null;
      }
      
      public function getAvailableChatTypes() : Array
      {
         var chatTypesTmp:Array = [];
         var i:int = 0;
         while(i < _chatTypes.length)
         {
            if(_chatTypes[i].is_available == 1 && _chatTypes[i].chatlist_show == 1)
            {
               chatTypesTmp.push(_chatTypes[i]);
            }
            i++;
         }
         return chatTypesTmp;
      }
      
      public function saveLikeByGalleryGroupId(gallery_group_id:int, likeNum:int, likeBtnAction:String) : void
      {
         var data:Object = null;
         var i:int = 0;
         while(i < _chatTypes.length)
         {
            if(_chatTypes[i].gallery_group_id == gallery_group_id)
            {
               _chatTypes[i]["like_" + likeNum] = likeBtnAction;
               data = {};
               data["like_" + likeNum] = _chatTypes[i]["like_" + likeNum];
               this.saveChatType(_chatTypes[i],data);
            }
            i++;
         }
      }
      
      public function removeAllPastTypes() : void
      {
         var i:int = 0;
         for(i = 0; i < this._chatTypes.length; )
         {
            this._chatTypes[i].is_available = 0;
            i++;
         }
         app.db.query("UPDATE chat_types SET is_available = 0");
         this.dispatchEventWith("chatTypesReset");
      }
      
      public function checkUsernameBlacklist(username:String) : Boolean
      {
         var i:int = 0;
         var typeName:String = null;
         var usernameLower:String = username.toLowerCase().replace(/^\s+|\s+$/g,"");
         var exceptions:Array = ["carsten","daniel","tim"];
         for(i = 0; i < this.chatTypes.length; )
         {
            typeName = app.langModel.getLang(chatTypes[i].name).toLowerCase();
            if(chatTypes[i].name != "%username%")
            {
               if(exceptions.indexOf(usernameLower) == -1 && usernameLower == typeName)
               {
                  return false;
               }
            }
            i++;
         }
         return true;
      }
      
      public function setStarttype(chat_type_id:int) : void
      {
         var i:int = 0;
         app.log("setStarttype chat_type_id " + chat_type_id);
         for(i = 0; i < this.chatTypes.length; )
         {
            if(this.chatTypes[i].id != chat_type_id && (this.chatTypes[i].online_status_list == 1 || this.chatTypes[i].active == 1))
            {
               this.chatTypes[i].online_status_list = 0;
               this.chatTypes[i].active = 0;
               this.chatTypes[i].active_default = 0;
               this.chatTypes[i].is_available = 0;
               this.saveChatType(this.chatTypes[i],{
                  "online_status_list":0,
                  "active":0,
                  "active_default":0,
                  "is_available":0
               });
            }
            else if(this.chatTypes[i].id == chat_type_id)
            {
               this.chatTypes[i].online_status_list = 1;
               this.chatTypes[i].online_status = 1;
               this.chatTypes[i].active = 1;
               this.chatTypes[i].active_default = 1;
               this.chatTypes[i].is_available = 1;
               this.saveChatType(this.chatTypes[i],{
                  "online_status_list":1,
                  "active":1,
                  "active_default":1,
                  "is_available":1
               });
            }
            i++;
         }
      }
      
      public function setTypeAvailable(chatTypeId:Number, groupTypeIdsExclude:Array) : void
      {
         var newChatType:Object = null;
         var isNewType:Boolean = false;
         var i:int = 0;
         while(i < _chatTypes.length)
         {
            if(_chatTypes[i].id == chatTypeId)
            {
               newChatType = _chatTypes[i];
               if(newChatType.is_available == 0)
               {
                  isNewType = true;
               }
               _chatTypes[i].is_available = 1;
               _chatTypes[i].active = 1;
               _chatTypes[i].online_status_list = 1;
               this.saveChatType(_chatTypes[i],{
                  "is_available":1,
                  "active":1,
                  "online_status_list":1
               });
            }
            else if(groupTypeIdsExclude.indexOf(_chatTypes[i].id) == -1 && _chatTypes[i].active == 1)
            {
               _chatTypes[i].active = 0;
               _chatTypes[i].online_status_list = 0;
               this.saveChatType(_chatTypes[i],{
                  "active":0,
                  "online_status_list":0
               });
            }
            i++;
         }
         if(isNewType)
         {
            this.dispatchEventWith("chatTypeNowAvailable",false,newChatType);
         }
         app.log("dispach CHATTYPE_ACTIVE");
         this.dispatchEventWith("chatTypeNowActive",false,newChatType);
      }
      
      public function setTypesUnavailable() : void
      {
         var i:int = 0;
         while(i < _chatTypes.length)
         {
            _chatTypes[i].active = 0;
            _chatTypes[i].online_status_list = 0;
            i++;
         }
         app.db.exec("UPDATE chat_types SET online_status_list = \'0\', active = \'0\'");
      }
      
      public function setTypeUnavailable(chattype_id:Number) : void
      {
         var i:int = 0;
         while(i < _chatTypes.length)
         {
            if(_chatTypes[i].id == chattype_id)
            {
               _chatTypes[i].active = 0;
               _chatTypes[i].online_status_list = 0;
               this.saveChatType(_chatTypes[i],{
                  "active":0,
                  "online_status_list":0
               });
               break;
            }
            i++;
         }
      }
      
      public function setTypeOfflineList(chattype_id:Number) : void
      {
         app.log("setTypeOfflineList " + chattype_id);
         var i:int = 0;
         while(i < _chatTypes.length)
         {
            if(_chatTypes[i].id == chattype_id && _chatTypes[i].online_status_list != 0)
            {
               _chatTypes[i].online_status_list = 0;
               this.saveChatType(_chatTypes[i],{"online_status_list":0});
               break;
            }
            i++;
         }
      }
      
      public function setTypeOnlineList(chattype_id:Number) : void
      {
         var i:int = 0;
         while(i < _chatTypes.length)
         {
            if(_chatTypes[i].id == chattype_id)
            {
               _chatTypes[i].online_status_list = 1;
               this.saveChatType(_chatTypes[i],{"online_status_list":1});
               break;
            }
            i++;
         }
      }
      
      public function saveChatType(chatType:Object, data:Object) : void
      {
         this.dispatchEventWith("chatTypeHasBeenChanged",false,{"chattype_id":chatType.id});
         var stmt:String = "UPDATE chat_types SET ";
         var started:Boolean = false;
         for(var dIndex:String in data)
         {
            if(started)
            {
               stmt += ", ";
            }
            if(chatType[dIndex] != null)
            {
               if(dIndex == "avatar")
               {
                  this.dispatchEventWith("chatTypeAvatarHasBeenChanged",false,{"chattype_id":chatType.id});
               }
               chatType[dIndex] = data[dIndex];
            }
            stmt += dIndex + " = \'" + data[dIndex] + "\'";
            started = true;
         }
         stmt += " WHERE id = " + chatType.id;
         app.db.query(stmt);
      }
      
      public function get chatTypes() : Array
      {
         return _chatTypes;
      }
      
      public function set chatTypes(value:Array) : void
      {
         _chatTypes = value;
      }
   }
}

