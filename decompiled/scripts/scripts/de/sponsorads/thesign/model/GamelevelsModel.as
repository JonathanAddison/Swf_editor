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
      
      public function init(data:Array) : void
      {
         this.levels = [];
         var i:int = 0;
         while(i < data.length)
         {
            data[i].goals = data[i].goals != null && data[i].goals != "" ? JSON.parse(data[i].goals) : [];
            data[i].blocks = data[i].blocks != null && data[i].blocks != "" ? JSON.parse(data[i].blocks) : [];
            data[i].colors = data[i].colors != null && data[i].colors != "" ? JSON.parse(data[i].colors) : [];
            data[i].playingfield = data[i].playingfield != null && data[i].playingfield != "" ? JSON.parse(data[i].playingfield) : [];
            data[i].turns_max = data[i].turns_max != null && data[i].turns_max != "" ? JSON.parse(data[i].turns_max) : [];
            data[i].stars_pct = data[i].stars_pct != null && data[i].stars_pct != "" ? JSON.parse(data[i].stars_pct) : [];
            data[i].extrablocks = data[i].extrablocks != null && data[i].extrablocks != "" ? JSON.parse(data[i].extrablocks) : [];
            data[i].tresor_rewards = data[i].tresor_rewards != null && data[i].tresor_rewards != "" ? JSON.parse(data[i].tresor_rewards) : [];
            this.levels.push(data[i]);
            i++;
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
      
      public function dispatchGameover(data:Object) : void
      {
         this.dispatchEventWith("gameIsOver",false,data);
      }
      
      public function dispatchGameRestored() : void
      {
         this.dispatchEventWith("gameIsRestored");
      }
      
      public function dispatchPerkActive(kind:String) : void
      {
         this.dispatchEventWith("perkActivated",false,{"kind":kind});
      }
      
      public function dispatchPerkInactive(kind:String) : void
      {
         this.dispatchEventWith("perkInactive",false,{"kind":kind});
      }
      
      public function getUnlockCost(level:Object) : Number
      {
         var costs:Number = -1;
         if(3 <= level.unlock_tries)
         {
            costs = Math.max(0,10 - 1 * level.unlock_tries);
         }
         return costs;
      }
      
      public function calcColorPct(level:Object, color:Object) : Number
      {
         var color_pct:Number = Number(color.pct);
         if(color.pct_lose != null)
         {
            color_pct += level.unlock_tries * color.pct_lose;
         }
         return color_pct;
      }
      
      public function addUnlockTries(level:Object) : void
      {
         level.unlock_tries += 1;
         this.saveLevel(level,{"unlock_tries":level.unlock_tries});
      }
      
      public function getNextBonusturn(level:Object) : Number
      {
         var bonusturns:Number = 0;
         if(int(app.settingsModel.getSetting("bonusturns_active")) == 0)
         {
            return 0;
         }
         return Number(app.settingsModel.getSetting("bonusturns_amount"));
      }
      
      public function addBonusturns(level:Object) : void
      {
         var nextBonusturns:Number = this.getNextBonusturn(level);
         if(nextBonusturns > 0)
         {
            level.bonusturns += nextBonusturns;
            this.saveLevel(level,{"bonusturns":level.bonusturns});
         }
      }
      
      public function getLevelWins(level:Object) : Number
      {
         var earned_amount:Number = 1;
         if(level == null)
         {
            return 0;
         }
         if(level.stars_earned == 1)
         {
            earned_amount = 1;
         }
         else if(level.stars_earned == 2)
         {
            earned_amount = 2;
         }
         else if(level.stars_earned == 3)
         {
            earned_amount = 3;
         }
         return earned_amount;
      }
      
      public function getCatSkipCosts(category:Object) : Number
      {
         var goal:Number = Number(category.goal);
         var pct_earned:Number = this.getEarnedStarPctByCatId(category.id);
         var pct_current:Number = 0;
         if(category.type == "stars")
         {
            pct_earned = this.countEarnedStarsByCatId(category.id);
            pct_current = Math.round(category.cost_skip * (1 - pct_earned / goal));
         }
         else
         {
            pct_earned = this.getEarnedStarPctByCatId(category.id);
            pct_current = Math.round(category.cost_skip * (1 - pct_earned / goal));
         }
         return Math.max(0,pct_current);
      }
      
      public function buyTurns(level:Object, cb:Function = null) : void
      {
         buyTurnsCb = cb;
         buyTurnsLevel = level;
         if(this.popupBuyturnsWrapper != null)
         {
            app.removeOverlay(this.popupBuyturnsWrapper);
         }
         var popupBuyturns:PopupBuyturns = new PopupBuyturns();
         this.popupBuyturnsWrapper = new PopupBuyturnsWrapper();
         app.addOverlay(this.popupBuyturnsWrapper);
         this.popupBuyturnsWrapper.show(popupBuyturns,this.buyturnsByAds,onBuyTurnsFinish);
      }
      
      private function onBuyTurnsFinish(kind:String) : void
      {
         var turns_amount:int = 0;
         var turns_price:int = 0;
         var buy_success:Boolean = false;
         var level_id:Number = NaN;
         if(kind == "purchase")
         {
            turns_amount = int(app.settingsModel.getSetting("turns_buy_amount"));
            turns_price = int(app.settingsModel.getSetting("turns_buy_price"));
            buy_success = app.changeCurrency(turns_price * -1);
            if(buy_success)
            {
               app.log("buy turns success " + turns_amount);
               level_id = 0;
               if(buyTurnsLevel)
               {
                  level_id = int(buyTurnsLevel.id);
                  buyTurnsLevel.turns_current = Math.max(0,buyTurnsLevel.turns_current - turns_amount);
                  app.log("onBuyTurnsFinish set turns " + buyTurnsLevel.turns_current);
               }
               app.settingsModel.saveEvent({
                  "kind":"turns_bought",
                  "level_id":level_id,
                  "turns_amount":turns_amount,
                  "price":turns_price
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
               app.addPendingPurchase("turns",turns_amount,turns_price,retryBuyTurns);
            }
         }
         else if(kind == "ad")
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
      
      private function onBuyturnsAdFinished(evt:Event) : void
      {
         var payload:Object = null;
         var turns_adview:Number = NaN;
         app.log("onBuyturnsAdFinished " + JSON.stringify(evt.data));
         app.removeEventListener("adHasBeenFinished",onBuyturnsAdFinished);
         if(evt.data.result == "success")
         {
            this.buyturnsByAds++;
            payload = {"kind":"turns_adview"};
            if(this.currentLevel)
            {
               payload.level_id = this.currentLevel.id;
            }
            app.settingsModel.saveEvent(payload);
            app.log("onBuyturnsAdFinished this.buyturnsByAds " + this.buyturnsByAds);
            if(buyTurnsLevel)
            {
               turns_adview = Number(app.settingsModel.getSetting("turns_adview"));
               buyTurnsLevel.turns_current = Math.max(0,buyTurnsLevel.turns_current - turns_adview);
               app.log("onBuyturnsAdFinished turns_adview " + turns_adview);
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
      
      public function retryBuyTurns(success:Boolean) : void
      {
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
      
      public function getTurnsMax(level:Object) : Number
      {
         var turns_max:Number = 0;
         for(var i:int in level.turns_max)
         {
            if(level.turns_max[i].round <= level.stars_earned)
            {
               turns_max = Number(level.turns_max[i].value);
            }
         }
         return turns_max + level.bonusturns;
      }
      
      public function saveEarnedStar(level_id:int) : void
      {
         var i:int = 0;
         for(i = 0; i < _levels.length; )
         {
            if(_levels[i].id == level_id)
            {
               _levels[i].stars_earned = Math.min(_levels[i].stars_max,_levels[i].stars_earned + 1);
               _levels[i].unlock_tries = 0;
               _levels[i].bonusturns = 0;
               this.saveLevel(_levels[i],{
                  "stars_earned":_levels[i].stars_earned,
                  "unlock_tries":0,
                  "bonusturns":0
               });
            }
            i++;
         }
      }
      
      public function getNextStarPct(level_id:int) : Number
      {
         var i:int = 0;
         var nextPct:Number = 0;
         for(i = 0; i < _levels.length; )
         {
            if(_levels[i].id == level_id && _levels[i].stars_pct != null && getQualifiedClassName(_levels[i].stars_pct) != "Array")
            {
               for each(var star:Object in _levels[i].stars_pct)
               {
                  if(star.star == _levels[i].stars_earned + 1)
                  {
                     nextPct = Number(star.pct);
                     break;
                  }
               }
            }
            i++;
         }
         return nextPct;
      }
      
      public function getMaxPctByCatId(cat_id:int) : Number
      {
         var i:int = 0;
         var pct_max:Number = 0;
         for(i = 0; i < _levels.length; )
         {
            if(_levels[i].category_id == cat_id)
            {
               if(_levels[i].stars_pct != null && getQualifiedClassName(_levels[i].stars_pct) != "Array")
               {
                  for each(var star_pct:Object in _levels[i].stars_pct)
                  {
                     pct_max += Number(star_pct.pct);
                  }
               }
            }
            i++;
         }
         return pct_max;
      }
      
      public function getEarnedStarPctByCatId(cat_id:int) : int
      {
         var i:int = 0;
         var stars_earned:int = 0;
         var stars_max:int = 0;
         for(i = 0; i < _levels.length; )
         {
            if(_levels[i].category_id == cat_id)
            {
               stars_earned += _levels[i].stars_earned;
               stars_max += _levels[i].stars_max;
            }
            i++;
         }
         return Math.round(stars_earned / stars_max * 100);
      }
      
      public function countEarnedStarsByCatId(cat_id:int) : int
      {
         var i:int = 0;
         var stars_earned:int = 0;
         for(i = 0; i < _levels.length; )
         {
            if(_levels[i].category_id == cat_id)
            {
               stars_earned += _levels[i].stars_earned;
            }
            i++;
         }
         return stars_earned;
      }
      
      public function countMaxStarsByCatId(cat_id:int) : int
      {
         var i:int = 0;
         var stars_max:int = 0;
         for(i = 0; i < _levels.length; )
         {
            if(_levels[i].category_id == cat_id)
            {
               stars_max += _levels[i].stars_max;
            }
            i++;
         }
         return stars_max;
      }
      
      public function isCatRewardReady(category:Object) : Boolean
      {
         var pct_max:Number = 0;
         var pct_earned:Number = this.getEarnedStarPctByCatId(category.id);
         if(category.type == "stars")
         {
            pct_max = 100;
            pct_earned = this.getEarnedStarPctByCatId(category.id);
         }
         else
         {
            pct_max = 100;
            this.getMaxPctByCatId(category.id);
            pct_earned = this.getEarnedStarPctByCatId(category.id);
         }
         if(Math.round(pct_max) <= Math.round(pct_earned))
         {
            return true;
         }
         return false;
      }
      
      public function getLevelsByCategoryId(category_id:int) : Array
      {
         var i:int = 0;
         var levelsTmp:Array = [];
         for(i = 0; i < this.levels.length; )
         {
            if(this.levels[i].category_id == category_id)
            {
               levelsTmp.push(this.levels[i]);
            }
            i++;
         }
         return levelsTmp;
      }
      
      public function getLevelById(id:int) : Object
      {
         var i:int = 0;
         for(i = 0; i < this.levels.length; )
         {
            if(this.levels[i].id == id)
            {
               return this.levels[i];
            }
            i++;
         }
         return null;
      }
      
      public function onExecFinish(id:int = 0) : void
      {
         dispatchEventWith("modelWasUpdated");
      }
      
      public function saveLevel(level:Object, data:Object) : void
      {
         var stmt:String = "UPDATE gamelevels SET ";
         var started:Boolean = false;
         for(var dIndex:String in data)
         {
            if(started)
            {
               stmt += ", ";
            }
            stmt += dIndex + " = \'" + data[dIndex] + "\'";
            started = true;
         }
         stmt += " WHERE id = " + level.id;
         app.db.query(stmt);
      }
      
      public function get levels() : Array
      {
         return _levels;
      }
      
      public function set levels(value:Array) : void
      {
         _levels = value;
      }
   }
}

