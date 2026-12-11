package de.sponsorads.thesign.view.components.chat
{
   import com.greensock.TweenLite;
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.controls.ToggleButton;
   import feathers.text.BitmapFontTextFormat;
   import flash.utils.setTimeout;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class DecisionContainer extends MainView
   {
      
      public static const DECISION_RESOLVED:String = "onDecisionResolved";
      
      private var bg:Image;
      
      private var sendBtn:ToggleButton;
      
      private var multiIcon:Image;
      
      private var contentSprite:Sprite;
      
      private var offlineLabel:Label;
      
      private var writingLabel:Label;
      
      private var decisionList:DecisionList;
      
      public var writingQueue:WritingQueue;
      
      public function DecisionContainer()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         bg = app.assets.getTextureAsImage("decision_container_bg");
         bg.width = app.config.stageWidth;
         bg.height = 246 * app.config.stageScaleY;
         bg.x = 0;
         bg.y = 0;
         addChild(bg);
         contentSprite = new Sprite();
         contentSprite.x = 0;
         contentSprite.y = 0;
         addChild(contentSprite);
         multiIcon = app.assets.getTextureAsImage("decision_icon");
         multiIcon.width = 36 * app.config.stageScaleY;
         multiIcon.height = 36 * app.config.stageScaleY;
         multiIcon.x = 20 * app.config.stageScaleY;
         multiIcon.y = 20 * app.config.stageScaleY;
         multiIcon.touchable = false;
         multiIcon.alpha = 0;
         addChild(multiIcon);
         sendBtn = new ToggleButton();
         sendBtn.width = 205 * app.config.stageScaleY;
         sendBtn.height = 56 * app.config.stageScaleY;
         sendBtn.name = "";
         sendBtn.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",28 * app.config.stageScaleY,2368548,"center",-4);
         sendBtn.defaultLabelProperties.wordWrap = false;
         sendBtn.defaultSelectedLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",28 * app.config.stageScaleY,16777215,"center",-4);
         sendBtn.defaultSelectedLabelProperties.wordWrap = false;
         sendBtn.label = app.langModel.getLang("Senden");
         sendBtn.paddingLeft = 40 * app.config.stageScaleY;
         sendBtn.defaultSkin = app.assets.getTextureAsImage("btn_send_inactive");
         sendBtn.defaultSelectedSkin = app.assets.getTextureAsImage("btn_send_active");
         sendBtn.isSelected = false;
         addChild(sendBtn);
         sendBtn.alignPivot("right","center");
         sendBtn.x = app.config.stageWidth - 20 * app.config.stageScaleY;
         sendBtn.y = 36 * app.config.stageScaleY;
         sendBtn.isToggle = false;
         offlineLabel = new Label();
         offlineLabel.width = app.config.stageWidth;
         offlineLabel.text = "User offline";
         offlineLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32 * app.config.stageScaleY,10526880,"center",-4);
         offlineLabel.textRendererProperties.wordWrap = true;
         offlineLabel.touchable = false;
         contentSprite.addChild(offlineLabel);
         offlineLabel.alignPivot("left","center");
         offlineLabel.y = bg.height * 0.5;
         writingQueue = new WritingQueue();
         writingQueue.x = 20 * app.config.stageScaleY;
         writingQueue.y = 13 * app.config.stageScaleY;
         addChild(writingQueue);
         writingQueue.touchable = false;
      }
      
      public function showWriting(param1:Object, param2:Object, param3:Object) : void
      {
         writingQueue.startWriting(param1,param2,param3);
      }
      
      public function hideWriting() : void
      {
         TweenLite.to(writingLabel,0.4,{"alpha":0});
      }
      
      public function isOnline(param1:Boolean, param2:String = "") : void
      {
         if(param1)
         {
            offlineLabel.visible = false;
         }
         else
         {
            offlineLabel.visible = true;
            offlineLabel.text = param2;
         }
      }
      
      public function setupDecision(param1:Array) : void
      {
         cleanupDecisionList();
         offlineLabel.visible = false;
         decisionList = new DecisionList();
         decisionList.x = 0;
         decisionList.y = 25 * app.config.stageScaleY;
         contentSprite.addChild(decisionList);
         var _loc3_:int = 0;
         while(_loc3_ < param1.length)
         {
            this.decisionList.addDecision(param1[_loc3_]);
            _loc3_++;
         }
         if(param1.length > 1)
         {
            TweenLite.to(multiIcon,0.1,{"alpha":1});
         }
         else
         {
            TweenLite.to(multiIcon,0.1,{"alpha":0});
         }
         var _loc2_:Number = app.settingsModel.isSkipDelayActive() ? 0.1 : 1;
         TweenLite.to(this,0,{
            "delay":_loc2_,
            "onComplete":setupDecisionFinish
         });
      }
      
      private function setupDecisionFinish() : void
      {
         if(this.decisionList)
         {
            this.decisionList.setupDecisions();
         }
         if(app.ablauftestActive())
         {
            setTimeout(onSendClicked,100);
         }
         else
         {
            sendBtn.addEventListener("triggered",onSendClicked);
            sendBtn.isSelected = true;
         }
      }
      
      private function onSendClicked(param1:Event = null) : void
      {
         var _loc3_:int = 0;
         var _loc4_:Boolean = false;
         var _loc2_:Array = null;
         var _loc6_:int = 0;
         var _loc5_:Object = this.decisionList.getSelected();
         if(app.ablauftestActive())
         {
            _loc5_ = this.decisionList.getRandomSelected();
         }
         if(!app.ablauftestActive())
         {
            _loc3_ = int(app.settingsModel.getSetting("premium_answers"));
            _loc4_ = app.settingsModel.hasPremium();
            if(_loc3_ == 1 && _loc5_.nodePayload.premium == 1 && !_loc4_)
            {
               app.showPaymentOverlay("default",true);
               return;
            }
         }
         if(_loc5_.type == "decision" && _loc5_.nodePayload.bitcoins != null && _loc5_.nodePayload.bitcoins != "" && _loc5_.nodePayload.bitcoins != 0)
         {
            if(!app.changeCurrency(_loc5_.nodePayload.bitcoins))
            {
               return;
            }
         }
         if(app.ablauftestActive())
         {
            _loc2_ = this.decisionList.getDecisions();
            _loc6_ = 0;
            while(_loc6_ < _loc2_.length)
            {
               if(_loc2_[_loc6_].id != _loc5_.id)
               {
                  app.dispatchAblauftestUpdate({
                     "kind":"abzweigung",
                     "node_id":_loc2_[_loc6_].id
                  });
               }
               _loc6_++;
            }
         }
         sendBtn.removeEventListener("triggered",onSendClicked);
         sendBtn.isSelected = false;
         TweenLite.to(multiIcon,0.1,{"alpha":0});
         this.dispatchEventWith("onDecisionResolved",false,_loc5_);
      }
      
      public function cleanupDecisionList(param1:Boolean = false) : void
      {
         if(!param1)
         {
            cleanupDecisionListFinish();
         }
         else
         {
            decisionList.fadeOutDecisions(0.2,cleanupDecisionListFinish);
         }
      }
      
      private function cleanupDecisionListFinish() : void
      {
         sendBtn.removeEventListener("triggered",onSendClicked);
         sendBtn.isSelected = false;
         if(decisionList != null)
         {
            contentSprite.removeChild(decisionList);
            decisionList = null;
         }
      }
      
      public function hide() : void
      {
         cleanupDecisionListFinish();
      }
      
      private function hideFinished() : void
      {
      }
      
      public function show() : void
      {
         if(decisionList != null)
         {
         }
      }
      
      public function getRealHeight() : Number
      {
         return this.bg.y + this.bg.height;
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

