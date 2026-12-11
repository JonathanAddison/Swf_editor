package de.sponsorads.thesign.model
{
   import com.greensock.TweenLite;
   import flash.globalization.DateTimeFormatter;
   import flash.utils.setTimeout;
   
   public final class NodesModel extends MainModel
   {
      
      public static const UPDATE:String = "modelWasUpdated";
      
      public static const INIT:String = "modelWasInitiated";
      
      public static const SECONDS_PER_NODE:Number = 5;
      
      public static const GROUP_DELAY_MIN:int = 7250;
      
      public static const GROUP_DELAY_MAX:int = 100000;
      
      public static const CHAT_CHANGED:String = "chatHasBeenChanged";
      
      public static const DAY_SUBSTRACTED:String = "dayHasBeenSubstracted";
      
      public static const WRITING_DELAY:Object = {
         "normal":{
            "multi":80,
            "min":5250,
            "max":100000
         },
         "faster":{
            "multi":60,
            "min":4250,
            "max":100000
         },
         "fastest":{
            "multi":40,
            "min":3250,
            "max":100000
         }
      };
      
      public var nodes:Array;
      
      private var nextNodesToOpen:Array;
      
      public var nextNodesTimeout:uint;
      
      public function NodesModel()
      {
         super();
         app.db.query("SELECT * FROM nodes ORDER BY sort ASC, chapter_id ASC",init);
      }
      
      public function init(param1:Array) : void
      {
         this.nodes = [];
         var _loc2_:int = 0;
         while(_loc2_ < param1.length)
         {
            try
            {
               param1[_loc2_].nodePayload = JSON.parse(param1[_loc2_].payload);
               if(param1[_loc2_].nodePayload is String)
               {
                  param1[_loc2_].nodePayload = JSON.parse(param1[_loc2_].nodePayload);
               }
               this.nodes.push(param1[_loc2_]);
            }
            catch(e:Error)
            {
            }
            _loc2_++;
         }
         dispatchEventWith("modelWasInitiated");
      }
      
      public function dispatchChatChange(param1:Number) : void
      {
         this.dispatchEventWith("chatHasBeenChanged",false,{"chat_type_id":param1});
      }
      
      public function getGroupchatTitle(param1:Object) : String
      {
         if(param1.id == 28)
         {
            return app.langModel.getLang("groupmembers_header");
         }
         if(param1.id == 33)
         {
            return app.langModel.getLang("groupmembers_header2");
         }
         if(param1.id == 40 || param1.id == 41)
         {
            return app.langModel.getLang("groupmembers_header3");
         }
         if(param1.id == 45)
         {
            return app.langModel.getLang("groupmembers_header5");
         }
         return app.langModel.getLang("groupmembers_header" + param1.id,true);
      }
      
      public function getGroupMembers(param1:Object, param2:Boolean = false) : Array
      {
         var _loc3_:Array = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         if(param1.id == 28)
         {
            _loc3_ = [4,6,7];
         }
         else if(param1.id == 33)
         {
            _loc3_ = [35,9,7];
         }
         else if(param1.id == 40)
         {
            _loc3_ = [20,25];
         }
         else if(param1.id == 41)
         {
            _loc3_ = [19.26];
         }
         else if(param1.id == 45)
         {
            _loc3_ = [11,13];
         }
         else if(param1.id == 74)
         {
            _loc3_ = [57,68];
         }
         else if(param1.id == 75)
         {
            _loc3_ = [57,69,54];
         }
         else if(param1.id == 46)
         {
            _loc3_ = [47,52,55,56,57,65,66,67];
         }
         else if(param1.id == 76)
         {
            _loc3_ = [47,53,54,55,56,57,65,67];
         }
         else if(param1.id == 51)
         {
            _loc3_ = [48,49,50];
         }
         else if(param1.id == 77)
         {
            _loc3_ = [14,15];
         }
         else if(param1.id == 44)
         {
            _loc3_ = [42,43];
         }
         else
         {
            _loc3_ = [];
         }
         _loc4_ = 0;
         while(_loc4_ < nodes.length)
         {
            if(nodes[_loc4_].type == "textstatus" && nodes[_loc4_].chat_type_id == param1.id)
            {
               if(nodes[_loc4_].nodePayload["chat_type_id"] != null && nodes[_loc4_].nodePayload["chat_type_id"] != "0" && nodes[_loc4_].nodePayload["chat_type_id"] != param1.id)
               {
                  if(!param2 || param2 && nodes[_loc4_].status != "closed")
                  {
                     if(nodes[_loc4_].nodePayload["status_type"] == null || nodes[_loc4_].nodePayload["status_type"] == "addgroupmember")
                     {
                        if(_loc3_.indexOf(parseInt(nodes[_loc4_].nodePayload["chat_type_id"])) < 0)
                        {
                           _loc3_.push(parseInt(nodes[_loc4_].nodePayload["chat_type_id"]));
                        }
                     }
                     else if(nodes[_loc4_].nodePayload["status_type"] == "removegroupmember")
                     {
                        _loc5_ = _loc3_.indexOf(parseInt(nodes[_loc4_].nodePayload["chat_type_id"]));
                        if(_loc5_ >= 0)
                        {
                           _loc3_.splice(_loc5_,1);
                        }
                     }
                  }
               }
            }
            _loc4_++;
         }
         return _loc3_;
      }
      
      public function setNodeAsRemoved(param1:Number) : Object
      {
         var _loc2_:int = 0;
         app.log("setNodeAsRemoved " + param1);
         _loc2_ = 0;
         while(_loc2_ < nodes.length)
         {
            if(nodes[_loc2_].id == param1)
            {
               nodes[_loc2_].type = "removed";
               saveNode(nodes[_loc2_],{"type":"removed"});
               return nodes[_loc2_];
            }
            _loc2_++;
         }
         return null;
      }
      
      public function setChapterNodesAsDeleted(param1:Number, param2:Object, param3:Function) : Object
      {
         var delay:Number;
         var stmts:Array;
         var i:int;
         var chapter_id:Number = param1;
         var node:Object = param2;
         var cb:Function = param3;
         app.log("setChapterNodesAsDeleted " + chapter_id);
         delay = 0;
         stmts = [];
         i = 0;
         while(i < nodes.length)
         {
            if(nodes[i].chapter_id == chapter_id)
            {
               app.log("setChapterNodesAsDeleted found " + nodes[i].id);
               nodes[i].type = "deleted";
               stmts.push("UPDATE nodes SET type = \'deleted\' WHERE id = " + nodes[i].id);
               setTimeout((function(param1:Object):Function
               {
                  var inner_target:Object = param1;
                  return function():void
                  {
                     app.replaceNode(inner_target,null,null,null);
                  };
               })(nodes[i]),delay);
               delay += 10;
            }
            i = i + 1;
         }
         app.log("setChapterNodesAsDeleted #2 " + stmts.length);
         if(stmts.length > 0)
         {
            app.log("setChapterNodesAsDeleted. Start transaction.");
            app.db.transaction(stmts,function(param1:Object):void
            {
               app.log("setChapterNodesAsDeleted FiNISHED");
               cb(node);
            });
         }
         return null;
      }
      
      public function setNewNodeText(param1:Object) : Object
      {
         var _loc2_:int = 0;
         app.log("setNewNodeText " + param1.node_id);
         _loc2_ = 0;
         while(_loc2_ < nodes.length)
         {
            if(nodes[_loc2_].id == param1.node_id)
            {
               app.log("setNewNodeText found");
               if(nodes[_loc2_].nodePayload.text_id && param1.text_id)
               {
                  app.log("setNewNodeText found. " + nodes[_loc2_].nodePayload.text_id + " -> " + param1.text_id);
                  nodes[_loc2_].nodePayload.text_id_old = nodes[_loc2_].nodePayload.text_id;
                  nodes[_loc2_].nodePayload.text_id = param1.text_id;
               }
               if(nodes[_loc2_].nodePayload.text_smiley && param1.text_smiley)
               {
                  nodes[_loc2_].nodePayload.text_smiley_old = nodes[_loc2_].nodePayload.text_smiley;
                  nodes[_loc2_].nodePayload.text_smiley = param1.text_smiley;
               }
               if(nodes[_loc2_].nodePayload.text_smileycount && param1.text_smileycount)
               {
                  nodes[_loc2_].nodePayload.text_smileycount_old = nodes[_loc2_].nodePayload.text_smileycount;
                  nodes[_loc2_].nodePayload.text_smileycount = param1.text_smileycount;
               }
               saveNode(nodes[_loc2_],{"payload":JSON.stringify(nodes[_loc2_].nodePayload)});
               return nodes[_loc2_];
            }
            _loc2_++;
         }
         app.log("setNewNodeText NOT found");
         return null;
      }
      
      public function resolveDecision(param1:Object) : void
      {
         var var_change:Object;
         var variable:Object;
         var chatType:Object;
         var tut:Object;
         var node:Object = param1;
         var i:int = 0;
         if(node.nodePayload.variables)
         {
            while(i < node.nodePayload.variables.length)
            {
               var_change = node.nodePayload.variables[i];
               variable = app.variablesModel.getVariableById(var_change.variable_id);
               if(variable != null)
               {
                  switch(var_change.change_type)
                  {
                     case "set":
                        variable.value = var_change.change_val;
                        break;
                     case "add":
                        variable.value = int(variable.value) + int(var_change.change_val);
                        break;
                     case "sub":
                        variable.value = int(variable.value) - int(var_change.change_val);
                  }
                  app.variablesModel.saveVariable(variable);
               }
               i = i + 1;
            }
         }
         if(node.nodePayload["beziehungsstatus"] != null && node.nodePayload["beziehungsstatus"] != 0)
         {
            if(node.nodePayload["beziehungsstatus_chattypeid"] && node.nodePayload["beziehungsstatus_chattypeid"] != "" && node.nodePayload["beziehungsstatus_chattypeid"] > 0)
            {
               chatType = app.chatTypesModel.getTypeById(node.nodePayload["beziehungsstatus_chattypeid"]);
            }
            if(chatType == null)
            {
               chatType = app.chatTypesModel.getTypeById(node.chat_type_id);
            }
            if(node.nodePayload["beziehungsstatus_art"] == "additiv")
            {
               chatType.relationship = Math.max(0,Math.min(100,chatType.relationship + parseInt(node.nodePayload["beziehungsstatus"])));
            }
            else
            {
               chatType.relationship = parseInt(node.nodePayload["beziehungsstatus"]);
            }
            app.chatTypesModel.saveChatType(chatType,{"relationship":chatType.relationship});
            if(int(app.tutorialsModel.getStatusByKind("chatdetails")) == 0)
            {
               tut = app.tutorialsModel.getTutorialByKind("chatdetails");
               tut.status = 1;
               app.tutorialsModel.saveTutorial(tut,{"status":1});
               setTimeout(function():void
               {
                  app.showTutCircle("chatdetails");
               },2000);
            }
         }
      }
      
      private function resolveCondition(param1:Array) : Object
      {
         var _loc6_:Object = null;
         var _loc4_:Object = null;
         var _loc9_:Object = null;
         var _loc5_:Array = null;
         var _loc2_:Boolean = false;
         _loc5_ = null;
         _loc2_ = false;
         var _loc3_:Object = null;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         for(; _loc7_ < param1.length; _loc7_++)
         {
            try
            {
               _loc4_ = JSON.parse(param1[_loc7_].payload);
            }
            catch(e:*)
            {
               _loc4_ = param1[_loc7_].payload;
            }
            if(_loc4_.beziehungsstatus != "" && _loc4_.beziehungsstatus != "0" && !isNaN(_loc4_.beziehungsstatus))
            {
               _loc9_ = app.chatTypesModel.getTypeById(_loc4_.chat_type_id);
               if(_loc9_ == null)
               {
                  continue;
               }
               _loc4_.beziehungsstatus = int(_loc4_.beziehungsstatus);
               if(_loc4_.beziehungsstatus_type == "lt" && _loc9_.relationship < _loc4_.beziehungsstatus)
               {
                  _loc3_ = param1[_loc7_];
               }
               else if(_loc4_.beziehungsstatus_type == "gt" && _loc9_.relationship > _loc4_.beziehungsstatus)
               {
                  _loc3_ = param1[_loc7_];
               }
            }
            if(_loc3_ == null)
            {
               _loc6_ = app.variablesModel.getVariableById(_loc4_.variable_id);
               if(_loc6_ == null)
               {
                  continue;
               }
               switch(_loc4_.condition_type)
               {
                  case "lt":
                     app.log(_loc6_.value + " lt " + _loc4_.condition_value);
                     if(int(_loc6_.value) < int(_loc4_.condition_value))
                     {
                        _loc3_ = param1[_loc7_];
                     }
                     break;
                  case "gt":
                     if(int(_loc6_.value) > int(_loc4_.condition_value))
                     {
                        _loc3_ = param1[_loc7_];
                     }
                     break;
                  case "ne":
                     if(_loc6_.value != _loc4_.condition_value)
                     {
                        _loc3_ = param1[_loc7_];
                     }
                     break;
                  case "eq":
                     if(_loc6_.value == _loc4_.condition_value)
                     {
                        _loc3_ = param1[_loc7_];
                     }
                     break;
                  case "like":
                     if(String(_loc6_.value).indexOf(String(_loc4_.condition_value)) >= 0)
                     {
                        _loc3_ = param1[_loc7_];
                     }
                     break;
                  case "notlike":
                     if(String(_loc6_.value).indexOf(String(_loc4_.condition_value)) == -1)
                     {
                        _loc3_ = param1[_loc7_];
                     }
                     break;
                  case "inlist":
                     app.log(_loc6_.value + " inlist " + _loc4_.condition_value);
                     _loc5_ = String(_loc4_.condition_value).split(",");
                     _loc2_ = false;
                     _loc8_ = 0;
                     while(_loc8_ < _loc5_.length)
                     {
                        if(String(_loc6_.value).indexOf(String(_loc5_[_loc8_])) >= 0)
                        {
                           _loc2_ = true;
                           break;
                        }
                        _loc8_++;
                     }
                     if(_loc2_)
                     {
                        _loc3_ = param1[_loc7_];
                     }
                     break;
                  case "notinlist":
                     _loc5_ = String(_loc4_.condition_value).split(",");
                     _loc2_ = false;
                     _loc8_ = 0;
                     while(_loc8_ < _loc5_.length)
                     {
                        if(String(_loc6_.value).indexOf(String(_loc5_[_loc8_])) >= 0)
                        {
                           _loc2_ = true;
                           break;
                        }
                        _loc8_++;
                     }
                     if(!_loc2_)
                     {
                        app.log("condition notinlist resolved");
                        _loc3_ = param1[_loc7_];
                     }
               }
            }
            if(_loc3_ != null)
            {
               break;
            }
         }
         return _loc3_;
      }
      
      public function getChapterstartNode(param1:Number) : Object
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < this.nodes.length)
         {
            if(this.nodes[_loc2_].chapter_id == param1 && this.nodes[_loc2_].nodePayload.is_chapterstart != null && this.nodes[_loc2_].nodePayload.is_chapterstart == 1)
            {
               return this.nodes[_loc2_];
            }
            _loc2_++;
         }
         return null;
      }
      
      public function activateChapter(param1:String) : void
      {
         app.log("activateChapter " + param1);
         var _loc2_:Object = app.chaptersModel.getChapterByActivationcode(param1);
         if(_loc2_ == null)
         {
            return;
         }
         nextNodesToOpen = this.getNextNodesToOpen(_loc2_);
         if(nextNodesToOpen == null || nextNodesToOpen.length <= 0)
         {
            app.resolveMoerderChoiceGameover();
            app.settingsModel.saveEvent({"kind":"gameover_reached"});
            return;
         }
         if(_loc2_.time_start != null && _loc2_.time_start != "null" && _loc2_.time_start != "")
         {
            app.settingsModel.setSetting("node_time",_loc2_.time_start);
         }
         var _loc3_:Object = nextNodesToOpen.pop();
         app.log("activateChapter nextNode " + _loc3_.id + "; Status: " + _loc3_.status);
         this.setNextNodeToOpen(_loc3_);
      }
      
      public function removeAllPastNodes(param1:int) : void
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < this.nodes.length)
         {
            if(this.nodes[_loc2_].id != param1)
            {
               this.nodes[_loc2_].status = "closed";
            }
            _loc2_++;
         }
         app.db.query("UPDATE nodes SET status = \'closed\' WHERE id != 3876");
      }
      
      public function setStartpoint(param1:int, param2:int) : void
      {
         var _loc3_:int = 0;
         _loc3_ = 0;
         while(_loc3_ < this.nodes.length)
         {
            if(this.nodes[_loc3_].id != param2 && (this.nodes[_loc3_].status == "open" || this.nodes[_loc3_].status == "start"))
            {
               this.nodes[_loc3_].status = "closed";
               this.saveNode(this.nodes[_loc3_],{"status":"closed"});
            }
            else if(this.nodes[_loc3_].id == param2)
            {
               this.nodes[_loc3_].status = "start";
               this.nodes[_loc3_].date_start = getNextNodeDate(this.nodes[_loc3_].nodePayload["time"],5);
               this.saveNode(this.nodes[_loc3_],{"status":"start"});
            }
            _loc3_++;
         }
         app.chaptersModel.setStartchapter(param1);
      }
      
      public function getNodeByPhonenumber(param1:String) : Object
      {
         var _loc2_:Object = null;
         var _loc3_:int = 0;
         while(_loc3_ < nodes.length)
         {
            if(nodes[_loc3_].type == "anruf" && nodes[_loc3_].nodePayload.nummer == param1)
            {
               _loc2_ = nodes[_loc3_];
            }
            _loc3_++;
         }
         return _loc2_;
      }
      
      public function getNodeById(param1:Number) : Object
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < this.nodes.length)
         {
            if(this.nodes[_loc2_].id == param1)
            {
               return this.nodes[_loc2_];
            }
            _loc2_++;
         }
         return null;
      }
      
      public function getFirstTextStatusFromChapter(param1:Number) : Object
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < this.nodes.length)
         {
            if(this.nodes[_loc2_].chapter_id == param1 && this.nodes[_loc2_].type == "textstatus")
            {
               return this.nodes[_loc2_];
            }
            _loc2_++;
         }
         return null;
      }
      
      public function resetNodesByChapterId(param1:int) : void
      {
         var _loc2_:int = 0;
         while(_loc2_ < nodes.length)
         {
            if(nodes[_loc2_].chapter_id == param1)
            {
               this.nodes[_loc2_].status = "closed";
               this.nodes[_loc2_].sort = 0;
               this.nodes[_loc2_].date_start = -1;
            }
            _loc2_++;
         }
         app.db.query("UPDATE nodes SET status = \'closed\', sort = 0, date_start = -1 WHERE chapter_id = " + param1);
      }
      
      public function gotoChapter(param1:Object, param2:Array) : void
      {
         app.log("gotoChapter node: " + param1.id);
         var _loc4_:Object = app.chaptersModel.getChapterBySort(param1.chapter_id);
         var _loc7_:Number = Number(param1.nodePayload.next_chapter_id);
         app.log("gotoChapter next_chapter_id: " + _loc7_);
         var _loc3_:Object = app.chaptersModel.getChapterByChapterId(_loc7_);
         app.log("gotoChapter current_chapter " + _loc4_.chapter_id + ":" + _loc4_.sort);
         app.log("gotoChapter chapter " + _loc3_.chapter_id + ":" + _loc3_.sort);
         nextNodesToOpen = this.getNextNodesToOpen(_loc3_);
         var _loc6_:int = 0;
         _loc6_ = 0;
         while(_loc6_ < param2.length)
         {
            param2[_loc6_].status = "finished";
            this.saveNode(param2[_loc6_],{"status":param2[_loc6_].status});
            _loc6_++;
         }
         if(nextNodesToOpen == null || nextNodesToOpen.length <= 0)
         {
            app.resolveMoerderChoiceGameover();
            app.settingsModel.saveEvent({"kind":"gameover_reached"});
            if(app.ablauftestActive())
            {
               app.dispatchAblauftestUpdate({"kind":"gameover"});
            }
            return;
         }
         if(_loc3_.time_start != null && _loc3_.time_start != "null" && _loc3_.time_start != "")
         {
            app.settingsModel.setSetting("node_time",_loc3_.time_start);
         }
         var _loc5_:Object = nextNodesToOpen.pop();
         this.setNextNodeToOpen(_loc5_);
      }
      
      public function gotoChapterById(param1:Number) : void
      {
         app.log("gotoChapterById");
         var _loc2_:Object = app.chaptersModel.getChapterByChapterId(param1);
         nextNodesToOpen = this.getNextNodesToOpen(_loc2_);
         if(nextNodesToOpen == null || nextNodesToOpen.length <= 0)
         {
            app.log("gotoChapterById gameover #1");
            app.resolveMoerderChoiceGameover();
            app.settingsModel.saveEvent({"kind":"gameover_reached"});
            if(app.ablauftestActive())
            {
               app.dispatchAblauftestUpdate({"kind":"gameover"});
            }
            return;
         }
         if(_loc2_.time_start != null && _loc2_.time_start != "null" && _loc2_.time_start != "")
         {
            app.settingsModel.setSetting("node_time",_loc2_.time_start);
         }
         var _loc3_:Object = nextNodesToOpen.pop();
         this.setNextNodeToOpen(_loc3_);
         var _loc4_:Object = app.chatTypesModel.getTypeById(_loc2_.chat_type_id);
         if(_loc4_)
         {
            app.log("addPage Chat #1");
            app.addPage("Chat",_loc4_,"left");
         }
      }
      
      private function isChapterGroupFinished(param1:Number) : Boolean
      {
         var _loc3_:Number = NaN;
         if(nextNodesToOpen != null && nextNodesToOpen.length > 0)
         {
            app.log("isChapterGroupFinished nextNodesToOpen return false");
            return false;
         }
         var _loc2_:Array = app.chaptersModel.getChapterSortsByGroupId(param1);
         _loc3_ = 0;
         while(_loc3_ < nodes.length)
         {
            if(_loc2_.indexOf(nodes[_loc3_].chapter_id) > -1 && (nodes[_loc3_].status == "open" || nodes[_loc3_].status == "writing" || nodes[_loc3_].status == "waiting"))
            {
               return false;
            }
            _loc3_++;
         }
         return true;
      }
      
      public function getNextNodesToOpen(param1:Object) : Array
      {
         app.log("getNextNodesToOpen chapter " + param1.chapter_id + ":" + param1.sort);
         var _loc2_:Array = [];
         if(param1.chapter_group_id > 0)
         {
            app.log("getNextNodesToOpen #1");
            _loc2_ = app.chaptersModel.getChapterSortsByGroupId(param1.chapter_group_id);
         }
         else
         {
            _loc2_.push(param1.sort);
         }
         app.log("getNextNodesToOpen chapterSorts " + JSON.stringify(_loc2_));
         var _loc3_:Array = [];
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         while(_loc5_ < _loc2_.length)
         {
            _loc4_ = 0;
            while(_loc4_ < this.nodes.length)
            {
               if(this.nodes[_loc4_].nodePayload["is_chapterstart"] == 1 && this.nodes[_loc4_].chapter_id == _loc2_[_loc5_])
               {
                  _loc3_.push(this.nodes[_loc4_]);
                  break;
               }
               _loc4_++;
            }
            _loc5_++;
         }
         return _loc3_;
      }
      
      public function setNextNodeToOpen(param1:Object) : void
      {
         app.log("setNextNodeToOpen");
         if(param1 == null)
         {
            return;
         }
         if(param1.status != "closed")
         {
            app.log("setNextNodeToOpen already opened?? " + param1.id + " ; " + param1.status);
            prepareTriggerNextGroupChapter(10);
            return;
         }
         var _loc2_:Object = app.chaptersModel.getChapterBySort(param1.chapter_id);
         var _loc5_:Object = app.chatTypesModel.getTypeById(_loc2_.chat_type_id);
         if(_loc5_ != null && _loc5_.online_status != _loc2_.online_status)
         {
            _loc5_.online_status = _loc2_.online_status;
            app.chatTypesModel.saveChatType(_loc5_,{"online_status":_loc5_.online_status});
            app.uploadOnlineStatus(_loc5_);
         }
         app.settingsModel.saveEvent({
            "kind":"chapter_reached",
            "chapter_id":param1.chapter_id
         });
         app.log("setNextNodeToOpen getLatestTextNodeFinished (" + param1.id + ") " + param1.nodePayload["time"]);
         var _loc3_:Number = int(app.settingsModel.getSetting("node_sort")) + 1;
         param1.sort = _loc3_;
         param1.status = "open";
         param1.date_start = getNextNodeDate(param1.nodePayload["time"],5);
         app.settingsModel.setSetting("node_sort",_loc3_);
         saveNode(param1,{
            "status":param1.status,
            "sort":param1.sort,
            "date_start":param1.date_start
         });
         var _loc4_:Array = [];
         if(_loc2_.chapter_group_id > 0)
         {
            _loc4_ = app.chaptersModel.getAllChatTypesToChapterGroup(_loc2_.chapter_group_id);
         }
         app.chatTypesModel.setTypeAvailable(param1.chat_type_id,_loc4_);
         if(_loc2_.chat_kind_id > 0)
         {
            app.showChatkind(_loc2_.chat_kind_id);
         }
         else
         {
            app.hideChatkind();
         }
         this.prepareTriggerNextGroupChapter();
      }
      
      private function prepareTriggerNextGroupChapter(param1:Number = 10000) : void
      {
         var nextNode:Object;
         var delay:Number = param1;
         app.log("prepareTriggerNextGroupChapter");
         if(nextNodesToOpen != null && nextNodesToOpen.length > 0)
         {
            if(delay <= 0)
            {
               nextNode = nextNodesToOpen.pop();
               setNextNodeToOpen(nextNode);
            }
            else
            {
               this.nextNodesTimeout = setTimeout(function():void
               {
                  var _loc1_:Object = nextNodesToOpen.pop();
                  setNextNodeToOpen(_loc1_);
               },delay);
            }
         }
      }
      
      public function prepareNextChapter(param1:Object) : void
      {
         var next_chapter_id:Number;
         var current_chapter:Object;
         var chapter:Object;
         var activeMinigame:Object;
         var tut:Object;
         var nextNode:Object;
         var node:Object = param1;
         app.log("prepareNextChapter " + node.id + " " + node.chapter_id);
         current_chapter = app.chaptersModel.getChapterBySort(node.chapter_id);
         if(current_chapter.chapter_group_id > 0)
         {
            app.log("prepareNextChapter grouped chapter active");
            if(!this.isChapterGroupFinished(current_chapter.chapter_group_id))
            {
               app.log("prepareNextChapter chapter group not finished");
               return;
            }
            next_chapter_id = app.chapterGroupsModel.getNextChapterAfterGroup(current_chapter.chapter_group_id);
         }
         else
         {
            next_chapter_id = app.chaptersModel.getNextChapterSort(node.chapter_id);
         }
         app.log("next_chapter_id " + next_chapter_id);
         chapter = app.chaptersModel.getChapterBySort(next_chapter_id);
         if(chapter == null)
         {
            app.log("prepareNextChapter gameover");
            app.resolveMoerderChoiceGameover();
            app.settingsModel.saveEvent({"kind":"gameover_reached"});
            if(app.ablauftestActive())
            {
               app.dispatchAblauftestUpdate({"kind":"gameover"});
            }
            return;
         }
         if(chapter.activationcode != null && chapter.activationcode != "null" && chapter.activationcode != "")
         {
            app.chatTypesModel.setTypesUnavailable();
            if(app.ablauftestActive())
            {
               setTimeout(function():void
               {
                  activateChapter(chapter.activationcode);
                  chapter.activationcode_active = 0;
                  app.chaptersModel.saveChapter(chapter,{"activationcode_active":0});
               },100);
            }
            else
            {
               app.log("prepareNextChapter has activationcode");
               app.settingsModel.setSetting("activationcode",chapter.activationcode);
            }
            return;
         }
         activeMinigame = app.gamecategoriesModel.getActiveCategory();
         if(activeMinigame != null)
         {
            app.chatTypesModel.setTypesUnavailable();
            return;
         }
         if(current_chapter.sort > 10 && int(app.tutorialsModel.getStatusByKind("first_chapterend")) == 0)
         {
            tut = app.tutorialsModel.getTutorialByKind("first_chapterend");
            tut.status = 1;
            app.tutorialsModel.saveTutorial(tut,{"status":1});
            app.showTutCircle("first_chapterend");
         }
         nextNodesToOpen = this.getNextNodesToOpen(chapter);
         if(nextNodesToOpen == null || nextNodesToOpen.length <= 0)
         {
            app.log("prepareNextChapter gameover #2");
            app.resolveMoerderChoiceGameover();
            app.settingsModel.saveEvent({"kind":"gameover_reached"});
            if(app.ablauftestActive())
            {
               app.dispatchAblauftestUpdate({"kind":"gameover"});
            }
            return;
         }
         if(chapter.time_start != null && chapter.time_start != "null" && chapter.time_start != "")
         {
            app.settingsModel.setSetting("node_time",chapter.time_start);
         }
         nextNode = nextNodesToOpen.pop();
         this.setNextNodeToOpen(nextNode);
         if(current_chapter.day < chapter.day && parseInt(chapter.day) != int(app.settingsModel.getSetting("current_day")))
         {
            app.settingsModel.setSetting("current_day",chapter.day);
            TweenLite.to(this,0,{
               "delay":1.3,
               "onComplete":substractDay,
               "onCompleteParams":[chapter.day]
            });
         }
      }
      
      public function continueChapterGroupOpen(param1:Array) : void
      {
         var timeoutDelay:Number;
         var nodesToOpen:Array = param1;
         app.log("continueChapterGroupOpen");
         nextNodesToOpen = nodesToOpen;
         if(nextNodesToOpen != null && nextNodesToOpen.length >= 0)
         {
            timeoutDelay = app.config.randomRange(7250,100000);
            this.nextNodesTimeout = setTimeout(function():void
            {
               var _loc1_:Object = nextNodesToOpen.pop();
               setNextNodeToOpen(_loc1_);
            },timeoutDelay);
         }
      }
      
      public function substractDay(param1:Number) : void
      {
         this.dispatchEventWith("dayHasBeenSubstracted",false,{"day":param1});
      }
      
      public function getChatEntryTime(param1:Object, param2:int) : String
      {
         var _loc3_:String = null;
         var _loc4_:int = param2 - param1.day;
         if(_loc4_ <= 0)
         {
            _loc3_ = param1.date_start;
         }
         else if(_loc4_ == 1)
         {
            _loc3_ = app.langModel.getLang("gestern");
         }
         else
         {
            _loc3_ = app.langModel.getLang("vorgestern");
         }
         return _loc3_;
      }
      
      public function getCurrentNodes(param1:Object = null) : Array
      {
         var _loc2_:Array = [];
         var _loc3_:int = 0;
         while(_loc3_ < this.nodes.length)
         {
            if((param1 == null || this.nodes[_loc3_].chat_type_id == param1.id) && (this.nodes[_loc3_].status == "open" || this.nodes[_loc3_].status == "waiting" || this.nodes[_loc3_].status == "writing"))
            {
               if(this.nodes[_loc3_].date_start == -1 || this.nodes[_loc3_].date_start == "-1")
               {
                  this.nodes[_loc3_].date_start = getNextNodeDate(this.nodes[_loc3_].nodePayload["time"],5);
                  saveNode(this.nodes[_loc3_],{"date_start":this.nodes[_loc3_].date_start});
               }
               _loc2_.push(this.nodes[_loc3_]);
            }
            _loc3_++;
         }
         return _loc2_;
      }
      
      public function getLatestTextNode(param1:Object = null) : Object
      {
         var _loc2_:Object = null;
         var _loc3_:int = 0;
         while(_loc3_ < this.nodes.length)
         {
            if((param1 == null || this.nodes[_loc3_].chat_type_id == param1.id) && ((this.nodes[_loc3_].type == "text" || this.nodes[_loc3_].type == "image") && (this.nodes[_loc3_].status == "start" || this.nodes[_loc3_].status == "open" || this.nodes[_loc3_].status == "writing" || this.nodes[_loc3_].status == "finished") || this.nodes[_loc3_].type == "decision" && (this.nodes[_loc3_].status == "open" || this.nodes[_loc3_].status == "chosen")))
            {
               if(!(this.nodes[_loc3_].type == "text" && !app.langModel.getLang(this.nodes[_loc3_].nodePayload.text_id,true)))
               {
                  if(_loc2_ == null || _loc2_ != null && _loc2_.sort < this.nodes[_loc3_].sort)
                  {
                     _loc2_ = this.nodes[_loc3_];
                     if(_loc2_.date_start == -1 || _loc2_.date_start == "-1")
                     {
                        _loc2_.date_start = getNextNodeDate(_loc2_.nodePayload["time"],5);
                        saveNode(_loc2_,{"date_start":_loc2_.date_start});
                     }
                  }
               }
            }
            _loc3_++;
         }
         return _loc2_;
      }
      
      public function getLatestTextNodeFinished(param1:Object = null) : Object
      {
         var _loc2_:Object = null;
         var _loc3_:int = 0;
         while(_loc3_ < this.nodes.length)
         {
            if(this.nodes[_loc3_].nodePayload.is_aborting == null || this.nodes[_loc3_].nodePayload.is_aborting == "0")
            {
               if((param1 == null || this.nodes[_loc3_].chat_type_id == param1.id) && ((this.nodes[_loc3_].type == "text" || this.nodes[_loc3_].type == "image") && (this.nodes[_loc3_].status == "start" || this.nodes[_loc3_].status == "finished") || this.nodes[_loc3_].type == "decision" && this.nodes[_loc3_].status == "chosen"))
               {
                  if(_loc2_ == null || _loc2_ != null && _loc2_.sort < this.nodes[_loc3_].sort)
                  {
                     _loc2_ = this.nodes[_loc3_];
                     if(_loc2_.date_start == -1 || _loc2_.date_start == "-1")
                     {
                        _loc2_.date_start = getNextNodeDate(_loc2_.nodePayload["time"],5);
                        saveNode(_loc2_,{"date_start":_loc2_.date_start});
                     }
                  }
               }
            }
            _loc3_++;
         }
         return _loc2_;
      }
      
      public function wasBitcoinNodeAlreadyUsed(param1:int) : Boolean
      {
         var _loc2_:Object = app.variablesModel.getVariableByName("bics_node_used");
         if(_loc2_ == null)
         {
            return false;
         }
         return _loc2_.name.indexOf(param1) !== -1;
      }
      
      public function saveUsedBitcoinNode(param1:int) : void
      {
         var _loc2_:Object = app.variablesModel.getVariableByName("bics_node_used");
         if(_loc2_ == null)
         {
            return;
         }
         if(_loc2_.value.length != 0)
         {
            _loc2_.value += ",";
         }
         _loc2_.value += param1;
         app.variablesModel.saveVariable(_loc2_);
      }
      
      public function getLatestNodeBySort() : Object
      {
         var _loc1_:Object = null;
         var _loc2_:int = 0;
         while(_loc2_ < this.nodes.length)
         {
            if(_loc1_ == null || _loc1_ != null && _loc1_.sort < this.nodes[_loc2_].sort)
            {
               _loc1_ = this.nodes[_loc2_];
            }
            _loc2_++;
         }
         return _loc1_;
      }
      
      public function getLatestNode(param1:Object = null) : Object
      {
         var _loc2_:Object = null;
         var _loc3_:int = 0;
         while(_loc3_ < this.nodes.length)
         {
            if((param1 == null || this.nodes[_loc3_].chat_type_id == param1.id) && (this.nodes[_loc3_].type != "decision" && (this.nodes[_loc3_].status == "finished" || this.nodes[_loc3_].status == "start") || this.nodes[_loc3_].type == "decision" && this.nodes[_loc3_].status == "chosen"))
            {
               if(_loc2_ == null || _loc2_ != null && _loc2_.sort < this.nodes[_loc3_].sort)
               {
                  _loc2_ = this.nodes[_loc3_];
               }
            }
            _loc3_++;
         }
         return _loc2_;
      }
      
      public function countNodesCurrentChapter(param1:Number) : Number
      {
         var _loc2_:Number = 0;
         var _loc3_:int = 0;
         while(_loc3_ < this.nodes.length)
         {
            if(this.nodes[_loc3_].chapter_id == param1 && this.nodes[_loc3_].type != "decision" && (this.nodes[_loc3_].status == "finished" || this.nodes[_loc3_].status == "open"))
            {
               _loc2_++;
            }
            if(this.nodes[_loc3_].chapter_id > param1)
            {
               break;
            }
            _loc3_++;
         }
         return _loc2_;
      }
      
      public function finishNode(param1:Object, param2:Array) : void
      {
         var _loc4_:Number = NaN;
         var _loc3_:Boolean = false;
         app.log("finishNode " + param1.id + " ; " + param1.status);
         if(param1.id == 1341 || param1.id == 906)
         {
            app.askPushPermissions();
         }
         switch(param1.type)
         {
            case "condition":
               if(param2 != null)
               {
                  _loc4_ = 0;
                  while(_loc4_ < param2.length)
                  {
                     if(param2[_loc4_].id == param1.id)
                     {
                        param2[_loc4_].status = "chosen";
                     }
                     else
                     {
                        param2[_loc4_].status = "finished";
                     }
                     this.saveNode(param2[_loc4_],{"status":param2[_loc4_].status});
                     _loc4_++;
                  }
               }
               break;
            case "decision":
               if(param2 != null)
               {
                  _loc3_ = false;
                  _loc4_ = 0;
                  while(_loc4_ < param2.length)
                  {
                     if(param2[_loc4_].id == param1.id || param2.length == 1 || _loc4_ == param2.length - 1 && !_loc3_)
                     {
                        _loc3_ = true;
                        param2[_loc4_].status = "chosen";
                     }
                     else
                     {
                        param2[_loc4_].status = "finished";
                     }
                     this.saveNode(param2[_loc4_],{"status":param2[_loc4_].status});
                     _loc4_++;
                  }
               }
               break;
            default:
               if(param2 != null)
               {
                  _loc4_ = 0;
                  while(_loc4_ < param2.length)
                  {
                     param2[_loc4_].status = "finished";
                     this.saveNode(param2[_loc4_],{"status":param2[_loc4_].status});
                     _loc4_++;
                  }
               }
               else
               {
                  param1.status = "finished";
                  this.saveNode(param1,{"status":param1.status});
               }
         }
      }
      
      public function getWritingDelay(param1:Object) : int
      {
         var _loc2_:String = null;
         if(app.settingsModel.isSkipDelayActive() || app.ablauftestActive())
         {
            return 0.02;
         }
         var _loc5_:String = String(app.settingsModel.getSetting("writingspeed"));
         var _loc4_:Object = WRITING_DELAY[_loc5_];
         var _loc6_:Object = JSON.parse(param1.payload);
         var _loc3_:int = 0;
         if(_loc6_.delay_writing != null)
         {
            if(param1.type == "text" || param1.type == "textuser" || param1.type == "textstatus")
            {
               _loc2_ = app.langModel.getLang(_loc6_.text_id);
               if(_loc2_ != null && _loc2_.length > 0)
               {
                  _loc3_ = _loc2_.length * _loc4_.multi + _loc6_.delay_writing * 1000;
               }
               else
               {
                  _loc3_ = _loc6_.delay_writing * 1000;
               }
            }
            else
            {
               _loc3_ = _loc6_.delay_writing * 1000;
            }
         }
         _loc3_ = Math.max(_loc4_.min,Math.min(_loc4_.max,_loc3_)) / 1700;
         return Math.max(0.02,_loc3_);
      }
      
      public function getNextNodes(param1:Object, param2:Array, param3:Boolean = false) : Array
      {
         var nodesTmp:Array;
         var i:int;
         var next_sort:Number;
         var delay:Number;
         var episodes:Object;
         var next_chapter_id:Number;
         var condition_node:Object;
         var node:Object = param1;
         var currentNodes:Array = param2;
         var fetchOnly:Boolean = param3;
         if(app.gameStopped)
         {
            return null;
         }
         app.log("getNextNodes (" + fetchOnly + ")");
         if(!fetchOnly && node != null)
         {
            this.finishNode(node,currentNodes);
         }
         app.log("Fetch next nodes (" + node.id + ") " + JSON.stringify(node.nodePayload.children));
         nodesTmp = [];
         if(node.nodePayload.children.length > 0)
         {
            i = 0;
            while(i < this.nodes.length)
            {
               if(node.nodePayload.children.indexOf(this.nodes[i].id) != -1)
               {
                  if(!fetchOnly && this.nodes[i].status != "closed")
                  {
                     app.log("getNextNodes node was fetched multiple times: " + this.nodes[i].id + " ; " + this.nodes[i].status);
                     return null;
                  }
                  nodesTmp.push(this.nodes[i]);
               }
               i = i + 1;
            }
         }
         if(!fetchOnly)
         {
            next_sort = int(app.settingsModel.getSetting("node_sort")) + 1;
            if(node.nodePayload.children.length == 0)
            {
               app.log("getNextNodes no more children; starting next chapter [" + node.id + "]");
               TweenLite.killTweensOf(this);
               delay = app.settingsModel.isSkipDelayActive() ? 0 : app.config.randomRange(3.5,7.5);
               if(delay > 0 && node.chapter_id == 10)
               {
                  delay = 1;
               }
               episodes = {
                  1035:2,
                  2230:3,
                  3530:4,
                  3918:5
               };
               next_chapter_id = app.chaptersModel.getNextChapterSort(node.chapter_id);
               app.log("next_chapter_id " + next_chapter_id);
               if(episodes[next_chapter_id] != null)
               {
                  setTimeout(function():void
                  {
                     var _loc1_:Object = null;
                     app.log("addPage Episodeinfo " + JSON.stringify(episodes[next_chapter_id]));
                     if(!app.episodesettingsModel.isEpisodeActive(episodes[next_chapter_id]))
                     {
                        app.log("Episode not available yet!");
                        app.addPage("Episodewait",null,"left",{"episode":episodes[next_chapter_id]});
                        _loc1_ = app.chaptersModel.getChapterByChapterId(node.chapter_id);
                        if(_loc1_ != null)
                        {
                           app.chatTypesModel.setTypeOfflineList(_loc1_.chat_type_id);
                        }
                     }
                     else
                     {
                        app.addPage("Episodeinfo",null,"left",{
                           "episode":episodes[next_chapter_id],
                           "node":node
                        });
                     }
                  },400);
               }
               else
               {
                  TweenLite.to(this,0,{
                     "delay":delay,
                     "onComplete":prepareNextChapter,
                     "onCompleteParams":[node]
                  });
               }
               return null;
            }
            if(nodesTmp.length > 0 && nodesTmp[0].type == "condition")
            {
               condition_node = this.resolveCondition(nodesTmp);
               if(condition_node == null)
               {
                  condition_node = nodesTmp[0];
               }
               return this.getNextNodes(condition_node,currentNodes);
            }
            if(nodesTmp.length <= 0)
            {
               return null;
            }
            i = 0;
            while(i < nodesTmp.length)
            {
               nodesTmp[i].sort = next_sort;
               nodesTmp[i].date_start = getNextNodeDate(nodesTmp[i].nodePayload["time"],5);
               if(nodesTmp[i].type == "text" || nodesTmp[i].type == "image" || nodesTmp[i].type == "textuser" || nodesTmp[i].type == "cancelwrite")
               {
                  nodesTmp[i].status = "writing";
               }
               else if(nodesTmp[i].nodePayload.delay_busy != null && nodesTmp[i].nodePayload.delay_busy > 0)
               {
                  nodesTmp[i].status = "waiting";
               }
               else
               {
                  nodesTmp[i].status = "open";
               }
               saveNode(nodesTmp[i],{
                  "sort":nodesTmp[i].sort,
                  "status":nodesTmp[i].status,
                  "date_start":nodesTmp[i].date_start
               });
               i = i + 1;
            }
            app.settingsModel.setSetting("node_sort",next_sort);
         }
         return nodesTmp;
      }
      
      public function getFinishedNodes(param1:Object, param2:Number = -1) : Array
      {
         var _loc3_:Number = NaN;
         var _loc4_:Array = [];
         var _loc5_:int = 0;
         while(_loc5_ < this.nodes.length)
         {
            if((this.nodes[_loc5_].status == "start" || this.nodes[_loc5_].status == "finished" || this.nodes[_loc5_].status == "chosen") && this.nodes[_loc5_].chat_type_id == param1.id)
            {
               _loc4_.push(this.nodes[_loc5_]);
            }
            _loc5_++;
         }
         if(param2 > 0 && _loc4_.length > param2)
         {
            _loc3_ = _loc4_.length - param2;
            _loc4_.splice(0,_loc3_);
         }
         return _loc4_;
      }
      
      public function getNextNodeDate(param1:String = null, param2:Number = 0) : String
      {
         var _loc7_:String = null;
         var _loc8_:Date = null;
         if(param1 != null && param1 != "null" && param1 != "")
         {
            _loc7_ = param1;
         }
         else
         {
            _loc7_ = String(app.settingsModel.getSetting("node_time"));
         }
         var _loc9_:String = app.settingsModel.getLangugeString();
         var _loc6_:String = _loc9_ == "en" ? "hh:mm:ss" : "HH:mm:ss";
         var _loc11_:String = _loc9_ == "en" ? "hh:mm" : "HH:mm";
         var _loc4_:DateTimeFormatter = new DateTimeFormatter("en_US");
         if(_loc7_ == "null" || _loc7_ == null || _loc7_ == "")
         {
            _loc8_ = new Date();
            _loc4_.setDateTimePattern(_loc6_);
            _loc7_ = _loc4_.format(_loc8_);
         }
         var _loc10_:Array = _loc7_.split(":");
         if(_loc10_.length < 3)
         {
            _loc10_.push("00");
         }
         var _loc3_:Date = new Date();
         _loc3_.setHours(_loc10_[0],_loc10_[1],_loc10_[2]);
         _loc3_.seconds += param2;
         _loc4_.setDateTimePattern(_loc6_);
         app.settingsModel.setSetting("node_time",_loc4_.format(_loc3_));
         _loc4_.setDateTimePattern(_loc11_);
         return _loc4_.format(_loc3_);
      }
      
      public function saveNode(param1:Object, param2:Object) : void
      {
         var _loc5_:String = "UPDATE nodes SET ";
         var _loc4_:Boolean = false;
         for(var _loc3_:String in param2)
         {
            if(_loc4_)
            {
               _loc5_ += ", ";
            }
            if(param1[_loc3_] != null)
            {
               param1[_loc3_] = param2[_loc3_];
            }
            _loc5_ += _loc3_ + " = \'" + param2[_loc3_] + "\'";
            _loc4_ = true;
         }
         _loc5_ += " WHERE id = " + param1.id;
         app.db.query(_loc5_);
      }
   }
}

