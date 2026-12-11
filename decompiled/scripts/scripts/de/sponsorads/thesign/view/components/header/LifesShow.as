package de.sponsorads.thesign.view.components.header
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   import starling.display.Image;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   import utils.countdown.CountdownEvent;
   import utils.countdown.CountdownTimer;
   
   public class LifesShow extends MainView
   {
      
      public static const TIMEOUT_MIN:int = 30000;
      
      private var flatrate:int;
      
      private var countdown:CountdownTimer;
      
      private var timeoutLifeCd:uint;
      
      private var latestRequestTime:int;
      
      private var lifeIcon:Image;
      
      private var lifeLabel:Label;
      
      private var countdownLabel:Label;
      
      public function LifesShow()
      {
         super();
         this.flatrate = int(app.settingsModel.getSetting("heart_flatrate"));
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         lifeIcon = app.assets.getTextureAsImage("life_icon");
         lifeIcon.width = 40 * app.config.stageScaleY;
         lifeIcon.height = 40 * app.config.stageScaleY;
         lifeIcon.x = 0;
         lifeIcon.y = 5 * app.config.stageScaleY;
         addChild(lifeIcon);
         lifeLabel = new Label();
         lifeLabel.x = lifeIcon.x + lifeIcon.width + 10 * app.config.stageScaleY;
         lifeLabel.y = 5 * app.config.stageScaleY;
         lifeLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",40 * app.config.stageScaleY,16777215,"left",-4);
         lifeLabel.textRendererProperties.wordWrap = false;
         addChild(lifeLabel);
         lifeLabel.validate();
         countdownLabel = new Label();
         countdownLabel.x = 107 * app.config.stageScaleY;
         countdownLabel.y = lifeIcon.y + lifeIcon.height;
         countdownLabel.text = "";
         countdownLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",22 * app.config.stageScaleY,16777215,"left",-4);
         countdownLabel.textRendererProperties.wordWrap = false;
         addChild(countdownLabel);
         countdownLabel.validate();
         countdownLabel.alignPivot("center","top");
         countdownLabel.x = this.width * 0.5;
         app.addEventListener("lifeHasChanged",lifesChanged);
         this.addEventListener("touch",onShowLifesOverlay);
         app.addEventListener("networkHasChanged",onNetworkChanged);
         this.timeoutLifeCd = setTimeout(fetchLifeCd,3000);
      }
      
      private function onNetworkChanged(param1:Event) : void
      {
         var _loc2_:Date = null;
         if(param1.data && param1.data.isReachable === true)
         {
            _loc2_ = new Date();
            clearTimeout(timeoutLifeCd);
            if(latestRequestTime + 30000 <= _loc2_.getTime())
            {
               latestRequestTime = _loc2_.getTime();
               this.fetchLifeCd();
            }
            else
            {
               this.timeoutLifeCd = setTimeout(fetchLifeCd,30000);
            }
         }
      }
      
      private function onShowLifesOverlay(param1:TouchEvent) : void
      {
         this.flatrate = int(app.settingsModel.getSetting("heart_flatrate"));
         if(this.flatrate == 1)
         {
            return;
         }
         var _loc2_:Touch = param1.getTouch(this);
         if(_loc2_ != null && _loc2_.phase == "ended")
         {
            this.playSound();
            app.showLifesOverlay();
         }
      }
      
      public function deactivateClickEvents() : void
      {
         this.removeEventListener("touch",onShowLifesOverlay);
      }
      
      public function fetchLifeCd() : void
      {
         clearTimeout(timeoutLifeCd);
         this.flatrate = int(app.settingsModel.getSetting("heart_flatrate"));
         if(this.flatrate != 1)
         {
            app.settingsModel.fetchLifeCd(fetchLifeCdFinish);
         }
      }
      
      private function fetchLifeCdFinish(param1:Object) : void
      {
         var _loc2_:Date = null;
         var _loc5_:int = Math.max(30000,int(app.settingsModel.getSetting("timeout_lifecd")) * 1000);
         clearTimeout(timeoutLifeCd);
         this.timeoutLifeCd = setTimeout(fetchLifeCd,_loc5_);
         var _loc3_:int = int(app.settingsModel.getSetting("lifes"));
         var _loc6_:int = int(app.settingsModel.getSetting("lifes_max"));
         var _loc4_:int = 0;
         if(_loc3_ < _loc6_ && param1 != null)
         {
            if(param1["new_life"] != null && param1["new_life"] > 0)
            {
               _loc4_ = int(param1["new_life"]);
            }
            _loc3_ = Math.round(_loc3_ + _loc4_);
            app.settingsModel.setSetting("lifes",_loc3_);
            if(param1["life_cd"] != null && _loc3_ < _loc6_)
            {
               _loc2_ = new Date();
               this.setCdCountdown(_loc2_.getTime() + param1["life_cd"] * 1000);
            }
            else
            {
               this.removeCdCountdown();
            }
         }
         else
         {
            this.removeCdCountdown();
         }
         setLifes();
      }
      
      public function setCdCountdown(param1:Number) : void
      {
         countdown = new CountdownTimer(param1);
         countdown.addEventListener("countdownUpdate",onCountdownUpdate,false,0,true);
         countdown.addEventListener("countdownComplete",onCountdownComplete,false,0,true);
      }
      
      public function removeCdCountdown() : void
      {
         try
         {
            if(countdown != null)
            {
               countdown.removeEventListener("countdownUpdate",onCountdownUpdate);
               countdown.removeEventListener("countdownComplete",onCountdownComplete);
               countdown.stop();
               countdown = null;
            }
         }
         catch(e:Error)
         {
         }
         countdownLabel.text = "";
      }
      
      public function onCountdownUpdate(param1:CountdownEvent) : void
      {
         if(countdownLabel != null && countdown != null)
         {
            try
            {
               countdownLabel.text = countdown.minutes + ":" + countdown.seconds;
            }
            catch(e:Error)
            {
            }
         }
      }
      
      public function onCountdownComplete(param1:CountdownEvent) : void
      {
         this.removeCdCountdown();
         this.fetchLifeCd();
      }
      
      public function lifesChanged(param1:Event = null) : void
      {
         var _loc3_:int = int(app.settingsModel.getSetting("lifes_max"));
         var _loc2_:int = int(app.settingsModel.getSetting("lifes"));
         setLifes();
         if(_loc3_ == _loc2_)
         {
            clearTimeout(timeoutLifeCd);
            this.removeCdCountdown();
         }
         else if(param1.data.kind == "sub")
         {
            this.fetchLifeCd();
         }
      }
      
      public function setLifes(param1:Event = null) : void
      {
         this.flatrate = int(app.settingsModel.getSetting("heart_flatrate"));
         if(this.flatrate != 1)
         {
            lifeLabel.text = String(app.settingsModel.getSetting("lifes")) + "/" + String(app.settingsModel.getSetting("lifes_max")) + "+";
            lifeLabel.validate();
         }
         else
         {
            lifeLabel.text = app.langModel.getLang("hearts_flatrate");
            lifeLabel.validate();
         }
      }
      
      public function playSound() : void
      {
         app.playSound("click");
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         app.removeEventListener("lifeHasChanged",setLifes);
         this.removeEventListener("touch",onShowLifesOverlay);
         app.removeEventListener("networkHasChanged",onNetworkChanged);
         clearTimeout(timeoutLifeCd);
         clearTimeout(latestRequestTime);
         this.removeCdCountdown();
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

