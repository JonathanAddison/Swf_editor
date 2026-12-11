package de.sponsorads.thesign.view
{
   import flash.system.System;
   import starling.display.Sprite;
   
   public class MainView extends Sprite
   {
      
      public var app:App;
      
      public function MainView()
      {
         super();
         app = App.getInstance();
      }
      
      protected function randomRange(param1:Number, param2:Number) : Number
      {
         return Math.floor(Math.random() * (param2 - param1 + 1)) + param1;
      }
      
      override public function dispose() : void
      {
         super.dispose();
         System.pauseForGCIfCollectionImminent(0);
         System.gc();
      }
   }
}

