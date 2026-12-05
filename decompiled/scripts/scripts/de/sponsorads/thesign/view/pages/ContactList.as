package de.sponsorads.thesign.view.pages
{
   import com.greensock.TweenLite;
   import de.sponsorads.thesign.view.components.ContactListEntry;
   import de.sponsorads.thesign.view.components.Notification;
   import de.sponsorads.thesign.view.components.NotificationBgload;
   import de.sponsorads.thesign.view.components.NotificationWait;
   import de.sponsorads.thesign.view.components.PageContent;
   import feathers.controls.ScrollBar;
   import feathers.controls.ScrollContainer;
   import starling.display.DisplayObject;
   import starling.display.Image;
   import starling.events.Event;
   
   public class ContactList extends Page implements IPage
   {
      
      public static const LISTENTRY_CLICKED:String = "listEntryClicked";
      
      public static const START_LIST_Y:Number = 40;
      
      private var content:PageContent;
      
      private var notification:Notification;
      
      private var notificationwait:NotificationWait;
      
      private var notificationBgload:NotificationBgload;
      
      private var scrollimage:Image;
      
      public var listContainer:ScrollContainer;
      
      private var maxHeight:Number = 0;
      
      private const LIST_REFRESH:int = 6;
      
      private var current_refresh_val:int = 0;
      
      public function ContactList()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         content = new PageContent();
         content.x = 0;
         content.y = 0;
         addChild(content);
         content.setBg("bg_clear",false,true);
         content.pageBg.setColor(0);
         content.y = -(18 * app.config.stageScaleY);
         notification = new Notification();
         notification.x = 0;
         notification.y = -22 * app.config.stageScaleY;
         content.addChild(notification);
         scrollimage = app.assets.getTextureAsImage("scrollbar");
         scrollimage.width = 7 * app.config.stageScaleX;
         scrollimage.height = 169 * app.config.stageScaleY;
         listContainer = new ScrollContainer();
         listContainer.isChildFocusEnabled = true;
         listContainer.decelerationRate = 0.99;
         listContainer.hasElasticEdges = true;
         listContainer.minimumDragDistance = 0.34;
         listContainer.minimumPageThrowVelocity = 3;
         listContainer.throwElasticity = 0.05;
         listContainer.width = app.config.stageWidth - 3;
         listContainer.x = 0;
         listContainer.y = -22 * app.config.stageScaleY + (notification.y + notification.height);
         listContainer.horizontalScrollPolicy = "off";
         listContainer.verticalScrollPolicy = "on";
         listContainer.verticalScrollBarFactory = function():ScrollBar
         {
            var scrollBar:ScrollBar = new ScrollBar();
            scrollBar.direction = "vertical";
            scrollBar.trackLayoutMode = "single";
            scrollBar.thumbProperties.defaultSkin = scrollimage;
            scrollBar.thumbProperties.downSkin = scrollimage;
            scrollBar.thumbProperties.height = scrollimage.height;
            return scrollBar;
         };
         content.addChild(listContainer);
         app.gamecategoriesModel.addEventListener("categoryActivated",onCategoryActivated);
         app.gamecategoriesModel.addEventListener("categoryFinished",onCategoryFinished);
         app.addEventListener("bgloadIsNeeded",onBgloadNeeded);
         setupContactList();
         this.visible = false;
      }
      
      private function onBgloadNeeded(evt:Event = null) : void
      {
         var day:int = 0;
         var filesToLoad:Array = null;
         var currentNode:Object = null;
         if(notificationBgload != null && contains(notificationBgload))
         {
            content.removeChild(notificationBgload);
            notificationBgload.removeEventListener("notificationBgloadClicked",onBgloadNotificationClicked);
            notificationBgload = null;
         }
         if(evt != null && evt.data != null && evt.data.day != null)
         {
            day = int(evt.data.day);
         }
         else
         {
            currentNode = app.nodesModel.getLatestNodeBySort();
            if(currentNode != null && currentNode.nodePayload["next_day"])
            {
               day = int(currentNode.nodePayload["next_day"]);
            }
            else
            {
               day = int(app.settingsModel.getSetting("current_day"));
            }
         }
         filesToLoad = app.backgroundloadsModel.getUnfinishedFilesUntilDay(day);
         if(filesToLoad.length > 0)
         {
            notificationBgload = new NotificationBgload(day);
            notificationBgload.x = 0;
            content.addChild(notificationBgload);
            notificationBgload.addEventListener("notificationBgloadClicked",onBgloadNotificationClicked);
            notificationBgload.y = listContainer.y + listContainer.height;
         }
         updateContentHeight();
      }
      
      private function onBgloadNotificationClicked(evt:Event) : void
      {
         app.restartBgload(evt.data.day);
      }
      
      private function onCategoryActivated(evt:Event) : void
      {
         updateNotificationwait();
      }
      
      private function onCategoryFinished(evt:Event) : void
      {
         updateNotificationwait();
      }
      
      public function updateNotificationwait() : void
      {
         if(app.gamecategoriesModel.getActiveCategory() != null && notificationwait == null)
         {
            notificationwait = new NotificationWait();
            notificationwait.x = 0;
            content.addChild(notificationwait);
            notificationwait.y = listContainer.y + listContainer.height;
         }
         else if(app.gamecategoriesModel.getActiveCategory() == null && notificationwait != null && content.contains(notificationwait))
         {
            content.removeChild(notificationwait);
            notificationwait = null;
            this.updateContentHeight();
         }
      }
      
      private function onChatChange(evt:Event) : void
      {
         var listEntry:ContactListEntry = null;
         var chat_type_id:Number = Number(evt.data.chat_type_id);
         var numChildren:int = listContainer.numChildren;
         var i:int = 0;
         while(i < numChildren)
         {
            listEntry = ContactListEntry(listContainer.getChildAt(i));
            if(listEntry.chatType.id == chat_type_id)
            {
               listEntry.updateState();
               break;
            }
            i++;
         }
      }
      
      override public function show(animation:String = "none") : void
      {
         var listEntry:ContactListEntry = null;
         updateNotificationwait();
         this.onBgloadNeeded();
         updateContentHeight();
         notification.addEventListener("notificationSizeChanged",updateContentHeight);
         listContainer.addEventListener("enterFrame",onScrolling);
         listContainer.addEventListener("scrollComplete",onScrollComplete);
         app.nodesModel.addEventListener("chatHasBeenChanged",onChatChange);
         var numChildren:int = listContainer.numChildren;
         var i:int = 0;
         while(i < numChildren)
         {
            listEntry = ContactListEntry(listContainer.getChildAt(i));
            listEntry.addEventListener("contactListEntryClicked",onListEntryClicked);
            i++;
         }
         this.refreshList();
         listContainer.scrollToPosition(0,0,0);
         this.visible = true;
      }
      
      override public function hide(direction:String = "none") : void
      {
         var listEntry:ContactListEntry = null;
         listContainer.removeEventListener("enterFrame",onScrolling);
         listContainer.removeEventListener("scrollComplete",onScrollComplete);
         this.visible = false;
         var numChildren:int = listContainer.numChildren;
         var i:int = 0;
         while(i < numChildren)
         {
            listEntry = ContactListEntry(listContainer.getChildAt(i));
            listEntry.removeEventListener("contactListEntryClicked",onListEntryClicked);
            i++;
         }
      }
      
      private function onScrollComplete(evt:Event) : void
      {
         if(!this.scrollimage.visible)
         {
            this.scrollimage.alpha = 0;
            this.scrollimage.visible = true;
            TweenLite.to(this.scrollimage,0,{
               "delay":0.2,
               "alpha":1
            });
         }
         this.refreshList();
      }
      
      private function onScrolling(evt:Event) : void
      {
         if(!listContainer.isScrolling)
         {
            return;
         }
         this.current_refresh_val++;
         if(this.current_refresh_val < 6)
         {
            return;
         }
         this.refreshList();
      }
      
      public function refreshList() : void
      {
         var cachePosLimitObj:Number = NaN;
         var obj:DisplayObject = null;
         listContainer.validate();
         this.current_refresh_val = 0;
         var cachePosLimit:Number = listContainer.verticalScrollPosition + listContainer.height;
         var numChildren:int = listContainer.numChildren;
         var i:int = 0;
         while(i < numChildren)
         {
            obj = listContainer.getChildAt(i);
            cachePosLimitObj = obj.y + obj.height;
            if(obj.visible == true && (obj.y > cachePosLimit || cachePosLimitObj < listContainer.verticalScrollPosition))
            {
               ContactListEntry(obj).hide();
            }
            else if(obj.visible == false && cachePosLimitObj >= listContainer.verticalScrollPosition && obj.y <= cachePosLimit)
            {
               ContactListEntry(obj).show();
            }
            i++;
         }
      }
      
      public function startShakeAnimation() : void
      {
         var obj:DisplayObject = null;
         var numChildren:int = listContainer.numChildren;
         var i:int = 0;
         while(i < numChildren)
         {
            obj = listContainer.getChildAt(i);
            ContactListEntry(obj).startShake();
            i++;
         }
      }
      
      public function stopShakeAnimation() : void
      {
         var obj:DisplayObject = null;
         var numChildren:int = listContainer.numChildren;
         var i:int = 0;
         while(i < numChildren)
         {
            obj = listContainer.getChildAt(i);
            ContactListEntry(obj).stopShake();
            i++;
         }
      }
      
      private function updateContentHeight(evt:Event = null) : void
      {
         content.y = 0;
         listContainer.y = notification.y + notification.height - 19 * app.config.stageScaleY;
         listContainer.height = this.maxHeight - listContainer.y;
         if(notificationwait != null)
         {
            listContainer.height -= notificationwait.getRealHeight();
            notificationwait.y = listContainer.y + listContainer.height - (notificationwait.height - notificationwait.getRealHeight());
         }
         else if(notificationBgload != null)
         {
            listContainer.height -= notificationBgload.height;
            notificationBgload.y = listContainer.y + listContainer.height;
         }
         listContainer.validate();
      }
      
      public function setMaxHeight(height:Number) : void
      {
         this.maxHeight = height;
         this.updateContentHeight();
      }
      
      public function reload() : void
      {
         while(listContainer.numChildren > 0)
         {
            listContainer.removeChildAt(0);
         }
         setupContactList();
      }
      
      private function setupContactList() : void
      {
         var activeEntry:ContactListEntry = null;
         var listEntry:ContactListEntry = null;
         var i:Number = NaN;
         var availableChatTypes:Array = app.chatTypesModel.getAvailableChatTypes();
         var activeChatType:Object = app.chatTypesModel.getActiveChatType();
         var y:Number = 40 * app.config.stageScaleY;
         for(i = 0; i < availableChatTypes.length; )
         {
            listEntry = new ContactListEntry(availableChatTypes[i]);
            listEntry.x = 0;
            listEntry.y = y;
            listEntry.addEventListener("contactListEntryClicked",onListEntryClicked);
            listContainer.addChild(listEntry);
            y += listEntry.height;
            if(activeChatType != null && activeChatType.id == availableChatTypes[i].id)
            {
               activeEntry = listEntry;
            }
            i++;
         }
         if(activeEntry != null)
         {
            this.putEntryOnTop(activeEntry);
         }
         TweenLite.to(this,0,{
            "delay":0.01,
            "onComplete":this.refreshList
         });
         app.chatTypesModel.addEventListener("chatTypeNowAvailable",addNewChatType);
         app.chatTypesModel.addEventListener("chatTypeNowActive",setChatTypeActive);
         app.chatTypesModel.addEventListener("chatTypeHasBeenChanged",setChatTypeActive);
         app.chatTypesModel.addEventListener("chatTypesReset",onChatTypesReset);
         app.nodesModel.addEventListener("dayHasBeenSubstracted",updateEntryDates);
      }
      
      private function onChatTypesReset(evt:Event) : void
      {
         if(listContainer.numChildren > 0)
         {
            listContainer.removeChildren(0,listContainer.numChildren - 1);
            listContainer.invalidate();
            listContainer.validate();
         }
      }
      
      private function updateEntryDates(evt:Event = null) : void
      {
         var listEntry:ContactListEntry = null;
         var i:int = 0;
         for(i = 0; i < listContainer.numChildren; )
         {
            listEntry = ContactListEntry(listContainer.getChildAt(i));
            listEntry.setLatestMessage();
            i++;
         }
      }
      
      private function addNewChatType(evt:Event) : void
      {
         var newChatType:Object = evt.data;
         if(newChatType.chatlist_show == 0)
         {
            return;
         }
         var listEntry:ContactListEntry = new ContactListEntry(newChatType);
         listEntry.x = 0;
         listEntry.addEventListener("contactListEntryClicked",onListEntryClicked);
         putEntryOnTop(listEntry);
      }
      
      private function setChatTypeActive(evt:Event) : void
      {
         var listEntry:ContactListEntry = null;
         var i:int = 0;
         var activeChatType:Object = evt.data;
         if(activeChatType != null)
         {
         }
         for(i = 0; i < listContainer.numChildren; )
         {
            listEntry = ContactListEntry(listContainer.getChildAt(i));
            listEntry.updateState();
            if(activeChatType != null && activeChatType.online_status_list == 1 && activeChatType.id == listEntry.chatType.id)
            {
               putEntryOnTop(listEntry);
            }
            i++;
         }
      }
      
      private function onBottomButtonClicked(evt:Event) : void
      {
         hide();
      }
      
      private function onListEntryClicked(evt:Event) : void
      {
         if(listContainer.isScrolling)
         {
            return;
         }
         stopShakeAnimation();
         app.playSound("click");
         var entry:ContactListEntry = ContactListEntry(evt.currentTarget);
         entry.removeEventListener("contactListEntryClicked",onListEntryClicked);
         dispatchEventWith("listEntryClicked",false,entry.chatType);
      }
      
      private function putEntryOnTop(entry:ContactListEntry) : void
      {
         var listEntry:ContactListEntry = null;
         var i:int = 0;
         var y:Number = 40;
         if(listContainer.contains(entry))
         {
            listContainer.setChildIndex(entry,0);
         }
         else
         {
            listContainer.addChildAt(entry,0);
         }
         entry.y = y;
         y += entry.height;
         var currentSort:int = 1;
         if(entry.chatType.sort != 0)
         {
            app.db.exec("UPDATE chat_types SET sort = 0 WHERE id = " + entry.chatType.id);
         }
         for(i = 0; i < listContainer.numChildren; )
         {
            listEntry = ContactListEntry(listContainer.getChildAt(i));
            if(listEntry.chatType.id != entry.chatType.id)
            {
               if(listEntry.chatType.sort != currentSort)
               {
                  app.db.exec("UPDATE chat_types SET sort = " + currentSort + " WHERE id = " + listEntry.chatType.id);
               }
               listEntry.y = y;
               y += listEntry.height;
               currentSort++;
            }
            i++;
         }
         this.refreshList();
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         app.gamecategoriesModel.removeEventListener("categoryActivated",onCategoryActivated);
         app.gamecategoriesModel.removeEventListener("categoryFinished",onCategoryFinished);
         app.chatTypesModel.removeEventListener("chatTypeNowAvailable",addNewChatType);
         app.chatTypesModel.removeEventListener("chatTypeNowActive",setChatTypeActive);
         app.chatTypesModel.removeEventListener("chatTypeHasBeenChanged",setChatTypeActive);
         app.chatTypesModel.removeEventListener("chatTypesReset",onChatTypesReset);
         app.nodesModel.removeEventListener("dayHasBeenSubstracted",updateEntryDates);
         app.removeEventListener("bgloadIsNeeded",onBgloadNeeded);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

