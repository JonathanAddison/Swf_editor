package de.sponsorads.thesign.view.components.chat.entries
{
   public interface IChatEntry
   {
      
      function show() : void;
      
      function hide() : void;
      
      function dispose() : void;
      
      function get status() : String;
      
      function set status(param1:String) : void;
      
      function get inactiveEntry() : Boolean;
      
      function set inactiveEntry(param1:Boolean) : void;
      
      function get gap() : Number;
      
      function set gap(param1:Number) : void;
      
      function get node() : Object;
      
      function set node(param1:Object) : void;
      
      function refreshContent() : void;
      
      function updateTime(param1:int) : void;
   }
}

