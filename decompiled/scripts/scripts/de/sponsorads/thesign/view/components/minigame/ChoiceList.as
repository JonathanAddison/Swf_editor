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
      
      public function ChoiceList(level:Object, choices:Array)
      {
         super();
         bgHeight = 229 * app.config.stageScaleY;
         this.level = level;
         this.blockChoices = choices;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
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
      
      private function onGamestart(evt:Event) : void
      {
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
      
      private function onGameover(evt:Event) : void
      {
         this.gameover = evt.data.result_desc;
      }
      
      private function onGameRestored(evt:Event) : void
      {
         this.gameover = "";
      }
      
      private function onArrowClicked(evt:Event) : void
      {
         var tut:Object;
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
         var i:int = 0;
         blockSprite.x = app.config.stageWidth;
         btnBwd.visible = false;
         btnFwd.visible = false;
         for(i = 0; i < 6; )
         {
            this.createBlock(i);
            i++;
         }
      }
      
      private function getColorExclusions() : Array
      {
         var playingBlock:PlayingBlock = null;
         var i:int = 0;
         var exclusions:Array = [];
         var latestColor:uint = 0;
         for(i = 3; i < 5; )
         {
            if(blockSprite.numChildren - 1 < i)
            {
               break;
            }
            playingBlock = PlayingBlock(blockSprite.getChildAt(i));
            if(i > 3 && latestColor == playingBlock.color)
            {
               exclusions.push(playingBlock.color);
               break;
            }
            latestColor = uint(playingBlock.color);
            i++;
         }
         return exclusions;
      }
      
      private function createBlock(index:int) : void
      {
         var option:Object = this.getBlockOption();
         var exclusion:Array = this.getColorExclusions();
         var color:uint = app.minigame.getColorOption(exclusion);
         var status:String = "open";
         if(index >= 3)
         {
            status = "closed";
         }
         var block:PlayingBlock = new PlayingBlock(option["form"],color,status,index);
         blockSprite.addChild(block);
         block.scaleX = 0.7;
         block.scaleY = Math.min(0.7,bgHeight / block.height);
         block.x = this.getXValue(index,block);
         block.y = block.getCenterY();
         block.addEventListener("touch",touchHandler);
         TweenMax.fromTo(block,0.3,{"alpha":0},{"alpha":1});
      }
      
      private function getBlockOption() : Object
      {
         var i:int = 0;
         var j:int = 0;
         var nextOption:Number = NaN;
         var possibleOptions:Array = [];
         for(i = 0; i < this.blockChoices.length; )
         {
            if(i != this.latestBlockOption)
            {
               for(j = 0; j < this.blockChoices[i].pct; )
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
            return this.blockChoices[randomRange(0,blockChoices.length - 1)];
         }
         nextOption = randomRange(0,possibleOptions.length - 1);
         this.latestBlockOption = possibleOptions[nextOption];
         return this.blockChoices[this.latestBlockOption];
      }
      
      private function getXValue(index:int, block:PlayingBlock) : Number
      {
         var indexVal:Number = Math.floor(index / 3);
         var xVal:Number = app.config.stageWidth * indexVal;
         switch(index)
         {
            case 0:
            case 3:
               xVal += 10 * app.config.stageScaleX;
               break;
            case 1:
            case 4:
               xVal += app.config.stageWidth * 0.5;
               break;
            case 2:
            case 5:
               xVal += app.config.stageWidth - 10 * app.config.stageScaleX;
         }
         if(index == 1 || index == 4)
         {
            xVal -= block.width * 0.5;
         }
         else if(index == 2 || index == 5)
         {
            xVal -= block.width;
         }
         return xVal;
      }
      
      public function hasActiveBombs() : Boolean
      {
         var playingBlock:PlayingBlock = null;
         var i:int = 0;
         for(i = 0; i < 3; )
         {
            playingBlock = PlayingBlock(blockSprite.getChildAt(i));
            if(playingBlock.mode == "bomb")
            {
               return true;
            }
            i++;
         }
         return false;
      }
      
      private function touchHandler(evt:TouchEvent) : void
      {
         var globalXDiff:Number = NaN;
         var globalYDiff:Number = NaN;
         var localLocation:Point = null;
         var popupBlockunlock:PopupBlockunlock = null;
         var scaleDiffX:Number = NaN;
         var scaleDiffY:Number = NaN;
         var tX:Number = NaN;
         var tY:Number = NaN;
         var target:PlayingBlock = PlayingBlock(evt.currentTarget);
         var touch:Touch = evt.getTouch(this);
         if(touch != null)
         {
            globalXDiff = touch.previousGlobalX - touch.globalX;
            globalYDiff = touch.previousGlobalY - touch.globalY;
            localLocation = this.globalToLocal(new Point(touch.globalX,touch.globalY));
            if(touch.phase == "began")
            {
               if(target != this.currentBlock)
               {
                  this.currentBlock = target;
               }
               else if(this.currentBlock != null)
               {
                  return;
               }
               if(target.status == "closed")
               {
                  this.currentBlock = target;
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
                     popupBlockunlock = new PopupBlockunlock();
                     this.popupBlockunlockWrapper = new PopupBlockunlockWrapper();
                     app.addOverlay(this.popupBlockunlockWrapper);
                     this.popupBlockunlockWrapper.show(popupBlockunlock,this.blockunlocksByAds,unlockCurrentBlock);
                  }
                  return;
               }
               TweenLite.killTweensOf(target);
               this.currentBlock = target;
               this.currentBlockStartX = target.x;
               this.currentBlockStartY = target.y;
               if(target.mode != "bomb" && this.gameover == "NoTurnsLeft")
               {
                  app.gamelevelsModel.buyTurns(this.level);
                  return;
               }
               scaleDiffX = 1 / target.scaleX;
               scaleDiffY = 1 / target.scaleY;
               tX = localLocation.x + blockSprite.x * -1 - target.width * scaleDiffX * 0.5;
               tY = localLocation.y - target.getInternalBlockBottom() * scaleDiffY - -80 * app.config.stageScaleY;
               TweenLite.killTweensOf(this.currentBlock);
               TweenLite.to(this.currentBlock,0.05,{
                  "alpha":0.7,
                  "scaleX":this.currentBlock.oScaleX,
                  "scaleY":this.currentBlock.oScaleY,
                  "x":tX,
                  "y":tY
               });
            }
            else if(touch.phase == "moved")
            {
               if(this.currentBlock == null || target.status == "closed" || this.gameover == "NoTurnsLeft" && target.mode != "bomb")
               {
                  return;
               }
               target.x -= globalXDiff;
               target.y -= globalYDiff;
               app.minigame.sevengame.playingField.updateHoverHighlight(target);
            }
            else if(touch.phase == "ended")
            {
               if(this.currentBlock == null || target.status == "closed")
               {
                  return;
               }
               app.minigame.sevengame.playingField.updateHoverHighlight(null);
               this.dispatchEventWith("blockHasDropped",false,target);
            }
         }
      }
      
      public function resolveBlockBoostUsed() : Boolean
      {
         var xTo:Number = NaN;
         var yTo:Number = NaN;
         var playingBlock:PlayingBlock = null;
         var i:int = 0;
         if(this.boostInProgress)
         {
            return false;
         }
         this.boostInProgress = true;
         for(i = 0; i < 3; )
         {
            playingBlock = PlayingBlock(blockSprite.getChildAt(i));
            playingBlock.removeEventListener("touch",touchHandler);
            if(playingBlock != null)
            {
               xTo = playingBlock.x + playingBlock.width * 0.5;
               yTo = playingBlock.y + playingBlock.height * 0.5;
               TweenLite.to(playingBlock,0.5,{
                  "scaleX":0,
                  "scaleY":0,
                  "x":xTo,
                  "y":yTo,
                  "ease":Back.easeIn
               });
            }
            i++;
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
         var i:int;
         var scaleXTo:Number = 0.7;
         for(i = 0; i < 3; )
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
      
      public function resolveBombBoostUsed(bombAmount:int) : Boolean
      {
         var playingBlock:PlayingBlock = null;
         if(this.boostInProgress)
         {
            return false;
         }
         this.boostInProgress = true;
         var i:int = 0;
         if(bombAmount == 1)
         {
            i = 1;
            bombAmount = 2;
         }
         while(i < bombAmount)
         {
            playingBlock = PlayingBlock(blockSprite.getChildAt(i));
            playingBlock.removeEventListener("touch",touchHandler);
            if(playingBlock != null)
            {
               TweenLite.to(playingBlock,1,{
                  "y":app.config.stageHeight + playingBlock.height,
                  "ease":Back.easeInOut
               });
            }
            i++;
         }
         app.playSound("block_list_move");
         if(bombAmount == 2)
         {
            bombAmount = 1;
         }
         TweenLite.to(this,0,{
            "delay":1 + 0.1,
            "onComplete":resolveBombBoostUsedFinish,
            "onCompleteParams":[bombAmount]
         });
         return true;
      }
      
      private function resolveBombBoostUsedFinish(bombAmount:int) : void
      {
         var targetY:Number;
         var playingBlock:PlayingBlock;
         var tween_speed:Number;
         var color:uint = 15235706;
         var i:int = 0;
         if(bombAmount == 1)
         {
            i = 1;
            bombAmount = 2;
         }
         for(tween_speed = 0.6; i < bombAmount; )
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
      
      private function unlockCurrentBlock(kind:String) : void
      {
         var paymentSuccess:Boolean = false;
         var price:Number = NaN;
         app.log("unlockCurrentBlock " + kind);
         if(this.currentBlock == null || kind == "cancelled")
         {
            this.currentBlock = null;
            this.blockToUnlock = null;
            return;
         }
         this.blockToUnlock = this.currentBlock;
         this.currentBlock = null;
         if(kind == "ad")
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
            paymentSuccess = false;
            price = 0;
            if(kind != "boost_used")
            {
               price = int(app.settingsModel.getSetting("block_unlock_cost"));
               paymentSuccess = app.changeCurrency(price * -1);
            }
            if(paymentSuccess || kind == "boost_used")
            {
               this.blockToUnlock.setStatus("open");
               app.playSound("block_unlock");
               this.dispatchEventWith("blockHasUnlocked",false);
               app.settingsModel.saveEvent({
                  "kind":"block_unlocked",
                  "level_id":this.level.id,
                  "bought":paymentSuccess,
                  "boost_used":kind == "boost_used",
                  "price":price
               });
            }
            this.blockToUnlock = null;
         }
      }
      
      private function unlockCurrentBlockAdCb(evt:Event) : void
      {
         app.removeEventListener("adHasBeenFinished",unlockCurrentBlockAdCb);
         if(evt.data.result == "success" && this.blockToUnlock != null)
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
      
      public function resetCurrentBlock(blockFitting:int) : void
      {
         var blockReplaced:Boolean = false;
         var block:PlayingBlock = null;
         var i:int = 0;
         var targetY:Number = NaN;
         if(this.currentBlock == null)
         {
            return;
         }
         if(blockFitting == 0)
         {
            blockSprite.removeChild(this.currentBlock);
            blockReplaced = false;
            for(i = blockBackup.length - 1; i >= 0; )
            {
               block = PlayingBlock(blockBackup[i]);
               if(block.listIndex == this.currentBlock.listIndex)
               {
                  blockReplaced = true;
                  this.blockSprite.addChildAt(block,block.listIndex);
                  block.addEventListener("touch",touchHandler);
                  targetY = block.getCenterY();
                  TweenLite.to(block,1,{
                     "y":targetY,
                     "ease":Back.easeInOut
                  });
                  this.blockBackup.splice(i,1);
                  break;
               }
               i--;
            }
            if(!blockReplaced)
            {
               for(i = 0; i < blockSprite.numChildren; )
               {
                  block = PlayingBlock(blockSprite.getChildAt(i));
                  block.listIndex = i;
                  TweenLite.to(block,0.2,{"x":getXValue(i,block)});
                  i++;
               }
               TweenLite.to(this,0,{
                  "delay":0.2 * 2,
                  "onComplete":createBlock,
                  "onCompleteParams":[i]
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
         var block:PlayingBlock = null;
         var i:int = 0;
         var openBlocks:Array = getOpenBlocks();
         if(openBlocks.length == 0)
         {
            for(i = 0; i < 3; )
            {
               block = PlayingBlock(blockSprite.getChildAt(i));
               if(block.status == "closed")
               {
                  block.setStatus("open");
               }
               i++;
            }
            app.playSound("block_unlock");
         }
      }
      
      private function resetCurrentBlockFinish(animTarget:PlayingBlock) : void
      {
         if(animTarget == this.currentBlock)
         {
            this.currentBlock = null;
         }
      }
      
      public function getOpenBlocks() : Array
      {
         var block:PlayingBlock = null;
         var i:int = 0;
         var blocks:Array = [];
         for(i = 0; i < blockSprite.numChildren; )
         {
            block = PlayingBlock(blockSprite.getChildAt(i));
            if(block.status == "open")
            {
               blocks.push(block);
            }
            i++;
         }
         return blocks;
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         var i:int = 0;
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         this.btnBwd = null;
         this.btnFwd = null;
         this.blockChoices = null;
         TweenLite.killTweensOf(blockSprite);
         TweenLite.killTweensOf(this);
         for(i = 0; i < blockBackup.length; )
         {
            PlayingBlock(blockBackup[i]).dispose();
            i++;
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

