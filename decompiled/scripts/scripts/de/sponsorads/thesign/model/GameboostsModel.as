package de.sponsorads.thesign.model
{
   public final class GameboostsModel extends MainModel
   {
      
      public static const UPDATE:String = "modelWasUpdated";
      
      public static const INIT:String = "modelWasInitiated";
      
      public static const BOOST_CHANGED:String = "boostHasChanged";
      
      public static const START_VALUE_KEYS:Number = 0;
      
      public static const START_VALUE_BLOCKS:Number = 0;
      
      public static const START_VALUE_BOMBS:Number = 0;
      
      private var _boosts:Array;
      
      public function GameboostsModel()
      {
         super();
         app.db.query("SELECT * FROM gameboosts ORDER BY id ASC",init);
      }
      
      public function init(param1:Array) : void
      {
         _boosts = param1;
         dispatchEventWith("modelWasInitiated");
      }
      
      public function onExecFinish(param1:int = 0) : void
      {
         dispatchEventWith("modelWasUpdated");
      }
      
      public function dispatchBoostChange() : void
      {
         this.dispatchEventWith("boostHasChanged");
      }
      
      public function saveBoost(param1:Object, param2:Object) : void
      {
         var _loc5_:String = "UPDATE gameboosts SET ";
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
      
      public function getBoostByType(param1:String) : Object
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < boosts.length)
         {
            if(boosts[_loc2_].type == param1)
            {
               return boosts[_loc2_];
            }
            _loc2_++;
         }
         return null;
      }
      
      public function get boosts() : Array
      {
         return _boosts;
      }
      
      public function set boosts(param1:Array) : void
      {
         _boosts = param1;
      }
   }
}

