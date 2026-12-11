package de.sponsorads.thesign.view.components.chat.entries
{
   import de.sponsorads.thesign.view.MainView;
   
   public class ChatEntry extends MainView
   {
      
      public static const STATUS_SHOWN:String = "listEntryIsVisible";
      
      public static const STATUS_HIDDEN:String = "listEntryIsHidden";
      
      public static const INIT_DELAY:Number = 0;
      
      public static const TRANSITION_DELAY:Number = 0;
      
      public static const GAP_ANIMATION:Number = 150;
      
      public static const GAP_ANIMATION_SPEED:Number = 0.6;
      
      protected var _node:Object;
      
      protected var _gap:Number = 0;
      
      protected var _type:String = "default";
      
      public function ChatEntry()
      {
         super();
      }
      
      public function get node() : Object
      {
         return this._node;
      }
      
      public function set node(param1:Object) : void
      {
         this._node = param1;
      }
      
      public function get gap() : Number
      {
         return this._gap;
      }
      
      public function set gap(param1:Number) : void
      {
         this._gap = param1;
      }
      
      public function get type() : String
      {
         return this._type;
      }
   }
}

