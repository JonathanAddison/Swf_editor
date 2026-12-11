package de.sponsorads.thesign.view.components.minigame
{
   import de.sponsorads.thesign.view.MainView;
   import de.sponsorads.thesign.view.components.minigame.blocks.PlayingBlock;
   import de.sponsorads.thesign.view.components.minigame.boosts.BlockBoost;
   import de.sponsorads.thesign.view.components.minigame.boosts.BombBoost;
   import de.sponsorads.thesign.view.components.minigame.boosts.Boost;
   import de.sponsorads.thesign.view.components.minigame.boosts.KeyBoost;
   import de.sponsorads.thesign.view.components.minigame.popups.PopupGoal;
   import de.sponsorads.thesign.view.components.minigame.popups.PopupGoalWrapper;
   import de.sponsorads.thesign.view.components.minigame.popups.PopupTutorial;
   import de.sponsorads.thesign.view.pages.Minigame;
   import feathers.controls.Label;
   import feathers.controls.text.BitmapFontTextRenderer;
   import feathers.core.ITextRenderer;
   import feathers.text.BitmapFontTextFormat;
   import flash.utils.setTimeout;
   import starling.display.Image;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   
   public class Sevengame extends MainView
   {
      
      public static const BLOCK_DROPPED:String = "blockHasDropped";
      
      public static const BLOCK_SIZE:Number = 56;
      
      public static const BLOCK_PADDING:Number = 3;
      
      public static const BLOCK_ALPHA:Number = 1;
      
      public static const BLOCK_ALPHA_LIST:Number = 1;
      
      public static const BLOCK_ALPHA_DRAG:Number = 0.7;
      
      public static const TURNS_WARNING_COLOR:uint = 15925248;
      
      public static const TURNS_WARNING_PCT:Number = 0.2;
      
      public static const COLORS:Object = {
         3641070:{
            "hue":0,
            "brightness":0,
            "tint":3976933,
            "block_texture":"game_block_blau",
            "perk_texture":"perk_textbg_blau",
            "perk_title_color":0
         },
         8180656:{
            "hue":0,
            "brightness":0,
            "tint":5301175,
            "block_texture":"game_block_gruen",
            "perk_texture":"perk_textbg_gruen",
            "perk_title_color":0
         },
         14856813:{
            "hue":0,
            "brightness":0,
            "tint":15986562,
            "block_texture":"game_block_gelb",
            "perk_texture":"perk_textbg_gelb",
            "perk_title_color":0
         },
         11300322:{
            "hue":0,
            "brightness":0,
            "tint":15773179,
            "block_texture":"game_block_lila",
            "perk_texture":"perk_textbg_lila",
            "perk_title_color":0
         },
         14839172:{
            "hue":0,
            "brightness":0,
            "tint":16749543,
            "block_texture":"game_block_rot",
            "perk_texture":"perk_textbg_rot",
            "perk_title_color":0
         }
      };
      
      private var maxHeight:Number;
      
      private var level:Object;
      
      public var gameover:String = "";
      
      private var minigameParent:Minigame;
      
      public var bombs:Array;
      
      private var avatarImageLabel:Label;
      
      public var extrablocks:Object;
      
      public var tresorRewards:Object;
      
      private var gameGoals:GameGoals;
      
      public var playingField:PlayingField;
      
      public var choiceList:ChoiceList;
      
      public var popGoalWrapper:PopupGoalWrapper;
      
      public var blockBoostLine:Image;
      
      public var blockBoost:BlockBoost;
      
      public var bombBoostLine:Image;
      
      public var bombBoost:BombBoost;
      
      public var keyBoostLine:Image;
      
      public var keyBoost:KeyBoost;
      
      private var sprechblase_rechts:Sprechblase;
      
      private var sprechblase_links:Sprechblase;
      
      public function Sevengame(param1:Object, param2:Minigame)
      {
         super();
         this.minigameParent = param2;
         this.level = param1;
         this.extrablocks = JSON.parse(JSON.stringify(param1.extrablocks));
         this.tresorRewards = param1.tresor_rewards;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         var goals:Array;
         var i:int;
         var linegoal:Object;
         var blocktype:String;
         var extrablock:String;
         var colors:Array;
         var colorIndex:int;
         var event:Event = param1;
         this.removeEventListener("addedToStage",onAddedToStage);
         bombs = [];
         goals = [];
         i = 0;
         while(i < this.level.goals.length)
         {
            if(!(this.level.goals[i].color is uint))
            {
               this.level.goals[i].color = uint("0x" + this.level.goals[i].color);
            }
            this.level.goals[i].kind = "playingblock";
            goals.push(this.level.goals[i]);
            i = i + 1;
         }
         avatarImageLabel = new Label();
         avatarImageLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         avatarImageLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",36 * app.config.stageScaleY,13544701,"center",7);
         avatarImageLabel.textRendererProperties.wordWrap = false;
         avatarImageLabel.text = String(app.gamecategoriesModel.getCurrentHackerstufe());
         avatarImageLabel.touchable = false;
         addChild(avatarImageLabel);
         avatarImageLabel.validate();
         avatarImageLabel.alignPivot("center","top");
         avatarImageLabel.x = app.config.stageWidth * 0.5;
         avatarImageLabel.y = 215 * app.config.stageScaleY;
         keyBoostLine = app.assets.getTextureAsImage("minigame_perk_linie");
         keyBoostLine.width = 130 * app.config.stageScaleY;
         keyBoostLine.height = 3 * app.config.stageScaleY;
         keyBoostLine.x = app.config.stageWidth * 0.5 + 80 * app.config.stageScaleY;
         keyBoostLine.y = 60 * app.config.stageScaleY;
         keyBoostLine.rotation = app.config.degreesToRadians(-5);
         addChild(keyBoostLine);
         keyBoost = new KeyBoost();
         addChild(keyBoost);
         keyBoost.x = app.config.stageWidth * 0.5 + 210 * app.config.stageScaleY;
         keyBoost.y = 20 * app.config.stageScaleY;
         keyBoost.addEventListener("touch",onBoostTouched);
         bombBoostLine = app.assets.getTextureAsImage("minigame_perk_linie");
         bombBoostLine.width = 100 * app.config.stageScaleY;
         bombBoostLine.height = 3 * app.config.stageScaleY;
         bombBoostLine.x = app.config.stageWidth * 0.5 + 80 * app.config.stageScaleY;
         bombBoostLine.y = 123 * app.config.stageScaleY;
         bombBoostLine.rotation = app.config.degreesToRadians(0);
         addChild(bombBoostLine);
         bombBoost = new BombBoost();
         bombBoost.x = app.config.stageWidth * 0.5 + 180 * app.config.stageScaleY;
         bombBoost.y = keyBoost.y + keyBoost.height + 10 * app.config.stageScaleY;
         addChild(bombBoost);
         bombBoost.addEventListener("touch",onBoostTouched);
         blockBoostLine = app.assets.getTextureAsImage("minigame_perk_linie");
         blockBoostLine.width = 130 * app.config.stageScaleY;
         blockBoostLine.height = 3 * app.config.stageScaleY;
         blockBoostLine.x = app.config.stageWidth * 0.5 + 85 * app.config.stageScaleY;
         blockBoostLine.y = 175 * app.config.stageScaleY;
         blockBoostLine.rotation = app.config.degreesToRadians(7);
         addChild(blockBoostLine);
         blockBoost = new BlockBoost();
         blockBoost.x = app.config.stageWidth * 0.5 + 210 * app.config.stageScaleY;
         blockBoost.y = bombBoost.y + bombBoost.height + 4 * app.config.stageScaleY;
         addChild(blockBoost);
         blockBoost.addEventListener("touch",onBoostTouched);
         this.playingField = new PlayingField(this.level);
         this.addChild(this.playingField);
         this.playingField.alignPivot("center","center");
         this.playingField.x = app.config.stageWidth * 0.5;
         if(app.config.getSafeSpace() > 0)
         {
            this.playingField.y = minigameParent.bg_center.y + minigameParent.bg_center.height * 0.42 + app.config.getSafeSpace();
         }
         else
         {
            this.playingField.y = minigameParent.bg_center.y + minigameParent.bg_center.height * 0.5;
         }
         this.choiceList = new ChoiceList(this.level,this.level.blocks);
         this.addChild(this.choiceList);
         this.choiceList.x = 0;
         this.choiceList.y = maxHeight - this.choiceList.height;
         this.choiceList.addEventListener("blockHasDropped",onBlockDropped);
         this.choiceList.addEventListener("blockHasUnlocked",onBlockUnlocked);
         linegoal = {
            "kind":"lineblock",
            "amount":0
         };
         for(blocktype in this.extrablocks)
         {
            for(extrablock in this.extrablocks[blocktype])
            {
               if(blocktype == "lineblock")
               {
                  linegoal.amount += 1;
                  this.playingField.setExtrablock(this.extrablocks[blocktype][extrablock],blocktype);
               }
               else if(blocktype == "bomb")
               {
                  this.extrablocks[blocktype][extrablock].used = false;
                  bombs.push(this.extrablocks[blocktype][extrablock]);
               }
               else if(blocktype == "numblock" || blocktype == "perks" || blocktype == "tresor")
               {
                  this.playingField.setExtrablock(this.extrablocks[blocktype][extrablock],blocktype);
               }
            }
         }
         colors = this.level.colors.sort(app.config.randomSort);
         colorIndex = 0;
         if(playingField.perkBomb != null)
         {
            playingField.perkBomb.setColor(uint("0x" + colors[colorIndex]["color"]));
            if(colors.length > colorIndex + 1)
            {
               colorIndex = colorIndex + 1;
            }
         }
         if(playingField.perkKey != null)
         {
            playingField.perkKey.setColor(uint("0x" + colors[colorIndex]["color"]));
            if(colors.length > colorIndex + 1)
            {
               colorIndex = colorIndex + 1;
            }
         }
         if(playingField.perkLightning != null)
         {
            playingField.perkLightning.setColor(uint("0x" + colors[colorIndex]["color"]));
         }
         if(linegoal.amount > 0)
         {
            goals.push(linegoal);
         }
         this.gameGoals = new GameGoals(goals);
         this.gameGoals.x = 20 * app.config.stageScaleY;
         this.gameGoals.y = 20 * app.config.stageScaleY;
         this.addChild(this.gameGoals);
         sprechblase_rechts = new Sprechblase("right");
         addChild(sprechblase_rechts);
         sprechblase_rechts.x = 90 * app.config.stageScaleY;
         sprechblase_rechts.y = 40 * app.config.stageScaleY;
         sprechblase_links = new Sprechblase("left");
         addChild(sprechblase_links);
         sprechblase_links.x = app.config.stageWidth * 0.5 + 75 * app.config.stageScaleY;
         sprechblase_links.y = 40 * app.config.stageScaleY;
         this.setNewBombs();
         this.startGame();
         app.gamelevelsModel.addEventListener("perkActivated",onPerkActive);
         app.gamelevelsModel.addEventListener("perkInactive",onPerkInactive);
         app.gamelevelsModel.addEventListener("gameIsRestored",onGameRestored);
      }
      
      private function onAvatarImageTouched(param1:TouchEvent) : void
      {
         var _loc2_:Touch = param1.getTouch(this);
         if(_loc2_ != null)
         {
            if(_loc2_.phase == "ended")
            {
               app.showPopup(app.langModel.getLang("aktuelle_hackerstufe").replace("%s",this.avatarImageLabel.text),"info",null,null,"minigame");
            }
         }
      }
      
      private function onBoostTouched(param1:TouchEvent) : void
      {
         var boostSettings:Object;
         var evt:TouchEvent = param1;
         var touch:Touch = evt.getTouch(this);
         var target:Boost = Boost(evt.currentTarget);
         if(touch != null)
         {
            if(touch.phase == "ended")
            {
               if(!target.isActivated)
               {
                  app.showPopup(app.langModel.getLang("hackerstufe_zugering"),"info",null,null,"minigame");
                  return;
               }
               switch(target.type)
               {
                  case "key":
                     boostSettings = app.gameboostsModel.getBoostByType("key");
                     if(boostSettings.amount <= 0)
                     {
                        app.showBoostKeyOverlay();
                     }
                     else
                     {
                        app.showPopup(app.langModel.getLang("block_entsperren"),"info",null,null,"minigame");
                     }
                     break;
                  case "bomb":
                     boostSettings = app.gameboostsModel.getBoostByType("bomb");
                     if(boostSettings.amount <= 0)
                     {
                        app.showBoostBombOverlay();
                     }
                     else
                     {
                        app.showPopup(app.langModel.getLang("bombhack_use"),"choice",function(param1:Boolean):void
                        {
                           var _loc2_:Boolean = false;
                           if(param1)
                           {
                              _loc2_ = choiceList.resolveBombBoostUsed(3);
                              if(_loc2_)
                              {
                                 app.settingsModel.saveEvent({
                                    "kind":"boost_used",
                                    "boost_kind":"bomb"
                                 });
                                 app.changeBoostAmount("bomb",-1);
                              }
                           }
                        },null,"minigame");
                     }
                     break;
                  case "block":
                     boostSettings = app.gameboostsModel.getBoostByType("block");
                     if(boostSettings.amount <= 0)
                     {
                        app.showBoostBlockOverlay();
                     }
                     else
                     {
                        app.showPopup(app.langModel.getLang("einerhack_use"),"choice",function(param1:Boolean):void
                        {
                           var _loc2_:Boolean = false;
                           if(param1)
                           {
                              _loc2_ = choiceList.resolveBlockBoostUsed();
                              if(_loc2_)
                              {
                                 app.settingsModel.saveEvent({
                                    "kind":"boost_used",
                                    "boost_kind":"block"
                                 });
                                 app.changeBoostAmount("block",-1);
                              }
                           }
                        },null,"minigame");
                     }
               }
            }
         }
      }
      
      private function startGame() : void
      {
         if(app.advertsAds != null)
         {
            app.advertsAds.stopInterstitialTimeout();
         }
         app.removeEventListener("adHasBeenFinished",onStarAdFinished);
         var _loc1_:PopupGoal = new PopupGoal(this.level);
         if(this.popGoalWrapper == null)
         {
            this.popGoalWrapper = new PopupGoalWrapper();
            app.addOverlay(this.popGoalWrapper);
         }
         this.popGoalWrapper.show(_loc1_,startGameFinish);
      }
      
      private function startGameFinish(param1:String) : void
      {
         var _loc2_:Object = null;
         var _loc3_:PopupTutorial = null;
         var _loc4_:Number = NaN;
         var _loc5_:Number = NaN;
         if(param1 == "cancel")
         {
            app.gamelevelsModel.dispatchGameover({
               "result":false,
               "result_desc":"Cancel"
            });
         }
         else if(param1 == "start")
         {
            app.settingsModel.setSetting("game_playing",1);
            app.gamelevelsModel.currentLevel = this.level;
            app.gamelevelsModel.buyturnsByAds = 0;
            this.gameover = "";
            app.gamelevelsModel.dispatchGameRestored();
            app.gamelevelsModel.dispatchGameStarted();
            if(this.level.boost_activation != null && this.level.boost_activation != "")
            {
               switch(this.level.boost_activation)
               {
                  case "boost_block":
                     if(!this.blockBoost.isActivated)
                     {
                        this.blockBoost.setActivated(true);
                        _loc2_ = app.tutorialsModel.getTutorialByKind("boost_block_activation");
                        _loc2_.status = 1;
                        app.tutorialsModel.saveTutorial(_loc2_,{"status":1});
                     }
                     break;
                  case "boost_bomb":
                     if(!this.bombBoost.isActivated)
                     {
                        this.bombBoost.setActivated(true);
                        _loc2_ = app.tutorialsModel.getTutorialByKind("boost_bomb_activation");
                        _loc2_.status = 1;
                        app.tutorialsModel.saveTutorial(_loc2_,{"status":1});
                     }
                     break;
                  case "boost_key":
                     if(!this.keyBoost.isActivated)
                     {
                        this.keyBoost.setActivated(true);
                        _loc2_ = app.tutorialsModel.getTutorialByKind("boost_key_activation");
                        _loc2_.status = 1;
                        app.tutorialsModel.saveTutorial(_loc2_,{"status":1});
                     }
               }
            }
            if(this.level.popup_shown != 1)
            {
               if(this.level.popup_content != null && this.level.popup_content != "" && this.level.popup_content != "null")
               {
                  _loc3_ = new PopupTutorial(this.level);
                  app.showPopupSprite(_loc3_,"info",null,null,"minigame");
                  this.level.popup_shown = 1;
                  app.gamelevelsModel.saveLevel(this.level,{"popup_shown":1});
               }
            }
         }
         else if(param1 == "unlock")
         {
            _loc4_ = Number(app.settingsModel.getSetting("ad_starunlock"));
            _loc5_ = app.gamelevelsModel.getUnlockCost(this.level);
            if(_loc5_ <= 1 && _loc4_ == 1 && app.isAdReady("star"))
            {
               app.addEventListener("adHasBeenFinished",onStarAdFinished);
               app.playAd("star");
            }
            else
            {
               if(_loc5_ < 1 && _loc4_ == 1)
               {
                  _loc5_ = 1;
               }
               if(app.changeCurrency(_loc5_ * -1))
               {
                  app.settingsModel.saveEvent({
                     "kind":"star_unlock",
                     "level_id":this.level.id,
                     "costs":_loc5_,
                     "ad_watched":false,
                     "unlock_tries":this.level.unlock_tries,
                     "star":this.level.stars_earned + 1
                  });
                  this.gameIsWon(_loc5_);
               }
               else
               {
                  this.startGameFinish("cancel");
               }
            }
         }
      }
      
      private function onStarAdFinished(param1:Event) : void
      {
         app.removeEventListener("adHasBeenFinished",onStarAdFinished);
         if(param1.data.result == "success")
         {
            app.settingsModel.saveEvent({
               "kind":"star_unlock",
               "level_id":this.level.id,
               "costs":0,
               "ad_watched":true,
               "unlock_tries":this.level.unlock_tries,
               "star":this.level.stars_earned + 1
            });
            this.gameIsWon(0,true);
         }
         else
         {
            app.gamelevelsModel.dispatchGameover({
               "result":false,
               "result_desc":"Cancel"
            });
         }
      }
      
      private function setNewBombs() : void
      {
         var _loc2_:int = 0;
         if(bombs != null && bombs.length > 0)
         {
            _loc2_ = 0;
            while(_loc2_ < bombs.length)
            {
               if(level.turns_current == bombs[_loc2_].turn && !bombs[_loc2_].used)
               {
                  bombs[_loc2_].used = true;
                  this.playingField.setExtrablock(bombs[_loc2_],"bomb");
               }
               _loc2_++;
            }
         }
         var _loc1_:String = this.checkMovesLeft();
      }
      
      private function gameIsWon(param1:Number = -1, param2:Boolean = false) : void
      {
         app.gamelevelsModel.dispatchGameover({
            "result":true,
            "result_desc":"GameWon",
            "unlock_costs":param1,
            "ad_watched":param2
         });
      }
      
      private function noMoreMoves() : void
      {
         app.gamelevelsModel.dispatchGameover({
            "result":false,
            "result_desc":"NoMovesPossible"
         });
         this.gameover = "noMoreMoves";
      }
      
      public function noTurnsLeft() : void
      {
         app.gamelevelsModel.dispatchGameover({
            "result":false,
            "result_desc":"NoTurnsLeft"
         });
         this.gameover = "noTurnsLeft";
      }
      
      public function gameOverBomb() : void
      {
         app.gamelevelsModel.dispatchGameover({
            "result":false,
            "result_desc":"Bomb"
         });
         this.gameover = "gameOverBomb";
      }
      
      private function onBlockUnlocked(param1:Event) : void
      {
         var _loc2_:Boolean = false;
         if(this.gameover != "")
         {
            _loc2_ = this.playingField.checkMovesLeft(this.choiceList.getOpenBlocks());
            if(_loc2_ && this.gameover != "noTurnsLeft")
            {
               app.gamelevelsModel.dispatchGameRestored();
            }
         }
      }
      
      private function onGameRestored(param1:Event) : void
      {
         app.log("onGameRestored");
         this.gameover = "";
      }
      
      private function onPerkActive(param1:Event) : void
      {
         if(param1.data.kind == null)
         {
            return;
         }
         switch(param1.data.kind)
         {
            case "perk_bomb":
            case "perk_lightning":
               break;
            case "perk_key":
               this.playingField.animateNumblocks();
         }
      }
      
      private function onPerkInactive(param1:Event) : void
      {
         if(param1.data.kind == null)
         {
            return;
         }
         switch(param1.data.kind)
         {
            case "perk_bomb":
            case "perk_lightning":
               break;
            case "perk_key":
               this.playingField.stopNumblockAnimations();
         }
      }
      
      public function resolveTresorOpen(param1:Object) : void
      {
         var _loc2_:Object = null;
         for(var _loc3_:String in this.tresorRewards)
         {
            if(this.tresorRewards[_loc3_].number == param1.value)
            {
               _loc2_ = this.tresorRewards[_loc3_];
               break;
            }
         }
         if(_loc2_ == null)
         {
            return;
         }
         switch(_loc2_.type)
         {
            case "block":
               this.gameGoals.incrRandomGoals(_loc2_.value);
               sprechblase_rechts.show(app.langModel.getLang("tresor_geknackt"));
               sprechblase_links.show(app.langModel.getLang("quadrate_gefunden").replace("%s",_loc2_.value));
               break;
            case "turns":
               this.addResolveReward(_loc2_.value);
               sprechblase_rechts.show(app.langModel.getLang("tresor_geknackt"));
               if(_loc2_.value == 1)
               {
                  sprechblase_links.show(app.langModel.getLang("zug_extra").replace("%s",_loc2_.value));
               }
               else
               {
                  sprechblase_links.show(app.langModel.getLang("zuege_extra").replace("%s",_loc2_.value));
               }
         }
         app.playSound("sprechblase");
         if(this.gameGoals.checkGoalState())
         {
            this.gameIsWon();
         }
      }
      
      public function processBlockResolve(param1:Array) : String
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         if(param1 != null && param1.length > 0)
         {
            app.playSound("count_hoch");
            _loc2_ = 0;
            while(_loc2_ < param1.length)
            {
               this.gameGoals.incrGoal(param1[_loc2_]);
               this.playingField.incrPerks(param1[_loc2_]);
               _loc2_++;
            }
            if(this.gameGoals.checkGoalState())
            {
               this.gameIsWon();
               return "GameIsWon";
            }
            _loc3_ = 0;
            if(param1.length >= 20)
            {
               _loc3_ = 3;
            }
            else if(param1.length >= 15)
            {
               _loc3_ = 2;
            }
            else if(param1.length >= 10)
            {
               _loc3_ = 1;
            }
            if(_loc3_ > 0)
            {
               this.addResolveReward(_loc3_);
               sprechblase_rechts.show(app.langModel.getLang("quadrate_extra").replace("%s",param1.length));
               if(_loc3_ == 1)
               {
                  sprechblase_links.show(app.langModel.getLang("zug_extra").replace("%s",_loc3_));
               }
               else
               {
                  sprechblase_links.show(app.langModel.getLang("zuege_extra").replace("%s",_loc3_));
               }
               app.playSound("sprechblase");
            }
         }
         return "";
      }
      
      private function addResolveReward(param1:Number = 0) : void
      {
         this.level.turns_current -= param1;
         app.minigame.updateTurnsDisplay();
      }
      
      public function checkMovesLeft() : String
      {
         var _loc1_:Boolean = this.playingField.checkMovesLeft(this.choiceList.getOpenBlocks());
         if(!_loc1_)
         {
            if(this.gameover == "")
            {
               this.noMoreMoves();
            }
            return "NoMoreMoves";
         }
         if(this.gameover == "NoMoreMoves")
         {
            app.gamelevelsModel.dispatchGameRestored();
         }
         return "";
      }
      
      private function onBlockDropped(param1:Event) : void
      {
         var _loc6_:Array = null;
         var _loc4_:Array = null;
         var _loc2_:Number = NaN;
         var _loc7_:PlayingBlock = PlayingBlock(param1.data);
         var _loc3_:int = -1;
         var _loc5_:String = "";
         if(_loc7_.mode != "bomb" && this.gameover == "NoTurnsLeft")
         {
            this.choiceList.resetCurrentBlock(_loc3_);
            return;
         }
         if(_loc7_.mode == "bomb")
         {
            _loc6_ = this.playingField.resolveBombDrop(_loc7_);
            if(_loc6_ != null)
            {
               _loc3_ = 0;
            }
            _loc5_ = this.processBlockResolve(_loc6_);
            if(_loc5_ != "")
            {
               return;
            }
         }
         else
         {
            _loc3_ = this.playingField.checkDroppedBlock(_loc7_);
         }
         this.choiceList.resetCurrentBlock(_loc3_);
         if(_loc3_ == 0)
         {
            if(_loc7_.mode != "bomb")
            {
               app.playSound("block_ablegen");
            }
            _loc4_ = this.playingField.checkResolve();
            _loc5_ = this.processBlockResolve(_loc4_);
            if(_loc5_ != "")
            {
               return;
            }
            if(_loc7_.mode != "bomb")
            {
               this.level.turns_current += 1;
            }
            this.dispatchEventWith("blockHasDropped",false,_loc7_);
            _loc2_ = this.playingField.resolveBombs();
            if(_loc2_ == 0)
            {
               this.gameOverBomb();
               return;
            }
            playingField.checkTresorBlocks();
            setTimeout(setNewBombs,600);
         }
      }
      
      public function setMaxHeight(param1:Number) : void
      {
         this.maxHeight = param1;
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         this.choiceList.removeEventListener("blockHasDropped",onBlockDropped);
         this.choiceList.removeEventListener("blockHasUnlocked",onBlockUnlocked);
         app.gamelevelsModel.removeEventListener("perkActivated",onPerkActive);
         app.gamelevelsModel.removeEventListener("perkInactive",onPerkInactive);
         app.gamelevelsModel.removeEventListener("gameIsRestored",onGameRestored);
         app.removeEventListener("adHasBeenFinished",onStarAdFinished);
         level = null;
         extrablocks = null;
         tresorRewards = null;
         minigameParent = null;
      }
      
      override public function dispose() : void
      {
         super.dispose();
         if(playingField != null)
         {
            playingField = null;
         }
         if(choiceList != null)
         {
            choiceList = null;
         }
         if(blockBoost != null)
         {
            blockBoost = null;
         }
         if(bombBoost != null)
         {
            bombBoost = null;
         }
         if(keyBoost != null)
         {
            keyBoost = null;
         }
         if(gameGoals != null)
         {
            gameGoals = null;
         }
         if(sprechblase_rechts != null)
         {
            sprechblase_rechts = null;
         }
         if(sprechblase_links != null)
         {
            sprechblase_links = null;
         }
      }
   }
}

