package de.sponsorads.thesign.view.components.minigame
{
   import com.greensock.TweenLite;
   import com.greensock.TweenMax;
   import com.greensock.easing.Back;
   import de.sponsorads.thesign.view.MainView;
   import de.sponsorads.thesign.view.components.minigame.blocks.PlayingBlock;
   import de.sponsorads.thesign.view.components.minigame.popups.PopupBlockunlock;
   import de.sponsorads.thesign.view.components.minigame.popups.PopupBlockunlockWrapper;
   import flash.geom.Point;
   import flash.utils.setTimeout;
   import starling.display.Sprite;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   
   public class ChoiceList extends MainView
   {
      
      public static const BLOCK_DROPPED:String = "blockHasDropped";
      
      public static const BLOCK_UNLOCKED:String = "blockHasUnlocked";
      
      private const BLOCK_LIST_SPEED:Number = 0.2;
      
      private const BLOCK_RESET_SPEED:Number = 0.3;
      
      private const BLOCK_DRAG_START_SPEED:Number = 0.05;
      
      private const BLOCK_SCALE:Number = 0.7;
      
      private const BLOCK_DRAG_DISTANCE:Number = -80;
      
      private const BLOCK_BOOST_SPEED:Number = 0.5;
      
      private const BOMB_BOOST_SPEED:Number = 1;
      
      private var gameover:String = "";
      
      private var boostInProgress:Boolean = false;
      
      private var tutorialState:Boolean = false;
      
      private var level:Object;
      
      private var blockChoices:Array;
      
      private var btnBwd:ChoiceListArrow;
      
      private var btnFwd:ChoiceListArrow;
      
      private var blockSprite:Sprite;
      
      private var popupBlockunlockWrapper:PopupBlockunlockWrapper;
      
      private var blockBackup:Array = [];
      
      private var blockunlocksByAds:int = 0;
      
      private var latestBlockOption:int = -1;
      
      private var blockToUnlock:PlayingBlock;
      
      private var currentBlock:PlayingBlock;
      
      private var currentBlockStartX:Number;
      
      private var currentBlockStartY:Number;
      
      private var bgHeight:Number;
      
      public function ChoiceList(param1:Object, param2:Array)
      {
         super();
         bgHeight = 229 * app.config.stageScaleY;
         this.level = param1;
         this.blockChoices = param2;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         blockSprite = new Sprite();
         addChild(blockSprite);
         btnBwd = new ChoiceListArrow("bwd");
         btnBwd.name = "bwd";
         btnBwd.addEventListener("choiceListArrowClicked",onArrowClicked);
         btnBwd.visible = false;
         addChild(btnBwd);
         btnBwd.alignPivot("left","center");
         btnBwd.x = 0 * app.config.stageScaleX;
         btnBwd.y = bgHeight * 0.47;
         btnFwd = new ChoiceListArrow("fwd");
         btnFwd.name = "fwd";
         btnFwd.addEventListener("choiceListArrowClicked",onArrowClicked);
         addChild(btnFwd);
         btnFwd.alignPivot("right","center");
         btnFwd.x = app.config.stageWidth - 0 * app.config.stageScaleX;
         btnFwd.y = bgHeight * 0.5;
         this.initBlocks();
         blockSprite.alignPivot("left","center");
         blockSprite.x = 0;
         blockSprite.y = bgHeight * 0.5;
         app.gamelevelsModel.addEventListener("gameWasStarted",onGamestart);
         app.gamelevelsModel.addEventListener("gameIsOver",onGameover);
         app.gamelevelsModel.addEventListener("gameIsRestored",onGameRestored);
      }
      
      private function onGamestart(param1:Event) : void
      {
         var evt:Event = param1;
         btnBwd.visible = false;
         btnFwd.visible = false;
         this.blockunlocksByAds = 0;
         TweenLite.killTweensOf(blockSprite);
         TweenLite.to(blockSprite,0.2,{
            "x":0,
            "onComplete":function():void
            {
               btnFwd.visible = true;
            }
         });
      }
      
      private function onGameover(param1:Event) : void
      {
         this.gameover = param1.data.result_desc;
      }
      
      private function onGameRestored(param1:Event) : void
      {
         this.gameover = "";
      }
      
      private function onArrowClicked(param1:Event) : void
      {
         var tut:Object;
         var evt:Event = param1;
         var direction:String = evt.data.direction;
         var animX:Number = 0;
         if(direction == "bwd")
         {
            btnBwd.visible = false;
            btnFwd.visible = true;
         }
         else if(direction == "fwd")
         {
            animX = app.config.stageWidth * -1;
            btnBwd.visible = true;
            btnFwd.visible = false;
            if(this.tutorialState === false)
            {
               tut = app.tutorialsModel.getTutorialByKind("block_unlock");
               if(tut != null && tut.status === 0)
               {
                  tut.status = 1;
                  app.tutorialsModel.saveTutorial(tut,{"status":1});
                  app.showTutCircle("block_unlock");
                  setTimeout(function():void
                  {
                     app.hideTutCircle();
                  },2000);
               }
               this.tutorialState = true;
            }
         }
         TweenLite.killTweensOf(blockSprite);
         TweenLite.to(blockSprite,0.2,{"x":animX});
      }
      
      private function initBlocks() : void
      {
         var _loc1_:int = 0;
         blockSprite.x = app.config.stageWidth;
         btnBwd.visible = false;
         btnFwd.visible = false;
         _loc1_ = 0;
         while(_loc1_ < 6)
         {
            this.createBlock(_loc1_);
            _loc1_++;
         }
      }
      
      private function getColorExclusions() : Array
      {
         var _loc4_:PlayingBlock = null;
         var _loc2_:int = 0;
         var _loc3_:Array = [];
         var _loc1_:uint = 0;
         _loc2_ = 3;
         while(_loc2_ < 5)
         {
            if(blockSprite.numChildren - 1 < _loc2_)
            {
               break;
            }
            _loc4_ = PlayingBlock(blockSprite.getChildAt(_loc2_));
            if(_loc2_ > 3 && _loc1_ == _loc4_.color)
            {
               _loc3_.push(_loc4_.color);
               break;
            }
            _loc1_ = uint(_loc4_.color);
            _loc2_++;
         }
         return _loc3_;
      }
      
      private function createBlock(param1:int) : void
      {
         var _loc5_:Object = this.getBlockOption();
         var _loc3_:Array = this.getColorExclusions();
         var _loc2_:uint = app.minigame.getColorOption(_loc3_);
         var _loc6_:String = "open";
         if(param1 >= 3)
         {
            _loc6_ = "closed";
         }
         var _loc4_:PlayingBlock = new PlayingBlock(_loc5_["form"],_loc2_,_loc6_,param1);
         blockSprite.addChild(_loc4_);
         _loc4_.scaleX = 0.7;
         _loc4_.scaleY = Math.min(0.7,bgHeight / _loc4_.height);
         _loc4_.x = this.getXValue(param1,_loc4_);
         _loc4_.y = _loc4_.getCenterY();
         _loc4_.addEventListener("touch",touchHandler);
         TweenMax.fromTo(_loc4_,0.3,{"alpha":0},{"alpha":1});
      }
      
      private function getBlockOption() : Object
      {
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc1_:Number = NaN;
         var _loc4_:Array = [];
         _loc2_ = 0;
         while(_loc2_ < this.blockChoices.length)
         {
            if(_loc2_ != this.latestBlockOption)
            {
               _loc3_ = 0;
               while(_loc3_ < this.blockChoices[_loc2_].pct)
               {
                  _loc4_.push(_loc2_);
                  _loc3_++;
               }
            }
            _loc2_++;
         }
         _loc4_.sort(app.config.randomSort);
         if(_loc4_.length == 0)
         {
            return this.blockChoices[randomRange(0,blockChoices.length - 1)];
         }
         _loc1_ = randomRange(0,_loc4_.length - 1);
         this.latestBlockOption = _loc4_[_loc1_];
         return this.blockChoices[this.latestBlockOption];
      }
      
      private function getXValue(param1:int, param2:PlayingBlock) : Number
      {
         var _loc3_:Number = Math.floor(param1 / 3);
         var _loc4_:Number = app.config.stageWidth * _loc3_;
         switch(param1)
         {
            case 0:
            case 3:
               _loc4_ += 10 * app.config.stageScaleX;
               break;
            case 1:
            case 4:
               _loc4_ += app.config.stageWidth * 0.5;
               break;
            case 2:
            case 5:
               _loc4_ += app.config.stageWidth - 10 * app.config.stageScaleX;
         }
         if(param1 == 1 || param1 == 4)
         {
            _loc4_ -= param2.width * 0.5;
         }
         else if(param1 == 2 || param1 == 5)
         {
            _loc4_ -= param2.width;
         }
         return _loc4_;
      }
      
      public function hasActiveBombs() : Boolean
      {
         var _loc2_:PlayingBlock = null;
         var _loc1_:int = 0;
         _loc1_ = 0;
         while(_loc1_ < 3)
         {
            _loc2_ = PlayingBlock(blockSprite.getChildAt(_loc1_));
            if(_loc2_.mode == "bomb")
            {
               return true;
            }
            _loc1_++;
         }
         return false;
      }
      
      private function touchHandler(param1:TouchEvent) : void
      {
         var _loc3_:Number = NaN;
         var _loc5_:Number = NaN;
         var _loc9_:Point = null;
         var _loc10_:PopupBlockunlock = null;
         var _loc7_:Number = NaN;
         var _loc8_:Number = NaN;
         var _loc2_:Number = NaN;
         var _loc4_:Number = NaN;
         var _loc11_:PlayingBlock = PlayingBlock(param1.currentTarget);
         var _loc6_:Touch = param1.getTouch(this);
         if(_loc6_ != null)
         {
            _loc3_ = _loc6_.previousGlobalX - _loc6_.globalX;
            _loc5_ = _loc6_.previousGlobalY - _loc6_.globalY;
            _loc9_ = this.globalToLocal(new Point(_loc6_.globalX,_loc6_.globalY));
            if(_loc6_.phase == "began")
            {
               if(_loc11_ != this.currentBlock)
               {
                  this.currentBlock = _loc11_;
               }
               else if(this.currentBlock != null)
               {
                  return;
               }
               if(_loc11_.status == "closed")
               {
                  this.currentBlock = _loc11_;
                  if(app.minigame.sevengame.keyBoost.isActivated && app.changeBoostAmount("key",-1))
                  {
                     app.settingsModel.saveEvent({
                        "kind":"boost_used",
                        "level_id":this.level.id,
                        "boost_kind":"key"
                     });
                     unlockCurrentBlock("boost_used");
                  }
                  else
                  {
                     if(this.popupBlockunlockWrapper != null)
                     {
                        app.removeOverlay(this.popupBlockunlockWrapper);
                     }
                     _loc10_ = new PopupBlockunlock();
                     this.popupBlockunlockWrapper = new PopupBlockunlockWrapper();
                     app.addOverlay(this.popupBlockunlockWrapper);
                     this.popupBlockunlockWrapper.show(_loc10_,this.blockunlocksByAds,unlockCurrentBlock);
                  }
                  return;
               }
               TweenLite.killTweensOf(_loc11_);
               this.currentBlock = _loc11_;
               this.currentBlockStartX = _loc11_.x;
               this.currentBlockStartY = _loc11_.y;
               if(_loc11_.mode != "bomb" && this.gameover == "NoTurnsLeft")
               {
                  app.gamelevelsModel.buyTurns(this.level);
                  return;
               }
               _loc7_ = 1 / _loc11_.scaleX;
               _loc8_ = 1 / _loc11_.scaleY;
               _loc2_ = _loc9_.x + blockSprite.x * -1 - _loc11_.width * _loc7_ * 0.5;
               _loc4_ = _loc9_.y - _loc11_.getInternalBlockBottom() * _loc8_ - -80 * app.config.stageScaleY;
               TweenLite.killTweensOf(this.currentBlock);
               TweenLite.to(this.currentBlock,0.05,{
                  "alpha":0.7,
                  "scaleX":this.currentBlock.oScaleX,
                  "scaleY":this.currentBlock.oScaleY,
                  "x":_loc2_,
                  "y":_loc4_
               });
            }
            else if(_loc6_.phase == "moved")
            {
               if(this.currentBlock == null || _loc11_.status == "closed" || this.gameover == "NoTurnsLeft" && _loc11_.mode != "bomb")
               {
                  return;
               }
               _loc11_.x -= _loc3_;
               _loc11_.y -= _loc5_;
               app.minigame.sevengame.playingField.updateHoverHighlight(_loc11_);
            }
            else if(_loc6_.phase == "ended")
            {
               if(this.currentBlock == null || _loc11_.status == "closed")
               {
                  return;
               }
               app.minigame.sevengame.playingField.updateHoverHighlight(null);
               this.dispatchEventWith("blockHasDropped",false,_loc11_);
            }
         }
      }
      
      public function resolveBlockBoostUsed() : Boolean
      {
         var _loc1_:Number = NaN;
         var _loc2_:Number = NaN;
         var _loc4_:PlayingBlock = null;
         var _loc3_:int = 0;
         if(this.boostInProgress)
         {
            return false;
         }
         this.boostInProgress = true;
         _loc3_ = 0;
         while(_loc3_ < 3)
         {
            _loc4_ = PlayingBlock(blockSprite.getChildAt(_loc3_));
            _loc4_.removeEventListener("touch",touchHandler);
            if(_loc4_ != null)
            {
               _loc1_ = _loc4_.x + _loc4_.width * 0.5;
               _loc2_ = _loc4_.y + _loc4_.height * 0.5;
               TweenLite.to(_loc4_,0.5,{
                  "scaleX":0,
                  "scaleY":0,
                  "x":_loc1_,
                  "y":_loc2_,
                  "ease":Back.easeIn
               });
            }
            _loc3_++;
         }
         TweenLite.to(this,0,{
            "delay":0.5 + 0.1,
            "onComplete":resolveBlockBoostUsedFinish
         });
         return true;
      }
      
      private function resolveBlockBoostUsedFinish() : void
      {
         var scaleYTo:Number;
         var xTo:Number;
         var yTo:Number;
         var xFrom:Number;
         var yFrom:Number;
         var color:uint;
         var playingBlock:PlayingBlock;
         var scaleXTo:Number = 0.7;
         var i:int = 0;
         while(i < 3)
         {
            blockSprite.removeChildAt(i);
            color = app.minigame.getColorOption();
            playingBlock = new PlayingBlock([[1]],color,"open",i);
            blockSprite.addChildAt(playingBlock,i);
            scaleYTo = Math.min(0.7,bgHeight / playingBlock.height);
            playingBlock.scaleX = scaleXTo;
            playingBlock.scaleY = scaleYTo;
            playingBlock.x = this.getXValue(i,playingBlock);
            playingBlock.y = playingBlock.getCenterY();
            playingBlock.addEventListener("touch",touchHandler);
            xTo = playingBlock.x;
            yTo = playingBlock.y;
            xFrom = playingBlock.x + playingBlock.width * 0.5;
            yFrom = playingBlock.y + playingBlock.height * 0.5;
            TweenMax.fromTo(playingBlock,0.5,{
               "scaleX":0,
               "scaleY":0,
               "x":xFrom,
               "y":yFrom
            },{
               "scaleX":scaleXTo,
               "scaleY":scaleYTo,
               "x":xTo,
               "y":yTo,
               "ease":Back.easeOut
            });
            i = i + 1;
         }
         TweenLite.to(this,0,{
            "delay":0.5,
            "onComplete":function():void
            {
               boostInProgress = false;
            }
         });
         app.playSound("block_unlock");
      }
      
      public function resolveBombBoostUsed(param1:int) : Boolean
      {
         var _loc3_:PlayingBlock = null;
         if(this.boostInProgress)
         {
            return false;
         }
         this.boostInProgress = true;
         var _loc2_:int = 0;
         if(param1 == 1)
         {
            _loc2_ = 1;
            param1 = 2;
         }
         while(_loc2_ < param1)
         {
            _loc3_ = PlayingBlock(blockSprite.getChildAt(_loc2_));
            _loc3_.removeEventListener("touch",touchHandler);
            if(_loc3_ != null)
            {
               TweenLite.to(_loc3_,1,{
                  "y":app.config.stageHeight + _loc3_.height,
                  "ease":Back.easeInOut
               });
            }
            _loc2_++;
         }
         app.playSound("block_list_move");
         if(param1 == 2)
         {
            param1 = 1;
         }
         TweenLite.to(this,0,{
            "delay":1 + 0.1,
            "onComplete":resolveBombBoostUsedFinish,
            "onCompleteParams":[param1]
         });
         return true;
      }
      
      private function resolveBombBoostUsedFinish(param1:int) : void
      {
         var targetY:Number;
         var playingBlock:PlayingBlock;
         var tween_speed:Number;
         var bombAmount:int = param1;
         var color:uint = 15235706;
         var i:int = 0;
         if(bombAmount == 1)
         {
            i = 1;
            bombAmount = 2;
         }
         tween_speed = 0.6;
         while(i < bombAmount)
         {
            this.blockBackup.push(PlayingBlock(blockSprite.getChildAt(i)));
            blockSprite.removeChild(PlayingBlock(blockSprite.getChildAt(i)));
            playingBlock = new PlayingBlock([[1,1],[1,1]],color,"open",i);
            blockSprite.addChildAt(playingBlock,i);
            playingBlock.scaleX = 0.7;
            playingBlock.scaleY = Math.min(0.7,bgHeight / playingBlock.height);
            playingBlock.x = this.getXValue(i,playingBlock);
            playingBlock.y = app.config.stageHeight + playingBlock.height;
            playingBlock.setMode("bomb");
            playingBlock.addEventListener("touch",touchHandler);
            targetY = playingBlock.getCenterY();
            TweenLite.to(playingBlock,tween_speed,{
               "y":targetY,
               "ease":Back.easeOut
            });
            i = i + 1;
         }
         TweenLite.to(this,0,{
            "delay":tween_speed,
            "onComplete":function():void
            {
               boostInProgress = false;
            }
         });
         app.playSound("block_list_move");
      }
      
      private function unlockCurrentBlock(param1:String) : void
      {
         var _loc2_:Boolean = false;
         var _loc3_:Number = NaN;
         app.log("unlockCurrentBlock " + param1);
         if(this.currentBlock == null || param1 == "cancelled")
         {
            this.currentBlock = null;
            this.blockToUnlock = null;
            return;
         }
         this.blockToUnlock = this.currentBlock;
         this.currentBlock = null;
         if(param1 == "ad")
         {
            if(!app.isAdReady("block"))
            {
               this.blockToUnlock = null;
               app.showPopup(app.langModel.getLang("ads_novideo"),"info",null,null,"minigame");
            }
            else
            {
               app.addEventListener("adHasBeenFinished",unlockCurrentBlockAdCb);
               app.playAd("block");
            }
         }
         else
         {
            _loc2_ = false;
            _loc3_ = 0;
            if(param1 != "boost_used")
            {
               _loc3_ = int(app.settingsModel.getSetting("block_unlock_cost"));
               _loc2_ = app.changeCurrency(_loc3_ * -1);
            }
            if(_loc2_ || param1 == "boost_used")
            {
               this.blockToUnlock.setStatus("open");
               app.playSound("block_unlock");
               this.dispatchEventWith("blockHasUnlocked",false);
               app.settingsModel.saveEvent({
                  "kind":"block_unlocked",
                  "level_id":this.level.id,
                  "bought":_loc2_,
                  "boost_used":param1 == "boost_used",
                  "price":_loc3_
               });
            }
            this.blockToUnlock = null;
         }
      }
      
      private function unlockCurrentBlockAdCb(param1:Event) : void
      {
         app.removeEventListener("adHasBeenFinished",unlockCurrentBlockAdCb);
         if(param1.data.result == "success" && this.blockToUnlock != null)
         {
            this.blockunlocksByAds++;
            this.blockToUnlock.setStatus("open");
            app.playSound("block_unlock");
            this.dispatchEventWith("blockHasUnlocked",false);
            app.settingsModel.saveEvent({
               "kind":"block_unlocked",
               "level_id":this.level.id,
               "bought":false,
               "boost_used":false,
               "ad_watched":true,
               "price":0
            });
            app.log("unlockCurrentBlockAdCb this.blockunlocksByAds " + this.blockunlocksByAds);
         }
         this.blockToUnlock = null;
      }
      
      public function resetCurrentBlock(param1:int) : void
      {
         var _loc2_:Boolean = false;
         var _loc5_:PlayingBlock = null;
         var _loc4_:int = 0;
         var _loc3_:Number = NaN;
         if(this.currentBlock == null)
         {
            return;
         }
         if(param1 == 0)
         {
            blockSprite.removeChild(this.currentBlock);
            _loc2_ = false;
            _loc4_ = blockBackup.length - 1;
            while(_loc4_ >= 0)
            {
               _loc5_ = PlayingBlock(blockBackup[_loc4_]);
               if(_loc5_.listIndex == this.currentBlock.listIndex)
               {
                  _loc2_ = true;
                  this.blockSprite.addChildAt(_loc5_,_loc5_.listIndex);
                  _loc5_.addEventListener("touch",touchHandler);
                  _loc3_ = _loc5_.getCenterY();
                  TweenLite.to(_loc5_,1,{
                     "y":_loc3_,
                     "ease":Back.easeInOut
                  });
                  this.blockBackup.splice(_loc4_,1);
                  break;
               }
               _loc4_--;
            }
            if(!_loc2_)
            {
               _loc4_ = 0;
               while(_loc4_ < blockSprite.numChildren)
               {
                  _loc5_ = PlayingBlock(blockSprite.getChildAt(_loc4_));
                  _loc5_.listIndex = _loc4_;
                  TweenLite.to(_loc5_,0.2,{"x":getXValue(_loc4_,_loc5_)});
                  _loc4_++;
               }
               TweenLite.to(this,0,{
                  "delay":0.2 * 2,
                  "onComplete":createBlock,
                  "onCompleteParams":[_loc4_]
               });
               this.openNewBlocks();
            }
            this.currentBlock = null;
         }
         else if(this.currentBlock != null)
         {
            TweenLite.killTweensOf(this.currentBlock);
            TweenLite.to(this.currentBlock,0.3,{
               "alpha":1,
               "scaleX":0.7,
               "scaleY":0.7,
               "x":this.currentBlockStartX,
               "y":this.currentBlockStartY,
               "onComplete":resetCurrentBlockFinish,
               "onCompleteParams":[this.currentBlock]
            });
         }
      }
      
      private function openNewBlocks() : void
      {
         var _loc3_:PlayingBlock = null;
         var _loc2_:int = 0;
         var _loc1_:Array = getOpenBlocks();
         if(_loc1_.length == 0)
         {
            _loc2_ = 0;
            while(_loc2_ < 3)
            {
               _loc3_ = PlayingBlock(blockSprite.getChildAt(_loc2_));
               if(_loc3_.status == "closed")
               {
                  _loc3_.setStatus("open");
               }
               _loc2_++;
            }
            app.playSound("block_unlock");
         }
      }
      
      private function resetCurrentBlockFinish(param1:PlayingBlock) : void
      {
         if(param1 == this.currentBlock)
         {
            this.currentBlock = null;
         }
      }
      
      public function getOpenBlocks() : Array
      {
         var _loc3_:PlayingBlock = null;
         var _loc2_:int = 0;
         var _loc1_:Array = [];
         _loc2_ = 0;
         while(_loc2_ < blockSprite.numChildren)
         {
            _loc3_ = PlayingBlock(blockSprite.getChildAt(_loc2_));
            if(_loc3_.status == "open")
            {
               _loc1_.push(_loc3_);
            }
            _loc2_++;
         }
         return _loc1_;
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         var _loc2_:int = 0;
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         this.btnBwd = null;
         this.btnFwd = null;
         this.blockChoices = null;
         TweenLite.killTweensOf(blockSprite);
         TweenLite.killTweensOf(this);
         _loc2_ = 0;
         while(_loc2_ < blockBackup.length)
         {
            PlayingBlock(blockBackup[_loc2_]).dispose();
            _loc2_++;
         }
         blockBackup = null;
         app.gamelevelsModel.removeEventListener("gameWasStarted",onGamestart);
         app.gamelevelsModel.removeEventListener("gameIsOver",onGameover);
         app.gamelevelsModel.removeEventListener("gameIsRestored",onGameRestored);
         app.removeEventListener("adHasBeenFinished",unlockCurrentBlockAdCb);
      }
      
      override public function dispose() : void
      {
         super.dispose();
         if(currentBlock != null)
         {
            TweenLite.killTweensOf(this.currentBlock);
            currentBlock = null;
         }
         if(popupBlockunlockWrapper != null)
         {
            app.removeOverlay(popupBlockunlockWrapper);
            popupBlockunlockWrapper = null;
         }
      }
   }
}

