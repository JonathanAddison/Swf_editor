package feathers.skins
{
   import feathers.core.IFeathersControl;
   import feathers.core.IMeasureDisplayObject;
   import feathers.core.IStateContext;
   import feathers.core.IStateObserver;
   import feathers.core.IToggle;
   import flash.errors.IllegalOperationError;
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import starling.display.DisplayObject;
   import starling.display.Image;
   import starling.events.Event;
   import starling.textures.Texture;
   import starling.utils.Pool;
   
   public class ImageSkin extends Image implements IMeasureDisplayObject, IStateObserver
   {
      
      protected var _restrictColor:Boolean = false;
      
      protected var _defaultTexture:Texture;
      
      protected var _disabledTexture:Texture;
      
      protected var _selectedTexture:Texture;
      
      protected var _defaultColor:uint = 16777215;
      
      protected var _disabledColor:uint = 4294967295;
      
      protected var _selectedColor:uint = 4294967295;
      
      protected var _stateContext:IStateContext;
      
      protected var _explicitWidth:Number = NaN;
      
      protected var _explicitHeight:Number = NaN;
      
      protected var _explicitMinWidth:Number = NaN;
      
      protected var _explicitMaxWidth:Number = Infinity;
      
      protected var _explicitMinHeight:Number = NaN;
      
      protected var _explicitMaxHeight:Number = Infinity;
      
      protected var _minTouchWidth:Number = 0;
      
      protected var _minTouchHeight:Number = 0;
      
      protected var _stateToTexture:Object = {};
      
      protected var _stateToColor:Object = {};
      
      public function ImageSkin(defaultTexture:Texture = null)
      {
         super(defaultTexture);
         this._restrictColor = true;
         this.defaultTexture = defaultTexture;
      }
      
      public function get defaultTexture() : Texture
      {
         return this._defaultTexture;
      }
      
      public function set defaultTexture(value:Texture) : void
      {
         if(this._defaultTexture === value)
         {
            return;
         }
         this._defaultTexture = value;
         this.updateTextureFromContext();
      }
      
      public function get disabledTexture() : Texture
      {
         return this._disabledTexture;
      }
      
      public function set disabledTexture(value:Texture) : void
      {
         if(this._disabledTexture === value)
         {
            return;
         }
         this._disabledTexture = value;
         this.updateTextureFromContext();
      }
      
      public function get selectedTexture() : Texture
      {
         return this._selectedTexture;
      }
      
      public function set selectedTexture(value:Texture) : void
      {
         if(this._selectedTexture === value)
         {
            return;
         }
         this._selectedTexture = value;
         this.updateTextureFromContext();
      }
      
      override public function set color(value:uint) : void
      {
         if(this._restrictColor)
         {
            throw new IllegalOperationError("To set the color of an ImageSkin, use defaultColor or setColorForState().");
         }
         this.$color = value;
      }
      
      protected function set $color(value:uint) : void
      {
         super.color = value;
      }
      
      public function get defaultColor() : uint
      {
         return this._defaultColor;
      }
      
      public function set defaultColor(value:uint) : void
      {
         if(this._defaultColor == value)
         {
            return;
         }
         this._defaultColor = value;
         this.updateColorFromContext();
      }
      
      public function get disabledColor() : uint
      {
         return this._disabledColor;
      }
      
      public function set disabledColor(value:uint) : void
      {
         if(this._disabledColor == value)
         {
            return;
         }
         this._disabledColor = value;
         this.updateColorFromContext();
      }
      
      public function get selectedColor() : uint
      {
         return this._selectedColor;
      }
      
      public function set selectedColor(value:uint) : void
      {
         if(this._selectedColor == value)
         {
            return;
         }
         this._selectedColor = value;
         this.updateColorFromContext();
      }
      
      public function get stateContext() : IStateContext
      {
         return this._stateContext;
      }
      
      public function set stateContext(value:IStateContext) : void
      {
         if(this._stateContext === value)
         {
            return;
         }
         if(this._stateContext)
         {
            this._stateContext.removeEventListener("stageChange",stateContext_stageChangeHandler);
         }
         this._stateContext = value;
         if(this._stateContext)
         {
            this._stateContext.addEventListener("stageChange",stateContext_stageChangeHandler);
         }
         this.updateTextureFromContext();
         this.updateColorFromContext();
      }
      
      public function get explicitWidth() : Number
      {
         return this._explicitWidth;
      }
      
      override public function set width(value:Number) : void
      {
         if(this._explicitWidth == value)
         {
            return;
         }
         if(value !== value && this._explicitWidth !== this._explicitWidth)
         {
            return;
         }
         this._explicitWidth = value;
         if(value === value)
         {
            super.width = value;
         }
         else if(this.texture !== null)
         {
            this.scaleX = 1;
            this.readjustSize(this.texture.frameWidth);
         }
         else
         {
            this.readjustSize();
         }
         this.dispatchEventWith("resize");
      }
      
      public function get explicitHeight() : Number
      {
         return this._explicitHeight;
      }
      
      override public function set height(value:Number) : void
      {
         if(this._explicitHeight == value)
         {
            return;
         }
         if(value !== value && this._explicitHeight !== this._explicitHeight)
         {
            return;
         }
         this._explicitHeight = value;
         if(value === value)
         {
            super.height = value;
         }
         else if(this.texture !== null)
         {
            this.scaleY = 1;
            this.readjustSize(-1,this.texture.frameHeight);
         }
         else
         {
            this.readjustSize();
         }
         this.dispatchEventWith("resize");
      }
      
      public function get explicitMinWidth() : Number
      {
         return this._explicitMinWidth;
      }
      
      public function get minWidth() : Number
      {
         if(this._explicitMinWidth === this._explicitMinWidth)
         {
            return this._explicitMinWidth;
         }
         return 0;
      }
      
      public function set minWidth(value:Number) : void
      {
         if(this._explicitMinWidth == value)
         {
            return;
         }
         if(value !== value && this._explicitMinWidth !== this._explicitMinWidth)
         {
            return;
         }
         this._explicitMinWidth = value;
         this.dispatchEventWith("resize");
      }
      
      public function get explicitMaxWidth() : Number
      {
         return this._explicitMaxWidth;
      }
      
      public function get maxWidth() : Number
      {
         return this._explicitMaxWidth;
      }
      
      public function set maxWidth(value:Number) : void
      {
         if(this._explicitMaxWidth == value)
         {
            return;
         }
         if(value !== value && this._explicitMaxWidth !== this._explicitMaxWidth)
         {
            return;
         }
         this._explicitMaxWidth = value;
         this.dispatchEventWith("resize");
      }
      
      public function get explicitMinHeight() : Number
      {
         return this._explicitMinHeight;
      }
      
      public function get minHeight() : Number
      {
         if(this._explicitMinHeight === this._explicitMinHeight)
         {
            return this._explicitMinHeight;
         }
         return 0;
      }
      
      public function set minHeight(value:Number) : void
      {
         if(this._explicitMinHeight == value)
         {
            return;
         }
         if(value !== value && this._explicitMinHeight !== this._explicitMinHeight)
         {
            return;
         }
         this._explicitMinHeight = value;
         this.dispatchEventWith("resize");
      }
      
      public function get explicitMaxHeight() : Number
      {
         return this._explicitMaxHeight;
      }
      
      public function get maxHeight() : Number
      {
         return this._explicitMaxHeight;
      }
      
      public function set maxHeight(value:Number) : void
      {
         if(this._explicitMaxHeight == value)
         {
            return;
         }
         if(value !== value && this._explicitMaxHeight !== this._explicitMaxHeight)
         {
            return;
         }
         this._explicitMaxHeight = value;
         this.dispatchEventWith("resize");
      }
      
      public function get minTouchWidth() : Number
      {
         return this._minTouchWidth;
      }
      
      public function set minTouchWidth(value:Number) : void
      {
         this._minTouchWidth = value;
      }
      
      public function get minTouchHeight() : Number
      {
         return this._minTouchHeight;
      }
      
      public function set minTouchHeight(value:Number) : void
      {
         this._minTouchHeight = value;
      }
      
      public function getTextureForState(state:String) : Texture
      {
         return this._stateToTexture[state] as Texture;
      }
      
      public function setTextureForState(state:String, texture:Texture) : void
      {
         if(texture !== null)
         {
            this._stateToTexture[state] = texture;
         }
         else
         {
            delete this._stateToTexture[state];
         }
         this.updateTextureFromContext();
      }
      
      public function getColorForState(state:String) : uint
      {
         if(state in this._stateToColor)
         {
            return this._stateToColor[state] as uint;
         }
         return 4294967295;
      }
      
      public function setColorForState(state:String, color:uint) : void
      {
         if(color != 4294967295)
         {
            this._stateToColor[state] = color;
         }
         else
         {
            delete this._stateToColor[state];
         }
         this.updateColorFromContext();
      }
      
      override public function readjustSize(width:Number = -1, height:Number = -1) : void
      {
         super.readjustSize(width,height);
         if(this._explicitWidth === this._explicitWidth)
         {
            super.width = this._explicitWidth;
         }
         if(this._explicitHeight === this._explicitHeight)
         {
            super.height = this._explicitHeight;
         }
      }
      
      override public function hitTest(localPoint:Point) : DisplayObject
      {
         var rect:Rectangle = null;
         var difference:Number = NaN;
         var result:Boolean = false;
         if(this._minTouchWidth > 0 || this._minTouchHeight > 0)
         {
            if(!this.visible || !this.touchable)
            {
               return null;
            }
            if(this.mask && !this.hitTestMask(localPoint))
            {
               return null;
            }
            rect = Pool.getRectangle();
            this.getBounds(this,rect);
            if(rect.width < this._minTouchWidth)
            {
               difference = this._minTouchWidth - rect.width;
               rect.width += difference;
               rect.x -= difference / 2;
            }
            if(rect.height < this._minTouchHeight)
            {
               difference = this._minTouchHeight - rect.height;
               rect.height += difference;
               rect.y -= difference / 2;
            }
            result = rect.containsPoint(localPoint);
            Pool.putRectangle(rect);
            return result ? this : null;
         }
         return super.hitTest(localPoint);
      }
      
      protected function updateTextureFromContext() : void
      {
         var texture:Texture = null;
         if(this._stateContext === null)
         {
            texture = this._defaultTexture;
         }
         else
         {
            texture = this._stateToTexture[this._stateContext.currentState] as Texture;
            if(texture === null && this._disabledTexture !== null && this._stateContext is IFeathersControl && !IFeathersControl(this._stateContext).isEnabled)
            {
               texture = this._disabledTexture;
            }
            if(texture === null && this._selectedTexture !== null && this._stateContext is IToggle && Boolean(IToggle(this._stateContext).isSelected))
            {
               texture = this._selectedTexture;
            }
            if(texture === null)
            {
               texture = this._defaultTexture;
            }
         }
         this.texture = texture;
      }
      
      protected function updateColorFromContext() : void
      {
         if(this._stateContext === null)
         {
            if(this._defaultColor != 4294967295)
            {
               this.$color = this._defaultColor;
            }
            return;
         }
         var color:* = 4294967295;
         var currentState:String = this._stateContext.currentState;
         if(currentState in this._stateToColor)
         {
            color = this._stateToColor[currentState] as uint;
         }
         if(color == 4294967295 && this._disabledColor != 4294967295 && this._stateContext is IFeathersControl && !IFeathersControl(this._stateContext).isEnabled)
         {
            color = this._disabledColor;
         }
         if(color == 4294967295 && this._selectedColor != 4294967295 && this._stateContext is IToggle && Boolean(IToggle(this._stateContext).isSelected))
         {
            color = this._selectedColor;
         }
         if(color == 4294967295)
         {
            color = this._defaultColor;
         }
         if(color != 4294967295)
         {
            this.$color = color;
         }
      }
      
      protected function stateContext_stageChangeHandler(event:Event) : void
      {
         this.updateTextureFromContext();
         this.updateColorFromContext();
      }
   }
}

