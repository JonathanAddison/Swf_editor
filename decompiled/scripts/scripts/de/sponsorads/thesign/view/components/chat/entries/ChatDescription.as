package de.sponsorads.thesign.view.components.chat.entries
{
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import starling.events.Event;
   
   public class ChatDescription extends ChatEntry implements IChatEntry
   {
      
      private var chatType:Object;
      
      private var desc_label:Label;
      
      private var emptySpace:EmptySpace;
      
      public function ChatDescription(param1:Object)
      {
         super();
         this._type = "description";
         this.chatType = param1;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         var _loc2_:String = "";
         var _loc3_:Object = app.variablesModel.getVariableByName("geschlecht");
         if(_loc3_ != null)
         {
            _loc2_ = _loc3_.value;
         }
         var _loc4_:String = app.langModel.getLang(chatType.description + "_" + _loc2_,true);
         if(!_loc4_ || _loc4_ == "")
         {
            _loc4_ = app.langModel.getLang(chatType.description);
         }
         desc_label = new Label();
         desc_label.x = 65 * app.config.stageScaleX;
         desc_label.y = 0;
         desc_label.width = app.config.stageWidth * 0.8;
         desc_label.text = _loc4_;
         desc_label.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",28 * app.config.stageScaleY,11200222,"center",3);
         desc_label.textRendererProperties.wordWrap = true;
         desc_label.alignPivot("left","top");
         addChild(desc_label);
         desc_label.validate();
         this.emptySpace = new EmptySpace(1,10);
         this.emptySpace.y = desc_label.y + desc_label.height;
         addChild(this.emptySpace);
         this.touchable = false;
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
      
      public function show() : void
      {
      }
      
      public function hide() : void
      {
      }
      
      public function get status() : String
      {
         return "";
      }
      
      public function set status(param1:String) : void
      {
      }
      
      public function get inactiveEntry() : Boolean
      {
         return false;
      }
      
      public function set inactiveEntry(param1:Boolean) : void
      {
      }
      
      public function updateTime(param1:int) : void
      {
      }
      
      public function refreshContent() : void
      {
      }
   }
}

