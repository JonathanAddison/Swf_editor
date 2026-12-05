package starling.events
{
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.utils.getDefinitionByName;
   import starling.core.Starling;
   import starling.display.DisplayObject;
   import starling.display.Stage;
   import starling.utils.Pool;
   
   public class TouchProcessor
   {
      
      private static const TOP:int = 0;
      
      private static const BOTTOM:int = 1;
      
      private static const LEFT:int = 2;
      
      private static const RIGHT:int = 3;
      
      private static var sUpdatedTouches:Vector.<Touch> = new Vector.<Touch>(0);
      
      private static var sHoveringTouchData:Vector.<Object> = new Vector.<Object>(0);
      
      private static var sHelperPoint:Point = new Point();
      
      private var _stage:Stage;
      
      private var _root:DisplayObject;
      
      private var _elapsedTime:Number;
      
      private var _lastTaps:Vector.<Touch>;
      
      private var _shiftDown:Boolean = false;
      
      private var _ctrlDown:Boolean = false;
      
      private var _multitapTime:Number = 0.3;
      
      private var _multitapDistance:Number = 25;
      
      private var _touchEvent:TouchEvent;
      
      private var _isProcessing:Boolean;
      
      private var _cancelRequested:Boolean;
      
      private var _touchMarker:TouchMarker;
      
      private var _simulateMultitouch:Boolean;
      
      private var _occlusionTest:Function;
      
      private var _discardSystemGestures:Boolean;
      
      private var _systemGestureTouchID:int = -1;
      
      private var _systemGestureMargins:Array = [10,10,0,0];
      
      protected var _queue:Vector.<TouchData>;
      
      protected var _currentTouches:Vector.<Touch>;
      
      public function TouchProcessor(stage:Stage)
      {
         super();
         _root = _stage = stage;
         _elapsedTime = 0;
         _currentTouches = new Vector.<Touch>(0);
         _queue = new Vector.<TouchData>(0);
         _lastTaps = new Vector.<Touch>(0);
         _touchEvent = new TouchEvent("touch");
         _stage.addEventListener("keyDown",onKey);
         _stage.addEventListener("keyUp",onKey);
         monitorInterruptions(true);
      }
      
      public function dispose() : void
      {
         monitorInterruptions(false);
         _stage.removeEventListener("keyDown",onKey);
         _stage.removeEventListener("keyUp",onKey);
         if(_touchMarker)
         {
            _touchMarker.dispose();
         }
      }
      
      public function advanceTime(passedTime:Number) : void
      {
         var i:int = 0;
         var touch:Touch = null;
         var touchData:TouchData = null;
         if(_isProcessing)
         {
            return;
         }
         _isProcessing = true;
         var numIterations:int = 0;
         _elapsedTime += passedTime;
         sUpdatedTouches.length = 0;
         if(_lastTaps.length > 0)
         {
            for(i = _lastTaps.length - 1; i >= 0; )
            {
               if(_elapsedTime - _lastTaps[i].timestamp > _multitapTime)
               {
                  _lastTaps.removeAt(i);
               }
               i--;
            }
         }
         while(_queue.length > 0 || numIterations == 0)
         {
            numIterations++;
            for each(touch in _currentTouches)
            {
               if(touch.phase == "began" || touch.phase == "moved")
               {
                  touch.phase = "stationary";
               }
            }
            while(_queue.length > 0 && !containsTouchWithID(sUpdatedTouches,_queue[_queue.length - 1].id))
            {
               touchData = _queue.pop();
               touch = createOrUpdateTouch(touchData);
               sUpdatedTouches[sUpdatedTouches.length] = touch;
               TouchData.toPool(touchData);
            }
            for(i = _currentTouches.length - 1; i >= 0; )
            {
               touch = _currentTouches[i];
               if(touch.phase == "hover" && !containsTouchWithID(sUpdatedTouches,touch.id))
               {
                  sHelperPoint.setTo(touch.globalX,touch.globalY);
                  if(touch.target != _root.hitTest(sHelperPoint))
                  {
                     sUpdatedTouches[sUpdatedTouches.length] = touch;
                  }
               }
               i--;
            }
            if(sUpdatedTouches.length)
            {
               processTouches(sUpdatedTouches,_shiftDown,_ctrlDown);
            }
            for(i = _currentTouches.length - 1; i >= 0; )
            {
               if(_currentTouches[i].phase == "ended")
               {
                  _currentTouches.removeAt(i);
               }
               i--;
            }
            sUpdatedTouches.length = 0;
         }
         _isProcessing = false;
         if(_cancelRequested)
         {
            cancelTouches();
         }
      }
      
      protected function processTouches(touches:Vector.<Touch>, shiftDown:Boolean, ctrlDown:Boolean) : void
      {
         var touch:Touch = null;
         sHoveringTouchData.length = 0;
         _touchEvent.resetTo("touch",_currentTouches,shiftDown,ctrlDown);
         for each(touch in touches)
         {
            if(touch.phase == "hover" && touch.target)
            {
               sHoveringTouchData[sHoveringTouchData.length] = {
                  "touch":touch,
                  "target":touch.target,
                  "bubbleChain":touch.bubbleChain
               };
            }
            if(touch.phase == "hover" || touch.phase == "began")
            {
               sHelperPoint.setTo(touch.globalX,touch.globalY);
               if(_occlusionTest != null && _occlusionTest(touch.globalX,touch.globalY))
               {
                  touch.target = null;
               }
               else
               {
                  touch.target = _root.hitTest(sHelperPoint);
               }
            }
         }
         for each(var touchData:Object in sHoveringTouchData)
         {
            if(touchData.touch.target != touchData.target)
            {
               _touchEvent.dispatch(touchData.bubbleChain);
            }
         }
         for each(touch in touches)
         {
            touch.dispatchEvent(_touchEvent);
         }
         _touchEvent.resetTo("touch");
      }
      
      private function checkForSystemGesture(touchID:int, phase:String, globalX:Number, globalY:Number) : Boolean
      {
         var isGesture:Boolean = false;
         var screenBounds:Rectangle = null;
         if(!_discardSystemGestures || phase == "hover")
         {
            return false;
         }
         if(_systemGestureTouchID == touchID)
         {
            if(phase == "ended")
            {
               _systemGestureTouchID = -1;
            }
            return true;
         }
         if(_systemGestureTouchID >= 0)
         {
            return false;
         }
         if(phase == "began")
         {
            screenBounds = _stage.getScreenBounds(_stage,Pool.getRectangle());
            isGesture = globalX < screenBounds.left + _systemGestureMargins[2] || globalX > screenBounds.right - _systemGestureMargins[3] || globalY < screenBounds.top + _systemGestureMargins[0] || globalY > screenBounds.bottom - _systemGestureMargins[1];
            Pool.putRectangle(screenBounds);
            if(isGesture)
            {
               _systemGestureTouchID = touchID;
            }
            return isGesture;
         }
         return false;
      }
      
      public function enqueue(touchID:int, phase:String, globalX:Number, globalY:Number, pressure:Number = 1, width:Number = 1, height:Number = 1) : void
      {
         if(checkForSystemGesture(touchID,phase,globalX,globalY))
         {
            return;
         }
         queue_unshift(touchID,phase,globalX,globalY,pressure,width,height);
         if(_ctrlDown && _touchMarker && touchID == 0)
         {
            _touchMarker.moveMarker(globalX,globalY,_shiftDown);
            queue_unshift(1,phase,_touchMarker.mockX,_touchMarker.mockY);
         }
      }
      
      private function queue_unshift(touchID:int, phase:String, globalX:Number, globalY:Number, pressure:Number = 1, width:Number = 1, height:Number = 1) : void
      {
         _queue.unshift(TouchData.fromPool(touchID,phase,globalX,globalY,pressure,width,height));
      }
      
      public function enqueueMouseLeftStage() : void
      {
         var mouse:Touch = getCurrentTouch(0);
         if(mouse == null || mouse.phase != "hover")
         {
            return;
         }
         var offset:int = 1;
         var exitX:Number = mouse.globalX;
         var exitY:Number = mouse.globalY;
         var distLeft:Number = mouse.globalX;
         var distRight:Number = _stage.stageWidth - distLeft;
         var distTop:Number = mouse.globalY;
         var distBottom:Number = _stage.stageHeight - distTop;
         var minDist:Number = Math.min(distLeft,distRight,distTop,distBottom);
         if(minDist == distLeft)
         {
            exitX = -offset;
         }
         else if(minDist == distRight)
         {
            exitX = _stage.stageWidth + offset;
         }
         else if(minDist == distTop)
         {
            exitY = -offset;
         }
         else
         {
            exitY = _stage.stageHeight + offset;
         }
         enqueue(0,"hover",exitX,exitY);
      }
      
      public function cancelTouches() : void
      {
         if(_isProcessing)
         {
            _cancelRequested = true;
            return;
         }
         _cancelRequested = false;
         if(_currentTouches.length > 0)
         {
            for each(var touch:Touch in _currentTouches)
            {
               if(touch.phase == "began" || touch.phase == "moved" || touch.phase == "stationary")
               {
                  touch.phase = "ended";
                  touch.cancelled = true;
               }
            }
            processTouches(_currentTouches,_shiftDown,_ctrlDown);
         }
         _currentTouches.length = 0;
         while(_queue.length)
         {
            TouchData.toPool(_queue.pop());
         }
      }
      
      private function createOrUpdateTouch(touchData:TouchData) : Touch
      {
         var touch:Touch = getCurrentTouch(touchData.id);
         if(touch == null)
         {
            touch = new Touch(touchData.id);
            addCurrentTouch(touch);
         }
         touch.update(_elapsedTime,touchData.phase,touchData.globalX,touchData.globalY,touchData.pressure,touchData.width,touchData.height);
         if(touchData.phase == "began")
         {
            updateTapCount(touch);
         }
         return touch;
      }
      
      private function updateTapCount(touch:Touch) : void
      {
         var sqDist:Number = NaN;
         var nearbyTap:Touch = null;
         var minSqDist:Number = _multitapDistance * _multitapDistance;
         for each(var tap:Touch in _lastTaps)
         {
            sqDist = Math.pow(tap.globalX - touch.globalX,2) + Math.pow(tap.globalY - touch.globalY,2);
            if(sqDist <= minSqDist)
            {
               nearbyTap = tap;
               break;
            }
         }
         if(nearbyTap)
         {
            touch.tapCount = nearbyTap.tapCount + 1;
            _lastTaps.removeAt(_lastTaps.indexOf(nearbyTap));
         }
         else
         {
            touch.tapCount = 1;
         }
         _lastTaps[_lastTaps.length] = touch.clone();
      }
      
      private function addCurrentTouch(touch:Touch) : void
      {
         var i:int = 0;
         for(i = _currentTouches.length - 1; i >= 0; )
         {
            if(_currentTouches[i].id == touch.id)
            {
               _currentTouches.removeAt(i);
            }
            i--;
         }
         _currentTouches[_currentTouches.length] = touch;
      }
      
      private function getCurrentTouch(touchID:int) : Touch
      {
         for each(var touch:Touch in _currentTouches)
         {
            if(touch.id == touchID)
            {
               return touch;
            }
         }
         return null;
      }
      
      private function containsTouchWithID(touches:Vector.<Touch>, touchID:int) : Boolean
      {
         for each(var touch:Touch in touches)
         {
            if(touch.id == touchID)
            {
               return true;
            }
         }
         return false;
      }
      
      public function setSystemGestureMargins(topMargin:Number = 10, bottomMargin:Number = 10, leftMargin:Number = 0, rightMargin:Number = 0) : void
      {
         _systemGestureMargins[0] = topMargin;
         _systemGestureMargins[1] = bottomMargin;
         _systemGestureMargins[2] = leftMargin;
         _systemGestureMargins[3] = rightMargin;
      }
      
      public function get simulateMultitouch() : Boolean
      {
         return _simulateMultitouch;
      }
      
      public function set simulateMultitouch(value:Boolean) : void
      {
         var target:Starling;
         var createTouchMarker:* = function():void
         {
            target.removeEventListener("context3DCreate",createTouchMarker);
            if(_touchMarker == null)
            {
               _touchMarker = new TouchMarker();
               _touchMarker.visible = false;
               _stage.addChild(_touchMarker);
            }
         };
         if(simulateMultitouch == value)
         {
            return;
         }
         _simulateMultitouch = value;
         target = Starling.current;
         if(value && _touchMarker == null)
         {
            if(Starling.current.contextValid)
            {
               createTouchMarker();
            }
            else
            {
               target.addEventListener("context3DCreate",createTouchMarker);
            }
         }
         else if(!value && _touchMarker)
         {
            _touchMarker.removeFromParent(true);
            _touchMarker = null;
         }
      }
      
      public function get multitapTime() : Number
      {
         return _multitapTime;
      }
      
      public function set multitapTime(value:Number) : void
      {
         _multitapTime = value;
      }
      
      public function get multitapDistance() : Number
      {
         return _multitapDistance;
      }
      
      public function set multitapDistance(value:Number) : void
      {
         _multitapDistance = value;
      }
      
      public function get root() : DisplayObject
      {
         return _root;
      }
      
      public function set root(value:DisplayObject) : void
      {
         _root = value;
      }
      
      public function get stage() : Stage
      {
         return _stage;
      }
      
      public function get numCurrentTouches() : int
      {
         return _currentTouches.length;
      }
      
      public function set occlusionTest(value:Function) : void
      {
         _occlusionTest = value;
      }
      
      public function get occlusionTest() : Function
      {
         return _occlusionTest;
      }
      
      public function get discardSystemGestures() : Boolean
      {
         return _discardSystemGestures;
      }
      
      public function set discardSystemGestures(value:Boolean) : void
      {
         if(_discardSystemGestures != value)
         {
            _discardSystemGestures = value;
            _systemGestureTouchID = -1;
         }
      }
      
      private function onKey(event:KeyboardEvent) : void
      {
         var wasCtrlDown:Boolean = false;
         var mouseTouch:Touch = null;
         var mockedTouch:Touch = null;
         if(event.keyCode == 17 || event.keyCode == 15)
         {
            wasCtrlDown = _ctrlDown;
            _ctrlDown = event.type == "keyDown";
            if(_touchMarker && wasCtrlDown != _ctrlDown)
            {
               _touchMarker.visible = _ctrlDown;
               _touchMarker.moveCenter(_stage.stageWidth / 2,_stage.stageHeight / 2);
               mouseTouch = getCurrentTouch(0);
               mockedTouch = getCurrentTouch(1);
               if(mouseTouch)
               {
                  _touchMarker.moveMarker(mouseTouch.globalX,mouseTouch.globalY);
               }
               if(wasCtrlDown && mockedTouch && mockedTouch.phase != "ended")
               {
                  queue_unshift(1,"ended",mockedTouch.globalX,mockedTouch.globalY);
               }
               else if(_ctrlDown && mouseTouch)
               {
                  if(mouseTouch.phase == "hover" || mouseTouch.phase == "ended")
                  {
                     queue_unshift(1,"hover",_touchMarker.mockX,_touchMarker.mockY);
                  }
                  else
                  {
                     queue_unshift(1,"began",_touchMarker.mockX,_touchMarker.mockY);
                  }
               }
            }
         }
         else if(event.keyCode == 16)
         {
            _shiftDown = event.type == "keyDown";
         }
      }
      
      private function monitorInterruptions(enable:Boolean) : void
      {
         var nativeAppClass:Object = null;
         var nativeApp:Object = null;
         try
         {
            nativeAppClass = getDefinitionByName("flash.desktop::NativeApplication");
            nativeApp = nativeAppClass["nativeApplication"];
            if(enable)
            {
               nativeApp.addEventListener("deactivate",onInterruption,false,0,true);
            }
            else
            {
               nativeApp.removeEventListener("deactivate",onInterruption);
            }
         }
         catch(e:Error)
         {
         }
      }
      
      private function onInterruption(event:Object) : void
      {
         cancelTouches();
      }
   }
}

