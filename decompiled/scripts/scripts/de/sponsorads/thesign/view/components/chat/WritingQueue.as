package de.sponsorads.thesign.view.components.chat
{
   import com.greensock.TweenLite;
   import com.greensock.TweenMax;
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   import starling.core.Starling;
   import starling.display.Sprite;
   import starling.events.Event;
   import starling.extensions.animate.Animation;
   
   public class WritingQueue extends MainView
   {
      
      public static const AVATAR_MARGIN:Number = 5;
      
      private var _writingAnim:Animation;
      
      private var _writingCancelAnim:Animation;
      
      private var writingLabel:Label;
      
      private var writingAvatars:Sprite;
      
      private var writingParticipants:Sprite;
      
      private var writingQueue:Array = [];
      
      private var cancelNode:Object;
      
      private var isCanceling:Boolean = false;
      
      private var cancelTimeout:uint;
      
      public function WritingQueue()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         _writingAnim = app.assets.createAnimation("stift_schreiben");
         _writingAnim.x = 10 * app.config.stageScaleY;
         _writingAnim.y = 0;
         _writingAnim.width = 60 * app.config.stageScaleY;
         _writingAnim.height = 60 * app.config.stageScaleY;
         _writingAnim.visible = false;
         addChild(_writingAnim);
         _writingCancelAnim = app.assets.createAnimation("stift_loeschen");
         _writingCancelAnim.x = 20 * app.config.stageScaleY;
         _writingCancelAnim.y = 0;
         _writingCancelAnim.width = 50 * app.config.stageScaleY;
         _writingCancelAnim.height = 50 * app.config.stageScaleY;
         _writingCancelAnim.visible = false;
         addChild(_writingCancelAnim);
         writingParticipants = new Sprite();
         addChild(writingParticipants);
         writingLabel = new Label();
         writingLabel.x = _writingAnim.x + _writingAnim.width + 5 * app.config.stageScaleY;
         writingLabel.y = 5 * app.config.stageScaleY;
         writingLabel.text = "";
         writingLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",28 * app.config.stageScaleY,7894135,"left",-4);
         writingLabel.textRendererProperties.wordWrap = false;
         writingLabel.touchable = false;
         writingParticipants.addChild(writingLabel);
         writingAvatars = new Sprite();
         writingAvatars.x = _writingAnim.x + _writingAnim.width + 5 * app.config.stageScaleY;
         writingAvatars.y = -(5 * app.config.stageScaleY);
         writingParticipants.addChild(writingAvatars);
         this.alpha = 0;
      }
      
      public function startWriting(param1:Object, param2:Object, param3:Object) : void
      {
         var delay_writing:Number;
         var queueEntry:Object;
         var chatKind:Object = param1;
         var chatType:Object = param2;
         var node:Object = param3;
         app.log("startWriting " + node.id);
         delay_writing = app.nodesModel.getWritingDelay(node);
         app.log("delay_writing " + delay_writing);
         node.status = "open";
         app.nodesModel.saveNode(node,{"status":"open"});
         if(delay_writing <= 0.1)
         {
            app.dispatchWritingFinished(node.id,chatType.id);
         }
         else
         {
            queueEntry = {
               "node":node,
               "chatKind":chatKind,
               "chatType":chatType,
               "delay_writing":delay_writing,
               "timeout":null
            };
            this.writingQueue.push(queueEntry);
            if(node.type != "textuser")
            {
               this.updateLabelStart();
            }
            queueEntry["timeout"] = setTimeout(function():void
            {
               finishWriting(node.id);
            },delay_writing * 1000);
         }
      }
      
      private function finishWriting(param1:int) : void
      {
         var _loc2_:int = 0;
         app.log("finishWriting " + param1);
         if(writingQueue != null && writingQueue.length > 0)
         {
            _loc2_ = 0;
            while(_loc2_ < writingQueue.length)
            {
               if(writingQueue[_loc2_]["node"]["id"] == param1)
               {
                  app.dispatchWritingFinished(writingQueue[_loc2_]["node"]["id"],writingQueue[_loc2_]["chatType"]["id"]);
                  writingQueue.splice(_loc2_,1);
                  this.updateLabel();
               }
               _loc2_++;
            }
         }
      }
      
      private function removeDoneWriters() : void
      {
         var _loc2_:int = 0;
         var _loc1_:Boolean = false;
         var _loc4_:WritingAvatar = null;
         var _loc3_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < writingAvatars.numChildren)
         {
            _loc1_ = false;
            _loc4_ = WritingAvatar(writingAvatars.getChildAt(_loc2_));
            _loc3_ = 0;
            while(_loc3_ < this.writingQueue.length)
            {
               if(_loc4_.chatType.id == this.writingQueue[_loc3_]["node"]["nodePayload"]["chat_type_id"])
               {
                  _loc1_ = true;
                  break;
               }
               _loc3_++;
            }
            if(!_loc1_)
            {
               writingAvatars.removeChildAt(_loc2_);
            }
            _loc2_++;
         }
      }
      
      private function getIncludedWriters() : Array
      {
         var _loc1_:int = 0;
         var _loc2_:WritingAvatar = null;
         var _loc3_:Array = [];
         _loc1_ = 0;
         while(_loc1_ < writingAvatars.numChildren)
         {
            _loc2_ = WritingAvatar(writingAvatars.getChildAt(_loc1_));
            _loc3_.push(_loc2_.chatType.id);
            _loc1_++;
         }
         return _loc3_;
      }
      
      private function repositionAvatars() : void
      {
         var _loc2_:int = 0;
         var _loc3_:WritingAvatar = null;
         var _loc1_:Number = 0;
         _loc2_ = 0;
         while(_loc2_ < writingAvatars.numChildren)
         {
            _loc3_ = WritingAvatar(writingAvatars.getChildAt(_loc2_));
            TweenMax.to(_loc3_,0.1,{"x":_loc1_});
            _loc1_ += _loc3_.width + 5 * app.config.stageScaleY;
            _loc2_++;
         }
      }
      
      private function updateLabelStart() : void
      {
         removeDoneWriters();
         TweenMax.to(this,0.3,{"onComplete":updateLabel});
      }
      
      private function updateLabel() : void
      {
         var _loc1_:int = 0;
         var _loc4_:Object = null;
         var _loc2_:WritingAvatar = null;
         removeDoneWriters();
         var _loc3_:Array = getIncludedWriters();
         _loc1_ = 0;
         while(_loc1_ < this.writingQueue.length)
         {
            if(_loc3_.indexOf(parseInt(this.writingQueue[_loc1_]["node"]["nodePayload"]["chat_type_id"])) < 0)
            {
               _loc4_ = app.chatTypesModel.getTypeById(this.writingQueue[_loc1_]["node"]["nodePayload"]["chat_type_id"]);
               if(_loc4_ != null)
               {
                  _loc2_ = new WritingAvatar(_loc4_);
                  _loc2_.x = writingAvatars.width + 5 * app.config.stageScaleY;
                  _loc2_.y = 0;
                  writingAvatars.addChild(_loc2_);
               }
               else
               {
                  app.log("updateLabel #3");
                  writingLabel.text = app.langModel.getLang("schreibt").replace("%s",app.langModel.getLang(this.writingQueue[_loc1_]["chatType"]["name"]));
                  writingAvatars.visible = false;
                  writingLabel.visible = true;
               }
            }
            _loc1_++;
         }
         repositionAvatars();
         this.animateWriting();
      }
      
      private function animateWriting() : void
      {
         if(isCanceling)
         {
            return;
         }
         TweenLite.killTweensOf(this);
         if(this.writingQueue.length == 0)
         {
            stopAnimateWriting();
            TweenLite.to(this,0.2,{"alpha":0});
         }
         else
         {
            Starling.juggler.add(_writingAnim);
            _writingAnim.visible = true;
            TweenLite.to(this,0.2,{"alpha":1});
            TweenLite.to(writingParticipants,0.2,{"alpha":1});
         }
      }
      
      private function stopAnimateWriting() : void
      {
         _writingAnim.visible = false;
         Starling.juggler.remove(_writingAnim);
         TweenLite.to(writingParticipants,0.2,{"alpha":0});
      }
      
      public function startAnimateCancel(param1:Object) : void
      {
         app.log("startAnimateCancel [" + isCanceling + "] " + param1.id);
         cancelNode = param1;
         clearTimeout(cancelTimeout);
         isCanceling = true;
         stopAnimateWriting();
         if(!app.ablauftestActive())
         {
            Starling.juggler.add(_writingCancelAnim);
            _writingCancelAnim.visible = true;
            TweenLite.to(this,0.2,{"alpha":1});
            cancelTimeout = setTimeout(stopAnimateCancel,cancelNode.nodePayload.delay_cancel * 1000);
         }
         else
         {
            stopAnimateCancel();
         }
      }
      
      private function stopAnimateCancel() : void
      {
         app.log("stopAnimateCancel");
         _writingCancelAnim.visible = false;
         Starling.juggler.remove(_writingCancelAnim);
         clearTimeout(cancelTimeout);
         isCanceling = false;
         animateWriting();
         if(cancelNode != null)
         {
            app.dispatchWritingFinished(cancelNode.id,cancelNode.chat_type_id);
         }
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         var _loc2_:int = 0;
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         TweenLite.killTweensOf(this);
         if(writingQueue != null && writingQueue.length > 0)
         {
            _loc2_ = 0;
            while(_loc2_ < writingQueue.length)
            {
               clearTimeout(writingQueue[_loc2_]["timeout"]);
               _loc2_++;
            }
         }
         writingQueue = null;
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

