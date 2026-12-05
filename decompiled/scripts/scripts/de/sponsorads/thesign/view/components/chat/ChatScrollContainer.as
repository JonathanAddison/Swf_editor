package de.sponsorads.thesign.view.components.chat
{
   import com.greensock.TweenLite;
   import de.sponsorads.thesign.view.MainView;
   import de.sponsorads.thesign.view.components.chat.entries.ChatDescription;
   import de.sponsorads.thesign.view.components.chat.entries.ChatEntry;
   import de.sponsorads.thesign.view.components.chat.entries.EmptySpace;
   import de.sponsorads.thesign.view.components.chat.entries.IChatEntry;
   import feathers.controls.ScrollBar;
   import feathers.controls.ScrollContainer;
   import starling.display.DisplayObject;
   import starling.display.Image;
   import starling.events.Event;
   
   public class ChatScrollContainer extends MainView
   {
      
      public static const SHOW_TOPBUTTON:String = "showTopButton";
      
      public static const HIDE_TOPBUTTON:String = "hideTopButton";
      
      private static const EMPTY_HEIGHT_MIN:Number = 30;
      
      private static const EMPTY_HEIGHT_MAX:Number = 80;
      
      public static const SCROLL_SPEED:Number = 0.6;
      
      public var isReady:Boolean = false;
      
      private const LIST_REFRESH:int = 6;
      
      private var max_height:Number = 0;
      
      private var current_refresh_val:int = 0;
      
      private var chatType:Object;
      
      private var scrollimage:Image;
      
      public var scrollContent:ScrollContainer;
      
      private var emptySpace:EmptySpace;
      
      public var chatDesc:ChatDescription;
      
      private var secureDesc:SecureDesc;
      
      private var latestEntry:ChatEntry;
      
      public function ChatScrollContainer(chatType:Object)
      {
         super();
         this.chatType = chatType;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
         init();
      }
      
      private function init() : void
      {
         scrollimage = app.assets.getTextureAsImage("scrollbar");
         scrollimage.width = 7 * app.config.stageScaleX;
         scrollimage.height = 169;
         scrollContent = new ScrollContainer();
         scrollContent.isChildFocusEnabled = true;
         scrollContent.decelerationRate = 0.99;
         scrollContent.hasElasticEdges = true;
         scrollContent.minimumDragDistance = 0.34;
         scrollContent.minimumPageThrowVelocity = 3;
         scrollContent.throwElasticity = 0.05;
         scrollContent.width = app.config.stageWidth;
         scrollContent.height = 1;
         scrollContent.x = 0;
         scrollContent.y = 0;
         scrollContent.horizontalScrollPolicy = "off";
         scrollContent.verticalScrollPolicy = "on";
         scrollContent.verticalScrollBarFactory = function():ScrollBar
         {
            var scrollBar:ScrollBar = new ScrollBar();
            scrollBar.direction = "vertical";
            scrollBar.trackLayoutMode = "single";
            scrollBar.thumbProperties.defaultSkin = scrollimage;
            scrollBar.thumbProperties.downSkin = scrollimage;
            scrollBar.thumbProperties.height = scrollimage.height;
            return scrollBar;
         };
         scrollContent.addEventListener("enterFrame",onScrolling);
         scrollContent.addEventListener("scrollComplete",onScrollComplete);
         this.addChild(scrollContent);
      }
      
      public function getLatestChatEntry() : ChatEntry
      {
         var i:int = 0;
         var child:ChatEntry = null;
         if(this.scrollContent.numChildren == 0)
         {
            return null;
         }
         for(i = this.scrollContent.numChildren - 1; i >= 0; )
         {
            child = ChatEntry(this.scrollContent.getChildAt(i));
            if(child.type != "emptyspace" && child.type != "description")
            {
               return child;
            }
            i--;
         }
         return null;
      }
      
      public function setHeight(newHeight:Number) : void
      {
         max_height = newHeight;
         if(scrollContent.height != max_height)
         {
            this.updateContentPositionStart(false);
         }
      }
      
      public function showSecureDesc() : void
      {
         if(secureDesc == null)
         {
            secureDesc = new SecureDesc();
            this.addChild(secureDesc);
            secureDesc.alignPivot("left","center");
            secureDesc.x = 0;
            secureDesc.y = app.config.stageHeight * 0.3;
         }
         secureDesc.visible = true;
         chatDesc.visible = false;
      }
      
      public function hideSecureDesc() : void
      {
         if(secureDesc != null)
         {
            secureDesc.visible = false;
         }
         chatDesc.visible = true;
      }
      
      private function updateContentPositionStart(animated:Boolean = true) : void
      {
         scrollContent.height = Math.min(max_height,this.emptySpace.y + this.emptySpace.height);
         var newY:Number = Math.max(0,Math.min(max_height * 0.9,max_height - scrollContent.height));
         if(newY != scrollContent.y)
         {
            TweenLite.killTweensOf(scrollContent);
            if(animated)
            {
               TweenLite.to(scrollContent,0.6,{
                  "y":newY,
                  "onUpdate":updateContentPosition,
                  "onComplete":onUpdateContentPositionFinish
               });
            }
            else
            {
               scrollContent.y = newY;
               updateContentPosition();
               onUpdateContentPositionFinish();
            }
         }
      }
      
      private function updateContentPosition() : void
      {
         if(scrollContent.y > 0)
         {
            scrollContent.verticalScrollPolicy = "off";
            scrollContent.hasElasticEdges = false;
         }
         else
         {
            scrollContent.verticalScrollPolicy = "on";
            scrollContent.hasElasticEdges = true;
         }
      }
      
      private function onUpdateContentPositionFinish() : void
      {
         this.refreshList();
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         this.chatDesc = new ChatDescription(this.chatType);
         this.chatDesc.y = 0;
         this.scrollContent.addChild(this.chatDesc);
         this.emptySpace = new EmptySpace(1,30);
         this.emptySpace.y = this.chatDesc.y + this.chatDesc.height;
         this.scrollContent.addChild(this.emptySpace);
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
         refreshList();
      }
      
      private function onScrolling(evt:Event) : void
      {
         if(!scrollContent.isScrolling || !this.isReady)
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
      
      public function replaceNode(replacedNode:Object, replacedObj:ChatEntry, replacingNode:Object, cb:Function) : void
      {
         var obj:ChatEntry = null;
         app.log("replaceNode " + replacedNode.id);
         var numChildren:int = scrollContent.numChildren;
         var i:int = 0;
         var found:Boolean = false;
         while(i < numChildren)
         {
            obj = ChatEntry(scrollContent.getChildAt(i));
            if(obj.node != null && obj.node.id == replacedNode.id)
            {
               app.log(obj.node.id + " == " + replacedNode.id);
               app.log("replaceNode " + replacedNode.id + ". Found!");
               scrollContent.removeChild(obj);
               if(replacedObj != null)
               {
                  app.log("replaceNode. Adding replacedObj");
                  scrollContent.addChildAt(replacedObj,i);
               }
               repositionItems();
               found = true;
               break;
            }
            i++;
         }
         if(Boolean(cb))
         {
            TweenLite.to(this,0,{
               "delay":0.1,
               "onComplete":cb,
               "onCompleteParams":[replacingNode]
            });
         }
         if(!found)
         {
            app.log("replaceNode " + replacedNode.id + ". NOT found!");
         }
      }
      
      public function refreshNodeEntry(node:Object) : void
      {
         var obj:IChatEntry = null;
         app.log("refreshNodeEntry " + node.id);
         var numChildren:int = scrollContent.numChildren;
         var i:int = 0;
         while(i < numChildren)
         {
            obj = IChatEntry(scrollContent.getChildAt(i));
            if(obj.node != null && obj.node.id == node.id)
            {
               app.log(obj.node.id + " == " + node.id);
               app.log("refreshNodeEntry " + node.id + ". Found!");
               obj.refreshContent();
               this.repositionItems();
               return;
            }
            i++;
         }
         app.log("refreshNodeEntry " + node.id + ". NOT found!");
      }
      
      public function refreshList() : void
      {
         var cachePosLimitObj:Number = NaN;
         var obj:DisplayObject = null;
         scrollContent.validate();
         this.current_refresh_val = 0;
         if(this.scrollContent.maxVerticalScrollPosition - this.scrollContent.verticalScrollPosition > scrollContent.height)
         {
            this.dispatchEventWith("showTopButton");
         }
         else
         {
            this.dispatchEventWith("hideTopButton");
         }
         var cachePosLimit:Number = scrollContent.verticalScrollPosition + scrollContent.height;
         var numChildren:int = scrollContent.numChildren;
         var i:int = 0;
         while(i < numChildren)
         {
            obj = scrollContent.getChildAt(i);
            cachePosLimitObj = obj.y + obj.height;
            if(obj.visible == true && (obj.y > cachePosLimit || cachePosLimitObj < scrollContent.verticalScrollPosition))
            {
               IChatEntry(obj).hide();
            }
            else if(obj.visible == false && cachePosLimitObj >= scrollContent.verticalScrollPosition && obj.y <= cachePosLimit)
            {
               IChatEntry(obj).show();
            }
            i++;
         }
      }
      
      public function removeItemByNodeId(node_id:int) : void
      {
         var numChildren:int = scrollContent.numChildren;
         var i:int = 0;
         var obj:ChatEntry = null;
         while(i < numChildren)
         {
            obj = ChatEntry(scrollContent.getChildAt(i));
            if(obj.node != null && obj.node.id == node_id)
            {
               break;
            }
            i++;
         }
         if(obj != null)
         {
            removeItem(obj);
         }
      }
      
      public function fixPositions() : void
      {
         var obj:ChatEntry = null;
         var y:int = 0;
         var numChildren:int = scrollContent.numChildren;
         var i:int = 0;
         while(i < numChildren)
         {
            obj = ChatEntry(scrollContent.getChildAt(i));
            y += obj.gap * app.config.stageScaleY;
            obj.y = y;
            y += obj.height;
            i++;
         }
         scrollContent.invalidate();
         scrollToEnd(true);
      }
      
      public function addItem(item:ChatEntry) : void
      {
         if(scrollContent == null)
         {
            return;
         }
         var y:int = 0;
         if(this.latestEntry)
         {
            y = this.latestEntry.y;
         }
         else if(this.emptySpace)
         {
            y = this.emptySpace.y;
         }
         item.y = y;
         if(!this.latestEntry)
         {
            item.y += item.gap * app.config.stageScaleY;
         }
         else if(this.latestEntry.type == "messageuser" || this.latestEntry.type == "messagestatus")
         {
            item.y += this.latestEntry.height + item.gap * app.config.stageScaleY;
         }
         scrollContent.addChild(item);
         var newEmptyY:Number = item.y + item.height;
         if(this.emptySpace.y < newEmptyY)
         {
            this.emptySpace.y = newEmptyY;
         }
         if(this.scrollContent.contains(this.emptySpace))
         {
            this.scrollContent.swapChildren(this.emptySpace,item);
         }
         else
         {
            this.scrollContent.addChild(this.emptySpace);
         }
         if(item.type == "decision" || item.type == "messageuser" || item.type == "messagestatus")
         {
            this.emptySpace.height = 7 * app.config.stageScaleY;
            this.latestEntry = item;
         }
         else if(this.latestEntry != null)
         {
            this.emptySpace.height = 20 * app.config.stageScaleY;
            this.latestEntry = null;
         }
         scrollContent.validate();
         this.updateContentPositionStart();
         this.refreshList();
      }
      
      public function removeItem(item:ChatEntry) : void
      {
         if(!scrollContent.contains(item))
         {
            return;
         }
         scrollContent.removeChild(item);
         repositionItems();
      }
      
      public function popItem() : void
      {
         scrollContent.removeChildAt(scrollContent.numChildren - 1);
      }
      
      public function popAllItems() : void
      {
         var child:ChatEntry = null;
         if(scrollContent == null || scrollContent.numChildren == 0)
         {
            return;
         }
         this.latestEntry = null;
         var i:Number = 0;
         while(i < scrollContent.numChildren)
         {
            child = ChatEntry(scrollContent.getChildAt(i));
            if(child != null && child.type != "description" && child.type != "emptyspace")
            {
               scrollContent.removeChildAt(i);
               child.dispose();
               child = null;
               i--;
            }
            i++;
         }
         repositionItems();
      }
      
      public function popAllFinishedItems() : void
      {
         var child:ChatEntry = null;
         if(scrollContent == null || scrollContent.numChildren == 0)
         {
            return;
         }
         this.latestEntry = null;
         var i:Number = 0;
         while(i < scrollContent.numChildren)
         {
            child = ChatEntry(scrollContent.getChildAt(i));
            if(child != null && child.type != "description" && child.type != "emptyspace" && (child.type == "dayentry" || child.node != null && (child.node.status == "finished" || child.node.status == "chosen" || child.node.status == "closed")))
            {
               scrollContent.removeChildAt(i);
               child.dispose();
               child = null;
               i--;
            }
            i++;
         }
         repositionItems();
      }
      
      public function repositionItems() : void
      {
         var element:ChatEntry = null;
         var i:Number = NaN;
         if(scrollContent == null || scrollContent.numChildren == 0)
         {
            return;
         }
         var y:int = 0;
         for(i = 0; i < scrollContent.numChildren; )
         {
            element = ChatEntry(scrollContent.getChildAt(i));
            element.y = y + element.gap * app.config.stageScaleY;
            y += element.height + element.gap * app.config.stageScaleY;
            i++;
         }
         scrollContent.invalidate();
         scrollContent.validate();
      }
      
      public function scrollToEnd(force:Boolean = false, speed:Number = 0.6) : void
      {
         if(!this.isReady)
         {
            return;
         }
         if(force || !scrollContent.isScrolling)
         {
            scrollContent.validate();
            if(scrollContent.verticalScrollPosition < scrollContent.maxVerticalScrollPosition)
            {
               this.scrollimage.visible = false;
               scrollContent.scrollToPosition(0,scrollContent.maxVerticalScrollPosition,speed);
               this.dispatchEventWith("hideTopButton");
            }
         }
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         var child:DisplayObject = null;
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         this.scrollContent.removeEventListener("enterFrame",onScrolling);
         this.scrollContent.removeEventListener("scrollComplete",onScrollComplete);
         this.scrollContent.stopScrolling();
         try
         {
            while(scrollContent.numChildren > 0)
            {
               child = scrollContent.getChildAt(0);
               scrollContent.removeChildAt(0);
               child.dispose();
               child = null;
            }
         }
         catch(e:Error)
         {
         }
         if(secureDesc != null)
         {
            removeChild(secureDesc);
            secureDesc.dispose();
            secureDesc = null;
         }
         if(emptySpace != null)
         {
            this.emptySpace.dispose();
            this.emptySpace = null;
         }
         if(chatDesc != null)
         {
            this.chatDesc.dispose();
            this.chatDesc = null;
         }
         this.scrollContent = null;
         this.latestEntry = null;
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

