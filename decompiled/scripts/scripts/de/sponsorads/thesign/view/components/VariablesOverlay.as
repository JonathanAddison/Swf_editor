package de.sponsorads.thesign.view.components
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Button;
   import feathers.controls.Label;
   import feathers.controls.ScrollBar;
   import feathers.controls.ScrollContainer;
   import feathers.controls.text.BitmapFontTextRenderer;
   import feathers.core.ITextRenderer;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class VariablesOverlay extends MainView
   {
      
      private var logBg:Image;
      
      private var logContainer:Sprite;
      
      private var logContent:Label;
      
      private var logBtnOpen:Button;
      
      private var logBtnClose:Button;
      
      private var scrollimage:Image;
      
      private var logScrollContainer:ScrollContainer;
      
      public function VariablesOverlay()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.prepareLogContainer();
         this.logBtnOpen.y = 350 * app.config.stageScaleY;
      }
      
      private function prepareLogContainer() : void
      {
         logContainer = new Sprite();
         logContainer.x = 0;
         logContainer.y = 0;
         addChild(logContainer);
         logBg = app.assets.getTextureAsImage("trans2");
         logBg.width = app.config.stageWidth;
         logBg.height = app.config.stageHeight;
         logBg.x = 0;
         logBg.y = 0;
         logContainer.addChild(logBg);
         logBtnOpen = new Button();
         logBtnOpen.width = 100 * app.config.stageScaleY;
         logBtnOpen.height = 50 * app.config.stageScaleY;
         logBtnOpen.x = app.config.stageWidth - logBtnOpen.width;
         logBtnOpen.y = app.config.stageHeight - logBtnOpen.height - 100 * app.config.stageScaleY;
         logBtnOpen.name = "3";
         logBtnOpen.defaultSkin = app.assets.getTextureAsImage("trans2");
         logBtnOpen.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",22 * app.config.stageScaleY,16777215,"center");
         logBtnOpen.defaultLabelProperties.wordWrap = false;
         logBtnOpen.label = "Vars";
         logBtnOpen.addEventListener("triggered",onLogOpen);
         addChild(logBtnOpen);
         logBtnClose = new Button();
         logBtnClose.width = 100 * app.config.stageScaleY;
         logBtnClose.height = 50 * app.config.stageScaleY;
         logBtnClose.x = app.config.stageWidth - logBtnClose.width - 10 * app.config.stageScaleY;
         logBtnClose.y = y;
         logBtnClose.name = "3";
         logBtnClose.defaultSkin = app.assets.getTextureAsImage("trans2");
         logBtnClose.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",22 * app.config.stageScaleY,16777215,"center");
         logBtnClose.defaultLabelProperties.wordWrap = false;
         logBtnClose.label = "close";
         logBtnClose.addEventListener("triggered",onLogClose);
         logContainer.addChild(logBtnClose);
         scrollimage = app.assets.getTextureAsImage("scrollbar");
         scrollimage.width = 7 * app.config.stageScaleX;
         scrollimage.height = 169 * app.config.stageScaleY;
         logScrollContainer = new ScrollContainer();
         logScrollContainer.isChildFocusEnabled = true;
         logScrollContainer.decelerationRate = 0.99;
         logScrollContainer.hasElasticEdges = true;
         logScrollContainer.minimumDragDistance = 0.34;
         logScrollContainer.minimumPageThrowVelocity = 3;
         logScrollContainer.throwElasticity = 0.05;
         logScrollContainer.x = 0;
         logScrollContainer.y = logBtnClose.height + logBtnClose.y;
         logScrollContainer.width = app.config.stageWidth - 3;
         logScrollContainer.height = app.config.stageHeight - logScrollContainer.y;
         logScrollContainer.horizontalScrollPolicy = "off";
         logScrollContainer.verticalScrollPolicy = "on";
         logScrollContainer.verticalScrollBarFactory = function():ScrollBar
         {
            var scrollBar:ScrollBar = new ScrollBar();
            scrollBar.direction = "vertical";
            scrollBar.trackLayoutMode = "single";
            scrollBar.thumbProperties.defaultSkin = scrollimage;
            scrollBar.thumbProperties.downSkin = scrollimage;
            scrollBar.thumbProperties.height = scrollimage.height;
            return scrollBar;
         };
         logContainer.addChild(logScrollContainer);
         logContent = new Label();
         logContent.width = app.config.stageWidth;
         logContent.x = 0;
         logContent.y = logBtnClose.y + logBtnClose.height + 50 * app.config.stageScaleY;
         logContent.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         logContent.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32 * app.config.stageScaleY,16777215,"left",7);
         logContent.textRendererProperties.wordWrap = true;
         logContent.text = "";
         logContent.touchable = false;
         logScrollContainer.addChild(logContent);
         this.onLogClose();
      }
      
      private function onLogOpen(evt:Event = null) : void
      {
         this.logContainer.visible = true;
         this.logBtnOpen.visible = false;
         this.updateLogContent();
      }
      
      private function onLogClose(evt:Event = null) : void
      {
         this.logContainer.visible = false;
         this.logBtnOpen.visible = true;
      }
      
      private function updateLogContent() : void
      {
         var i:Number = NaN;
         var variables:Array = app.variablesModel.variables;
         var logText:String = "";
         for(i = 0; i < variables.length; )
         {
            logText += variables[i].name + ":\n" + variables[i].value + "\n\n";
            i++;
         }
         logContent.text = logText;
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

