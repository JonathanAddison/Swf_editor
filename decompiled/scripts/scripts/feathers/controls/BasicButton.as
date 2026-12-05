package feathers.controls
{
   import feathers.core.FeathersControl;
   import feathers.core.IFeathersControl;
   import feathers.core.IMeasureDisplayObject;
   import feathers.core.IStateContext;
   import feathers.core.IStateObserver;
   import feathers.core.IValidating;
   import feathers.skins.IStyleProvider;
   import feathers.utils.skins.resetFluidChildDimensionsForMeasurement;
   import feathers.utils.touch.TapToTrigger;
   import feathers.utils.touch.TouchToState;
   import flash.geom.Point;
   import starling.display.DisplayObject;
   
   public class BasicButton extends FeathersControl implements IStateContext
   {
      
      public static var globalStyleProvider:IStyleProvider;
      
      private static const HELPER_POINT:Point = new Point();
      
      protected var touchToState:TouchToState;
      
      protected var tapToTrigger:TapToTrigger;
      
      protected var _currentState:String = "up";
      
      protected var currentSkin:DisplayObject;
      
      protected var _keepDownStateOnRollOut:Boolean = false;
      
      protected var _defaultSkin:DisplayObject;
      
      protected var _stateToSkin:Object = {};
      
      protected var _explicitSkinWidth:Number;
      
      protected var _explicitSkinHeight:Number;
      
      protected var _explicitSkinMinWidth:Number;
      
      protected var _explicitSkinMinHeight:Number;
      
      protected var _explicitSkinMaxWidth:Number;
      
      protected var _explicitSkinMaxHeight:Number;
      
      public function BasicButton()
      {
         super();
         this.isQuickHitAreaEnabled = true;
      }
      
      override protected function get defaultStyleProvider() : IStyleProvider
      {
         return BasicButton.globalStyleProvider;
      }
      
      public function get currentState() : String
      {
         return this._currentState;
      }
      
      override public function set isEnabled(value:Boolean) : void
      {
         if(this._isEnabled === value)
         {
            return;
         }
         super.isEnabled = value;
         if(this._isEnabled)
         {
            if(this._currentState === "disabled")
            {
               this.changeState("up");
            }
         }
         else
         {
            this.changeState("disabled");
         }
      }
      
      public function get keepDownStateOnRollOut() : Boolean
      {
         return this._keepDownStateOnRollOut;
      }
      
      public function set keepDownStateOnRollOut(value:Boolean) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            return;
         }
         this._keepDownStateOnRollOut = value;
         if(this.touchToState !== null)
         {
            this.touchToState.keepDownStateOnRollOut = value;
         }
      }
      
      public function get defaultSkin() : DisplayObject
      {
         return this._defaultSkin;
      }
      
      public function set defaultSkin(value:DisplayObject) : void
      {
         if(this.processStyleRestriction(arguments.callee))
         {
            if(value !== null)
            {
               value.dispose();
            }
            return;
         }
         if(this._defaultSkin === value)
         {
            return;
         }
         if(this._defaultSkin !== null && this.currentSkin === this._defaultSkin)
         {
            this.removeCurrentSkin(this._defaultSkin);
            this.currentSkin = null;
         }
         this._defaultSkin = value;
         this.invalidate("styles");
      }
      
      public function get upSkin() : DisplayObject
      {
         return this.getSkinForState("up");
      }
      
      public function set upSkin(value:DisplayObject) : void
      {
         this.setSkinForState("up",value);
      }
      
      public function get downSkin() : DisplayObject
      {
         return this.getSkinForState("down");
      }
      
      public function set downSkin(value:DisplayObject) : void
      {
         this.setSkinForState("down",value);
      }
      
      public function get hoverSkin() : DisplayObject
      {
         return this.getSkinForState("hover");
      }
      
      public function set hoverSkin(value:DisplayObject) : void
      {
         this.setSkinForState("hover",value);
      }
      
      public function get disabledSkin() : DisplayObject
      {
         return this.getSkinForState("disabled");
      }
      
      public function set disabledSkin(value:DisplayObject) : void
      {
         this.setSkinForState("disabled",value);
      }
      
      public function getSkinForState(state:String) : DisplayObject
      {
         return this._stateToSkin[state] as DisplayObject;
      }
      
      public function setSkinForState(state:String, skin:DisplayObject) : void
      {
         var key:String = "setSkinForState--" + state;
         if(this.processStyleRestriction(key))
         {
            if(skin !== null)
            {
               skin.dispose();
            }
            return;
         }
         var oldSkin:DisplayObject = this._stateToSkin[state] as DisplayObject;
         if(oldSkin !== null && this.currentSkin === oldSkin)
         {
            this.removeCurrentSkin(oldSkin);
            this.currentSkin = null;
         }
         if(skin !== null)
         {
            this._stateToSkin[state] = skin;
         }
         else
         {
            delete this._stateToSkin[state];
         }
         this.invalidate("styles");
      }
      
      override public function dispose() : void
      {
         var skin:DisplayObject = null;
         if(this._defaultSkin !== null && this._defaultSkin.parent !== this)
         {
            this._defaultSkin.dispose();
         }
         for(var state:String in this._stateToSkin)
         {
            skin = this._stateToSkin[state] as DisplayObject;
            if(skin !== null && skin.parent !== this)
            {
               skin.dispose();
            }
         }
         if(this.touchToState !== null)
         {
            this.touchToState.target = null;
         }
         if(this.tapToTrigger !== null)
         {
            this.tapToTrigger.target = null;
         }
         super.dispose();
      }
      
      override protected function initialize() : void
      {
         super.initialize();
         if(!this.touchToState)
         {
            this.touchToState = new TouchToState(this,this.changeState);
         }
         this.touchToState.keepDownStateOnRollOut = this._keepDownStateOnRollOut;
         if(!this.tapToTrigger)
         {
            this.tapToTrigger = new TapToTrigger(this);
         }
      }
      
      override protected function draw() : void
      {
         var stylesInvalid:Boolean = this.isInvalid("styles");
         var stateInvalid:Boolean = this.isInvalid("state");
         var sizeInvalid:Boolean = this.isInvalid("size");
         if(stylesInvalid || stateInvalid)
         {
            this.refreshTriggeredEvents();
            this.refreshSkin();
         }
         this.autoSizeIfNeeded();
         this.scaleSkin();
      }
      
      protected function autoSizeIfNeeded() : Boolean
      {
         var needsWidth:Boolean = this._explicitWidth !== this._explicitWidth;
         var needsHeight:Boolean = this._explicitHeight !== this._explicitHeight;
         var needsMinWidth:Boolean = this._explicitMinWidth !== this._explicitMinWidth;
         var needsMinHeight:Boolean = this._explicitMinHeight !== this._explicitMinHeight;
         if(!needsWidth && !needsHeight && !needsMinWidth && !needsMinHeight)
         {
            return false;
         }
         resetFluidChildDimensionsForMeasurement(this.currentSkin,this._explicitWidth,this._explicitHeight,this._explicitMinWidth,this._explicitMinHeight,this._explicitMaxWidth,this._explicitMaxHeight,this._explicitSkinWidth,this._explicitSkinHeight,this._explicitSkinMinWidth,this._explicitSkinMinHeight,this._explicitSkinMaxWidth,this._explicitSkinMaxHeight);
         var measureSkin:IMeasureDisplayObject = this.currentSkin as IMeasureDisplayObject;
         if(this.currentSkin is IValidating)
         {
            IValidating(this.currentSkin).validate();
         }
         var newMinWidth:Number = this._explicitMinWidth;
         if(needsMinWidth)
         {
            if(measureSkin !== null)
            {
               newMinWidth = measureSkin.minWidth;
            }
            else if(this.currentSkin !== null)
            {
               newMinWidth = this._explicitSkinMinWidth;
            }
            else
            {
               newMinWidth = 0;
            }
         }
         var newMinHeight:Number = this._explicitMinHeight;
         if(needsMinHeight)
         {
            if(measureSkin !== null)
            {
               newMinHeight = measureSkin.minHeight;
            }
            else if(this.currentSkin !== null)
            {
               newMinHeight = this._explicitSkinMinHeight;
            }
            else
            {
               newMinHeight = 0;
            }
         }
         var newWidth:Number = this._explicitWidth;
         if(needsWidth)
         {
            if(this.currentSkin !== null)
            {
               newWidth = this.currentSkin.width;
            }
            else
            {
               newWidth = 0;
            }
         }
         var newHeight:Number = this._explicitHeight;
         if(needsHeight)
         {
            if(this.currentSkin !== null)
            {
               newHeight = this.currentSkin.height;
            }
            else
            {
               newHeight = 0;
            }
         }
         return this.saveMeasurements(newWidth,newHeight,newMinWidth,newMinHeight);
      }
      
      protected function refreshSkin() : void
      {
         var measureSkin:IMeasureDisplayObject = null;
         var oldSkin:DisplayObject = this.currentSkin;
         this.currentSkin = this.getCurrentSkin();
         if(this.currentSkin !== oldSkin)
         {
            this.removeCurrentSkin(oldSkin);
            if(this.currentSkin !== null)
            {
               if(this.currentSkin is IFeathersControl)
               {
                  IFeathersControl(this.currentSkin).initializeNow();
               }
               if(this.currentSkin is IMeasureDisplayObject)
               {
                  measureSkin = IMeasureDisplayObject(this.currentSkin);
                  this._explicitSkinWidth = measureSkin.explicitWidth;
                  this._explicitSkinHeight = measureSkin.explicitHeight;
                  this._explicitSkinMinWidth = measureSkin.explicitMinWidth;
                  this._explicitSkinMinHeight = measureSkin.explicitMinHeight;
                  this._explicitSkinMaxWidth = measureSkin.explicitMaxWidth;
                  this._explicitSkinMaxHeight = measureSkin.explicitMaxHeight;
               }
               else
               {
                  this._explicitSkinWidth = this.currentSkin.width;
                  this._explicitSkinHeight = this.currentSkin.height;
                  this._explicitSkinMinWidth = this._explicitSkinWidth;
                  this._explicitSkinMinHeight = this._explicitSkinHeight;
                  this._explicitSkinMaxWidth = this._explicitSkinWidth;
                  this._explicitSkinMaxHeight = this._explicitSkinHeight;
               }
               if(this.currentSkin is IStateObserver)
               {
                  IStateObserver(this.currentSkin).stateContext = this;
               }
               this.addChildAt(this.currentSkin,0);
            }
         }
      }
      
      protected function getCurrentSkin() : DisplayObject
      {
         var result:DisplayObject = this._stateToSkin[this._currentState] as DisplayObject;
         if(result !== null)
         {
            return result;
         }
         return this._defaultSkin;
      }
      
      protected function scaleSkin() : void
      {
         if(!this.currentSkin)
         {
            return;
         }
         this.currentSkin.x = 0;
         this.currentSkin.y = 0;
         if(this.currentSkin.width != this.actualWidth)
         {
            this.currentSkin.width = this.actualWidth;
         }
         if(this.currentSkin.height != this.actualHeight)
         {
            this.currentSkin.height = this.actualHeight;
         }
         if(this.currentSkin is IValidating)
         {
            IValidating(this.currentSkin).validate();
         }
      }
      
      protected function removeCurrentSkin(skin:DisplayObject) : void
      {
         var measureSkin:IMeasureDisplayObject = null;
         if(skin === null)
         {
            return;
         }
         if(skin is IStateObserver)
         {
            IStateObserver(skin).stateContext = null;
         }
         if(skin.parent === this)
         {
            skin.width = this._explicitSkinWidth;
            skin.height = this._explicitSkinHeight;
            if(skin is IMeasureDisplayObject)
            {
               measureSkin = IMeasureDisplayObject(skin);
               measureSkin.minWidth = this._explicitSkinMinWidth;
               measureSkin.minHeight = this._explicitSkinMinHeight;
               measureSkin.maxWidth = this._explicitSkinMaxWidth;
               measureSkin.maxHeight = this._explicitSkinMaxHeight;
            }
            this.removeChild(skin,false);
         }
      }
      
      protected function refreshTriggeredEvents() : void
      {
         this.tapToTrigger.isEnabled = this._isEnabled;
      }
      
      protected function changeState(state:String) : void
      {
         if(!this._isEnabled)
         {
            state = "disabled";
         }
         if(this._currentState === state)
         {
            return;
         }
         this._currentState = state;
         this.invalidate("state");
         this.dispatchEventWith("stageChange");
      }
   }
}

