package feathers.utils.keyboard
{
   import feathers.core.IFocusDisplayObject;
   import feathers.core.IToggle;
   import feathers.system.DeviceCapabilities;
   import starling.display.Stage;
   import starling.events.Event;
   import starling.events.KeyboardEvent;
   
   public class KeyToSelect
   {
      
      protected var _stage:Stage;
      
      protected var _target:IToggle;
      
      protected var _keyCode:uint = 32;
      
      protected var _cancelKeyCode:uint = 27;
      
      protected var _keyToDeselect:Boolean = false;
      
      protected var _keyLocation:uint = 4294967295;
      
      protected var _isEnabled:Boolean = true;
      
      public function KeyToSelect(target:IToggle = null, keyCode:uint = 32)
      {
         super();
         this.target = target;
         this.keyCode = keyCode;
      }
      
      public function get target() : IToggle
      {
         return this._target;
      }
      
      public function set target(value:IToggle) : void
      {
         if(this._target === value)
         {
            return;
         }
         if(value !== null && !(value is IFocusDisplayObject))
         {
            throw new ArgumentError("Target of KeyToSelect must implement IFocusDisplayObject");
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
            this._target.addEventListener("focusIn",target_focusInHandler);
            this._target.addEventListener("focusOut",target_focusOutHandler);
            this._target.addEventListener("removedFromStage",target_removedFromStageHandler);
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
      
      public function get keyToDeselect() : Boolean
      {
         return this._keyToDeselect;
      }
      
      public function set keyToDeselect(value:Boolean) : void
      {
         this._keyToDeselect = value;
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
      
      protected function target_focusInHandler(event:Event) : void
      {
         this._stage = this._target.stage;
         this._stage.addEventListener("keyDown",stage_keyDownHandler);
      }
      
      protected function target_focusOutHandler(event:Event) : void
      {
         if(this._stage !== null)
         {
            this._stage.removeEventListener("keyDown",stage_keyDownHandler);
            this._stage.removeEventListener("keyUp",stage_keyUpHandler);
            this._stage = null;
         }
      }
      
      protected function target_removedFromStageHandler(event:Event) : void
      {
         if(this._stage !== null)
         {
            this._stage.removeEventListener("keyDown",stage_keyDownHandler);
            this._stage.removeEventListener("keyUp",stage_keyUpHandler);
            this._stage = null;
         }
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
         if(this._keyToDeselect)
         {
            this._target.isSelected = !this._target.isSelected;
         }
         else
         {
            this._target.isSelected = true;
         }
      }
   }
}

