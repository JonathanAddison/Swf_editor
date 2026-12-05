package feathers.utils.touch
{
   import flash.geom.Point;
   import starling.display.DisplayObject;
   import starling.display.DisplayObjectContainer;
   import starling.display.Stage;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   import starling.utils.Pool;
   
   public class TapToEvent
   {
      
      protected var _target:DisplayObject;
      
      protected var _eventType:String = null;
      
      protected var _touchPointID:int = -1;
      
      protected var _isEnabled:Boolean = true;
      
      protected var _tapCount:int = -1;
      
      protected var _customHitTest:Function;
      
      public function TapToEvent(target:DisplayObject = null, eventType:String = null)
      {
         super();
         this.target = target;
         this.eventType = eventType;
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
         }
         this._target = value;
         if(this._target)
         {
            this._touchPointID = -1;
            this._target.addEventListener("touch",target_touchHandler);
         }
      }
      
      public function get eventType() : String
      {
         return this._eventType;
      }
      
      public function set eventType(value:String) : void
      {
         this._eventType = value;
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
      
      public function get tapCount() : int
      {
         return this._tapCount;
      }
      
      public function set tapCount(value:int) : void
      {
         this._tapCount = value;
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
            if(touch.phase == "ended")
            {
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
                  Pool.putPoint(point);
                  if(isInBounds && (this._tapCount == -1 || this._tapCount == touch.tapCount))
                  {
                     this._target.dispatchEventWith(this._eventType);
                  }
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
      }
   }
}

