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
      
      private function onAddedToStage(param1:Event) : void
      {
         var event:Event = param1;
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
            var _loc1_:ScrollBar = new ScrollBar();
            _loc1_.direction = "vertical";
            _loc1_.trackLayoutMode = "single";
            _loc1_.thumbProperties.defaultSkin = scrollimage;
            _loc1_.thumbProperties.downSkin = scrollimage;
            _loc1_.thumbProperties.height = scrollimage.height;
            return _loc1_;
         };
         content.addChild(listContainer);
         app.gamecategoriesModel.addEventListener("categoryActivated",onCategoryActivated);
         app.gamecategoriesModel.addEventListener("categoryFinished",onCategoryFinished);
         app.addEventListener("bgloadIsNeeded",onBgloadNeeded);
         setupContactList();
         this.visible = false;
      }
      
      private function onBgloadNeeded(param1:Event = null) : void
      {
         var _loc4_:int = 0;
         var _loc2_:Array = null;
         var _loc3_:Object = null;
         if(notificationBgload != null && contains(notificationBgload))
         {
            content.removeChild(notificationBgload);
            notificationBgload.removeEventListener("notificationBgloadClicked",onBgloadNotificationClicked);
            notificationBgload = null;
         }
         if(param1 != null && param1.data != null && param1.data.day != null)
         {
            _loc4_ = int(param1.data.day);
         }
         else
         {
            _loc3_ = app.nodesModel.getLatestNodeBySort();
            if(_loc3_ != null && _loc3_.nodePayload["next_day"])
            {
               _loc4_ = int(_loc3_.nodePayload["next_day"]);
            }
            else
            {
               _loc4_ = int(app.settingsModel.getSetting("current_day"));
            }
         }
         _loc2_ = app.backgroundloadsModel.getUnfinishedFilesUntilDay(_loc4_);
         if(_loc2_.length > 0)
         {
            notificationBgload = new NotificationBgload(_loc4_);
            notificationBgload.x = 0;
            content.addChild(notificationBgload);
            notificationBgload.addEventListener("notificationBgloadClicked",onBgloadNotificationClicked);
            notificationBgload.y = listContainer.y + listContainer.height;
         }
         updateContentHeight();
      }
      
      private function onBgloadNotificationClicked(param1:Event) : void
      {
         app.restartBgload(param1.data.day);
      }
      
      private function onCategoryActivated(param1:Event) : void
      {
         updateNotificationwait();
      }
      
      private function onCategoryFinished(param1:Event) : void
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
      
      private function onChatChange(param1:Event) : void
      {
         var _loc5_:ContactListEntry = null;
         var _loc2_:Number = Number(param1.data.chat_type_id);
         var _loc3_:int = listContainer.numChildren;
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            _loc5_ = ContactListEntry(listContainer.getChildAt(_loc4_));
            if(_loc5_.chatType.id == _loc2_)
            {
               _loc5_.updateState();
               break;
            }
            _loc4_++;
         }
      }
      
      override public function show(param1:String = "none") : void
      {
         var _loc4_:ContactListEntry = null;
         updateNotificationwait();
         this.onBgloadNeeded();
         updateContentHeight();
         notification.addEventListener("notificationSizeChanged",updateContentHeight);
         listContainer.addEventListener("enterFrame",onScrolling);
         listContainer.addEventListener("scrollComplete",onScrollComplete);
         app.nodesModel.addEventListener("chatHasBeenChanged",onChatChange);
         var _loc2_:int = listContainer.numChildren;
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = ContactListEntry(listContainer.getChildAt(_loc3_));
            _loc4_.addEventListener("contactListEntryClicked",onListEntryClicked);
            _loc3_++;
         }
         this.refreshList();
         listContainer.scrollToPosition(0,0,0);
         this.visible = true;
      }
      
      override public function hide(param1:String = "none") : void
      {
         var _loc4_:ContactListEntry = null;
         listContainer.removeEventListener("enterFrame",onScrolling);
         listContainer.removeEventListener("scrollComplete",onScrollComplete);
         this.visible = false;
         var _loc2_:int = listContainer.numChildren;
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc4_ = ContactListEntry(listContainer.getChildAt(_loc3_));
            _loc4_.removeEventListener("contactListEntryClicked",onListEntryClicked);
            _loc3_++;
         }
      }
      
      private function onScrollComplete(param1:Event) : void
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
      
      private function onScrolling(param1:Event) : void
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
         var _loc5_:Number = NaN;
         var _loc1_:DisplayObject = null;
         listContainer.validate();
         this.current_refresh_val = 0;
         var _loc2_:Number = listContainer.verticalScrollPosition + listContainer.height;
         var _loc3_:int = listContainer.numChildren;
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            _loc1_ = listContainer.getChildAt(_loc4_);
            _loc5_ = _loc1_.y + _loc1_.height;
            if(_loc1_.visible == true && (_loc1_.y > _loc2_ || _loc5_ < listContainer.verticalScrollPosition))
            {
               ContactListEntry(_loc1_).hide();
            }
            else if(_loc1_.visible == false && _loc5_ >= listContainer.verticalScrollPosition && _loc1_.y <= _loc2_)
            {
               ContactListEntry(_loc1_).show();
            }
            _loc4_++;
         }
      }
      
      public function startShakeAnimation() : void
      {
         var _loc1_:DisplayObject = null;
         var _loc2_:int = listContainer.numChildren;
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc1_ = listContainer.getChildAt(_loc3_);
            ContactListEntry(_loc1_).startShake();
            _loc3_++;
         }
      }
      
      public function stopShakeAnimation() : void
      {
         var _loc1_:DisplayObject = null;
         var _loc2_:int = listContainer.numChildren;
         var _loc3_:int = 0;
         while(_loc3_ < _loc2_)
         {
            _loc1_ = listContainer.getChildAt(_loc3_);
            ContactListEntry(_loc1_).stopShake();
            _loc3_++;
         }
      }
      
      private function updateContentHeight(param1:Event = null) : void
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
      
      public function setMaxHeight(param1:Number) : void
      {
         this.maxHeight = param1;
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
         var _loc2_:ContactListEntry = null;
         var _loc6_:ContactListEntry = null;
         var _loc4_:Number = NaN;
         var _loc1_:Array = app.chatTypesModel.getAvailableChatTypes();
         var _loc5_:Object = app.chatTypesModel.getActiveChatType();
         var _loc3_:Number = 40 * app.config.stageScaleY;
         _loc4_ = 0;
         while(_loc4_ < _loc1_.length)
         {
            _loc6_ = new ContactListEntry(_loc1_[_loc4_]);
            _loc6_.x = 0;
            _loc6_.y = _loc3_;
            _loc6_.addEventListener("contactListEntryClicked",onListEntryClicked);
            listContainer.addChild(_loc6_);
            _loc3_ += _loc6_.height;
            if(_loc5_ != null && _loc5_.id == _loc1_[_loc4_].id)
            {
               _loc2_ = _loc6_;
            }
            _loc4_++;
         }
         if(_loc2_ != null)
         {
            this.putEntryOnTop(_loc2_);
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
      
      private function onChatTypesReset(param1:Event) : void
      {
         if(listContainer.numChildren > 0)
         {
            listContainer.removeChildren(0,listContainer.numChildren - 1);
            listContainer.invalidate();
            listContainer.validate();
         }
      }
      
      private function updateEntryDates(param1:Event = null) : void
      {
         var _loc3_:ContactListEntry = null;
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < listContainer.numChildren)
         {
            _loc3_ = ContactListEntry(listContainer.getChildAt(_loc2_));
            _loc3_.setLatestMessage();
            _loc2_++;
         }
      }
      
      private function addNewChatType(param1:Event) : void
      {
         var _loc2_:Object = param1.data;
         if(_loc2_.chatlist_show == 0)
         {
            return;
         }
         var _loc3_:ContactListEntry = new ContactListEntry(_loc2_);
         _loc3_.x = 0;
         _loc3_.addEventListener("contactListEntryClicked",onListEntryClicked);
         putEntryOnTop(_loc3_);
      }
      
      private function setChatTypeActive(param1:Event) : void
      {
         var _loc4_:ContactListEntry = null;
         var _loc2_:int = 0;
         var _loc3_:Object = param1.data;
         if(_loc3_ != null)
         {
         }
         _loc2_ = 0;
         while(_loc2_ < listContainer.numChildren)
         {
            _loc4_ = ContactListEntry(listContainer.getChildAt(_loc2_));
            _loc4_.updateState();
            if(_loc3_ != null && _loc3_.online_status_list == 1 && _loc3_.id == _loc4_.chatType.id)
            {
               putEntryOnTop(_loc4_);
            }
            _loc2_++;
         }
      }
      
      private function onBottomButtonClicked(param1:Event) : void
      {
         hide();
      }
      
      private function onListEntryClicked(param1:Event) : void
      {
         if(listContainer.isScrolling)
         {
            return;
         }
         stopShakeAnimation();
         app.playSound("click");
         var _loc2_:ContactListEntry = ContactListEntry(param1.currentTarget);
         _loc2_.removeEventListener("contactListEntryClicked",onListEntryClicked);
         dispatchEventWith("listEntryClicked",false,_loc2_.chatType);
      }
      
      private function putEntryOnTop(param1:ContactListEntry) : void
      {
         var _loc5_:ContactListEntry = null;
         var _loc4_:int = 0;
         var _loc3_:Number = 40;
         if(listContainer.contains(param1))
         {
            listContainer.setChildIndex(param1,0);
         }
         else
         {
            listContainer.addChildAt(param1,0);
         }
         param1.y = _loc3_;
         _loc3_ += param1.height;
         var _loc2_:int = 1;
         if(param1.chatType.sort != 0)
         {
            app.db.exec("UPDATE chat_types SET sort = 0 WHERE id = " + param1.chatType.id);
         }
         _loc4_ = 0;
         while(_loc4_ < listContainer.numChildren)
         {
            _loc5_ = ContactListEntry(listContainer.getChildAt(_loc4_));
            if(_loc5_.chatType.id != param1.chatType.id)
            {
               if(_loc5_.chatType.sort != _loc2_)
               {
                  app.db.exec("UPDATE chat_types SET sort = " + _loc2_ + " WHERE id = " + _loc5_.chatType.id);
               }
               _loc5_.y = _loc3_;
               _loc3_ += _loc5_.height;
               _loc2_++;
            }
            _loc4_++;
         }
         this.refreshList();
      }
      
      private function onRemovedFromStage(param1:Event) : void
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

