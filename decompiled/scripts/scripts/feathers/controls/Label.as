package feathers.controls
{
   import feathers.core.FeathersControl;
   import feathers.core.IFeathersControl;
   import feathers.core.IMeasureDisplayObject;
   import feathers.core.ITextBaselineControl;
   import feathers.core.ITextRenderer;
   import feathers.core.IToolTip;
   import feathers.core.IValidating;
   import feathers.core.PropertyProxy;
   import feathers.skins.IStyleProvider;
   import feathers.text.FontStylesSet;
   import feathers.utils.skins.resetFluidChildDimensionsForMeasurement;
   import flash.geom.Point;
   import starling.display.DisplayObject;
   import starling.events.Event;
   import starling.text.TextFormat;
   import starling.utils.Pool;
   
   public class Label extends FeathersControl implements ITextBaselineControl, IToolTip
   {
      
      public static const DEFAULT_CHILD_STYLE_NAME_TEXT_RENDERER:String = "feathers-label-text-renderer";
      
      public static const ALTERNATE_STYLE_NAME_HEADING:String = "feathers-heading-label";
      
      public static const ALTERNATE_STYLE_NAME_DETAIL:String = "feathers-detail-label";
      
      public static const ALTERNATE_STYLE_NAME_TOOL_TIP:String = "feathers-tool-tip";
      
      public static var globalStyleProvider:IStyleProvider;
      
      protected var textRendererStyleName:String = "feathers-label-text-renderer";
      
      protected var textRenderer:ITextRenderer;
      
      protected var _text:String = null;
      
      protected var _wordWrap:Boolean = false;
      
      protected var _textRendererFactory:Function;
      
      protected var _customTextRendererStyleName:String;
      
      protected var _fontStylesSet:FontStylesSet;
      
      protected var _textRendererProperties:PropertyProxy;
      
      protected var _explicitTextRendererWidth:Number;
      
      protected var _explicitTextRendererHeight:Number;
      
      protected var _explicitTextRendererMinWidth:Number;
      
      protected var _explicitTextRendererMinHeight:Number;
      
      protected var _explicitTextRendererMaxWidth:Number;
      
      protected var _explicitTextRendererMaxHeight:Number;
      
      protected var _explicitBackgroundWidth:Number;
      
      protected var _explicitBackgroundHeight:Number;
      
      protected var _explicitBackgroundMinWidth:Number;
      
      protected var _explicitBackgroundMinHeight:Number;
      
      protected var _explicitBackgroundMaxWidth:Number;
      
      protected var _explicitBackgroundMaxHeight:Number;
      
      protected var currentBackgroundSkin:DisplayObject;
      
      protected var _backgroundSkin:DisplayObject;
      
      protected var _backgroundDisabledSkin:DisplayObject;
      
      protected var _paddingTop:Number = 0;
      
      protected var _paddingRight:Number = 0;
      
      protected var _paddingBottom:Number = 0;
      
      protected var _paddingLeft:Number = 0;
      
      public function Label()
      {
         super();
         this.isQuickHitAreaEnabled = true;
         if(this._fontStylesSet === null)
         {
            this._fontStylesSet = new FontStylesSet();
            this._fontStylesSet.addEventListener("change",fontStyles_changeHandler);
         }
      }
      
      override protected function get defaultStyleProvider() : IStyleProvider
      {
         return Label.globalStyleProvider;
      }
      
      public function get text() : String
      {
         return this._text;
      }
      
      public function set text(value:String) : void
      {
         if(this._text == value)
         {
            return;
         }
         this._text = value;
         this.invalidate("data");
      }
      
      public function get wordWrap() : Boolean
      {
         return this._wordWrap;
      }
      
      public function set wordWrap(value:Boolean) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._wordWrap === value)
         {
            return;
         }
         this._wordWrap = value;
         this.invalidate("styles");
      }
      
      public function get baseline() : Number
      {
         if(!this.textRenderer)
         {
            return this.scaledActualHeight;
         }
         return this.scaleY * (this.textRenderer.y + this.textRenderer.baseline);
      }
      
      public function get numLines() : int
      {
         if(this.textRenderer === null)
         {
            return 0;
         }
         return this.textRenderer.numLines;
      }
      
      public function get textRendererFactory() : Function
      {
         return this._textRendererFactory;
      }
      
      public function set textRendererFactory(value:Function) : void
      {
         if(this._textRendererFactory == value)
         {
            return;
         }
         this._textRendererFactory = value;
         this.invalidate("textRenderer");
      }
      
      public function get customTextRendererStyleName() : String
      {
         return this._customTextRendererStyleName;
      }
      
      public function set customTextRendererStyleName(value:String) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._customTextRendererStyleName === value)
         {
            return;
         }
         this._customTextRendererStyleName = value;
         this.invalidate("textRenderer");
      }
      
      public function get fontStyles() : TextFormat
      {
         return this._fontStylesSet.format;
      }
      
      public function set fontStyles(value:TextFormat) : void
      {
         var savedCallee:Function;
         var changeHandler:* = function(event:Event):void
         {
            processStyleRestriction(savedCallee);
         };
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         savedCallee = arguments.callee;
         if(value !== null)
         {
            value.removeEventListener("change",changeHandler);
         }
         this._fontStylesSet.format = value;
         if(value !== null)
         {
            value.addEventListener("change",changeHandler);
         }
      }
      
      public function get disabledFontStyles() : TextFormat
      {
         return this._fontStylesSet.disabledFormat;
      }
      
      public function set disabledFontStyles(value:TextFormat) : void
      {
         var savedCallee:Function;
         var changeHandler:* = function(event:Event):void
         {
            processStyleRestriction(savedCallee);
         };
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         savedCallee = arguments.callee;
         if(value !== null)
         {
            value.removeEventListener("change",changeHandler);
         }
         this._fontStylesSet.disabledFormat = value;
         if(value !== null)
         {
            value.addEventListener("change",changeHandler);
         }
      }
      
      public function get textRendererProperties() : Object
      {
         if(!this._textRendererProperties)
         {
            this._textRendererProperties = new PropertyProxy(textRendererProperties_onChange);
         }
         return this._textRendererProperties;
      }
      
      public function set textRendererProperties(value:Object) : void
      {
         if(this._textRendererProperties == value)
         {
            return;
         }
         if(value && !(value is PropertyProxy))
         {
            value = PropertyProxy.fromObject(value);
         }
         if(this._textRendererProperties)
         {
            this._textRendererProperties.removeOnChangeCallback(textRendererProperties_onChange);
         }
         this._textRendererProperties = PropertyProxy(value);
         if(this._textRendererProperties)
         {
            this._textRendererProperties.addOnChangeCallback(textRendererProperties_onChange);
         }
         this.invalidate("styles");
      }
      
      public function get backgroundSkin() : DisplayObject
      {
         return this._backgroundSkin;
      }
      
      public function set backgroundSkin(value:DisplayObject) : void
      {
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
         if(this._backgroundSkin !== null && this.currentBackgroundSkin === this._backgroundSkin)
         {
            this.removeCurrentBackgroundSkin(this._backgroundSkin);
            this.currentBackgroundSkin = null;
         }
         this._backgroundSkin = value;
         this.invalidate("styles");
      }
      
      public function get backgroundDisabledSkin() : DisplayObject
      {
         return this._backgroundDisabledSkin;
      }
      
      public function set backgroundDisabledSkin(value:DisplayObject) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            if(value !== null)
            {
               value.dispose();
            }
            return;
         }
         if(this._backgroundDisabledSkin !== null && this.currentBackgroundSkin == this._backgroundDisabledSkin)
         {
            this.removeCurrentBackgroundSkin(this._backgroundDisabledSkin);
            this.currentBackgroundSkin = null;
         }
         this._backgroundDisabledSkin = value;
         this.invalidate("styles");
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
      
      override public function dispose() : void
      {
         if(this._backgroundSkin !== null && this._backgroundSkin.parent !== this)
         {
            this._backgroundSkin.dispose();
         }
         if(this._backgroundDisabledSkin !== null && this._backgroundDisabledSkin.parent !== this)
         {
            this._backgroundDisabledSkin.dispose();
         }
         if(this._fontStylesSet !== null)
         {
            this._fontStylesSet.dispose();
            this._fontStylesSet = null;
         }
         super.dispose();
      }
      
      override protected function draw() : void
      {
         var dataInvalid:Boolean = this.isInvalid("data");
         var stylesInvalid:Boolean = this.isInvalid("styles");
         var sizeInvalid:Boolean = this.isInvalid("size");
         var stateInvalid:Boolean = this.isInvalid("state");
         var textRendererInvalid:Boolean = this.isInvalid("textRenderer");
         if(sizeInvalid || stylesInvalid || stateInvalid)
         {
            this.refreshBackgroundSkin();
         }
         if(textRendererInvalid)
         {
            this.createTextRenderer();
         }
         if(textRendererInvalid || dataInvalid || stateInvalid)
         {
            this.refreshTextRendererData();
         }
         if(textRendererInvalid || stateInvalid)
         {
            this.refreshEnabled();
         }
         if(textRendererInvalid || stylesInvalid)
         {
            this.refreshTextRendererStyles();
         }
         sizeInvalid = this.autoSizeIfNeeded() || sizeInvalid;
         this.layoutChildren();
      }
      
      protected function autoSizeIfNeeded() : Boolean
      {
         var backgroundMinWidth:Number = NaN;
         var backgroundMinHeight:Number = NaN;
         var needsWidth:Boolean = this._explicitWidth !== this._explicitWidth;
         var needsHeight:Boolean = this._explicitHeight !== this._explicitHeight;
         var needsMinWidth:Boolean = this._explicitMinWidth !== this._explicitMinWidth;
         var needsMinHeight:Boolean = this._explicitMinHeight !== this._explicitMinHeight;
         if(!needsWidth && !needsHeight && !needsMinWidth && !needsMinHeight)
         {
            return false;
         }
         resetFluidChildDimensionsForMeasurement(DisplayObject(this.textRenderer),this._explicitWidth - this._paddingLeft - this._paddingRight,this._explicitHeight - this._paddingTop - this._paddingBottom,this._explicitMinWidth - this._paddingLeft - this._paddingRight,this._explicitMinHeight - this._paddingTop - this._paddingBottom,this._explicitMaxWidth - this._paddingLeft - this._paddingRight,this._explicitMaxHeight - this._paddingTop - this._paddingBottom,this._explicitTextRendererWidth,this._explicitTextRendererHeight,this._explicitTextRendererMinWidth,this._explicitTextRendererMinHeight,this._explicitTextRendererMaxWidth,this._explicitTextRendererMaxHeight);
         this.textRenderer.maxWidth = this._explicitMaxWidth - this._paddingLeft - this._paddingRight;
         this.textRenderer.maxHeight = this._explicitMaxHeight - this._paddingTop - this._paddingBottom;
         var point:Point = Pool.getPoint();
         this.textRenderer.measureText(point);
         var measureBackground:IMeasureDisplayObject = this.currentBackgroundSkin as IMeasureDisplayObject;
         resetFluidChildDimensionsForMeasurement(this.currentBackgroundSkin,this._explicitWidth,this._explicitHeight,this._explicitMinWidth,this._explicitMinHeight,this._explicitMaxWidth,this._explicitMaxHeight,this._explicitBackgroundWidth,this._explicitBackgroundHeight,this._explicitBackgroundMinWidth,this._explicitBackgroundMinHeight,this._explicitBackgroundMaxWidth,this._explicitBackgroundMaxHeight);
         if(this.currentBackgroundSkin is IValidating)
         {
            IValidating(this.currentBackgroundSkin).validate();
         }
         var newMinWidth:Number = this._explicitMinWidth;
         if(needsMinWidth)
         {
            if(this._text && !needsWidth)
            {
               newMinWidth = point.x;
            }
            else
            {
               newMinWidth = 0;
            }
            newMinWidth += this._paddingLeft + this._paddingRight;
            backgroundMinWidth = 0;
            if(measureBackground !== null)
            {
               backgroundMinWidth = measureBackground.minWidth;
            }
            else if(this.currentBackgroundSkin !== null)
            {
               backgroundMinWidth = this._explicitBackgroundMinWidth;
            }
            if(backgroundMinWidth > newMinWidth)
            {
               newMinWidth = backgroundMinWidth;
            }
         }
         var newMinHeight:Number = this._explicitMinHeight;
         if(needsMinHeight)
         {
            if(this._text)
            {
               newMinHeight = point.y;
            }
            else
            {
               newMinHeight = 0;
            }
            newMinHeight += this._paddingTop + this._paddingBottom;
            backgroundMinHeight = 0;
            if(measureBackground !== null)
            {
               backgroundMinHeight = measureBackground.minHeight;
            }
            else if(this.currentBackgroundSkin !== null)
            {
               backgroundMinHeight = this._explicitBackgroundMinHeight;
            }
            if(backgroundMinHeight > newMinHeight)
            {
               newMinHeight = backgroundMinHeight;
            }
         }
         var newWidth:Number = this._explicitWidth;
         if(needsWidth)
         {
            if(this._text)
            {
               newWidth = point.x;
            }
            else
            {
               newWidth = 0;
            }
            newWidth += this._paddingLeft + this._paddingRight;
            if(this.currentBackgroundSkin !== null && this.currentBackgroundSkin.width > newWidth)
            {
               newWidth = this.currentBackgroundSkin.width;
            }
         }
         var newHeight:Number = this._explicitHeight;
         if(needsHeight)
         {
            if(this._text)
            {
               newHeight = point.y;
            }
            else
            {
               newHeight = 0;
            }
            newHeight += this._paddingTop + this._paddingBottom;
            if(this.currentBackgroundSkin !== null && this.currentBackgroundSkin.height > newHeight)
            {
               newHeight = this.currentBackgroundSkin.height;
            }
         }
         Pool.putPoint(point);
         return this.saveMeasurements(newWidth,newHeight,newMinWidth,newMinHeight);
      }
      
      protected function createTextRenderer() : void
      {
         if(this.textRenderer !== null)
         {
            this.removeChild(DisplayObject(this.textRenderer),true);
            this.textRenderer = null;
         }
         var factory:Function = this._textRendererFactory ?? FeathersControl.defaultTextRendererFactory;
         this.textRenderer = ITextRenderer(factory());
         var textRendererStyleName:String = this._customTextRendererStyleName ?? this.textRendererStyleName;
         this.textRenderer.styleNameList.add(textRendererStyleName);
         this.addChild(DisplayObject(this.textRenderer));
         this.textRenderer.initializeNow();
         this._explicitTextRendererWidth = this.textRenderer.explicitWidth;
         this._explicitTextRendererHeight = this.textRenderer.explicitHeight;
         this._explicitTextRendererMinWidth = this.textRenderer.explicitMinWidth;
         this._explicitTextRendererMinHeight = this.textRenderer.explicitMinHeight;
         this._explicitTextRendererMaxWidth = this.textRenderer.explicitMaxWidth;
         this._explicitTextRendererMaxHeight = this.textRenderer.explicitMaxHeight;
      }
      
      protected function refreshBackgroundSkin() : void
      {
         var measureSkin:IMeasureDisplayObject = null;
         var newCurrentBackgroundSkin:DisplayObject = this._backgroundSkin;
         if(!this._isEnabled && this._backgroundDisabledSkin !== null)
         {
            newCurrentBackgroundSkin = this._backgroundDisabledSkin;
         }
         if(this.currentBackgroundSkin !== newCurrentBackgroundSkin)
         {
            this.removeCurrentBackgroundSkin(this.currentBackgroundSkin);
            this.currentBackgroundSkin = newCurrentBackgroundSkin;
            if(this.currentBackgroundSkin !== null)
            {
               if(this.currentBackgroundSkin is IFeathersControl)
               {
                  IFeathersControl(this.currentBackgroundSkin).initializeNow();
               }
               if(this.currentBackgroundSkin is IMeasureDisplayObject)
               {
                  measureSkin = IMeasureDisplayObject(this.currentBackgroundSkin);
                  this._explicitBackgroundWidth = measureSkin.explicitWidth;
                  this._explicitBackgroundHeight = measureSkin.explicitHeight;
                  this._explicitBackgroundMinWidth = measureSkin.explicitMinWidth;
                  this._explicitBackgroundMinHeight = measureSkin.explicitMinHeight;
                  this._explicitBackgroundMaxWidth = measureSkin.explicitMaxWidth;
                  this._explicitBackgroundMaxHeight = measureSkin.explicitMaxHeight;
               }
               else
               {
                  this._explicitBackgroundWidth = this.currentBackgroundSkin.width;
                  this._explicitBackgroundHeight = this.currentBackgroundSkin.height;
                  this._explicitBackgroundMinWidth = this._explicitBackgroundWidth;
                  this._explicitBackgroundMinHeight = this._explicitBackgroundHeight;
                  this._explicitBackgroundMaxWidth = this._explicitBackgroundWidth;
                  this._explicitBackgroundMaxHeight = this._explicitBackgroundHeight;
               }
               this.addChildAt(this.currentBackgroundSkin,0);
            }
         }
      }
      
      protected function removeCurrentBackgroundSkin(skin:DisplayObject) : void
      {
         var measureSkin:IMeasureDisplayObject = null;
         if(skin === null)
         {
            return;
         }
         if(skin.parent === this)
         {
            skin.width = this._explicitBackgroundWidth;
            skin.height = this._explicitBackgroundHeight;
            if(skin is IMeasureDisplayObject)
            {
               measureSkin = IMeasureDisplayObject(skin);
               measureSkin.minWidth = this._explicitBackgroundMinWidth;
               measureSkin.minHeight = this._explicitBackgroundMinHeight;
               measureSkin.maxWidth = this._explicitBackgroundMaxWidth;
               measureSkin.maxHeight = this._explicitBackgroundMaxHeight;
            }
            skin.removeFromParent(false);
         }
      }
      
      protected function layoutChildren() : void
      {
         if(this.currentBackgroundSkin !== null)
         {
            this.currentBackgroundSkin.x = 0;
            this.currentBackgroundSkin.y = 0;
            this.currentBackgroundSkin.width = this.actualWidth;
            this.currentBackgroundSkin.height = this.actualHeight;
         }
         this.textRenderer.x = this._paddingLeft;
         this.textRenderer.y = this._paddingTop;
         this.textRenderer.width = this.actualWidth - this._paddingLeft - this._paddingRight;
         this.textRenderer.height = this.actualHeight - this._paddingTop - this._paddingBottom;
         this.textRenderer.validate();
      }
      
      protected function refreshEnabled() : void
      {
         this.textRenderer.isEnabled = this._isEnabled;
      }
      
      protected function refreshTextRendererData() : void
      {
         this.textRenderer.text = this._text;
         this.textRenderer.visible = this._text && this._text.length > 0;
      }
      
      protected function refreshTextRendererStyles() : void
      {
         var propertyValue:Object = null;
         this.textRenderer.fontStyles = this._fontStylesSet;
         this.textRenderer.wordWrap = this._wordWrap;
         for(var propertyName:String in this._textRendererProperties)
         {
            propertyValue = this._textRendererProperties[propertyName];
            this.textRenderer[propertyName] = propertyValue;
         }
      }
      
      protected function fontStyles_changeHandler(event:Event) : void
      {
         this.invalidate("styles");
      }
      
      protected function textRendererProperties_onChange(proxy:PropertyProxy, propertyName:String) : void
      {
         this.invalidate("styles");
      }
   }
}

