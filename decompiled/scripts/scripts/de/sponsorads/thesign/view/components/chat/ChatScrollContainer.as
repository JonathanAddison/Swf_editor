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
      
      public function ChatScrollContainer(param1:Object)
      {
         super();
         this.chatType = param1;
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
            var _loc1_:ScrollBar = new ScrollBar();
            _loc1_.direction = "vertical";
            _loc1_.trackLayoutMode = "single";
            _loc1_.thumbProperties.defaultSkin = scrollimage;
            _loc1_.thumbProperties.downSkin = scrollimage;
            _loc1_.thumbProperties.height = scrollimage.height;
            return _loc1_;
         };
         scrollContent.addEventListener("enterFrame",onScrolling);
         scrollContent.addEventListener("scrollComplete",onScrollComplete);
         this.addChild(scrollContent);
      }
      
      public function getLatestChatEntry() : ChatEntry
      {
         var _loc1_:int = 0;
         var _loc2_:ChatEntry = null;
         if(this.scrollContent.numChildren == 0)
         {
            return null;
         }
         _loc1_ = this.scrollContent.numChildren - 1;
         while(_loc1_ >= 0)
         {
            _loc2_ = ChatEntry(this.scrollContent.getChildAt(_loc1_));
            if(_loc2_.type != "emptyspace" && _loc2_.type != "description")
            {
               return _loc2_;
            }
            _loc1_--;
         }
         return null;
      }
      
      public function setHeight(param1:Number) : void
      {
         max_height = param1;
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
      
      private function updateContentPositionStart(param1:Boolean = true) : void
      {
         scrollContent.height = Math.min(max_height,this.emptySpace.y + this.emptySpace.height);
         var _loc2_:Number = Math.max(0,Math.min(max_height * 0.9,max_height - scrollContent.height));
         if(_loc2_ != scrollContent.y)
         {
            TweenLite.killTweensOf(scrollContent);
            if(param1)
            {
               TweenLite.to(scrollContent,0.6,{
                  "y":_loc2_,
                  "onUpdate":updateContentPosition,
                  "onComplete":onUpdateContentPositionFinish
               });
            }
            else
            {
               scrollContent.y = _loc2_;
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
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         this.chatDesc = new ChatDescription(this.chatType);
         this.chatDesc.y = 0;
         this.scrollContent.addChild(this.chatDesc);
         this.emptySpace = new EmptySpace(1,30);
         this.emptySpace.y = this.chatDesc.y + this.chatDesc.height;
         this.scrollContent.addChild(this.emptySpace);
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
         refreshList();
      }
      
      private function onScrolling(param1:Event) : void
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
      
      public function replaceNode(param1:Object, param2:ChatEntry, param3:Object, param4:Function) : void
      {
         var _loc6_:ChatEntry = null;
         app.log("replaceNode " + param1.id);
         var _loc7_:int = scrollContent.numChildren;
         var _loc8_:int = 0;
         var _loc5_:Boolean = false;
         while(_loc8_ < _loc7_)
         {
            _loc6_ = ChatEntry(scrollContent.getChildAt(_loc8_));
            if(_loc6_.node != null && _loc6_.node.id == param1.id)
            {
               app.log(_loc6_.node.id + " == " + param1.id);
               app.log("replaceNode " + param1.id + ". Found!");
               scrollContent.removeChild(_loc6_);
               if(param2 != null)
               {
                  app.log("replaceNode. Adding replacedObj");
                  scrollContent.addChildAt(param2,_loc8_);
               }
               repositionItems();
               _loc5_ = true;
               break;
            }
            _loc8_++;
         }
         if(Boolean(param4))
         {
            TweenLite.to(this,0,{
               "delay":0.1,
               "onComplete":param4,
               "onCompleteParams":[param3]
            });
         }
         if(!_loc5_)
         {
            app.log("replaceNode " + param1.id + ". NOT found!");
         }
      }
      
      public function refreshNodeEntry(param1:Object) : void
      {
         var _loc2_:IChatEntry = null;
         app.log("refreshNodeEntry " + param1.id);
         var _loc3_:int = scrollContent.numChildren;
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            _loc2_ = IChatEntry(scrollContent.getChildAt(_loc4_));
            if(_loc2_.node != null && _loc2_.node.id == param1.id)
            {
               app.log(_loc2_.node.id + " == " + param1.id);
               app.log("refreshNodeEntry " + param1.id + ". Found!");
               _loc2_.refreshContent();
               this.repositionItems();
               return;
            }
            _loc4_++;
         }
         app.log("refreshNodeEntry " + param1.id + ". NOT found!");
      }
      
      public function refreshList() : void
      {
         var _loc5_:Number = NaN;
         var _loc1_:DisplayObject = null;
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
         var _loc2_:Number = scrollContent.verticalScrollPosition + scrollContent.height;
         var _loc3_:int = scrollContent.numChildren;
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            _loc1_ = scrollContent.getChildAt(_loc4_);
            _loc5_ = _loc1_.y + _loc1_.height;
            if(_loc1_.visible == true && (_loc1_.y > _loc2_ || _loc5_ < scrollContent.verticalScrollPosition))
            {
               IChatEntry(_loc1_).hide();
            }
            else if(_loc1_.visible == false && _loc5_ >= scrollContent.verticalScrollPosition && _loc1_.y <= _loc2_)
            {
               IChatEntry(_loc1_).show();
            }
            _loc4_++;
         }
      }
      
      public function removeItemByNodeId(param1:int) : void
      {
         var _loc3_:int = scrollContent.numChildren;
         var _loc4_:int = 0;
         var _loc2_:ChatEntry = null;
         while(_loc4_ < _loc3_)
         {
            _loc2_ = ChatEntry(scrollContent.getChildAt(_loc4_));
            if(_loc2_.node != null && _loc2_.node.id == param1)
            {
               break;
            }
            _loc4_++;
         }
         if(_loc2_ != null)
         {
            removeItem(_loc2_);
         }
      }
      
      public function fixPositions() : void
      {
         var _loc1_:ChatEntry = null;
         var _loc3_:int = 0;
         var _loc2_:int = scrollContent.numChildren;
         var _loc4_:int = 0;
         while(_loc4_ < _loc2_)
         {
            _loc1_ = ChatEntry(scrollContent.getChildAt(_loc4_));
            _loc3_ += _loc1_.gap * app.config.stageScaleY;
            _loc1_.y = _loc3_;
            _loc3_ += _loc1_.height;
            _loc4_++;
         }
         scrollContent.invalidate();
         scrollToEnd(true);
      }
      
      public function addItem(param1:ChatEntry) : void
      {
         if(scrollContent == null)
         {
            return;
         }
         var _loc2_:int = 0;
         if(this.latestEntry)
         {
            _loc2_ = this.latestEntry.y;
         }
         else if(this.emptySpace)
         {
            _loc2_ = this.emptySpace.y;
         }
         param1.y = _loc2_;
         if(!this.latestEntry)
         {
            param1.y += param1.gap * app.config.stageScaleY;
         }
         else if(this.latestEntry.type == "messageuser" || this.latestEntry.type == "messagestatus")
         {
            param1.y += this.latestEntry.height + param1.gap * app.config.stageScaleY;
         }
         scrollContent.addChild(param1);
         var _loc3_:Number = param1.y + param1.height;
         if(this.emptySpace.y < _loc3_)
         {
            this.emptySpace.y = _loc3_;
         }
         if(this.scrollContent.contains(this.emptySpace))
         {
            this.scrollContent.swapChildren(this.emptySpace,param1);
         }
         else
         {
            this.scrollContent.addChild(this.emptySpace);
         }
         if(param1.type == "decision" || param1.type == "messageuser" || param1.type == "messagestatus")
         {
            this.emptySpace.height = 7 * app.config.stageScaleY;
            this.latestEntry = param1;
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
      
      public function removeItem(param1:ChatEntry) : void
      {
         if(!scrollContent.contains(param1))
         {
            return;
         }
         scrollContent.removeChild(param1);
         repositionItems();
      }
      
      public function popItem() : void
      {
         scrollContent.removeChildAt(scrollContent.numChildren - 1);
      }
      
      public function popAllItems() : void
      {
         var _loc2_:ChatEntry = null;
         if(scrollContent == null || scrollContent.numChildren == 0)
         {
            return;
         }
         this.latestEntry = null;
         var _loc1_:Number = 0;
         while(_loc1_ < scrollContent.numChildren)
         {
            _loc2_ = ChatEntry(scrollContent.getChildAt(_loc1_));
            if(_loc2_ != null && _loc2_.type != "description" && _loc2_.type != "emptyspace")
            {
               scrollContent.removeChildAt(_loc1_);
               _loc2_.dispose();
               _loc2_ = null;
               _loc1_--;
            }
            _loc1_++;
         }
         repositionItems();
      }
      
      public function popAllFinishedItems() : void
      {
         var _loc2_:ChatEntry = null;
         if(scrollContent == null || scrollContent.numChildren == 0)
         {
            return;
         }
         this.latestEntry = null;
         var _loc1_:Number = 0;
         while(_loc1_ < scrollContent.numChildren)
         {
            _loc2_ = ChatEntry(scrollContent.getChildAt(_loc1_));
            if(_loc2_ != null && _loc2_.type != "description" && _loc2_.type != "emptyspace" && (_loc2_.type == "dayentry" || _loc2_.node != null && (_loc2_.node.status == "finished" || _loc2_.node.status == "chosen" || _loc2_.node.status == "closed")))
            {
               scrollContent.removeChildAt(_loc1_);
               _loc2_.dispose();
               _loc2_ = null;
               _loc1_--;
            }
            _loc1_++;
         }
         repositionItems();
      }
      
      public function repositionItems() : void
      {
         var _loc3_:ChatEntry = null;
         var _loc2_:Number = NaN;
         if(scrollContent == null || scrollContent.numChildren == 0)
         {
            return;
         }
         var _loc1_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < scrollContent.numChildren)
         {
            _loc3_ = ChatEntry(scrollContent.getChildAt(_loc2_));
            _loc3_.y = _loc1_ + _loc3_.gap * app.config.stageScaleY;
            _loc1_ += _loc3_.height + _loc3_.gap * app.config.stageScaleY;
            _loc2_++;
         }
         scrollContent.invalidate();
         scrollContent.validate();
      }
      
      public function scrollToEnd(param1:Boolean = false, param2:Number = 0.6) : void
      {
         if(!this.isReady)
         {
            return;
         }
         if(param1 || !scrollContent.isScrolling)
         {
            scrollContent.validate();
            if(scrollContent.verticalScrollPosition < scrollContent.maxVerticalScrollPosition)
            {
               this.scrollimage.visible = false;
               scrollContent.scrollToPosition(0,scrollContent.maxVerticalScrollPosition,param2);
               this.dispatchEventWith("hideTopButton");
            }
         }
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         var _loc2_:DisplayObject = null;
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         this.scrollContent.removeEventListener("enterFrame",onScrolling);
         this.scrollContent.removeEventListener("scrollComplete",onScrollComplete);
         this.scrollContent.stopScrolling();
         try
         {
            while(scrollContent.numChildren > 0)
            {
               _loc2_ = scrollContent.getChildAt(0);
               scrollContent.removeChildAt(0);
               _loc2_.dispose();
               _loc2_ = null;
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

