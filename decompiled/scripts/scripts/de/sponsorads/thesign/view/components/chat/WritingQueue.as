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
      
      private function onAddedToStage(event:Event) : void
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
      
      public function startWriting(chatKind:Object, chatType:Object, node:Object) : void
      {
         var delay_writing:Number;
         var queueEntry:Object;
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
      
      private function finishWriting(node_id:int) : void
      {
         var i:int = 0;
         app.log("finishWriting " + node_id);
         if(writingQueue != null && writingQueue.length > 0)
         {
            for(i = 0; i < writingQueue.length; )
            {
               if(writingQueue[i]["node"]["id"] == node_id)
               {
                  app.dispatchWritingFinished(writingQueue[i]["node"]["id"],writingQueue[i]["chatType"]["id"]);
                  writingQueue.splice(i,1);
                  this.updateLabel();
               }
               i++;
            }
         }
      }
      
      private function removeDoneWriters() : void
      {
         var i:int = 0;
         var avatarFound:Boolean = false;
         var avatar:WritingAvatar = null;
         var j:int = 0;
         for(i = 0; i < writingAvatars.numChildren; )
         {
            avatarFound = false;
            avatar = WritingAvatar(writingAvatars.getChildAt(i));
            for(j = 0; j < this.writingQueue.length; )
            {
               if(avatar.chatType.id == this.writingQueue[j]["node"]["nodePayload"]["chat_type_id"])
               {
                  avatarFound = true;
                  break;
               }
               j++;
            }
            if(!avatarFound)
            {
               writingAvatars.removeChildAt(i);
            }
            i++;
         }
      }
      
      private function getIncludedWriters() : Array
      {
         var i:int = 0;
         var avatar:WritingAvatar = null;
         var includedWriters:Array = [];
         for(i = 0; i < writingAvatars.numChildren; )
         {
            avatar = WritingAvatar(writingAvatars.getChildAt(i));
            includedWriters.push(avatar.chatType.id);
            i++;
         }
         return includedWriters;
      }
      
      private function repositionAvatars() : void
      {
         var i:int = 0;
         var avatar:WritingAvatar = null;
         var currentPosition:Number = 0;
         for(i = 0; i < writingAvatars.numChildren; )
         {
            avatar = WritingAvatar(writingAvatars.getChildAt(i));
            TweenMax.to(avatar,0.1,{"x":currentPosition});
            currentPosition += avatar.width + 5 * app.config.stageScaleY;
            i++;
         }
      }
      
      private function updateLabelStart() : void
      {
         removeDoneWriters();
         TweenMax.to(this,0.3,{"onComplete":updateLabel});
      }
      
      private function updateLabel() : void
      {
         var i:int = 0;
         var chatType:Object = null;
         var avatar:WritingAvatar = null;
         removeDoneWriters();
         var includedWriters:Array = getIncludedWriters();
         for(i = 0; i < this.writingQueue.length; )
         {
            if(includedWriters.indexOf(parseInt(this.writingQueue[i]["node"]["nodePayload"]["chat_type_id"])) < 0)
            {
               chatType = app.chatTypesModel.getTypeById(this.writingQueue[i]["node"]["nodePayload"]["chat_type_id"]);
               if(chatType != null)
               {
                  avatar = new WritingAvatar(chatType);
                  avatar.x = writingAvatars.width + 5 * app.config.stageScaleY;
                  avatar.y = 0;
                  writingAvatars.addChild(avatar);
               }
               else
               {
                  app.log("updateLabel #3");
                  writingLabel.text = app.langModel.getLang("schreibt").replace("%s",app.langModel.getLang(this.writingQueue[i]["chatType"]["name"]));
                  writingAvatars.visible = false;
                  writingLabel.visible = true;
               }
            }
            i++;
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
      
      public function startAnimateCancel(node:Object) : void
      {
         app.log("startAnimateCancel [" + isCanceling + "] " + node.id);
         cancelNode = node;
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
      
      private function onRemovedFromStage(event:Event) : void
      {
         var i:int = 0;
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         TweenLite.killTweensOf(this);
         if(writingQueue != null && writingQueue.length > 0)
         {
            for(i = 0; i < writingQueue.length; )
            {
               clearTimeout(writingQueue[i]["timeout"]);
               i++;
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

