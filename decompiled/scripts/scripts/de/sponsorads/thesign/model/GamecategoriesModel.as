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
      
      public function init(param1:Array) : void
      {
         _categories = param1;
         dispatchEventWith("modelWasInitiated");
      }
      
      public function onExecFinish(param1:int = 0) : void
      {
         dispatchEventWith("modelWasUpdated");
      }
      
      public function saveCategory(param1:Object, param2:Object) : void
      {
         var _loc5_:String = "UPDATE gamecategories SET ";
         var _loc4_:Boolean = false;
         for(var _loc3_:String in param2)
         {
            if(_loc4_)
            {
               _loc5_ += ", ";
            }
            _loc5_ += _loc3_ + " = \'" + param2[_loc3_] + "\'";
            _loc4_ = true;
         }
         _loc5_ += " WHERE id = " + param1.id;
         app.db.query(_loc5_);
      }
      
      public function getCategoryById(param1:int) : Object
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < categories.length)
         {
            if(categories[_loc2_].id == param1)
            {
               return categories[_loc2_];
            }
            _loc2_++;
         }
         return null;
      }
      
      public function resolveActiveCategory(param1:Boolean = false) : void
      {
         var _loc2_:Number = NaN;
         var _loc3_:Object = null;
         var _loc4_:Object = null;
         var _loc6_:Object = this.getActiveCategory();
         if(_loc6_ == null)
         {
            return;
         }
         var _loc5_:Number = Number(_loc6_.goal);
         if(_loc6_.type == "pct")
         {
            _loc2_ = app.gamelevelsModel.getEarnedStarPctByCatId(_loc6_.id);
         }
         else
         {
            _loc2_ = app.gamelevelsModel.countEarnedStarsByCatId(_loc6_.id);
         }
         if(_loc5_ <= _loc2_ || param1)
         {
            if(_loc6_.boost_activation != null && _loc6_.boost_activation != "")
            {
               switch(_loc6_.boost_activation)
               {
                  case "boost_block":
                     _loc3_ = app.tutorialsModel.getTutorialByKind("boost_block_activation");
                     _loc3_.status = 1;
                     app.tutorialsModel.saveTutorial(_loc3_,{"status":1});
                     break;
                  case "boost_bomb":
                     _loc3_ = app.tutorialsModel.getTutorialByKind("boost_bomb_activation");
                     _loc3_.status = 1;
                     app.tutorialsModel.saveTutorial(_loc3_,{"status":1});
                     break;
                  case "boost_key":
                     _loc3_ = app.tutorialsModel.getTutorialByKind("boost_key_activation");
                     _loc3_.status = 1;
                     app.tutorialsModel.saveTutorial(_loc3_,{"status":1});
               }
            }
            _loc4_ = app.nodesModel.getNodeById(_loc6_.node_id);
            if(_loc6_.node_id <= 0 || _loc4_ == null)
            {
               _loc4_ = app.nodesModel.getLatestNode();
            }
            _loc6_.active = 0;
            if(_loc4_.status == "finished" || _loc4_.status == "chosen")
            {
               app.nodesModel.prepareNextChapter(_loc4_);
            }
            else
            {
               app.nodesModel.getNextNodes(_loc4_,[_loc4_]);
            }
            saveCategory(_loc6_,{"active":0});
            app.settingsModel.saveEvent({
               "kind":"gamecategory_finished",
               "gamecategory_id":_loc6_.id
            });
            this.dispatchEventWith("categoryFinished",false,_loc6_);
         }
      }
      
      public function getActiveCategory() : Object
      {
         var _loc1_:int = 0;
         _loc1_ = 0;
         while(_loc1_ < categories.length)
         {
            if(categories[_loc1_].active == 1)
            {
               return categories[_loc1_];
            }
            _loc1_++;
         }
         return null;
      }
      
      public function getUnlockedCategories() : Array
      {
         var _loc1_:int = 0;
         var _loc2_:Array = [];
         _loc1_ = 0;
         while(_loc1_ < categories.length)
         {
            if(categories[_loc1_].unlocked == 1)
            {
               _loc2_.push(categories[_loc1_]);
            }
            _loc1_++;
         }
         return _loc2_;
      }
      
      public function activateCategory(param1:Object) : void
      {
         var tut:Object;
         var currentDate:Date;
         var node:Object = param1;
         var node_id:int = int(node.id);
         var category_id:int = int(node.nodePayload.gamecategory_id);
         var goal:int = int(node.nodePayload.goal);
         var i:int = 0;
         while(i < categories.length)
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
      
      public function unlockCategory(param1:int) : void
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < categories.length)
         {
            if(categories[_loc2_].id == param1)
            {
               categories[_loc2_].unlocked = 1;
               saveCategory(categories[_loc2_],{"unlocked":1});
               this.dispatchEventWith("categoryUnlocked",false,categories[_loc2_]);
               break;
            }
            _loc2_++;
         }
      }
      
      public function getCurrentHackerstufe() : Number
      {
         var _loc3_:Number = NaN;
         var _loc1_:Number = 0;
         var _loc2_:Number = 0;
         _loc3_ = 0;
         while(_loc3_ < this.categories.length)
         {
            if(this.categories[_loc3_].id > _loc1_ && this.categories[_loc3_].unlocked == 1 && this.categories[_loc3_].active == 0)
            {
               _loc1_ = Number(this.categories[_loc3_].id);
            }
            _loc3_++;
         }
         if(_loc1_ >= 27)
         {
            _loc2_ = 5;
         }
         else if(_loc1_ >= 15)
         {
            _loc2_ = 4;
         }
         else if(_loc1_ >= 7)
         {
            _loc2_ = 3;
         }
         else if(_loc1_ >= 4)
         {
            _loc2_ = 2;
         }
         else
         {
            _loc2_ = 1;
         }
         return _loc2_;
      }
      
      public function get categories() : Array
      {
         return _categories;
      }
      
      public function set categories(param1:Array) : void
      {
         _categories = param1;
      }
   }
}

