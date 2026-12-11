package de.sponsorads.thesign.view.components
{
   import com.greensock.TweenLite;
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   
   public class GamecategoryEntry extends MainView
   {
      
      public static const ENTRY_CLICKED:String = "levelEntryClicked";
      
      private var icon:Image;
      
      private var desc:Label;
      
      public var category:Object;
      
      public function GamecategoryEntry(param1:Object)
      {
         super();
         this.category = param1;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         icon = app.assets.getTextureAsImage("gamecategory_bg");
         icon.width = 106 * app.config.stageScaleY;
         icon.height = 134 * app.config.stageScaleY;
         icon.x = 0;
         icon.y = 0;
         addChild(icon);
         icon.visible = false;
         icon.touchable = false;
         desc = new Label();
         desc.width = app.config.stageWidth;
         desc.x = app.config.stageWidth * 0.5 + 3 * app.config.stageScaleY;
         desc.y = icon.height;
         desc.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",26 * app.config.stageScaleY,13544701,"center",-4);
         desc.textRendererProperties.wordWrap = false;
         desc.text = String(app.gamelevelsModel.getEarnedStarPctByCatId(category.id)) + " %";
         desc.alignPivot("center","top");
         addChild(desc);
         desc.validate();
         this.addEventListener("touch",touchHandler);
      }
      
      public function updateCategory() : void
      {
         desc.text = String(app.gamelevelsModel.getEarnedStarPctByCatId(category.id)) + " %";
      }
      
      private function touchHandler(param1:TouchEvent) : void
      {
         var _loc2_:Touch = param1.getTouch(this);
         if(_loc2_ != null)
         {
            if(_loc2_.phase != "hover")
            {
               if(_loc2_.phase == "ended")
               {
                  this.dispatchEventWith("levelEntryClicked",false,null);
               }
            }
         }
      }
      
      public function show() : void
      {
         this.visible = true;
      }
      
      public function hide() : void
      {
         this.visible = false;
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         TweenLite.killTweensOf(this);
         this.removeEventListener("touch",touchHandler);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

