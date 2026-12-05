package de.sponsorads.thesign.view.components.minigame
{
   import de.sponsorads.thesign.view.MainView;
   import de.sponsorads.thesign.view.components.minigame.blocks.PlayingBlock;
   import de.sponsorads.thesign.view.components.minigame.blocks.PlayingFieldBlock;
   import flash.geom.Point;
   import flash.utils.ByteArray;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   
   public class PlayingField extends MainView
   {
      
      public var level:Object;
      
      public var options:Array;
      
      public var fieldContent:Array;
      
      private var size:Number;
      
      private var padding:Number;
      
      public var perkBomb:PlayingFieldBlock;
      
      public var perkKey:PlayingFieldBlock;
      
      public var perkLightning:PlayingFieldBlock;
      
      public function PlayingField(level:Object)
      {
         super();
         this.level = level;
         this.fieldContent = [];
         this.size = 56 * app.config.stageScaleY;
         this.padding = 3 * app.config.stageScaleY;
         var myBA:ByteArray = new ByteArray();
         myBA.writeObject(level.playingfield);
         myBA.position = 0;
         this.options = myBA.readObject();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         this.setupField();
      }
      
      private function setupField() : void
      {
         var startX:int = 0;
         var i:int = 0;
         var j:int = 0;
         var block:PlayingFieldBlock = null;
         var startY:int = 0;
         for(i = 0; i < this.options.length; )
         {
            startX = 0;
            for(j = 0; j < this.options[i].length; )
            {
               block = new PlayingFieldBlock(this.options[i][j]);
               block.x = startX;
               block.y = startY;
               this.addChild(block);
               startX += Math.round(size + padding);
               j++;
            }
            startY += Math.round(size + padding);
            i++;
         }
      }
      
      public function incrPerks(obj:Object) : void
      {
         var fieldBlock:PlayingFieldBlock = null;
         var i:int = 0;
         for(i = 0; i < this.numChildren; )
         {
            fieldBlock = PlayingFieldBlock(this.getChildAt(i));
            if(fieldBlock.activeType == "perk" && fieldBlock.perkBlock != null)
            {
               if(obj.color == fieldBlock.perkBlock.color)
               {
                  fieldBlock.perkBlock.incrAmount();
               }
            }
            i++;
         }
      }
      
      private function saveResolveRow(blocksToRemove:Array, row:int, columnFrom:int, columnTo:int) : Array
      {
         var i:int = 0;
         for(i = columnFrom; i <= columnTo; )
         {
            if(!this.isAlreadyInBlocksToRemove(blocksToRemove,row,i))
            {
               blocksToRemove.push({
                  "kind":"row",
                  "row":row,
                  "column":i
               });
            }
            i++;
         }
         return blocksToRemove;
      }
      
      private function saveResolveColumn(blocksToRemove:Array, column:int, rowFrom:int, rowTo:int) : Array
      {
         var i:int = 0;
         for(i = rowFrom; i <= rowTo; )
         {
            if(!this.isAlreadyInBlocksToRemove(blocksToRemove,i,column))
            {
               blocksToRemove.push({
                  "kind":"column",
                  "row":i,
                  "column":column
               });
            }
            i++;
         }
         return blocksToRemove;
      }
      
      private function isAlreadyInBlocksToRemove(blocksToRemove:Array, row:int, column:int) : Boolean
      {
         var i:int = 0;
         for(i = 0; i < blocksToRemove.length; )
         {
            if(blocksToRemove[i]["row"] == row && blocksToRemove[i]["column"] == column)
            {
               return true;
            }
            i++;
         }
         return false;
      }
      
      public function checkResolve() : Array
      {
         var i:int = 0;
         var j:int = 0;
         var blockSettings:Object = null;
         var count:int = 0;
         var countSpecial:int = 0;
         var countNeeded:int = 0;
         var columnFrom:int = 0;
         var blocksToRemove:Array = [];
         for(i = 0; i < options.length; )
         {
            count = 0;
            countSpecial = 0;
            countNeeded = 0;
            columnFrom = 0;
            for(j = 0; j < options[i].length; )
            {
               blockSettings = this.fieldContent[options[i][j] - 2];
               if(options[i][j] == 0)
               {
                  if(count > 1 && count == countNeeded && countSpecial < count)
                  {
                     blocksToRemove = saveResolveRow(blocksToRemove,i,columnFrom,j);
                  }
                  countSpecial = 0;
                  countNeeded = 0;
                  count = 0;
                  columnFrom = j;
               }
               if(options[i][j] > 0)
               {
                  countNeeded++;
               }
               if(options[i][j] > 1 && blockSettings.kind != "numblock")
               {
                  count++;
                  if(blockSettings.kind != "playingblock")
                  {
                     countSpecial++;
                  }
               }
               j++;
            }
            if(count > 1 && count == countNeeded && countSpecial < count)
            {
               blocksToRemove = saveResolveRow(blocksToRemove,i,columnFrom,j);
            }
            i++;
         }
         var currentColumn:int = 0;
         var rowFrom:int = 0;
         count = 0;
         countSpecial = 0;
         countNeeded = 0;
         for(i = 0; i < options.length; )
         {
            blockSettings = this.fieldContent[options[i][currentColumn] - 2];
            if(options[i][currentColumn] == 0)
            {
               if(count > 1 && count == countNeeded && countSpecial < count)
               {
                  blocksToRemove = saveResolveColumn(blocksToRemove,currentColumn,rowFrom,i);
               }
               countSpecial = 0;
               countNeeded = 0;
               count = 0;
               rowFrom = i;
            }
            if(options[i][currentColumn] > 0)
            {
               countNeeded++;
            }
            if(options[i][currentColumn] > 1 && blockSettings.kind != "numblock")
            {
               count++;
               if(blockSettings.kind != "playingblock")
               {
                  countSpecial++;
               }
            }
            if(i + 1 == options.length && currentColumn + 1 < options[0].length)
            {
               if(count > 1 && count == countNeeded && countSpecial < count)
               {
                  blocksToRemove = saveResolveColumn(blocksToRemove,currentColumn,rowFrom,i);
               }
               count = 0;
               countSpecial = 0;
               countNeeded = 0;
               currentColumn += 1;
               rowFrom = 0;
               i = -1;
            }
            i++;
         }
         if(count > 1 && count == countNeeded && countSpecial < count)
         {
            blocksToRemove = saveResolveColumn(blocksToRemove,currentColumn,rowFrom,i);
         }
         return removeBlocks(blocksToRemove);
      }
      
      private function removeBlocks(blocksToRemove:Array) : Array
      {
         var i:int = 0;
         var j:int = 0;
         var removeResult:Object = null;
         var resolves:Array = [];
         for(i = 0; i < blocksToRemove.length; )
         {
            removeResult = this.removeBlock(blocksToRemove[i].column,blocksToRemove[i].row,"playingblock");
            if(removeResult != null)
            {
               if(options[blocksToRemove[i].row][blocksToRemove[i].column] > 0)
               {
                  options[blocksToRemove[i].row][blocksToRemove[i].column] = 1;
               }
               resolves.push(removeResult);
            }
            i++;
         }
         return resolves;
      }
      
      private function removeRow(index:int) : Array
      {
         var removeResult:Object = null;
         var i:int = 0;
         var resolve:Array = [];
         for(i = 0; i < options[index].length; )
         {
            removeResult = this.removeBlock(i,index);
            if(removeResult != null)
            {
               if(options[index][i] > 0)
               {
                  options[index][i] = 1;
               }
               resolve.push(this.removeBlock(i,index));
            }
            i++;
         }
         return resolve;
      }
      
      private function removeColumn(index:int) : Array
      {
         var removeResult:Object = null;
         var i:int = 0;
         var resolve:Array = [];
         for(i = 0; i < options.length; )
         {
            removeResult = this.removeBlock(index,i);
            if(removeResult != null)
            {
               if(options[i][index] > 0)
               {
                  options[i][index] = 1;
               }
               resolve.push(removeResult);
            }
            i++;
         }
         return resolve;
      }
      
      public function checkMovesLeft(blocks:Array) : Boolean
      {
         var block:PlayingBlock = null;
         var i:int = 0;
         var j:int = 0;
         var k:int = 0;
         var blockFits:int = 0;
         if(blocks != null && blocks.length > 0)
         {
            for(i = 0; i < blocks.length; )
            {
               block = PlayingBlock(blocks[i]);
               for(j = 0; j < options.length; )
               {
                  for(k = 0; k < options[j].length; )
                  {
                     blockFits = this.checkIfBlockFits(block,k,j);
                     if(blockFits == 0)
                     {
                        return true;
                     }
                     k++;
                  }
                  j++;
               }
               i++;
            }
         }
         if(app.minigame.sevengame != null && app.minigame.sevengame.choiceList != null && app.minigame.sevengame.choiceList.hasActiveBombs())
         {
            return true;
         }
         if(this.perkBomb != null && this.perkBomb.perkBlock != null && this.perkBomb.perkBlock.isActive || this.perkKey != null && this.perkKey.perkBlock != null && this.perkKey.perkBlock.isActive || this.perkLightning != null && this.perkLightning.perkBlock != null && this.perkLightning.perkBlock.isActive)
         {
            return true;
         }
         return false;
      }
      
      public function resolveBombDrop(block:PlayingBlock) : Array
      {
         var j:int = 0;
         var i:int = 0;
         var indexX:int = 0;
         var indexY:int = 0;
         var localCoords:Point = null;
         var blockFits:int = 0;
         var blockSettings:Object = null;
         var resolves:Array = [];
         var blockParts:Array = block.getBlockCoords();
         var blockMatrix:Array = [];
         for(i = 0; i < blockParts.length; )
         {
            localCoords = this.globalToLocal(blockParts[i]);
            indexX = Math.floor(localCoords.x / Math.round(size + padding));
            indexY = Math.floor(localCoords.y / Math.round(size + padding));
            blockFits = this.checkIfBlockPartFits(indexX,indexY,block.mode);
            if(blockFits != 0)
            {
               return null;
            }
            blockMatrix.push({
               "x":indexX,
               "y":indexY
            });
            i++;
         }
         for(j = 0; j < blockMatrix.length; )
         {
            blockSettings = this.removeBlock(blockMatrix[j].x,blockMatrix[j].y,"bomb");
            if(blockSettings != null)
            {
               resolves.push(JSON.parse(JSON.stringify(blockSettings)));
               options[blockMatrix[j].y][blockMatrix[j].x] = 1;
            }
            j++;
         }
         app.playSound("bombe");
         return resolves;
      }
      
      public function updateHoverHighlight(block:PlayingBlock) : void
      {
         var j:int = 0;
         var i:int = 0;
         var localCoords:Point = null;
         var indexX:int = 0;
         var indexY:int = 0;
         var posX:int = 0;
         var posY:int = 0;
         var fieldBlock:PlayingFieldBlock = null;
         var blockFits:int = 0;
         for(i = 0; i < this.numChildren; )
         {
            fieldBlock = PlayingFieldBlock(this.getChildAt(i));
            fieldBlock.hideHighlight();
            i++;
         }
         if(block == null)
         {
            return;
         }
         var blockParts:Array = block.getBlockCoords();
         for(i = 0; i < blockParts.length; )
         {
            localCoords = this.globalToLocal(blockParts[i]);
            indexX = Math.floor(localCoords.x / Math.round(size + padding));
            indexY = Math.floor(localCoords.y / Math.round(size + padding));
            posX = Math.round(size + padding) * indexX;
            posY = Math.round(size + padding) * indexY;
            blockFits = this.checkIfBlockPartFits(indexX,indexY,block.mode);
            if(blockFits == 0)
            {
               for(j = 0; j < this.numChildren; )
               {
                  fieldBlock = PlayingFieldBlock(this.getChildAt(j));
                  if(fieldBlock.x == posX && fieldBlock.y == posY)
                  {
                     fieldBlock.showHighlight();
                     break;
                  }
                  j++;
               }
            }
            i++;
         }
      }
      
      public function checkDroppedBlock(block:PlayingBlock) : int
      {
         var j:int = 0;
         var i:int = 0;
         var indexX:int = 0;
         var indexY:int = 0;
         var localCoords:Point = null;
         var blockFits:int = 0;
         var blockSettings:Object = null;
         var blockParts:Array = block.getBlockCoords();
         var blockMatrix:Array = [];
         for(i = 0; i < blockParts.length; )
         {
            localCoords = this.globalToLocal(blockParts[i]);
            indexX = Math.floor(localCoords.x / Math.round(size + padding));
            indexY = Math.floor(localCoords.y / Math.round(size + padding));
            blockFits = this.checkIfBlockPartFits(indexX,indexY,block.mode);
            if(blockFits != 0)
            {
               return blockFits;
            }
            blockMatrix.push({
               "x":indexX,
               "y":indexY
            });
            i++;
         }
         if(block.mode == "playingblock")
         {
            for(j = 0; j < blockMatrix.length; )
            {
               blockSettings = {
                  "color":block.color,
                  "kind":"playingblock"
               };
               this.fieldContent.push(blockSettings);
               options[blockMatrix[j].y][blockMatrix[j].x] = this.fieldContent.length + 1;
               this.setBlockPart(blockMatrix[j].x,blockMatrix[j].y,blockSettings);
               j++;
            }
         }
         return 0;
      }
      
      private function checkIfBlockPartFits(indexX:int, indexY:int, mode:String = "playingblock") : int
      {
         if(indexY < 0 || indexX < 0 || indexY > options.length - 1 || indexX > options[0].length - 1)
         {
            return 1;
         }
         if(options[indexY] == null || options[indexY][indexX] == null)
         {
            return 1;
         }
         if(options[indexY][indexX] == 0)
         {
            return 2;
         }
         if(options[indexY][indexX] > 1 && mode == "playingblock")
         {
            return 3;
         }
         return 0;
      }
      
      private function checkIfBlockFits(block:PlayingBlock, indexX:int, indexY:int) : int
      {
         var i:int = 0;
         var j:int = 0;
         var blockFits:int = 0;
         var blockOptions:Array = block.options;
         var countX:int = indexX;
         var countY:int = indexY;
         for(i = 0; i < blockOptions.length; )
         {
            for(j = 0; j < blockOptions[i].length; )
            {
               if(blockOptions[i][j] == 1)
               {
                  blockFits = this.checkIfBlockPartFits(countX,countY,block.mode);
                  if(blockFits != 0)
                  {
                     return 1;
                  }
               }
               countX++;
               j++;
            }
            countY++;
            countX = indexX;
            i++;
         }
         return 0;
      }
      
      public function resolveBombs() : Number
      {
         var fieldBlock:PlayingFieldBlock = null;
         var i:int = 0;
         var currentTimer:Number = 1;
         for(i = 0; i < this.numChildren; )
         {
            fieldBlock = PlayingFieldBlock(this.getChildAt(i));
            if(fieldBlock.blockSettings != null && !fieldBlock.blockSettings.isRemoved && fieldBlock.blockSettings.kind == "bomb" && fieldBlock.bombBlock != null)
            {
               currentTimer = fieldBlock.bombBlock.decrTimer();
               if(currentTimer <= 0)
               {
                  fieldBlock.bombBlock.explode();
                  break;
               }
            }
            i++;
         }
         return currentTimer;
      }
      
      public function checkTresorBlocks() : void
      {
         var indexX:int = 0;
         var indexY:int = 0;
         var fieldBlock:PlayingFieldBlock = null;
         var tresorReady:Boolean = false;
         var i:int = 0;
         for(i = 0; i < this.numChildren; )
         {
            fieldBlock = PlayingFieldBlock(this.getChildAt(i));
            if(fieldBlock.blockSettings != null && fieldBlock.blockSettings.kind == "tresor" && !fieldBlock.tresorBlock.isAnimated)
            {
               indexX = fieldBlock.blockSettings.column - 1;
               indexY = fieldBlock.blockSettings.row - 1;
               tresorReady = false;
               if(options[indexY - 1] != null && options[indexY - 1][indexX] != null && options[indexY - 1][indexX] == 1)
               {
                  tresorReady = true;
               }
               else if(options[indexY + 1] != null && options[indexY + 1][indexX] != null && options[indexY + 1][indexX] == 1)
               {
                  tresorReady = true;
               }
               else if(options[indexY] != null && options[indexY][indexX - 1] != null && options[indexY][indexX - 1] == 1)
               {
                  tresorReady = true;
               }
               else if(options[indexY] != null && options[indexY][indexX + 1] != null && options[indexY][indexX + 1] == 1)
               {
                  tresorReady = true;
               }
               if(tresorReady)
               {
                  fieldBlock.tresorBlock.startAnimation();
               }
            }
            i++;
         }
      }
      
      public function setExtrablock(blockSettings:Object, blockType:String) : void
      {
         var indexX:int = 0;
         var indexY:int = 0;
         var fieldBlock:PlayingFieldBlock = null;
         var i:int = 0;
         switch(blockType)
         {
            case "numblock":
            case "tresor":
            case "perks":
            case "lineblock":
               indexX = blockSettings.column - 1;
               indexY = blockSettings.row - 1;
               break;
            case "bomb":
               indexY = this.getRandomOpenRow("bomb");
               indexX = this.getRandomOpenColumn(indexY,"bomb");
         }
         if(indexX == -1 || indexY == -1)
         {
            return;
         }
         var posX:int = Math.round(size + padding) * indexX;
         var posY:int = Math.round(size + padding) * indexY;
         for(i = 0; i < this.numChildren; )
         {
            fieldBlock = PlayingFieldBlock(this.getChildAt(i));
            if(fieldBlock.x == posX && fieldBlock.y == posY)
            {
               this.fieldContent.push(blockSettings);
               options[indexY][indexX] = this.fieldContent.length + 1;
               fieldBlock.setBlock(blockSettings,true);
               if(blockType == "perks")
               {
                  fieldBlock.addEventListener("touch",onPerkTouched);
                  switch(blockSettings.kind)
                  {
                     case "perk_bomb":
                        this.perkBomb = fieldBlock;
                        break;
                     case "perk_key":
                        this.perkKey = fieldBlock;
                        break;
                     case "perk_lightning":
                        this.perkLightning = fieldBlock;
                  }
               }
               else if(blockType == "numblock")
               {
                  fieldBlock.addEventListener("touch",onNumblockTouched);
               }
               else if(blockType == "tresor")
               {
                  fieldBlock.addEventListener("touch",onTresorTouched);
               }
               break;
            }
            i++;
         }
      }
      
      private function onTresorTouched(evt:TouchEvent) : void
      {
         var indexX:Number = NaN;
         var indexY:Number = NaN;
         var blockSettings:Object = null;
         var target:PlayingFieldBlock = PlayingFieldBlock(evt.currentTarget);
         var touch:Touch = evt.getTouch(target);
         if(touch != null && touch.phase == "ended")
         {
            if(target.activeType == "tresor" && target.tresorBlock.isAnimated)
            {
               indexX = Math.floor(target.x / Math.round(size + padding));
               indexY = Math.floor(target.y / Math.round(size + padding));
               blockSettings = fieldContent[options[indexY][indexX] - 2];
               target.removeBlock();
               target.removeEventListener("touch",onNumblockTouched);
               app.minigame.sevengame.resolveTresorOpen(blockSettings);
               options[indexY][indexX] = 1;
               this.checkTresorBlocks();
            }
         }
      }
      
      private function onNumblockTouched(evt:TouchEvent) : void
      {
         var indexX:Number = NaN;
         var indexY:Number = NaN;
         var target:PlayingFieldBlock = PlayingFieldBlock(evt.currentTarget);
         var touch:Touch = evt.getTouch(target);
         if(touch != null && touch.phase == "ended")
         {
            if(this.perkKey != null && this.perkKey.perkBlock.isActive && target.activeType == "numblock")
            {
               indexX = Math.floor(target.x / Math.round(size + padding));
               indexY = Math.floor(target.y / Math.round(size + padding));
               options[indexY][indexX] = 1;
               target.removeBlock();
               target.removeEventListener("touch",onNumblockTouched);
               this.perkKey.perkBlock.used();
               if(!this.doesNumblockExist())
               {
                  indexX = Math.floor(this.perkKey.x / Math.round(size + padding));
                  indexY = Math.floor(this.perkKey.y / Math.round(size + padding));
                  options[indexY][indexX] = 0;
                  this.perkKey.removeBlock("numblock");
               }
               this.checkTresorBlocks();
               app.minigame.sevengame.checkMovesLeft();
            }
         }
      }
      
      private function doesNumblockExist() : Boolean
      {
         var blockSettings:Object = null;
         var i:int = 0;
         var j:int = 0;
         for(i = 0; i < options.length; )
         {
            for(j = 0; j < options[i].length; )
            {
               if(options[i][j] > 1)
               {
                  blockSettings = fieldContent[options[i][j] - 2];
                  if(blockSettings != null && blockSettings.kind == "numblock")
                  {
                     return true;
                  }
               }
               j++;
            }
            i++;
         }
         return false;
      }
      
      private function onPerkTouched(evt:TouchEvent) : void
      {
         var boostUsed:Boolean = false;
         var target:PlayingFieldBlock = PlayingFieldBlock(evt.currentTarget);
         var touch:Touch = evt.getTouch(target);
         if(touch != null && touch.phase == "ended")
         {
            if(target.activeType == "perk" && target.perkBlock.isActive)
            {
               switch(target.blockSettings.kind)
               {
                  case "perk_bomb":
                     boostUsed = app.minigame.sevengame.choiceList.resolveBombBoostUsed(1);
                     if(boostUsed)
                     {
                        this.perkBomb.perkBlock.used();
                        app.minigame.sevengame.checkMovesLeft();
                     }
                     break;
                  case "perk_lightning":
                     this.perkLightning.perkBlock.used();
                     this.resolveLightningUsage();
               }
            }
         }
      }
      
      public function animateNumblocks() : void
      {
         var fieldBlock:PlayingFieldBlock = null;
         var i:int = 0;
         for(i = 0; i < this.numChildren; )
         {
            fieldBlock = PlayingFieldBlock(this.getChildAt(i));
            if(fieldBlock.activeType == "numblock" && fieldBlock.numBlock != null)
            {
               fieldBlock.numBlock.startAnimation();
            }
            i++;
         }
      }
      
      public function stopNumblockAnimations() : void
      {
         var fieldBlock:PlayingFieldBlock = null;
         var i:int = 0;
         for(i = 0; i < this.numChildren; )
         {
            fieldBlock = PlayingFieldBlock(this.getChildAt(i));
            if(fieldBlock.activeType == "numblock" && fieldBlock.numBlock != null)
            {
               fieldBlock.numBlock.stopAnimation();
            }
            i++;
         }
      }
      
      public function resolveLightningUsage() : void
      {
         var blockSettings:Object = null;
         var i:int = 0;
         var j:int = 0;
         var resolves:Array = [];
         var possibleBlocks:Array = [];
         for(i = 0; i < options.length; )
         {
            for(j = 0; j < options[i].length; )
            {
               if(options[i][j] > 1)
               {
                  blockSettings = fieldContent[options[i][j] - 2];
                  if(blockSettings != null && (blockSettings.kind == "playingblock" || blockSettings.kind == "lineblock"))
                  {
                     possibleBlocks.push({
                        "indexX":j,
                        "indexY":i,
                        "kind":blockSettings.kind
                     });
                  }
               }
               j++;
            }
            i++;
         }
         possibleBlocks.sort(app.config.randomSort);
         for(i = 0; i < Math.min(5,possibleBlocks.length); )
         {
            blockSettings = this.removeBlock(possibleBlocks[i].indexX,possibleBlocks[i].indexY,"bomb");
            if(blockSettings != null)
            {
               resolves.push(JSON.parse(JSON.stringify(blockSettings)));
               options[possibleBlocks[i].indexY][possibleBlocks[i].indexX] = 1;
            }
            i++;
         }
         app.playSound("thunder");
         app.minigame.sevengame.processBlockResolve(resolves);
         this.checkTresorBlocks();
         app.minigame.sevengame.checkMovesLeft();
      }
      
      private function getRandomOpenColumn(row:int = -1, exclude_kind:String = null) : int
      {
         var i:int = 0;
         var j:* = 0;
         var blockSettings:Object = null;
         var columnsToReturn:Array = null;
         if(row < 0)
         {
            row = this.getRandomOpenRow();
         }
         var columns:Array = options[row];
         var cOptions:Array = [];
         var latestColumnAdded:* = 0;
         var hasOpenColumn:int = 0;
         for(i = 0; i < columns.length; )
         {
            if(columns[i] == 0)
            {
               if(latestColumnAdded < i && hasOpenColumn > 1)
               {
                  for(j = latestColumnAdded; j < i; )
                  {
                     if(columns[j] != null && columns[j] == 1)
                     {
                        cOptions.push(j);
                     }
                     j++;
                  }
               }
               hasOpenColumn = 0;
               latestColumnAdded = i;
            }
            else
            {
               if(exclude_kind != null)
               {
                  blockSettings = this.fieldContent[options[row][i] - 2];
                  if(blockSettings != null && blockSettings.kind == exclude_kind)
                  {
                     hasOpenColumn = 0;
                     break;
                  }
               }
               if(columns[i] == 1)
               {
                  hasOpenColumn++;
               }
            }
            i++;
         }
         if(latestColumnAdded < i && hasOpenColumn > 1)
         {
            for(j = latestColumnAdded; j < i; )
            {
               if(columns[j] != null && columns[j] == 1)
               {
                  cOptions.push(j);
               }
               j++;
            }
         }
         if(cOptions.length == 0)
         {
            return -1;
         }
         columnsToReturn = [];
         for(i = 0; i < cOptions.length; )
         {
            if(this.countOpenRows(cOptions[i]) > 1)
            {
               columnsToReturn.push(cOptions[i]);
            }
            i++;
         }
         if(columnsToReturn.length <= 0)
         {
            return cOptions[randomRange(0,cOptions.length - 1)];
         }
         return columnsToReturn[randomRange(0,columnsToReturn.length - 1)];
      }
      
      private function countOpenRows(column:int) : int
      {
         var i:int = 0;
         var openRowCount:int = 0;
         for(i = 0; i < options.length; )
         {
            if(options[i][column] == 1)
            {
               openRowCount += 1;
            }
            i++;
         }
         return openRowCount;
      }
      
      private function getRandomOpenRow(exclude_kind:String = null) : int
      {
         var hasOpenColumn:int = 0;
         var i:int = 0;
         var j:int = 0;
         var blockSettings:Object = null;
         var randomOpenRows:int = 0;
         var openRows:Array = [];
         for(i = 0; i < options.length; )
         {
            hasOpenColumn = 0;
            for(j = 0; j < options[i].length; )
            {
               if(options[i][j] == 0)
               {
                  hasOpenColumn = 0;
               }
               if(exclude_kind != null)
               {
                  blockSettings = this.fieldContent[options[i][j] - 2];
                  if(blockSettings != null && blockSettings.kind == exclude_kind)
                  {
                     hasOpenColumn = 0;
                     break;
                  }
               }
               if(options[i][j] == 1)
               {
                  hasOpenColumn++;
               }
               j++;
            }
            if(hasOpenColumn > 1 && this.getRandomOpenColumn(i,exclude_kind) != -1)
            {
               openRows.push(i);
            }
            i++;
         }
         if(openRows.length == 0)
         {
            return -1;
         }
         randomOpenRows = randomRange(0,openRows.length - 1);
         return openRows[randomOpenRows];
      }
      
      public function setBlockPart(indexX:int, indexY:int, blockSettings:Object) : void
      {
         var fieldBlock:PlayingFieldBlock = null;
         var i:int = 0;
         var posX:int = Math.round(size + padding) * indexX;
         var posY:int = Math.round(size + padding) * indexY;
         for(i = 0; i < this.numChildren; )
         {
            fieldBlock = PlayingFieldBlock(this.getChildAt(i));
            if(fieldBlock.x == posX && fieldBlock.y == posY)
            {
               fieldBlock.setBlock(blockSettings);
               break;
            }
            i++;
         }
      }
      
      public function removeBlock(indexX:int, indexY:int, mode:String = "playingblock") : Object
      {
         var blockSettings:Object = null;
         var fieldBlock:PlayingFieldBlock = null;
         var i:int = 0;
         var posX:int = Math.round(size + padding) * indexX;
         var posY:int = Math.round(size + padding) * indexY;
         var blockRemoved:Boolean = false;
         for(i = 0; i < this.numChildren; )
         {
            fieldBlock = PlayingFieldBlock(this.getChildAt(i));
            if(!(fieldBlock.activeType == "perk" || fieldBlock.activeType == "numblock" || fieldBlock.activeType == "tresor"))
            {
               if(fieldBlock.x == posX && fieldBlock.y == posY)
               {
                  blockSettings = fieldBlock.blockSettings;
                  blockRemoved = fieldBlock.removeBlock(mode);
                  break;
               }
            }
            i++;
         }
         if(blockRemoved)
         {
            return blockSettings;
         }
         return null;
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         level = null;
         options = null;
         fieldContent = null;
      }
      
      override public function dispose() : void
      {
         var fieldBlock:PlayingFieldBlock = null;
         var i:int = 0;
         super.dispose();
         if(perkBomb != null)
         {
            perkBomb = null;
         }
         if(perkKey != null)
         {
            perkKey = null;
         }
         if(perkLightning != null)
         {
            perkLightning = null;
         }
         if(perkBomb != null)
         {
            perkBomb = null;
         }
         for(i = 0; i < this.numChildren; )
         {
            fieldBlock = PlayingFieldBlock(this.getChildAt(i));
            fieldBlock.removeEventListener("touch",onPerkTouched);
            fieldBlock.addEventListener("touch",onNumblockTouched);
            fieldBlock.addEventListener("touch",onTresorTouched);
            i++;
         }
      }
   }
}

