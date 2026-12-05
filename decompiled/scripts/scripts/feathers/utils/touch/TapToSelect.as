package feathers.utils.touch
{
   import feathers.core.IToggle;
   import flash.geom.Point;
   import starling.display.DisplayObject;
   import starling.display.DisplayObjectContainer;
   import starling.display.Stage;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   import starling.utils.Pool;
   
   public class TapToSelect
   {
      
      protected var _target:IToggle;
      
      protected var _touchPointID:int = -1;
      
      protected var _isEnabled:Boolean = true;
      
      protected var _tapToDeselect:Boolean = false;
      
      protected var _customHitTest:Function;
      
      public function TapToSelect(target:IToggle = null)
      {
         super();
         this.target = target;
      }
      
      public function get target() : IToggle
      {
         return this._target;
      }
      
      public function set target(value:IToggle) : void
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
      
      public function get tapToDeselect() : Boolean
      {
         return this._tapToDeselect;
      }
      
      public function set tapToDeselect(value:Boolean) : void
      {
         this._tapToDeselect = value;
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
            touch = event.getTouch(DisplayObject(this._target),null,this._touchPointID);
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
                  if(isInBounds)
                  {
                     if(this._tapToDeselect)
                     {
                        this._target.isSelected = !this._target.isSelected;
                     }
                     else
                     {
                        this._target.isSelected = true;
                     }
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

