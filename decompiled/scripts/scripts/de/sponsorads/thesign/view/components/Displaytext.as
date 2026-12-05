package de.sponsorads.thesign.view.components
{
   import com.greensock.TweenMax;
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Button;
   import feathers.controls.Label;
   import feathers.controls.ScrollBar;
   import feathers.controls.ScrollContainer;
   import feathers.controls.text.BitmapFontTextRenderer;
   import feathers.core.ITextRenderer;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.events.Event;
   
   public class Displaytext extends MainView
   {
      
      private var node:Object;
      
      private var closeBtn:Button;
      
      private var textLabel:Label;
      
      private var trans:Image;
      
      private var scrollimage:Image;
      
      private var scrollContainer:ScrollContainer;
      
      public function Displaytext(node:Object)
      {
         super();
         this.node = node;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         var fontSize:Number;
         this.removeEventListener("addedToStage",onAddedToStage);
         trans = app.assets.getTextureAsImage("trans");
         trans.width = app.config.stageWidth;
         trans.height = app.config.stageHeight;
         trans.x = 0;
         trans.y = 0;
         trans.visible = true;
         trans.alpha = 0.8;
         addChild(trans);
         scrollimage = app.assets.getTextureAsImage("scrollbar");
         scrollimage.width = 7 * app.config.stageScaleX;
         scrollimage.height = 169 * app.config.stageScaleY;
         scrollContainer = new ScrollContainer();
         scrollContainer.isChildFocusEnabled = true;
         scrollContainer.decelerationRate = 0.99;
         scrollContainer.hasElasticEdges = true;
         scrollContainer.minimumDragDistance = 0.34;
         scrollContainer.minimumPageThrowVelocity = 3;
         scrollContainer.throwElasticity = 0.05;
         scrollContainer.width = app.config.stageWidth;
         scrollContainer.height = app.config.stageHeight;
         scrollContainer.x = 0;
         scrollContainer.y = 0;
         scrollContainer.horizontalScrollPolicy = "off";
         scrollContainer.verticalScrollPolicy = "on";
         scrollContainer.verticalScrollBarFactory = function():ScrollBar
         {
            var scrollBar:ScrollBar = new ScrollBar();
            scrollBar.direction = "vertical";
            scrollBar.trackLayoutMode = "single";
            scrollBar.thumbProperties.defaultSkin = scrollimage;
            scrollBar.thumbProperties.downSkin = scrollimage;
            scrollBar.thumbProperties.height = scrollimage.height;
            return scrollBar;
         };
         addChild(scrollContainer);
         fontSize = node.nodePayload.fontsize * app.config.stageScaleY;
         textLabel = new Label();
         textLabel.width = trans.width - 40 * app.config.stageScaleY;
         textLabel.x = 20 * app.config.stageScaleY;
         textLabel.y = 100 * app.config.stageScaleY;
         textLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         textLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",fontSize,16777215,"left",4);
         textLabel.textRendererProperties.wordWrap = true;
         textLabel.text = app.langModel.getLang(node.nodePayload.text_id);
         textLabel.touchable = false;
         scrollContainer.addChild(textLabel);
         closeBtn = new Button();
         closeBtn.width = 31 * app.config.stageScaleY;
         closeBtn.height = 36 * app.config.stageScaleY;
         closeBtn.defaultSkin = app.assets.getTextureAsImage("btn_close");
         closeBtn.addEventListener("triggered",hide);
         addChild(closeBtn);
         closeBtn.alignPivot("right","top");
         closeBtn.x = app.config.stageWidth - 35 * app.config.stageScaleY;
         closeBtn.y = 35 * app.config.stageScaleY;
         this.show();
      }
      
      public function show() : void
      {
         this.visible = true;
         this.alpha = 0;
         TweenMax.fromTo(this,0.6,{"alpha":0},{"alpha":1});
      }
      
      public function hide(evt:Event = null) : void
      {
         closeBtn.removeEventListener("triggered",hide);
         TweenMax.to(this,0.3,{
            "alpha":0,
            "onComplete":hideFinished
         });
      }
      
      private function hideFinished() : void
      {
         this.visible = false;
         app.removeOverlay(this);
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

