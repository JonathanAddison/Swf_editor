package de.sponsorads.thesign.view.components.bottommenu
{
   import com.greensock.TweenLite;
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   
   public class BottomMenuButton extends MainView
   {
      
      public static const BUTTON_CLICKED:String = "bottomButtonClicked";
      
      public static const BG_ALPHA_HOVER:Number = 0.5;
      
      public static const BG_ALPHA_NORMAL:Number = 0;
      
      private var _viewName:String;
      
      private var bg:Image;
      
      private var icon:Image;
      
      private var title:Label;
      
      private var currentBgAlpha:Number = 0;
      
      public function BottomMenuButton(param1:String = "")
      {
         super();
         this._viewName = param1;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         bg = app.assets.getTextureAsImage("bg_clear");
         bg.x = 0;
         bg.y = 0;
         bg.color = 13684944;
         bg.alpha = 0;
         addChild(bg);
         title = new Label();
         title.x = 10 * app.config.stageScaleY;
         title.y = 10;
         title.text = "";
         title.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",24 * app.config.stageScaleY,8092539,"left",-4);
         title.textRendererProperties.wordWrap = false;
         title.textRendererProperties.textFormat.align = "left";
         addChild(title);
         bg.width = width;
         bg.height = height;
         this.addEventListener("touch",touchHandler);
      }
      
      public function setTitle(param1:String = "") : void
      {
         title.text = param1;
         title.validate();
         if(title.width < 60)
         {
            title.width = 60;
         }
         icon.x = title.width * 0.5;
         bg.width = width;
         bg.height = height;
      }
      
      public function setIcon(param1:String) : void
      {
         if(icon != null && contains(icon))
         {
            removeChild(icon);
         }
         icon = app.assets.getTextureAsImage(param1);
         icon.width = 40 * app.config.stageScaleY;
         icon.height = 40 * app.config.stageScaleY;
         icon.y = 10;
         addChild(icon);
         icon.alignPivot("center","top");
         icon.x = title.width * 0.5;
         title.y = icon.height + icon.y + 10 * app.config.stageScaleY;
         bg.width = width;
         bg.height = height;
      }
      
      private function touchHandler(param1:TouchEvent) : void
      {
         var _loc2_:Touch = param1.getTouch(this);
         if(_loc2_ != null)
         {
            if(_loc2_.phase == "hover")
            {
               if(currentBgAlpha != 0.5)
               {
                  currentBgAlpha = 0.5;
                  TweenLite.killTweensOf(bg);
                  TweenLite.to(bg,0.2,{"alpha":currentBgAlpha});
               }
            }
            else if(_loc2_.phase == "ended")
            {
               if(currentBgAlpha != 0)
               {
                  currentBgAlpha = 0;
                  TweenLite.killTweensOf(bg);
                  TweenLite.to(bg,0.2,{"alpha":currentBgAlpha});
               }
               this.dispatchEventWith("bottomButtonClicked");
            }
         }
         else if(currentBgAlpha != 0)
         {
            currentBgAlpha = 0;
            TweenLite.killTweensOf(bg);
            TweenLite.to(bg,0.2,{"alpha":currentBgAlpha});
         }
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
      
      public function get viewName() : String
      {
         return _viewName;
      }
   }
}

