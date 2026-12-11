package de.sponsorads.thesign.model
{
   public final class TutorialsModel extends MainModel
   {
      
      public static const UPDATE:String = "modelWasUpdated";
      
      public static const INIT:String = "modelWasInitiated";
      
      private var _tutorials:Array;
      
      public function TutorialsModel()
      {
         super();
         app.db.query("SELECT * FROM tutorials ORDER BY id DESC",init);
      }
      
      public function init(param1:Array) : void
      {
         _tutorials = param1;
         dispatchEventWith("modelWasInitiated");
      }
      
      public function onExecFinish(param1:int = 0) : void
      {
         dispatchEventWith("modelWasUpdated");
      }
      
      public function getTutorialByKind(param1:String) : Object
      {
         var _loc2_:int = 0;
         while(_loc2_ < _tutorials.length)
         {
            if(_tutorials[_loc2_].kind == param1)
            {
               return _tutorials[_loc2_];
            }
            _loc2_++;
         }
         return null;
      }
      
      public function getStatusByKind(param1:String) : Number
      {
         var _loc2_:int = 0;
         while(_loc2_ < _tutorials.length)
         {
            if(_tutorials[_loc2_].kind == param1)
            {
               return _tutorials[_loc2_].status;
            }
            _loc2_++;
         }
         return null;
      }
      
      public function saveTutorial(param1:Object, param2:Object) : void
      {
         var _loc5_:String = "UPDATE tutorials SET ";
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
      
      public function get tutorials() : Array
      {
         return _tutorials;
      }
      
      public function set tutorials(param1:Array) : void
      {
         _tutorials = param1;
      }
   }
}

