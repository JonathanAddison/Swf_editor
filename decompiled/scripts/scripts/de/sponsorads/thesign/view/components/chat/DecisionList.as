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
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         pages = new PageIndicator();
         pages.width = app.config.stageWidth;
         pages.horizontalAlign = "center";
         pages.gap = 5 * app.config.stageScaleY;
         pages.direction = "horizontal";
         pages.normalSymbolFactory = function():DisplayObject
         {
            var img:Image = app.assets.getTextureAsImage("pager_icon_off");
            img.width = 20 * app.config.stageScaleY;
            img.height = 20 * app.config.stageScaleY;
            return img;
         };
         pages.selectedSymbolFactory = function():DisplayObject
         {
            var img:Image = app.assets.getTextureAsImage("pager_icon_on");
            img.width = 20 * app.config.stageScaleY;
            img.height = 20 * app.config.stageScaleY;
            return img;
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
      
      private function listScrollingEvent(event:Event) : void
      {
         var newIndex:int = decisionList.horizontalPageIndex;
         if(currentIndex != newIndex)
         {
            if(newIndex > decisionList.numChildren - 1)
            {
               currentIndex = decisionList.numChildren - 1;
            }
            else if(newIndex < 0)
            {
               currentIndex = 0;
            }
            else
            {
               currentIndex = newIndex;
            }
         }
         setPremiumIcon();
      }
      
      private function scrollStart(event:Event) : void
      {
         scroll_lastPosition = decisionList.horizontalScrollPosition;
         scroll_pageIndexAtStart = pages.selectedIndex;
      }
      
      private function onPageChanged(event:Event) : void
      {
         this.setSelected(pages.selectedIndex);
      }
      
      private function onScrollComplete(event:Event) : void
      {
         this.setSelected(decisionList.horizontalPageIndex);
      }
      
      private function setSelected(index:int) : void
      {
         if(index != pages.selectedIndex)
         {
            pages.selectedIndex = index;
         }
         if(index != decisionList.horizontalPageIndex)
         {
            decisionList.scrollToPageIndex(index,0,0.3);
         }
         if(this.currentIndex == index)
         {
            return;
         }
         this.currentIndex = index;
         this.setPremiumIcon();
      }
      
      private function setPremiumIcon() : void
      {
         if(!premium)
         {
            return;
         }
         TweenMax.killTweensOf(premium);
         var premium_active:int = int(app.settingsModel.getSetting("premium_answers"));
         if(premium_active == 1 && decisions[currentIndex].nodePayload.premium == 1)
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
      
      public function addDecision(node:Object) : void
      {
         if(this.decisions == null)
         {
            this.decisions = [];
         }
         this.decisions.push(node);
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
         this.decisions.sort(function(a:Object, b:Object):Number
         {
            var order_a:int = int(!isNaN(a.nodePayload.decision_order) ? int(a.nodePayload.decision_order) : -1);
            var order_b:int = int(!isNaN(b.nodePayload.decision_order) ? int(b.nodePayload.decision_order) : -1);
            return order_a > order_b ? 1 : -1;
         });
         x = 0;
         for(i = 0; i < decisions.length; )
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
      
      public function fadeInDecisions(speed:Number = 0.3) : void
      {
         TweenMax.killTweensOf(decisionList);
         TweenMax.fromTo(decisionList,speed,{
            "alpha":1,
            "y":app.config.stageHeight
         },{
            "y":30 * app.config.stageScaleY,
            "onComplete":fadeInDecisionsFinish
         });
      }
      
      private function fadeInDecisionsFinish() : void
      {
         var tut:Object = null;
         if(decisions.length > 1)
         {
            if(int(app.tutorialsModel.getStatusByKind("multianswer")) < 2)
            {
               tut = app.tutorialsModel.getTutorialByKind("multianswer");
               if(tut != null)
               {
                  tut.status += 1;
                  app.tutorialsModel.saveTutorial(tut,{"status":tut.status});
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
      
      public function fadeOutDecisions(speed:Number = 0.2, cb:Function = null) : void
      {
         var decision:Decision = null;
         var i:Number = NaN;
         for(i = 0; i < decisionList.numChildren; )
         {
            decision = Decision(decisionList.getChildAt(i));
            i++;
         }
         TweenMax.killTweensOf(decisionList);
         TweenMax.to(decisionList,speed,{
            "alpha":0,
            "y":100 * app.config.stageScaleY * -1,
            "onComplete":cb
         });
      }
      
      private function onRemovedFromStage(event:Event) : void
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

