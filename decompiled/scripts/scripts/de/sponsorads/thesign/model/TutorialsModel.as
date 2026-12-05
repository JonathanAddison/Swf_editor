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
      
      public function init(data:Array) : void
      {
         _tutorials = data;
         dispatchEventWith("modelWasInitiated");
      }
      
      public function onExecFinish(id:int = 0) : void
      {
         dispatchEventWith("modelWasUpdated");
      }
      
      public function getTutorialByKind(kind:String) : Object
      {
         var i:int = 0;
         while(i < _tutorials.length)
         {
            if(_tutorials[i].kind == kind)
            {
               return _tutorials[i];
            }
            i++;
         }
         return null;
      }
      
      public function getStatusByKind(kind:String) : Number
      {
         var i:int = 0;
         while(i < _tutorials.length)
         {
            if(_tutorials[i].kind == kind)
            {
               return _tutorials[i].status;
            }
            i++;
         }
         return null;
      }
      
      public function saveTutorial(tutorial:Object, data:Object) : void
      {
         var stmt:String = "UPDATE tutorials SET ";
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
         stmt += " WHERE id = " + tutorial.id;
         app.db.query(stmt);
      }
      
      public function get tutorials() : Array
      {
         return _tutorials;
      }
      
      public function set tutorials(value:Array) : void
      {
         _tutorials = value;
      }
   }
}

