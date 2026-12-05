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
      
      public function Chat(chatType:*)
      {
         super();
         this.chatType = chatType;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:starling.events.Event) : void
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
      
      private function onAvatarClicked(evt:starling.events.Event) : void
      {
         if(chatContainer.scrollContent.isScrolling)
         {
            return;
         }
         if(evt.data && evt.data.chatTypeChapter)
         {
            if(evt.data.chatTypeChapter.id == chatType.id)
            {
               app.pushContactDetails(evt.data.chatType);
            }
         }
      }
      
      private function onFixChatPositon(evt:starling.events.Event) : void
      {
         if(evt.data.chat_type_id != this.chatType.id)
         {
            return;
         }
         this.chatContainer.fixPositions();
      }
      
      private function onBgloadNeeded(evt:starling.events.Event = null) : void
      {
         var day:int = 0;
         var filesToLoad:Array = null;
         if(notificationBgload != null && contains(notificationBgload))
         {
            removeChild(notificationBgload);
            notificationBgload.removeEventListener("notificationBgloadClicked",onBgloadNotificationClicked);
            notificationBgload = null;
         }
         if(evt != null && evt.data != null && evt.data.day != null)
         {
            day = int(evt.data.day);
         }
         else
         {
            day = int(app.settingsModel.getSetting("current_day"));
         }
         filesToLoad = app.backgroundloadsModel.getUnfinishedFilesUntilDay(day);
         if(filesToLoad.length > 0)
         {
            notificationBgload = new NotificationBgload(day);
            notificationBgload.x = 0;
            addChild(notificationBgload);
            notificationBgload.addEventListener("notificationBgloadClicked",onBgloadNotificationClicked);
            notificationBgload.y = app.config.stageHeight - notificationBgload.height;
         }
         chatContainer.refreshList();
         updateContentHeight();
      }
      
      private function onBgloadNotificationClicked(evt:starling.events.Event) : void
      {
         app.restartBgload(evt.data.day);
      }
      
      private function onHeaderAvatarClicked(evt:TouchEvent) : void
      {
         var touch:Touch = evt.getTouch(this);
         if(touch != null && touch.phase == "ended")
         {
            onGoToDetails();
         }
      }
      
      private function onChatTypesReset(evt:starling.events.Event) : void
      {
         if(chatContainer != null)
         {
            chatContainer.popAllItems();
         }
      }
      
      private function onCategoryActivated(evt:starling.events.Event) : void
      {
         updateNotificationwait();
      }
      
      private function onCategoryFinished(evt:starling.events.Event) : void
      {
         updateNotificationwait();
      }
      
      public function updateNotificationwait() : void
      {
         var chapter:Object = null;
         var isOfferChapter:Boolean = false;
         if(currentNodes != null && currentNodes.length > 0)
         {
            chapter = app.chaptersModel.getChapterBySort(currentNodes[0].chapter_id);
            if(chapter != null && chapter.individuelles_angebot == 1)
            {
               isOfferChapter = true;
            }
         }
         if(!isOfferChapter && app.gamecategoriesModel.getActiveCategory() != null && notificationwait == null)
         {
            notificationwait = new NotificationWait();
            notificationwait.x = 0;
            addChild(notificationwait);
            notificationwait.addEventListener("hackClicked",onWaitSkipClicked);
            notificationwait.y = app.config.stageHeight - notificationwait.height;
         }
         else if((isOfferChapter || app.gamecategoriesModel.getActiveCategory() == null) && notificationwait != null && contains(notificationwait))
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
      
      private function onAppActivate(evt:flash.events.Event) : void
      {
         updateContentHeight();
         chatContainer.scrollToEnd(true,0);
      }
      
      override public function show(animation:String = "none") : void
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
         super.show(animation);
      }
      
      public function triggerNextMessage(init:Boolean = false) : Boolean
      {
         var latestNode:Object = null;
         var nextNodes:Array = null;
         var currentNodes:Array = app.nodesModel.getCurrentNodes(chatType);
         if(currentNodes != null && currentNodes.length > 0)
         {
            this.loadCurrentMessages(currentNodes,false);
            return true;
         }
         if(this.chatType.active == 1)
         {
            latestNode = app.nodesModel.getLatestNode(this.chatType);
            if(latestNode != null)
            {
               nextNodes = app.nodesModel.getNextNodes(latestNode,currentNodes,false);
               if(nextNodes != null && nextNodes.length > 0 && nextNodes[0].chat_type_id == chatType.id && !isInContent(nextNodes[0]))
               {
                  this.loadCurrentMessages(nextNodes);
                  return true;
               }
            }
            return false;
         }
         return false;
      }
      
      private function isInContent(node:Object) : Boolean
      {
         var entry:ChatEntry = null;
         var i:Number = NaN;
         if(chatContainer == null || chatContainer.scrollContent == null)
         {
            return false;
         }
         i = 0;
         while(chatContainer.scrollContent.numChildren)
         {
            try
            {
               entry = ChatEntry(chatContainer.scrollContent.getChildAt(i));
               if(entry.node && entry.node.id == node.id)
               {
                  return true;
               }
            }
            catch(e:Error)
            {
               break;
            }
            i++;
         }
         return false;
      }
      
      public function getNextNode(node:Object) : void
      {
         app.log("getNextNode CHAT " + node.id + " ; " + node.type + " ; " + app.gameStopped);
         if(app.gameStopped || node == null)
         {
            return;
         }
         app.nodesModel.dispatchChatChange(this.chatType.id);
         var nextNodes:Array = app.nodesModel.getNextNodes(node,this.currentNodes,true);
         if(nextNodes != null && nextNodes.length > 0 && this.currentNodes != null && this.currentNodes.length > 0 && this.currentNodes[0].id == nextNodes[0].id)
         {
            app.log("getNextNode CHAT RETURN");
            return;
         }
         loadCurrentMessages(app.nodesModel.getNextNodes(node,this.currentNodes));
      }
      
      override public function hide(direction:String = "none") : void
      {
         app.log("hide Chat " + chatType.name);
         NativeApplication.nativeApplication.removeEventListener("activate",onAppActivate);
         this.addEventListener("hideIsFinished",hideFinished);
         app.log("backBtn.removeEventListe #1");
         backBtn.removeEventListener("backClicked",onGoBack);
         super.hide(direction);
      }
      
      private function hideFinished(evt:starling.events.Event) : void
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
         var removeCount:Number = NaN;
         var countCurrentBefore:Number = NaN;
         var countCurrent:Number = NaN;
         var i:int = 0;
         var element:ChatEntry = null;
         if(chatContainer == null || chatContainer.scrollContent == null)
         {
            return;
         }
         if(chatContainer.scrollContent.numChildren > 16)
         {
            removeCount = chatContainer.scrollContent.numChildren - 16;
            countCurrentBefore = 0;
            countCurrent = 0;
            i = 0;
            while(countCurrent < removeCount)
            {
               countCurrentBefore = countCurrent;
               for(i = 0; i < chatContainer.scrollContent.numChildren; )
               {
                  element = ChatEntry(chatContainer.scrollContent.getChildAt(i));
                  if(!(element == null || element.type == "description" || element.type == "emptyspace"))
                  {
                     chatContainer.scrollContent.removeChildAt(i);
                     countCurrent++;
                     break;
                  }
                  i++;
               }
               if(countCurrentBefore == countCurrent)
               {
                  break;
               }
            }
            chatContainer.repositionItems();
         }
      }
      
      public function initChat() : void
      {
         var finishedNodes:Array = null;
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
            finishedNodes = app.nodesModel.getFinishedNodes(this.chatType,16);
            loadChatEntries(finishedNodes);
         }
         else
         {
            chatContainer.showSecureDesc();
            chatIsReady();
         }
      }
      
      public function updateChatState() : void
      {
         var nodes:Array = null;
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
               nodes = app.nodesModel.getCurrentNodes(this.chatType);
               if(nodes != null && nodes.length > 0 && !isInContent(nodes[0]))
               {
                  this.loadCurrentMessages(nodes,false);
               }
            }
            else
            {
               this.firstShow = true;
            }
         }
      }
      
      private function onChatTypeChanged(evt:starling.events.Event) : void
      {
         var chatTypeNew:Object = evt.data;
         if(chatTypeNew != null)
         {
            if(chatTypeNew.id == this.chatType.id)
            {
               this.chatType = chatTypeNew;
               updateChatState();
            }
         }
      }
      
      private function onChatTypeActivate(evt:starling.events.Event) : void
      {
         var chatTypeNew:Object = evt.data;
         if(chatTypeNew != null)
         {
            if(chatTypeNew.id == this.chatType.id)
            {
               this.chatType = chatTypeNew;
            }
            else if(chatTypeNew.active = 1)
            {
               this.backBtn.setLabel(app.langModel.getLang("1 neu"),16772753,true);
            }
         }
         updateChatState();
      }
      
      private function loadChatEntries(finishedNodes:Array) : void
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
         if(app.gameStopped)
         {
            return;
         }
         hasPictures = false;
         filePngLocal = null;
         fileJpgLocal = null;
         filePng = null;
         fileJpg = null;
         for(i = 0; i < finishedNodes.length; )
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
                     for(i = 0; i < finishedNodes.length; )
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
            for(i = 0; i < finishedNodes.length; )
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
      
      public function updateEntryDates(evt:starling.events.Event = null) : void
      {
         var i:Number = NaN;
         var entry:IChatEntry = null;
         var day:int = 1;
         if(evt)
         {
            day = int(evt.data.day);
         }
         if(chatContainer != null && chatContainer.scrollContent != null)
         {
            i = 0;
            while(i < chatContainer.scrollContent.numChildren)
            {
               entry = IChatEntry(chatContainer.scrollContent.getChildAt(i));
               entry.updateTime(day);
               i++;
            }
         }
      }
      
      public function loadCurrentMessages(data:Array, sound:Boolean = true) : void
      {
         var i:int = 0;
         app.log("loadCurrentMessages");
         this.currentNodes = data;
         if(data != null && data.length > 0)
         {
            for(i = 0; i < data.length; )
            {
               loadCurrentMessage(data[i],sound);
               i++;
            }
         }
      }
      
      public function loadCurrentMessage(node:Object, sound:Boolean = true) : void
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
      
      private function onToastCountdownFinished(node:Object) : void
      {
         getNextNode(node);
      }
      
      private function onFiltereffectFinished(node:Object) : void
      {
         getNextNode(node);
      }
      
      private function startWriting(node:Object) : void
      {
         app.nodesModel.dispatchChatChange(this.chatType.id);
         decisionContainer.showWriting(chatKind,chatType,node);
      }
      
      private function onWritingFinished(evt:starling.events.Event) : void
      {
         var i:Number = NaN;
         if(evt.data.chat_type_id != chatType.id)
         {
            return;
         }
         app.log("onWritingFinished [" + chatType.id + "] " + evt.data.node_id);
         var node:Object = null;
         var allFinished:Boolean = true;
         try
         {
            if(currentNodes != null && currentNodes.length > 0)
            {
               for(i = 0; i <= currentNodes.length; )
               {
                  if(currentNodes[i].id == evt.data.node_id)
                  {
                     node = currentNodes[i];
                     break;
                  }
                  i++;
               }
            }
         }
         catch(e:Error)
         {
            node = null;
            return;
         }
         if(node == null)
         {
            node = app.nodesModel.getNodeById(evt.data.node_id);
         }
         if(node != null)
         {
            node.status = "finished";
            app.nodesModel.saveNode(node,{"status":"finished"});
            if(node.nodePayload.is_aborting != 1)
            {
               app.log("onWritingFinished node loadMessage " + evt.data.node_id);
               loadMessage(node);
            }
         }
         else
         {
            app.log("onWritingFinished node notfound #2 " + evt.data.node_id);
         }
         try
         {
            i = 0;
            while(i < currentNodes.length)
            {
               if(currentNodes[i].status != "finished")
               {
                  allFinished = false;
                  break;
               }
               i++;
            }
         }
         catch(e:Error)
         {
            app.log("onWritingFinished catch #2 " + JSON.stringify(e.message));
            node = null;
            allFinished = false;
         }
         chatContainer.scrollToEnd(true);
         if(allFinished && node != null)
         {
            app.log("onWritingFinished allFinished");
            getNextNode(node);
         }
      }
      
      private function addPhonecallEntry(node:Object) : void
      {
      }
      
      private function onOfferPastVideoChoice(success:Boolean) : void
      {
         var filename:String = null;
         if(success)
         {
            filename = currentNodes[0].nodePayload.filename;
            app.log("onOfferPastVideoChoice filename: " + filename);
            app.playVideo(filename,onOfferPastVideoClosed,false);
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
      
      public function loadMessage(node:Object, sound:Boolean = true) : void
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
      
      private function chapterNodeDeleteFinished(node:Object) : void
      {
         app.log("chapterNodeDeleteFinished " + node.id);
         getNextNode(node);
      }
      
      private function replaceNodeFinished(node:Object) : void
      {
         getNextNode(node);
      }
      
      private function refreshNodeEntryFinished(node:Object) : void
      {
         getNextNode(node);
      }
      
      private function showCodeInput(node:Object) : void
      {
         if(codeInput != null)
         {
            app.removeOverlay(codeInput);
         }
         codeInput = new CodeInput(node,codeInputFinished);
         app.addOverlay(codeInput);
         codeInput.show();
      }
      
      private function codeInputFinished(node:Object, value:String) : void
      {
         codeInput.hide();
         var variable:Object = app.variablesModel.getVariableByName("codeinput");
         if(variable != null)
         {
            variable.value = value;
            app.variablesModel.saveVariable(variable);
         }
         getNextNode(node);
      }
      
      private function onFlimmerpictureFinished(node:Object) : void
      {
         setTimeout(function():void
         {
            getNextNode(node);
         },50);
      }
      
      private function loadPicture(node:Object, cb:Function = null, cbOptions:Object = null) : void
      {
         var filename:String = null;
         var filename_preview:String = null;
         app.log("Chat loadPicture #1 " + node.clicks + " ; " + node.nodePayload.filename_clicked);
         if(node.clicks > 0 && node.nodePayload.filename_clicked != null && node.nodePayload.filename_clicked != "null" && node.nodePayload.filename_clicked != "")
         {
            if(node.nodePayload.filename_clicked_preview != null && node.nodePayload.filename_clicked_preview != "null" && node.nodePayload.filename_clicked_preview != "")
            {
               filename_preview = node.nodePayload.filename_clicked_preview;
            }
            else
            {
               filename_preview = node.nodePayload.filename_preview;
            }
            filename = node.nodePayload.filename_clicked;
         }
         else
         {
            filename_preview = node.nodePayload.filename_preview;
            filename = node.nodePayload.filename;
         }
         if(filename_preview != null && filename_preview != "")
         {
            filename = filename_preview;
         }
         app.loadPicture(filename,loadPictureFinished,{
            "cb":cb,
            "cbOptions":cbOptions
         });
      }
      
      private function loadPictureFinished(options:Object) : void
      {
         if(options != null && options.cb != null)
         {
            options.cb(options.cbOptions);
         }
      }
      
      private function setupPicture(options:Object) : void
      {
         var newSticker:Sticker = null;
         var newImage:Picture = null;
         if(options.node.nodePayload["type"] == "sticker")
         {
            newSticker = new Sticker(options.node,options.sound,options.showArrow);
            newSticker.gap = options.gap;
            if(options.node.status != "finished")
            {
               newSticker.addEventListener("pictureIsReady",onPictureReady);
            }
            this.chatContainer.addItem(newSticker);
         }
         else
         {
            newImage = new Picture(options.node,options.sound,options.showArrow);
            newImage.gap = options.gap;
            if(options.node.status != "finished")
            {
               newImage.addEventListener("pictureIsReady",onPictureReady);
            }
            else
            {
               newImage.addEventListener("pictureIsReady",onPictureReposition);
            }
            this.chatContainer.addItem(newImage);
            if(options.node.status === "finished")
            {
               loadPicture(options.node);
            }
         }
         chatContainer.scrollToEnd(false,app.settingsModel.isSkipDelayActive() ? 0 : 0.6);
      }
      
      public function setOnlineStatus() : void
      {
         var offline_text:String = null;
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
            offline_text = "";
            if(this.chatType.offline_text != null)
            {
               offline_text = app.langModel.getLang(this.chatType.offline_text).replace("%chat_type_name%",app.langModel.getLang(this.chatType.name));
            }
            if(headerAvatar != null)
            {
               this.headerAvatar.isOnline(false);
            }
            this.decisionContainer.isOnline(false,offline_text);
            if(this.currentOnlineStatus > -1 && this.currentOnlineStatus != this.chatType.online_status)
            {
               app.playSound("verlassen");
            }
         }
         this.currentOnlineStatus = this.chatType.online_status;
      }
      
      public function showFadeText(node:Object, returnToList:Boolean = true) : void
      {
         var fadeText:FadeText = new FadeText(node,returnToList);
         app.addOverlay(fadeText);
         fadeText.addEventListener("fadetextHasBeenHidden",onFadeTextHide);
      }
      
      private function onFadeTextHide(evt:starling.events.Event) : void
      {
         var fadeText:FadeText = FadeText(evt.currentTarget);
         var node:Object = evt.data.node;
         fadeText.removeEventListener("fadetextHasBeenHidden",onFadeTextHide);
         app.removeOverlay(fadeText);
         fadeText = null;
         if(!evt.data.bgload_cancelled)
         {
            app.backgroundLoader.startLoading();
            getNextNode(node);
            if(node.nodePayload.past_nodes_remove == 1)
            {
               this.onGoBack();
            }
         }
         else
         {
            this.onGoBack();
         }
      }
      
      private function onPhoneCallFinished(evt:starling.events.Event) : void
      {
         evt.target.removeEventListener("phonecallIsFinished",onPhoneCallFinished);
         getNextNode(evt.data.node);
      }
      
      private function onPictureReady(evt:starling.events.Event) : void
      {
         app.log("onPictureReady");
         evt.target.removeEventListener("pictureIsReady",onPictureReady);
         getNextNode(evt.data.node);
      }
      
      private function onPictureReposition(evt:starling.events.Event) : void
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
      
      private function checkChapter(node:Object) : void
      {
         var latestEntry:ChatEntry = null;
         var gap:int = 0;
         var newMessageEntry:NewMessage = null;
         if(Number(app.settingsModel.getSetting("current_chatkind")) > 0)
         {
            return;
         }
         if(latestChapterId != node.chapter_id)
         {
            latestChapterId = node.chapter_id;
            latestEntry = this.chatContainer.getLatestChatEntry();
            if(node.type != "decision" && (latestEntry == null || latestEntry.type != "dayentry"))
            {
               this.removeNewMessageEntries();
               gap = this.getCurrentGap("dayentry",node);
               newMessageEntry = new NewMessage();
               newMessageEntry.gap = gap;
               this.chatContainer.addItem(newMessageEntry);
            }
         }
      }
      
      private function removeNewMessageEntries() : void
      {
         var entry:ChatEntry = null;
         var i:int = 0;
         for(i = 0; i < this.chatContainer.scrollContent.numChildren; )
         {
            entry = ChatEntry(this.chatContainer.scrollContent.getChildAt(i));
            if(entry == null)
            {
               break;
            }
            if(entry.type == "dayentry")
            {
               this.chatContainer.removeItem(entry);
            }
            i++;
         }
      }
      
      private function getCurrentGap(nodeType:String, node:Object) : int
      {
         var gap:int = 8;
         if(!(nodeType != "delay" && nodeType != "media" && nodeType != "cancelwrite"))
         {
            return gap;
         }
         if(nodeType == "decision" && node.nodePayload["noanswer"] != null && node.nodePayload["noanswer"] == "1")
         {
            return gap;
         }
         if(nodeType == "textuser" && node.nodePayload["side"] == "right" && this.latestMeessageType == "decision")
         {
            return gap;
         }
         if(!this.latestMeessageNode || this.latestMeessageType == "dayentry" || this.latestMeessageType != nodeType || (this.chatType.is_groupchat != 1 || this.latestMeessageNode.nodePayload["chat_type_id"] != node.nodePayload["chat_type_id"]))
         {
            if(nodeType != "dayentry" || !this.latestMeessageNode || !this.chatType || this.chatType.is_groupchat != 1 || this.latestMeessageNode.nodePayload["chat_type_id"] == null || node.nodePayload["chat_type_id"] == null)
            {
               if(this.latestMeessageType != nodeType || this.latestMeessageNode != null && this.latestMeessageNode.nodePayload["chat_type_id"] != null && this.latestMeessageNode.nodePayload["chat_type_id"] != node.nodePayload["chat_type_id"])
               {
                  gap = 23;
               }
            }
            this.latestMeessageType = nodeType;
            this.latestMeessageNode = node;
         }
         return gap;
      }
      
      private function setBusy() : void
      {
         var currentDate:Date = new Date();
         var delay_busy:Number = Math.round(this.currentNodes[0].nodePayload.delay_busy) * 1000;
         var delay:Number = this.currentNodes[0].date_start + delay_busy;
         if(app.settingsModel.isSkipDelayActive())
         {
            delay_busy = 0;
            delay = 0;
         }
         if(delay_busy <= 20 || currentDate.time >= delay)
         {
            this.busyFinished();
         }
         else
         {
            if(this.busyTimer == null)
            {
               this.busyTimer = new Timer(delay_busy,1);
               this.busyTimer.addEventListener("timerComplete",busyFinished);
            }
            else
            {
               this.busyTimer.reset();
            }
            this.busyTimer.delay = delay_busy;
            this.busyTimer.start();
         }
      }
      
      private function busyFinished(evt:TimerEvent = null) : void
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
      
      private function onPopupClosed(result:Boolean) : void
      {
         getNextNode(this.currentNodes[0]);
      }
      
      private function onResolveDecisionFile(evt:starling.events.Event) : void
      {
         decisionContainer.removeEventListener("onDecisionResolved",onResolveDecisionFile);
         var node:Object = evt.data;
         this.decisionContainer.cleanupDecisionList(true);
         this.loadMessage(node);
      }
      
      private function onResolveDecision(evt:starling.events.Event) : void
      {
         decisionContainer.removeEventListener("onDecisionResolved",onResolveDecision);
         var node:Object = evt.data;
         this.decisionContainer.cleanupDecisionList(true);
         app.nodesModel.resolveDecision(node);
         node.status = "chosen";
         var gap:int = this.getCurrentGap("textuser",node);
         var showArrow:Boolean = true;
         if(gap == 8)
         {
            showArrow = false;
         }
         if(node.nodePayload.noanswer == null || node.nodePayload.noanswer == "0")
         {
            this.addUserMessage(node,true,showArrow,gap,true,true);
         }
         else
         {
            getNextNode(node);
         }
      }
      
      public function addUserMessage(node:Object, sound:Boolean = true, showArrow:Boolean = true, gap:int = 0, showDelay:Boolean = true, nextNode:Boolean = false) : void
      {
         var skipDelayActive:Boolean;
         var delay:Number;
         var newTextRight:ChatMessageRight;
         var nextNodeTypes:Array;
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
      
      private function updateContentHeight(evt:starling.events.Event = null) : void
      {
         var notificationHeight:Number = NaN;
         if(notificationwait != null)
         {
            notificationHeight = notificationwait.y + (notificationwait.height - notificationwait.getRealHeight());
            chatContainer.setHeight(notificationHeight - header.height + 13 * app.config.stageScaleY + chatContainer.y * -1);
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
      
      private function onShowTopButton(evt:starling.events.Event) : void
      {
         if(this.btn_top != null)
         {
            this.btn_top.show(true);
         }
      }
      
      private function onHideTopButton(evt:starling.events.Event) : void
      {
         if(this.btn_top != null)
         {
            this.btn_top.show(false);
         }
      }
      
      private function onScrollBottom(evt:starling.events.Event) : void
      {
         this.chatContainer.scrollToEnd(true);
      }
      
      private function onGoBack(evt:starling.events.Event = null) : void
      {
         app.log("Chat onGoBack");
         this.onGotBackFinished();
      }
      
      private function onGotBackFinished() : void
      {
         var tut:Object = null;
         app.log("backBtn.removeEventListe #2");
         backBtn.removeEventListener("backClicked",onGoBack);
         if(int(app.tutorialsModel.getStatusByKind("first_chapterend")) == 1)
         {
            tut = app.tutorialsModel.getTutorialByKind("first_chapterend");
            tut.status = 2;
            app.tutorialsModel.saveTutorial(tut,{"status":2});
            app.hideTutCircle();
         }
         app.playSound("click");
         app.addPage("ContainerPage");
         hide("right");
      }
      
      private function onGoToDetails(evt:starling.events.Event = null) : void
      {
         this.onGoToDetailsFinished();
      }
      
      private function onGoToDetailsFinished() : void
      {
         app.pushContactDetails(chatType);
      }
      
      private function onRemovedFromStage(event:starling.events.Event) : void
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

