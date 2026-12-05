package feathers.controls
{
   import feathers.core.FeathersControl;
   import feathers.core.IValidating;
   import feathers.layout.HorizontalLayout;
   import feathers.layout.ILayout;
   import feathers.layout.IVirtualLayout;
   import feathers.layout.LayoutBoundsResult;
   import feathers.layout.VerticalLayout;
   import feathers.layout.ViewPortBounds;
   import feathers.skins.IStyleProvider;
   import flash.geom.Point;
   import starling.display.DisplayObject;
   import starling.display.Quad;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   import starling.utils.Pool;
   
   public class PageIndicator extends FeathersControl
   {
      
      public static const DIRECTION_VERTICAL:String = "vertical";
      
      public static const DIRECTION_HORIZONTAL:String = "horizontal";
      
      public static const VERTICAL_ALIGN_TOP:String = "top";
      
      public static const VERTICAL_ALIGN_MIDDLE:String = "middle";
      
      public static const VERTICAL_ALIGN_BOTTOM:String = "bottom";
      
      public static const HORIZONTAL_ALIGN_LEFT:String = "left";
      
      public static const HORIZONTAL_ALIGN_CENTER:String = "center";
      
      public static const HORIZONTAL_ALIGN_RIGHT:String = "right";
      
      public static const INTERACTION_MODE_PREVIOUS_NEXT:String = "previousNext";
      
      public static const INTERACTION_MODE_PRECISE:String = "precise";
      
      public static var globalStyleProvider:IStyleProvider;
      
      private static const LAYOUT_RESULT:LayoutBoundsResult = new LayoutBoundsResult();
      
      private static const SUGGESTED_BOUNDS:ViewPortBounds = new ViewPortBounds();
      
      protected var selectedSymbol:DisplayObject;
      
      protected var cache:Vector.<DisplayObject> = new Vector.<DisplayObject>(0);
      
      protected var unselectedSymbols:Vector.<DisplayObject> = new Vector.<DisplayObject>(0);
      
      protected var symbols:Vector.<DisplayObject> = new Vector.<DisplayObject>(0);
      
      protected var touchPointID:int = -1;
      
      protected var _pageCount:int = 1;
      
      protected var _selectedIndex:int = 0;
      
      protected var _interactionMode:String = "previousNext";
      
      protected var _layout:ILayout;
      
      protected var _direction:String = "horizontal";
      
      protected var _horizontalAlign:String = "center";
      
      protected var _verticalAlign:String = "middle";
      
      protected var _gap:Number = 0;
      
      protected var _paddingTop:Number = 0;
      
      protected var _paddingRight:Number = 0;
      
      protected var _paddingBottom:Number = 0;
      
      protected var _paddingLeft:Number = 0;
      
      protected var _normalSymbolFactory:Function = defaultNormalSymbolFactory;
      
      protected var _selectedSymbolFactory:Function = defaultSelectedSymbolFactory;
      
      public function PageIndicator()
      {
         super();
         this.isQuickHitAreaEnabled = true;
         this.addEventListener("touch",touchHandler);
      }
      
      protected static function defaultSelectedSymbolFactory() : Quad
      {
         return new Quad(25,25,16777215);
      }
      
      protected static function defaultNormalSymbolFactory() : Quad
      {
         return new Quad(25,25,13421772);
      }
      
      override protected function get defaultStyleProvider() : IStyleProvider
      {
         return PageIndicator.globalStyleProvider;
      }
      
      public function get pageCount() : int
      {
         return this._pageCount;
      }
      
      public function set pageCount(value:int) : void
      {
         if(this._pageCount == value)
         {
            return;
         }
         this._pageCount = value;
         this.invalidate("data");
      }
      
      public function get selectedIndex() : int
      {
         return this._selectedIndex;
      }
      
      public function set selectedIndex(value:int) : void
      {
         value = Math.max(0,Math.min(value,this._pageCount - 1));
         if(this._selectedIndex == value)
         {
            return;
         }
         this._selectedIndex = value;
         this.invalidate("selected");
         this.dispatchEventWith("change");
      }
      
      public function get interactionMode() : String
      {
         return this._interactionMode;
      }
      
      public function set interactionMode(value:String) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         this._interactionMode = value;
      }
      
      public function get direction() : String
      {
         return this._direction;
      }
      
      public function set direction(value:String) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._direction === value)
         {
            return;
         }
         this._direction = value;
         this.invalidate("layout");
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
         this.invalidate("layout");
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
         this.invalidate("layout");
      }
      
      public function get gap() : Number
      {
         return this._gap;
      }
      
      public function set gap(value:Number) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._gap == value)
         {
            return;
         }
         this._gap = value;
         this.invalidate("layout");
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
      
      public function get normalSymbolFactory() : Function
      {
         return this._normalSymbolFactory;
      }
      
      public function set normalSymbolFactory(value:Function) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._normalSymbolFactory === value)
         {
            return;
         }
         this._normalSymbolFactory = value;
         this.invalidate("styles");
      }
      
      public function get selectedSymbolFactory() : Function
      {
         return this._selectedSymbolFactory;
      }
      
      public function set selectedSymbolFactory(value:Function) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         if(this._selectedSymbolFactory === value)
         {
            return;
         }
         this._selectedSymbolFactory = value;
         this.invalidate("styles");
      }
      
      override protected function draw() : void
      {
         var dataInvalid:Boolean = this.isInvalid("data");
         var selectionInvalid:Boolean = this.isInvalid("selected");
         var stylesInvalid:Boolean = this.isInvalid("styles");
         var layoutInvalid:Boolean = this.isInvalid("layout");
         if(dataInvalid || selectionInvalid || stylesInvalid)
         {
            this.refreshSymbols(stylesInvalid);
         }
         this.layoutSymbols(layoutInvalid);
      }
      
      protected function refreshSymbols(symbolsInvalid:Boolean) : void
      {
         var symbolCount:int = 0;
         var i:int = 0;
         var symbol:DisplayObject = null;
         this.symbols.length = 0;
         var temp:Vector.<DisplayObject> = this.cache;
         if(symbolsInvalid)
         {
            symbolCount = int(this.unselectedSymbols.length);
            for(i = 0; i < symbolCount; )
            {
               symbol = this.unselectedSymbols.shift();
               this.removeChild(symbol,true);
               i++;
            }
            if(this.selectedSymbol)
            {
               this.removeChild(this.selectedSymbol,true);
               this.selectedSymbol = null;
            }
         }
         this.cache = this.unselectedSymbols;
         this.unselectedSymbols = temp;
         for(i = 0; i < this._pageCount; )
         {
            if(i == this._selectedIndex)
            {
               if(!this.selectedSymbol)
               {
                  this.selectedSymbol = this._selectedSymbolFactory();
                  this.addChild(this.selectedSymbol);
               }
               this.symbols.push(this.selectedSymbol);
               if(this.selectedSymbol is IValidating)
               {
                  IValidating(this.selectedSymbol).validate();
               }
            }
            else
            {
               if(this.cache.length > 0)
               {
                  symbol = this.cache.shift();
               }
               else
               {
                  symbol = this._normalSymbolFactory();
                  this.addChild(symbol);
               }
               this.unselectedSymbols.push(symbol);
               this.symbols.push(symbol);
               if(symbol is IValidating)
               {
                  IValidating(symbol).validate();
               }
            }
            i++;
         }
         symbolCount = int(this.cache.length);
         for(i = 0; i < symbolCount; )
         {
            symbol = this.cache.shift();
            this.removeChild(symbol,true);
            i++;
         }
      }
      
      protected function layoutSymbols(layoutInvalid:Boolean) : void
      {
         var verticalLayout:VerticalLayout = null;
         var horizontalLayout:HorizontalLayout = null;
         if(layoutInvalid)
         {
            if(this._direction == "vertical" && !(this._layout is VerticalLayout))
            {
               this._layout = new VerticalLayout();
               IVirtualLayout(this._layout).useVirtualLayout = false;
            }
            else if(this._direction != "vertical" && !(this._layout is HorizontalLayout))
            {
               this._layout = new HorizontalLayout();
               IVirtualLayout(this._layout).useVirtualLayout = false;
            }
            if(this._layout is VerticalLayout)
            {
               verticalLayout = VerticalLayout(this._layout);
               verticalLayout.paddingTop = this._paddingTop;
               verticalLayout.paddingRight = this._paddingRight;
               verticalLayout.paddingBottom = this._paddingBottom;
               verticalLayout.paddingLeft = this._paddingLeft;
               verticalLayout.gap = this._gap;
               verticalLayout.horizontalAlign = this._horizontalAlign;
               verticalLayout.verticalAlign = this._verticalAlign;
            }
            if(this._layout is HorizontalLayout)
            {
               horizontalLayout = HorizontalLayout(this._layout);
               horizontalLayout.paddingTop = this._paddingTop;
               horizontalLayout.paddingRight = this._paddingRight;
               horizontalLayout.paddingBottom = this._paddingBottom;
               horizontalLayout.paddingLeft = this._paddingLeft;
               horizontalLayout.gap = this._gap;
               horizontalLayout.horizontalAlign = this._horizontalAlign;
               horizontalLayout.verticalAlign = this._verticalAlign;
            }
         }
         SUGGESTED_BOUNDS.x = SUGGESTED_BOUNDS.y = 0;
         SUGGESTED_BOUNDS.scrollX = SUGGESTED_BOUNDS.scrollY = 0;
         SUGGESTED_BOUNDS.explicitWidth = this._explicitWidth;
         SUGGESTED_BOUNDS.explicitHeight = this._explicitHeight;
         SUGGESTED_BOUNDS.maxWidth = this._explicitMaxWidth;
         SUGGESTED_BOUNDS.maxHeight = this._explicitMaxHeight;
         SUGGESTED_BOUNDS.minWidth = this._explicitMinWidth;
         SUGGESTED_BOUNDS.minHeight = this._explicitMinHeight;
         this._layout.layout(this.symbols,SUGGESTED_BOUNDS,LAYOUT_RESULT);
         this.saveMeasurements(LAYOUT_RESULT.contentWidth,LAYOUT_RESULT.contentHeight,LAYOUT_RESULT.contentWidth,LAYOUT_RESULT.contentHeight);
      }
      
      protected function touchHandler(event:TouchEvent) : void
      {
         var touch:Touch = null;
         var point:Point = null;
         var isInBounds:Boolean = false;
         var lastPageIndex:int = 0;
         var symbolHeight:Number = NaN;
         var newIndex:int = 0;
         var symbolWidth:Number = NaN;
         if(!this._isEnabled || this._pageCount < 2)
         {
            this.touchPointID = -1;
            return;
         }
         if(this.touchPointID >= 0)
         {
            touch = event.getTouch(this,"ended",this.touchPointID);
            if(!touch)
            {
               return;
            }
            this.touchPointID = -1;
            point = Pool.getPoint();
            touch.getLocation(this.stage,point);
            isInBounds = this.contains(this.stage.hitTest(point));
            if(isInBounds)
            {
               lastPageIndex = this._pageCount - 1;
               this.globalToLocal(point,point);
               if(this._direction == "vertical")
               {
                  if(this._interactionMode === "precise")
                  {
                     symbolHeight = this.selectedSymbol.height + (this.unselectedSymbols[0].height + this._gap) * lastPageIndex;
                     newIndex = Math.round(lastPageIndex * (point.y - this.symbols[0].y) / symbolHeight);
                     if(newIndex < 0)
                     {
                        newIndex = 0;
                     }
                     else if(newIndex > lastPageIndex)
                     {
                        newIndex = lastPageIndex;
                     }
                     this.selectedIndex = newIndex;
                  }
                  else
                  {
                     if(point.y < this.selectedSymbol.y)
                     {
                        this.selectedIndex = Math.max(0,this._selectedIndex - 1);
                     }
                     if(point.y > this.selectedSymbol.y + this.selectedSymbol.height)
                     {
                        this.selectedIndex = Math.min(lastPageIndex,this._selectedIndex + 1);
                     }
                  }
               }
               else if(this._interactionMode === "precise")
               {
                  symbolWidth = this.selectedSymbol.width + (this.unselectedSymbols[0].width + this._gap) * lastPageIndex;
                  newIndex = Math.round(lastPageIndex * (point.x - this.symbols[0].x) / symbolWidth);
                  if(newIndex < 0)
                  {
                     newIndex = 0;
                  }
                  else if(newIndex >= this._pageCount)
                  {
                     newIndex = lastPageIndex;
                  }
                  this.selectedIndex = newIndex;
               }
               else
               {
                  if(point.x < this.selectedSymbol.x)
                  {
                     this.selectedIndex = Math.max(0,this._selectedIndex - 1);
                  }
                  if(point.x > this.selectedSymbol.x + this.selectedSymbol.width)
                  {
                     this.selectedIndex = Math.min(lastPageIndex,this._selectedIndex + 1);
                  }
               }
            }
            Pool.putPoint(point);
         }
         else
         {
            touch = event.getTouch(this,"began");
            if(!touch)
            {
               return;
            }
            this.touchPointID = touch.id;
         }
      }
   }
}

