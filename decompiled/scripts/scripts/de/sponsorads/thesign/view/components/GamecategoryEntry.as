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
      
      public function GamecategoryEntry(category:Object)
      {
         super();
         this.category = category;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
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
      
      private function touchHandler(evt:TouchEvent) : void
      {
         var touch:Touch = evt.getTouch(this);
         if(touch != null)
         {
            if(touch.phase != "hover")
            {
               if(touch.phase == "ended")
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
      
      private function onRemovedFromStage(event:Event) : void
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

