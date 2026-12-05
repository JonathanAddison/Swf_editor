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
      
      public function init(data:Array) : void
      {
         this.phonecalls = data;
         dispatchEventWith("modelWasInitiated");
      }
      
      private function loadPhonecalls() : void
      {
         app.db.query("SELECT * FROM phonecalls",loadPhonecallsFinished);
      }
      
      private function loadPhonecallsFinished(data:Array) : void
      {
         this.phonecalls = data;
      }
      
      public function getCurrentPhonecall() : Object
      {
         if(this.phonecalls == null || this.phonecalls.length == 0)
         {
            return null;
         }
         return this.phonecalls[0];
      }
      
      public function setCurrentPhonecall(nodePayload:Object) : void
      {
         var stmts:Array = [];
         stmts.push("DELETE FROM phonecalls");
         stmts.push("INSERT INTO phonecalls (filename, text_id, has_clicked) VALUES (\'" + nodePayload["filename"] + "\', \'" + nodePayload["text_id"] + "\', 0)");
         app.db.transaction(stmts,setCurrentPhonecallFinish);
      }
      
      private function setCurrentPhonecallFinish(success:Boolean = true) : void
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
      
      private function setClickedFinished(v:Number = 0) : void
      {
      }
   }
}

