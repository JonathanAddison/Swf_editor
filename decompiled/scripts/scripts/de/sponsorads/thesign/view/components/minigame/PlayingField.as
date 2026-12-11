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
      
      public function PlayingField(param1:Object)
      {
         super();
         this.level = param1;
         this.fieldContent = [];
         this.size = 56 * app.config.stageScaleY;
         this.padding = 3 * app.config.stageScaleY;
         var _loc2_:ByteArray = new ByteArray();
         _loc2_.writeObject(param1.playingfield);
         _loc2_.position = 0;
         this.options = _loc2_.readObject();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         this.setupField();
      }
      
      private function setupField() : void
      {
         var _loc5_:int = 0;
         var _loc1_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:PlayingFieldBlock = null;
         var _loc2_:int = 0;
         _loc1_ = 0;
         while(_loc1_ < this.options.length)
         {
            _loc5_ = 0;
            _loc3_ = 0;
            while(_loc3_ < this.options[_loc1_].length)
            {
               _loc4_ = new PlayingFieldBlock(this.options[_loc1_][_loc3_]);
               _loc4_.x = _loc5_;
               _loc4_.y = _loc2_;
               this.addChild(_loc4_);
               _loc5_ += Math.round(size + padding);
               _loc3_++;
            }
            _loc2_ += Math.round(size + padding);
            _loc1_++;
         }
      }
      
      public function incrPerks(param1:Object) : void
      {
         var _loc2_:PlayingFieldBlock = null;
         var _loc3_:int = 0;
         _loc3_ = 0;
         while(_loc3_ < this.numChildren)
         {
            _loc2_ = PlayingFieldBlock(this.getChildAt(_loc3_));
            if(_loc2_.activeType == "perk" && _loc2_.perkBlock != null)
            {
               if(param1.color == _loc2_.perkBlock.color)
               {
                  _loc2_.perkBlock.incrAmount();
               }
            }
            _loc3_++;
         }
      }
      
      private function saveResolveRow(param1:Array, param2:int, param3:int, param4:int) : Array
      {
         var _loc5_:int = 0;
         _loc5_ = param3;
         while(_loc5_ <= param4)
         {
            if(!this.isAlreadyInBlocksToRemove(param1,param2,_loc5_))
            {
               param1.push({
                  "kind":"row",
                  "row":param2,
                  "column":_loc5_
               });
            }
            _loc5_++;
         }
         return param1;
      }
      
      private function saveResolveColumn(param1:Array, param2:int, param3:int, param4:int) : Array
      {
         var _loc5_:int = 0;
         _loc5_ = param3;
         while(_loc5_ <= param4)
         {
            if(!this.isAlreadyInBlocksToRemove(param1,_loc5_,param2))
            {
               param1.push({
                  "kind":"column",
                  "row":_loc5_,
                  "column":param2
               });
            }
            _loc5_++;
         }
         return param1;
      }
      
      private function isAlreadyInBlocksToRemove(param1:Array, param2:int, param3:int) : Boolean
      {
         var _loc4_:int = 0;
         _loc4_ = 0;
         while(_loc4_ < param1.length)
         {
            if(param1[_loc4_]["row"] == param2 && param1[_loc4_]["column"] == param3)
            {
               return true;
            }
            _loc4_++;
         }
         return false;
      }
      
      public function checkResolve() : Array
      {
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc2_:Object = null;
         var _loc4_:int = 0;
         var _loc3_:int = 0;
         var _loc5_:int = 0;
         var _loc9_:int = 0;
         var _loc6_:Array = [];
         _loc7_ = 0;
         while(_loc7_ < options.length)
         {
            _loc4_ = 0;
            _loc3_ = 0;
            _loc5_ = 0;
            _loc9_ = 0;
            _loc8_ = 0;
            while(_loc8_ < options[_loc7_].length)
            {
               _loc2_ = this.fieldContent[options[_loc7_][_loc8_] - 2];
               if(options[_loc7_][_loc8_] == 0)
               {
                  if(_loc4_ > 1 && _loc4_ == _loc5_ && _loc3_ < _loc4_)
                  {
                     _loc6_ = saveResolveRow(_loc6_,_loc7_,_loc9_,_loc8_);
                  }
                  _loc3_ = 0;
                  _loc5_ = 0;
                  _loc4_ = 0;
                  _loc9_ = _loc8_;
               }
               if(options[_loc7_][_loc8_] > 0)
               {
                  _loc5_++;
               }
               if(options[_loc7_][_loc8_] > 1 && _loc2_.kind != "numblock")
               {
                  _loc4_++;
                  if(_loc2_.kind != "playingblock")
                  {
                     _loc3_++;
                  }
               }
               _loc8_++;
            }
            if(_loc4_ > 1 && _loc4_ == _loc5_ && _loc3_ < _loc4_)
            {
               _loc6_ = saveResolveRow(_loc6_,_loc7_,_loc9_,_loc8_);
            }
            _loc7_++;
         }
         var _loc1_:int = 0;
         var _loc10_:int = 0;
         _loc4_ = 0;
         _loc3_ = 0;
         _loc5_ = 0;
         _loc7_ = 0;
         while(_loc7_ < options.length)
         {
            _loc2_ = this.fieldContent[options[_loc7_][_loc1_] - 2];
            if(options[_loc7_][_loc1_] == 0)
            {
               if(_loc4_ > 1 && _loc4_ == _loc5_ && _loc3_ < _loc4_)
               {
                  _loc6_ = saveResolveColumn(_loc6_,_loc1_,_loc10_,_loc7_);
               }
               _loc3_ = 0;
               _loc5_ = 0;
               _loc4_ = 0;
               _loc10_ = _loc7_;
            }
            if(options[_loc7_][_loc1_] > 0)
            {
               _loc5_++;
            }
            if(options[_loc7_][_loc1_] > 1 && _loc2_.kind != "numblock")
            {
               _loc4_++;
               if(_loc2_.kind != "playingblock")
               {
                  _loc3_++;
               }
            }
            if(_loc7_ + 1 == options.length && _loc1_ + 1 < options[0].length)
            {
               if(_loc4_ > 1 && _loc4_ == _loc5_ && _loc3_ < _loc4_)
               {
                  _loc6_ = saveResolveColumn(_loc6_,_loc1_,_loc10_,_loc7_);
               }
               _loc4_ = 0;
               _loc3_ = 0;
               _loc5_ = 0;
               _loc1_ += 1;
               _loc10_ = 0;
               _loc7_ = -1;
            }
            _loc7_++;
         }
         if(_loc4_ > 1 && _loc4_ == _loc5_ && _loc3_ < _loc4_)
         {
            _loc6_ = saveResolveColumn(_loc6_,_loc1_,_loc10_,_loc7_);
         }
         return removeBlocks(_loc6_);
      }
      
      private function removeBlocks(param1:Array) : Array
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:Object = null;
         var _loc2_:Array = [];
         _loc3_ = 0;
         while(_loc3_ < param1.length)
         {
            _loc5_ = this.removeBlock(param1[_loc3_].column,param1[_loc3_].row,"playingblock");
            if(_loc5_ != null)
            {
               if(options[param1[_loc3_].row][param1[_loc3_].column] > 0)
               {
                  options[param1[_loc3_].row][param1[_loc3_].column] = 1;
               }
               _loc2_.push(_loc5_);
            }
            _loc3_++;
         }
         return _loc2_;
      }
      
      private function removeRow(param1:int) : Array
      {
         var _loc4_:Object = null;
         var _loc3_:int = 0;
         var _loc2_:Array = [];
         _loc3_ = 0;
         while(_loc3_ < options[param1].length)
         {
            _loc4_ = this.removeBlock(_loc3_,param1);
            if(_loc4_ != null)
            {
               if(options[param1][_loc3_] > 0)
               {
                  options[param1][_loc3_] = 1;
               }
               _loc2_.push(this.removeBlock(_loc3_,param1));
            }
            _loc3_++;
         }
         return _loc2_;
      }
      
      private function removeColumn(param1:int) : Array
      {
         var _loc4_:Object = null;
         var _loc3_:int = 0;
         var _loc2_:Array = [];
         _loc3_ = 0;
         while(_loc3_ < options.length)
         {
            _loc4_ = this.removeBlock(param1,_loc3_);
            if(_loc4_ != null)
            {
               if(options[_loc3_][param1] > 0)
               {
                  options[_loc3_][param1] = 1;
               }
               _loc2_.push(_loc4_);
            }
            _loc3_++;
         }
         return _loc2_;
      }
      
      public function checkMovesLeft(param1:Array) : Boolean
      {
         var _loc4_:PlayingBlock = null;
         var _loc3_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc2_:int = 0;
         if(param1 != null && param1.length > 0)
         {
            _loc3_ = 0;
            while(_loc3_ < param1.length)
            {
               _loc4_ = PlayingBlock(param1[_loc3_]);
               _loc5_ = 0;
               while(_loc5_ < options.length)
               {
                  _loc6_ = 0;
                  while(_loc6_ < options[_loc5_].length)
                  {
                     _loc2_ = this.checkIfBlockFits(_loc4_,_loc6_,_loc5_);
                     if(_loc2_ == 0)
                     {
                        return true;
                     }
                     _loc6_++;
                  }
                  _loc5_++;
               }
               _loc3_++;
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
      
      public function resolveBombDrop(param1:PlayingBlock) : Array
      {
         var _loc7_:int = 0;
         var _loc6_:int = 0;
         var _loc11_:int = 0;
         var _loc10_:int = 0;
         var _loc8_:Point = null;
         var _loc5_:int = 0;
         var _loc4_:Object = null;
         var _loc2_:Array = [];
         var _loc3_:Array = param1.getBlockCoords();
         var _loc9_:Array = [];
         _loc6_ = 0;
         while(_loc6_ < _loc3_.length)
         {
            _loc8_ = this.globalToLocal(_loc3_[_loc6_]);
            _loc11_ = Math.floor(_loc8_.x / Math.round(size + padding));
            _loc10_ = Math.floor(_loc8_.y / Math.round(size + padding));
            _loc5_ = this.checkIfBlockPartFits(_loc11_,_loc10_,param1.mode);
            if(_loc5_ != 0)
            {
               return null;
            }
            _loc9_.push({
               "x":_loc11_,
               "y":_loc10_
            });
            _loc6_++;
         }
         _loc7_ = 0;
         while(_loc7_ < _loc9_.length)
         {
            _loc4_ = this.removeBlock(_loc9_[_loc7_].x,_loc9_[_loc7_].y,"bomb");
            if(_loc4_ != null)
            {
               _loc2_.push(JSON.parse(JSON.stringify(_loc4_)));
               options[_loc9_[_loc7_].y][_loc9_[_loc7_].x] = 1;
            }
            _loc7_++;
         }
         app.playSound("bombe");
         return _loc2_;
      }
      
      public function updateHoverHighlight(param1:PlayingBlock) : void
      {
         var _loc8_:int = 0;
         var _loc7_:int = 0;
         var _loc9_:Point = null;
         var _loc11_:int = 0;
         var _loc10_:int = 0;
         var _loc2_:int = 0;
         var _loc4_:int = 0;
         var _loc6_:PlayingFieldBlock = null;
         var _loc5_:int = 0;
         _loc7_ = 0;
         while(_loc7_ < this.numChildren)
         {
            _loc6_ = PlayingFieldBlock(this.getChildAt(_loc7_));
            _loc6_.hideHighlight();
            _loc7_++;
         }
         if(param1 == null)
         {
            return;
         }
         var _loc3_:Array = param1.getBlockCoords();
         _loc7_ = 0;
         while(_loc7_ < _loc3_.length)
         {
            _loc9_ = this.globalToLocal(_loc3_[_loc7_]);
            _loc11_ = Math.floor(_loc9_.x / Math.round(size + padding));
            _loc10_ = Math.floor(_loc9_.y / Math.round(size + padding));
            _loc2_ = Math.round(size + padding) * _loc11_;
            _loc4_ = Math.round(size + padding) * _loc10_;
            _loc5_ = this.checkIfBlockPartFits(_loc11_,_loc10_,param1.mode);
            if(_loc5_ == 0)
            {
               _loc8_ = 0;
               while(_loc8_ < this.numChildren)
               {
                  _loc6_ = PlayingFieldBlock(this.getChildAt(_loc8_));
                  if(_loc6_.x == _loc2_ && _loc6_.y == _loc4_)
                  {
                     _loc6_.showHighlight();
                     break;
                  }
                  _loc8_++;
               }
            }
            _loc7_++;
         }
      }
      
      public function checkDroppedBlock(param1:PlayingBlock) : int
      {
         var _loc6_:int = 0;
         var _loc5_:int = 0;
         var _loc10_:int = 0;
         var _loc9_:int = 0;
         var _loc7_:Point = null;
         var _loc4_:int = 0;
         var _loc3_:Object = null;
         var _loc2_:Array = param1.getBlockCoords();
         var _loc8_:Array = [];
         _loc5_ = 0;
         while(_loc5_ < _loc2_.length)
         {
            _loc7_ = this.globalToLocal(_loc2_[_loc5_]);
            _loc10_ = Math.floor(_loc7_.x / Math.round(size + padding));
            _loc9_ = Math.floor(_loc7_.y / Math.round(size + padding));
            _loc4_ = this.checkIfBlockPartFits(_loc10_,_loc9_,param1.mode);
            if(_loc4_ != 0)
            {
               return _loc4_;
            }
            _loc8_.push({
               "x":_loc10_,
               "y":_loc9_
            });
            _loc5_++;
         }
         if(param1.mode == "playingblock")
         {
            _loc6_ = 0;
            while(_loc6_ < _loc8_.length)
            {
               _loc3_ = {
                  "color":param1.color,
                  "kind":"playingblock"
               };
               this.fieldContent.push(_loc3_);
               options[_loc8_[_loc6_].y][_loc8_[_loc6_].x] = this.fieldContent.length + 1;
               this.setBlockPart(_loc8_[_loc6_].x,_loc8_[_loc6_].y,_loc3_);
               _loc6_++;
            }
         }
         return 0;
      }
      
      private function checkIfBlockPartFits(param1:int, param2:int, param3:String = "playingblock") : int
      {
         if(param2 < 0 || param1 < 0 || param2 > options.length - 1 || param1 > options[0].length - 1)
         {
            return 1;
         }
         if(options[param2] == null || options[param2][param1] == null)
         {
            return 1;
         }
         if(options[param2][param1] == 0)
         {
            return 2;
         }
         if(options[param2][param1] > 1 && param3 == "playingblock")
         {
            return 3;
         }
         return 0;
      }
      
      private function checkIfBlockFits(param1:PlayingBlock, param2:int, param3:int) : int
      {
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc4_:int = 0;
         var _loc6_:Array = param1.options;
         var _loc9_:int = param2;
         var _loc5_:int = param3;
         _loc7_ = 0;
         while(_loc7_ < _loc6_.length)
         {
            _loc8_ = 0;
            while(_loc8_ < _loc6_[_loc7_].length)
            {
               if(_loc6_[_loc7_][_loc8_] == 1)
               {
                  _loc4_ = this.checkIfBlockPartFits(_loc9_,_loc5_,param1.mode);
                  if(_loc4_ != 0)
                  {
                     return 1;
                  }
               }
               _loc9_++;
               _loc8_++;
            }
            _loc5_++;
            _loc9_ = param2;
            _loc7_++;
         }
         return 0;
      }
      
      public function resolveBombs() : Number
      {
         var _loc2_:PlayingFieldBlock = null;
         var _loc3_:int = 0;
         var _loc1_:Number = 1;
         _loc3_ = 0;
         while(_loc3_ < this.numChildren)
         {
            _loc2_ = PlayingFieldBlock(this.getChildAt(_loc3_));
            if(_loc2_.blockSettings != null && !_loc2_.blockSettings.isRemoved && _loc2_.blockSettings.kind == "bomb" && _loc2_.bombBlock != null)
            {
               _loc1_ = _loc2_.bombBlock.decrTimer();
               if(_loc1_ <= 0)
               {
                  _loc2_.bombBlock.explode();
                  break;
               }
            }
            _loc3_++;
         }
         return _loc1_;
      }
      
      public function checkTresorBlocks() : void
      {
         var _loc4_:int = 0;
         var _loc3_:int = 0;
         var _loc1_:PlayingFieldBlock = null;
         var _loc5_:Boolean = false;
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < this.numChildren)
         {
            _loc1_ = PlayingFieldBlock(this.getChildAt(_loc2_));
            if(_loc1_.blockSettings != null && _loc1_.blockSettings.kind == "tresor" && !_loc1_.tresorBlock.isAnimated)
            {
               _loc4_ = _loc1_.blockSettings.column - 1;
               _loc3_ = _loc1_.blockSettings.row - 1;
               _loc5_ = false;
               if(options[_loc3_ - 1] != null && options[_loc3_ - 1][_loc4_] != null && options[_loc3_ - 1][_loc4_] == 1)
               {
                  _loc5_ = true;
               }
               else if(options[_loc3_ + 1] != null && options[_loc3_ + 1][_loc4_] != null && options[_loc3_ + 1][_loc4_] == 1)
               {
                  _loc5_ = true;
               }
               else if(options[_loc3_] != null && options[_loc3_][_loc4_ - 1] != null && options[_loc3_][_loc4_ - 1] == 1)
               {
                  _loc5_ = true;
               }
               else if(options[_loc3_] != null && options[_loc3_][_loc4_ + 1] != null && options[_loc3_][_loc4_ + 1] == 1)
               {
                  _loc5_ = true;
               }
               if(_loc5_)
               {
                  _loc1_.tresorBlock.startAnimation();
               }
            }
            _loc2_++;
         }
      }
      
      public function setExtrablock(param1:Object, param2:String) : void
      {
         var _loc8_:int = 0;
         var _loc7_:int = 0;
         var _loc5_:PlayingFieldBlock = null;
         var _loc6_:int = 0;
         switch(param2)
         {
            case "numblock":
            case "tresor":
            case "perks":
            case "lineblock":
               _loc8_ = param1.column - 1;
               _loc7_ = param1.row - 1;
               break;
            case "bomb":
               _loc7_ = this.getRandomOpenRow("bomb");
               _loc8_ = this.getRandomOpenColumn(_loc7_,"bomb");
         }
         if(_loc8_ == -1 || _loc7_ == -1)
         {
            return;
         }
         var _loc3_:int = Math.round(size + padding) * _loc8_;
         var _loc4_:int = Math.round(size + padding) * _loc7_;
         _loc6_ = 0;
         while(_loc6_ < this.numChildren)
         {
            _loc5_ = PlayingFieldBlock(this.getChildAt(_loc6_));
            if(_loc5_.x == _loc3_ && _loc5_.y == _loc4_)
            {
               this.fieldContent.push(param1);
               options[_loc7_][_loc8_] = this.fieldContent.length + 1;
               _loc5_.setBlock(param1,true);
               if(param2 == "perks")
               {
                  _loc5_.addEventListener("touch",onPerkTouched);
                  switch(param1.kind)
                  {
                     case "perk_bomb":
                        this.perkBomb = _loc5_;
                        break;
                     case "perk_key":
                        this.perkKey = _loc5_;
                        break;
                     case "perk_lightning":
                        this.perkLightning = _loc5_;
                  }
               }
               else if(param2 == "numblock")
               {
                  _loc5_.addEventListener("touch",onNumblockTouched);
               }
               else if(param2 == "tresor")
               {
                  _loc5_.addEventListener("touch",onTresorTouched);
               }
               break;
            }
            _loc6_++;
         }
      }
      
      private function onTresorTouched(param1:TouchEvent) : void
      {
         var _loc6_:Number = NaN;
         var _loc4_:Number = NaN;
         var _loc2_:Object = null;
         var _loc5_:PlayingFieldBlock = PlayingFieldBlock(param1.currentTarget);
         var _loc3_:Touch = param1.getTouch(_loc5_);
         if(_loc3_ != null && _loc3_.phase == "ended")
         {
            if(_loc5_.activeType == "tresor" && _loc5_.tresorBlock.isAnimated)
            {
               _loc6_ = Math.floor(_loc5_.x / Math.round(size + padding));
               _loc4_ = Math.floor(_loc5_.y / Math.round(size + padding));
               _loc2_ = fieldContent[options[_loc4_][_loc6_] - 2];
               _loc5_.removeBlock();
               _loc5_.removeEventListener("touch",onNumblockTouched);
               app.minigame.sevengame.resolveTresorOpen(_loc2_);
               options[_loc4_][_loc6_] = 1;
               this.checkTresorBlocks();
            }
         }
      }
      
      private function onNumblockTouched(param1:TouchEvent) : void
      {
         var _loc5_:Number = NaN;
         var _loc3_:Number = NaN;
         var _loc4_:PlayingFieldBlock = PlayingFieldBlock(param1.currentTarget);
         var _loc2_:Touch = param1.getTouch(_loc4_);
         if(_loc2_ != null && _loc2_.phase == "ended")
         {
            if(this.perkKey != null && this.perkKey.perkBlock.isActive && _loc4_.activeType == "numblock")
            {
               _loc5_ = Math.floor(_loc4_.x / Math.round(size + padding));
               _loc3_ = Math.floor(_loc4_.y / Math.round(size + padding));
               options[_loc3_][_loc5_] = 1;
               _loc4_.removeBlock();
               _loc4_.removeEventListener("touch",onNumblockTouched);
               this.perkKey.perkBlock.used();
               if(!this.doesNumblockExist())
               {
                  _loc5_ = Math.floor(this.perkKey.x / Math.round(size + padding));
                  _loc3_ = Math.floor(this.perkKey.y / Math.round(size + padding));
                  options[_loc3_][_loc5_] = 0;
                  this.perkKey.removeBlock("numblock");
               }
               this.checkTresorBlocks();
               app.minigame.sevengame.checkMovesLeft();
            }
         }
      }
      
      private function doesNumblockExist() : Boolean
      {
         var _loc1_:Object = null;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < options.length)
         {
            _loc3_ = 0;
            while(_loc3_ < options[_loc2_].length)
            {
               if(options[_loc2_][_loc3_] > 1)
               {
                  _loc1_ = fieldContent[options[_loc2_][_loc3_] - 2];
                  if(_loc1_ != null && _loc1_.kind == "numblock")
                  {
                     return true;
                  }
               }
               _loc3_++;
            }
            _loc2_++;
         }
         return false;
      }
      
      private function onPerkTouched(param1:TouchEvent) : void
      {
         var _loc2_:Boolean = false;
         var _loc4_:PlayingFieldBlock = PlayingFieldBlock(param1.currentTarget);
         var _loc3_:Touch = param1.getTouch(_loc4_);
         if(_loc3_ != null && _loc3_.phase == "ended")
         {
            if(_loc4_.activeType == "perk" && _loc4_.perkBlock.isActive)
            {
               switch(_loc4_.blockSettings.kind)
               {
                  case "perk_bomb":
                     _loc2_ = app.minigame.sevengame.choiceList.resolveBombBoostUsed(1);
                     if(_loc2_)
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
         var _loc1_:PlayingFieldBlock = null;
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < this.numChildren)
         {
            _loc1_ = PlayingFieldBlock(this.getChildAt(_loc2_));
            if(_loc1_.activeType == "numblock" && _loc1_.numBlock != null)
            {
               _loc1_.numBlock.startAnimation();
            }
            _loc2_++;
         }
      }
      
      public function stopNumblockAnimations() : void
      {
         var _loc1_:PlayingFieldBlock = null;
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < this.numChildren)
         {
            _loc1_ = PlayingFieldBlock(this.getChildAt(_loc2_));
            if(_loc1_.activeType == "numblock" && _loc1_.numBlock != null)
            {
               _loc1_.numBlock.stopAnimation();
            }
            _loc2_++;
         }
      }
      
      public function resolveLightningUsage() : void
      {
         var _loc2_:Object = null;
         var _loc3_:int = 0;
         var _loc5_:int = 0;
         var _loc1_:Array = [];
         var _loc4_:Array = [];
         _loc3_ = 0;
         while(_loc3_ < options.length)
         {
            _loc5_ = 0;
            while(_loc5_ < options[_loc3_].length)
            {
               if(options[_loc3_][_loc5_] > 1)
               {
                  _loc2_ = fieldContent[options[_loc3_][_loc5_] - 2];
                  if(_loc2_ != null && (_loc2_.kind == "playingblock" || _loc2_.kind == "lineblock"))
                  {
                     _loc4_.push({
                        "indexX":_loc5_,
                        "indexY":_loc3_,
                        "kind":_loc2_.kind
                     });
                  }
               }
               _loc5_++;
            }
            _loc3_++;
         }
         _loc4_.sort(app.config.randomSort);
         _loc3_ = 0;
         while(_loc3_ < Math.min(5,_loc4_.length))
         {
            _loc2_ = this.removeBlock(_loc4_[_loc3_].indexX,_loc4_[_loc3_].indexY,"bomb");
            if(_loc2_ != null)
            {
               _loc1_.push(JSON.parse(JSON.stringify(_loc2_)));
               options[_loc4_[_loc3_].indexY][_loc4_[_loc3_].indexX] = 1;
            }
            _loc3_++;
         }
         app.playSound("thunder");
         app.minigame.sevengame.processBlockResolve(_loc1_);
         this.checkTresorBlocks();
         app.minigame.sevengame.checkMovesLeft();
      }
      
      private function getRandomOpenColumn(param1:int = -1, param2:String = null) : int
      {
         var _loc8_:int = 0;
         var _loc10_:* = 0;
         var _loc4_:Object = null;
         var _loc9_:Array = null;
         if(param1 < 0)
         {
            param1 = this.getRandomOpenRow();
         }
         var _loc6_:Array = options[param1];
         var _loc7_:Array = [];
         var _loc5_:* = 0;
         var _loc3_:int = 0;
         _loc8_ = 0;
         while(_loc8_ < _loc6_.length)
         {
            if(_loc6_[_loc8_] == 0)
            {
               if(_loc5_ < _loc8_ && _loc3_ > 1)
               {
                  _loc10_ = _loc5_;
                  while(_loc10_ < _loc8_)
                  {
                     if(_loc6_[_loc10_] != null && _loc6_[_loc10_] == 1)
                     {
                        _loc7_.push(_loc10_);
                     }
                     _loc10_++;
                  }
               }
               _loc3_ = 0;
               _loc5_ = _loc8_;
            }
            else
            {
               if(param2 != null)
               {
                  _loc4_ = this.fieldContent[options[param1][_loc8_] - 2];
                  if(_loc4_ != null && _loc4_.kind == param2)
                  {
                     _loc3_ = 0;
                     break;
                  }
               }
               if(_loc6_[_loc8_] == 1)
               {
                  _loc3_++;
               }
            }
            _loc8_++;
         }
         if(_loc5_ < _loc8_ && _loc3_ > 1)
         {
            _loc10_ = _loc5_;
            while(_loc10_ < _loc8_)
            {
               if(_loc6_[_loc10_] != null && _loc6_[_loc10_] == 1)
               {
                  _loc7_.push(_loc10_);
               }
               _loc10_++;
            }
         }
         if(_loc7_.length == 0)
         {
            return -1;
         }
         _loc9_ = [];
         _loc8_ = 0;
         while(_loc8_ < _loc7_.length)
         {
            if(this.countOpenRows(_loc7_[_loc8_]) > 1)
            {
               _loc9_.push(_loc7_[_loc8_]);
            }
            _loc8_++;
         }
         if(_loc9_.length <= 0)
         {
            return _loc7_[randomRange(0,_loc7_.length - 1)];
         }
         return _loc9_[randomRange(0,_loc9_.length - 1)];
      }
      
      private function countOpenRows(param1:int) : int
      {
         var _loc3_:int = 0;
         var _loc2_:int = 0;
         _loc3_ = 0;
         while(_loc3_ < options.length)
         {
            if(options[_loc3_][param1] == 1)
            {
               _loc2_ += 1;
            }
            _loc3_++;
         }
         return _loc2_;
      }
      
      private function getRandomOpenRow(param1:String = null) : int
      {
         var _loc2_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:Array = [];
         _loc6_ = 0;
         while(_loc6_ < options.length)
         {
            _loc2_ = 0;
            _loc7_ = 0;
            while(_loc7_ < options[_loc6_].length)
            {
               if(options[_loc6_][_loc7_] == 0)
               {
                  _loc2_ = 0;
               }
               if(param1 != null)
               {
                  _loc3_ = this.fieldContent[options[_loc6_][_loc7_] - 2];
                  if(_loc3_ != null && _loc3_.kind == param1)
                  {
                     _loc2_ = 0;
                     break;
                  }
               }
               if(options[_loc6_][_loc7_] == 1)
               {
                  _loc2_++;
               }
               _loc7_++;
            }
            if(_loc2_ > 1 && this.getRandomOpenColumn(_loc6_,param1) != -1)
            {
               _loc5_.push(_loc6_);
            }
            _loc6_++;
         }
         if(_loc5_.length == 0)
         {
            return -1;
         }
         _loc4_ = randomRange(0,_loc5_.length - 1);
         return _loc5_[_loc4_];
      }
      
      public function setBlockPart(param1:int, param2:int, param3:Object) : void
      {
         var _loc6_:PlayingFieldBlock = null;
         var _loc7_:int = 0;
         var _loc4_:int = Math.round(size + padding) * param1;
         var _loc5_:int = Math.round(size + padding) * param2;
         _loc7_ = 0;
         while(_loc7_ < this.numChildren)
         {
            _loc6_ = PlayingFieldBlock(this.getChildAt(_loc7_));
            if(_loc6_.x == _loc4_ && _loc6_.y == _loc5_)
            {
               _loc6_.setBlock(param3);
               break;
            }
            _loc7_++;
         }
      }
      
      public function removeBlock(param1:int, param2:int, param3:String = "playingblock") : Object
      {
         var _loc6_:Object = null;
         var _loc8_:PlayingFieldBlock = null;
         var _loc9_:int = 0;
         var _loc4_:int = Math.round(size + padding) * param1;
         var _loc5_:int = Math.round(size + padding) * param2;
         var _loc7_:Boolean = false;
         _loc9_ = 0;
         while(_loc9_ < this.numChildren)
         {
            _loc8_ = PlayingFieldBlock(this.getChildAt(_loc9_));
            if(!(_loc8_.activeType == "perk" || _loc8_.activeType == "numblock" || _loc8_.activeType == "tresor"))
            {
               if(_loc8_.x == _loc4_ && _loc8_.y == _loc5_)
               {
                  _loc6_ = _loc8_.blockSettings;
                  _loc7_ = _loc8_.removeBlock(param3);
                  break;
               }
            }
            _loc9_++;
         }
         if(_loc7_)
         {
            return _loc6_;
         }
         return null;
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         level = null;
         options = null;
         fieldContent = null;
      }
      
      override public function dispose() : void
      {
         var _loc1_:PlayingFieldBlock = null;
         var _loc2_:int = 0;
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
         _loc2_ = 0;
         while(_loc2_ < this.numChildren)
         {
            _loc1_ = PlayingFieldBlock(this.getChildAt(_loc2_));
            _loc1_.removeEventListener("touch",onPerkTouched);
            _loc1_.addEventListener("touch",onNumblockTouched);
            _loc1_.addEventListener("touch",onTresorTouched);
            _loc2_++;
         }
      }
   }
}

