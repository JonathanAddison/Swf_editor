package starling.core
{
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.display.Stage;
   import flash.display.Stage3D;
   import flash.display3D.Context3D;
   import flash.events.ErrorEvent;
   import flash.events.Event;
   import flash.events.KeyboardEvent;
   import flash.events.MouseEvent;
   import flash.events.TouchEvent;
   import flash.geom.Matrix;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.system.Capabilities;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.ui.Mouse;
   import flash.ui.Multitouch;
   import flash.utils.getTimer;
   import flash.utils.setTimeout;
   import starling.animation.Juggler;
   import starling.display.DisplayObject;
   import starling.display.Stage;
   import starling.events.EventDispatcher;
   import starling.events.KeyboardEvent;
   import starling.events.ResizeEvent;
   import starling.events.TouchProcessor;
   import starling.rendering.Painter;
   import starling.utils.Color;
   import starling.utils.MatrixUtil;
   import starling.utils.Pool;
   import starling.utils.RectangleUtil;
   import starling.utils.SystemUtil;
   
   public class Starling extends EventDispatcher
   {
      
      public static const VERSION:String = "2.6";
      
      private static var sCurrent:Starling;
      
      private static var sAll:Vector.<Starling> = new Vector.<Starling>(0);
      
      private var _stage:starling.display.Stage;
      
      private var _rootClass:Class;
      
      private var _root:DisplayObject;
      
      private var _juggler:Juggler;
      
      private var _painter:Painter;
      
      private var _touchProcessor:TouchProcessor;
      
      private var _antiAliasing:int;
      
      private var _frameTimestamp:Number;
      
      private var _frameID:uint;
      
      private var _leftMouseDown:Boolean;
      
      private var _statsDisplay:StatsDisplay;
      
      private var _statsDisplayAlign:Object;
      
      private var _started:Boolean;
      
      private var _rendering:Boolean;
      
      private var _supportHighResolutions:Boolean;
      
      private var _supportBrowserZoom:Boolean;
      
      private var _skipUnchangedFrames:Boolean;
      
      private var _showStats:Boolean;
      
      private var _supportsCursor:Boolean;
      
      private var _multitouchEnabled:Boolean;
      
      private var _viewPort:Rectangle;
      
      private var _previousViewPort:Rectangle;
      
      private var _clippedViewPort:Rectangle;
      
      private var _nativeStage:flash.display.Stage;
      
      private var _nativeStageEmpty:Boolean;
      
      private var _nativeOverlay:Sprite;
      
      public function Starling(rootClass:Class, stage:flash.display.Stage, viewPort:Rectangle = null, stage3D:Stage3D = null, renderMode:String = "auto", profile:Object = "auto")
      {
         var runtime:String = null;
         super();
         if(stage == null)
         {
            throw new ArgumentError("Stage must not be null");
         }
         if(viewPort == null)
         {
            viewPort = new Rectangle(0,0,stage.stageWidth,stage.stageHeight);
         }
         if(stage3D == null)
         {
            stage3D = stage.stage3Ds[0];
         }
         SystemUtil.initialize();
         sAll.push(this);
         makeCurrent();
         _rootClass = rootClass;
         _viewPort = viewPort;
         _previousViewPort = new Rectangle();
         _stage = new starling.display.Stage(viewPort.width,viewPort.height,stage.color);
         _nativeOverlay = new Sprite();
         _nativeStage = stage;
         _nativeStage.addChild(_nativeOverlay);
         _touchProcessor = new TouchProcessor(_stage);
         _touchProcessor.discardSystemGestures = !SystemUtil.isDesktop;
         _juggler = new Juggler();
         _antiAliasing = 0;
         _supportHighResolutions = false;
         _painter = new Painter(stage3D);
         _frameTimestamp = getTimer() / 1000;
         _frameID = 1;
         _supportsCursor = Mouse.supportsCursor || Capabilities.os.indexOf("Windows") == 0;
         _statsDisplayAlign = {};
         setMultitouchEnabled(Multitouch.inputMode == "touchPoint",true);
         nativeOverlayBlocksTouches = true;
         stage.scaleMode = "noScale";
         stage.align = "TL";
         stage.addEventListener("enterFrame",onEnterFrame,false,0,true);
         stage.addEventListener("keyDown",onKey,false,0,true);
         stage.addEventListener("keyUp",onKey,false,0,true);
         stage.addEventListener("resize",onResize,false,0,true);
         stage.addEventListener("mouseLeave",onMouseLeave,false,0,true);
         stage.addEventListener("activate",onActivate,false,0,true);
         stage3D.addEventListener("context3DCreate",onContextCreated,false,10,true);
         stage3D.addEventListener("error",onStage3DError,false,10,true);
         var runtimeVersion:int = parseInt(SystemUtil.version.split(",").shift());
         if(runtimeVersion < 19)
         {
            runtime = SystemUtil.isAIR ? "Adobe AIR" : "Flash Player";
            stopWithFatalError("Your " + runtime + " installation is outdated. " + "This software requires at least version 19.");
         }
         else if(_painter.shareContext)
         {
            setTimeout(initialize,1);
         }
         else
         {
            _painter.requestContext3D(renderMode,profile);
         }
      }
      
      public static function get current() : Starling
      {
         return sCurrent;
      }
      
      public static function get all() : Vector.<Starling>
      {
         return sAll;
      }
      
      public static function get context() : Context3D
      {
         return sCurrent ? sCurrent.context : null;
      }
      
      public static function get juggler() : Juggler
      {
         return sCurrent ? sCurrent._juggler : null;
      }
      
      public static function get painter() : Painter
      {
         return sCurrent ? sCurrent._painter : null;
      }
      
      public static function get contentScaleFactor() : Number
      {
         return sCurrent ? sCurrent.contentScaleFactor : 1;
      }
      
      public static function get multitouchEnabled() : Boolean
      {
         var enabled:Boolean = Multitouch.inputMode == "touchPoint";
         var outOfSync:Boolean = false;
         for each(var star:Starling in sAll)
         {
            if(star._multitouchEnabled != enabled)
            {
               outOfSync = true;
            }
         }
         if(outOfSync)
         {
            trace("[Starling] Warning: multitouch settings are out of sync. Always set \'Starling.multitouchEnabled\' instead of \'Multitouch.inputMode\'.");
         }
         return enabled;
      }
      
      public static function set multitouchEnabled(value:Boolean) : void
      {
         var wasEnabled:Boolean = Multitouch.inputMode == "touchPoint";
         Multitouch.inputMode = value ? "touchPoint" : "none";
         var isEnabled:Boolean = Multitouch.inputMode == "touchPoint";
         if(wasEnabled != isEnabled)
         {
            for each(var star:Starling in sAll)
            {
               star.setMultitouchEnabled(isEnabled);
            }
         }
      }
      
      public static function get frameID() : uint
      {
         return sCurrent ? sCurrent._frameID : 0;
      }
      
      public function dispose() : void
      {
         stop(true);
         _nativeStage.removeEventListener("enterFrame",onEnterFrame,false);
         _nativeStage.removeEventListener("keyDown",onKey,false);
         _nativeStage.removeEventListener("keyUp",onKey,false);
         _nativeStage.removeEventListener("resize",onResize,false);
         _nativeStage.removeEventListener("mouseLeave",onMouseLeave,false);
         _nativeStage.removeEventListener("browserZoomChange",onBrowserZoomChange,false);
         _nativeStage.removeChild(_nativeOverlay);
         stage3D.removeEventListener("context3DCreate",onContextCreated,false);
         stage3D.removeEventListener("context3DCreate",onContextRestored,false);
         stage3D.removeEventListener("error",onStage3DError,false);
         for each(var touchEventType:String in getTouchEventTypes(_multitouchEnabled))
         {
            _nativeStage.removeEventListener(touchEventType,onTouch,false);
         }
         _touchProcessor.dispose();
         _stage.dispose();
         _painter.dispose();
         var index:int = sAll.indexOf(this);
         if(index != -1)
         {
            sAll.removeAt(index);
         }
         if(sCurrent == this)
         {
            sCurrent = null;
         }
      }
      
      private function initialize() : void
      {
         makeCurrent();
         updateViewPort(true);
         dispatchEventWith("context3DCreate",false,context);
         initializeRoot();
         _frameTimestamp = getTimer() / 1000;
      }
      
      private function initializeRoot() : void
      {
         if(_root == null && _rootClass != null)
         {
            _root = new _rootClass() as DisplayObject;
            if(_root == null)
            {
               throw new Error("Invalid root class: " + _rootClass);
            }
            _stage.addChildAt(_root,0);
            dispatchEventWith("rootCreated",false,_root);
         }
      }
      
      public function nextFrame() : void
      {
         var now:Number = getTimer() / 1000;
         var passedTime:Number = now - _frameTimestamp;
         _frameTimestamp = now;
         if(passedTime > 1)
         {
            passedTime = 1;
         }
         if(passedTime < 0)
         {
            passedTime = 1 / _nativeStage.frameRate;
         }
         advanceTime(passedTime);
         render();
      }
      
      public function advanceTime(passedTime:Number) : void
      {
         if(!contextValid)
         {
            return;
         }
         makeCurrent();
         _touchProcessor.advanceTime(passedTime);
         _stage.advanceTime(passedTime);
         _juggler.advanceTime(passedTime);
      }
      
      public function render() : void
      {
         var shareContext:Boolean = false;
         var scaleX:Number = NaN;
         var scaleY:Number = NaN;
         var stageColor:uint = 0;
         if(!contextValid)
         {
            return;
         }
         makeCurrent();
         updateViewPort();
         var doRedraw:Boolean = _stage.requiresRedraw || mustAlwaysRender;
         if(doRedraw)
         {
            dispatchEventWith("render");
            shareContext = _painter.shareContext;
            scaleX = _viewPort.width / _stage.stageWidth;
            scaleY = _viewPort.height / _stage.stageHeight;
            stageColor = _stage.color;
            _painter.nextFrame();
            _painter.pixelSize = 1 / contentScaleFactor;
            _painter.state.setProjectionMatrix(_viewPort.x < 0 ? -_viewPort.x / scaleX : 0,_viewPort.y < 0 ? -_viewPort.y / scaleY : 0,_clippedViewPort.width / scaleX,_clippedViewPort.height / scaleY,_stage.stageWidth,_stage.stageHeight,_stage.cameraPosition);
            if(!shareContext)
            {
               _painter.clear(stageColor,Color.getAlpha(stageColor));
            }
            _stage.render(_painter);
            _painter.finishFrame();
            _painter.frameID = ++_frameID;
            if(!shareContext)
            {
               _painter.present();
            }
         }
         if(_statsDisplay)
         {
            _statsDisplay.drawCount = _painter.drawCount;
            if(!doRedraw)
            {
               _statsDisplay.markFrameAsSkipped();
            }
         }
      }
      
      private function updateViewPort(forceUpdate:Boolean = false) : void
      {
         var contentScaleFactor:Number = NaN;
         if(forceUpdate || !RectangleUtil.compare(_viewPort,_previousViewPort))
         {
            _previousViewPort.setTo(_viewPort.x,_viewPort.y,_viewPort.width,_viewPort.height);
            updateClippedViewPort();
            updateStatsDisplayPosition();
            contentScaleFactor = _supportHighResolutions ? _nativeStage.contentsScaleFactor : 1;
            if(_supportBrowserZoom)
            {
               contentScaleFactor *= _nativeStage.browserZoomFactor;
            }
            _painter.configureBackBuffer(_clippedViewPort,contentScaleFactor,_antiAliasing,true,_supportBrowserZoom);
            setRequiresRedraw();
         }
      }
      
      private function updateClippedViewPort() : void
      {
         var stageBounds:Rectangle = Pool.getRectangle(0,0,_nativeStage.stageWidth,_nativeStage.stageHeight);
         _clippedViewPort = RectangleUtil.intersect(_viewPort,stageBounds,_clippedViewPort);
         if(_clippedViewPort.width < 32)
         {
            _clippedViewPort.width = 32;
         }
         if(_clippedViewPort.height < 32)
         {
            _clippedViewPort.height = 32;
         }
         Pool.putRectangle(stageBounds);
      }
      
      private function updateNativeOverlay() : void
      {
         _nativeOverlay.x = _viewPort.x;
         _nativeOverlay.y = _viewPort.y;
         _nativeOverlay.scaleX = _viewPort.width / _stage.stageWidth;
         _nativeOverlay.scaleY = _viewPort.height / _stage.stageHeight;
      }
      
      public function stopWithFatalError(message:String) : void
      {
         var background:Shape = new Shape();
         background.graphics.beginFill(0,0.8);
         background.graphics.drawRect(0,0,_stage.stageWidth,_stage.stageHeight);
         background.graphics.endFill();
         var textField:TextField = new TextField();
         var textFormat:TextFormat = new TextFormat("Verdana",14,16777215);
         textFormat.align = "center";
         textField.defaultTextFormat = textFormat;
         textField.wordWrap = true;
         textField.width = _stage.stageWidth * 0.75;
         textField.autoSize = "center";
         textField.text = message;
         textField.x = (_stage.stageWidth - textField.width) / 2;
         textField.y = (_stage.stageHeight - textField.height) / 2;
         textField.background = true;
         textField.backgroundColor = 5570560;
         updateNativeOverlay();
         nativeOverlay.addChild(background);
         nativeOverlay.addChild(textField);
         stop(true);
         trace("[Starling]",message);
         dispatchEventWith("fatalError",false,message);
      }
      
      public function makeCurrent() : void
      {
         sCurrent = this;
      }
      
      public function start() : void
      {
         _started = _rendering = true;
         _frameTimestamp = getTimer() / 1000;
      }
      
      public function stop(suspendRendering:Boolean = false) : void
      {
         _started = false;
         _rendering = !suspendRendering;
      }
      
      public function setRequiresRedraw() : void
      {
         _stage.setRequiresRedraw();
      }
      
      private function onStage3DError(event:ErrorEvent) : void
      {
         var mode:String = null;
         if(event.errorID == 3702)
         {
            mode = Capabilities.playerType == "Desktop" ? "renderMode" : "wmode";
            stopWithFatalError("Context3D not available! Possible reasons: wrong " + mode + " or missing device support.");
         }
         else
         {
            stopWithFatalError("Stage3D error: " + event.text);
         }
      }
      
      private function onContextCreated(event:Event) : void
      {
         stage3D.removeEventListener("context3DCreate",onContextCreated);
         stage3D.addEventListener("context3DCreate",onContextRestored,false,10,true);
         trace("[Starling] Context ready. Display Driver:",context.driverInfo);
         initialize();
      }
      
      private function onContextRestored(event:Event) : void
      {
         trace("[Starling] Context restored.");
         updateViewPort(true);
         dispatchEventWith("context3DCreate",false,context);
      }
      
      private function onEnterFrame(event:Event) : void
      {
         if(!shareContext)
         {
            if(_started)
            {
               nextFrame();
            }
            else if(_rendering)
            {
               render();
            }
         }
         updateNativeOverlay();
      }
      
      private function onActivate(event:Event) : void
      {
         setTimeout(setRequiresRedraw,100);
      }
      
      private function onKey(event:flash.events.KeyboardEvent) : void
      {
         if(!_started)
         {
            return;
         }
         var keyEvent:starling.events.KeyboardEvent = new starling.events.KeyboardEvent(event.type,event.charCode,event.keyCode,event.keyLocation,event.ctrlKey,event.altKey,event.shiftKey);
         makeCurrent();
         _stage.dispatchEvent(keyEvent);
         if(keyEvent.isDefaultPrevented())
         {
            event.preventDefault();
         }
      }
      
      private function onResize(event:Event) : void
      {
         var dispatchResizeEvent:* = function():void
         {
            makeCurrent();
            removeEventListener("context3DCreate",dispatchResizeEvent);
            _stage.dispatchEvent(new ResizeEvent("resize",stageWidth,stageHeight));
         };
         var stageWidth:int = int(event.target.stageWidth);
         var stageHeight:int = int(event.target.stageHeight);
         if(contextValid)
         {
            dispatchResizeEvent();
         }
         else
         {
            addEventListener("context3DCreate",dispatchResizeEvent);
         }
      }
      
      private function onBrowserZoomChange(event:Event) : void
      {
         _painter.refreshBackBufferSize(_nativeStage.contentsScaleFactor * _nativeStage.browserZoomFactor);
      }
      
      private function onMouseLeave(event:Event) : void
      {
         _touchProcessor.enqueueMouseLeftStage();
      }
      
      private function onTouch(event:Event) : void
      {
         var globalX:Number = NaN;
         var globalY:Number = NaN;
         var touchID:int = 0;
         var phase:String = null;
         var mouseEvent:MouseEvent = null;
         var touchEvent:TouchEvent = null;
         if(!_started)
         {
            return;
         }
         var pressure:Number = 1;
         var width:Number = 1;
         var height:Number = 1;
         if(event is MouseEvent)
         {
            mouseEvent = event as MouseEvent;
            globalX = mouseEvent.stageX;
            globalY = mouseEvent.stageY;
            touchID = 0;
            if(event.type == "mouseDown")
            {
               _leftMouseDown = true;
            }
            else if(event.type == "mouseUp")
            {
               _leftMouseDown = false;
            }
         }
         else
         {
            touchEvent = event as TouchEvent;
            if(_supportsCursor && touchEvent.isPrimaryTouchPoint)
            {
               return;
            }
            globalX = touchEvent.stageX;
            globalY = touchEvent.stageY;
            touchID = touchEvent.touchPointID;
            pressure = touchEvent.pressure;
            width = touchEvent.sizeX;
            height = touchEvent.sizeY;
         }
         switch(event.type)
         {
            case "touchBegin":
               phase = "began";
               break;
            case "touchMove":
               phase = "moved";
               break;
            case "touchEnd":
               phase = "ended";
               break;
            case "mouseDown":
               phase = "began";
               break;
            case "mouseUp":
               phase = "ended";
               break;
            case "mouseMove":
               phase = _leftMouseDown ? "moved" : "hover";
         }
         globalX = _stage.stageWidth * (globalX - _viewPort.x) / _viewPort.width;
         globalY = _stage.stageHeight * (globalY - _viewPort.y) / _viewPort.height;
         _touchProcessor.enqueue(touchID,phase,globalX,globalY,pressure,width,height);
         if(event.type == "mouseUp" && _supportsCursor)
         {
            _touchProcessor.enqueue(touchID,"hover",globalX,globalY);
         }
      }
      
      private function hitTestNativeOverlay(localX:Number, localY:Number) : Boolean
      {
         var globalPos:Point = null;
         var matrix:Matrix = null;
         var result:Boolean = false;
         if(_nativeOverlay.numChildren)
         {
            globalPos = Pool.getPoint();
            matrix = Pool.getMatrix(_nativeOverlay.scaleX,0,0,_nativeOverlay.scaleY,_nativeOverlay.x,_nativeOverlay.y);
            MatrixUtil.transformCoords(matrix,localX,localY,globalPos);
            result = _nativeOverlay.hitTestPoint(globalPos.x,globalPos.y,true);
            Pool.putPoint(globalPos);
            Pool.putMatrix(matrix);
            return result;
         }
         return false;
      }
      
      private function setMultitouchEnabled(value:Boolean, forceUpdate:Boolean = false) : void
      {
         var oldEventTypes:Array = null;
         var newEventTypes:Array = null;
         if(forceUpdate || value != _multitouchEnabled)
         {
            oldEventTypes = getTouchEventTypes(_multitouchEnabled);
            newEventTypes = getTouchEventTypes(value);
            for each(var oldEventType:String in oldEventTypes)
            {
               _nativeStage.removeEventListener(oldEventType,onTouch);
            }
            for each(var newEventType:String in newEventTypes)
            {
               _nativeStage.addEventListener(newEventType,onTouch,false,0,true);
            }
            _touchProcessor.cancelTouches();
            _multitouchEnabled = value;
         }
      }
      
      private function getTouchEventTypes(multitouchEnabled:Boolean) : Array
      {
         var types:Array = [];
         if(multitouchEnabled)
         {
            types.push("touchBegin","touchMove","touchEnd");
         }
         if(!multitouchEnabled || _supportsCursor)
         {
            types.push("mouseDown","mouseMove","mouseUp");
         }
         return types;
      }
      
      private function get mustAlwaysRender() : Boolean
      {
         var nativeStageEmpty:Boolean = false;
         var mustAlwaysRender:Boolean = false;
         if(!_skipUnchangedFrames || _painter.shareContext)
         {
            return true;
         }
         if(SystemUtil.isDesktop && profile != "baselineConstrained")
         {
            return false;
         }
         nativeStageEmpty = Boolean(isNativeDisplayObjectEmpty(_nativeStage));
         mustAlwaysRender = !nativeStageEmpty || !_nativeStageEmpty;
         _nativeStageEmpty = nativeStageEmpty;
         return mustAlwaysRender;
      }
      
      public function get isStarted() : Boolean
      {
         return _started;
      }
      
      public function get juggler() : Juggler
      {
         return _juggler;
      }
      
      public function get painter() : Painter
      {
         return _painter;
      }
      
      public function get context() : Context3D
      {
         return _painter.context;
      }
      
      public function get simulateMultitouch() : Boolean
      {
         return _touchProcessor.simulateMultitouch;
      }
      
      public function set simulateMultitouch(value:Boolean) : void
      {
         _touchProcessor.simulateMultitouch = value;
      }
      
      public function get enableErrorChecking() : Boolean
      {
         return _painter.enableErrorChecking;
      }
      
      public function set enableErrorChecking(value:Boolean) : void
      {
         _painter.enableErrorChecking = value;
      }
      
      public function get antiAliasing() : int
      {
         return _antiAliasing;
      }
      
      public function set antiAliasing(value:int) : void
      {
         if(_antiAliasing != value)
         {
            _antiAliasing = value;
            if(contextValid)
            {
               updateViewPort(true);
            }
         }
      }
      
      public function get viewPort() : Rectangle
      {
         return _viewPort;
      }
      
      public function set viewPort(value:Rectangle) : void
      {
         _viewPort.copyFrom(value);
      }
      
      public function get contentScaleFactor() : Number
      {
         return _viewPort.width * _painter.backBufferScaleFactor / _stage.stageWidth;
      }
      
      public function get nativeOverlay() : Sprite
      {
         return _nativeOverlay;
      }
      
      public function get nativeOverlayBlocksTouches() : Boolean
      {
         return _touchProcessor.occlusionTest != null;
      }
      
      public function set nativeOverlayBlocksTouches(value:Boolean) : void
      {
         if(value != this.nativeOverlayBlocksTouches)
         {
            _touchProcessor.occlusionTest = value ? hitTestNativeOverlay : null;
         }
      }
      
      public function get showStats() : Boolean
      {
         return _showStats;
      }
      
      public function set showStats(value:Boolean) : void
      {
         _showStats = value;
         if(value)
         {
            showStatsAt(_statsDisplayAlign.horizontal || "left",_statsDisplayAlign.vertical || "top");
         }
         else if(_statsDisplay)
         {
            _statsDisplay.removeFromParent();
         }
      }
      
      public function showStatsAt(horizontalAlign:String = "left", verticalAlign:String = "top", scale:Number = 1) : void
      {
         var onRootCreated:* = function():void
         {
            if(_showStats)
            {
               showStatsAt(horizontalAlign,verticalAlign,scale);
            }
            removeEventListener("rootCreated",onRootCreated);
         };
         _showStats = true;
         _statsDisplayAlign.horizontal = horizontalAlign;
         _statsDisplayAlign.vertical = verticalAlign;
         if(context == null)
         {
            addEventListener("rootCreated",onRootCreated);
         }
         else
         {
            if(_statsDisplay == null)
            {
               _statsDisplay = new StatsDisplay();
               _statsDisplay.touchable = false;
            }
            _stage.addChild(_statsDisplay);
            _statsDisplay.scaleX = _statsDisplay.scaleY = scale;
            updateClippedViewPort();
            updateStatsDisplayPosition();
         }
      }
      
      private function updateStatsDisplayPosition() : void
      {
         if(!_showStats || _statsDisplay == null)
         {
            return;
         }
         var horizontalAlign:String = _statsDisplayAlign.horizontal;
         var verticalAlign:String = _statsDisplayAlign.vertical;
         var scaleX:Number = _viewPort.width / _stage.stageWidth;
         var scaleY:Number = _viewPort.height / _stage.stageHeight;
         var clipping:Rectangle = Pool.getRectangle(_viewPort.x < 0 ? -_viewPort.x / scaleX : 0,_viewPort.y < 0 ? -_viewPort.y / scaleY : 0,_clippedViewPort.width / scaleX,_clippedViewPort.height / scaleY);
         if(horizontalAlign == "left")
         {
            _statsDisplay.x = clipping.x;
         }
         else if(horizontalAlign == "right")
         {
            _statsDisplay.x = clipping.right - _statsDisplay.width;
         }
         else
         {
            if(horizontalAlign != "center")
            {
               throw new ArgumentError("Invalid horizontal alignment: " + horizontalAlign);
            }
            _statsDisplay.x = (clipping.right - _statsDisplay.width) / 2;
         }
         if(verticalAlign == "top")
         {
            _statsDisplay.y = clipping.y;
         }
         else if(verticalAlign == "bottom")
         {
            _statsDisplay.y = clipping.bottom - _statsDisplay.height;
         }
         else
         {
            if(verticalAlign != "center")
            {
               throw new ArgumentError("Invalid vertical alignment: " + verticalAlign);
            }
            _statsDisplay.y = (clipping.bottom - _statsDisplay.height) / 2;
         }
         Pool.putRectangle(clipping);
      }
      
      public function get stage() : starling.display.Stage
      {
         return _stage;
      }
      
      public function get stage3D() : Stage3D
      {
         return _painter.stage3D;
      }
      
      public function get nativeStage() : flash.display.Stage
      {
         return _nativeStage;
      }
      
      public function get root() : DisplayObject
      {
         return _root;
      }
      
      public function get rootClass() : Class
      {
         return _rootClass;
      }
      
      public function set rootClass(value:Class) : void
      {
         if(_rootClass != null && _root != null)
         {
            throw new Error("Root class may not change after root has been instantiated");
         }
         if(_rootClass == null)
         {
            _rootClass = value;
            if(context)
            {
               initializeRoot();
            }
         }
      }
      
      public function get shareContext() : Boolean
      {
         return _painter.shareContext;
      }
      
      public function set shareContext(value:Boolean) : void
      {
         if(!value)
         {
            _previousViewPort.setEmpty();
         }
         _painter.shareContext = value;
      }
      
      public function get profile() : String
      {
         return _painter.profile;
      }
      
      public function get supportHighResolutions() : Boolean
      {
         return _supportHighResolutions;
      }
      
      public function set supportHighResolutions(value:Boolean) : void
      {
         if(_supportHighResolutions != value)
         {
            _supportHighResolutions = value;
            if(contextValid)
            {
               updateViewPort(true);
            }
         }
      }
      
      public function get supportBrowserZoom() : Boolean
      {
         return _supportBrowserZoom;
      }
      
      public function set supportBrowserZoom(value:Boolean) : void
      {
         if(_supportBrowserZoom != value)
         {
            _supportBrowserZoom = value;
            if(contextValid)
            {
               updateViewPort(true);
            }
            if(value)
            {
               _nativeStage.addEventListener("browserZoomChange",onBrowserZoomChange,false,0,true);
            }
            else
            {
               _nativeStage.removeEventListener("browserZoomChange",onBrowserZoomChange,false);
            }
         }
      }
      
      public function get skipUnchangedFrames() : Boolean
      {
         return _skipUnchangedFrames;
      }
      
      public function set skipUnchangedFrames(value:Boolean) : void
      {
         _skipUnchangedFrames = value;
         _nativeStageEmpty = false;
      }
      
      public function get touchProcessor() : TouchProcessor
      {
         return _touchProcessor;
      }
      
      public function set touchProcessor(value:TouchProcessor) : void
      {
         if(value == null)
         {
            throw new ArgumentError("TouchProcessor must not be null");
         }
         if(value != _touchProcessor)
         {
            _touchProcessor.dispose();
            _touchProcessor = value;
         }
      }
      
      public function get discardSystemGestures() : Boolean
      {
         return _touchProcessor.discardSystemGestures;
      }
      
      public function set discardSystemGestures(value:Boolean) : void
      {
         _touchProcessor.discardSystemGestures = value;
      }
      
      public function get frameID() : uint
      {
         return _frameID;
      }
      
      public function get contextValid() : Boolean
      {
         return _painter.contextValid;
      }
   }
}

import flash.display.DisplayObject;
import flash.display.DisplayObjectContainer;

function isNativeDisplayObjectEmpty(object:DisplayObject):Boolean
{
   var container:DisplayObjectContainer = null;
   var numChildren:int = 0;
   var i:int = 0;
   if(object == null)
   {
      return true;
   }
   if(object is DisplayObjectContainer)
   {
      container = object as DisplayObjectContainer;
      numChildren = container.numChildren;
      for(i = 0; i < numChildren; )
      {
         if(!isNativeDisplayObjectEmpty(container.getChildAt(i)))
         {
            return false;
         }
         i++;
      }
      return true;
   }
   return !object.visible;
}
