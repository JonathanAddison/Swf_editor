package feathers.utils.touch
{
   import feathers.core.IStateContext;
   import flash.geom.Point;
   import starling.display.DisplayObject;
   import starling.display.DisplayObjectContainer;
   import starling.display.Stage;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   import starling.utils.Pool;
   
   public class TouchToState
   {
      
      protected var _target:DisplayObject;
      
      protected var _callback:Function;
      
      protected var _currentState:String = "up";
      
      protected var _upState:String = "up";
      
      protected var _downState:String = "down";
      
      protected var _hoverState:String = "hover";
      
      protected var _touchPointID:int = -1;
      
      protected var _isEnabled:Boolean = true;
      
      protected var _customHitTest:Function;
      
      protected var _hoverBeforeBegan:Boolean = false;
      
      protected var _keepDownStateOnRollOut:Boolean = false;
      
      public function TouchToState(target:DisplayObject = null, callback:Function = null)
      {
         super();
         this.target = target;
         this.callback = callback;
      }
      
      public function get target() : DisplayObject
      {
         return this._target;
      }
      
      public function set target(value:DisplayObject) : void
      {
         if(this._target == value)
         {
            return;
         }
         if(this._target !== null)
         {
            this._target.removeEventListener("touch",target_touchHandler);
            this._target.removeEventListener("removedFromStage",target_removedFromStageHandler);
         }
         this._target = value;
         if(this._target !== null)
         {
            this._touchPointID = -1;
            this._currentState = this._upState;
            this._target.addEventListener("touch",target_touchHandler);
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
      
      public function get hoverState() : String
      {
         return this._hoverState;
      }
      
      public function set hoverState(value:String) : void
      {
         this._hoverState = value;
      }
      
      public function get isEnabled() : Boolean
      {
         return this._isEnabled;
      }
      
      public function set isEnabled(value:Boolean) : void
      {
         if(this._isEnabled === value)
         {
            return;
         }
         this._isEnabled = value;
         if(!value)
         {
            this._touchPointID = -1;
         }
      }
      
      public function get customHitTest() : Function
      {
         return this._customHitTest;
      }
      
      public function set customHitTest(value:Function) : void
      {
         this._customHitTest = value;
      }
      
      public function get keepDownStateOnRollOut() : Boolean
      {
         return this._keepDownStateOnRollOut;
      }
      
      public function set keepDownStateOnRollOut(value:Boolean) : void
      {
         this._keepDownStateOnRollOut = value;
      }
      
      protected function handleCustomHitTest(touch:Touch) : Boolean
      {
         if(this._customHitTest === null)
         {
            return true;
         }
         var point:Point = Pool.getPoint();
         touch.getLocation(DisplayObject(this._target),point);
         var isInBounds:Boolean = this._customHitTest(point);
         Pool.putPoint(point);
         return isInBounds;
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
      
      protected function resetTouchState() : void
      {
         this._hoverBeforeBegan = false;
         this._touchPointID = -1;
         this.changeState(this._upState);
      }
      
      protected function target_removedFromStageHandler(event:Event) : void
      {
         this.resetTouchState();
      }
      
      protected function target_touchHandler(event:TouchEvent) : void
      {
         var touch:Touch = null;
         var stage:Stage = null;
         var point:Point = null;
         var isInBounds:Boolean = false;
         if(!this._isEnabled)
         {
            this._touchPointID = -1;
            return;
         }
         if(this._touchPointID >= 0)
         {
            touch = event.getTouch(this._target,null,this._touchPointID);
            if(!touch)
            {
               return;
            }
            stage = this._target.stage;
            if(stage !== null)
            {
               point = Pool.getPoint();
               touch.getLocation(stage,point);
               if(this._target is DisplayObjectContainer)
               {
                  isInBounds = Boolean(DisplayObjectContainer(this._target).contains(stage.hitTest(point)));
               }
               else
               {
                  isInBounds = this._target === stage.hitTest(point);
               }
               if(isInBounds)
               {
                  isInBounds = this.handleCustomHitTest(touch);
               }
               Pool.putPoint(point);
               if(touch.phase === "moved")
               {
                  if(this._keepDownStateOnRollOut)
                  {
                     return;
                  }
                  if(isInBounds)
                  {
                     this.changeState(this._downState);
                     return;
                  }
                  this.changeState(this._upState);
                  return;
               }
               if(touch.phase === "ended")
               {
                  if(isInBounds && this._hoverBeforeBegan)
                  {
                     this._touchPointID = -1;
                     this.changeState(this._hoverState);
                  }
                  else
                  {
                     this.resetTouchState();
                  }
                  return;
               }
            }
         }
         else
         {
            touch = event.getTouch(this._target,"began");
            if(touch !== null && this.handleCustomHitTest(touch))
            {
               this.changeState(this._downState);
               this._touchPointID = touch.id;
               return;
            }
            touch = event.getTouch(this._target,"hover");
            if(touch !== null && this.handleCustomHitTest(touch))
            {
               this._hoverBeforeBegan = true;
               this.changeState(this._hoverState);
               return;
            }
            this.changeState(this._upState);
         }
      }
   }
}

