package de.sponsorads.thesign.model
{
   import flash.utils.setTimeout;
   
   public final class GamecategoriesModel extends MainModel
   {
      
      public static const UPDATE:String = "modelWasUpdated";
      
      public static const INIT:String = "modelWasInitiated";
      
      public static const CATEGORY_UNLOCKED:String = "categoryUnlocked";
      
      public static const CATEGORY_ACTIVATED:String = "categoryActivated";
      
      public static const CATEGORY_FINISHED:String = "categoryFinished";
      
      private var _categories:Array;
      
      public function GamecategoriesModel()
      {
         super();
         app.db.query("SELECT * FROM gamecategories ORDER BY id ASC",init);
      }
      
      public function init(data:Array) : void
      {
         _categories = data;
         dispatchEventWith("modelWasInitiated");
      }
      
      public function onExecFinish(id:int = 0) : void
      {
         dispatchEventWith("modelWasUpdated");
      }
      
      public function saveCategory(category:Object, data:Object) : void
      {
         var stmt:String = "UPDATE gamecategories SET ";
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
         stmt += " WHERE id = " + category.id;
         app.db.query(stmt);
      }
      
      public function getCategoryById(catId:int) : Object
      {
         var i:int = 0;
         for(i = 0; i < categories.length; )
         {
            if(categories[i].id == catId)
            {
               return categories[i];
            }
            i++;
         }
         return null;
      }
      
      public function resolveActiveCategory(force:Boolean = false) : void
      {
         var earned:Number = NaN;
         var tut:Object = null;
         var latestNode:Object = null;
         var activeCategory:Object = this.getActiveCategory();
         if(activeCategory == null)
         {
            return;
         }
         var needed:Number = Number(activeCategory.goal);
         if(activeCategory.type == "pct")
         {
            earned = app.gamelevelsModel.getEarnedStarPctByCatId(activeCategory.id);
         }
         else
         {
            earned = app.gamelevelsModel.countEarnedStarsByCatId(activeCategory.id);
         }
         if(needed <= earned || force)
         {
            if(activeCategory.boost_activation != null && activeCategory.boost_activation != "")
            {
               switch(activeCategory.boost_activation)
               {
                  case "boost_block":
                     tut = app.tutorialsModel.getTutorialByKind("boost_block_activation");
                     tut.status = 1;
                     app.tutorialsModel.saveTutorial(tut,{"status":1});
                     break;
                  case "boost_bomb":
                     tut = app.tutorialsModel.getTutorialByKind("boost_bomb_activation");
                     tut.status = 1;
                     app.tutorialsModel.saveTutorial(tut,{"status":1});
                     break;
                  case "boost_key":
                     tut = app.tutorialsModel.getTutorialByKind("boost_key_activation");
                     tut.status = 1;
                     app.tutorialsModel.saveTutorial(tut,{"status":1});
               }
            }
            latestNode = app.nodesModel.getNodeById(activeCategory.node_id);
            if(activeCategory.node_id <= 0 || latestNode == null)
            {
               latestNode = app.nodesModel.getLatestNode();
            }
            activeCategory.active = 0;
            if(latestNode.status == "finished" || latestNode.status == "chosen")
            {
               app.nodesModel.prepareNextChapter(latestNode);
            }
            else
            {
               app.nodesModel.getNextNodes(latestNode,[latestNode]);
            }
            saveCategory(activeCategory,{"active":0});
            app.settingsModel.saveEvent({
               "kind":"gamecategory_finished",
               "gamecategory_id":activeCategory.id
            });
            this.dispatchEventWith("categoryFinished",false,activeCategory);
         }
      }
      
      public function getActiveCategory() : Object
      {
         var i:int = 0;
         for(i = 0; i < categories.length; )
         {
            if(categories[i].active == 1)
            {
               return categories[i];
            }
            i++;
         }
         return null;
      }
      
      public function getUnlockedCategories() : Array
      {
         var i:int = 0;
         var catsTmp:Array = [];
         for(i = 0; i < categories.length; )
         {
            if(categories[i].unlocked == 1)
            {
               catsTmp.push(categories[i]);
            }
            i++;
         }
         return catsTmp;
      }
      
      public function activateCategory(node:Object) : void
      {
         var i:int;
         var tut:Object;
         var currentDate:Date;
         var node_id:int = int(node.id);
         var category_id:int = int(node.nodePayload.gamecategory_id);
         var goal:int = int(node.nodePayload.goal);
         for(i = 0; i < categories.length; )
         {
            if(categories[i].id == category_id)
            {
               categories[i].active = 1;
               categories[i].goal = goal;
               categories[i].node_id = node_id;
               if(categories[i].unlocked == 0)
               {
                  categories[i].unlocked = 1;
                  this.dispatchEventWith("categoryUnlocked",false,categories[i]);
                  app.settingsModel.saveEvent({
                     "kind":"gamecategory_reached",
                     "gamecategory_id":categories[i]["id"]
                  });
               }
               saveCategory(categories[i],{
                  "unlocked":1,
                  "active":1,
                  "goal":goal,
                  "node_id":node_id
               });
               this.dispatchEventWith("categoryActivated",false,categories[i]);
               if(int(app.tutorialsModel.getStatusByKind("first_minigame")) == 0)
               {
                  tut = app.tutorialsModel.getTutorialByKind("first_minigame");
                  tut.status = 1;
                  app.tutorialsModel.saveTutorial(tut,{"status":1});
                  app.showTutCircle("first_minigame");
               }
               break;
            }
            i = i + 1;
         }
         if(app.ablauftestActive())
         {
            setTimeout(function():void
            {
               resolveActiveCategory(true);
            },50);
         }
         if(int(app.settingsModel.getSetting("start_offer_start")) == 0 && int(app.settingsModel.getSetting("start_offer_time")) > 0)
         {
            currentDate = new Date();
            app.settingsModel.setSetting("start_offer_start",currentDate.time);
            app.settingsModel.dispatchInappEventStart();
         }
         else
         {
            app.settingsModel.setSetting("start_offer_start",0);
         }
      }
      
      public function unlockCategory(category_id:int) : void
      {
         var i:int = 0;
         for(i = 0; i < categories.length; )
         {
            if(categories[i].id == category_id)
            {
               categories[i].unlocked = 1;
               saveCategory(categories[i],{"unlocked":1});
               this.dispatchEventWith("categoryUnlocked",false,categories[i]);
               break;
            }
            i++;
         }
      }
      
      public function getCurrentHackerstufe() : Number
      {
         var i:Number = NaN;
         var category_id:Number = 0;
         var stufe:Number = 0;
         for(i = 0; i < this.categories.length; )
         {
            if(this.categories[i].id > category_id && this.categories[i].unlocked == 1 && this.categories[i].active == 0)
            {
               category_id = Number(this.categories[i].id);
            }
            i++;
         }
         if(category_id >= 27)
         {
            stufe = 5;
         }
         else if(category_id >= 15)
         {
            stufe = 4;
         }
         else if(category_id >= 7)
         {
            stufe = 3;
         }
         else if(category_id >= 4)
         {
            stufe = 2;
         }
         else
         {
            stufe = 1;
         }
         return stufe;
      }
      
      public function get categories() : Array
      {
         return _categories;
      }
      
      public function set categories(value:Array) : void
      {
         _categories = value;
      }
   }
}

