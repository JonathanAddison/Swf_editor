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
      
      protected function randomRange(minNum:Number, maxNum:Number) : Number
      {
         return Math.floor(Math.random() * (maxNum - minNum + 1)) + minNum;
      }
      
      override public function dispose() : void
      {
         super.dispose();
         System.pauseForGCIfCollectionImminent(0);
         System.gc();
      }
   }
}

