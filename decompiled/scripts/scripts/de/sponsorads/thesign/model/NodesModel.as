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
      
      public function init(data:Array) : void
      {
         this.nodes = [];
         var i:int = 0;
         while(i < data.length)
         {
            try
            {
               data[i].nodePayload = JSON.parse(data[i].payload);
               if(data[i].nodePayload is String)
               {
                  data[i].nodePayload = JSON.parse(data[i].nodePayload);
               }
               this.nodes.push(data[i]);
            }
            catch(e:Error)
            {
            }
            i++;
         }
         dispatchEventWith("modelWasInitiated");
      }
      
      public function dispatchChatChange(chat_type_id:Number) : void
      {
         this.dispatchEventWith("chatHasBeenChanged",false,{"chat_type_id":chat_type_id});
      }
      
      public function getGroupchatTitle(chatType:Object) : String
      {
         if(chatType.id == 28)
         {
            return app.langModel.getLang("groupmembers_header");
         }
         if(chatType.id == 33)
         {
            return app.langModel.getLang("groupmembers_header2");
         }
         if(chatType.id == 40 || chatType.id == 41)
         {
            return app.langModel.getLang("groupmembers_header3");
         }
         if(chatType.id == 45)
         {
            return app.langModel.getLang("groupmembers_header5");
         }
         return app.langModel.getLang("groupmembers_header" + chatType.id,true);
      }
      
      public function getGroupMembers(chatType:Object, onlyactive:Boolean = false) : Array
      {
         var members:Array = null;
         var i:int = 0;
         var index:int = 0;
         if(chatType.id == 28)
         {
            members = [4,6,7];
         }
         else if(chatType.id == 33)
         {
            members = [35,9,7];
         }
         else if(chatType.id == 40)
         {
            members = [20,25];
         }
         else if(chatType.id == 41)
         {
            members = [19.26];
         }
         else if(chatType.id == 45)
         {
            members = [11,13];
         }
         else if(chatType.id == 74)
         {
            members = [57,68];
         }
         else if(chatType.id == 75)
         {
            members = [57,69,54];
         }
         else if(chatType.id == 46)
         {
            members = [47,52,55,56,57,65,66,67];
         }
         else if(chatType.id == 76)
         {
            members = [47,53,54,55,56,57,65,67];
         }
         else if(chatType.id == 51)
         {
            members = [48,49,50];
         }
         else if(chatType.id == 77)
         {
            members = [14,15];
         }
         else if(chatType.id == 44)
         {
            members = [42,43];
         }
         else
         {
            members = [];
         }
         i = 0;
         while(i < nodes.length)
         {
            if(nodes[i].type == "textstatus" && nodes[i].chat_type_id == chatType.id)
            {
               if(nodes[i].nodePayload["chat_type_id"] != null && nodes[i].nodePayload["chat_type_id"] != "0" && nodes[i].nodePayload["chat_type_id"] != chatType.id)
               {
                  if(!onlyactive || onlyactive && nodes[i].status != "closed")
                  {
                     if(nodes[i].nodePayload["status_type"] == null || nodes[i].nodePayload["status_type"] == "addgroupmember")
                     {
                        if(members.indexOf(parseInt(nodes[i].nodePayload["chat_type_id"])) < 0)
                        {
                           members.push(parseInt(nodes[i].nodePayload["chat_type_id"]));
                        }
                     }
                     else if(nodes[i].nodePayload["status_type"] == "removegroupmember")
                     {
                        index = members.indexOf(parseInt(nodes[i].nodePayload["chat_type_id"]));
                        if(index >= 0)
                        {
                           members.splice(index,1);
                        }
                     }
                  }
               }
            }
            i++;
         }
         return members;
      }
      
      public function setNodeAsRemoved(node_id:Number) : Object
      {
         var i:int = 0;
         app.log("setNodeAsRemoved " + node_id);
         for(i = 0; i < nodes.length; )
         {
            if(nodes[i].id == node_id)
            {
               nodes[i].type = "removed";
               saveNode(nodes[i],{"type":"removed"});
               return nodes[i];
            }
            i++;
         }
         return null;
      }
      
      public function setChapterNodesAsDeleted(chapter_id:Number, node:Object, cb:Function) : Object
      {
         var delay:Number;
         var stmts:Array;
         var i:int;
         app.log("setChapterNodesAsDeleted " + chapter_id);
         delay = 0;
         stmts = [];
         for(i = 0; i < nodes.length; )
         {
            if(nodes[i].chapter_id == chapter_id)
            {
               app.log("setChapterNodesAsDeleted found " + nodes[i].id);
               nodes[i].type = "deleted";
               stmts.push("UPDATE nodes SET type = \'deleted\' WHERE id = " + nodes[i].id);
               setTimeout((function(inner_target:Object):Function
               {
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
            app.db.transaction(stmts,function(data:Object):void
            {
               app.log("setChapterNodesAsDeleted FiNISHED");
               cb(node);
            });
         }
         return null;
      }
      
      public function setNewNodeText(nodePayload:Object) : Object
      {
         var i:int = 0;
         app.log("setNewNodeText " + nodePayload.node_id);
         for(i = 0; i < nodes.length; )
         {
            if(nodes[i].id == nodePayload.node_id)
            {
               app.log("setNewNodeText found");
               if(nodes[i].nodePayload.text_id && nodePayload.text_id)
               {
                  app.log("setNewNodeText found. " + nodes[i].nodePayload.text_id + " -> " + nodePayload.text_id);
                  nodes[i].nodePayload.text_id_old = nodes[i].nodePayload.text_id;
                  nodes[i].nodePayload.text_id = nodePayload.text_id;
               }
               if(nodes[i].nodePayload.text_smiley && nodePayload.text_smiley)
               {
                  nodes[i].nodePayload.text_smiley_old = nodes[i].nodePayload.text_smiley;
                  nodes[i].nodePayload.text_smiley = nodePayload.text_smiley;
               }
               if(nodes[i].nodePayload.text_smileycount && nodePayload.text_smileycount)
               {
                  nodes[i].nodePayload.text_smileycount_old = nodes[i].nodePayload.text_smileycount;
                  nodes[i].nodePayload.text_smileycount = nodePayload.text_smileycount;
               }
               saveNode(nodes[i],{"payload":JSON.stringify(nodes[i].nodePayload)});
               return nodes[i];
            }
            i++;
         }
         app.log("setNewNodeText NOT found");
         return null;
      }
      
      public function resolveDecision(node:Object) : void
      {
         var var_change:Object;
         var variable:Object;
         var chatType:Object;
         var tut:Object;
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
      
      private function resolveCondition(nodes:Array) : Object
      {
         var variable:Object = null;
         var payload:Object = null;
         var chatType:Object = null;
         var values:Array = null;
         var isInList:Boolean = false;
         values = null;
         isInList = false;
         var condition_node:Object = null;
         var i:int = 0;
         var j:int = 0;
         for(; i < nodes.length; i++)
         {
            try
            {
               payload = JSON.parse(nodes[i].payload);
            }
            catch(e:*)
            {
               payload = nodes[i].payload;
            }
            if(payload.beziehungsstatus != "" && payload.beziehungsstatus != "0" && !isNaN(payload.beziehungsstatus))
            {
               chatType = app.chatTypesModel.getTypeById(payload.chat_type_id);
               if(chatType == null)
               {
                  continue;
               }
               payload.beziehungsstatus = int(payload.beziehungsstatus);
               if(payload.beziehungsstatus_type == "lt" && chatType.relationship < payload.beziehungsstatus)
               {
                  condition_node = nodes[i];
               }
               else if(payload.beziehungsstatus_type == "gt" && chatType.relationship > payload.beziehungsstatus)
               {
                  condition_node = nodes[i];
               }
            }
            if(condition_node == null)
            {
               variable = app.variablesModel.getVariableById(payload.variable_id);
               if(variable == null)
               {
                  continue;
               }
               switch(payload.condition_type)
               {
                  case "lt":
                     app.log(variable.value + " lt " + payload.condition_value);
                     if(int(variable.value) < int(payload.condition_value))
                     {
                        condition_node = nodes[i];
                     }
                     break;
                  case "gt":
                     if(int(variable.value) > int(payload.condition_value))
                     {
                        condition_node = nodes[i];
                     }
                     break;
                  case "ne":
                     if(variable.value != payload.condition_value)
                     {
                        condition_node = nodes[i];
                     }
                     break;
                  case "eq":
                     if(variable.value == payload.condition_value)
                     {
                        condition_node = nodes[i];
                     }
                     break;
                  case "like":
                     if(String(variable.value).indexOf(String(payload.condition_value)) >= 0)
                     {
                        condition_node = nodes[i];
                     }
                     break;
                  case "notlike":
                     if(String(variable.value).indexOf(String(payload.condition_value)) == -1)
                     {
                        condition_node = nodes[i];
                     }
                     break;
                  case "inlist":
                     app.log(variable.value + " inlist " + payload.condition_value);
                     values = String(payload.condition_value).split(",");
                     isInList = false;
                     for(j = 0; j < values.length; )
                     {
                        if(String(variable.value).indexOf(String(values[j])) >= 0)
                        {
                           isInList = true;
                           break;
                        }
                        j++;
                     }
                     if(isInList)
                     {
                        condition_node = nodes[i];
                     }
                     break;
                  case "notinlist":
                     values = String(payload.condition_value).split(",");
                     isInList = false;
                     for(j = 0; j < values.length; )
                     {
                        if(String(variable.value).indexOf(String(values[j])) >= 0)
                        {
                           isInList = true;
                           break;
                        }
                        j++;
                     }
                     if(!isInList)
                     {
                        app.log("condition notinlist resolved");
                        condition_node = nodes[i];
                     }
               }
            }
            if(condition_node != null)
            {
               break;
            }
         }
         return condition_node;
      }
      
      public function getChapterstartNode(chapter_sort:Number) : Object
      {
         var i:int = 0;
         for(i = 0; i < this.nodes.length; )
         {
            if(this.nodes[i].chapter_id == chapter_sort && this.nodes[i].nodePayload.is_chapterstart != null && this.nodes[i].nodePayload.is_chapterstart == 1)
            {
               return this.nodes[i];
            }
            i++;
         }
         return null;
      }
      
      public function activateChapter(activationcode:String) : void
      {
         app.log("activateChapter " + activationcode);
         var chapter:Object = app.chaptersModel.getChapterByActivationcode(activationcode);
         if(chapter == null)
         {
            return;
         }
         nextNodesToOpen = this.getNextNodesToOpen(chapter);
         if(nextNodesToOpen == null || nextNodesToOpen.length <= 0)
         {
            app.resolveMoerderChoiceGameover();
            app.settingsModel.saveEvent({"kind":"gameover_reached"});
            return;
         }
         if(chapter.time_start != null && chapter.time_start != "null" && chapter.time_start != "")
         {
            app.settingsModel.setSetting("node_time",chapter.time_start);
         }
         var nextNode:Object = nextNodesToOpen.pop();
         app.log("activateChapter nextNode " + nextNode.id + "; Status: " + nextNode.status);
         this.setNextNodeToOpen(nextNode);
      }
      
      public function removeAllPastNodes(node_id:int) : void
      {
         var i:int = 0;
         for(i = 0; i < this.nodes.length; )
         {
            if(this.nodes[i].id != node_id)
            {
               this.nodes[i].status = "closed";
            }
            i++;
         }
         app.db.query("UPDATE nodes SET status = \'closed\' WHERE id != 3876");
      }
      
      public function setStartpoint(chapter_id:int, node_id:int) : void
      {
         var i:int = 0;
         for(i = 0; i < this.nodes.length; )
         {
            if(this.nodes[i].id != node_id && (this.nodes[i].status == "open" || this.nodes[i].status == "start"))
            {
               this.nodes[i].status = "closed";
               this.saveNode(this.nodes[i],{"status":"closed"});
            }
            else if(this.nodes[i].id == node_id)
            {
               this.nodes[i].status = "start";
               this.nodes[i].date_start = getNextNodeDate(this.nodes[i].nodePayload["time"],5);
               this.saveNode(this.nodes[i],{"status":"start"});
            }
            i++;
         }
         app.chaptersModel.setStartchapter(chapter_id);
      }
      
      public function getNodeByPhonenumber(nummer:String) : Object
      {
         var node:Object = null;
         var i:int = 0;
         while(i < nodes.length)
         {
            if(nodes[i].type == "anruf" && nodes[i].nodePayload.nummer == nummer)
            {
               node = nodes[i];
            }
            i++;
         }
         return node;
      }
      
      public function getNodeById(node_id:Number) : Object
      {
         var i:int = 0;
         for(i = 0; i < this.nodes.length; )
         {
            if(this.nodes[i].id == node_id)
            {
               return this.nodes[i];
            }
            i++;
         }
         return null;
      }
      
      public function getFirstTextStatusFromChapter(chapter_id:Number) : Object
      {
         var i:int = 0;
         for(i = 0; i < this.nodes.length; )
         {
            if(this.nodes[i].chapter_id == chapter_id && this.nodes[i].type == "textstatus")
            {
               return this.nodes[i];
            }
            i++;
         }
         return null;
      }
      
      public function resetNodesByChapterId(chapter_id:int) : void
      {
         var i:int = 0;
         while(i < nodes.length)
         {
            if(nodes[i].chapter_id == chapter_id)
            {
               this.nodes[i].status = "closed";
               this.nodes[i].sort = 0;
               this.nodes[i].date_start = -1;
            }
            i++;
         }
         app.db.query("UPDATE nodes SET status = \'closed\', sort = 0, date_start = -1 WHERE chapter_id = " + chapter_id);
      }
      
      public function gotoChapter(node:Object, currentNodes:Array) : void
      {
         app.log("gotoChapter node: " + node.id);
         var current_chapter:Object = app.chaptersModel.getChapterBySort(node.chapter_id);
         var next_chapter_id:Number = Number(node.nodePayload.next_chapter_id);
         app.log("gotoChapter next_chapter_id: " + next_chapter_id);
         var chapter:Object = app.chaptersModel.getChapterByChapterId(next_chapter_id);
         app.log("gotoChapter current_chapter " + current_chapter.chapter_id + ":" + current_chapter.sort);
         app.log("gotoChapter chapter " + chapter.chapter_id + ":" + chapter.sort);
         nextNodesToOpen = this.getNextNodesToOpen(chapter);
         var i:int = 0;
         for(i = 0; i < currentNodes.length; )
         {
            currentNodes[i].status = "finished";
            this.saveNode(currentNodes[i],{"status":currentNodes[i].status});
            i++;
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
         if(chapter.time_start != null && chapter.time_start != "null" && chapter.time_start != "")
         {
            app.settingsModel.setSetting("node_time",chapter.time_start);
         }
         var nextNode:Object = nextNodesToOpen.pop();
         this.setNextNodeToOpen(nextNode);
      }
      
      public function gotoChapterById(next_chapter_id:Number) : void
      {
         app.log("gotoChapterById");
         var chapter:Object = app.chaptersModel.getChapterByChapterId(next_chapter_id);
         nextNodesToOpen = this.getNextNodesToOpen(chapter);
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
         if(chapter.time_start != null && chapter.time_start != "null" && chapter.time_start != "")
         {
            app.settingsModel.setSetting("node_time",chapter.time_start);
         }
         var nextNode:Object = nextNodesToOpen.pop();
         this.setNextNodeToOpen(nextNode);
         var chatType:Object = app.chatTypesModel.getTypeById(chapter.chat_type_id);
         if(chatType)
         {
            app.log("addPage Chat #1");
            app.addPage("Chat",chatType,"left");
         }
      }
      
      private function isChapterGroupFinished(chapter_group_id:Number) : Boolean
      {
         var i:Number = NaN;
         if(nextNodesToOpen != null && nextNodesToOpen.length > 0)
         {
            app.log("isChapterGroupFinished nextNodesToOpen return false");
            return false;
         }
         var chapterSorts:Array = app.chaptersModel.getChapterSortsByGroupId(chapter_group_id);
         for(i = 0; i < nodes.length; )
         {
            if(chapterSorts.indexOf(nodes[i].chapter_id) > -1 && (nodes[i].status == "open" || nodes[i].status == "writing" || nodes[i].status == "waiting"))
            {
               return false;
            }
            i++;
         }
         return true;
      }
      
      public function getNextNodesToOpen(chapter:Object) : Array
      {
         app.log("getNextNodesToOpen chapter " + chapter.chapter_id + ":" + chapter.sort);
         var chapterSorts:Array = [];
         if(chapter.chapter_group_id > 0)
         {
            app.log("getNextNodesToOpen #1");
            chapterSorts = app.chaptersModel.getChapterSortsByGroupId(chapter.chapter_group_id);
         }
         else
         {
            chapterSorts.push(chapter.sort);
         }
         app.log("getNextNodesToOpen chapterSorts " + JSON.stringify(chapterSorts));
         var nextNodes:Array = [];
         var i:int = 0;
         var j:int = 0;
         while(j < chapterSorts.length)
         {
            for(i = 0; i < this.nodes.length; )
            {
               if(this.nodes[i].nodePayload["is_chapterstart"] == 1 && this.nodes[i].chapter_id == chapterSorts[j])
               {
                  nextNodes.push(this.nodes[i]);
                  break;
               }
               i++;
            }
            j++;
         }
         return nextNodes;
      }
      
      public function setNextNodeToOpen(node:Object) : void
      {
         app.log("setNextNodeToOpen");
         if(node == null)
         {
            return;
         }
         if(node.status != "closed")
         {
            app.log("setNextNodeToOpen already opened?? " + node.id + " ; " + node.status);
            prepareTriggerNextGroupChapter(10);
            return;
         }
         var chapter:Object = app.chaptersModel.getChapterBySort(node.chapter_id);
         var chatType:Object = app.chatTypesModel.getTypeById(chapter.chat_type_id);
         if(chatType != null && chatType.online_status != chapter.online_status)
         {
            chatType.online_status = chapter.online_status;
            app.chatTypesModel.saveChatType(chatType,{"online_status":chatType.online_status});
            app.uploadOnlineStatus(chatType);
         }
         app.settingsModel.saveEvent({
            "kind":"chapter_reached",
            "chapter_id":node.chapter_id
         });
         app.log("setNextNodeToOpen getLatestTextNodeFinished (" + node.id + ") " + node.nodePayload["time"]);
         var next_sort:Number = int(app.settingsModel.getSetting("node_sort")) + 1;
         node.sort = next_sort;
         node.status = "open";
         node.date_start = getNextNodeDate(node.nodePayload["time"],5);
         app.settingsModel.setSetting("node_sort",next_sort);
         saveNode(node,{
            "status":node.status,
            "sort":node.sort,
            "date_start":node.date_start
         });
         var groupTypesToExclude:Array = [];
         if(chapter.chapter_group_id > 0)
         {
            groupTypesToExclude = app.chaptersModel.getAllChatTypesToChapterGroup(chapter.chapter_group_id);
         }
         app.chatTypesModel.setTypeAvailable(node.chat_type_id,groupTypesToExclude);
         if(chapter.chat_kind_id > 0)
         {
            app.showChatkind(chapter.chat_kind_id);
         }
         else
         {
            app.hideChatkind();
         }
         this.prepareTriggerNextGroupChapter();
      }
      
      private function prepareTriggerNextGroupChapter(delay:Number = 10000) : void
      {
         var nextNode:Object;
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
                  var nextNode:Object = nextNodesToOpen.pop();
                  setNextNodeToOpen(nextNode);
               },delay);
            }
         }
      }
      
      public function prepareNextChapter(node:Object) : void
      {
         var next_chapter_id:Number;
         var current_chapter:Object;
         var chapter:Object;
         var activeMinigame:Object;
         var tut:Object;
         var nextNode:Object;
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
      
      public function continueChapterGroupOpen(nodesToOpen:Array) : void
      {
         var timeoutDelay:Number;
         app.log("continueChapterGroupOpen");
         nextNodesToOpen = nodesToOpen;
         if(nextNodesToOpen != null && nextNodesToOpen.length >= 0)
         {
            timeoutDelay = app.config.randomRange(7250,100000);
            this.nextNodesTimeout = setTimeout(function():void
            {
               var nextNode:Object = nextNodesToOpen.pop();
               setNextNodeToOpen(nextNode);
            },timeoutDelay);
         }
      }
      
      public function substractDay(day:Number) : void
      {
         this.dispatchEventWith("dayHasBeenSubstracted",false,{"day":day});
      }
      
      public function getChatEntryTime(node:Object, day:int) : String
      {
         var date_return:String = null;
         var day_diff:int = day - node.day;
         if(day_diff <= 0)
         {
            date_return = node.date_start;
         }
         else if(day_diff == 1)
         {
            date_return = app.langModel.getLang("gestern");
         }
         else
         {
            date_return = app.langModel.getLang("vorgestern");
         }
         return date_return;
      }
      
      public function getCurrentNodes(chatType:Object = null) : Array
      {
         var nodesTmp:Array = [];
         var i:int = 0;
         while(i < this.nodes.length)
         {
            if((chatType == null || this.nodes[i].chat_type_id == chatType.id) && (this.nodes[i].status == "open" || this.nodes[i].status == "waiting" || this.nodes[i].status == "writing"))
            {
               if(this.nodes[i].date_start == -1 || this.nodes[i].date_start == "-1")
               {
                  this.nodes[i].date_start = getNextNodeDate(this.nodes[i].nodePayload["time"],5);
                  saveNode(this.nodes[i],{"date_start":this.nodes[i].date_start});
               }
               nodesTmp.push(this.nodes[i]);
            }
            i++;
         }
         return nodesTmp;
      }
      
      public function getLatestTextNode(chatType:Object = null) : Object
      {
         var latestNode:Object = null;
         var i:int = 0;
         while(i < this.nodes.length)
         {
            if((chatType == null || this.nodes[i].chat_type_id == chatType.id) && ((this.nodes[i].type == "text" || this.nodes[i].type == "image") && (this.nodes[i].status == "start" || this.nodes[i].status == "open" || this.nodes[i].status == "writing" || this.nodes[i].status == "finished") || this.nodes[i].type == "decision" && (this.nodes[i].status == "open" || this.nodes[i].status == "chosen")))
            {
               if(!(this.nodes[i].type == "text" && !app.langModel.getLang(this.nodes[i].nodePayload.text_id,true)))
               {
                  if(latestNode == null || latestNode != null && latestNode.sort < this.nodes[i].sort)
                  {
                     latestNode = this.nodes[i];
                     if(latestNode.date_start == -1 || latestNode.date_start == "-1")
                     {
                        latestNode.date_start = getNextNodeDate(latestNode.nodePayload["time"],5);
                        saveNode(latestNode,{"date_start":latestNode.date_start});
                     }
                  }
               }
            }
            i++;
         }
         return latestNode;
      }
      
      public function getLatestTextNodeFinished(chatType:Object = null) : Object
      {
         var latestNode:Object = null;
         var i:int = 0;
         while(i < this.nodes.length)
         {
            if(this.nodes[i].nodePayload.is_aborting == null || this.nodes[i].nodePayload.is_aborting == "0")
            {
               if((chatType == null || this.nodes[i].chat_type_id == chatType.id) && ((this.nodes[i].type == "text" || this.nodes[i].type == "image") && (this.nodes[i].status == "start" || this.nodes[i].status == "finished") || this.nodes[i].type == "decision" && this.nodes[i].status == "chosen"))
               {
                  if(latestNode == null || latestNode != null && latestNode.sort < this.nodes[i].sort)
                  {
                     latestNode = this.nodes[i];
                     if(latestNode.date_start == -1 || latestNode.date_start == "-1")
                     {
                        latestNode.date_start = getNextNodeDate(latestNode.nodePayload["time"],5);
                        saveNode(latestNode,{"date_start":latestNode.date_start});
                     }
                  }
               }
            }
            i++;
         }
         return latestNode;
      }
      
      public function wasBitcoinNodeAlreadyUsed(node_id:int) : Boolean
      {
         var varObj:Object = app.variablesModel.getVariableByName("bics_node_used");
         if(varObj == null)
         {
            return false;
         }
         return varObj.name.indexOf(node_id) !== -1;
      }
      
      public function saveUsedBitcoinNode(node_id:int) : void
      {
         var varObj:Object = app.variablesModel.getVariableByName("bics_node_used");
         if(varObj == null)
         {
            return;
         }
         if(varObj.value.length != 0)
         {
            varObj.value += ",";
         }
         varObj.value += node_id;
         app.variablesModel.saveVariable(varObj);
      }
      
      public function getLatestNodeBySort() : Object
      {
         var latestNode:Object = null;
         var i:int = 0;
         while(i < this.nodes.length)
         {
            if(latestNode == null || latestNode != null && latestNode.sort < this.nodes[i].sort)
            {
               latestNode = this.nodes[i];
            }
            i++;
         }
         return latestNode;
      }
      
      public function getLatestNode(chatType:Object = null) : Object
      {
         var latestNode:Object = null;
         var i:int = 0;
         while(i < this.nodes.length)
         {
            if((chatType == null || this.nodes[i].chat_type_id == chatType.id) && (this.nodes[i].type != "decision" && (this.nodes[i].status == "finished" || this.nodes[i].status == "start") || this.nodes[i].type == "decision" && this.nodes[i].status == "chosen"))
            {
               if(latestNode == null || latestNode != null && latestNode.sort < this.nodes[i].sort)
               {
                  latestNode = this.nodes[i];
               }
            }
            i++;
         }
         return latestNode;
      }
      
      public function countNodesCurrentChapter(chapter:Number) : Number
      {
         var count:Number = 0;
         var i:int = 0;
         while(i < this.nodes.length)
         {
            if(this.nodes[i].chapter_id == chapter && this.nodes[i].type != "decision" && (this.nodes[i].status == "finished" || this.nodes[i].status == "open"))
            {
               count++;
            }
            if(this.nodes[i].chapter_id > chapter)
            {
               break;
            }
            i++;
         }
         return count;
      }
      
      public function finishNode(node:Object, currentNodes:Array) : void
      {
         var i:Number = NaN;
         var chosenFound:Boolean = false;
         app.log("finishNode " + node.id + " ; " + node.status);
         if(node.id == 1341 || node.id == 906)
         {
            app.askPushPermissions();
         }
         switch(node.type)
         {
            case "condition":
               if(currentNodes != null)
               {
                  for(i = 0; i < currentNodes.length; )
                  {
                     if(currentNodes[i].id == node.id)
                     {
                        currentNodes[i].status = "chosen";
                     }
                     else
                     {
                        currentNodes[i].status = "finished";
                     }
                     this.saveNode(currentNodes[i],{"status":currentNodes[i].status});
                     i++;
                  }
               }
               break;
            case "decision":
               if(currentNodes != null)
               {
                  chosenFound = false;
                  for(i = 0; i < currentNodes.length; )
                  {
                     if(currentNodes[i].id == node.id || currentNodes.length == 1 || i == currentNodes.length - 1 && !chosenFound)
                     {
                        chosenFound = true;
                        currentNodes[i].status = "chosen";
                     }
                     else
                     {
                        currentNodes[i].status = "finished";
                     }
                     this.saveNode(currentNodes[i],{"status":currentNodes[i].status});
                     i++;
                  }
               }
               break;
            default:
               if(currentNodes != null)
               {
                  for(i = 0; i < currentNodes.length; )
                  {
                     currentNodes[i].status = "finished";
                     this.saveNode(currentNodes[i],{"status":currentNodes[i].status});
                     i++;
                  }
               }
               else
               {
                  node.status = "finished";
                  this.saveNode(node,{"status":node.status});
               }
         }
      }
      
      public function getWritingDelay(node:Object) : int
      {
         var txt:String = null;
         if(app.settingsModel.isSkipDelayActive() || app.ablauftestActive())
         {
            return 0.02;
         }
         var writingspeed:String = String(app.settingsModel.getSetting("writingspeed"));
         var writingspeedObj:Object = WRITING_DELAY[writingspeed];
         var nodePayload:Object = JSON.parse(node.payload);
         var delay:int = 0;
         if(nodePayload.delay_writing != null)
         {
            if(node.type == "text" || node.type == "textuser" || node.type == "textstatus")
            {
               txt = app.langModel.getLang(nodePayload.text_id);
               if(txt != null && txt.length > 0)
               {
                  delay = txt.length * writingspeedObj.multi + nodePayload.delay_writing * 1000;
               }
               else
               {
                  delay = nodePayload.delay_writing * 1000;
               }
            }
            else
            {
               delay = nodePayload.delay_writing * 1000;
            }
         }
         delay = Math.max(writingspeedObj.min,Math.min(writingspeedObj.max,delay)) / 1700;
         return Math.max(0.02,delay);
      }
      
      public function getNextNodes(node:Object, currentNodes:Array, fetchOnly:Boolean = false) : Array
      {
         var nodesTmp:Array;
         var i:int;
         var next_sort:Number;
         var delay:Number;
         var episodes:Object;
         var next_chapter_id:Number;
         var condition_node:Object;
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
            for(i = 0; i < this.nodes.length; )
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
                     var currentChapter:Object = null;
                     app.log("addPage Episodeinfo " + JSON.stringify(episodes[next_chapter_id]));
                     if(!app.episodesettingsModel.isEpisodeActive(episodes[next_chapter_id]))
                     {
                        app.log("Episode not available yet!");
                        app.addPage("Episodewait",null,"left",{"episode":episodes[next_chapter_id]});
                        currentChapter = app.chaptersModel.getChapterByChapterId(node.chapter_id);
                        if(currentChapter != null)
                        {
                           app.chatTypesModel.setTypeOfflineList(currentChapter.chat_type_id);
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
            for(i = 0; i < nodesTmp.length; )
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
      
      public function getFinishedNodes(chatType:Object, limit:Number = -1) : Array
      {
         var entriesToSlice:Number = NaN;
         var nodesTmp:Array = [];
         var i:int = 0;
         while(i < this.nodes.length)
         {
            if((this.nodes[i].status == "start" || this.nodes[i].status == "finished" || this.nodes[i].status == "chosen") && this.nodes[i].chat_type_id == chatType.id)
            {
               nodesTmp.push(this.nodes[i]);
            }
            i++;
         }
         if(limit > 0 && nodesTmp.length > limit)
         {
            entriesToSlice = nodesTmp.length - limit;
            nodesTmp.splice(0,entriesToSlice);
         }
         return nodesTmp;
      }
      
      public function getNextNodeDate(overwriteTime:String = null, secondsToAdd:Number = 0) : String
      {
         var node_time:String = null;
         var currentDate:Date = null;
         if(overwriteTime != null && overwriteTime != "null" && overwriteTime != "")
         {
            node_time = overwriteTime;
         }
         else
         {
            node_time = String(app.settingsModel.getSetting("node_time"));
         }
         var language:String = app.settingsModel.getLangugeString();
         var pattern:String = language == "en" ? "hh:mm:ss" : "HH:mm:ss";
         var pattern_return:String = language == "en" ? "hh:mm" : "HH:mm";
         var df:DateTimeFormatter = new DateTimeFormatter("en_US");
         if(node_time == "null" || node_time == null || node_time == "")
         {
            currentDate = new Date();
            df.setDateTimePattern(pattern);
            node_time = df.format(currentDate);
         }
         var time:Array = node_time.split(":");
         if(time.length < 3)
         {
            time.push("00");
         }
         var date:Date = new Date();
         date.setHours(time[0],time[1],time[2]);
         date.seconds += secondsToAdd;
         df.setDateTimePattern(pattern);
         app.settingsModel.setSetting("node_time",df.format(date));
         df.setDateTimePattern(pattern_return);
         return df.format(date);
      }
      
      public function saveNode(node:Object, nodeData:Object) : void
      {
         var stmt:String = "UPDATE nodes SET ";
         var started:Boolean = false;
         for(var dIndex:String in nodeData)
         {
            if(started)
            {
               stmt += ", ";
            }
            if(node[dIndex] != null)
            {
               node[dIndex] = nodeData[dIndex];
            }
            stmt += dIndex + " = \'" + nodeData[dIndex] + "\'";
            started = true;
         }
         stmt += " WHERE id = " + node.id;
         app.db.query(stmt);
      }
   }
}

