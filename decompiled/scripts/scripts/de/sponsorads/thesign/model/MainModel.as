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
      
      protected function randomRange(param1:Number, param2:Number) : Number
      {
         return Math.floor(Math.random() * (param2 - param1 + 1)) + param1;
      }
   }
}

