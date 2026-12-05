package de.sponsorads.thesign.view.pages
{
   import com.greensock.TweenLite;
   import de.sponsorads.thesign.view.components.PageContent;
   import de.sponsorads.thesign.view.components.header.BackButton;
   import de.sponsorads.thesign.view.components.header.CurrencyShow;
   import de.sponsorads.thesign.view.components.header.Header;
   import de.sponsorads.thesign.view.components.minigame.Sevengame;
   import de.sponsorads.thesign.view.components.minigame.TurnsLeft;
   import de.sponsorads.thesign.view.components.minigame.TurnsProgress;
   import de.sponsorads.thesign.view.components.minigame.blocks.PlayingBlock;
   import de.sponsorads.thesign.view.components.minigame.popups.PopupAdreward;
   import de.sponsorads.thesign.view.components.minigame.popups.PopupLose;
   import de.sponsorads.thesign.view.components.minigame.popups.PopupLoseWrapper;
   import de.sponsorads.thesign.view.components.minigame.popups.PopupWin;
   import de.sponsorads.thesign.view.components.minigame.popups.PopupWinInfo;
   import de.sponsorads.thesign.view.components.minigame.popups.PopupWinWrapper;
   import flash.utils.setTimeout;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class Minigame extends Page implements IPage
   {
      
      private var header:Header;
      
      private var content:PageContent;
      
      private var backBtn:BackButton;
      
      public var turnsLeft:TurnsLeft;
      
      public var turnsProgress:TurnsProgress;
      
      public var currencyShow:CurrencyShow;
      
      public var sevengame:Sevengame;
      
      private var bg:Image;
      
      public var bgSprite:Sprite;
      
      public var bg_top:Image;
      
      public var bg_center:Image;
      
      public var bg_bottom:Image;
      
      private var latestUnlockCosts:Number = -1;
      
      private var level:Object;
      
      private var gameWon:Boolean = false;
      
      private var currentResult:String = "";
      
      private var popupWinWrapper:PopupWinWrapper;
      
      private var popupLoseWrapper:PopupLoseWrapper;
      
      public function Minigame()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         var bg_center_neededheight:Number = NaN;
         var bg_center_scale:Number = NaN;
         this.removeEventListener("addedToStage",onAddedToStage);
         bg = app.assets.getTextureAsImage("trans");
         bg.width = app.config.stageWidth;
         bg.height = app.config.stageHeight;
         bg.x = 0;
         bg.y = 0;
         bg.touchable = false;
         addChild(bg);
         bgSprite = new Sprite();
         addChild(bgSprite);
         header = new Header(2960685);
         header.x = 0;
         header.y = 0;
         addChild(header);
         content = new PageContent();
         content.x = 0;
         content.y = 0;
         addChild(content);
         bg_top = app.assets.getTextureAsImage("minigame_bg_top_minigame");
         bg_top.width = 1560 * app.config.stageScaleY;
         bg_top.height = 274 * app.config.stageScaleY;
         bg_bottom = app.assets.getTextureAsImage("minigame_bg_bottom");
         bg_bottom.width = 1560 * app.config.stageScaleY;
         bg_bottom.height = 239 * app.config.stageScaleY;
         bg_center = app.assets.getTextureAsImage("minigame_bg_center_minigame");
         bg_center.width = 1560 * app.config.stageScaleY;
         bg_center.height = 521 * app.config.stageScaleY;
         bgSprite.addChild(bg_center);
         bgSprite.addChild(bg_top);
         bgSprite.addChild(bg_bottom);
         bg_top.alignPivot("center","top");
         bg_top.x = app.config.stageWidth * 0.5;
         bg_top.y = 0;
         bg_center.alignPivot("center","top");
         bg_center.x = app.config.stageWidth * 0.5;
         bg_center.y = bg_top.y + bg_top.height;
         backBtn = new BackButton();
         backBtn.x = 20;
         backBtn.y = header.safeSpace;
         header.addChild(backBtn);
         backBtn.setLabel(app.langModel.getLang("Abbrechen"));
         turnsLeft = new TurnsLeft();
         turnsLeft.y = header.safeSpace + 36 * app.config.stageScaleY;
         turnsLeft.touchable = false;
         header.addChild(turnsLeft);
         turnsLeft.alignPivot("center","top");
         turnsLeft.x = app.config.stageWidth * 0.5;
         currencyShow = new CurrencyShow("right");
         header.addChild(currencyShow);
         currencyShow.alignPivot("right","top");
         currencyShow.x = app.config.stageWidth - 15 * app.config.stageScaleY;
         currencyShow.y = header.safeSpace;
         turnsProgress = new TurnsProgress();
         turnsProgress.x = 0;
         turnsProgress.y = header.y + header.height - 19 * app.config.stageScaleY;
         addChild(turnsProgress);
         content.y = turnsProgress.y + turnsProgress.height;
         var contentHeight:Number = app.config.stageHeight - (turnsProgress.height + turnsProgress.y);
         bg_bottom.alignPivot("center","bottom");
         bg_bottom.x = app.config.stageWidth * 0.5;
         bg_bottom.y = contentHeight;
         if(app.config.getSafeSpace() > 0)
         {
            bg_center_neededheight = contentHeight - bg_bottom.height - bg_top.height;
            bg_center_scale = bg_center.height / bg_center_neededheight;
            bg_center.height = bg_center_neededheight;
            bg_center.width += bg_center.width * bg_center_scale;
         }
         bgSprite.x = 0;
         bgSprite.y = turnsProgress.y + turnsProgress.height;
         this.addEventListener("hideIsFinished",hideFinished);
         this.visible = false;
      }
      
      public function setLevel(level:Object) : void
      {
         app.removeEventListener("adHasBeenFinished",rewardAdView);
         this.level = level;
         this.level.turns_current = 0;
         gameWon = false;
         latestUnlockCosts = -1;
         if(sevengame != null)
         {
            app.gamelevelsModel.removeEventListener("gameIsOver",onGameover);
            sevengame.removeEventListener("blockHasDropped",onBlockDropped);
            if(content.contains(sevengame))
            {
               content.removeChild(sevengame);
            }
            sevengame.dispose();
            sevengame = null;
         }
         turnsLeft.setLevel(level);
         turnsProgress.setLevel(level);
         var maxHeight:Number = app.config.stageHeight - content.y;
         sevengame = new Sevengame(level,this);
         sevengame.setMaxHeight(maxHeight);
         content.addChild(sevengame);
         sevengame.addEventListener("blockHasDropped",onBlockDropped);
         app.gamelevelsModel.addEventListener("gameIsOver",onGameover);
         if(app.config.os != "win")
         {
            app.prepareAds();
         }
      }
      
      private function onGameover(evt:Event) : void
      {
         var result:Boolean;
         var result_desc:String;
         app.log("onGameover");
         result = Boolean(evt.data.result);
         result_desc = String(evt.data.result_desc);
         this.latestUnlockCosts = evt.data.unlock_costs;
         currentResult = result_desc;
         gameWon = result;
         if(result)
         {
            setTimeout(showWinPopup,150);
            app.settingsModel.setSetting("game_playing",0);
         }
         else
         {
            switch(result_desc)
            {
               case "NoMovesPossible":
                  TweenLite.to(this,0,{
                     "delay":0,
                     "onComplete":function():void
                     {
                        app.showPopup(app.langModel.getLang("game_error_nospace_popup"),"choice",onFinishNoMovesPossible,null,"minigame");
                     }
                  });
                  break;
               case "NoTurnsLeft":
                  app.gamelevelsModel.buyTurns(level,onBuyTurns);
                  break;
               case "Bomb":
                  app.shake();
                  TweenLite.to(this,0,{
                     "delay":1.5,
                     "onComplete":function():void
                     {
                        app.showPopup(app.langModel.getLang("game_error_admin"),"info",null,null,"minigame");
                     }
                  });
                  setTimeout(onFinishGame,4000);
                  break;
               case "Cancel":
                  app.gamelevelsModel.dispatchGameFinished();
                  app.addPage("ContainerPage");
                  hide("right");
            }
         }
      }
      
      private function onBuyTurns(success:Boolean) : void
      {
         app.log("onBuyTurns " + success);
         if(success)
         {
            this.updateTurnsDisplay();
         }
         else
         {
            onFinishGame();
         }
      }
      
      public function updateTurnsDisplay() : void
      {
         turnsLeft.setTurns();
         turnsProgress.updateProgress();
      }
      
      private function showWinPopup() : void
      {
         app.settingsModel.setSetting("minigame_latestresult","win");
         var popupWinInfo:PopupWinInfo = new PopupWinInfo();
         app.showPopupSprite(popupWinInfo,"info",onWinInfoPopupClosed,{
            "streifenAnimation":true,
            "sound":"spiel-gewonnen",
            "btn_ok":app.langModel.getLang("button_get_reward")
         },"minigame");
      }
      
      private function onWinInfoPopupClosed(result:Boolean) : void
      {
         this.rewardLevel();
         var popupWin:PopupWin = new PopupWin(this.level);
         if(this.popupWinWrapper == null)
         {
            this.popupWinWrapper = new PopupWinWrapper();
            app.addOverlay(this.popupWinWrapper);
         }
         this.popupWinWrapper.show(popupWin,onPopupWinClosed);
      }
      
      private function onFinishNoMovesPossible(success:Boolean) : void
      {
         if(!success)
         {
            this.onFinishGame();
         }
      }
      
      private function onPopupWinClosed(result:Boolean) : void
      {
         if(result)
         {
            if(!app.adsActive() || !app.isAdReady("reward"))
            {
               app.showPopup(app.langModel.getLang("ads_error_novideo"),"info",null,null,"minigame");
            }
            else
            {
               setTimeout(function():void
               {
                  if(app.playAd("reward"))
                  {
                     app.addEventListener("adHasBeenFinished",rewardAdView);
                  }
                  else
                  {
                     app.showPopup(app.langModel.getLang("ads_error_notloaded"),"info",null,null,"minigame");
                  }
               },1000);
            }
         }
         else
         {
            this.checkRatePopup(true);
         }
      }
      
      private function onFinishGame() : void
      {
         if(this.popupWinWrapper != null)
         {
            app.removeOverlay(this.popupWinWrapper);
            this.popupWinWrapper = null;
         }
         app.settingsModel.setSetting("game_playing",0);
         if(!gameWon)
         {
            app.lifeUsed();
            app.gamelevelsModel.addUnlockTries(this.level);
            this.showPopupLose(0.6);
            app.settingsModel.saveEvent({
               "kind":"level_lost",
               "level_id":this.level.id,
               "gamecategory_id":this.level.category_id,
               "reason":this.currentResult
            });
            this.dispatchGameFinished();
         }
         if(app.advertsAds != null)
         {
            app.advertsAds.startInterstitialTimeout();
         }
      }
      
      private function dispatchGameFinished() : void
      {
         app.gamelevelsModel.dispatchGameFinished();
         app.addPage("ContainerPage");
         hide("right");
      }
      
      private function rewardAdView(evt:Event) : void
      {
         app.removeEventListener("adHasBeenFinished",rewardAdView);
         if(evt.data != null && evt.data.result != null && evt.data.result == "success")
         {
            app.settingsModel.saveEvent({
               "kind":"level_reward_ad",
               "level_id":this.level.id,
               "cost":app.gamelevelsModel.getLevelWins(level)
            });
            app.rewardLevelWin(level,1);
            setTimeout(function():void
            {
               var adrewardPopup:PopupAdreward = new PopupAdreward(level);
               app.showPopupSprite(adrewardPopup,"info",checkRatePopup,null,"minigame");
            },2500);
         }
      }
      
      private function checkRatePopup(success:Boolean = true) : void
      {
         var rateGame:Object = app.tutorialsModel.getTutorialByKind("rate_game");
         if(rateGame.status == 0)
         {
            if(app.gamelevelsModel.countEarnedStarsByCatId(level.category_id) >= 3)
            {
               setTimeout(function():void
               {
                  app.showPopup(app.langModel.getLang("rateus_popup_content").replace("%s1",String(app.settingsModel.getSetting("lifes_max"))).replace("%s2",String(int(app.settingsModel.getSetting("lifes_max")) + 1)),"choice",function(success:Boolean):void
                  {
                     rateGame.status = 2;
                     app.tutorialsModel.saveTutorial(rateGame,{"status":2});
                     if(success)
                     {
                        app.gotoStore();
                        app.settingsModel.setSetting("lifes_max",int(app.settingsModel.getSetting("lifes_max")) + 1);
                        if(int(app.settingsModel.getSetting("lifes")) == int(app.settingsModel.getSetting("lifes_max")) - 1)
                        {
                           app.settingsModel.setSetting("lifes",int(app.settingsModel.getSetting("lifes_max")));
                        }
                        app.dispatchLifesChange();
                     }
                  },null,"minigame");
               },2500);
            }
         }
      }
      
      private function rewardLevel(evt:Event = null) : void
      {
         app.gamelevelsModel.saveEarnedStar(level.id);
         app.gamecategoriesModel.resolveActiveCategory();
         if(this.latestUnlockCosts != 0)
         {
            app.rewardLevelWin(level,1);
         }
         app.settingsModel.saveEvent({
            "kind":"level_won",
            "level_id":this.level.id,
            "gamecategory_id":this.level.category_id
         });
         this.dispatchGameFinished();
      }
      
      private function onBlockDropped(evt:Event) : void
      {
         var block:PlayingBlock = PlayingBlock(evt.data);
         turnsLeft.setTurns();
         turnsProgress.updateProgress();
         if(block.mode != "bomb")
         {
            this.checkIfTurnsLeft();
         }
      }
      
      public function checkIfTurnsLeft() : void
      {
         if(this.turnsLeft.turns_max <= level.turns_current)
         {
            sevengame.noTurnsLeft();
         }
      }
      
      public function getColorOption(exclude:Array = null) : uint
      {
         var i:int = 0;
         var j:int = 0;
         var nextOption:Number = NaN;
         var possibleOptions:Array = [];
         var color_pct:Number = 0;
         for(i = 0; i < this.level.colors.length; )
         {
            if(!(exclude != null && exclude.indexOf(uint("0x" + this.level.colors[i]["color"])) >= 0))
            {
               color_pct = app.gamelevelsModel.calcColorPct(this.level,this.level.colors[i]);
               for(j = 0; j < color_pct; )
               {
                  possibleOptions.push(i);
                  j++;
               }
            }
            i++;
         }
         possibleOptions.sort(app.config.randomSort);
         if(possibleOptions.length == 0)
         {
            return uint("0x" + this.level.colors[randomRange(0,this.level.colors.length - 1)]["color"]);
         }
         nextOption = randomRange(0,possibleOptions.length - 1);
         return uint("0x" + this.level.colors[possibleOptions[nextOption]]["color"]);
      }
      
      override public function show(animation:String = "none") : void
      {
         backBtn.addEventListener("backClicked",onGoBack);
         super.show(animation);
      }
      
      override public function hide(direction:String = "none") : void
      {
         backBtn.removeEventListener("backClicked",onGoBack);
         super.hide(direction);
      }
      
      private function hideFinished(evt:Event) : void
      {
         this.visible = false;
      }
      
      private function onGoBack(evt:Event) : void
      {
         backBtn.removeEventListener("backClicked",onGoBack);
         app.playSound("click");
         app.showPopup(app.langModel.getLang("game_end_warning"),"choice",onGoBackResult,null,"minigame");
      }
      
      private function onGoBackResult(success:Boolean) : void
      {
         if(!success)
         {
            backBtn.addEventListener("backClicked",onGoBack);
         }
         else
         {
            app.lifeUsed();
            app.gamelevelsModel.addUnlockTries(this.level);
            app.settingsModel.setSetting("game_playing",0);
            app.settingsModel.saveEvent({
               "kind":"level_lost",
               "level_id":this.level.id,
               "gamecategory_id":this.level.category_id,
               "reason":"cancel"
            });
            this.showPopupLose(0.6);
            app.gamelevelsModel.dispatchGameFinished();
            app.addPage("ContainerPage");
            hide("right");
         }
      }
      
      public function showPopupLose(delay:Number = 0) : void
      {
         app.settingsModel.setSetting("minigame_latestresult","lose");
         setTimeout(function():void
         {
            app.log("showPopupLose");
            var popupLose:PopupLose = new PopupLose(level);
            if(popupLoseWrapper == null)
            {
               popupLoseWrapper = new PopupLoseWrapper();
               app.addOverlay(popupLoseWrapper);
            }
            popupLoseWrapper.show(popupLose,onPopupLoseClosed);
         },delay);
      }
      
      private function onPopupLoseClosed(result:Boolean) : void
      {
         if(result == true)
         {
            if(!app.adsActive() || !app.isAdReady("bonusturns"))
            {
               app.showPopup(app.langModel.getLang("ads_error_novideo"),"info",null,null,"minigame");
            }
            else
            {
               setTimeout(function():void
               {
                  if(app.playAd("bonusturns"))
                  {
                     app.addEventListener("adHasBeenFinished",rewardBonusturnAdView);
                  }
                  else
                  {
                     app.showPopup(app.langModel.getLang("ads_error_notloaded"),"info",null,null,"minigame");
                  }
               },1000);
            }
         }
      }
      
      private function rewardBonusturnAdView(evt:Event) : void
      {
         app.removeEventListener("adHasBeenFinished",rewardBonusturnAdView);
         if(evt.data != null && evt.data.result != null && evt.data.result == "success")
         {
            app.settingsModel.saveEvent({
               "kind":"level_bonusturns_ad",
               "level_id":this.level.id,
               "bonusturns":app.gamelevelsModel.getNextBonusturn(level)
            });
            app.gamelevelsModel.addBonusturns(level);
         }
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         app.removeEventListener("adHasBeenFinished",rewardLevel);
         app.gamelevelsModel.removeEventListener("gameIsOver",onGameover);
         if(turnsLeft != null)
         {
            header.removeChild(turnsLeft);
            turnsLeft.dispose();
            turnsLeft = null;
         }
         if(currencyShow != null)
         {
            header.removeChild(currencyShow);
            currencyShow.dispose();
            currencyShow = null;
         }
         if(sevengame != null)
         {
            content.removeChild(sevengame);
            sevengame.dispose();
            sevengame = null;
         }
         if(turnsProgress != null)
         {
            removeChild(turnsProgress);
            turnsProgress.dispose();
            turnsProgress = null;
         }
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

