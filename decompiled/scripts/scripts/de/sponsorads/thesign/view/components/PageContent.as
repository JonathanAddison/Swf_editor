package de.sponsorads.thesign.view.components
{
   import de.sponsorads.thesign.view.MainView;
   import starling.events.Event;
   
   public class PageContent extends MainView
   {
      
      public var pageBg:PageBg;
      
      private var currentHeight:Number = 0;
      
      public function PageContent()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         this.pageBg = new PageBg();
         this.addChild(this.pageBg);
      }
      
      public function setHeight(param1:Number) : void
      {
         currentHeight = param1;
         if(pageBg != null)
         {
            pageBg.height = param1;
         }
         this.height = param1;
      }
      
      public function setBg(param1:String = "", param2:Boolean = false, param3:Boolean = false) : void
      {
         this.pageBg.loadBg(param1,param2,param3);
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

