package
{
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.geom.Rectangle;
   import flash.system.Capabilities;
   import starling.core.Starling;
   import starling.utils.RectangleUtil;
   
   [SWF(width="500",height="375",backgroundColor="#000000",frameRate="60")]
   public class TheSign extends Sprite
   {
      
      private var myStarling:Starling;
      
      public var config:Config;
      
      public function TheSign()
      {
         super();
         config = Config.getInstance();
         this.addEventListener("addedToStage",onAddedToStage);
         stage.addEventListener("resize",resizeStage);
      }
      
      protected function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         stage.scaleMode = "noScale";
         stage.align = "TL";
         myStarling = new Starling(App,stage,new Rectangle(0,0,config.defaultWidth,config.defaultHeight),null,"auto","auto");
         myStarling.antiAliasing = 0;
         myStarling.skipUnchangedFrames = true;
         myStarling.stage3D.addEventListener("context3DCreate",onContextCreated);
         myStarling.start();
      }
      
      protected function onContextCreated(param1:Event) : void
      {
         myStarling.stage3D.removeEventListener("context3DCreate",onContextCreated);
         myStarling.stage3D.context3D.ignoreResourceLimits = true;
         Starling.current.nativeStage.displayState = "fullScreenInteractive";
         var _loc2_:App = App.getInstance();
         loaderInfo.uncaughtErrorEvents.addEventListener("uncaughtError",_loc2_.uncaughtErrorHandler);
      }
      
      private function resizeStage(param1:Event) : void
      {
         config.deviceHeight = Capabilities.screenResolutionX;
         config.deviceWidth = Capabilities.screenResolutionY;
         config.stageWidth = stage.fullScreenWidth;
         config.stageHeight = stage.fullScreenHeight;
         if(config.stageWidth < config.defaultWidth || config.stageHeight < config.defaultHeight)
         {
            this.resizeDynamic();
         }
         else
         {
            this.resizeDynamic();
         }
      }
      
      private function resizeDynamic() : void
      {
         var _loc1_:Rectangle = null;
         try
         {
            config.resizeType = "resizeDynamic";
            config.stageWidth = stage.stageWidth;
            config.stageHeight = stage.stageHeight;
            _loc1_ = RectangleUtil.fit(new Rectangle(0,0,config.stageWidth,config.stageHeight),new Rectangle(0,0,config.stageWidth,config.stageHeight),"none");
            Starling.current.viewPort = _loc1_;
            config.scaleFactor = myStarling.contentScaleFactor;
            config.stageScaleOriginalX = config.stageWidth / config.defaultWidth;
            config.stageScaleOriginalY = config.stageHeight / config.defaultHeight;
            config.stageScaleX = config.stageScaleOriginalX;
            config.aspectratio = config.stageHeight / config.stageWidth;
            if(config.aspectratio <= config.RATIO_THESHOLD)
            {
               config.stageScaleY = config.stageScaleOriginalY;
            }
            else
            {
               config.stageScaleY = config.stageScaleX;
            }
            myStarling.stage.stageWidth = myStarling.viewPort.width;
            myStarling.stage.stageHeight = myStarling.viewPort.height;
         }
         catch(TypeError:*)
         {
         }
      }
      
      private function resizeStatic() : void
      {
         var _loc1_:Rectangle = null;
         try
         {
            config.resizeType = "resizeStatic";
            _loc1_ = new Rectangle();
            if(Capabilities.os.indexOf("iPad") >= 0)
            {
               _loc1_ = RectangleUtil.fit(new Rectangle(0,0,640,1136),new Rectangle(0,0,stage.stageWidth,stage.stageWidth),"showAll");
            }
            else
            {
               _loc1_.width = stage.stageWidth;
               _loc1_.height = stage.stageHeight;
            }
            Starling.current.viewPort = _loc1_;
            myStarling.stage.stageWidth = myStarling.viewPort.width;
            myStarling.stage.stageHeight = myStarling.viewPort.height;
            config.stageWidth = config.defaultWidth;
            config.stageHeight = config.defaultHeight;
            config.stageScaleX = 1;
            config.stageScaleY = 1;
         }
         catch(TypeError:*)
         {
         }
      }
   }
}

