package starling.events
{
   import starling.core.starling_internal;
   import starling.display.DisplayObject;
   
   use namespace starling_internal;
   
   public class TouchEvent extends Event
   {
      
      public static const TOUCH:String = "touch";
      
      private static var sTouches:Vector.<Touch> = new Vector.<Touch>(0);
      
      private var _shiftKey:Boolean;
      
      private var _ctrlKey:Boolean;
      
      private var _timestamp:Number;
      
      private var _visitedObjects:Vector.<EventDispatcher>;
      
      public function TouchEvent(type:String, touches:Vector.<Touch> = null, shiftKey:Boolean = false, ctrlKey:Boolean = false, bubbles:Boolean = true)
      {
         super(type,bubbles,touches);
         _shiftKey = shiftKey;
         _ctrlKey = ctrlKey;
         _visitedObjects = new Vector.<EventDispatcher>(0);
         updateTimestamp(touches);
      }
      
      internal function resetTo(type:String, touches:Vector.<Touch> = null, shiftKey:Boolean = false, ctrlKey:Boolean = false, bubbles:Boolean = true) : TouchEvent
      {
         super.starling_internal::reset(type,bubbles,touches);
         _shiftKey = shiftKey;
         _ctrlKey = ctrlKey;
         _visitedObjects.length = 0;
         updateTimestamp(touches);
         return this;
      }
      
      private function updateTimestamp(touches:Vector.<Touch>) : void
      {
         var i:int = 0;
         _timestamp = -1;
         var numTouches:int = int(touches ? touches.length : 0);
         for(i = 0; i < numTouches; )
         {
            if(touches[i].timestamp > _timestamp)
            {
               _timestamp = touches[i].timestamp;
            }
            i++;
         }
      }
      
      public function getTouches(target:DisplayObject, phase:String = null, out:Vector.<Touch> = null) : Vector.<Touch>
      {
         var i:int = 0;
         var touch:Touch = null;
         var correctTarget:Boolean = false;
         var correctPhase:Boolean = false;
         if(out == null)
         {
            out = new Vector.<Touch>(0);
         }
         var allTouches:Vector.<Touch> = data as Vector.<Touch>;
         var numTouches:int = int(allTouches.length);
         for(i = 0; i < numTouches; )
         {
            touch = allTouches[i];
            correctTarget = touch.isTouching(target);
            correctPhase = phase == null || phase == touch.phase;
            if(correctTarget && correctPhase)
            {
               out[out.length] = touch;
            }
            i++;
         }
         return out;
      }
      
      public function getTouch(target:DisplayObject, phase:String = null, id:int = -1) : Touch
      {
         var touch:Touch = null;
         var i:int = 0;
         getTouches(target,phase,sTouches);
         var numTouches:int = int(sTouches.length);
         if(numTouches > 0)
         {
            touch = null;
            if(id < 0)
            {
               touch = sTouches[0];
            }
            else
            {
               i = 0;
               while(i < numTouches)
               {
                  if(sTouches[i].id == id)
                  {
                     touch = sTouches[i];
                     break;
                  }
                  i++;
               }
            }
            sTouches.length = 0;
            return touch;
         }
         return null;
      }
      
      public function interactsWith(target:DisplayObject) : Boolean
      {
         var i:int = 0;
         var result:Boolean = false;
         getTouches(target,null,sTouches);
         for(i = sTouches.length - 1; i >= 0; )
         {
            if(sTouches[i].phase != "ended")
            {
               result = true;
               break;
            }
            i--;
         }
         sTouches.length = 0;
         return result;
      }
      
      internal function dispatch(chain:Vector.<EventDispatcher>) : void
      {
         var chainLength:int = 0;
         var previousTarget:EventDispatcher = null;
         var i:int = 0;
         var chainElement:EventDispatcher = null;
         var stopPropagation:Boolean = false;
         if(chain && chain.length)
         {
            chainLength = int(bubbles ? chain.length : 1);
            previousTarget = target;
            setTarget(chain[0] as EventDispatcher);
            for(i = 0; i < chainLength; )
            {
               chainElement = chain[i] as EventDispatcher;
               if(_visitedObjects.indexOf(chainElement) == -1)
               {
                  stopPropagation = chainElement.invokeEvent(this);
                  _visitedObjects[_visitedObjects.length] = chainElement;
                  if(stopPropagation)
                  {
                     break;
                  }
               }
               i++;
            }
            setTarget(previousTarget);
         }
      }
      
      public function get timestamp() : Number
      {
         return _timestamp;
      }
      
      public function get touches() : Vector.<Touch>
      {
         return (data as Vector.<Touch>).concat();
      }
      
      public function get shiftKey() : Boolean
      {
         return _shiftKey;
      }
      
      public function get ctrlKey() : Boolean
      {
         return _ctrlKey;
      }
   }
}

