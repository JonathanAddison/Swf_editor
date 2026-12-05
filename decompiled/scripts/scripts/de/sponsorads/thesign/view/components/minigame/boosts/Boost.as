package de.sponsorads.thesign.view.components.minigame.boosts
{
   import de.sponsorads.thesign.view.MainView;
   
   public class Boost extends MainView
   {
      
      public var type:String = "boost";
      
      public var isActivated:Boolean = false;
      
      public function Boost()
      {
         super();
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

