package feathers.core
{
   import feathers.controls.supportClasses.LayoutViewPort;
   import feathers.system.DeviceCapabilities;
   import feathers.utils.focus.isBetterFocusForRelativePosition;
   import flash.display.InteractiveObject;
   import flash.display.Stage;
   import flash.errors.IllegalOperationError;
   import flash.events.FocusEvent;
   import flash.events.IEventDispatcher;
   import flash.events.KeyboardEvent;
   import flash.events.TransformGestureEvent;
   import flash.geom.Rectangle;
   import flash.system.Capabilities;
   import flash.utils.Dictionary;
   import starling.core.Starling;
   import starling.display.DisplayObject;
   import starling.display.DisplayObjectContainer;
   import starling.events.Event;
   import starling.events.EventDispatcher;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   import starling.utils.Pool;
   
   public class DefaultFocusManager extends EventDispatcher implements IFocusManager
   {
      
      protected static var NATIVE_STAGE_TO_FOCUS_TARGET:Dictionary = new Dictionary(true);
      
      protected var _starling:Starling;
      
      protected var _nativeFocusTarget:NativeFocusTarget;
      
      protected var _root:DisplayObjectContainer;
      
      protected var _isEnabled:Boolean = false;
      
      protected var _savedFocus:IFocusDisplayObject;
      
      protected var _focus:IFocusDisplayObject;
      
      public function DefaultFocusManager(root:DisplayObjectContainer)
      {
         super();
         if(!root.stage)
         {
            throw new ArgumentError("Focus manager root must be added to the stage.");
         }
         this._root = root;
         this._starling = root.stage.starling;
      }
      
      public function get root() : DisplayObjectContainer
      {
         return this._root;
      }
      
      public function get isEnabled() : Boolean
      {
         return this._isEnabled;
      }
      
      public function set isEnabled(value:Boolean) : void
      {
         var focusToSave:IFocusDisplayObject = null;
         if(this._isEnabled == value)
         {
            return;
         }
         this._isEnabled = value;
         if(this._isEnabled)
         {
            this._nativeFocusTarget = NATIVE_STAGE_TO_FOCUS_TARGET[this._starling.nativeStage] as NativeFocusTarget;
            if(!this._nativeFocusTarget)
            {
               this._nativeFocusTarget = new NativeFocusTarget();
               this._starling.nativeStage.addChild(_nativeFocusTarget);
            }
            else
            {
               this._nativeFocusTarget.referenceCount++;
            }
            this.setFocusManager(this._root);
            this._root.addEventListener("added",topLevelContainer_addedHandler);
            this._root.addEventListener("removed",topLevelContainer_removedHandler);
            this._root.addEventListener("touch",topLevelContainer_touchHandler);
            this._starling.nativeStage.addEventListener("keyFocusChange",stage_keyFocusChangeHandler,false,0,true);
            this._starling.nativeStage.addEventListener("mouseFocusChange",stage_mouseFocusChangeHandler,false,0,true);
            this._starling.nativeStage.addEventListener("keyDown",stage_keyDownHandler,false,0,true);
            this._starling.nativeStage.addEventListener("gestureDirectionalTap",stage_gestureDirectionalTapHandler,false,0,true);
            if(this._savedFocus && !this._savedFocus.stage)
            {
               this._savedFocus = null;
            }
            this.focus = this._savedFocus;
            this._savedFocus = null;
         }
         else
         {
            this._nativeFocusTarget.referenceCount--;
            if(this._nativeFocusTarget.referenceCount <= 0)
            {
               this._nativeFocusTarget.parent.removeChild(this._nativeFocusTarget);
               delete NATIVE_STAGE_TO_FOCUS_TARGET[this._starling.nativeStage];
            }
            this._nativeFocusTarget = null;
            this._root.removeEventListener("added",topLevelContainer_addedHandler);
            this._root.removeEventListener("removed",topLevelContainer_removedHandler);
            this._root.removeEventListener("touch",topLevelContainer_touchHandler);
            this._starling.nativeStage.removeEventListener("keyFocusChange",stage_keyFocusChangeHandler);
            this._starling.nativeStage.removeEventListener("mouseFocusChange",stage_mouseFocusChangeHandler);
            this._starling.nativeStage.removeEventListener("keyDown",stage_keyDownHandler);
            this._starling.nativeStage.removeEventListener("gestureDirectionalTap",stage_gestureDirectionalTapHandler);
            focusToSave = this.focus;
            this.focus = null;
            this._savedFocus = focusToSave;
         }
      }
      
      public function get focus() : IFocusDisplayObject
      {
         return this._focus;
      }
      
      public function set focus(value:IFocusDisplayObject) : void
      {
         var nativeFocus:Object = null;
         var advancedFocus:IAdvancedNativeFocusOwner = null;
         if(this._focus === value)
         {
            return;
         }
         var shouldHaveFocus:Boolean = false;
         var oldFocus:IFeathersDisplayObject = this._focus;
         if(this._isEnabled && value !== null && value.isFocusEnabled && value.focusManager === this)
         {
            this._focus = value;
            shouldHaveFocus = true;
         }
         else
         {
            this._focus = null;
         }
         var nativeStage:Stage = this._starling.nativeStage;
         if(oldFocus is INativeFocusOwner)
         {
            nativeFocus = INativeFocusOwner(oldFocus).nativeFocus;
            if(nativeFocus === null && nativeStage !== null)
            {
               nativeFocus = nativeStage.focus;
            }
            if(nativeFocus is IEventDispatcher)
            {
               IEventDispatcher(nativeFocus).removeEventListener("focusOut",nativeFocus_focusOutHandler);
            }
         }
         if(oldFocus !== null)
         {
            oldFocus.dispatchEventWith("focusOut");
         }
         if(shouldHaveFocus && this._focus !== value)
         {
            return;
         }
         if(this._isEnabled)
         {
            if(this._focus !== null)
            {
               nativeFocus = null;
               if(this._focus is INativeFocusOwner)
               {
                  nativeFocus = INativeFocusOwner(this._focus).nativeFocus;
                  if(nativeFocus is InteractiveObject)
                  {
                     nativeStage.focus = InteractiveObject(nativeFocus);
                  }
                  else if(nativeFocus !== null)
                  {
                     if(!(this._focus is IAdvancedNativeFocusOwner))
                     {
                        throw new IllegalOperationError("If nativeFocus does not return an InteractiveObject, class must implement IAdvancedNativeFocusOwner interface");
                     }
                     advancedFocus = IAdvancedNativeFocusOwner(this._focus);
                     if(!advancedFocus.hasFocus)
                     {
                        advancedFocus.setFocus();
                     }
                  }
               }
               if(nativeFocus === null)
               {
                  nativeFocus = this._nativeFocusTarget;
                  nativeStage.focus = this._nativeFocusTarget;
               }
               if(nativeFocus is IEventDispatcher)
               {
                  IEventDispatcher(nativeFocus).addEventListener("focusOut",nativeFocus_focusOutHandler,false,0,true);
               }
               this._focus.dispatchEventWith("focusIn");
            }
            else
            {
               nativeStage.focus = null;
            }
         }
         else
         {
            this._savedFocus = value;
         }
         this.dispatchEventWith("change");
      }
      
      protected function setFocusManager(target:DisplayObject) : void
      {
         var targetWithFocus:IFocusDisplayObject = null;
         var container:DisplayObjectContainer = null;
         var childCount:int = 0;
         var i:int = 0;
         var child:DisplayObject = null;
         var containerWithExtras:IFocusExtras = null;
         var extras:Vector.<DisplayObject> = undefined;
         if(target is IFocusDisplayObject)
         {
            targetWithFocus = IFocusDisplayObject(target);
            targetWithFocus.focusManager = this;
         }
         if(target is DisplayObjectContainer && !(target is IFocusDisplayObject) || target is IFocusContainer && Boolean(IFocusContainer(target).isChildFocusEnabled))
         {
            container = DisplayObjectContainer(target);
            childCount = container.numChildren;
            for(i = 0; i < childCount; )
            {
               child = container.getChildAt(i);
               this.setFocusManager(child);
               i++;
            }
            if(container is IFocusExtras)
            {
               containerWithExtras = IFocusExtras(container);
               extras = containerWithExtras.focusExtrasBefore;
               if(extras)
               {
                  childCount = int(extras.length);
                  for(i = 0; i < childCount; )
                  {
                     child = extras[i];
                     this.setFocusManager(child);
                     i++;
                  }
               }
               extras = containerWithExtras.focusExtrasAfter;
               if(extras)
               {
                  childCount = int(extras.length);
                  for(i = 0; i < childCount; )
                  {
                     child = extras[i];
                     this.setFocusManager(child);
                     i++;
                  }
               }
            }
         }
      }
      
      protected function clearFocusManager(target:DisplayObject) : void
      {
         var targetWithFocus:IFocusDisplayObject = null;
         var container:DisplayObjectContainer = null;
         var childCount:int = 0;
         var i:int = 0;
         var child:DisplayObject = null;
         var containerWithExtras:IFocusExtras = null;
         var extras:Vector.<DisplayObject> = undefined;
         if(target is IFocusDisplayObject)
         {
            targetWithFocus = IFocusDisplayObject(target);
            if(targetWithFocus.focusManager == this)
            {
               if(this._focus == targetWithFocus)
               {
                  this.focus = targetWithFocus.focusOwner;
               }
               targetWithFocus.focusManager = null;
            }
         }
         if(target is DisplayObjectContainer)
         {
            container = DisplayObjectContainer(target);
            childCount = container.numChildren;
            for(i = 0; i < childCount; )
            {
               child = container.getChildAt(i);
               this.clearFocusManager(child);
               i++;
            }
            if(container is IFocusExtras)
            {
               containerWithExtras = IFocusExtras(container);
               extras = containerWithExtras.focusExtrasBefore;
               if(extras)
               {
                  childCount = int(extras.length);
                  for(i = 0; i < childCount; )
                  {
                     child = extras[i];
                     this.clearFocusManager(child);
                     i++;
                  }
               }
               extras = containerWithExtras.focusExtrasAfter;
               if(extras)
               {
                  childCount = int(extras.length);
                  for(i = 0; i < childCount; )
                  {
                     child = extras[i];
                     this.clearFocusManager(child);
                     i++;
                  }
               }
            }
         }
      }
      
      protected function findPreviousContainerFocus(container:DisplayObjectContainer, beforeChild:DisplayObject, fallbackToGlobal:Boolean) : IFocusDisplayObject
      {
         var focusWithExtras:IFocusExtras = null;
         var extras:Vector.<DisplayObject> = undefined;
         var skip:Boolean = false;
         var startIndex:int = 0;
         var i:int = 0;
         var child:DisplayObject = null;
         var foundChild:IFocusDisplayObject = null;
         var focusContainer:IFocusDisplayObject = null;
         if(container is LayoutViewPort)
         {
            container = container.parent;
         }
         var hasProcessedBeforeChild:Boolean = beforeChild == null;
         if(container is IFocusExtras)
         {
            focusWithExtras = IFocusExtras(container);
            extras = focusWithExtras.focusExtrasAfter;
            if(extras)
            {
               skip = false;
               if(beforeChild)
               {
                  startIndex = extras.indexOf(beforeChild) - 1;
                  hasProcessedBeforeChild = startIndex >= -1;
                  skip = !hasProcessedBeforeChild;
               }
               else
               {
                  startIndex = extras.length - 1;
               }
               if(!skip)
               {
                  for(i = startIndex; i >= 0; )
                  {
                     child = extras[i];
                     foundChild = this.findPreviousChildFocus(child);
                     if(this.isValidFocus(foundChild))
                     {
                        return foundChild;
                     }
                     i--;
                  }
               }
            }
         }
         if(beforeChild && !hasProcessedBeforeChild)
         {
            startIndex = container.getChildIndex(beforeChild) - 1;
            hasProcessedBeforeChild = startIndex >= -1;
         }
         else
         {
            startIndex = container.numChildren - 1;
         }
         for(i = startIndex; i >= 0; )
         {
            child = container.getChildAt(i);
            foundChild = this.findPreviousChildFocus(child);
            if(this.isValidFocus(foundChild))
            {
               return foundChild;
            }
            i--;
         }
         if(container is IFocusExtras)
         {
            extras = focusWithExtras.focusExtrasBefore;
            if(extras)
            {
               skip = false;
               if(beforeChild && !hasProcessedBeforeChild)
               {
                  startIndex = extras.indexOf(beforeChild) - 1;
                  hasProcessedBeforeChild = startIndex >= -1;
                  skip = !hasProcessedBeforeChild;
               }
               else
               {
                  startIndex = extras.length - 1;
               }
               if(!skip)
               {
                  for(i = startIndex; i >= 0; )
                  {
                     child = extras[i];
                     foundChild = this.findPreviousChildFocus(child);
                     if(this.isValidFocus(foundChild))
                     {
                        return foundChild;
                     }
                     i--;
                  }
               }
            }
         }
         if(fallbackToGlobal && container != this._root)
         {
            if(container is IFocusDisplayObject)
            {
               focusContainer = IFocusDisplayObject(container);
               if(this.isValidFocus(focusContainer))
               {
                  return focusContainer;
               }
            }
            return this.findPreviousContainerFocus(container.parent,container,true);
         }
         return null;
      }
      
      protected function findNextContainerFocus(container:DisplayObjectContainer, afterChild:DisplayObject, fallbackToGlobal:Boolean) : IFocusDisplayObject
      {
         var focusWithExtras:IFocusExtras = null;
         var extras:Vector.<DisplayObject> = undefined;
         var skip:Boolean = false;
         var startIndex:int = 0;
         var childCount:int = 0;
         var i:int = 0;
         var child:DisplayObject = null;
         var foundChild:IFocusDisplayObject = null;
         if(container is LayoutViewPort)
         {
            container = container.parent;
         }
         var hasProcessedAfterChild:Boolean = afterChild == null;
         if(container is IFocusExtras)
         {
            focusWithExtras = IFocusExtras(container);
            extras = focusWithExtras.focusExtrasBefore;
            if(extras)
            {
               skip = false;
               if(afterChild)
               {
                  startIndex = extras.indexOf(afterChild) + 1;
                  hasProcessedAfterChild = startIndex > 0;
                  skip = !hasProcessedAfterChild;
               }
               else
               {
                  startIndex = 0;
               }
               if(!skip)
               {
                  childCount = int(extras.length);
                  for(i = startIndex; i < childCount; )
                  {
                     child = extras[i];
                     foundChild = this.findNextChildFocus(child);
                     if(this.isValidFocus(foundChild))
                     {
                        return foundChild;
                     }
                     i++;
                  }
               }
            }
         }
         if(afterChild && !hasProcessedAfterChild)
         {
            startIndex = container.getChildIndex(afterChild) + 1;
            hasProcessedAfterChild = startIndex > 0;
         }
         else
         {
            startIndex = 0;
         }
         childCount = container.numChildren;
         for(i = startIndex; i < childCount; )
         {
            child = container.getChildAt(i);
            foundChild = this.findNextChildFocus(child);
            if(this.isValidFocus(foundChild))
            {
               return foundChild;
            }
            i++;
         }
         if(container is IFocusExtras)
         {
            extras = focusWithExtras.focusExtrasAfter;
            if(extras)
            {
               skip = false;
               if(afterChild && !hasProcessedAfterChild)
               {
                  startIndex = extras.indexOf(afterChild) + 1;
                  hasProcessedAfterChild = startIndex > 0;
                  skip = !hasProcessedAfterChild;
               }
               else
               {
                  startIndex = 0;
               }
               if(!skip)
               {
                  childCount = int(extras.length);
                  for(i = startIndex; i < childCount; )
                  {
                     child = extras[i];
                     foundChild = this.findNextChildFocus(child);
                     if(this.isValidFocus(foundChild))
                     {
                        return foundChild;
                     }
                     i++;
                  }
               }
            }
         }
         if(fallbackToGlobal && container != this._root)
         {
            return this.findNextContainerFocus(container.parent,container,true);
         }
         return null;
      }
      
      protected function findPreviousChildFocus(child:DisplayObject) : IFocusDisplayObject
      {
         var childContainer:DisplayObjectContainer = null;
         var foundChild:IFocusDisplayObject = null;
         var childWithFocus:IFocusDisplayObject = null;
         if(child is DisplayObjectContainer && !(child is IFocusDisplayObject) || child is IFocusContainer && Boolean(IFocusContainer(child).isChildFocusEnabled))
         {
            childContainer = DisplayObjectContainer(child);
            foundChild = this.findPreviousContainerFocus(childContainer,null,false);
            if(foundChild)
            {
               return foundChild;
            }
         }
         if(child is IFocusDisplayObject)
         {
            childWithFocus = IFocusDisplayObject(child);
            if(this.isValidFocus(childWithFocus))
            {
               return childWithFocus;
            }
         }
         return null;
      }
      
      protected function findNextChildFocus(child:DisplayObject) : IFocusDisplayObject
      {
         var childWithFocus:IFocusDisplayObject = null;
         var childContainer:DisplayObjectContainer = null;
         var foundChild:IFocusDisplayObject = null;
         if(child is IFocusDisplayObject)
         {
            childWithFocus = IFocusDisplayObject(child);
            if(this.isValidFocus(childWithFocus))
            {
               return childWithFocus;
            }
         }
         if(child is DisplayObjectContainer && !(child is IFocusDisplayObject) || child is IFocusContainer && Boolean(IFocusContainer(child).isChildFocusEnabled))
         {
            childContainer = DisplayObjectContainer(child);
            foundChild = this.findNextContainerFocus(childContainer,null,false);
            if(foundChild)
            {
               return foundChild;
            }
         }
         return null;
      }
      
      protected function findFocusAtRelativePosition(container:DisplayObjectContainer, position:String) : IFocusDisplayObject
      {
         var i:int = 0;
         var focusableObject:IFocusDisplayObject = null;
         var focusableObjects:Vector.<IFocusDisplayObject> = new Vector.<IFocusDisplayObject>(0);
         findAllFocusableObjects(container,focusableObjects);
         if(this._focus === null)
         {
            if(focusableObjects.length > 0)
            {
               return focusableObjects[0];
            }
            return null;
         }
         var focusedRect:Rectangle = this._focus.getBounds(this._focus.stage,Pool.getRectangle());
         var result:IFocusDisplayObject = null;
         var count:int = int(focusableObjects.length);
         for(i = 0; i < count; )
         {
            focusableObject = focusableObjects[i];
            if(focusableObject !== this._focus)
            {
               if(isBetterFocusForRelativePosition(focusableObject,result,focusedRect,position))
               {
                  result = focusableObject;
               }
            }
            i++;
         }
         Pool.putRectangle(focusedRect);
         if(result === null)
         {
            return this._focus;
         }
         return result;
      }
      
      protected function findAllFocusableObjects(child:DisplayObject, result:Vector.<IFocusDisplayObject>) : void
      {
         var focusableObject:IFocusDisplayObject = null;
         var focusExtras:IFocusExtras = null;
         var extras:Vector.<DisplayObject> = undefined;
         var count:int = 0;
         var i:int = 0;
         var childOfChild:DisplayObject = null;
         var otherContainer:DisplayObjectContainer = null;
         if(child is IFocusDisplayObject)
         {
            focusableObject = IFocusDisplayObject(child);
            if(isValidFocus(focusableObject))
            {
               result[result.length] = focusableObject;
            }
         }
         if(child is IFocusExtras)
         {
            focusExtras = IFocusExtras(child);
            extras = focusExtras.focusExtrasBefore;
            count = int(extras.length);
            for(i = 0; i < count; )
            {
               childOfChild = extras[i];
               findAllFocusableObjects(childOfChild,result);
               i++;
            }
         }
         if(child is IFocusDisplayObject)
         {
            if(child is IFocusContainer && Boolean(IFocusContainer(child).isChildFocusEnabled))
            {
               otherContainer = DisplayObjectContainer(child);
               count = otherContainer.numChildren;
               for(i = 0; i < count; )
               {
                  childOfChild = otherContainer.getChildAt(i);
                  findAllFocusableObjects(childOfChild,result);
                  i++;
               }
            }
         }
         else if(child is DisplayObjectContainer)
         {
            otherContainer = DisplayObjectContainer(child);
            count = otherContainer.numChildren;
            for(i = 0; i < count; )
            {
               childOfChild = otherContainer.getChildAt(i);
               findAllFocusableObjects(childOfChild,result);
               i++;
            }
         }
         if(child is IFocusExtras)
         {
            extras = focusExtras.focusExtrasAfter;
            count = int(extras.length);
            for(i = 0; i < count; )
            {
               childOfChild = extras[i];
               findAllFocusableObjects(childOfChild,result);
               i++;
            }
         }
      }
      
      protected function isValidFocus(child:IFocusDisplayObject) : Boolean
      {
         if(child === null || child.focusManager !== this)
         {
            return false;
         }
         if(!child.isFocusEnabled)
         {
            if(child.focusOwner === null || !isValidFocus(child.focusOwner))
            {
               return false;
            }
         }
         var uiChild:IFeathersControl = child as IFeathersControl;
         if(uiChild !== null && !uiChild.isEnabled)
         {
            return false;
         }
         return true;
      }
      
      protected function stage_mouseFocusChangeHandler(event:FocusEvent) : void
      {
         if(event.relatedObject)
         {
            this.focus = null;
            return;
         }
         event.preventDefault();
      }
      
      protected function stage_keyDownHandler(event:KeyboardEvent) : void
      {
         var newFocus:IFocusDisplayObject = null;
         var position:String = null;
         if(event.keyLocation != 4 && !DeviceCapabilities.simulateDPad)
         {
            return;
         }
         if(event.keyCode != 38 && event.keyCode != 40 && event.keyCode != 37 && event.keyCode != 39)
         {
            return;
         }
         if(event.isDefaultPrevented())
         {
            return;
         }
         var currentFocus:IFocusDisplayObject = this._focus;
         if(currentFocus !== null && currentFocus.focusOwner !== null)
         {
            newFocus = currentFocus.focusOwner;
         }
         else
         {
            position = "right";
            switch(int(event.keyCode) - 37)
            {
               case 0:
                  position = "left";
                  if(currentFocus !== null && currentFocus.nextLeftFocus !== null)
                  {
                     newFocus = currentFocus.nextLeftFocus;
                  }
                  break;
               case 1:
                  position = "top";
                  if(currentFocus !== null && currentFocus.nextUpFocus !== null)
                  {
                     newFocus = currentFocus.nextUpFocus;
                  }
                  break;
               case 2:
                  position = "right";
                  if(currentFocus !== null && currentFocus.nextRightFocus !== null)
                  {
                     newFocus = currentFocus.nextRightFocus;
                  }
                  break;
               case 3:
                  position = "bottom";
                  if(currentFocus !== null && currentFocus.nextDownFocus !== null)
                  {
                     newFocus = currentFocus.nextDownFocus;
                  }
            }
            if(newFocus === null)
            {
               newFocus = findFocusAtRelativePosition(this._root,position);
            }
         }
         if(newFocus !== this._focus)
         {
            event.preventDefault();
            this.focus = newFocus;
         }
         if(this._focus)
         {
            this._focus.showFocus();
         }
      }
      
      protected function stage_gestureDirectionalTapHandler(event:TransformGestureEvent) : void
      {
         if(event.isDefaultPrevented())
         {
            return;
         }
         var position:String = null;
         if(event.offsetY < 0)
         {
            position = "top";
         }
         else if(event.offsetY > 0)
         {
            position = "bottom";
         }
         else if(event.offsetX > 0)
         {
            position = "right";
         }
         else if(event.offsetX < 0)
         {
            position = "left";
         }
         if(position === null)
         {
            return;
         }
         var newFocus:IFocusDisplayObject = findFocusAtRelativePosition(this._root,position);
         if(newFocus !== this._focus)
         {
            event.preventDefault();
            this.focus = newFocus;
         }
         if(this._focus)
         {
            this._focus.showFocus();
         }
      }
      
      protected function stage_keyFocusChangeHandler(event:FocusEvent) : void
      {
         var newFocus:IFocusDisplayObject = null;
         if(event.keyCode != 9 && event.keyCode != 0)
         {
            return;
         }
         var currentFocus:IFocusDisplayObject = this._focus;
         if(currentFocus && currentFocus.focusOwner)
         {
            newFocus = currentFocus.focusOwner;
         }
         else if(event.shiftKey)
         {
            if(currentFocus)
            {
               if(currentFocus.previousTabFocus)
               {
                  newFocus = currentFocus.previousTabFocus;
               }
               else
               {
                  newFocus = this.findPreviousContainerFocus(currentFocus.parent,DisplayObject(currentFocus),true);
               }
            }
            if(!newFocus)
            {
               newFocus = this.findPreviousContainerFocus(this._root,null,false);
            }
         }
         else
         {
            if(currentFocus)
            {
               if(currentFocus.nextTabFocus)
               {
                  newFocus = currentFocus.nextTabFocus;
               }
               else if(currentFocus is IFocusContainer && Boolean(IFocusContainer(currentFocus).isChildFocusEnabled))
               {
                  newFocus = this.findNextContainerFocus(DisplayObjectContainer(currentFocus),null,true);
               }
               else
               {
                  newFocus = this.findNextContainerFocus(currentFocus.parent,DisplayObject(currentFocus),true);
               }
            }
            if(!newFocus)
            {
               newFocus = this.findNextContainerFocus(this._root,null,false);
            }
         }
         if(newFocus)
         {
            event.preventDefault();
         }
         this.focus = newFocus;
         if(this._focus)
         {
            this._focus.showFocus();
         }
      }
      
      protected function topLevelContainer_addedHandler(event:Event) : void
      {
         this.setFocusManager(DisplayObject(event.target));
      }
      
      protected function topLevelContainer_removedHandler(event:Event) : void
      {
         this.clearFocusManager(DisplayObject(event.target));
      }
      
      protected function topLevelContainer_touchHandler(event:TouchEvent) : void
      {
         var tempFocusTarget:IFocusDisplayObject = null;
         var focusOwner:IFocusDisplayObject = null;
         var result:DisplayObject = null;
         var focusResult:IFocusDisplayObject = null;
         if(Capabilities.os.indexOf("tvOS") != -1)
         {
            return;
         }
         var touch:Touch = event.getTouch(this._root,"began");
         if(!touch)
         {
            return;
         }
         if(this._focus !== null && this._focus.maintainTouchFocus)
         {
            return;
         }
         var focusTarget:IFocusDisplayObject = null;
         var target:DisplayObject = touch.target;
         do
         {
            if(target is IFocusDisplayObject)
            {
               tempFocusTarget = IFocusDisplayObject(target);
               if(this.isValidFocus(tempFocusTarget))
               {
                  if(!focusTarget || !(tempFocusTarget is IFocusContainer) || !IFocusContainer(tempFocusTarget).isChildFocusEnabled)
                  {
                     focusTarget = tempFocusTarget;
                  }
               }
            }
         }
         while(target = target.parent, target);
         loop2:
         while(true)
         {
            if(this._focus !== null && focusTarget !== null)
            {
               focusOwner = this._focus.focusOwner;
               if(focusOwner === focusTarget)
               {
                  return;
               }
               result = DisplayObject(focusTarget);
               while(true)
               {
                  if(result == null)
                  {
                     break loop2;
                  }
                  focusResult = result as IFocusDisplayObject;
                  if(focusResult !== null)
                  {
                     focusOwner = focusResult.focusOwner;
                     if(focusOwner !== null)
                     {
                        if(focusOwner === this._focus)
                        {
                           focusTarget = focusOwner;
                        }
                        break loop2;
                     }
                     if(focusResult.isFocusEnabled)
                     {
                        break loop2;
                     }
                  }
                  result = result.parent;
               }
            }
            break;
         }
         this.focus = focusTarget;
      }
      
      protected function nativeFocus_focusOutHandler(event:FocusEvent) : void
      {
         var nativeFocus:Object = event.currentTarget;
         var nativeStage:Stage = this._starling.nativeStage;
         if(nativeStage.focus !== null && nativeStage.focus !== nativeFocus)
         {
            if(nativeFocus is IEventDispatcher)
            {
               IEventDispatcher(nativeFocus).removeEventListener("focusOut",nativeFocus_focusOutHandler);
            }
         }
         else if(this._focus !== null)
         {
            if(this._focus is INativeFocusOwner && INativeFocusOwner(this._focus).nativeFocus !== nativeFocus)
            {
               return;
            }
            if(nativeFocus is InteractiveObject)
            {
               nativeStage.focus = InteractiveObject(nativeFocus);
            }
            else
            {
               IAdvancedNativeFocusOwner(this._focus).setFocus();
            }
         }
      }
   }
}

import flash.display.Sprite;

class NativeFocusTarget extends Sprite
{
   
   public var referenceCount:int = 1;
   
   public function NativeFocusTarget()
   {
      super();
      this.tabEnabled = true;
      this.mouseEnabled = false;
      this.mouseChildren = false;
      this.alpha = 0;
   }
}
