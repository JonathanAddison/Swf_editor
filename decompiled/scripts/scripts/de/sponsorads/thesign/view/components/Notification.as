package de.sponsorads.thesign.view.components
{
   import com.greensock.TweenLite;
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.events.Event;
   
   public class Notification extends MainView
   {
      
      public static const SIZE_CHANGED:String = "notificationSizeChanged";
      
      private var bg:Image;
      
      private var desc:Label;
      
      public function Notification()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         bg = app.assets.getTextureAsImage("bg_clear");
         bg.width = app.config.stageWidth;
         bg.height = 32 * app.config.stageScaleY;
         bg.x = 0;
         bg.y = 0;
         bg.color = 34410;
         addChild(bg);
         desc = new Label();
         desc.width = app.config.stageWidth;
         desc.x = 0;
         desc.y = 6 * app.config.stageScaleY;
         desc.text = "";
         desc.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",24 * app.config.stageScaleY,16777215,"center",-4);
         desc.textRendererProperties.wordWrap = false;
         desc.touchable = false;
         addChild(desc);
         desc.validate();
         bg.height = desc.height + desc.y * 2;
         this.visible = false;
         this.scaleY = 0;
      }
      
      private function onSizeChanged() : void
      {
         this.dispatchEventWith("notificationSizeChanged");
      }
      
      public function show() : void
      {
         this.visible = true;
         TweenLite.killTweensOf(this);
         TweenLite.to(this,0.6,{
            "scaleY":1,
            "onUpdate":onSizeChanged
         });
      }
      
      public function hide() : void
      {
         TweenLite.killTweensOf(this);
         TweenLite.to(this,0.6,{
            "scaleY":0,
            "onUpdate":onSizeChanged,
            "onComplete":hideFinished
         });
      }
      
      private function hideFinished() : void
      {
         this.visible = false;
      }
      
      public function setText(param1:String, param2:Number = 24, param3:uint = 16777215, param4:uint = 34410) : void
      {
         bg.color = param4;
         desc.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",param2 * app.config.stageScaleY,param3,"center",-4);
         desc.text = param1;
         desc.validate();
         bg.height = desc.height + desc.y * 2;
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

