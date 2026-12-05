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
      
      public function ChatDescription(chatType:Object)
      {
         super();
         this._type = "description";
         this.chatType = chatType;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         var myGender:String = "";
         var variable:Object = app.variablesModel.getVariableByName("geschlecht");
         if(variable != null)
         {
            myGender = variable.value;
         }
         var descText:String = app.langModel.getLang(chatType.description + "_" + myGender,true);
         if(!descText || descText == "")
         {
            descText = app.langModel.getLang(chatType.description);
         }
         desc_label = new Label();
         desc_label.x = 65 * app.config.stageScaleX;
         desc_label.y = 0;
         desc_label.width = app.config.stageWidth * 0.8;
         desc_label.text = descText;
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
      
      private function onRemovedFromStage(event:Event) : void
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
      
      public function set status(value:String) : void
      {
      }
      
      public function get inactiveEntry() : Boolean
      {
         return false;
      }
      
      public function set inactiveEntry(value:Boolean) : void
      {
      }
      
      public function updateTime(day:int) : void
      {
      }
      
      public function refreshContent() : void
      {
      }
   }
}

