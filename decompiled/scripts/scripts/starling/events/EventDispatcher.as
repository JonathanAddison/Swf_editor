package starling.events
{
   import flash.utils.Dictionary;
   import starling.core.starling_internal;
   import starling.display.DisplayObject;
   
   use namespace starling_internal;
   
   public class EventDispatcher
   {
      
      private static var sBubbleChains:Array = [];
      
      private var _eventListeners:Dictionary;
      
      private var _eventStack:Vector.<String> = new Vector.<String>(0);
      
      public function EventDispatcher()
      {
         super();
      }
      
      public function addEventListener(type:String, listener:Function) : void
      {
         if(_eventListeners == null)
         {
            _eventListeners = new Dictionary();
         }
         var listeners:Array = _eventListeners[type] as Array;
         if(listeners == null)
         {
            _eventListeners[type] = [listener];
         }
         else if(listeners.indexOf(listener) == -1)
         {
            listeners[listeners.length] = listener;
         }
      }
      
      public function removeEventListener(type:String, listener:Function) : void
      {
         var listeners:Array = null;
         var numListeners:int = 0;
         var index:int = 0;
         var restListeners:Array = null;
         var i:int = 0;
         if(_eventListeners)
         {
            listeners = _eventListeners[type] as Array;
            numListeners = int(listeners ? listeners.length : 0);
            if(numListeners > 0)
            {
               index = listeners.indexOf(listener);
               if(index != -1)
               {
                  if(_eventStack.indexOf(type) == -1)
                  {
                     listeners.removeAt(index);
                  }
                  else
                  {
                     restListeners = listeners.slice(0,index);
                     for(i = index + 1; i < numListeners; )
                     {
                        restListeners[i - 1] = listeners[i];
                        i++;
                     }
                     _eventListeners[type] = restListeners;
                  }
               }
            }
         }
      }
      
      public function removeEventListeners(type:String = null) : void
      {
         if(type && _eventListeners)
         {
            delete _eventListeners[type];
         }
         else
         {
            _eventListeners = null;
         }
      }
      
      public function dispatchEvent(event:Event) : void
      {
         var bubbles:Boolean = event.bubbles;
         if(!bubbles && (_eventListeners == null || !(event.type in _eventListeners)))
         {
            return;
         }
         var previousTarget:EventDispatcher = event.target;
         event.setTarget(this);
         if(bubbles && this is DisplayObject)
         {
            bubbleEvent(event);
         }
         else
         {
            invokeEvent(event);
         }
         if(previousTarget)
         {
            event.setTarget(previousTarget);
         }
      }
      
      internal function invokeEvent(event:Event) : Boolean
      {
         var i:int = 0;
         var listener:Function = null;
         var numArgs:int = 0;
         var listeners:Array = _eventListeners ? _eventListeners[event.type] as Array : null;
         var numListeners:int = int(listeners?.length);
         if(numListeners)
         {
            event.setCurrentTarget(this);
            _eventStack[_eventStack.length] = event.type;
            for(i = 0; i < numListeners; )
            {
               listener = listeners[i] as Function;
               numArgs = listener.length;
               if(numArgs == 0)
               {
                  listener();
               }
               else if(numArgs == 1)
               {
                  listener(event);
               }
               else
               {
                  listener(event,event.data);
               }
               if(event.stopsImmediatePropagation)
               {
                  _eventStack.pop();
                  return true;
               }
               i++;
            }
            _eventStack.pop();
            return event.stopsPropagation;
         }
         return false;
      }
      
      internal function bubbleEvent(event:Event) : void
      {
         var chain:Vector.<EventDispatcher> = undefined;
         var i:int = 0;
         var stopPropagation:Boolean = false;
         var element:DisplayObject = this as DisplayObject;
         var length:int = 1;
         if(sBubbleChains.length > 0)
         {
            chain = sBubbleChains.pop();
            chain[0] = element;
         }
         else
         {
            chain = new <EventDispatcher>[element];
         }
         while(true)
         {
            element = element.parent;
            if(element == null)
            {
               break;
            }
            chain[length++] = element;
         }
         for(i = 0; i < length; )
         {
            stopPropagation = chain[i].invokeEvent(event);
            if(stopPropagation)
            {
               break;
            }
            i++;
         }
         chain.length = 0;
         sBubbleChains[sBubbleChains.length] = chain;
      }
      
      public function dispatchEventWith(type:String, bubbles:Boolean = false, data:Object = null) : void
      {
         var event:Event = null;
         if(bubbles || hasEventListener(type))
         {
            event = Event.fromPool(type,bubbles,data);
            dispatchEvent(event);
            Event.toPool(event);
         }
      }
      
      public function hasEventListener(type:String, listener:Function = null) : Boolean
      {
         var listeners:Array = _eventListeners ? _eventListeners[type] as Array : null;
         if(listeners == null)
         {
            return false;
         }
         if(listener != null)
         {
            return listeners.indexOf(listener) != -1;
         }
         return listeners.length != 0;
      }
   }
}

