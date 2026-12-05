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
      
      private function onAddedToStage(event:Event) : void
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
      
      public function showWriting(chatKind:Object, chatType:Object, node:Object) : void
      {
         writingQueue.startWriting(chatKind,chatType,node);
      }
      
      public function hideWriting() : void
      {
         TweenLite.to(writingLabel,0.4,{"alpha":0});
      }
      
      public function isOnline(bool:Boolean, offline_text:String = "") : void
      {
         if(bool)
         {
            offlineLabel.visible = false;
         }
         else
         {
            offlineLabel.visible = true;
            offlineLabel.text = offline_text;
         }
      }
      
      public function setupDecision(nodes:Array) : void
      {
         cleanupDecisionList();
         offlineLabel.visible = false;
         decisionList = new DecisionList();
         decisionList.x = 0;
         decisionList.y = 25 * app.config.stageScaleY;
         contentSprite.addChild(decisionList);
         var i:int = 0;
         while(i < nodes.length)
         {
            this.decisionList.addDecision(nodes[i]);
            i++;
         }
         if(nodes.length > 1)
         {
            TweenLite.to(multiIcon,0.1,{"alpha":1});
         }
         else
         {
            TweenLite.to(multiIcon,0.1,{"alpha":0});
         }
         var delay:Number = app.settingsModel.isSkipDelayActive() ? 0.1 : 1;
         TweenLite.to(this,0,{
            "delay":delay,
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
      
      private function onSendClicked(evt:Event = null) : void
      {
         var premium_active:int = 0;
         var premium:Boolean = false;
         var allDecisions:Array = null;
         var i:int = 0;
         var selectedNode:Object = this.decisionList.getSelected();
         if(app.ablauftestActive())
         {
            selectedNode = this.decisionList.getRandomSelected();
         }
         if(!app.ablauftestActive())
         {
            premium_active = int(app.settingsModel.getSetting("premium_answers"));
            premium = app.settingsModel.hasPremium();
            if(premium_active == 1 && selectedNode.nodePayload.premium == 1 && !premium)
            {
               app.showPaymentOverlay("default",true);
               return;
            }
         }
         if(selectedNode.type == "decision" && selectedNode.nodePayload.bitcoins != null && selectedNode.nodePayload.bitcoins != "" && selectedNode.nodePayload.bitcoins != 0)
         {
            if(!app.changeCurrency(selectedNode.nodePayload.bitcoins))
            {
               return;
            }
         }
         if(app.ablauftestActive())
         {
            allDecisions = this.decisionList.getDecisions();
            for(i = 0; i < allDecisions.length; )
            {
               if(allDecisions[i].id != selectedNode.id)
               {
                  app.dispatchAblauftestUpdate({
                     "kind":"abzweigung",
                     "node_id":allDecisions[i].id
                  });
               }
               i++;
            }
         }
         sendBtn.removeEventListener("triggered",onSendClicked);
         sendBtn.isSelected = false;
         TweenLite.to(multiIcon,0.1,{"alpha":0});
         this.dispatchEventWith("onDecisionResolved",false,selectedNode);
      }
      
      public function cleanupDecisionList(animate:Boolean = false) : void
      {
         if(!animate)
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
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

