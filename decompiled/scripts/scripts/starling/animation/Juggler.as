package starling.animation
{
   import flash.utils.Dictionary;
   import starling.core.starling_internal;
   import starling.events.Event;
   import starling.events.EventDispatcher;
   
   use namespace starling_internal;
   
   public class Juggler implements IAnimatable
   {
      
      private static var sCurrentObjectID:uint;
      
      private var _objects:Vector.<IAnimatable>;
      
      private var _objectIDs:Dictionary;
      
      private var _elapsedTime:Number;
      
      private var _timeScale:Number;
      
      public function Juggler()
      {
         super();
         _elapsedTime = 0;
         _timeScale = 1;
         _objects = new Vector.<IAnimatable>(0);
         _objectIDs = new Dictionary(true);
      }
      
      private static function getNextID() : uint
      {
         return ++sCurrentObjectID;
      }
      
      public function add(object:IAnimatable) : uint
      {
         return addWithID(object,getNextID());
      }
      
      private function addWithID(object:IAnimatable, objectID:uint) : uint
      {
         var dispatcher:EventDispatcher = null;
         if(object && !(object in _objectIDs))
         {
            dispatcher = object as EventDispatcher;
            if(dispatcher)
            {
               dispatcher.addEventListener("removeFromJuggler",onRemove);
            }
            _objects[_objects.length] = object;
            _objectIDs[object] = objectID;
            return objectID;
         }
         return 0;
      }
      
      public function contains(object:IAnimatable) : Boolean
      {
         return object in _objectIDs;
      }
      
      public function remove(object:IAnimatable) : uint
      {
         var dispatcher:EventDispatcher = null;
         var index:int = 0;
         var objectID:uint = 0;
         if(object && object in _objectIDs)
         {
            dispatcher = object as EventDispatcher;
            if(dispatcher)
            {
               dispatcher.removeEventListener("removeFromJuggler",onRemove);
            }
            index = _objects.indexOf(object);
            _objects[index] = null;
            objectID = uint(_objectIDs[object]);
            delete _objectIDs[object];
         }
         return objectID;
      }
      
      public function removeByID(objectID:uint) : uint
      {
         var i:int = 0;
         var object:IAnimatable = null;
         for(i = _objects.length - 1; i >= 0; )
         {
            object = _objects[i];
            if(_objectIDs[object] == objectID)
            {
               remove(object);
               return objectID;
            }
            i--;
         }
         return 0;
      }
      
      public function removeTweens(target:Object) : void
      {
         var i:int = 0;
         var tween:Tween = null;
         if(target == null)
         {
            return;
         }
         for(i = _objects.length - 1; i >= 0; )
         {
            tween = _objects[i] as Tween;
            if(tween && tween.target == target)
            {
               tween.removeEventListener("removeFromJuggler",onRemove);
               _objects[i] = null;
               delete _objectIDs[tween];
            }
            i--;
         }
      }
      
      public function removeDelayedCalls(callback:Function) : void
      {
         var i:int = 0;
         var delayedCall:DelayedCall = null;
         if(callback == null)
         {
            return;
         }
         for(i = _objects.length - 1; i >= 0; )
         {
            delayedCall = _objects[i] as DelayedCall;
            if(delayedCall && delayedCall.callback == callback)
            {
               delayedCall.removeEventListener("removeFromJuggler",onRemove);
               _objects[i] = null;
               delete _objectIDs[delayedCall];
            }
            i--;
         }
      }
      
      public function containsTweens(target:Object) : Boolean
      {
         var i:int = 0;
         var tween:Tween = null;
         if(target)
         {
            for(i = _objects.length - 1; i >= 0; )
            {
               tween = _objects[i] as Tween;
               if(tween && tween.target == target)
               {
                  return true;
               }
               i--;
            }
         }
         return false;
      }
      
      public function containsDelayedCalls(callback:Function) : Boolean
      {
         var i:int = 0;
         var delayedCall:DelayedCall = null;
         if(callback != null)
         {
            for(i = _objects.length - 1; i >= 0; )
            {
               delayedCall = _objects[i] as DelayedCall;
               if(delayedCall && delayedCall.callback == callback)
               {
                  return true;
               }
               i--;
            }
         }
         return false;
      }
      
      public function purge() : void
      {
         var i:int = 0;
         var object:IAnimatable = null;
         var dispatcher:EventDispatcher = null;
         for(i = _objects.length - 1; i >= 0; )
         {
            object = _objects[i];
            dispatcher = object as EventDispatcher;
            if(dispatcher)
            {
               dispatcher.removeEventListener("removeFromJuggler",onRemove);
            }
            _objects[i] = null;
            delete _objectIDs[object];
            i--;
         }
      }
      
      public function delayCall(call:Function, delay:Number, ... args) : uint
      {
         if(call == null)
         {
            throw new ArgumentError("call must not be null");
         }
         var delayedCall:DelayedCall = DelayedCall.fromPool(call,delay,args);
         delayedCall.addEventListener("removeFromJuggler",onPooledDelayedCallComplete);
         return add(delayedCall);
      }
      
      public function repeatCall(call:Function, interval:Number, repeatCount:int = 0, ... args) : uint
      {
         if(call == null)
         {
            throw new ArgumentError("call must not be null");
         }
         var delayedCall:DelayedCall = DelayedCall.fromPool(call,interval,args);
         delayedCall.repeatCount = repeatCount;
         delayedCall.addEventListener("removeFromJuggler",onPooledDelayedCallComplete);
         return add(delayedCall);
      }
      
      private function onPooledDelayedCallComplete(event:Event) : void
      {
         DelayedCall.toPool(event.target as DelayedCall);
      }
      
      public function tween(target:Object, time:Number, properties:Object) : uint
      {
         var value:Object = null;
         if(target == null)
         {
            throw new ArgumentError("target must not be null");
         }
         var tween:Tween = Tween.fromPool(target,time);
         for(var property:String in properties)
         {
            value = properties[property];
            if(tween.hasOwnProperty(property))
            {
               tween[property] = value;
            }
            else
            {
               if(!target.hasOwnProperty(Tween.getPropertyName(property)))
               {
                  throw new ArgumentError("Invalid property: " + property);
               }
               tween.animate(property,value as Number);
            }
         }
         tween.addEventListener("removeFromJuggler",onPooledTweenComplete);
         return add(tween);
      }
      
      private function onPooledTweenComplete(event:Event) : void
      {
         Tween.toPool(event.target as Tween);
      }
      
      public function advanceTime(time:Number) : void
      {
         var i:int = 0;
         var object:IAnimatable = null;
         var numObjects:int = int(_objects.length);
         var currentIndex:int = 0;
         _elapsedTime += time;
         time *= _timeScale;
         if(numObjects == 0 || time == 0)
         {
            return;
         }
         i = 0;
         while(i < numObjects)
         {
            object = _objects[i];
            if(object)
            {
               if(currentIndex != i)
               {
                  _objects[currentIndex] = object;
                  _objects[i] = null;
               }
               object.advanceTime(time);
               currentIndex++;
            }
            i++;
         }
         if(currentIndex != i)
         {
            numObjects = int(_objects.length);
            while(i < numObjects)
            {
               _objects[currentIndex++] = _objects[i++];
            }
            _objects.length = currentIndex;
         }
      }
      
      private function onRemove(event:Event) : void
      {
         var tween:Tween = null;
         var objectID:uint = remove(event.target as IAnimatable);
         if(objectID)
         {
            tween = event.target as Tween;
            if(tween && tween.isComplete)
            {
               addWithID(tween.nextTween,objectID);
            }
         }
      }
      
      public function get elapsedTime() : Number
      {
         return _elapsedTime;
      }
      
      public function get timeScale() : Number
      {
         return _timeScale;
      }
      
      public function set timeScale(value:Number) : void
      {
         _timeScale = value;
      }
      
      protected function get objects() : Vector.<IAnimatable>
      {
         return _objects;
      }
   }
}

