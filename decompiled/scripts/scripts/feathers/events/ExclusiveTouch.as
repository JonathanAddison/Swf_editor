package feathers.events
{
   import flash.utils.Dictionary;
   import starling.display.DisplayObject;
   import starling.display.Stage;
   import starling.events.EventDispatcher;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   
   public class ExclusiveTouch extends EventDispatcher
   {
      
      protected static const stageToObject:Dictionary = new Dictionary(true);
      
      protected var _stageListenerCount:int = 0;
      
      protected var _stage:Stage;
      
      protected var _claims:Dictionary = new Dictionary();
      
      public function ExclusiveTouch(stage:Stage)
      {
         super();
         if(!stage)
         {
            throw new ArgumentError("Stage cannot be null.");
         }
         this._stage = stage;
      }
      
      public static function forStage(stage:Stage) : ExclusiveTouch
      {
         if(!stage)
         {
            throw new ArgumentError("Stage cannot be null.");
         }
         var object:ExclusiveTouch = ExclusiveTouch(stageToObject[stage]);
         if(object)
         {
            return object;
         }
         object = new ExclusiveTouch(stage);
         stageToObject[stage] = object;
         return object;
      }
      
      public static function disposeForStage(stage:Stage) : void
      {
         delete stageToObject[stage];
      }
      
      public function claimTouch(touchID:int, target:DisplayObject) : Boolean
      {
         if(!target)
         {
            throw new ArgumentError("Target cannot be null.");
         }
         if(target.stage != this._stage)
         {
            throw new ArgumentError("Target cannot claim a touch on the selected stage because it appears on a different stage.");
         }
         if(touchID < 0)
         {
            throw new ArgumentError("Invalid touch. Touch ID must be >= 0.");
         }
         var existingTarget:DisplayObject = DisplayObject(this._claims[touchID]);
         if(existingTarget)
         {
            return false;
         }
         this._claims[touchID] = target;
         if(this._stageListenerCount == 0)
         {
            this._stage.addEventListener("touch",stage_touchHandler);
         }
         this._stageListenerCount++;
         this.dispatchEventWith("change",false,touchID);
         return true;
      }
      
      public function removeClaim(touchID:int) : void
      {
         var existingTarget:DisplayObject = DisplayObject(this._claims[touchID]);
         if(!existingTarget)
         {
            return;
         }
         delete this._claims[touchID];
         this.dispatchEventWith("change",false,touchID);
      }
      
      public function getClaim(touchID:int) : DisplayObject
      {
         if(touchID < 0)
         {
            throw new ArgumentError("Invalid touch. Touch ID must be >= 0.");
         }
         return DisplayObject(this._claims[touchID]);
      }
      
      protected function stage_touchHandler(event:TouchEvent) : void
      {
         var touchID:int = 0;
         var touch:Touch = null;
         for(var key:Object in this._claims)
         {
            touchID = key as int;
            touch = event.getTouch(this._stage,"ended",touchID);
            if(touch)
            {
               delete this._claims[key];
               this._stageListenerCount--;
            }
         }
         if(this._stageListenerCount == 0)
         {
            this._stage.removeEventListener("touch",stage_touchHandler);
         }
      }
   }
}

