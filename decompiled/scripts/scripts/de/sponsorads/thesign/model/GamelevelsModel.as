package de.sponsorads.thesign.model
{
   import de.sponsorads.thesign.view.components.minigame.popups.PopupBuyturns;
   import de.sponsorads.thesign.view.components.minigame.popups.PopupBuyturnsWrapper;
   import flash.utils.getQualifiedClassName;
   import flash.utils.setTimeout;
   import starling.events.Event;
   
   public final class GamelevelsModel extends MainModel
   {
      
      public static const UPDATE:String = "modelWasUpdated";
      
      public static const INIT:String = "modelWasInitiated";
      
      public static const GAME_STARTED:String = "gameWasStarted";
      
      public static const GAME_FINISHED:String = "gameWasFinished";
      
      public static const GAME_OVER:String = "gameIsOver";
      
      public static const GAME_RESTORED:String = "gameIsRestored";
      
      public static const PERK_ACTIVE:String = "perkActivated";
      
      public static const PERK_INACTIVE:String = "perkInactive";
      
      private var _levels:Array;
      
      public var currentLevel:Object;
      
      public var buyturnsByAds:int = 0;
      
      private var popupBuyturnsWrapper:PopupBuyturnsWrapper;
      
      private var buyTurnsCb:Function;
      
      private var buyTurnsLevel:Object;
      
      public function GamelevelsModel()
      {
         super();
         app.db.query("SELECT * FROM gamelevels ORDER BY sort ASC, category_id ASC",init);
      }
      
      public function init(param1:Array) : void
      {
         this.levels = [];
         var _loc2_:int = 0;
         while(_loc2_ < param1.length)
         {
            param1[_loc2_].goals = param1[_loc2_].goals != null && param1[_loc2_].goals != "" ? JSON.parse(param1[_loc2_].goals) : [];
            param1[_loc2_].blocks = param1[_loc2_].blocks != null && param1[_loc2_].blocks != "" ? JSON.parse(param1[_loc2_].blocks) : [];
            param1[_loc2_].colors = param1[_loc2_].colors != null && param1[_loc2_].colors != "" ? JSON.parse(param1[_loc2_].colors) : [];
            param1[_loc2_].playingfield = param1[_loc2_].playingfield != null && param1[_loc2_].playingfield != "" ? JSON.parse(param1[_loc2_].playingfield) : [];
            param1[_loc2_].turns_max = param1[_loc2_].turns_max != null && param1[_loc2_].turns_max != "" ? JSON.parse(param1[_loc2_].turns_max) : [];
            param1[_loc2_].stars_pct = param1[_loc2_].stars_pct != null && param1[_loc2_].stars_pct != "" ? JSON.parse(param1[_loc2_].stars_pct) : [];
            param1[_loc2_].extrablocks = param1[_loc2_].extrablocks != null && param1[_loc2_].extrablocks != "" ? JSON.parse(param1[_loc2_].extrablocks) : [];
            param1[_loc2_].tresor_rewards = param1[_loc2_].tresor_rewards != null && param1[_loc2_].tresor_rewards != "" ? JSON.parse(param1[_loc2_].tresor_rewards) : [];
            this.levels.push(param1[_loc2_]);
            _loc2_++;
         }
         dispatchEventWith("modelWasInitiated");
      }
      
      public function dispatchGameStarted() : void
      {
         this.dispatchEventWith("gameWasStarted");
      }
      
      public function dispatchGameFinished() : void
      {
         this.dispatchEventWith("gameWasFinished");
      }
      
      public function dispatchGameover(param1:Object) : void
      {
         this.dispatchEventWith("gameIsOver",false,param1);
      }
      
      public function dispatchGameRestored() : void
      {
         this.dispatchEventWith("gameIsRestored");
      }
      
      public function dispatchPerkActive(param1:String) : void
      {
         this.dispatchEventWith("perkActivated",false,{"kind":param1});
      }
      
      public function dispatchPerkInactive(param1:String) : void
      {
         this.dispatchEventWith("perkInactive",false,{"kind":param1});
      }
      
      public function getUnlockCost(param1:Object) : Number
      {
         var _loc2_:Number = -1;
         if(3 <= param1.unlock_tries)
         {
            _loc2_ = Math.max(0,10 - 1 * param1.unlock_tries);
         }
         return _loc2_;
      }
      
      public function calcColorPct(param1:Object, param2:Object) : Number
      {
         var _loc3_:Number = Number(param2.pct);
         if(param2.pct_lose != null)
         {
            _loc3_ += param1.unlock_tries * param2.pct_lose;
         }
         return _loc3_;
      }
      
      public function addUnlockTries(param1:Object) : void
      {
         param1.unlock_tries += 1;
         this.saveLevel(param1,{"unlock_tries":param1.unlock_tries});
      }
      
      public function getNextBonusturn(param1:Object) : Number
      {
         var _loc2_:Number = 0;
         if(int(app.settingsModel.getSetting("bonusturns_active")) == 0)
         {
            return 0;
         }
         return Number(app.settingsModel.getSetting("bonusturns_amount"));
      }
      
      public function addBonusturns(param1:Object) : void
      {
         var _loc2_:Number = this.getNextBonusturn(param1);
         if(_loc2_ > 0)
         {
            param1.bonusturns += _loc2_;
            this.saveLevel(param1,{"bonusturns":param1.bonusturns});
         }
      }
      
      public function getLevelWins(param1:Object) : Number
      {
         var _loc2_:Number = 1;
         if(param1 == null)
         {
            return 0;
         }
         if(param1.stars_earned == 1)
         {
            _loc2_ = 1;
         }
         else if(param1.stars_earned == 2)
         {
            _loc2_ = 2;
         }
         else if(param1.stars_earned == 3)
         {
            _loc2_ = 3;
         }
         return _loc2_;
      }
      
      public function getCatSkipCosts(param1:Object) : Number
      {
         var _loc2_:Number = Number(param1.goal);
         var _loc3_:Number = this.getEarnedStarPctByCatId(param1.id);
         var _loc4_:Number = 0;
         if(param1.type == "stars")
         {
            _loc3_ = this.countEarnedStarsByCatId(param1.id);
            _loc4_ = Math.round(param1.cost_skip * (1 - _loc3_ / _loc2_));
         }
         else
         {
            _loc3_ = this.getEarnedStarPctByCatId(param1.id);
            _loc4_ = Math.round(param1.cost_skip * (1 - _loc3_ / _loc2_));
         }
         return Math.max(0,_loc4_);
      }
      
      public function buyTurns(param1:Object, param2:Function = null) : void
      {
         buyTurnsCb = param2;
         buyTurnsLevel = param1;
         if(this.popupBuyturnsWrapper != null)
         {
            app.removeOverlay(this.popupBuyturnsWrapper);
         }
         var _loc3_:PopupBuyturns = new PopupBuyturns();
         this.popupBuyturnsWrapper = new PopupBuyturnsWrapper();
         app.addOverlay(this.popupBuyturnsWrapper);
         this.popupBuyturnsWrapper.show(_loc3_,this.buyturnsByAds,onBuyTurnsFinish);
      }
      
      private function onBuyTurnsFinish(param1:String) : void
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc2_:Boolean = false;
         var _loc5_:Number = NaN;
         if(param1 == "purchase")
         {
            _loc3_ = int(app.settingsModel.getSetting("turns_buy_amount"));
            _loc4_ = int(app.settingsModel.getSetting("turns_buy_price"));
            _loc2_ = app.changeCurrency(_loc4_ * -1);
            if(_loc2_)
            {
               app.log("buy turns success " + _loc3_);
               _loc5_ = 0;
               if(buyTurnsLevel)
               {
                  _loc5_ = int(buyTurnsLevel.id);
                  buyTurnsLevel.turns_current = Math.max(0,buyTurnsLevel.turns_current - _loc3_);
                  app.log("onBuyTurnsFinish set turns " + buyTurnsLevel.turns_current);
               }
               app.settingsModel.saveEvent({
                  "kind":"turns_bought",
                  "level_id":_loc5_,
                  "turns_amount":_loc3_,
                  "price":_loc4_
               });
               dispatchGameRestored();
               if(buyTurnsCb != null)
               {
                  buyTurnsCb(true);
                  buyTurnsCb = null;
                  buyTurnsLevel = null;
               }
            }
            else
            {
               app.addPendingPurchase("turns",_loc3_,_loc4_,retryBuyTurns);
            }
         }
         else if(param1 == "ad")
         {
            if(!app.isAdReady("bonusturns"))
            {
               app.showPopup(app.langModel.getLang("ads_novideo"),"info",null,null,"minigame");
            }
            else
            {
               app.addEventListener("adHasBeenFinished",onBuyturnsAdFinished);
               app.playAd("bonusturns");
            }
         }
         else
         {
            app.log("onBuyTurnsFinish cancel");
            if(buyTurnsCb != null)
            {
               buyTurnsCb(false);
               buyTurnsCb = null;
               buyTurnsLevel = null;
            }
         }
      }
      
      private function onBuyturnsAdFinished(param1:Event) : void
      {
         var _loc2_:Object = null;
         var _loc3_:Number = NaN;
         app.log("onBuyturnsAdFinished " + JSON.stringify(param1.data));
         app.removeEventListener("adHasBeenFinished",onBuyturnsAdFinished);
         if(param1.data.result == "success")
         {
            this.buyturnsByAds++;
            _loc2_ = {"kind":"turns_adview"};
            if(this.currentLevel)
            {
               _loc2_.level_id = this.currentLevel.id;
            }
            app.settingsModel.saveEvent(_loc2_);
            app.log("onBuyturnsAdFinished this.buyturnsByAds " + this.buyturnsByAds);
            if(buyTurnsLevel)
            {
               _loc3_ = Number(app.settingsModel.getSetting("turns_adview"));
               buyTurnsLevel.turns_current = Math.max(0,buyTurnsLevel.turns_current - _loc3_);
               app.log("onBuyturnsAdFinished turns_adview " + _loc3_);
            }
            dispatchGameRestored();
            if(buyTurnsCb != null)
            {
               app.log("buyTurnsCb exists");
               buyTurnsCb(true);
               buyTurnsCb = null;
               buyTurnsLevel = null;
            }
         }
         else if(buyTurnsCb != null)
         {
            buyTurnsCb(false);
            buyTurnsCb = null;
            buyTurnsLevel = null;
         }
      }
      
      public function retryBuyTurns(param1:Boolean) : void
      {
         var success:Boolean = param1;
         if(success)
         {
            setTimeout(function():void
            {
               onBuyTurnsFinish("purchase");
            },1000);
         }
         else if(buyTurnsCb != null)
         {
            buyTurnsCb(false);
            buyTurnsCb = null;
            buyTurnsLevel = null;
         }
      }
      
      public function getTurnsMax(param1:Object) : Number
      {
         var _loc2_:Number = 0;
         for(var _loc3_:int in param1.turns_max)
         {
            if(param1.turns_max[_loc3_].round <= param1.stars_earned)
            {
               _loc2_ = Number(param1.turns_max[_loc3_].value);
            }
         }
         return _loc2_ + param1.bonusturns;
      }
      
      public function saveEarnedStar(param1:int) : void
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < _levels.length)
         {
            if(_levels[_loc2_].id == param1)
            {
               _levels[_loc2_].stars_earned = Math.min(_levels[_loc2_].stars_max,_levels[_loc2_].stars_earned + 1);
               _levels[_loc2_].unlock_tries = 0;
               _levels[_loc2_].bonusturns = 0;
               this.saveLevel(_levels[_loc2_],{
                  "stars_earned":_levels[_loc2_].stars_earned,
                  "unlock_tries":0,
                  "bonusturns":0
               });
            }
            _loc2_++;
         }
      }
      
      public function getNextStarPct(param1:int) : Number
      {
         var _loc4_:int = 0;
         var _loc3_:Number = 0;
         _loc4_ = 0;
         while(_loc4_ < _levels.length)
         {
            if(_levels[_loc4_].id == param1 && _levels[_loc4_].stars_pct != null && getQualifiedClassName(_levels[_loc4_].stars_pct) != "Array")
            {
               for each(var _loc2_:Object in _levels[_loc4_].stars_pct)
               {
                  if(_loc2_.star == _levels[_loc4_].stars_earned + 1)
                  {
                     _loc3_ = Number(_loc2_.pct);
                     break;
                  }
               }
            }
            _loc4_++;
         }
         return _loc3_;
      }
      
      public function getMaxPctByCatId(param1:int) : Number
      {
         var _loc3_:int = 0;
         var _loc4_:Number = 0;
         _loc3_ = 0;
         while(_loc3_ < _levels.length)
         {
            if(_levels[_loc3_].category_id == param1)
            {
               if(_levels[_loc3_].stars_pct != null && getQualifiedClassName(_levels[_loc3_].stars_pct) != "Array")
               {
                  for each(var _loc2_:Object in _levels[_loc3_].stars_pct)
                  {
                     _loc4_ += Number(_loc2_.pct);
                  }
               }
            }
            _loc3_++;
         }
         return _loc4_;
      }
      
      public function getEarnedStarPctByCatId(param1:int) : int
      {
         var _loc2_:int = 0;
         var _loc4_:int = 0;
         var _loc3_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < _levels.length)
         {
            if(_levels[_loc2_].category_id == param1)
            {
               _loc4_ += _levels[_loc2_].stars_earned;
               _loc3_ += _levels[_loc2_].stars_max;
            }
            _loc2_++;
         }
         return Math.round(_loc4_ / _loc3_ * 100);
      }
      
      public function countEarnedStarsByCatId(param1:int) : int
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < _levels.length)
         {
            if(_levels[_loc2_].category_id == param1)
            {
               _loc3_ += _levels[_loc2_].stars_earned;
            }
            _loc2_++;
         }
         return _loc3_;
      }
      
      public function countMaxStarsByCatId(param1:int) : int
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < _levels.length)
         {
            if(_levels[_loc2_].category_id == param1)
            {
               _loc3_ += _levels[_loc2_].stars_max;
            }
            _loc2_++;
         }
         return _loc3_;
      }
      
      public function isCatRewardReady(param1:Object) : Boolean
      {
         var _loc3_:Number = 0;
         var _loc2_:Number = this.getEarnedStarPctByCatId(param1.id);
         if(param1.type == "stars")
         {
            _loc3_ = 100;
            _loc2_ = this.getEarnedStarPctByCatId(param1.id);
         }
         else
         {
            _loc3_ = 100;
            this.getMaxPctByCatId(param1.id);
            _loc2_ = this.getEarnedStarPctByCatId(param1.id);
         }
         if(Math.round(_loc3_) <= Math.round(_loc2_))
         {
            return true;
         }
         return false;
      }
      
      public function getLevelsByCategoryId(param1:int) : Array
      {
         var _loc2_:int = 0;
         var _loc3_:Array = [];
         _loc2_ = 0;
         while(_loc2_ < this.levels.length)
         {
            if(this.levels[_loc2_].category_id == param1)
            {
               _loc3_.push(this.levels[_loc2_]);
            }
            _loc2_++;
         }
         return _loc3_;
      }
      
      public function getLevelById(param1:int) : Object
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < this.levels.length)
         {
            if(this.levels[_loc2_].id == param1)
            {
               return this.levels[_loc2_];
            }
            _loc2_++;
         }
         return null;
      }
      
      public function onExecFinish(param1:int = 0) : void
      {
         dispatchEventWith("modelWasUpdated");
      }
      
      public function saveLevel(param1:Object, param2:Object) : void
      {
         var _loc5_:String = "UPDATE gamelevels SET ";
         var _loc4_:Boolean = false;
         for(var _loc3_:String in param2)
         {
            if(_loc4_)
            {
               _loc5_ += ", ";
            }
            _loc5_ += _loc3_ + " = \'" + param2[_loc3_] + "\'";
            _loc4_ = true;
         }
         _loc5_ += " WHERE id = " + param1.id;
         app.db.query(_loc5_);
      }
      
      public function get levels() : Array
      {
         return _levels;
      }
      
      public function set levels(param1:Array) : void
      {
         _levels = param1;
      }
   }
}

