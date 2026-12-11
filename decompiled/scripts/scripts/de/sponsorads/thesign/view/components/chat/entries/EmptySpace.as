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
      
      public function EmptySpace(param1:Number = 1, param2:Number = 80)
      {
         super();
         this._type = "emptyspace";
         this._width = param1;
         this._height = param2;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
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
      
      public function updateTime(param1:int) : void
      {
      }
      
      public function get status() : String
      {
         return this._status;
      }
      
      public function set status(param1:String) : void
      {
         this._status = param1;
      }
      
      public function get inactiveEntry() : Boolean
      {
         return this._inactiveEntry;
      }
      
      public function set inactiveEntry(param1:Boolean) : void
      {
         this._inactiveEntry = param1;
      }
      
      private function onRemovedFromStage(param1:Event) : void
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

