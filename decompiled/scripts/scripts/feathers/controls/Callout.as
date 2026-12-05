package feathers.controls
{
   import feathers.core.FeathersControl;
   import feathers.core.IFeathersControl;
   import feathers.core.IMeasureDisplayObject;
   import feathers.core.IValidating;
   import feathers.core.PopUpManager;
   import feathers.skins.IStyleProvider;
   import feathers.utils.display.getDisplayObjectDepthFromStage;
   import feathers.utils.skins.resetFluidChildDimensionsForMeasurement;
   import flash.events.KeyboardEvent;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import starling.core.Starling;
   import starling.display.DisplayObject;
   import starling.display.DisplayObjectContainer;
   import starling.display.Stage;
   import starling.events.EnterFrameEvent;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   import starling.utils.Pool;
   
   public class Callout extends FeathersControl
   {
      
      public static var globalStyleProvider:IStyleProvider;
      
      public static const DIRECTION_ANY:String = "any";
      
      public static const DIRECTION_VERTICAL:String = "vertical";
      
      public static const DIRECTION_HORIZONTAL:String = "horizontal";
      
      public static const DIRECTION_UP:String = "up";
      
      public static const DIRECTION_DOWN:String = "down";
      
      public static const DIRECTION_LEFT:String = "left";
      
      public static const DIRECTION_RIGHT:String = "right";
      
      public static const ARROW_POSITION_TOP:String = "top";
      
      public static const ARROW_POSITION_RIGHT:String = "right";
      
      public static const ARROW_POSITION_BOTTOM:String = "bottom";
      
      public static const ARROW_POSITION_LEFT:String = "left";
      
      protected static const INVALIDATION_FLAG_ORIGIN:String = "origin";
      
      protected static const FUZZY_CONTENT_DIMENSIONS_PADDING:Number = 0.000001;
      
      public static var stagePaddingTop:Number = 0;
      
      public static var stagePaddingRight:Number = 0;
      
      public static var stagePaddingBottom:Number = 0;
      
      public static var stagePaddingLeft:Number = 0;
      
      public static const DEFAULT_POSITIONS:Vector.<String> = new <String>["bottom","top","right","left"];
      
      public static var calloutFactory:Function = defaultCalloutFactory;
      
      public static var calloutOverlayFactory:Function = PopUpManager.defaultOverlayFactory;
      
      public var closeOnTouchBeganOutside:Boolean = false;
      
      public var closeOnTouchEndedOutside:Boolean = false;
      
      public var closeOnKeys:Vector.<uint>;
      
      public var disposeOnSelfClose:Boolean = true;
      
      public var disposeContent:Boolean = true;
      
      protected var _isReadyToClose:Boolean = false;
      
      protected var _explicitContentWidth:Number;
      
      protected var _explicitContentHeight:Number;
      
      protected var _explicitContentMinWidth:Number;
      
      protected var _explicitContentMinHeight:Number;
      
      protected var _explicitContentMaxWidth:Number;
      
      protected var _explicitContentMaxHeight:Number;
      
      protected var _explicitBackgroundSkinWidth:Number;
      
      protected var _explicitBackgroundSkinHeight:Number;
      
      protected var _explicitBackgroundSkinMinWidth:Number;
      
      protected var _explicitBackgroundSkinMinHeight:Number;
      
      protected var _explicitBackgroundSkinMaxWidth:Number;
      
      protected var _explicitBackgroundSkinMaxHeight:Number;
      
      protected var _content:DisplayObject;
      
      protected var _origin:DisplayObject;
      
      protected var _supportedDirections:String = null;
      
      protected var _supportedPositions:Vector.<String> = null;
      
      protected var _horizontalAlign:String = "center";
      
      protected var _verticalAlign:String = "middle";
      
      protected var _paddingTop:Number = 0;
      
      protected var _paddingRight:Number = 0;
      
      protected var _paddingBottom:Number = 0;
      
      protected var _paddingLeft:Number = 0;
      
      protected var _arrowPosition:String = "top";
      
      protected var _backgroundSkin:DisplayObject;
      
      protected var currentArrowSkin:DisplayObject;
      
      protected var _topArrowSkin:DisplayObject;
      
      protected var _rightArrowSkin:DisplayObject;
      
      protected var _bottomArrowSkin:DisplayObject;
      
      protected var _leftArrowSkin:DisplayObject;
      
      protected var _originGap:Number = 0;
      
      protected var _topArrowGap:Number = 0;
      
      protected var _bottomArrowGap:Number = 0;
      
      protected var _rightArrowGap:Number = 0;
      
      protected var _leftArrowGap:Number = 0;
      
      protected var _arrowOffset:Number = 0;
      
      protected var _lastGlobalBoundsOfOrigin:Rectangle;
      
      protected var _ignoreContentResize:Boolean = false;
      
      public function Callout()
      {
         super();
         this.addEventListener("addedToStage",callout_addedToStageHandler);
      }
      
      public static function get stagePadding() : Number
      {
         return Callout.stagePaddingTop;
      }
      
      public static function set stagePadding(value:Number) : void
      {
         Callout.stagePaddingTop = value;
         Callout.stagePaddingRight = value;
         Callout.stagePaddingBottom = value;
         Callout.stagePaddingLeft = value;
      }
      
      public static function show(content:DisplayObject, origin:DisplayObject, supportedPositions:Object = null, isModal:Boolean = true, customCalloutFactory:Function = null, customOverlayFactory:Function = null) : Callout
      {
         if(origin.stage === null)
         {
            throw new ArgumentError("Callout origin must be added to the stage.");
         }
         var factory:Function = customCalloutFactory;
         if(factory === null)
         {
            factory = calloutFactory;
            if(factory === null)
            {
               factory = defaultCalloutFactory;
            }
         }
         var callout:Callout = Callout(factory());
         callout.content = content;
         if(supportedPositions is String)
         {
            callout._supportedDirections = supportedPositions as String;
            callout.supportedPositions = getSupportedPositionsFromDirections(callout._supportedDirections);
         }
         else
         {
            callout.supportedPositions = supportedPositions as Vector.<String>;
         }
         callout.origin = origin;
         factory = customOverlayFactory;
         if(factory === null)
         {
            factory = calloutOverlayFactory;
            if(factory === null)
            {
               factory = PopUpManager.defaultOverlayFactory;
            }
         }
         PopUpManager.addPopUp(callout,isModal,false,factory);
         return callout;
      }
      
      public static function defaultCalloutFactory() : Callout
      {
         var callout:Callout = new Callout();
         callout.closeOnTouchBeganOutside = true;
         callout.closeOnTouchEndedOutside = true;
         callout.closeOnKeys = new <uint>[16777238,27];
         return callout;
      }
      
      protected static function positionBelowOrigin(callout:Callout, globalOrigin:Rectangle) : void
      {
         var stage:Stage = null;
         var maxXPosition:Number = NaN;
         callout.measureWithArrowPosition("top");
         var idealXPosition:Number = globalOrigin.x;
         if(callout._horizontalAlign === "center")
         {
            idealXPosition += Math.round((globalOrigin.width - callout.width) / 2);
         }
         else if(callout._horizontalAlign === "right")
         {
            idealXPosition += globalOrigin.width - callout.width;
         }
         var xPosition:Number = idealXPosition;
         if(stagePaddingLeft > xPosition)
         {
            xPosition = stagePaddingLeft;
         }
         else
         {
            stage = callout.stage !== null ? callout.stage : Starling.current.stage;
            maxXPosition = stage.stageWidth - callout.width - stagePaddingRight;
            if(maxXPosition < xPosition)
            {
               xPosition = maxXPosition;
            }
         }
         var point:Point = Pool.getPoint(xPosition,globalOrigin.y + globalOrigin.height);
         callout.parent.globalToLocal(point,point);
         callout.x = point.x;
         callout.y = point.y + callout._originGap;
         Pool.putPoint(point);
         if(callout._isValidating)
         {
            callout._arrowOffset = idealXPosition - xPosition;
            callout._arrowPosition = "top";
         }
         else
         {
            callout.arrowOffset = idealXPosition - xPosition;
            callout.arrowPosition = "top";
         }
      }
      
      protected static function positionAboveOrigin(callout:Callout, globalOrigin:Rectangle) : void
      {
         var stage:Stage = null;
         var maxXPosition:Number = NaN;
         callout.measureWithArrowPosition("bottom");
         var idealXPosition:Number = globalOrigin.x;
         if(callout._horizontalAlign === "center")
         {
            idealXPosition += Math.round((globalOrigin.width - callout.width) / 2);
         }
         else if(callout._horizontalAlign === "right")
         {
            idealXPosition += globalOrigin.width - callout.width;
         }
         var xPosition:Number = idealXPosition;
         if(stagePaddingLeft > xPosition)
         {
            xPosition = stagePaddingLeft;
         }
         else
         {
            stage = callout.stage !== null ? callout.stage : Starling.current.stage;
            maxXPosition = stage.stageWidth - callout.width - stagePaddingRight;
            if(maxXPosition < xPosition)
            {
               xPosition = maxXPosition;
            }
         }
         var point:Point = Pool.getPoint(xPosition,globalOrigin.y - callout.height);
         callout.parent.globalToLocal(point,point);
         callout.x = point.x;
         callout.y = point.y - callout._originGap;
         Pool.putPoint(point);
         if(callout._isValidating)
         {
            callout._arrowOffset = idealXPosition - xPosition;
            callout._arrowPosition = "bottom";
         }
         else
         {
            callout.arrowOffset = idealXPosition - xPosition;
            callout.arrowPosition = "bottom";
         }
      }
      
      protected static function positionToRightOfOrigin(callout:Callout, globalOrigin:Rectangle) : void
      {
         var stage:Stage = null;
         var maxYPosition:Number = NaN;
         callout.measureWithArrowPosition("left");
         var idealYPosition:Number = globalOrigin.y;
         if(callout._verticalAlign === "middle")
         {
            idealYPosition += Math.round((globalOrigin.height - callout.height) / 2);
         }
         else if(callout._verticalAlign === "bottom")
         {
            idealYPosition += globalOrigin.height - callout.height;
         }
         var yPosition:Number = idealYPosition;
         if(stagePaddingTop > yPosition)
         {
            yPosition = stagePaddingTop;
         }
         else
         {
            stage = callout.stage !== null ? callout.stage : Starling.current.stage;
            maxYPosition = stage.stageHeight - callout.height - stagePaddingBottom;
            if(maxYPosition < yPosition)
            {
               yPosition = maxYPosition;
            }
         }
         var point:Point = Pool.getPoint(globalOrigin.x + globalOrigin.width,yPosition);
         callout.parent.globalToLocal(point,point);
         callout.x = point.x + callout._originGap;
         callout.y = point.y;
         Pool.putPoint(point);
         if(callout._isValidating)
         {
            callout._arrowOffset = idealYPosition - yPosition;
            callout._arrowPosition = "left";
         }
         else
         {
            callout.arrowOffset = idealYPosition - yPosition;
            callout.arrowPosition = "left";
         }
      }
      
      protected static function positionToLeftOfOrigin(callout:Callout, globalOrigin:Rectangle) : void
      {
         var stage:Stage = null;
         var maxYPosition:Number = NaN;
         callout.measureWithArrowPosition("right");
         var idealYPosition:Number = globalOrigin.y;
         if(callout._verticalAlign === "middle")
         {
            idealYPosition += Math.round((globalOrigin.height - callout.height) / 2);
         }
         else if(callout._verticalAlign === "bottom")
         {
            idealYPosition += globalOrigin.height - callout.height;
         }
         var yPosition:Number = idealYPosition;
         if(stagePaddingTop > yPosition)
         {
            yPosition = stagePaddingTop;
         }
         else
         {
            stage = callout.stage !== null ? callout.stage : Starling.current.stage;
            maxYPosition = stage.stageHeight - callout.height - stagePaddingBottom;
            if(maxYPosition < yPosition)
            {
               yPosition = maxYPosition;
            }
         }
         var point:Point = Pool.getPoint(globalOrigin.x - callout.width,yPosition);
         callout.parent.globalToLocal(point,point);
         callout.x = point.x - callout._originGap;
         callout.y = point.y;
         Pool.putPoint(point);
         if(callout._isValidating)
         {
            callout._arrowOffset = idealYPosition - yPosition;
            callout._arrowPosition = "right";
         }
         else
         {
            callout.arrowOffset = idealYPosition - yPosition;
            callout.arrowPosition = "right";
         }
      }
      
      private static function getSupportedPositionsFromDirections(value:String) : Vector.<String>
      {
         var positions:Vector.<String> = null;
         if(value === "any")
         {
            positions = new <String>["bottom","top","right","left"];
         }
         else
         {
            switch(value)
            {
               case "horizontal":
                  positions = new <String>["right","left"];
                  break;
               case "vertical":
                  positions = new <String>["bottom","top"];
                  break;
               case "up":
                  positions = new <String>["top"];
                  break;
               case "down":
                  positions = new <String>["bottom"];
                  break;
               case "right":
                  positions = new <String>["right"];
                  break;
               case "left":
                  positions = new <String>["left"];
            }
         }
         return positions;
      }
      
      override protected function get defaultStyleProvider() : IStyleProvider
      {
         return Callout.globalStyleProvider;
      }
      
      public function get content() : DisplayObject
      {
         return this._content;
      }
      
      public function set content(value:DisplayObject) : void
      {
         var measureContent:IMeasureDisplayObject = null;
         if(this._content == value)
         {
            return;
         }
         if(this._content !== null)
         {
            if(this._content is IFeathersControl)
            {
               IFeathersControl(this._content).removeEventListener("resize",content_resizeHandler);
            }
            if(this._content.parent === this)
            {
               this._content.width = this._explicitContentWidth;
               this._content.height = this._explicitContentHeight;
               if(this._content is IMeasureDisplayObject)
               {
                  measureContent = IMeasureDisplayObject(this._content);
                  measureContent.minWidth = this._explicitContentMinWidth;
                  measureContent.minHeight = this._explicitContentMinHeight;
                  measureContent.maxWidth = this._explicitContentMaxWidth;
                  measureContent.maxHeight = this._explicitContentMaxHeight;
               }
               this._content.removeFromParent(false);
            }
         }
         this._content = value;
         if(this._content !== null)
         {
            if(this._content is IFeathersControl)
            {
               IFeathersControl(this._content).addEventListener("resize",content_resizeHandler);
            }
            this.addChild(this._content);
            if(this._content is IFeathersControl)
            {
               IFeathersControl(this._content).initializeNow();
            }
            if(this._content is IMeasureDisplayObject)
            {
               measureContent = IMeasureDisplayObject(this._content);
               this._explicitContentWidth = measureContent.explicitWidth;
               this._explicitContentHeight = measureContent.explicitHeight;
               this._explicitContentMinWidth = measureContent.explicitMinWidth;
               this._explicitContentMinHeight = measureContent.explicitMinHeight;
               this._explicitContentMaxWidth = measureContent.explicitMaxWidth;
               this._explicitContentMaxHeight = measureContent.explicitMaxHeight;
            }
            else
            {
               this._explicitContentWidth = this._content.width;
               this._explicitContentHeight = this._content.height;
               this._explicitContentMinWidth = this._explicitContentWidth;
               this._explicitContentMinHeight = this._explicitContentHeight;
               this._explicitContentMaxWidth = this._explicitContentWidth;
               this._explicitContentMaxHeight = this._explicitContentHeight;
            }
         }
         this.invalidate("size");
         this.invalidate("data");
      }
      
      public function get origin() : DisplayObject
      {
         return this._origin;
      }
      
      public function set origin(value:DisplayObject) : void
      {
         if(this._origin == value)
         {
            return;
         }
         if(value && !value.stage)
         {
            throw new ArgumentError("Callout origin must have access to the stage.");
         }
         if(this._origin)
         {
            this.removeEventListener("enterFrame",callout_enterFrameHandler);
            this._origin.removeEventListener("removedFromStage",origin_removedFromStageHandler);
         }
         this._origin = value;
         this._lastGlobalBoundsOfOrigin = null;
         if(this._origin)
         {
            this._origin.addEventListener("removedFromStage",origin_removedFromStageHandler);
            this.addEventListener("enterFrame",callout_enterFrameHandler);
         }
         this.invalidate("origin");
      }
      
      public function get supportedDirections() : String
      {
         return this._supportedDirections;
      }
      
      public function set supportedDirections(value:String) : void
      {
         this._supportedDirections = value;
         this.supportedPositions = getSupportedPositionsFromDirections(value);
      }
      
      public function get supportedPositions() : Vector.<String>
      {
         return this._supportedPositions;
      }
      
      public function set supportedPositions(value:Vector.<String>) : void
      {
         this._supportedPositions = value;
      }
      
      public function get horizontalAlign() : String
      {
         return this._horizontalAlign;
      }
      
      public function set horizontalAlign(value:String) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._horizontalAlign === value)
         {
            return;
         }
         this._horizontalAlign = value;
         this._lastGlobalBoundsOfOrigin = null;
         this.invalidate("origin");
      }
      
      public function get verticalAlign() : String
      {
         return this._verticalAlign;
      }
      
      public function set verticalAlign(value:String) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._verticalAlign === value)
         {
            return;
         }
         this._verticalAlign = value;
         this._lastGlobalBoundsOfOrigin = null;
         this.invalidate("origin");
      }
      
      public function get padding() : Number
      {
         return this._paddingTop;
      }
      
      public function set padding(value:Number) : void
      {
         this.paddingTop = value;
         this.paddingRight = value;
         this.paddingBottom = value;
         this.paddingLeft = value;
      }
      
      public function get paddingTop() : Number
      {
         return this._paddingTop;
      }
      
      public function set paddingTop(value:Number) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._paddingTop == value)
         {
            return;
         }
         this._paddingTop = value;
         this.invalidate("styles");
      }
      
      public function get paddingRight() : Number
      {
         return this._paddingRight;
      }
      
      public function set paddingRight(value:Number) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._paddingRight == value)
         {
            return;
         }
         this._paddingRight = value;
         this.invalidate("styles");
      }
      
      public function get paddingBottom() : Number
      {
         return this._paddingBottom;
      }
      
      public function set paddingBottom(value:Number) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._paddingBottom == value)
         {
            return;
         }
         this._paddingBottom = value;
         this.invalidate("styles");
      }
      
      public function get paddingLeft() : Number
      {
         return this._paddingLeft;
      }
      
      public function set paddingLeft(value:Number) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._paddingLeft == value)
         {
            return;
         }
         this._paddingLeft = value;
         this.invalidate("styles");
      }
      
      public function get arrowPosition() : String
      {
         return this._arrowPosition;
      }
      
      public function set arrowPosition(value:String) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._arrowPosition === value)
         {
            return;
         }
         this._arrowPosition = value;
         this.invalidate("styles");
      }
      
      public function get backgroundSkin() : DisplayObject
      {
         return this._backgroundSkin;
      }
      
      public function set backgroundSkin(value:DisplayObject) : void
      {
         var measureSkin:IMeasureDisplayObject = null;
         if(this.processStyleRestriction(arguments.callee))
         {
            if(value !== null)
            {
               value.dispose();
            }
            return;
         }
         if(this._backgroundSkin === value)
         {
            return;
         }
         if(this._backgroundSkin !== null && this._backgroundSkin.parent === this)
         {
            this._backgroundSkin.width = this._explicitBackgroundSkinWidth;
            this._backgroundSkin.height = this._explicitBackgroundSkinHeight;
            if(this._backgroundSkin is IMeasureDisplayObject)
            {
               measureSkin = IMeasureDisplayObject(this._backgroundSkin);
               measureSkin.minWidth = this._explicitBackgroundSkinMinWidth;
               measureSkin.minHeight = this._explicitBackgroundSkinMinHeight;
               measureSkin.maxWidth = this._explicitBackgroundSkinMaxWidth;
               measureSkin.maxHeight = this._explicitBackgroundSkinMaxHeight;
            }
            this._backgroundSkin.removeFromParent(false);
         }
         this._backgroundSkin = value;
         if(this._backgroundSkin !== null)
         {
            if(this._backgroundSkin is IFeathersControl)
            {
               IFeathersControl(this._backgroundSkin).initializeNow();
            }
            if(this._backgroundSkin is IMeasureDisplayObject)
            {
               measureSkin = IMeasureDisplayObject(this._backgroundSkin);
               this._explicitBackgroundSkinWidth = measureSkin.explicitWidth;
               this._explicitBackgroundSkinHeight = measureSkin.explicitHeight;
               this._explicitBackgroundSkinMinWidth = measureSkin.explicitMinWidth;
               this._explicitBackgroundSkinMinHeight = measureSkin.explicitMinHeight;
               this._explicitBackgroundSkinMaxWidth = measureSkin.explicitMaxWidth;
               this._explicitBackgroundSkinMaxHeight = measureSkin.explicitMaxHeight;
            }
            else
            {
               this._explicitBackgroundSkinWidth = this._backgroundSkin.width;
               this._explicitBackgroundSkinHeight = this._backgroundSkin.height;
               this._explicitBackgroundSkinMinWidth = this._explicitBackgroundSkinWidth;
               this._explicitBackgroundSkinMinHeight = this._explicitBackgroundSkinHeight;
               this._explicitBackgroundSkinMaxWidth = this._explicitBackgroundSkinWidth;
               this._explicitBackgroundSkinMaxHeight = this._explicitBackgroundSkinHeight;
            }
            this.addChildAt(this._backgroundSkin,0);
         }
         this.invalidate("styles");
      }
      
      public function get topArrowSkin() : DisplayObject
      {
         return this._topArrowSkin;
      }
      
      public function set topArrowSkin(value:DisplayObject) : void
      {
         var index:int = 0;
         if(this.processStyleRestriction(arguments.callee))
         {
            if(value !== null)
            {
               value.dispose();
            }
            return;
         }
         if(this._topArrowSkin === value)
         {
            return;
         }
         if(this._topArrowSkin !== null && this._topArrowSkin.parent === this)
         {
            this._topArrowSkin.removeFromParent(false);
         }
         this._topArrowSkin = value;
         if(this._topArrowSkin !== null)
         {
            this._topArrowSkin.visible = false;
            index = this.getChildIndex(this._content);
            if(index < 0)
            {
               this.addChild(this._topArrowSkin);
            }
            else
            {
               this.addChildAt(this._topArrowSkin,index);
            }
         }
         this.invalidate("styles");
      }
      
      public function get rightArrowSkin() : DisplayObject
      {
         return this._rightArrowSkin;
      }
      
      public function set rightArrowSkin(value:DisplayObject) : void
      {
         var index:int = 0;
         if(this.processStyleRestriction(arguments.callee))
         {
            if(value !== null)
            {
               value.dispose();
            }
            return;
         }
         if(this._rightArrowSkin === value)
         {
            return;
         }
         if(this._rightArrowSkin !== null && this._rightArrowSkin.parent === this)
         {
            this._rightArrowSkin.removeFromParent(false);
         }
         this._rightArrowSkin = value;
         if(this._rightArrowSkin !== null)
         {
            this._rightArrowSkin.visible = false;
            index = this.getChildIndex(this._content);
            if(index < 0)
            {
               this.addChild(this._rightArrowSkin);
            }
            else
            {
               this.addChildAt(this._rightArrowSkin,index);
            }
         }
         this.invalidate("styles");
      }
      
      public function get bottomArrowSkin() : DisplayObject
      {
         return this._bottomArrowSkin;
      }
      
      public function set bottomArrowSkin(value:DisplayObject) : void
      {
         var index:int = 0;
         if(this.processStyleRestriction(arguments.callee))
         {
            if(value !== null)
            {
               value.dispose();
            }
            return;
         }
         if(this._bottomArrowSkin === value)
         {
            return;
         }
         if(this._bottomArrowSkin !== null && this._bottomArrowSkin.parent === this)
         {
            this._bottomArrowSkin.removeFromParent(false);
         }
         this._bottomArrowSkin = value;
         if(this._bottomArrowSkin !== null)
         {
            this._bottomArrowSkin.visible = false;
            index = this.getChildIndex(this._content);
            if(index < 0)
            {
               this.addChild(this._bottomArrowSkin);
            }
            else
            {
               this.addChildAt(this._bottomArrowSkin,index);
            }
         }
         this.invalidate("styles");
      }
      
      public function get leftArrowSkin() : DisplayObject
      {
         return this._leftArrowSkin;
      }
      
      public function set leftArrowSkin(value:DisplayObject) : void
      {
         var index:int = 0;
         if(this.processStyleRestriction(arguments.callee))
         {
            if(value !== null)
            {
               value.dispose();
            }
            return;
         }
         if(this._leftArrowSkin === value)
         {
            return;
         }
         if(this._leftArrowSkin !== null && this._leftArrowSkin.parent === this)
         {
            this._leftArrowSkin.removeFromParent(false);
         }
         this._leftArrowSkin = value;
         if(this._leftArrowSkin !== null)
         {
            this._leftArrowSkin.visible = false;
            index = this.getChildIndex(this._content);
            if(index < 0)
            {
               this.addChild(this._leftArrowSkin);
            }
            else
            {
               this.addChildAt(this._leftArrowSkin,index);
            }
         }
         this.invalidate("styles");
      }
      
      public function get originGap() : Number
      {
         return this._originGap;
      }
      
      public function set originGap(value:Number) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._originGap == value)
         {
            return;
         }
         this._originGap = value;
         this.invalidate("styles");
      }
      
      public function get topArrowGap() : Number
      {
         return this._topArrowGap;
      }
      
      public function set topArrowGap(value:Number) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._topArrowGap == value)
         {
            return;
         }
         this._topArrowGap = value;
         this.invalidate("styles");
      }
      
      public function get bottomArrowGap() : Number
      {
         return this._bottomArrowGap;
      }
      
      public function set bottomArrowGap(value:Number) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._bottomArrowGap == value)
         {
            return;
         }
         this._bottomArrowGap = value;
         this.invalidate("styles");
      }
      
      public function get rightArrowGap() : Number
      {
         return this._rightArrowGap;
      }
      
      public function set rightArrowGap(value:Number) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._rightArrowGap == value)
         {
            return;
         }
         this._rightArrowGap = value;
         this.invalidate("styles");
      }
      
      public function get leftArrowGap() : Number
      {
         return this._leftArrowGap;
      }
      
      public function set leftArrowGap(value:Number) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._leftArrowGap == value)
         {
            return;
         }
         this._leftArrowGap = value;
         this.invalidate("styles");
      }
      
      public function get arrowOffset() : Number
      {
         return this._arrowOffset;
      }
      
      public function set arrowOffset(value:Number) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._arrowOffset == value)
         {
            return;
         }
         this._arrowOffset = value;
         this.invalidate("styles");
      }
      
      override public function dispose() : void
      {
         this.origin = null;
         var savedContent:DisplayObject = this._content;
         this.content = null;
         if(savedContent !== null && this.disposeContent)
         {
            savedContent.dispose();
         }
         super.dispose();
      }
      
      public function close(dispose:Boolean = false) : void
      {
         if(this.parent)
         {
            this.removeFromParent(false);
            this.dispatchEventWith("close");
         }
         if(dispose)
         {
            this.dispose();
         }
      }
      
      override protected function initialize() : void
      {
         this.addEventListener("removedFromStage",callout_removedFromStageHandler);
      }
      
      override protected function draw() : void
      {
         var dataInvalid:Boolean = this.isInvalid("data");
         var sizeInvalid:Boolean = this.isInvalid("size");
         var stateInvalid:Boolean = this.isInvalid("state");
         var stylesInvalid:Boolean = this.isInvalid("styles");
         var originInvalid:Boolean = this.isInvalid("origin");
         if(sizeInvalid)
         {
            this._lastGlobalBoundsOfOrigin = null;
            originInvalid = true;
         }
         if(originInvalid)
         {
            this.positionRelativeToOrigin();
         }
         if(stylesInvalid || stateInvalid)
         {
            this.refreshArrowSkin();
         }
         if(stateInvalid || dataInvalid)
         {
            this.refreshEnabled();
         }
         sizeInvalid = this.autoSizeIfNeeded() || sizeInvalid;
         this.layoutChildren();
      }
      
      protected function autoSizeIfNeeded() : Boolean
      {
         return this.measureWithArrowPosition(this._arrowPosition);
      }
      
      protected function measureWithArrowPosition(arrowPosition:String) : Boolean
      {
         var stageMaxWidth:Number = NaN;
         var stageMaxHeight:Number = NaN;
         var oldBackgroundWidth:Number = NaN;
         var oldBackgroundHeight:Number = NaN;
         var oldContentWidth:Number = NaN;
         var oldContentHeight:Number = NaN;
         var contentWidth:Number = NaN;
         var backgroundWidth:Number = NaN;
         var contentHeight:Number = NaN;
         var backgroundHeight:Number = NaN;
         var contentMinWidth:Number = NaN;
         var backgroundMinWidth:Number = NaN;
         var contentMinHeight:Number = NaN;
         var backgroundMinHeight:Number = NaN;
         var needsWidth:Boolean = this._explicitWidth !== this._explicitWidth;
         var needsHeight:Boolean = this._explicitHeight !== this._explicitHeight;
         var needsMinWidth:Boolean = this._explicitMinWidth !== this._explicitMinWidth;
         var needsMinHeight:Boolean = this._explicitMinHeight !== this._explicitMinHeight;
         if(!needsWidth && !needsHeight && !needsMinWidth && !needsMinHeight)
         {
            return false;
         }
         var maxWidth:Number = this._explicitMaxWidth;
         var maxHeight:Number = this._explicitMaxHeight;
         if(this.stage !== null)
         {
            stageMaxWidth = this.stage.stageWidth - stagePaddingLeft - stagePaddingRight;
            if(maxWidth > stageMaxWidth)
            {
               maxWidth = stageMaxWidth;
            }
            stageMaxHeight = this.stage.stageHeight - stagePaddingTop - stagePaddingBottom;
            if(maxHeight > stageMaxHeight)
            {
               maxHeight = stageMaxHeight;
            }
         }
         if(this._backgroundSkin !== null)
         {
            oldBackgroundWidth = this._backgroundSkin.width;
            oldBackgroundHeight = this._backgroundSkin.height;
         }
         var measureBackground:IMeasureDisplayObject = this._backgroundSkin as IMeasureDisplayObject;
         resetFluidChildDimensionsForMeasurement(this._backgroundSkin,this._explicitWidth,this._explicitHeight,this._explicitMinWidth,this._explicitMinHeight,maxWidth,maxHeight,this._explicitBackgroundSkinWidth,this._explicitBackgroundSkinHeight,this._explicitBackgroundSkinMinWidth,this._explicitBackgroundSkinMinHeight,this._explicitBackgroundSkinMaxWidth,this._explicitBackgroundSkinMaxHeight);
         if(this._backgroundSkin is IValidating)
         {
            IValidating(this._backgroundSkin).validate();
         }
         var leftOrRightArrowWidth:Number = 0;
         var leftOrRightArrowHeight:Number = 0;
         if(arrowPosition === "left" && this._leftArrowSkin !== null)
         {
            leftOrRightArrowWidth = this._leftArrowSkin.width + this._leftArrowGap + this._originGap;
            leftOrRightArrowHeight = this._leftArrowSkin.height;
         }
         else if(arrowPosition === "right" && this._rightArrowSkin !== null)
         {
            leftOrRightArrowWidth = this._rightArrowSkin.width + this._rightArrowGap + this._originGap;
            leftOrRightArrowHeight = this._rightArrowSkin.height;
         }
         var topOrBottomArrowWidth:Number = 0;
         var topOrBottomArrowHeight:Number = 0;
         if(arrowPosition === "top" && this._topArrowSkin !== null)
         {
            topOrBottomArrowWidth = this._topArrowSkin.width;
            topOrBottomArrowHeight = this._topArrowSkin.height + this._topArrowGap + this._originGap;
         }
         else if(arrowPosition === "bottom" && this._bottomArrowSkin !== null)
         {
            topOrBottomArrowWidth = this._bottomArrowSkin.width;
            topOrBottomArrowHeight = this._bottomArrowSkin.height + this._bottomArrowGap + this._originGap;
         }
         var oldIgnoreContentResize:Boolean = this._ignoreContentResize;
         this._ignoreContentResize = true;
         if(this._content !== null)
         {
            oldContentWidth = this._content.width;
            oldContentHeight = this._content.height;
         }
         var measureContent:IMeasureDisplayObject = this._content as IMeasureDisplayObject;
         resetFluidChildDimensionsForMeasurement(this._content,this._explicitWidth - leftOrRightArrowWidth - this._paddingLeft - this._paddingRight,this._explicitHeight - topOrBottomArrowHeight - this._paddingTop - this._paddingBottom,this._explicitMinWidth - leftOrRightArrowWidth - this._paddingLeft - this._paddingRight,this._explicitMinHeight - topOrBottomArrowHeight - this._paddingTop - this._paddingBottom,maxWidth - leftOrRightArrowHeight - this._paddingLeft - this._paddingRight,maxHeight - topOrBottomArrowHeight - this._paddingTop - this._paddingBottom,this._explicitContentWidth,this._explicitContentHeight,this._explicitContentMinWidth,this._explicitContentMinHeight,this._explicitContentMaxWidth,this._explicitContentMaxHeight);
         if(this._content is IValidating)
         {
            IValidating(this._content).validate();
         }
         this._ignoreContentResize = oldIgnoreContentResize;
         var newWidth:Number = this._explicitWidth;
         if(needsWidth)
         {
            contentWidth = 0;
            if(this._content !== null)
            {
               contentWidth = this._content.width;
            }
            if(topOrBottomArrowWidth > contentWidth)
            {
               contentWidth = topOrBottomArrowWidth;
            }
            newWidth = contentWidth + this._paddingLeft + this._paddingRight;
            backgroundWidth = 0;
            if(this._backgroundSkin !== null)
            {
               backgroundWidth = this._backgroundSkin.width;
            }
            if(backgroundWidth > newWidth)
            {
               newWidth = backgroundWidth;
            }
            newWidth += leftOrRightArrowWidth;
            if(newWidth > maxWidth)
            {
               newWidth = maxWidth;
            }
         }
         var newHeight:Number = this._explicitHeight;
         if(needsHeight)
         {
            contentHeight = 0;
            if(this._content !== null)
            {
               contentHeight = this._content.height;
            }
            if(leftOrRightArrowHeight > contentWidth)
            {
               contentHeight = leftOrRightArrowHeight;
            }
            newHeight = contentHeight + this._paddingTop + this._paddingBottom;
            backgroundHeight = 0;
            if(this._backgroundSkin !== null)
            {
               backgroundHeight = this._backgroundSkin.height;
            }
            if(backgroundHeight > newHeight)
            {
               newHeight = backgroundHeight;
            }
            newHeight += topOrBottomArrowHeight;
            if(newHeight > maxHeight)
            {
               newHeight = maxHeight;
            }
         }
         var newMinWidth:Number = this._explicitMinWidth;
         if(needsMinWidth)
         {
            contentMinWidth = 0;
            if(measureContent !== null)
            {
               contentMinWidth = measureContent.minWidth;
            }
            else if(this._content !== null)
            {
               contentMinWidth = this._content.width;
            }
            if(topOrBottomArrowWidth > contentMinWidth)
            {
               contentMinWidth = topOrBottomArrowWidth;
            }
            newMinWidth = contentMinWidth + this._paddingLeft + this._paddingRight;
            backgroundMinWidth = 0;
            if(measureBackground !== null)
            {
               backgroundMinWidth = measureBackground.minWidth;
            }
            else if(this._backgroundSkin !== null)
            {
               backgroundMinWidth = this._explicitBackgroundSkinMinWidth;
            }
            if(backgroundMinWidth > newMinWidth)
            {
               newMinWidth = backgroundMinWidth;
            }
            newMinWidth += leftOrRightArrowWidth;
            if(newMinWidth > maxWidth)
            {
               newMinWidth = maxWidth;
            }
         }
         var newMinHeight:Number = this._explicitHeight;
         if(needsMinHeight)
         {
            contentMinHeight = 0;
            if(measureContent !== null)
            {
               contentMinHeight = measureContent.minHeight;
            }
            else if(this._content !== null)
            {
               contentMinHeight = this._content.height;
            }
            if(leftOrRightArrowHeight > contentMinHeight)
            {
               contentMinHeight = leftOrRightArrowHeight;
            }
            newMinHeight = contentMinHeight + this._paddingTop + this._paddingBottom;
            backgroundMinHeight = 0;
            if(measureBackground !== null)
            {
               backgroundMinHeight = measureBackground.minHeight;
            }
            else if(this._backgroundSkin !== null)
            {
               backgroundMinHeight = this._explicitBackgroundSkinMinHeight;
            }
            if(backgroundMinHeight > newMinHeight)
            {
               newMinHeight = backgroundMinHeight;
            }
            newMinHeight += topOrBottomArrowHeight;
            if(newMinHeight > maxHeight)
            {
               newMinHeight = maxHeight;
            }
         }
         if(this._backgroundSkin !== null)
         {
            this._backgroundSkin.width = oldBackgroundWidth;
            this._backgroundSkin.height = oldBackgroundHeight;
         }
         if(this._content !== null)
         {
            oldIgnoreContentResize = this._ignoreContentResize;
            this._ignoreContentResize = true;
            this._content.width = oldContentWidth;
            this._content.height = oldContentHeight;
            this._ignoreContentResize = oldIgnoreContentResize;
         }
         return this.saveMeasurements(newWidth,newHeight,newMinWidth,newMinHeight);
      }
      
      protected function refreshArrowSkin() : void
      {
         this.currentArrowSkin = null;
         if(this._arrowPosition == "bottom")
         {
            this.currentArrowSkin = this._bottomArrowSkin;
         }
         else if(this._bottomArrowSkin)
         {
            this._bottomArrowSkin.visible = false;
         }
         if(this._arrowPosition == "top")
         {
            this.currentArrowSkin = this._topArrowSkin;
         }
         else if(this._topArrowSkin)
         {
            this._topArrowSkin.visible = false;
         }
         if(this._arrowPosition == "left")
         {
            this.currentArrowSkin = this._leftArrowSkin;
         }
         else if(this._leftArrowSkin)
         {
            this._leftArrowSkin.visible = false;
         }
         if(this._arrowPosition == "right")
         {
            this.currentArrowSkin = this._rightArrowSkin;
         }
         else if(this._rightArrowSkin)
         {
            this._rightArrowSkin.visible = false;
         }
         if(this.currentArrowSkin)
         {
            this.currentArrowSkin.visible = true;
         }
      }
      
      protected function refreshEnabled() : void
      {
         if(this._content is IFeathersControl)
         {
            IFeathersControl(this._content).isEnabled = this._isEnabled;
         }
      }
      
      protected function layoutChildren() : void
      {
         var contentWidth:Number = NaN;
         var contentHeight:Number = NaN;
         var leftArrowSkinY:Number = NaN;
         var minLeftArrowSkinY:Number = NaN;
         var maxLeftArrowSkinY:Number = NaN;
         var rightArrowSkinY:Number = NaN;
         var minRightArrowSkinY:Number = NaN;
         var maxRightArrowSkinY:Number = NaN;
         var bottomArrowSkinX:Number = NaN;
         var minBottomArrowSkinX:Number = NaN;
         var maxBottomArrowSkinX:Number = NaN;
         var topArrowSkinX:Number = NaN;
         var minTopArrowSkinX:Number = NaN;
         var maxTopArrowSkinX:Number = NaN;
         var oldIgnoreContentResize:Boolean = false;
         var xPosition:Number = 0;
         if(this._leftArrowSkin !== null && this._arrowPosition === "left")
         {
            xPosition = this._leftArrowSkin.width + this._leftArrowGap;
         }
         var yPosition:Number = 0;
         if(this._topArrowSkin !== null && this._arrowPosition === "top")
         {
            yPosition = this._topArrowSkin.height + this._topArrowGap;
         }
         var widthOffset:Number = 0;
         if(this._rightArrowSkin !== null && this._arrowPosition === "right")
         {
            widthOffset = this._rightArrowSkin.width + this._rightArrowGap;
         }
         var heightOffset:Number = 0;
         if(this._bottomArrowSkin !== null && this._arrowPosition === "bottom")
         {
            heightOffset = this._bottomArrowSkin.height + this._bottomArrowGap;
         }
         var backgroundWidth:Number = this.actualWidth - xPosition - widthOffset;
         var backgroundHeight:Number = this.actualHeight - yPosition - heightOffset;
         if(this._backgroundSkin !== null)
         {
            this._backgroundSkin.x = xPosition;
            this._backgroundSkin.y = yPosition;
            this._backgroundSkin.width = backgroundWidth;
            this._backgroundSkin.height = backgroundHeight;
         }
         if(this.currentArrowSkin !== null)
         {
            contentWidth = backgroundWidth - this._paddingLeft - this._paddingRight;
            contentHeight = backgroundHeight - this._paddingTop - this._paddingBottom;
            if(this._arrowPosition === "left")
            {
               this._leftArrowSkin.x = xPosition - this._leftArrowSkin.width - this._leftArrowGap;
               leftArrowSkinY = this._arrowOffset + yPosition + this._paddingTop;
               if(this._verticalAlign === "middle")
               {
                  leftArrowSkinY += Math.round((contentHeight - this._leftArrowSkin.height) / 2);
               }
               else if(this._verticalAlign === "bottom")
               {
                  leftArrowSkinY += contentHeight - this._leftArrowSkin.height;
               }
               minLeftArrowSkinY = yPosition + this._paddingTop;
               if(minLeftArrowSkinY > leftArrowSkinY)
               {
                  leftArrowSkinY = minLeftArrowSkinY;
               }
               else
               {
                  maxLeftArrowSkinY = yPosition + this._paddingTop + contentHeight - this._leftArrowSkin.height;
                  if(maxLeftArrowSkinY < leftArrowSkinY)
                  {
                     leftArrowSkinY = maxLeftArrowSkinY;
                  }
               }
               this._leftArrowSkin.y = leftArrowSkinY;
            }
            else if(this._arrowPosition === "right")
            {
               this._rightArrowSkin.x = xPosition + backgroundWidth + this._rightArrowGap;
               rightArrowSkinY = this._arrowOffset + yPosition + this._paddingTop;
               if(this._verticalAlign === "middle")
               {
                  rightArrowSkinY += Math.round((contentHeight - this._rightArrowSkin.height) / 2);
               }
               else if(this._verticalAlign === "bottom")
               {
                  rightArrowSkinY += contentHeight - this._rightArrowSkin.height;
               }
               minRightArrowSkinY = yPosition + this._paddingTop;
               if(minRightArrowSkinY > rightArrowSkinY)
               {
                  rightArrowSkinY = minRightArrowSkinY;
               }
               else
               {
                  maxRightArrowSkinY = yPosition + this._paddingTop + contentHeight - this._rightArrowSkin.height;
                  if(maxRightArrowSkinY < rightArrowSkinY)
                  {
                     rightArrowSkinY = maxRightArrowSkinY;
                  }
               }
               this._rightArrowSkin.y = rightArrowSkinY;
            }
            else if(this._arrowPosition === "bottom")
            {
               bottomArrowSkinX = this._arrowOffset + xPosition + this._paddingLeft;
               if(this._horizontalAlign === "center")
               {
                  bottomArrowSkinX += Math.round((contentWidth - this._bottomArrowSkin.width) / 2);
               }
               else if(this._horizontalAlign === "right")
               {
                  bottomArrowSkinX += contentWidth - this._bottomArrowSkin.width;
               }
               minBottomArrowSkinX = xPosition + this._paddingLeft;
               if(minBottomArrowSkinX > bottomArrowSkinX)
               {
                  bottomArrowSkinX = minBottomArrowSkinX;
               }
               else
               {
                  maxBottomArrowSkinX = xPosition + this._paddingLeft + contentWidth - this._bottomArrowSkin.width;
                  if(maxBottomArrowSkinX < bottomArrowSkinX)
                  {
                     bottomArrowSkinX = maxBottomArrowSkinX;
                  }
               }
               this._bottomArrowSkin.x = bottomArrowSkinX;
               this._bottomArrowSkin.y = yPosition + backgroundHeight + this._bottomArrowGap;
            }
            else
            {
               topArrowSkinX = this._arrowOffset + xPosition + this._paddingLeft;
               if(this._horizontalAlign === "center")
               {
                  topArrowSkinX += Math.round((contentWidth - this._topArrowSkin.width) / 2);
               }
               else if(this._horizontalAlign === "right")
               {
                  topArrowSkinX += contentWidth - this._topArrowSkin.width;
               }
               minTopArrowSkinX = xPosition + this._paddingLeft;
               if(minTopArrowSkinX > topArrowSkinX)
               {
                  topArrowSkinX = minTopArrowSkinX;
               }
               else
               {
                  maxTopArrowSkinX = xPosition + this._paddingLeft + contentWidth - this._topArrowSkin.width;
                  if(maxTopArrowSkinX < topArrowSkinX)
                  {
                     topArrowSkinX = maxTopArrowSkinX;
                  }
               }
               this._topArrowSkin.x = topArrowSkinX;
               this._topArrowSkin.y = yPosition - this._topArrowSkin.height - this._topArrowGap;
            }
         }
         if(this._content !== null)
         {
            this._content.x = xPosition + this._paddingLeft;
            this._content.y = yPosition + this._paddingTop;
            oldIgnoreContentResize = this._ignoreContentResize;
            this._ignoreContentResize = true;
            this._content.width = backgroundWidth - this._paddingLeft - this._paddingRight;
            this._content.height = backgroundHeight - this._paddingTop - this._paddingBottom;
            if(this._content is IValidating)
            {
               IValidating(this._content).validate();
            }
            this._ignoreContentResize = oldIgnoreContentResize;
         }
      }
      
      protected function positionRelativeToOrigin() : void
      {
         var i:int = 0;
         var position:String = null;
         if(this._origin === null)
         {
            return;
         }
         var stage:Stage = this.stage !== null ? this.stage : Starling.current.stage;
         var rect:Rectangle = Pool.getRectangle();
         this._origin.getBounds(stage,rect);
         var hasGlobalBounds:Boolean = this._lastGlobalBoundsOfOrigin != null;
         if(hasGlobalBounds && this._lastGlobalBoundsOfOrigin.equals(rect))
         {
            Pool.putRectangle(rect);
            return;
         }
         if(!hasGlobalBounds)
         {
            this._lastGlobalBoundsOfOrigin = new Rectangle();
         }
         this._lastGlobalBoundsOfOrigin.x = rect.x;
         this._lastGlobalBoundsOfOrigin.y = rect.y;
         this._lastGlobalBoundsOfOrigin.width = rect.width;
         this._lastGlobalBoundsOfOrigin.height = rect.height;
         Pool.putRectangle(rect);
         var supportedPositions:Vector.<String> = this._supportedPositions;
         if(supportedPositions === null)
         {
            supportedPositions = DEFAULT_POSITIONS;
         }
         var upSpace:Number = -1;
         var rightSpace:Number = -1;
         var downSpace:Number = -1;
         var leftSpace:Number = -1;
         var positionsCount:int = int(supportedPositions.length);
         for(i = 0; i < positionsCount; )
         {
            switch(position = supportedPositions[i])
            {
               case "top":
                  this.measureWithArrowPosition("bottom");
                  upSpace = this._lastGlobalBoundsOfOrigin.y - this.actualHeight;
                  if(upSpace >= stagePaddingTop)
                  {
                     positionAboveOrigin(this,this._lastGlobalBoundsOfOrigin);
                     return;
                  }
                  if(upSpace < 0)
                  {
                     upSpace = 0;
                  }
                  break;
               case "right":
                  this.measureWithArrowPosition("left");
                  rightSpace = stage.stageWidth - actualWidth - (this._lastGlobalBoundsOfOrigin.x + this._lastGlobalBoundsOfOrigin.width);
                  if(rightSpace >= stagePaddingRight)
                  {
                     positionToRightOfOrigin(this,this._lastGlobalBoundsOfOrigin);
                     return;
                  }
                  if(rightSpace < 0)
                  {
                     rightSpace = 0;
                  }
                  break;
               case "left":
                  this.measureWithArrowPosition("right");
                  leftSpace = this._lastGlobalBoundsOfOrigin.x - this.actualWidth;
                  if(leftSpace >= stagePaddingLeft)
                  {
                     positionToLeftOfOrigin(this,this._lastGlobalBoundsOfOrigin);
                     return;
                  }
                  if(leftSpace < 0)
                  {
                     leftSpace = 0;
                  }
                  break;
               default:
                  this.measureWithArrowPosition("top");
                  downSpace = stage.stageHeight - this.actualHeight - (this._lastGlobalBoundsOfOrigin.y + this._lastGlobalBoundsOfOrigin.height);
                  if(downSpace >= stagePaddingBottom)
                  {
                     positionBelowOrigin(this,this._lastGlobalBoundsOfOrigin);
                     return;
                  }
                  if(downSpace < 0)
                  {
                     downSpace = 0;
                  }
            }
            i++;
         }
         if(downSpace != -1 && downSpace >= upSpace && downSpace >= rightSpace && downSpace >= leftSpace)
         {
            positionBelowOrigin(this,this._lastGlobalBoundsOfOrigin);
         }
         else if(upSpace != -1 && upSpace >= rightSpace && upSpace >= leftSpace)
         {
            positionAboveOrigin(this,this._lastGlobalBoundsOfOrigin);
         }
         else if(rightSpace != -1 && rightSpace >= leftSpace)
         {
            positionToRightOfOrigin(this,this._lastGlobalBoundsOfOrigin);
         }
         else
         {
            positionToLeftOfOrigin(this,this._lastGlobalBoundsOfOrigin);
         }
      }
      
      protected function callout_addedToStageHandler(event:Event) : void
      {
         var starling:Starling = this.stage !== null ? this.stage.starling : Starling.current;
         var priority:int = -getDisplayObjectDepthFromStage(this);
         starling.nativeStage.addEventListener("keyDown",callout_nativeStage_keyDownHandler,false,priority,true);
         this.stage.addEventListener("touch",stage_touchHandler);
         this._isReadyToClose = false;
         this.addEventListener("enterFrame",callout_oneEnterFrameHandler);
      }
      
      protected function callout_removedFromStageHandler(event:Event) : void
      {
         this.stage.removeEventListener("touch",stage_touchHandler);
         var starling:Starling = this.stage !== null ? this.stage.starling : Starling.current;
         starling.nativeStage.removeEventListener("keyDown",callout_nativeStage_keyDownHandler);
      }
      
      protected function callout_oneEnterFrameHandler(event:Event) : void
      {
         this.removeEventListener("enterFrame",callout_oneEnterFrameHandler);
         this._isReadyToClose = true;
      }
      
      protected function callout_enterFrameHandler(event:EnterFrameEvent) : void
      {
         this.positionRelativeToOrigin();
      }
      
      protected function stage_touchHandler(event:TouchEvent) : void
      {
         var touch:Touch = null;
         var target:DisplayObject = DisplayObject(event.target);
         if(!this._isReadyToClose || !this.closeOnTouchEndedOutside && !this.closeOnTouchBeganOutside || this.contains(target) || PopUpManager.isPopUp(this) && !PopUpManager.isTopLevelPopUp(this))
         {
            return;
         }
         if(this._origin == target || this._origin is DisplayObjectContainer && Boolean(DisplayObjectContainer(this._origin).contains(target)))
         {
            return;
         }
         if(this.closeOnTouchBeganOutside)
         {
            touch = event.getTouch(this.stage,"began");
            if(touch)
            {
               this.close(this.disposeOnSelfClose);
               return;
            }
         }
         if(this.closeOnTouchEndedOutside)
         {
            touch = event.getTouch(this.stage,"ended");
            if(touch)
            {
               this.close(this.disposeOnSelfClose);
               return;
            }
         }
      }
      
      protected function callout_nativeStage_keyDownHandler(event:KeyboardEvent) : void
      {
         if(event.isDefaultPrevented())
         {
            return;
         }
         if(!this.closeOnKeys || this.closeOnKeys.indexOf(event.keyCode) < 0)
         {
            return;
         }
         event.preventDefault();
         this.close(this.disposeOnSelfClose);
      }
      
      protected function origin_removedFromStageHandler(event:Event) : void
      {
         this.close(this.disposeOnSelfClose);
      }
      
      protected function content_resizeHandler(event:Event) : void
      {
         if(this._ignoreContentResize)
         {
            return;
         }
         this.invalidate("size");
      }
   }
}

