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
      
      public function init(data:Array) : void
      {
         _boosts = data;
         dispatchEventWith("modelWasInitiated");
      }
      
      public function onExecFinish(id:int = 0) : void
      {
         dispatchEventWith("modelWasUpdated");
      }
      
      public function dispatchBoostChange() : void
      {
         this.dispatchEventWith("boostHasChanged");
      }
      
      public function saveBoost(boost:Object, data:Object) : void
      {
         var stmt:String = "UPDATE gameboosts SET ";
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
         stmt += " WHERE id = " + boost.id;
         app.db.query(stmt);
      }
      
      public function getBoostByType(type:String) : Object
      {
         var i:int = 0;
         for(i = 0; i < boosts.length; )
         {
            if(boosts[i].type == type)
            {
               return boosts[i];
            }
            i++;
         }
         return null;
      }
      
      public function get boosts() : Array
      {
         return _boosts;
      }
      
      public function set boosts(value:Array) : void
      {
         _boosts = value;
      }
   }
}

