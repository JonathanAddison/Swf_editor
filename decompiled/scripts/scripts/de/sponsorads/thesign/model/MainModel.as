package de.sponsorads.thesign.model
{
   import starling.events.EventDispatcher;
   import utils.connection.external.Network;
   
   public class MainModel extends EventDispatcher
   {
      
      public var con:Network;
      
      public var app:App;
      
      public function MainModel()
      {
         super();
         con = Network.getInstance();
         app = App.getInstance();
      }
      
      protected function randomRange(minNum:Number, maxNum:Number) : Number
      {
         return Math.floor(Math.random() * (maxNum - minNum + 1)) + minNum;
      }
   }
}

