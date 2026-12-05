package feathers.core
{
   import flash.utils.Dictionary;
   import starling.animation.IAnimatable;
   import starling.core.Starling;
   
   public final class ValidationQueue implements IAnimatable
   {
      
      private static const STARLING_TO_VALIDATION_QUEUE:Dictionary = new Dictionary(true);
      
      protected static const queueSortFunction:Function = function(first:IValidating, second:IValidating):int
      {
         var difference:int = second.depth - first.depth;
         if(difference > 0)
         {
            return -1;
         }
         if(difference < 0)
         {
            return 1;
         }
         return 0;
      };
      
      private var _starling:Starling;
      
      private var _isValidating:Boolean = false;
      
      private var _queue:Vector.<IValidating> = new Vector.<IValidating>(0);
      
      public function ValidationQueue(starling:Starling)
      {
         super();
         this._starling = starling;
      }
      
      public static function forStarling(starling:Starling) : ValidationQueue
      {
         if(!starling)
         {
            return null;
         }
         var queue:ValidationQueue = STARLING_TO_VALIDATION_QUEUE[starling];
         if(!queue)
         {
            STARLING_TO_VALIDATION_QUEUE[starling] = queue = new ValidationQueue(starling);
         }
         return queue;
      }
      
      public function get isValidating() : Boolean
      {
         return this._isValidating;
      }
      
      public function dispose() : void
      {
         if(this._starling)
         {
            this._starling.juggler.remove(this);
            this._starling = null;
         }
      }
      
      public function addControl(control:IValidating) : void
      {
         var depth:int = 0;
         var i:int = 0;
         var otherControl:IValidating = null;
         var otherDepth:int = 0;
         if(!this._starling.juggler.contains(this))
         {
            this._starling.juggler.add(this);
         }
         if(this._queue.indexOf(control) >= 0)
         {
            return;
         }
         var queueLength:int = int(this._queue.length);
         if(this._isValidating)
         {
            depth = control.depth;
            for(i = queueLength - 1; i >= 0; )
            {
               otherControl = IValidating(this._queue[i]);
               otherDepth = otherControl.depth;
               if(depth >= otherDepth)
               {
                  break;
               }
               i--;
            }
            i++;
            this._queue.insertAt(i,control);
         }
         else
         {
            this._queue[queueLength] = control;
         }
      }
      
      public function advanceTime(time:Number) : void
      {
         var item:IValidating = null;
         if(this._isValidating || !this._starling.contextValid)
         {
            return;
         }
         var queueLength:int = int(this._queue.length);
         if(queueLength == 0)
         {
            return;
         }
         this._isValidating = true;
         if(queueLength > 1)
         {
            this._queue = this._queue.sort(queueSortFunction);
         }
         while(this._queue.length > 0)
         {
            item = this._queue.shift();
            if(item.depth >= 0)
            {
               item.validate();
            }
         }
         this._isValidating = false;
      }
   }
}

