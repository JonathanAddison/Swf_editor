package feathers.utils.keyboard
{
   import feathers.core.IFocusDisplayObject;
   import feathers.core.IStateContext;
   import feathers.system.DeviceCapabilities;
   import starling.display.Stage;
   import starling.events.Event;
   import starling.events.KeyboardEvent;
   
   public class KeyToState
   {
      
      protected var _stage:Stage;
      
      protected var _hasFocus:Boolean = false;
      
      protected var _target:IFocusDisplayObject;
      
      protected var _callback:Function;
      
      protected var _keyCode:uint = 32;
      
      protected var _cancelKeyCode:uint = 27;
      
      protected var _keyLocation:uint = 4294967295;
      
      protected var _isEnabled:Boolean = true;
      
      protected var _currentState:String = "up";
      
      protected var _upState:String = "up";
      
      protected var _downState:String = "down";
      
      public function KeyToState(target:IFocusDisplayObject = null, callback:Function = null)
      {
         super();
         this.target = target;
         this.callback = callback;
      }
      
      public function get target() : IFocusDisplayObject
      {
         return this._target;
      }
      
      public function set target(value:IFocusDisplayObject) : void
      {
         if(this._target === value)
         {
            return;
         }
         if(value !== null && !(value is IFocusDisplayObject))
         {
            throw new ArgumentError("Target of KeyToState must implement IFocusDisplayObject");
         }
         if(this._stage !== null)
         {
            this._stage.removeEventListener("keyDown",stage_keyDownHandler);
            this._stage.removeEventListener("keyUp",stage_keyUpHandler);
            this._stage = null;
         }
         if(this._target !== null)
         {
            this._target.removeEventListener("focusIn",target_focusInHandler);
            this._target.removeEventListener("focusOut",target_focusOutHandler);
            this._target.removeEventListener("removedFromStage",target_removedFromStageHandler);
         }
         this._target = value;
         if(this._target !== null)
         {
            this._currentState = this._upState;
            this._target.addEventListener("focusIn",target_focusInHandler);
            this._target.addEventListener("focusOut",target_focusOutHandler);
            this._target.addEventListener("removedFromStage",target_removedFromStageHandler);
         }
      }
      
      public function get callback() : Function
      {
         return this._callback;
      }
      
      public function set callback(value:Function) : void
      {
         if(this._callback === value)
         {
            return;
         }
         this._callback = value;
         if(this._callback !== null)
         {
            this._callback(this._currentState);
         }
      }
      
      public function get keyCode() : uint
      {
         return this._keyCode;
      }
      
      public function set keyCode(value:uint) : void
      {
         this._keyCode = value;
      }
      
      public function get cancelKeyCode() : uint
      {
         return this._cancelKeyCode;
      }
      
      public function set cancelKeyCode(value:uint) : void
      {
         this._cancelKeyCode = value;
      }
      
      public function get keyLocation() : uint
      {
         return this._keyLocation;
      }
      
      public function set keyLocation(value:uint) : void
      {
         this._keyLocation = value;
      }
      
      public function get isEnabled() : Boolean
      {
         return this._isEnabled;
      }
      
      public function set isEnabled(value:Boolean) : void
      {
         this._isEnabled = value;
      }
      
      public function get currentState() : String
      {
         return this._currentState;
      }
      
      public function get upState() : String
      {
         return this._upState;
      }
      
      public function set upState(value:String) : void
      {
         this._upState = value;
      }
      
      public function get downState() : String
      {
         return this._downState;
      }
      
      public function set downState(value:String) : void
      {
         this._downState = value;
      }
      
      protected function changeState(value:String) : void
      {
         var oldState:String = this._currentState;
         if(this._target is IStateContext)
         {
            oldState = IStateContext(this._target).currentState;
         }
         this._currentState = value;
         if(oldState === value)
         {
            return;
         }
         if(this._callback !== null)
         {
            this._callback(value);
         }
      }
      
      protected function focusOut() : void
      {
         this._hasFocus = false;
         if(this._stage !== null)
         {
            this._stage.removeEventListener("keyDown",stage_keyDownHandler);
            this._stage.removeEventListener("keyUp",stage_keyUpHandler);
            this._stage = null;
         }
         this.changeState(this._upState);
      }
      
      protected function target_focusInHandler(event:Event) : void
      {
         this._hasFocus = true;
         this._stage = this._target.stage;
         this._stage.addEventListener("keyDown",stage_keyDownHandler);
      }
      
      protected function target_focusOutHandler(event:Event) : void
      {
         this.focusOut();
      }
      
      protected function target_removedFromStageHandler(event:Event) : void
      {
         this.focusOut();
      }
      
      protected function stage_keyDownHandler(event:KeyboardEvent) : void
      {
         if(!this._isEnabled)
         {
            return;
         }
         if(event.keyCode == this._cancelKeyCode)
         {
            this._stage.removeEventListener("keyUp",stage_keyUpHandler);
            this.changeState(this._upState);
            return;
         }
         if(event.keyCode != this._keyCode)
         {
            return;
         }
         if(this._keyLocation != 4294967295 && !(event.keyLocation == this._keyLocation || this._keyLocation == 4 && DeviceCapabilities.simulateDPad))
         {
            return;
         }
         this._stage.addEventListener("keyUp",stage_keyUpHandler);
         this.changeState(this._downState);
      }
      
      protected function stage_keyUpHandler(event:KeyboardEvent) : void
      {
         if(!this._isEnabled)
         {
            return;
         }
         if(event.keyCode != this._keyCode)
         {
            return;
         }
         if(this._keyLocation != 4294967295 && !(event.keyLocation == this._keyLocation || this._keyLocation == 4 && DeviceCapabilities.simulateDPad))
         {
            return;
         }
         var stage:Stage = Stage(event.currentTarget);
         stage.removeEventListener("keyUp",stage_keyUpHandler);
         if(this._stage !== stage)
         {
            return;
         }
         this.changeState(this._upState);
      }
   }
}

