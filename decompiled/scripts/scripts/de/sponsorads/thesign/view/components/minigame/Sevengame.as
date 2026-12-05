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
      
      public function Sevengame(level:Object, minigame:Minigame)
      {
         super();
         this.minigameParent = minigame;
         this.level = level;
         this.extrablocks = JSON.parse(JSON.stringify(level.extrablocks));
         this.tresorRewards = level.tresor_rewards;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         var goals:Array;
         var i:int;
         var linegoal:Object;
         var blocktype:String;
         var extrablock:String;
         var colors:Array;
         var colorIndex:int;
         this.removeEventListener("addedToStage",onAddedToStage);
         bombs = [];
         goals = [];
         for(i = 0; i < this.level.goals.length; )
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
               colorIndex++;
            }
         }
         if(playingField.perkKey != null)
         {
            playingField.perkKey.setColor(uint("0x" + colors[colorIndex]["color"]));
            if(colors.length > colorIndex + 1)
            {
               colorIndex++;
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
      
      private function onAvatarImageTouched(evt:TouchEvent) : void
      {
         var touch:Touch = evt.getTouch(this);
         if(touch != null)
         {
            if(touch.phase == "ended")
            {
               app.showPopup(app.langModel.getLang("aktuelle_hackerstufe").replace("%s",this.avatarImageLabel.text),"info",null,null,"minigame");
            }
         }
      }
      
      private function onBoostTouched(evt:TouchEvent) : void
      {
         var boostSettings:Object;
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
                        app.showPopup(app.langModel.getLang("bombhack_use"),"choice",function(success:Boolean):void
                        {
                           var boostUsed:Boolean = false;
                           if(success)
                           {
                              boostUsed = choiceList.resolveBombBoostUsed(3);
                              if(boostUsed)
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
                        app.showPopup(app.langModel.getLang("einerhack_use"),"choice",function(success:Boolean):void
                        {
                           var boostUsed:Boolean = false;
                           if(success)
                           {
                              boostUsed = choiceList.resolveBlockBoostUsed();
                              if(boostUsed)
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
         var popupGoal:PopupGoal = new PopupGoal(this.level);
         if(this.popGoalWrapper == null)
         {
            this.popGoalWrapper = new PopupGoalWrapper();
            app.addOverlay(this.popGoalWrapper);
         }
         this.popGoalWrapper.show(popupGoal,startGameFinish);
      }
      
      private function startGameFinish(result:String) : void
      {
         var tut:Object = null;
         var popupTutorial:PopupTutorial = null;
         var ad_unlock:Number = NaN;
         var unlockCosts:Number = NaN;
         if(result == "cancel")
         {
            app.gamelevelsModel.dispatchGameover({
               "result":false,
               "result_desc":"Cancel"
            });
         }
         else if(result == "start")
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
                        tut = app.tutorialsModel.getTutorialByKind("boost_block_activation");
                        tut.status = 1;
                        app.tutorialsModel.saveTutorial(tut,{"status":1});
                     }
                     break;
                  case "boost_bomb":
                     if(!this.bombBoost.isActivated)
                     {
                        this.bombBoost.setActivated(true);
                        tut = app.tutorialsModel.getTutorialByKind("boost_bomb_activation");
                        tut.status = 1;
                        app.tutorialsModel.saveTutorial(tut,{"status":1});
                     }
                     break;
                  case "boost_key":
                     if(!this.keyBoost.isActivated)
                     {
                        this.keyBoost.setActivated(true);
                        tut = app.tutorialsModel.getTutorialByKind("boost_key_activation");
                        tut.status = 1;
                        app.tutorialsModel.saveTutorial(tut,{"status":1});
                     }
               }
            }
            if(this.level.popup_shown != 1)
            {
               if(this.level.popup_content != null && this.level.popup_content != "" && this.level.popup_content != "null")
               {
                  popupTutorial = new PopupTutorial(this.level);
                  app.showPopupSprite(popupTutorial,"info",null,null,"minigame");
                  this.level.popup_shown = 1;
                  app.gamelevelsModel.saveLevel(this.level,{"popup_shown":1});
               }
            }
         }
         else if(result == "unlock")
         {
            ad_unlock = Number(app.settingsModel.getSetting("ad_starunlock"));
            unlockCosts = app.gamelevelsModel.getUnlockCost(this.level);
            if(unlockCosts <= 1 && ad_unlock == 1 && app.isAdReady("star"))
            {
               app.addEventListener("adHasBeenFinished",onStarAdFinished);
               app.playAd("star");
            }
            else
            {
               if(unlockCosts < 1 && ad_unlock == 1)
               {
                  unlockCosts = 1;
               }
               if(app.changeCurrency(unlockCosts * -1))
               {
                  app.settingsModel.saveEvent({
                     "kind":"star_unlock",
                     "level_id":this.level.id,
                     "costs":unlockCosts,
                     "ad_watched":false,
                     "unlock_tries":this.level.unlock_tries,
                     "star":this.level.stars_earned + 1
                  });
                  this.gameIsWon(unlockCosts);
               }
               else
               {
                  this.startGameFinish("cancel");
               }
            }
         }
      }
      
      private function onStarAdFinished(evt:Event) : void
      {
         app.removeEventListener("adHasBeenFinished",onStarAdFinished);
         if(evt.data.result == "success")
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
         var i:int = 0;
         if(bombs != null && bombs.length > 0)
         {
            for(i = 0; i < bombs.length; )
            {
               if(level.turns_current == bombs[i].turn && !bombs[i].used)
               {
                  bombs[i].used = true;
                  this.playingField.setExtrablock(bombs[i],"bomb");
               }
               i++;
            }
         }
         var checkMovesLeft:String = this.checkMovesLeft();
      }
      
      private function gameIsWon(unlock_costs:Number = -1, ad_watched:Boolean = false) : void
      {
         app.gamelevelsModel.dispatchGameover({
            "result":true,
            "result_desc":"GameWon",
            "unlock_costs":unlock_costs,
            "ad_watched":ad_watched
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
      
      private function onBlockUnlocked(evt:Event) : void
      {
         var movesLeft:Boolean = false;
         if(this.gameover != "")
         {
            movesLeft = this.playingField.checkMovesLeft(this.choiceList.getOpenBlocks());
            if(movesLeft && this.gameover != "noTurnsLeft")
            {
               app.gamelevelsModel.dispatchGameRestored();
            }
         }
      }
      
      private function onGameRestored(evt:Event) : void
      {
         app.log("onGameRestored");
         this.gameover = "";
      }
      
      private function onPerkActive(evt:Event) : void
      {
         if(evt.data.kind == null)
         {
            return;
         }
         switch(evt.data.kind)
         {
            case "perk_bomb":
            case "perk_lightning":
               break;
            case "perk_key":
               this.playingField.animateNumblocks();
         }
      }
      
      private function onPerkInactive(evt:Event) : void
      {
         if(evt.data.kind == null)
         {
            return;
         }
         switch(evt.data.kind)
         {
            case "perk_bomb":
            case "perk_lightning":
               break;
            case "perk_key":
               this.playingField.stopNumblockAnimations();
         }
      }
      
      public function resolveTresorOpen(blockSettings:Object) : void
      {
         var reward:Object = null;
         for(var entry:String in this.tresorRewards)
         {
            if(this.tresorRewards[entry].number == blockSettings.value)
            {
               reward = this.tresorRewards[entry];
               break;
            }
         }
         if(reward == null)
         {
            return;
         }
         switch(reward.type)
         {
            case "block":
               this.gameGoals.incrRandomGoals(reward.value);
               sprechblase_rechts.show(app.langModel.getLang("tresor_geknackt"));
               sprechblase_links.show(app.langModel.getLang("quadrate_gefunden").replace("%s",reward.value));
               break;
            case "turns":
               this.addResolveReward(reward.value);
               sprechblase_rechts.show(app.langModel.getLang("tresor_geknackt"));
               if(reward.value == 1)
               {
                  sprechblase_links.show(app.langModel.getLang("zug_extra").replace("%s",reward.value));
               }
               else
               {
                  sprechblase_links.show(app.langModel.getLang("zuege_extra").replace("%s",reward.value));
               }
         }
         app.playSound("sprechblase");
         if(this.gameGoals.checkGoalState())
         {
            this.gameIsWon();
         }
      }
      
      public function processBlockResolve(resolves:Array) : String
      {
         var i:int = 0;
         var turnReward:int = 0;
         if(resolves != null && resolves.length > 0)
         {
            app.playSound("count_hoch");
            for(i = 0; i < resolves.length; )
            {
               this.gameGoals.incrGoal(resolves[i]);
               this.playingField.incrPerks(resolves[i]);
               i++;
            }
            if(this.gameGoals.checkGoalState())
            {
               this.gameIsWon();
               return "GameIsWon";
            }
            turnReward = 0;
            if(resolves.length >= 20)
            {
               turnReward = 3;
            }
            else if(resolves.length >= 15)
            {
               turnReward = 2;
            }
            else if(resolves.length >= 10)
            {
               turnReward = 1;
            }
            if(turnReward > 0)
            {
               this.addResolveReward(turnReward);
               sprechblase_rechts.show(app.langModel.getLang("quadrate_extra").replace("%s",resolves.length));
               if(turnReward == 1)
               {
                  sprechblase_links.show(app.langModel.getLang("zug_extra").replace("%s",turnReward));
               }
               else
               {
                  sprechblase_links.show(app.langModel.getLang("zuege_extra").replace("%s",turnReward));
               }
               app.playSound("sprechblase");
            }
         }
         return "";
      }
      
      private function addResolveReward(turns:Number = 0) : void
      {
         this.level.turns_current -= turns;
         app.minigame.updateTurnsDisplay();
      }
      
      public function checkMovesLeft() : String
      {
         var movesLeft:Boolean = this.playingField.checkMovesLeft(this.choiceList.getOpenBlocks());
         if(!movesLeft)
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
      
      private function onBlockDropped(evt:Event) : void
      {
         var resolveBombDrop:Array = null;
         var resolve:Array = null;
         var currentBombVal:Number = NaN;
         var block:PlayingBlock = PlayingBlock(evt.data);
         var dropResult:int = -1;
         var processResolve:String = "";
         if(block.mode != "bomb" && this.gameover == "NoTurnsLeft")
         {
            this.choiceList.resetCurrentBlock(dropResult);
            return;
         }
         if(block.mode == "bomb")
         {
            resolveBombDrop = this.playingField.resolveBombDrop(block);
            if(resolveBombDrop != null)
            {
               dropResult = 0;
            }
            processResolve = this.processBlockResolve(resolveBombDrop);
            if(processResolve != "")
            {
               return;
            }
         }
         else
         {
            dropResult = this.playingField.checkDroppedBlock(block);
         }
         this.choiceList.resetCurrentBlock(dropResult);
         if(dropResult == 0)
         {
            if(block.mode != "bomb")
            {
               app.playSound("block_ablegen");
            }
            resolve = this.playingField.checkResolve();
            processResolve = this.processBlockResolve(resolve);
            if(processResolve != "")
            {
               return;
            }
            if(block.mode != "bomb")
            {
               this.level.turns_current += 1;
            }
            this.dispatchEventWith("blockHasDropped",false,block);
            currentBombVal = this.playingField.resolveBombs();
            if(currentBombVal == 0)
            {
               this.gameOverBomb();
               return;
            }
            playingField.checkTresorBlocks();
            setTimeout(setNewBombs,600);
         }
      }
      
      public function setMaxHeight(height:Number) : void
      {
         this.maxHeight = height;
      }
      
      private function onRemovedFromStage(event:Event) : void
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

