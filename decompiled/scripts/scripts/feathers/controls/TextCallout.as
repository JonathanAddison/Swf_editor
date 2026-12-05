package feathers.controls
{
   import feathers.core.FeathersControl;
   import feathers.core.ITextRenderer;
   import feathers.core.IToolTip;
   import feathers.core.PopUpManager;
   import feathers.skins.IStyleProvider;
   import feathers.text.FontStylesSet;
   import starling.display.DisplayObject;
   import starling.events.EnterFrameEvent;
   import starling.events.Event;
   import starling.text.TextFormat;
   
   public class TextCallout extends Callout implements IToolTip
   {
      
      public static const DEFAULT_CHILD_STYLE_NAME_TEXT_RENDERER:String = "feathers-text-callout-text-renderer";
      
      public static var globalStyleProvider:IStyleProvider;
      
      public static var calloutFactory:Function = defaultCalloutFactory;
      
      protected var textRenderer:ITextRenderer;
      
      protected var textRendererStyleName:String = "feathers-text-callout-text-renderer";
      
      protected var _text:String;
      
      protected var _wordWrap:Boolean = true;
      
      protected var _fontStylesSet:FontStylesSet;
      
      protected var _textRendererFactory:Function;
      
      protected var _customTextRendererStyleName:String;
      
      public function TextCallout()
      {
         super();
         this.isQuickHitAreaEnabled = true;
         if(this._fontStylesSet === null)
         {
            this._fontStylesSet = new FontStylesSet();
            this._fontStylesSet.addEventListener("change",fontStyles_changeHandler);
         }
      }
      
      public static function defaultCalloutFactory() : TextCallout
      {
         var callout:TextCallout = new TextCallout();
         callout.closeOnTouchBeganOutside = true;
         callout.closeOnTouchEndedOutside = true;
         callout.closeOnKeys = new <uint>[16777238,27];
         return callout;
      }
      
      public static function show(text:String, origin:DisplayObject, supportedPositions:Vector.<String> = null, isModal:Boolean = true, customCalloutFactory:Function = null, customOverlayFactory:Function = null) : TextCallout
      {
         if(!origin.stage)
         {
            throw new ArgumentError("TextCallout origin must be added to the stage.");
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
         var callout:TextCallout = TextCallout(factory());
         callout.text = text;
         callout.supportedPositions = supportedPositions;
         callout.origin = origin;
         factory = customOverlayFactory;
         if(factory == null)
         {
            factory = calloutOverlayFactory;
            if(factory == null)
            {
               factory = PopUpManager.defaultOverlayFactory;
            }
         }
         PopUpManager.addPopUp(callout,isModal,false,factory);
         callout.validate();
         return callout;
      }
      
      public function get text() : String
      {
         return this._text;
      }
      
      public function set text(value:String) : void
      {
         if(this._text === value)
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
      
      override protected function get defaultStyleProvider() : IStyleProvider
      {
         if(TextCallout.globalStyleProvider !== null)
         {
            return TextCallout.globalStyleProvider;
         }
         return Callout.globalStyleProvider;
      }
      
      override public function dispose() : void
      {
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
         var stateInvalid:Boolean = this.isInvalid("state");
         var stylesInvalid:Boolean = this.isInvalid("styles");
         var textRendererInvalid:Boolean = this.isInvalid("textRenderer");
         if(textRendererInvalid)
         {
            this.createTextRenderer();
         }
         if(textRendererInvalid || dataInvalid || stateInvalid)
         {
            this.refreshTextRendererData();
         }
         if(textRendererInvalid || stylesInvalid)
         {
            this.refreshTextRendererStyles();
         }
         super.draw();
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
         var textRendererStyleName:String = this._customTextRendererStyleName !== null ? this._customTextRendererStyleName : this.textRendererStyleName;
         this.textRenderer.styleNameList.add(textRendererStyleName);
         this.content = DisplayObject(this.textRenderer);
      }
      
      protected function refreshTextRendererData() : void
      {
         this.textRenderer.text = this._text;
         this.textRenderer.visible = this._text && this._text.length > 0;
      }
      
      protected function refreshTextRendererStyles() : void
      {
         this.textRenderer.wordWrap = this._wordWrap;
         this.textRenderer.fontStyles = this._fontStylesSet;
      }
      
      override protected function callout_enterFrameHandler(event:EnterFrameEvent) : void
      {
         if(this.isCreated)
         {
            this.positionRelativeToOrigin();
         }
      }
      
      protected function fontStyles_changeHandler(event:Event) : void
      {
         this.invalidate("styles");
      }
   }
}

