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
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         this.pageBg = new PageBg();
         this.addChild(this.pageBg);
      }
      
      public function setHeight(height:Number) : void
      {
         currentHeight = height;
         if(pageBg != null)
         {
            pageBg.height = height;
         }
         this.height = height;
      }
      
      public function setBg(name:String = "", scaleWidth:Boolean = false, scaleHeight:Boolean = false) : void
      {
         this.pageBg.loadBg(name,scaleWidth,scaleHeight);
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

