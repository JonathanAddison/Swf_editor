package feathers.utils.touch
{
   import flash.geom.Point;
   import flash.utils.getTimer;
   import starling.display.DisplayObject;
   import starling.display.DisplayObjectContainer;
   import starling.display.Stage;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   import starling.utils.Pool;
   
   public class LongPress
   {
      
      protected var _target:DisplayObject;
      
      protected var _longPressDuration:Number = 0.5;
      
      protected var _touchPointID:int = -1;
      
      protected var _touchLastGlobalPosition:Point = new Point();
      
      protected var _touchBeginTime:int;
      
      protected var _isEnabled:Boolean = true;
      
      protected var _tapToTrigger:TapToTrigger;
      
      protected var _tapToSelect:TapToSelect;
      
      protected var _customHitTest:Function;
      
      public function LongPress(target:DisplayObject = null)
      {
         super();
         this.target = target;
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
         if(this._target)
         {
            this._target.removeEventListener("touch",target_touchHandler);
            this._target.removeEventListener("enterFrame",target_enterFrameHandler);
         }
         this._target = value;
         if(this._target)
         {
            this._touchPointID = -1;
            this._target.addEventListener("touch",target_touchHandler);
         }
      }
      
      public function get longPressDuration() : Number
      {
         return this._longPressDuration;
      }
      
      public function set longPressDuration(value:Number) : void
      {
         this._longPressDuration = value;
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
      
      public function get tapToTrigger() : TapToTrigger
      {
         return this._tapToTrigger;
      }
      
      public function set tapToTrigger(value:TapToTrigger) : void
      {
         this._tapToTrigger = value;
      }
      
      public function get tapToSelect() : TapToSelect
      {
         return this._tapToSelect;
      }
      
      public function set tapToSelect(value:TapToSelect) : void
      {
         this._tapToSelect = value;
      }
      
      public function get customHitTest() : Function
      {
         return this._customHitTest;
      }
      
      public function set customHitTest(value:Function) : void
      {
         this._customHitTest = value;
      }
      
      protected function target_touchHandler(event:TouchEvent) : void
      {
         var touch:Touch = null;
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
            if(touch.phase == "moved")
            {
               this._touchLastGlobalPosition.x = touch.globalX;
               this._touchLastGlobalPosition.y = touch.globalY;
            }
            else if(touch.phase == "ended")
            {
               this._target.removeEventListener("enterFrame",target_enterFrameHandler);
               if(this._tapToTrigger)
               {
                  this._tapToTrigger.isEnabled = true;
               }
               if(this._tapToSelect)
               {
                  this._tapToSelect.isEnabled = true;
               }
               this._touchPointID = -1;
            }
            return;
         }
         touch = event.getTouch(DisplayObject(this._target),"began");
         if(!touch)
         {
            return;
         }
         if(this._customHitTest !== null)
         {
            point = Pool.getPoint();
            touch.getLocation(DisplayObject(this._target),point);
            isInBounds = this._customHitTest(point);
            Pool.putPoint(point);
            if(!isInBounds)
            {
               return;
            }
         }
         this._touchPointID = touch.id;
         this._touchLastGlobalPosition.x = touch.globalX;
         this._touchLastGlobalPosition.y = touch.globalY;
         this._touchBeginTime = getTimer();
         this._target.addEventListener("enterFrame",target_enterFrameHandler);
      }
      
      protected function target_enterFrameHandler(event:Event) : void
      {
         var stage:Stage = null;
         var isInBounds:Boolean = false;
         var accumulatedTime:Number = (getTimer() - this._touchBeginTime) / 1000;
         if(accumulatedTime >= this._longPressDuration)
         {
            this._target.removeEventListener("enterFrame",target_enterFrameHandler);
            stage = this._target.stage;
            if(this._target is DisplayObjectContainer)
            {
               isInBounds = Boolean(DisplayObjectContainer(this._target).contains(stage.hitTest(this._touchLastGlobalPosition)));
            }
            else
            {
               isInBounds = this._target === stage.hitTest(this._touchLastGlobalPosition);
            }
            if(isInBounds)
            {
               if(this._tapToTrigger)
               {
                  this._tapToTrigger.isEnabled = false;
               }
               if(this._tapToSelect)
               {
                  this._tapToSelect.isEnabled = false;
               }
               this._target.dispatchEventWith("longPress");
            }
         }
      }
   }
}

