package de.sponsorads.thesign.view.components.chat
{
   import com.greensock.TweenLite;
   import com.greensock.TweenMax;
   import com.greensock.easing.Power2;
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.PageIndicator;
   import feathers.controls.ScrollContainer;
   import starling.display.DisplayObject;
   import starling.display.Image;
   import starling.events.Event;
   
   public class DecisionList extends MainView
   {
      
      private var decisionList:ScrollContainer;
      
      private var pages:PageIndicator;
      
      private var currentIndex:int = -1;
      
      private var decisions:Array;
      
      private var premium:Image;
      
      private var finger:Image;
      
      private var isRedIcon:Boolean = false;
      
      private var scroll_lastPosition:Number;
      
      private var scroll_pageIndexAtStart:int;
      
      public function DecisionList()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         var event:Event = param1;
         this.removeEventListener("addedToStage",onAddedToStage);
         pages = new PageIndicator();
         pages.width = app.config.stageWidth;
         pages.horizontalAlign = "center";
         pages.gap = 5 * app.config.stageScaleY;
         pages.direction = "horizontal";
         pages.normalSymbolFactory = function():DisplayObject
         {
            var _loc1_:Image = app.assets.getTextureAsImage("pager_icon_off");
            _loc1_.width = 20 * app.config.stageScaleY;
            _loc1_.height = 20 * app.config.stageScaleY;
            return _loc1_;
         };
         pages.selectedSymbolFactory = function():DisplayObject
         {
            var _loc1_:Image = app.assets.getTextureAsImage("pager_icon_on");
            _loc1_.width = 20 * app.config.stageScaleY;
            _loc1_.height = 20 * app.config.stageScaleY;
            return _loc1_;
         };
         pages.alpha = 0;
         this.addChild(pages);
         decisionList = new ScrollContainer();
         decisionList.width = app.config.stageWidth;
         decisionList.height = 196 * app.config.stageScaleY;
         decisionList.x = 0;
         decisionList.y = app.config.stageHeight;
         decisionList.verticalScrollPolicy = "off";
         decisionList.horizontalScrollPolicy = "on";
         decisionList.minimumDragDistance = 0.01;
         decisionList.elasticSnapDuration = 0.15;
         decisionList.minimumPageThrowVelocity = 0.1;
         decisionList.snapToPages = true;
         decisionList.pageWidth = app.config.stageWidth;
         decisionList.addEventListener("scrollComplete",onScrollComplete);
         decisionList.addEventListener("beginInteraction",scrollStart);
         decisionList.addEventListener("scroll",listScrollingEvent);
         addChild(decisionList);
      }
      
      private function setIcon() : void
      {
         if(finger == null)
         {
            finger = app.assets.getTextureAsImage("choice_finger");
            finger.width = 46 * app.config.stageScaleY;
            finger.height = 73 * app.config.stageScaleY;
            finger.x = 0;
            finger.y = 103 * app.config.stageScaleY;
            finger.touchable = false;
            finger.visible = false;
            this.addChild(finger);
            finger.alignPivot("center","top");
         }
         if(premium == null)
         {
            premium = app.assets.getTextureAsImage("star_icon");
            premium.width = 66 * app.config.stageScaleY;
            premium.height = 66 * app.config.stageScaleY;
            premium.x = 10 * app.config.stageScaleY;
            premium.y = 100 * app.config.stageScaleY;
            premium.touchable = false;
            premium.alpha = 0;
            this.addChildAt(premium,0);
         }
      }
      
      private function listScrollingEvent(param1:Event) : void
      {
         var _loc2_:int = decisionList.horizontalPageIndex;
         if(currentIndex != _loc2_)
         {
            if(_loc2_ > decisionList.numChildren - 1)
            {
               currentIndex = decisionList.numChildren - 1;
            }
            else if(_loc2_ < 0)
            {
               currentIndex = 0;
            }
            else
            {
               currentIndex = _loc2_;
            }
         }
         setPremiumIcon();
      }
      
      private function scrollStart(param1:Event) : void
      {
         scroll_lastPosition = decisionList.horizontalScrollPosition;
         scroll_pageIndexAtStart = pages.selectedIndex;
      }
      
      private function onPageChanged(param1:Event) : void
      {
         this.setSelected(pages.selectedIndex);
      }
      
      private function onScrollComplete(param1:Event) : void
      {
         this.setSelected(decisionList.horizontalPageIndex);
      }
      
      private function setSelected(param1:int) : void
      {
         if(param1 != pages.selectedIndex)
         {
            pages.selectedIndex = param1;
         }
         if(param1 != decisionList.horizontalPageIndex)
         {
            decisionList.scrollToPageIndex(param1,0,0.3);
         }
         if(this.currentIndex == param1)
         {
            return;
         }
         this.currentIndex = param1;
         this.setPremiumIcon();
      }
      
      private function setPremiumIcon() : void
      {
         if(!premium)
         {
            return;
         }
         TweenMax.killTweensOf(premium);
         var _loc1_:int = int(app.settingsModel.getSetting("premium_answers"));
         if(_loc1_ == 1 && decisions[currentIndex].nodePayload.premium == 1)
         {
            TweenMax.to(premium,0.1,{"alpha":1});
         }
         else
         {
            TweenMax.to(premium,0.1,{"alpha":0});
         }
      }
      
      public function getSelected() : Object
      {
         if(decisions == null || decisions[currentIndex] == null)
         {
            return null;
         }
         return decisions[currentIndex];
      }
      
      public function getRandomSelected() : Object
      {
         return decisions[app.config.randomRange(0,decisions.length - 1)];
      }
      
      public function getDecisions() : Array
      {
         return decisions;
      }
      
      public function addDecision(param1:Object) : void
      {
         if(this.decisions == null)
         {
            this.decisions = [];
         }
         this.decisions.push(param1);
      }
      
      public function resetList() : void
      {
         while(this.decisionList.numChildren > 0)
         {
            this.decisionList.removeChildAt(0);
         }
         this.decisions = null;
      }
      
      public function setupDecisions() : void
      {
         var decision:Decision;
         var x:Number;
         var i:int;
         while(this.decisionList.numChildren > 0)
         {
            this.decisionList.removeChildAt(0);
         }
         this.decisions.sort(function(param1:Object, param2:Object):Number
         {
            var _loc3_:int = int(!isNaN(param1.nodePayload.decision_order) ? int(param1.nodePayload.decision_order) : -1);
            var _loc4_:int = int(!isNaN(param2.nodePayload.decision_order) ? int(param2.nodePayload.decision_order) : -1);
            return _loc3_ > _loc4_ ? 1 : -1;
         });
         x = 0;
         i = 0;
         while(i < decisions.length)
         {
            if(decisions[i].nodePayload.reddecision == "1")
            {
               this.isRedIcon = true;
            }
            decision = new Decision(decisions[i]);
            decision.x = x;
            decision.y = 0;
            decisionList.addChild(decision);
            decision.alignPivot("left","top");
            decision.y = (decisionList.height - decision.height) * 0.5;
            x += app.config.stageWidth;
            i = i + 1;
         }
         pages.pageCount = i;
         pages.addEventListener("change",onPageChanged);
         if(decisions.length > 1)
         {
            TweenMax.to(pages,0.3,{"alpha":1});
         }
         this.currentIndex = 0;
         this.setIcon();
         this.setPremiumIcon();
         this.fadeInDecisions();
      }
      
      public function fadeInDecisions(param1:Number = 0.3) : void
      {
         TweenMax.killTweensOf(decisionList);
         TweenMax.fromTo(decisionList,param1,{
            "alpha":1,
            "y":app.config.stageHeight
         },{
            "y":30 * app.config.stageScaleY,
            "onComplete":fadeInDecisionsFinish
         });
      }
      
      private function fadeInDecisionsFinish() : void
      {
         var _loc1_:Object = null;
         if(decisions.length > 1)
         {
            if(int(app.tutorialsModel.getStatusByKind("multianswer")) < 2)
            {
               _loc1_ = app.tutorialsModel.getTutorialByKind("multianswer");
               if(_loc1_ != null)
               {
                  _loc1_.status += 1;
                  app.tutorialsModel.saveTutorial(_loc1_,{"status":_loc1_.status});
                  finger.visible = true;
                  TweenLite.fromTo(finger,0.7,{
                     "alpha":1,
                     "x":app.config.stageWidth * 0.5
                  },{
                     "delay":0.2,
                     "alpha":0,
                     "x":0,
                     "ease":Power2.easeIn
                  });
               }
            }
         }
      }
      
      public function fadeOutDecisions(param1:Number = 0.2, param2:Function = null) : void
      {
         var _loc3_:Decision = null;
         var _loc4_:Number = NaN;
         _loc4_ = 0;
         while(_loc4_ < decisionList.numChildren)
         {
            _loc3_ = Decision(decisionList.getChildAt(_loc4_));
            _loc4_++;
         }
         TweenMax.killTweensOf(decisionList);
         TweenMax.to(decisionList,param1,{
            "alpha":0,
            "y":100 * app.config.stageScaleY * -1,
            "onComplete":param2
         });
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         TweenMax.killTweensOf(decisionList);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

