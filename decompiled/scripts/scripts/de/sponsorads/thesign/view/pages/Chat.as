package de.sponsorads.thesign.view.pages
{
   import com.greensock.TweenLite;
   import de.sponsorads.thesign.view.components.CodeInput;
   import de.sponsorads.thesign.view.components.FadeText;
   import de.sponsorads.thesign.view.components.NotificationBgload;
   import de.sponsorads.thesign.view.components.NotificationWait;
   import de.sponsorads.thesign.view.components.PageContent;
   import de.sponsorads.thesign.view.components.chat.ButtonTop;
   import de.sponsorads.thesign.view.components.chat.ChatScrollContainer;
   import de.sponsorads.thesign.view.components.chat.DecisionContainer;
   import de.sponsorads.thesign.view.components.chat.entries.ChatAudioplayer;
   import de.sponsorads.thesign.view.components.chat.entries.ChatDisplaytext;
   import de.sponsorads.thesign.view.components.chat.entries.ChatEntry;
   import de.sponsorads.thesign.view.components.chat.entries.ChatMessageLeft;
   import de.sponsorads.thesign.view.components.chat.entries.ChatMessageRemoved;
   import de.sponsorads.thesign.view.components.chat.entries.ChatMessageRight;
   import de.sponsorads.thesign.view.components.chat.entries.ChatMessageStatus;
   import de.sponsorads.thesign.view.components.chat.entries.IChatEntry;
   import de.sponsorads.thesign.view.components.chat.entries.NewMessage;
   import de.sponsorads.thesign.view.components.chat.entries.Picture;
   import de.sponsorads.thesign.view.components.chat.entries.Sticker;
   import de.sponsorads.thesign.view.components.header.BackButton;
   import de.sponsorads.thesign.view.components.header.ContactDetailsButton;
   import de.sponsorads.thesign.view.components.header.Header;
   import de.sponsorads.thesign.view.components.header.HeaderAvatar;
   import de.sponsorads.thesign.view.components.header.HeaderGroupchat;
   import flash.desktop.NativeApplication;
   import flash.events.Event;
   import flash.events.TimerEvent;
   import flash.filesystem.File;
   import flash.utils.Timer;
   import flash.utils.setTimeout;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   
   public class Chat extends Page implements IPage
   {
      
      public static const MAX_ENTRIES:Number = 16;
      
      public static const GAP_SAMETYPE:Number = 8;
      
      public static const GAP_NEWTYPE:Number = 23;
      
      private var header:Header;
      
      private var content:PageContent;
      
      public var chatContainer:ChatScrollContainer;
      
      private var decisionContainer:DecisionContainer;
      
      private var notificationwait:NotificationWait;
      
      private var notificationBgload:NotificationBgload;
      
      private var backBtn:BackButton;
      
      private var headerAvatar:HeaderAvatar;
      
      private var headerGroupchat:HeaderGroupchat;
      
      private var detailsBtn:ContactDetailsButton;
      
      private var contactDetailsButton:ContactDetailsButton;
      
      private var btn_top:ButtonTop;
      
      public var chatKind:Object;
      
      public var chatType:Object;
      
      private var currentNodes:Array = null;
      
      public var latestMeessageType:String = "";
      
      public var latestMeessageNode:Object = null;
      
      private var latestChapterId:Number = 0;
      
      private var currentOnlineStatus:Number = -1;
      
      private var codeInput:CodeInput;
      
      private var firstShow:Boolean = true;
      
      private var busyTimer:Timer;
      
      public function Chat(param1:*)
      {
         super();
         this.chatType = param1;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:starling.events.Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         content = new PageContent();
         content.x = 0;
         content.y = 0;
         addChild(content);
         content.setBg("bg_chat",false,true);
         header = new Header();
         header.x = 0;
         header.y = 0;
         addChild(header);
         backBtn = new BackButton();
         backBtn.x = 20;
         backBtn.y = header.safeSpace;
         header.addChild(backBtn);
         if(this.chatType.is_groupchat == 1)
         {
            headerGroupchat = new HeaderGroupchat(this.chatType);
            header.addChild(headerGroupchat);
            headerGroupchat.alignPivot("center","top");
            headerGroupchat.x = app.config.stageWidth * 0.5;
            headerGroupchat.y = 5 * app.config.stageScaleY + header.safeSpace;
         }
         else
         {
            headerAvatar = new HeaderAvatar(this.chatType);
            header.addChild(headerAvatar);
            headerAvatar.alignPivot("center","top");
            headerAvatar.x = app.config.stageWidth * 0.45;
            headerAvatar.y = 5 * app.config.stageScaleY + header.safeSpace;
         }
         contactDetailsButton = new ContactDetailsButton();
         header.addChild(contactDetailsButton);
         contactDetailsButton.alignPivot("right","top");
         contactDetailsButton.x = app.config.stageWidth - 15 * app.config.stageScaleY;
         contactDetailsButton.y = header.safeSpace;
         contactDetailsButton.addEventListener("contactDetailsClicked",onGoToDetails);
         content.y = header.y + header.height - 18 * app.config.stageScaleY;
         chatContainer = new ChatScrollContainer(this.chatType);
         chatContainer.x = 0;
         chatContainer.addEventListener("showTopButton",onShowTopButton);
         chatContainer.addEventListener("hideTopButton",onHideTopButton);
         content.addChild(chatContainer);
         chatContainer.y = chatContainer.chatDesc.y + chatContainer.chatDesc.height * -1;
         decisionContainer = new DecisionContainer();
         addChild(decisionContainer);
         decisionContainer.x = 0;
         decisionContainer.y = app.config.stageHeight - decisionContainer.getRealHeight();
         btn_top = new ButtonTop();
         btn_top.y = 800 * app.config.stageScaleY;
         btn_top.x = app.config.stageWidth - btn_top.width;
         btn_top.addEventListener("scrollToBottom",onScrollBottom);
         btn_top.show(false);
         this.visible = false;
         app.chatTypesModel.addEventListener("chatTypeNowActive",onChatTypeActivate);
         app.chatTypesModel.addEventListener("chatTypeHasBeenChanged",onChatTypeChanged);
         app.chatTypesModel.addEventListener("chatTypesReset",onChatTypesReset);
         app.addEventListener("bgloadIsNeeded",onBgloadNeeded);
         app.addEventListener("avatarClicked",onAvatarClicked);
         app.gamecategoriesModel.addEventListener("categoryActivated",onCategoryActivated);
         app.gamecategoriesModel.addEventListener("categoryFinished",onCategoryFinished);
         app.addEventListener("writingIsFinished",onWritingFinished);
         app.addEventListener(" fixChatPosition",onFixChatPositon);
         initChat();
         this.onBgloadNeeded();
      }
      
      private function onAvatarClicked(param1:starling.events.Event) : void
      {
         if(chatContainer.scrollContent.isScrolling)
         {
            return;
         }
         if(param1.data && param1.data.chatTypeChapter)
         {
            if(param1.data.chatTypeChapter.id == chatType.id)
            {
               app.pushContactDetails(param1.data.chatType);
            }
         }
      }
      
      private function onFixChatPositon(param1:starling.events.Event) : void
      {
         if(param1.data.chat_type_id != this.chatType.id)
         {
            return;
         }
         this.chatContainer.fixPositions();
      }
      
      private function onBgloadNeeded(param1:starling.events.Event = null) : void
      {
         var _loc3_:int = 0;
         var _loc2_:Array = null;
         if(notificationBgload != null && contains(notificationBgload))
         {
            removeChild(notificationBgload);
            notificationBgload.removeEventListener("notificationBgloadClicked",onBgloadNotificationClicked);
            notificationBgload = null;
         }
         if(param1 != null && param1.data != null && param1.data.day != null)
         {
            _loc3_ = int(param1.data.day);
         }
         else
         {
            _loc3_ = int(app.settingsModel.getSetting("current_day"));
         }
         _loc2_ = app.backgroundloadsModel.getUnfinishedFilesUntilDay(_loc3_);
         if(_loc2_.length > 0)
         {
            notificationBgload = new NotificationBgload(_loc3_);
            notificationBgload.x = 0;
            addChild(notificationBgload);
            notificationBgload.addEventListener("notificationBgloadClicked",onBgloadNotificationClicked);
            notificationBgload.y = app.config.stageHeight - notificationBgload.height;
         }
         chatContainer.refreshList();
         updateContentHeight();
      }
      
      private function onBgloadNotificationClicked(param1:starling.events.Event) : void
      {
         app.restartBgload(param1.data.day);
      }
      
      private function onHeaderAvatarClicked(param1:TouchEvent) : void
      {
         var _loc2_:Touch = param1.getTouch(this);
         if(_loc2_ != null && _loc2_.phase == "ended")
         {
            onGoToDetails();
         }
      }
      
      private function onChatTypesReset(param1:starling.events.Event) : void
      {
         if(chatContainer != null)
         {
            chatContainer.popAllItems();
         }
      }
      
      private function onCategoryActivated(param1:starling.events.Event) : void
      {
         updateNotificationwait();
      }
      
      private function onCategoryFinished(param1:starling.events.Event) : void
      {
         updateNotificationwait();
      }
      
      public function updateNotificationwait() : void
      {
         var _loc1_:Object = null;
         var _loc2_:Boolean = false;
         if(currentNodes != null && currentNodes.length > 0)
         {
            _loc1_ = app.chaptersModel.getChapterBySort(currentNodes[0].chapter_id);
            if(_loc1_ != null && _loc1_.individuelles_angebot == 1)
            {
               _loc2_ = true;
            }
         }
         if(!_loc2_ && app.gamecategoriesModel.getActiveCategory() != null && notificationwait == null)
         {
            notificationwait = new NotificationWait();
            notificationwait.x = 0;
            addChild(notificationwait);
            notificationwait.addEventListener("hackClicked",onWaitSkipClicked);
            notificationwait.y = app.config.stageHeight - notificationwait.height;
         }
         else if((_loc2_ || app.gamecategoriesModel.getActiveCategory() == null) && notificationwait != null && contains(notificationwait))
         {
            removeChild(notificationwait);
            notificationwait.removeEventListener("hackClicked",onWaitSkipClicked);
            notificationwait = null;
         }
         chatContainer.refreshList();
         updateContentHeight();
      }
      
      private function onWaitSkipClicked() : void
      {
         this.hide();
      }
      
      private function onAppActivate(param1:flash.events.Event) : void
      {
         updateContentHeight();
         chatContainer.scrollToEnd(true,0);
      }
      
      override public function show(param1:String = "none") : void
      {
         app.log("show Chat [" + this.chatType.id + "]");
         NativeApplication.nativeApplication.addEventListener("activate",onAppActivate);
         this.removeEventListener("hideIsFinished",hideFinished);
         this.setOnlineStatus();
         this.chatKind = app.chatKindsModel.getKindById(Number(app.settingsModel.getSetting("current_chatkind")));
         if(this.chatKind != null)
         {
            app.log("chatKind " + this.chatKind.id);
         }
         chatContainer.refreshList();
         if(headerAvatar != null)
         {
            headerAvatar.addEventListener("touch",onHeaderAvatarClicked);
         }
         if(headerGroupchat != null)
         {
            headerGroupchat.addEventListener("touch",onHeaderAvatarClicked);
         }
         if(this.chatKind == null)
         {
            app.log("backBtn.addEventListener");
            backBtn.addEventListener("backClicked",onGoBack);
         }
         else
         {
            backBtn.visible = false;
            if(headerAvatar != null)
            {
               headerAvatar.alignPivot("left","top");
               this.headerAvatar.x = 50 * app.config.stageScaleY;
               this.headerAvatar.setMaxWidth(app.config.stageWidth * 0.4);
            }
            if(headerGroupchat != null)
            {
               headerGroupchat.alignPivot("left","top");
               this.headerGroupchat.x = 50 * app.config.stageScaleY;
               this.headerGroupchat.setMaxWidth(app.config.stageWidth * 0.4);
            }
         }
         this.chatContainer.scrollToEnd(true,0);
         if(this.firstShow == true)
         {
            this.firstShow = false;
            this.triggerNextMessage();
         }
         updateNotificationwait();
         updateContentHeight();
         chatContainer.scrollToEnd(true,0);
         super.show(param1);
      }
      
      public function triggerNextMessage(param1:Boolean = false) : Boolean
      {
         var _loc3_:Object = null;
         var _loc4_:Array = null;
         var _loc2_:Array = app.nodesModel.getCurrentNodes(chatType);
         if(_loc2_ != null && _loc2_.length > 0)
         {
            this.loadCurrentMessages(_loc2_,false);
            return true;
         }
         if(this.chatType.active == 1)
         {
            _loc3_ = app.nodesModel.getLatestNode(this.chatType);
            if(_loc3_ != null)
            {
               _loc4_ = app.nodesModel.getNextNodes(_loc3_,_loc2_,false);
               if(_loc4_ != null && _loc4_.length > 0 && _loc4_[0].chat_type_id == chatType.id && !isInContent(_loc4_[0]))
               {
                  this.loadCurrentMessages(_loc4_);
                  return true;
               }
            }
            return false;
         }
         return false;
      }
      
      private function isInContent(param1:Object) : Boolean
      {
         var _loc2_:ChatEntry = null;
         var _loc3_:Number = NaN;
         if(chatContainer == null || chatContainer.scrollContent == null)
         {
            return false;
         }
         _loc3_ = 0;
         while(chatContainer.scrollContent.numChildren)
         {
            try
            {
               _loc2_ = ChatEntry(chatContainer.scrollContent.getChildAt(_loc3_));
               if(_loc2_.node && _loc2_.node.id == param1.id)
               {
                  return true;
               }
            }
            catch(e:Error)
            {
               break;
            }
            _loc3_++;
         }
         return false;
      }
      
      public function getNextNode(param1:Object) : void
      {
         app.log("getNextNode CHAT " + param1.id + " ; " + param1.type + " ; " + app.gameStopped);
         if(app.gameStopped || param1 == null)
         {
            return;
         }
         app.nodesModel.dispatchChatChange(this.chatType.id);
         var _loc2_:Array = app.nodesModel.getNextNodes(param1,this.currentNodes,true);
         if(_loc2_ != null && _loc2_.length > 0 && this.currentNodes != null && this.currentNodes.length > 0 && this.currentNodes[0].id == _loc2_[0].id)
         {
            app.log("getNextNode CHAT RETURN");
            return;
         }
         loadCurrentMessages(app.nodesModel.getNextNodes(param1,this.currentNodes));
      }
      
      override public function hide(param1:String = "none") : void
      {
         app.log("hide Chat " + chatType.name);
         NativeApplication.nativeApplication.removeEventListener("activate",onAppActivate);
         this.addEventListener("hideIsFinished",hideFinished);
         app.log("backBtn.removeEventListe #1");
         backBtn.removeEventListener("backClicked",onGoBack);
         super.hide(param1);
      }
      
      private function hideFinished(param1:starling.events.Event) : void
      {
         this.removeEventListener("hideIsFinished",hideFinished);
         this.visible = false;
         if(chatType.securechat == 1)
         {
            if(chatContainer != null)
            {
               chatContainer.popAllFinishedItems();
            }
         }
         else
         {
            checkMaxEntries();
         }
      }
      
      private function checkMaxEntries() : void
      {
         var _loc4_:Number = NaN;
         var _loc1_:Number = NaN;
         var _loc3_:Number = NaN;
         var _loc2_:int = 0;
         var _loc5_:ChatEntry = null;
         if(chatContainer == null || chatContainer.scrollContent == null)
         {
            return;
         }
         if(chatContainer.scrollContent.numChildren > 16)
         {
            _loc4_ = chatContainer.scrollContent.numChildren - 16;
            _loc1_ = 0;
            _loc3_ = 0;
            _loc2_ = 0;
            while(_loc3_ < _loc4_)
            {
               _loc1_ = _loc3_;
               _loc2_ = 0;
               while(_loc2_ < chatContainer.scrollContent.numChildren)
               {
                  _loc5_ = ChatEntry(chatContainer.scrollContent.getChildAt(_loc2_));
                  if(!(_loc5_ == null || _loc5_.type == "description" || _loc5_.type == "emptyspace"))
                  {
                     chatContainer.scrollContent.removeChildAt(_loc2_);
                     _loc3_++;
                     break;
                  }
                  _loc2_++;
               }
               if(_loc1_ == _loc3_)
               {
                  break;
               }
            }
            chatContainer.repositionItems();
         }
      }
      
      public function initChat() : void
      {
         var _loc1_:Array = null;
         chatContainer.alpha = 0;
         decisionContainer.alpha = 0;
         decisionContainer.cleanupDecisionList();
         if(headerAvatar != null)
         {
            headerAvatar.setName(chatType.name);
         }
         if(headerGroupchat != null)
         {
            headerGroupchat.setName(chatType.name);
         }
         updateChatState();
         if(chatType.securechat != 1)
         {
            _loc1_ = app.nodesModel.getFinishedNodes(this.chatType,16);
            loadChatEntries(_loc1_);
         }
         else
         {
            chatContainer.showSecureDesc();
            chatIsReady();
         }
      }
      
      public function updateChatState() : void
      {
         var _loc1_:Array = null;
         if(headerAvatar != null)
         {
            this.headerAvatar.setName(chatType.name);
         }
         if(headerGroupchat != null)
         {
            headerGroupchat.setName(chatType.name);
         }
         if(this.chatType.active == 1)
         {
            this.backBtn.setLabel(app.langModel.getLang(""),16777215);
            if(this.chatContainer.isReady && visible == true)
            {
               _loc1_ = app.nodesModel.getCurrentNodes(this.chatType);
               if(_loc1_ != null && _loc1_.length > 0 && !isInContent(_loc1_[0]))
               {
                  this.loadCurrentMessages(_loc1_,false);
               }
            }
            else
            {
               this.firstShow = true;
            }
         }
      }
      
      private function onChatTypeChanged(param1:starling.events.Event) : void
      {
         var _loc2_:Object = param1.data;
         if(_loc2_ != null)
         {
            if(_loc2_.id == this.chatType.id)
            {
               this.chatType = _loc2_;
               updateChatState();
            }
         }
      }
      
      private function onChatTypeActivate(param1:starling.events.Event) : void
      {
         var _loc2_:Object = param1.data;
         if(_loc2_ != null)
         {
            if(_loc2_.id == this.chatType.id)
            {
               this.chatType = _loc2_;
            }
            else if(_loc2_.active = 1)
            {
               this.backBtn.setLabel(app.langModel.getLang("1 neu"),16772753,true);
            }
         }
         updateChatState();
      }
      
      private function loadChatEntries(param1:Array) : void
      {
         var i:int;
         var hasPictures:Boolean;
         var filenameOrig:String;
         var filename:String;
         var filePngLocal:File;
         var fileJpgLocal:File;
         var filePng:File;
         var fileJpg:File;
         var language:String;
         var finishedNodes:Array = param1;
         if(app.gameStopped)
         {
            return;
         }
         hasPictures = false;
         filePngLocal = null;
         fileJpgLocal = null;
         filePng = null;
         fileJpg = null;
         i = 0;
         while(i < finishedNodes.length)
         {
            if(finishedNodes[i].type == "image")
            {
               hasPictures = true;
               filename = finishedNodes[i].nodePayload.filename;
               if(finishedNodes[i].nodePayload.filename_preview != null && finishedNodes[i].nodePayload.filename_preview != "")
               {
                  filename = finishedNodes[i].nodePayload.filename_preview;
               }
               if(filename != "" && filename != null)
               {
                  language = app.settingsModel.getLangugeString();
                  if(language != "de")
                  {
                     filenameOrig = filename;
                     filename = filename + "_" + language;
                     filePng = File.applicationStorageDirectory.resolvePath("assets/picture/" + language + "/" + filename + ".png");
                     fileJpg = File.applicationStorageDirectory.resolvePath("assets/picture/" + language + "/" + filename + ".jpg");
                     filePngLocal = File.applicationDirectory.resolvePath("assets/picture/" + language + "/" + filename + ".png");
                     fileJpgLocal = File.applicationDirectory.resolvePath("assets/picture/" + language + "/" + filename + ".jpg");
                  }
                  if(language == "de" || (filePng == null || !filePng.exists) && (fileJpg == null || !fileJpg.exists) && (filePngLocal == null || !filePngLocal.exists) && (fileJpgLocal == null || !fileJpgLocal.exists))
                  {
                     filename = filenameOrig;
                     filePng = File.applicationStorageDirectory.resolvePath("assets/picture/" + filename + ".png");
                     fileJpg = File.applicationStorageDirectory.resolvePath("assets/picture/" + filename + ".jpg");
                     filePngLocal = File.applicationDirectory.resolvePath("assets/picture/" + filename + ".png");
                     fileJpgLocal = File.applicationDirectory.resolvePath("assets/picture/" + filename + ".jpg");
                  }
               }
               if(!(filename == "" || filename == null || app.assets.checkStandaloneTextureName(filename) === true))
               {
                  if(filePng != null && Boolean(filePng.exists))
                  {
                     app.assets.enqueue(filePng);
                  }
                  if(fileJpg != null && Boolean(fileJpg.exists))
                  {
                     app.assets.enqueue(fileJpg);
                  }
                  if(filePngLocal != null && Boolean(filePngLocal.exists))
                  {
                     app.assets.enqueue(filePngLocal);
                  }
                  if(fileJpgLocal != null && Boolean(fileJpgLocal.exists))
                  {
                     app.assets.enqueue(fileJpgLocal);
                  }
               }
            }
            i = i + 1;
         }
         if(hasPictures)
         {
            app.assets.loadQueue((function():*
            {
               var onComplete:Function;
               return onComplete = function():void
               {
                  try
                  {
                     i = 0;
                     while(i < finishedNodes.length)
                     {
                        loadMessage(finishedNodes[i],false);
                        i = i + 1;
                     }
                     chatIsReady();
                  }
                  catch(e:Error)
                  {
                     chatIsReady();
                  }
               };
            })());
         }
         else
         {
            i = 0;
            while(i < finishedNodes.length)
            {
               loadMessage(finishedNodes[i],false);
               i = i + 1;
            }
            chatIsReady();
         }
      }
      
      private function chatIsReady() : void
      {
         if(this.chatKind != null)
         {
         }
         TweenLite.to(chatContainer,0.2,{"alpha":1});
         TweenLite.to(decisionContainer,0.2,{"alpha":1});
         this.chatContainer.isReady = true;
         this.chatContainer.scrollToEnd(true,0);
         app.nodesModel.addEventListener("dayHasBeenSubstracted",updateEntryDates);
      }
      
      public function updateEntryDates(param1:starling.events.Event = null) : void
      {
         var _loc3_:Number = NaN;
         var _loc2_:IChatEntry = null;
         var _loc4_:int = 1;
         if(param1)
         {
            _loc4_ = int(param1.data.day);
         }
         if(chatContainer != null && chatContainer.scrollContent != null)
         {
            _loc3_ = 0;
            while(_loc3_ < chatContainer.scrollContent.numChildren)
            {
               _loc2_ = IChatEntry(chatContainer.scrollContent.getChildAt(_loc3_));
               _loc2_.updateTime(_loc4_);
               _loc3_++;
            }
         }
      }
      
      public function loadCurrentMessages(param1:Array, param2:Boolean = true) : void
      {
         var _loc3_:int = 0;
         app.log("loadCurrentMessages");
         this.currentNodes = param1;
         if(param1 != null && param1.length > 0)
         {
            _loc3_ = 0;
            while(_loc3_ < param1.length)
            {
               loadCurrentMessage(param1[_loc3_],param2);
               _loc3_++;
            }
         }
      }
      
      public function loadCurrentMessage(param1:Object, param2:Boolean = true) : void
      {
         var loadNextNode:Boolean;
         var tut:Object;
         var chattypeToChange:Object;
         var success:Boolean;
         var category:Object;
         var chatType:Object;
         var moerder_choice_latest:int;
         var current_day:int;
         var chapter:Object;
         var delay_busy:Number;
         var delay_writing:Number;
         var node:Object = param1;
         var sound:Boolean = param2;
         if(app.gameStopped)
         {
            return;
         }
         if(node == null)
         {
            return;
         }
         if(node.chat_type_id != this.chatType.id)
         {
            app.log("loadCurrentMessage wrong chat type " + node.chat_type_id + " != " + this.chatType.id);
            return;
         }
         if(false && app.testOverlay != null && app.testOverlay.status == "running")
         {
            app.dispatchAblauftestUpdate({
               "kind":"current_message",
               "node":node
            });
         }
         loadNextNode = false;
         switch(node.type)
         {
            case "chattypenote":
               chattypeToChange = app.chatTypesModel.getTypeById(node.nodePayload.chat_type_id);
               if(chattypeToChange)
               {
                  chattypeToChange.note = app.langModel.getLang(node.nodePayload.text);
                  app.chatTypesModel.saveChatType(chattypeToChange,{"note":chattypeToChange.note});
               }
               loadNextNode = true;
               break;
            case "toast":
               success = false;
               if(node.nodePayload.countdown_start && node.nodePayload.countdown_duration)
               {
                  app.log("this.chatType.id " + this.chatType.id);
                  success = app.toast.setCountdown({
                     "node":node,
                     "chat_type_id":(node.nodePayload.chat_type_id && node.nodePayload.chat_type_id > 0 ? node.nodePayload.chat_type_id : this.chatType.id),
                     "callback":onToastCountdownFinished
                  });
                  if(success)
                  {
                     setTimeout(app.toast.show,1000);
                     loadNextNode = false;
                  }
                  else
                  {
                     loadNextNode = true;
                  }
               }
               else
               {
                  success = app.toast.setCustom({
                     "title_id":node.nodePayload.title_id,
                     "text_id":node.nodePayload.text_id,
                     "chat_type_id":(node.nodePayload.chat_type_id && node.nodePayload.chat_type_id > 0 ? node.nodePayload.chat_type_id : this.chatType.id)
                  });
                  if(success)
                  {
                     app.toast.show();
                  }
                  loadNextNode = true;
               }
               break;
            case "note":
               app.notesModel.addNote(node.nodePayload);
               loadNextNode = true;
               break;
            case "chatlistshake":
               app.containerPage.contactList.startShakeAnimation();
               loadNextNode = true;
               break;
            case "murderpopup":
               if(node.status != "finished")
               {
                  app.showMoerderPopupStart();
               }
               loadNextNode = false;
               break;
            case "filtereffect":
               app.playFiltereffect(node,onFiltereffectFinished);
               loadNextNode = false;
               break;
            case "link":
               app.linksModel.addLink(node.nodePayload);
               loadNextNode = true;
               break;
            case "chapterend":
               app.nodesModel.gotoChapter(node,currentNodes);
               loadNextNode = false;
               break;
            case "audioplayer":
               this.loadMessage(node,sound);
               loadNextNode = true;
               break;
            case "displaytext":
               this.loadMessage(node,sound);
               loadNextNode = true;
               break;
            case "flimmerpicture":
               if(node.status != "finished")
               {
                  this.loadMessage(node,sound);
                  loadNextNode = false;
               }
               else
               {
                  loadNextNode = true;
               }
               break;
            case "payment":
               loadNextNode = true;
               break;
            case "minigame":
               category = app.gamecategoriesModel.getCategoryById(node.nodePayload.gamecategory_id);
               if(category != null)
               {
                  app.gamecategoriesModel.activateCategory(node);
               }
               loadNextNode = true;
               break;
            case "avatarchange":
               chatType = app.chatTypesModel.getTypeById(node.nodePayload["chattype_id"]);
               if(chatType != null)
               {
                  if(node.nodePayload["avatar"])
                  {
                     chatType.avatar = node.nodePayload["avatar"];
                  }
                  if(node.nodePayload["name"])
                  {
                     chatType.name = node.nodePayload["name"];
                  }
                  app.chatTypesModel.saveChatType(chatType,{
                     "avatar":chatType["avatar"],
                     "name":chatType["name"]
                  });
               }
               loadNextNode = true;
               break;
            case "anruf":
               if(node.nodePayload.kind == "ausgehend")
               {
                  tut = app.tutorialsModel.getTutorialByKind("first_call");
                  tut.status = 1;
                  app.tutorialsModel.saveTutorial(tut,{"status":1});
                  app.showTutCircle("first_call");
                  app.settingsModel.setSetting("activationcode_call",node.nodePayload.nummer);
                  app.dispatchEventWith("contactCallUpdate",false,{"nummer":node.nodePayload.nummer});
                  loadNextNode = false;
                  if(app.ablauftestActive())
                  {
                     setTimeout(function():void
                     {
                        app.addPage("ContactCall",null,"right");
                     },50);
                  }
               }
               else
               {
                  this.addPhonecallEntry(node);
                  app.startPhoneCall(node);
                  app.phoneCall.addEventListener("phonecallIsFinished",onPhoneCallFinished);
                  loadNextNode = false;
               }
               break;
            case "popup":
               this.app.showPopup(app.langModel.getLang(node.nodePayload["text_id"]),"info",onPopupClosed);
               if(false && app.testOverlay != null && app.testOverlay.status == "running")
               {
                  this.app.hidePopup();
                  this.onPopupClosed(true);
               }
               loadNextNode = false;
               break;
            case "fadetext":
               if(node.status == "open")
               {
                  moerder_choice_latest = int(app.settingsModel.getSetting("moerder_choice_latest"));
                  current_day = int(app.settingsModel.getSetting("current_day"));
                  tut = app.tutorialsModel.getTutorialByKind("moerder_tipp");
                  loadNextNode = false;
                  if(this.chatType.chatlist_show == 1)
                  {
                     this.showFadeText(node);
                  }
                  else
                  {
                     this.showFadeText(node,false);
                  }
               }
               else if(node.status == "waiting")
               {
                  this.setBusy();
               }
               break;
            case "delay":
               if(node.status == "waiting")
               {
                  this.setBusy();
                  loadNextNode = false;
               }
               else
               {
                  if(node.nodePayload.offline_text != null && node.nodePayload.offline_text != "")
                  {
                     this.chatType.offline_text = node.nodePayload.offline_text;
                     app.chatTypesModel.saveChatType(this.chatType,{"offline_text":this.chatType.offline_text});
                  }
                  if(node.nodePayload.online_status != null && node.nodePayload.online_status != "-1")
                  {
                     if(this.chatType.online_status != node.nodePayload.online_status)
                     {
                        this.chatType.online_status = node.nodePayload.online_status;
                        app.chatTypesModel.saveChatType(this.chatType,{"online_status":this.chatType.online_status});
                     }
                     this.setOnlineStatus();
                  }
                  if(node.nodePayload.online_status_list != null && node.nodePayload.online_status_list != "-1")
                  {
                     if(this.chatType.online_status_list != node.nodePayload.online_status_list)
                     {
                        this.chatType.online_status_list = node.nodePayload.online_status_list;
                        app.chatTypesModel.setTypeOfflineList(this.chatType.id);
                     }
                  }
                  loadNextNode = true;
               }
               break;
            case "input":
               break;
            case "bitcoins":
               if(!app.nodesModel.wasBitcoinNodeAlreadyUsed(node.id))
               {
                  app.nodesModel.saveUsedBitcoinNode(node.id);
                  app.changeCurrency(node.nodePayload.amount);
               }
               loadNextNode = true;
               break;
            case "media":
               app.mediaModel.addMedia(node.nodePayload);
               loadNextNode = true;
               break;
            case "gallery":
               app.galleriesModel.setAvailableById(node.nodePayload.gallery_id);
               loadNextNode = true;
               break;
            case "chapteractivate":
               chapter = app.chaptersModel.getChapterByChapterId(node.nodePayload["chapteractivate_id"]);
               if(chapter)
               {
                  chapter.activationcode_active = 1;
                  app.chaptersModel.saveChapter(chapter,{"activationcode_active":1});
               }
               loadNextNode = true;
               if(int(app.tutorialsModel.getStatusByKind("first_chatcode")) == 0)
               {
                  tut = app.tutorialsModel.getTutorialByKind("first_chatcode");
                  tut.status = 1;
                  app.tutorialsModel.saveTutorial(tut,{"status":1});
                  app.showTutCircle("first_chatcode");
               }
               break;
            case "decision":
               decisionContainer.addEventListener("onDecisionResolved",onResolveDecision);
               setTimeout(function():void
               {
                  if(visible == false)
                  {
                     app.playSound("erscheinen");
                  }
               },300);
               this.decisionContainer.setupDecision(currentNodes);
               app.nodesModel.dispatchChatChange(this.chatType.id);
               loadNextNode = false;
               break;
            case "text":
               if(node.status == "writing")
               {
                  delay_busy = 0.5;
                  if(!app.ablauftestActive() && !app.settingsModel.isSkipDelayActive())
                  {
                     if(node.nodePayload.delay_busy != null && node.nodePayload.delay_busy != "")
                     {
                        delay_busy += Number(node.nodePayload.delay_busy);
                     }
                  }
                  else
                  {
                     delay_busy = 0.01;
                  }
                  TweenLite.to(this,0,{
                     "delay":delay_busy,
                     "onComplete":function():void
                     {
                        if(node.status == "writing")
                        {
                           startWriting(node);
                           loadNextNode = false;
                        }
                        else
                        {
                           loadMessage(node,sound);
                           loadNextNode = true;
                        }
                     }
                  });
                  loadNextNode = false;
               }
               else
               {
                  loadMessage(node,sound);
                  loadNextNode = true;
               }
               break;
            case "textuser":
               if(node.status == "writing")
               {
                  delay_busy = 0.5;
                  if(node.nodePayload.delay_busy != null && node.nodePayload.delay_busy != "")
                  {
                     delay_busy += Number(node.nodePayload.delay_busy);
                  }
                  TweenLite.to(this,0,{
                     "delay":delay_busy,
                     "onComplete":function():void
                     {
                        if(node.status == "writing")
                        {
                           startWriting(node);
                           loadNextNode = false;
                        }
                        else
                        {
                           loadMessage(node,sound);
                           loadNextNode = true;
                        }
                     }
                  });
                  loadNextNode = false;
               }
               else
               {
                  loadMessage(node,sound);
                  loadNextNode = true;
               }
               break;
            case "textstatus":
               if(node.status == "writing")
               {
                  delay_writing = 0.5;
                  if(node.nodePayload.delay_writing != null && node.nodePayload.delay_writing != "")
                  {
                     delay_writing += Number(node.nodePayload.delay_writing);
                  }
                  TweenLite.to(this,0,{
                     "delay":delay_writing,
                     "onComplete":function():void
                     {
                        loadMessage(node,sound);
                        loadNextNode = true;
                     }
                  });
                  loadNextNode = false;
               }
               else
               {
                  loadMessage(node,sound);
                  loadNextNode = true;
               }
               break;
            case "cancelwrite":
               if(node.status == "writing")
               {
                  decisionContainer.writingQueue.startAnimateCancel(node);
                  TweenLite.to(this,0,{
                     "delay":(app.ablauftestActive() ? 0.1 : node.nodePayload.delay_cancel + 0.2),
                     "onComplete":function():void
                     {
                        loadMessage(node,sound);
                        loadNextNode = true;
                     }
                  });
                  loadNextNode = false;
               }
               else
               {
                  loadMessage(node,sound);
                  loadNextNode = true;
               }
               break;
            case "removenode":
               if(node.status != "finished")
               {
                  loadNextNode = false;
                  this.loadMessage(node,false);
               }
               else
               {
                  loadNextNode = true;
               }
               break;
            case "textchange":
               if(node.status != "finished")
               {
                  loadNextNode = false;
                  this.loadMessage(node,false);
               }
               else
               {
                  loadNextNode = true;
               }
               break;
            case "codeinput":
               if(node.status != "finished")
               {
                  loadNextNode = false;
                  this.loadMessage(node,false);
               }
               else
               {
                  loadNextNode = true;
               }
               break;
            case "deleted":
               loadNextNode = true;
               break;
            case "removed":
               loadMessage(node,sound);
               loadNextNode = true;
               break;
            case "image":
               if(node.status != "finished" && node.nodePayload.side != null && node.nodePayload.side == "right")
               {
                  decisionContainer.addEventListener("onDecisionResolved",onResolveDecisionFile);
                  this.decisionContainer.setupDecision(currentNodes);
                  loadNextNode = false;
               }
               else
               {
                  this.loadMessage(node);
                  loadNextNode = false;
               }
               break;
            case "stop":
               if(node.status != "finished")
               {
                  decisionContainer.addEventListener("onDecisionResolved",onResolveDecisionFile);
                  this.decisionContainer.setupDecision(currentNodes);
                  loadNextNode = false;
               }
               else
               {
                  this.loadMessage(node);
                  loadNextNode = true;
               }
               break;
            case "video":
               if(node.nodePayload.is_optional == 0)
               {
                  this.onOfferPastVideoChoice(true);
               }
               else
               {
                  app.showPopup(app.langModel.getLang("show_past_video"),"choice",onOfferPastVideoChoice);
               }
               loadNextNode = false;
         }
         if(loadNextNode)
         {
            getNextNode(node);
         }
      }
      
      private function onToastCountdownFinished(param1:Object) : void
      {
         getNextNode(param1);
      }
      
      private function onFiltereffectFinished(param1:Object) : void
      {
         getNextNode(param1);
      }
      
      private function startWriting(param1:Object) : void
      {
         app.nodesModel.dispatchChatChange(this.chatType.id);
         decisionContainer.showWriting(chatKind,chatType,param1);
      }
      
      private function onWritingFinished(param1:starling.events.Event) : void
      {
         var _loc4_:Number = NaN;
         if(param1.data.chat_type_id != chatType.id)
         {
            return;
         }
         app.log("onWritingFinished [" + chatType.id + "] " + param1.data.node_id);
         var _loc2_:Object = null;
         var _loc3_:Boolean = true;
         try
         {
            if(currentNodes != null && currentNodes.length > 0)
            {
               _loc4_ = 0;
               while(_loc4_ <= currentNodes.length)
               {
                  if(currentNodes[_loc4_].id == param1.data.node_id)
                  {
                     _loc2_ = currentNodes[_loc4_];
                     break;
                  }
                  _loc4_++;
               }
            }
         }
         catch(e:Error)
         {
            _loc2_ = null;
            return;
         }
         if(_loc2_ == null)
         {
            _loc2_ = app.nodesModel.getNodeById(param1.data.node_id);
         }
         if(_loc2_ != null)
         {
            _loc2_.status = "finished";
            app.nodesModel.saveNode(_loc2_,{"status":"finished"});
            if(_loc2_.nodePayload.is_aborting != 1)
            {
               app.log("onWritingFinished node loadMessage " + param1.data.node_id);
               loadMessage(_loc2_);
            }
         }
         else
         {
            app.log("onWritingFinished node notfound #2 " + param1.data.node_id);
         }
         try
         {
            _loc4_ = 0;
            while(_loc4_ < currentNodes.length)
            {
               if(currentNodes[_loc4_].status != "finished")
               {
                  _loc3_ = false;
                  break;
               }
               _loc4_++;
            }
         }
         catch(e:Error)
         {
            app.log("onWritingFinished catch #2 " + JSON.stringify(e.message));
            _loc2_ = null;
            _loc3_ = false;
         }
         chatContainer.scrollToEnd(true);
         if(_loc3_ && _loc2_ != null)
         {
            app.log("onWritingFinished allFinished");
            getNextNode(_loc2_);
         }
      }
      
      private function addPhonecallEntry(param1:Object) : void
      {
      }
      
      private function onOfferPastVideoChoice(param1:Boolean) : void
      {
         var _loc2_:String = null;
         if(param1)
         {
            _loc2_ = currentNodes[0].nodePayload.filename;
            app.log("onOfferPastVideoChoice filename: " + _loc2_);
            app.playVideo(_loc2_,onOfferPastVideoClosed,false);
         }
         else
         {
            this.getNextNode(currentNodes[0]);
         }
      }
      
      private function onOfferPastVideoClosed() : void
      {
         app.log("onOfferPastVideoClosed");
         this.getNextNode(currentNodes[0]);
      }
      
      public function loadMessage(param1:Object, param2:Boolean = true) : void
      {
         var gap:int;
         var scroll:Boolean;
         var showArrow:Boolean;
         var newRemovedEntry:ChatMessageRemoved;
         var removedNode:Object;
         var changedNode:Object;
         var newAudioplayer:ChatAudioplayer;
         var chatDisplaytext:ChatDisplaytext;
         var newTextLeft:ChatMessageLeft;
         var newTextRight:ChatMessageRight;
         var newTextStatus:ChatMessageStatus;
         var cbOptions:Object;
         var node:Object = param1;
         var sound:Boolean = param2;
         app.log("loadMessage (" + node.type + ":" + node.id + ":" + node.status + ") " + app.gameStopped);
         if(app.gameStopped)
         {
            return;
         }
         chatContainer.hideSecureDesc();
         this.checkChapter(node);
         scroll = false;
         if(node.type == "image")
         {
            if(node.nodePayload["side"] == "left")
            {
               gap = this.getCurrentGap("text",node);
            }
            else
            {
               gap = this.getCurrentGap("textuser",node);
            }
         }
         else
         {
            gap = this.getCurrentGap(node.type,node);
         }
         showArrow = true;
         if(gap == 8)
         {
            showArrow = false;
         }
         switch(node.type)
         {
            case "removed":
               newRemovedEntry = new ChatMessageRemoved(node);
               newRemovedEntry.gap = gap;
               this.chatContainer.addItem(newRemovedEntry);
               scroll = true;
               break;
            case "removenode":
               if(node.status != "finished")
               {
                  app.log("removenode payload " + JSON.stringify(node.nodePayload));
                  if(node.nodePayload.chapter_id != null && node.nodePayload.chapter_id != "null" && node.nodePayload.chapter_id != "")
                  {
                     app.nodesModel.setChapterNodesAsDeleted(node.nodePayload.chapter_id,node,chapterNodeDeleteFinished);
                  }
                  else
                  {
                     removedNode = app.nodesModel.setNodeAsRemoved(node.nodePayload.node_id);
                     if(removedNode != null)
                     {
                        app.log("removedNode not null");
                        newRemovedEntry = null;
                        if(node.nodePayload["replacenode"] == null || node.nodePayload["replacenode"] == 1)
                        {
                           newRemovedEntry = new ChatMessageRemoved(removedNode);
                           newRemovedEntry.gap = gap;
                        }
                        app.replaceNode(removedNode,newRemovedEntry,node,replaceNodeFinished);
                     }
                     else
                     {
                        app.log("removedNode IS null");
                        getNextNode(node);
                     }
                  }
               }
               break;
            case "textchange":
               if(node.status != "finished")
               {
                  changedNode = app.nodesModel.setNewNodeText(node.nodePayload);
                  if(changedNode != null)
                  {
                     app.log("textchange not null");
                     app.refreshNodeEntry(changedNode,node,refreshNodeEntryFinished);
                  }
                  else
                  {
                     app.log("removedNode IS null");
                  }
               }
               break;
            case "codeinput":
               if(node.status != "finished")
               {
                  showCodeInput(node);
               }
               break;
            case "audioplayer":
               newAudioplayer = new ChatAudioplayer(node,sound,showArrow);
               newAudioplayer.gap = gap;
               this.chatContainer.addItem(newAudioplayer);
               scroll = true;
               break;
            case "flimmerpicture":
               if(node.status != "finished")
               {
                  app.showFlimmerPicture(node,onFlimmerpictureFinished);
                  scroll = false;
               }
               break;
            case "displaytext":
               if(node.nodePayload.is_aborting == 0)
               {
                  chatDisplaytext = new ChatDisplaytext(node,sound,showArrow);
                  chatDisplaytext.gap = gap;
                  this.chatContainer.addItem(chatDisplaytext);
                  scroll = true;
               }
               break;
            case "text":
               if(node.nodePayload.is_aborting == 0)
               {
                  newTextLeft = new ChatMessageLeft(node,sound,showArrow);
                  newTextLeft.gap = gap;
                  this.chatContainer.addItem(newTextLeft);
                  scroll = true;
               }
               break;
            case "textuser":
               if(node.nodePayload.is_aborting == 0)
               {
                  newTextRight = new ChatMessageRight(node,sound,showArrow);
                  newTextRight.gap = gap;
                  this.chatContainer.addItem(newTextRight);
                  scroll = true;
               }
               break;
            case "textstatus":
               newTextStatus = new ChatMessageStatus(node);
               newTextStatus.gap = gap;
               this.chatContainer.addItem(newTextStatus);
               scroll = true;
               break;
            case "cancelwrite":
               scroll = false;
               break;
            case "decision":
               if(node.status == "chosen" && (node.nodePayload.noanswer == null || node.nodePayload.noanswer == "0"))
               {
                  this.addUserMessage(node,sound,showArrow,gap,false);
               }
               break;
            case "image":
               cbOptions = {
                  "node":node,
                  "gap":gap,
                  "sound":sound,
                  "showArrow":showArrow
               };
               if(node.status === "finished")
               {
                  app.log("case image #1");
                  setupPicture(cbOptions);
               }
               else
               {
                  app.log("case image #2");
                  loadPicture(node,setupPicture,{
                     "node":node,
                     "gap":gap,
                     "sound":sound,
                     "showArrow":showArrow
                  });
               }
               scroll = false;
               break;
            case "anruf":
               this.addPhonecallEntry(node);
               scroll = false;
               break;
            case "stop":
               getNextNode(node);
         }
         if(scroll)
         {
            TweenLite.to(this,0,{
               "delay":0.1,
               "onComplete":function():void
               {
                  chatContainer.scrollToEnd(true,app.settingsModel.isSkipDelayActive() ? 0 : 0.6);
               }
            });
         }
      }
      
      private function chapterNodeDeleteFinished(param1:Object) : void
      {
         app.log("chapterNodeDeleteFinished " + param1.id);
         getNextNode(param1);
      }
      
      private function replaceNodeFinished(param1:Object) : void
      {
         getNextNode(param1);
      }
      
      private function refreshNodeEntryFinished(param1:Object) : void
      {
         getNextNode(param1);
      }
      
      private function showCodeInput(param1:Object) : void
      {
         if(codeInput != null)
         {
            app.removeOverlay(codeInput);
         }
         codeInput = new CodeInput(param1,codeInputFinished);
         app.addOverlay(codeInput);
         codeInput.show();
      }
      
      private function codeInputFinished(param1:Object, param2:String) : void
      {
         codeInput.hide();
         var _loc3_:Object = app.variablesModel.getVariableByName("codeinput");
         if(_loc3_ != null)
         {
            _loc3_.value = param2;
            app.variablesModel.saveVariable(_loc3_);
         }
         getNextNode(param1);
      }
      
      private function onFlimmerpictureFinished(param1:Object) : void
      {
         var node:Object = param1;
         setTimeout(function():void
         {
            getNextNode(node);
         },50);
      }
      
      private function loadPicture(param1:Object, param2:Function = null, param3:Object = null) : void
      {
         var _loc4_:String = null;
         var _loc5_:String = null;
         app.log("Chat loadPicture #1 " + param1.clicks + " ; " + param1.nodePayload.filename_clicked);
         if(param1.clicks > 0 && param1.nodePayload.filename_clicked != null && param1.nodePayload.filename_clicked != "null" && param1.nodePayload.filename_clicked != "")
         {
            if(param1.nodePayload.filename_clicked_preview != null && param1.nodePayload.filename_clicked_preview != "null" && param1.nodePayload.filename_clicked_preview != "")
            {
               _loc5_ = param1.nodePayload.filename_clicked_preview;
            }
            else
            {
               _loc5_ = param1.nodePayload.filename_preview;
            }
            _loc4_ = param1.nodePayload.filename_clicked;
         }
         else
         {
            _loc5_ = param1.nodePayload.filename_preview;
            _loc4_ = param1.nodePayload.filename;
         }
         if(_loc5_ != null && _loc5_ != "")
         {
            _loc4_ = _loc5_;
         }
         app.loadPicture(_loc4_,loadPictureFinished,{
            "cb":param2,
            "cbOptions":param3
         });
      }
      
      private function loadPictureFinished(param1:Object) : void
      {
         if(param1 != null && param1.cb != null)
         {
            param1.cb(param1.cbOptions);
         }
      }
      
      private function setupPicture(param1:Object) : void
      {
         var _loc3_:Sticker = null;
         var _loc2_:Picture = null;
         if(param1.node.nodePayload["type"] == "sticker")
         {
            _loc3_ = new Sticker(param1.node,param1.sound,param1.showArrow);
            _loc3_.gap = param1.gap;
            if(param1.node.status != "finished")
            {
               _loc3_.addEventListener("pictureIsReady",onPictureReady);
            }
            this.chatContainer.addItem(_loc3_);
         }
         else
         {
            _loc2_ = new Picture(param1.node,param1.sound,param1.showArrow);
            _loc2_.gap = param1.gap;
            if(param1.node.status != "finished")
            {
               _loc2_.addEventListener("pictureIsReady",onPictureReady);
            }
            else
            {
               _loc2_.addEventListener("pictureIsReady",onPictureReposition);
            }
            this.chatContainer.addItem(_loc2_);
            if(param1.node.status === "finished")
            {
               loadPicture(param1.node);
            }
         }
         chatContainer.scrollToEnd(false,app.settingsModel.isSkipDelayActive() ? 0 : 0.6);
      }
      
      public function setOnlineStatus() : void
      {
         var _loc1_:String = null;
         if(this.chatType.online_status == 1)
         {
            if(headerAvatar != null)
            {
               this.headerAvatar.isOnline(true);
            }
            this.decisionContainer.isOnline(true);
         }
         else
         {
            _loc1_ = "";
            if(this.chatType.offline_text != null)
            {
               _loc1_ = app.langModel.getLang(this.chatType.offline_text).replace("%chat_type_name%",app.langModel.getLang(this.chatType.name));
            }
            if(headerAvatar != null)
            {
               this.headerAvatar.isOnline(false);
            }
            this.decisionContainer.isOnline(false,_loc1_);
            if(this.currentOnlineStatus > -1 && this.currentOnlineStatus != this.chatType.online_status)
            {
               app.playSound("verlassen");
            }
         }
         this.currentOnlineStatus = this.chatType.online_status;
      }
      
      public function showFadeText(param1:Object, param2:Boolean = true) : void
      {
         var _loc3_:FadeText = new FadeText(param1,param2);
         app.addOverlay(_loc3_);
         _loc3_.addEventListener("fadetextHasBeenHidden",onFadeTextHide);
      }
      
      private function onFadeTextHide(param1:starling.events.Event) : void
      {
         var _loc3_:FadeText = FadeText(param1.currentTarget);
         var _loc2_:Object = param1.data.node;
         _loc3_.removeEventListener("fadetextHasBeenHidden",onFadeTextHide);
         app.removeOverlay(_loc3_);
         _loc3_ = null;
         if(!param1.data.bgload_cancelled)
         {
            app.backgroundLoader.startLoading();
            getNextNode(_loc2_);
            if(_loc2_.nodePayload.past_nodes_remove == 1)
            {
               this.onGoBack();
            }
         }
         else
         {
            this.onGoBack();
         }
      }
      
      private function onPhoneCallFinished(param1:starling.events.Event) : void
      {
         param1.target.removeEventListener("phonecallIsFinished",onPhoneCallFinished);
         getNextNode(param1.data.node);
      }
      
      private function onPictureReady(param1:starling.events.Event) : void
      {
         app.log("onPictureReady");
         param1.target.removeEventListener("pictureIsReady",onPictureReady);
         getNextNode(param1.data.node);
      }
      
      private function onPictureReposition(param1:starling.events.Event) : void
      {
         chatContainer.repositionItems();
         if(chatContainer.scrollContent.height < content.height)
         {
            updateContentHeight();
         }
         else
         {
            chatContainer.scrollToEnd(false,0);
         }
      }
      
      private function checkChapter(param1:Object) : void
      {
         var _loc4_:ChatEntry = null;
         var _loc2_:int = 0;
         var _loc3_:NewMessage = null;
         if(Number(app.settingsModel.getSetting("current_chatkind")) > 0)
         {
            return;
         }
         if(latestChapterId != param1.chapter_id)
         {
            latestChapterId = param1.chapter_id;
            _loc4_ = this.chatContainer.getLatestChatEntry();
            if(param1.type != "decision" && (_loc4_ == null || _loc4_.type != "dayentry"))
            {
               this.removeNewMessageEntries();
               _loc2_ = this.getCurrentGap("dayentry",param1);
               _loc3_ = new NewMessage();
               _loc3_.gap = _loc2_;
               this.chatContainer.addItem(_loc3_);
            }
         }
      }
      
      private function removeNewMessageEntries() : void
      {
         var _loc1_:ChatEntry = null;
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < this.chatContainer.scrollContent.numChildren)
         {
            _loc1_ = ChatEntry(this.chatContainer.scrollContent.getChildAt(_loc2_));
            if(_loc1_ == null)
            {
               break;
            }
            if(_loc1_.type == "dayentry")
            {
               this.chatContainer.removeItem(_loc1_);
            }
            _loc2_++;
         }
      }
      
      private function getCurrentGap(param1:String, param2:Object) : int
      {
         var _loc3_:int = 8;
         if(!(param1 != "delay" && param1 != "media" && param1 != "cancelwrite"))
         {
            return _loc3_;
         }
         if(param1 == "decision" && param2.nodePayload["noanswer"] != null && param2.nodePayload["noanswer"] == "1")
         {
            return _loc3_;
         }
         if(param1 == "textuser" && param2.nodePayload["side"] == "right" && this.latestMeessageType == "decision")
         {
            return _loc3_;
         }
         if(!this.latestMeessageNode || this.latestMeessageType == "dayentry" || this.latestMeessageType != param1 || (this.chatType.is_groupchat != 1 || this.latestMeessageNode.nodePayload["chat_type_id"] != param2.nodePayload["chat_type_id"]))
         {
            if(param1 != "dayentry" || !this.latestMeessageNode || !this.chatType || this.chatType.is_groupchat != 1 || this.latestMeessageNode.nodePayload["chat_type_id"] == null || param2.nodePayload["chat_type_id"] == null)
            {
               if(this.latestMeessageType != param1 || this.latestMeessageNode != null && this.latestMeessageNode.nodePayload["chat_type_id"] != null && this.latestMeessageNode.nodePayload["chat_type_id"] != param2.nodePayload["chat_type_id"])
               {
                  _loc3_ = 23;
               }
            }
            this.latestMeessageType = param1;
            this.latestMeessageNode = param2;
         }
         return _loc3_;
      }
      
      private function setBusy() : void
      {
         var _loc2_:Date = new Date();
         var _loc3_:Number = Math.round(this.currentNodes[0].nodePayload.delay_busy) * 1000;
         var _loc1_:Number = this.currentNodes[0].date_start + _loc3_;
         if(app.settingsModel.isSkipDelayActive())
         {
            _loc3_ = 0;
            _loc1_ = 0;
         }
         if(_loc3_ <= 20 || _loc2_.time >= _loc1_)
         {
            this.busyFinished();
         }
         else
         {
            if(this.busyTimer == null)
            {
               this.busyTimer = new Timer(_loc3_,1);
               this.busyTimer.addEventListener("timerComplete",busyFinished);
            }
            else
            {
               this.busyTimer.reset();
            }
            this.busyTimer.delay = _loc3_;
            this.busyTimer.start();
         }
      }
      
      private function busyFinished(param1:TimerEvent = null) : void
      {
         try
         {
            this.currentNodes[0].status = "open";
            loadCurrentMessages([this.currentNodes[0]]);
         }
         catch(e:Error)
         {
         }
      }
      
      private function onPopupClosed(param1:Boolean) : void
      {
         getNextNode(this.currentNodes[0]);
      }
      
      private function onResolveDecisionFile(param1:starling.events.Event) : void
      {
         decisionContainer.removeEventListener("onDecisionResolved",onResolveDecisionFile);
         var _loc2_:Object = param1.data;
         this.decisionContainer.cleanupDecisionList(true);
         this.loadMessage(_loc2_);
      }
      
      private function onResolveDecision(param1:starling.events.Event) : void
      {
         decisionContainer.removeEventListener("onDecisionResolved",onResolveDecision);
         var _loc2_:Object = param1.data;
         this.decisionContainer.cleanupDecisionList(true);
         app.nodesModel.resolveDecision(_loc2_);
         _loc2_.status = "chosen";
         var _loc3_:int = this.getCurrentGap("textuser",_loc2_);
         var _loc4_:Boolean = true;
         if(_loc3_ == 8)
         {
            _loc4_ = false;
         }
         if(_loc2_.nodePayload.noanswer == null || _loc2_.nodePayload.noanswer == "0")
         {
            this.addUserMessage(_loc2_,true,_loc4_,_loc3_,true,true);
         }
         else
         {
            getNextNode(_loc2_);
         }
      }
      
      public function addUserMessage(param1:Object, param2:Boolean = true, param3:Boolean = true, param4:int = 0, param5:Boolean = true, param6:Boolean = false) : void
      {
         var skipDelayActive:Boolean;
         var delay:Number;
         var newTextRight:ChatMessageRight;
         var nextNodeTypes:Array;
         var node:Object = param1;
         var sound:Boolean = param2;
         var showArrow:Boolean = param3;
         var gap:int = param4;
         var showDelay:Boolean = param5;
         var nextNode:Boolean = param6;
         app.log("addUserMessage");
         skipDelayActive = app.settingsModel.isSkipDelayActive();
         if(node.type == "decision")
         {
            this.checkChapter(node);
         }
         delay = 0;
         if(showDelay && !skipDelayActive)
         {
            delay = this.randomRange(1,4);
         }
         newTextRight = new ChatMessageRight(node,sound,showArrow,gap,delay);
         newTextRight.gap = gap;
         this.chatContainer.addItem(newTextRight);
         this.chatContainer.scrollToEnd(false,skipDelayActive ? 0 : 0.6);
         app.nodesModel.dispatchChatChange(this.chatType.id);
         if(nextNode)
         {
            app.log("addUserMessage getNextNodes");
            nextNodeTypes = app.nodesModel.getNextNodes(node,this.currentNodes,true);
            if(nextNodeTypes != null && nextNodeTypes.length > 0 && nextNodeTypes[0].type == "decision")
            {
               getNextNode(node);
            }
            else if(!skipDelayActive)
            {
               setTimeout(function():void
               {
                  getNextNode(node);
               },(delay + 0.5) * 1000);
            }
            else
            {
               getNextNode(node);
            }
         }
      }
      
      private function updateContentHeight(param1:starling.events.Event = null) : void
      {
         var _loc2_:Number = NaN;
         if(notificationwait != null)
         {
            _loc2_ = notificationwait.y + (notificationwait.height - notificationwait.getRealHeight());
            chatContainer.setHeight(_loc2_ - header.height + 13 * app.config.stageScaleY + chatContainer.y * -1);
            decisionContainer.visible = false;
         }
         else if(notificationBgload != null)
         {
            chatContainer.setHeight(notificationBgload.y - header.height + 13 * app.config.stageScaleY + chatContainer.y * -1);
            decisionContainer.visible = false;
         }
         else
         {
            chatContainer.setHeight(decisionContainer.y - header.height + 13 * app.config.stageScaleY + chatContainer.y * -1);
            decisionContainer.visible = true;
         }
      }
      
      private function onShowTopButton(param1:starling.events.Event) : void
      {
         if(this.btn_top != null)
         {
            this.btn_top.show(true);
         }
      }
      
      private function onHideTopButton(param1:starling.events.Event) : void
      {
         if(this.btn_top != null)
         {
            this.btn_top.show(false);
         }
      }
      
      private function onScrollBottom(param1:starling.events.Event) : void
      {
         this.chatContainer.scrollToEnd(true);
      }
      
      private function onGoBack(param1:starling.events.Event = null) : void
      {
         app.log("Chat onGoBack");
         this.onGotBackFinished();
      }
      
      private function onGotBackFinished() : void
      {
         var _loc1_:Object = null;
         app.log("backBtn.removeEventListe #2");
         backBtn.removeEventListener("backClicked",onGoBack);
         if(int(app.tutorialsModel.getStatusByKind("first_chapterend")) == 1)
         {
            _loc1_ = app.tutorialsModel.getTutorialByKind("first_chapterend");
            _loc1_.status = 2;
            app.tutorialsModel.saveTutorial(_loc1_,{"status":2});
            app.hideTutCircle();
         }
         app.playSound("click");
         app.addPage("ContainerPage");
         hide("right");
      }
      
      private function onGoToDetails(param1:starling.events.Event = null) : void
      {
         this.onGoToDetailsFinished();
      }
      
      private function onGoToDetailsFinished() : void
      {
         app.pushContactDetails(chatType);
      }
      
      private function onRemovedFromStage(param1:starling.events.Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         app.removeEventListener("writingIsFinished",onWritingFinished);
         app.removeEventListener(" fixChatPosition",onFixChatPositon);
         app.chatTypesModel.removeEventListener("chatTypeNowActive",onChatTypeActivate);
         app.chatTypesModel.removeEventListener("chatTypeHasBeenChanged",onChatTypeChanged);
         app.chatTypesModel.removeEventListener("chatTypesReset",onChatTypesReset);
         app.gamecategoriesModel.removeEventListener("categoryActivated",onCategoryActivated);
         app.gamecategoriesModel.removeEventListener("categoryFinished",onCategoryFinished);
         app.removeEventListener("bgloadIsNeeded",onBgloadNeeded);
         app.removeEventListener("avatarClicked",onAvatarClicked);
         latestMeessageNode = null;
         if(headerAvatar != null)
         {
            headerAvatar.removeEventListener("touch",onHeaderAvatarClicked);
         }
         if(headerGroupchat != null)
         {
            headerGroupchat.removeEventListener("touch",onHeaderAvatarClicked);
         }
         NativeApplication.nativeApplication.removeEventListener("activate",onAppActivate);
         if(this.busyTimer != null)
         {
            this.busyTimer.stop();
            this.busyTimer.removeEventListener("timerComplete",busyFinished);
         }
         header.removeChild(backBtn);
         backBtn.dispose();
         backBtn = null;
         if(headerAvatar != null)
         {
            header.removeChild(headerAvatar);
            headerAvatar.dispose();
            headerAvatar = null;
         }
         if(headerGroupchat != null)
         {
            header.removeChild(headerGroupchat);
            headerGroupchat.dispose();
            headerGroupchat = null;
         }
         if(detailsBtn != null)
         {
            header.removeChild(detailsBtn);
            detailsBtn.dispose();
            detailsBtn = null;
         }
         if(contactDetailsButton != null)
         {
            contactDetailsButton.removeEventListener("contactDetailsClicked",onGoToDetails);
            header.removeChild(contactDetailsButton);
            contactDetailsButton.dispose();
            contactDetailsButton = null;
         }
         if(decisionContainer != null)
         {
            removeChild(decisionContainer);
            decisionContainer.dispose();
            decisionContainer = null;
         }
         if(chatContainer != null)
         {
            chatContainer.removeEventListener("showTopButton",onShowTopButton);
            chatContainer.removeEventListener("hideTopButton",onHideTopButton);
            content.removeChild(chatContainer);
            chatContainer.dispose();
            chatContainer = null;
         }
         if(notificationwait != null)
         {
            removeChild(notificationwait);
            notificationwait.removeEventListener("hackClicked",onWaitSkipClicked);
            notificationwait.dispose();
            notificationwait = null;
         }
         removeChild(header);
         header.dispose();
         header = null;
         removeChild(content);
         content.dispose();
         content = null;
         if(btn_top != null)
         {
            btn_top.removeEventListener("scrollToBottom",onScrollBottom);
            btn_top = null;
         }
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

