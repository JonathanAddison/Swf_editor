package de.sponsorads.thesign.model
{
   public final class PhonecallsModel extends MainModel
   {
      
      public static const UPDATE:String = "modelWasUpdated";
      
      public static const INIT:String = "modelWasInitiated";
      
      private var phonecalls:Array;
      
      public function PhonecallsModel()
      {
         super();
         app.db.query("SELECT * FROM phonecalls",init);
      }
      
      public function init(param1:Array) : void
      {
         this.phonecalls = param1;
         dispatchEventWith("modelWasInitiated");
      }
      
      private function loadPhonecalls() : void
      {
         app.db.query("SELECT * FROM phonecalls",loadPhonecallsFinished);
      }
      
      private function loadPhonecallsFinished(param1:Array) : void
      {
         this.phonecalls = param1;
      }
      
      public function getCurrentPhonecall() : Object
      {
         if(this.phonecalls == null || this.phonecalls.length == 0)
         {
            return null;
         }
         return this.phonecalls[0];
      }
      
      public function setCurrentPhonecall(param1:Object) : void
      {
         var _loc2_:Array = [];
         _loc2_.push("DELETE FROM phonecalls");
         _loc2_.push("INSERT INTO phonecalls (filename, text_id, has_clicked) VALUES (\'" + param1["filename"] + "\', \'" + param1["text_id"] + "\', 0)");
         app.db.transaction(_loc2_,setCurrentPhonecallFinish);
      }
      
      private function setCurrentPhonecallFinish(param1:Boolean = true) : void
      {
         this.loadPhonecalls();
      }
      
      public function setClicked() : void
      {
         if(this.phonecalls == null || this.phonecalls.length == 0)
         {
            return;
         }
         this.phonecalls[0].has_clicked = 1;
         app.db.exec("UPDATE phonecalls SET has_clicked = 1",setClickedFinished);
      }
      
      private function setClickedFinished(param1:Number = 0) : void
      {
      }
   }
}

