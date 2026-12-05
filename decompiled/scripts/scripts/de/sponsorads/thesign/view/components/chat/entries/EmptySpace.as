package de.sponsorads.thesign.view.components.chat.entries
{
   import starling.display.Image;
   import starling.events.Event;
   
   public class EmptySpace extends ChatEntry implements IChatEntry
   {
      
      private var _status:String;
      
      private var _inactiveEntry:Boolean = false;
      
      private var _width:Number;
      
      private var _height:Number;
      
      public var bg:Image;
      
      public function EmptySpace(w:Number = 1, h:Number = 80)
      {
         super();
         this._type = "emptyspace";
         this._width = w;
         this._height = h;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         bg = app.assets.getTextureAsImage("bg_chat");
         bg.width = this._width;
         bg.height = this._height;
         bg.x = 0;
         bg.y = 0;
         this.addChild(bg);
         this.touchable = false;
         this.hide();
      }
      
      public function show() : void
      {
         this.status = "listEntryIsVisible";
      }
      
      public function hide() : void
      {
         this.status = "listEntryIsHidden";
         this.alpha = 0;
         this.touchable = false;
         this.visible = false;
      }
      
      private function hideFinished() : void
      {
         this.visible = false;
      }
      
      public function updateTime(day:int) : void
      {
      }
      
      public function get status() : String
      {
         return this._status;
      }
      
      public function set status(value:String) : void
      {
         this._status = value;
      }
      
      public function get inactiveEntry() : Boolean
      {
         return this._inactiveEntry;
      }
      
      public function set inactiveEntry(value:Boolean) : void
      {
         this._inactiveEntry = value;
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
      
      public function refreshContent() : void
      {
      }
   }
}

