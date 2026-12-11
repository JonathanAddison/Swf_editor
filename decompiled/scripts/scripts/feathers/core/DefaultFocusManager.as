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
      
      public function DefaultFocusManager(param1:DisplayObjectContainer)
      {
         super();
         if(!param1.stage)
         {
            throw new ArgumentError("Focus manager root must be added to the stage.");
         }
         this._root = param1;
         this._starling = param1.stage.starling;
      }
      
      public function get root() : DisplayObjectContainer
      {
         return this._root;
      }
      
      public function get isEnabled() : Boolean
      {
         return this._isEnabled;
      }
      
      public function set isEnabled(param1:Boolean) : void
      {
         var _loc2_:IFocusDisplayObject = null;
         if(this._isEnabled == param1)
         {
            return;
         }
         this._isEnabled = param1;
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
            _loc2_ = this.focus;
            this.focus = null;
            this._savedFocus = _loc2_;
         }
      }
      
      public function get focus() : IFocusDisplayObject
      {
         return this._focus;
      }
      
      public function set focus(param1:IFocusDisplayObject) : void
      {
         var _loc6_:Object = null;
         var _loc5_:IAdvancedNativeFocusOwner = null;
         if(this._focus === param1)
         {
            return;
         }
         var _loc3_:Boolean = false;
         var _loc4_:IFeathersDisplayObject = this._focus;
         if(this._isEnabled && param1 !== null && param1.isFocusEnabled && param1.focusManager === this)
         {
            this._focus = param1;
            _loc3_ = true;
         }
         else
         {
            this._focus = null;
         }
         var _loc2_:Stage = this._starling.nativeStage;
         if(_loc4_ is INativeFocusOwner)
         {
            _loc6_ = INativeFocusOwner(_loc4_).nativeFocus;
            if(_loc6_ === null && _loc2_ !== null)
            {
               _loc6_ = _loc2_.focus;
            }
            if(_loc6_ is IEventDispatcher)
            {
               IEventDispatcher(_loc6_).removeEventListener("focusOut",nativeFocus_focusOutHandler);
            }
         }
         if(_loc4_ !== null)
         {
            _loc4_.dispatchEventWith("focusOut");
         }
         if(_loc3_ && this._focus !== param1)
         {
            return;
         }
         if(this._isEnabled)
         {
            if(this._focus !== null)
            {
               _loc6_ = null;
               if(this._focus is INativeFocusOwner)
               {
                  _loc6_ = INativeFocusOwner(this._focus).nativeFocus;
                  if(_loc6_ is InteractiveObject)
                  {
                     _loc2_.focus = InteractiveObject(_loc6_);
                  }
                  else if(_loc6_ !== null)
                  {
                     if(!(this._focus is IAdvancedNativeFocusOwner))
                     {
                        throw new IllegalOperationError("If nativeFocus does not return an InteractiveObject, class must implement IAdvancedNativeFocusOwner interface");
                     }
                     _loc5_ = IAdvancedNativeFocusOwner(this._focus);
                     if(!_loc5_.hasFocus)
                     {
                        _loc5_.setFocus();
                     }
                  }
               }
               if(_loc6_ === null)
               {
                  _loc6_ = this._nativeFocusTarget;
                  _loc2_.focus = this._nativeFocusTarget;
               }
               if(_loc6_ is IEventDispatcher)
               {
                  IEventDispatcher(_loc6_).addEventListener("focusOut",nativeFocus_focusOutHandler,false,0,true);
               }
               this._focus.dispatchEventWith("focusIn");
            }
            else
            {
               _loc2_.focus = null;
            }
         }
         else
         {
            this._savedFocus = param1;
         }
         this.dispatchEventWith("change");
      }
      
      protected function setFocusManager(param1:DisplayObject) : void
      {
         var _loc3_:IFocusDisplayObject = null;
         var _loc2_:DisplayObjectContainer = null;
         var _loc6_:int = 0;
         var _loc4_:int = 0;
         var _loc8_:DisplayObject = null;
         var _loc7_:IFocusExtras = null;
         var _loc5_:Vector.<DisplayObject> = undefined;
         if(param1 is IFocusDisplayObject)
         {
            _loc3_ = IFocusDisplayObject(param1);
            _loc3_.focusManager = this;
         }
         if(param1 is DisplayObjectContainer && !(param1 is IFocusDisplayObject) || param1 is IFocusContainer && Boolean(IFocusContainer(param1).isChildFocusEnabled))
         {
            _loc2_ = DisplayObjectContainer(param1);
            _loc6_ = _loc2_.numChildren;
            _loc4_ = 0;
            while(_loc4_ < _loc6_)
            {
               _loc8_ = _loc2_.getChildAt(_loc4_);
               this.setFocusManager(_loc8_);
               _loc4_++;
            }
            if(_loc2_ is IFocusExtras)
            {
               _loc7_ = IFocusExtras(_loc2_);
               _loc5_ = _loc7_.focusExtrasBefore;
               if(_loc5_)
               {
                  _loc6_ = int(_loc5_.length);
                  _loc4_ = 0;
                  while(_loc4_ < _loc6_)
                  {
                     _loc8_ = _loc5_[_loc4_];
                     this.setFocusManager(_loc8_);
                     _loc4_++;
                  }
               }
               _loc5_ = _loc7_.focusExtrasAfter;
               if(_loc5_)
               {
                  _loc6_ = int(_loc5_.length);
                  _loc4_ = 0;
                  while(_loc4_ < _loc6_)
                  {
                     _loc8_ = _loc5_[_loc4_];
                     this.setFocusManager(_loc8_);
                     _loc4_++;
                  }
               }
            }
         }
      }
      
      protected function clearFocusManager(param1:DisplayObject) : void
      {
         var _loc3_:IFocusDisplayObject = null;
         var _loc2_:DisplayObjectContainer = null;
         var _loc6_:int = 0;
         var _loc4_:int = 0;
         var _loc8_:DisplayObject = null;
         var _loc7_:IFocusExtras = null;
         var _loc5_:Vector.<DisplayObject> = undefined;
         if(param1 is IFocusDisplayObject)
         {
            _loc3_ = IFocusDisplayObject(param1);
            if(_loc3_.focusManager == this)
            {
               if(this._focus == _loc3_)
               {
                  this.focus = _loc3_.focusOwner;
               }
               _loc3_.focusManager = null;
            }
         }
         if(param1 is DisplayObjectContainer)
         {
            _loc2_ = DisplayObjectContainer(param1);
            _loc6_ = _loc2_.numChildren;
            _loc4_ = 0;
            while(_loc4_ < _loc6_)
            {
               _loc8_ = _loc2_.getChildAt(_loc4_);
               this.clearFocusManager(_loc8_);
               _loc4_++;
            }
            if(_loc2_ is IFocusExtras)
            {
               _loc7_ = IFocusExtras(_loc2_);
               _loc5_ = _loc7_.focusExtrasBefore;
               if(_loc5_)
               {
                  _loc6_ = int(_loc5_.length);
                  _loc4_ = 0;
                  while(_loc4_ < _loc6_)
                  {
                     _loc8_ = _loc5_[_loc4_];
                     this.clearFocusManager(_loc8_);
                     _loc4_++;
                  }
               }
               _loc5_ = _loc7_.focusExtrasAfter;
               if(_loc5_)
               {
                  _loc6_ = int(_loc5_.length);
                  _loc4_ = 0;
                  while(_loc4_ < _loc6_)
                  {
                     _loc8_ = _loc5_[_loc4_];
                     this.clearFocusManager(_loc8_);
                     _loc4_++;
                  }
               }
            }
         }
      }
      
      protected function findPreviousContainerFocus(param1:DisplayObjectContainer, param2:DisplayObject, param3:Boolean) : IFocusDisplayObject
      {
         var _loc8_:IFocusExtras = null;
         var _loc9_:Vector.<DisplayObject> = undefined;
         var _loc11_:Boolean = false;
         var _loc7_:int = 0;
         var _loc10_:int = 0;
         var _loc12_:DisplayObject = null;
         var _loc5_:IFocusDisplayObject = null;
         var _loc6_:IFocusDisplayObject = null;
         if(param1 is LayoutViewPort)
         {
            param1 = param1.parent;
         }
         var _loc4_:Boolean = param2 == null;
         if(param1 is IFocusExtras)
         {
            _loc8_ = IFocusExtras(param1);
            _loc9_ = _loc8_.focusExtrasAfter;
            if(_loc9_)
            {
               _loc11_ = false;
               if(param2)
               {
                  _loc7_ = _loc9_.indexOf(param2) - 1;
                  _loc4_ = _loc7_ >= -1;
                  _loc11_ = !_loc4_;
               }
               else
               {
                  _loc7_ = _loc9_.length - 1;
               }
               if(!_loc11_)
               {
                  _loc10_ = _loc7_;
                  while(_loc10_ >= 0)
                  {
                     _loc12_ = _loc9_[_loc10_];
                     _loc5_ = this.findPreviousChildFocus(_loc12_);
                     if(this.isValidFocus(_loc5_))
                     {
                        return _loc5_;
                     }
                     _loc10_--;
                  }
               }
            }
         }
         if(param2 && !_loc4_)
         {
            _loc7_ = param1.getChildIndex(param2) - 1;
            _loc4_ = _loc7_ >= -1;
         }
         else
         {
            _loc7_ = param1.numChildren - 1;
         }
         _loc10_ = _loc7_;
         while(_loc10_ >= 0)
         {
            _loc12_ = param1.getChildAt(_loc10_);
            _loc5_ = this.findPreviousChildFocus(_loc12_);
            if(this.isValidFocus(_loc5_))
            {
               return _loc5_;
            }
            _loc10_--;
         }
         if(param1 is IFocusExtras)
         {
            _loc9_ = _loc8_.focusExtrasBefore;
            if(_loc9_)
            {
               _loc11_ = false;
               if(param2 && !_loc4_)
               {
                  _loc7_ = _loc9_.indexOf(param2) - 1;
                  _loc4_ = _loc7_ >= -1;
                  _loc11_ = !_loc4_;
               }
               else
               {
                  _loc7_ = _loc9_.length - 1;
               }
               if(!_loc11_)
               {
                  _loc10_ = _loc7_;
                  while(_loc10_ >= 0)
                  {
                     _loc12_ = _loc9_[_loc10_];
                     _loc5_ = this.findPreviousChildFocus(_loc12_);
                     if(this.isValidFocus(_loc5_))
                     {
                        return _loc5_;
                     }
                     _loc10_--;
                  }
               }
            }
         }
         if(param3 && param1 != this._root)
         {
            if(param1 is IFocusDisplayObject)
            {
               _loc6_ = IFocusDisplayObject(param1);
               if(this.isValidFocus(_loc6_))
               {
                  return _loc6_;
               }
            }
            return this.findPreviousContainerFocus(param1.parent,param1,true);
         }
         return null;
      }
      
      protected function findNextContainerFocus(param1:DisplayObjectContainer, param2:DisplayObject, param3:Boolean) : IFocusDisplayObject
      {
         var _loc6_:IFocusExtras = null;
         var _loc8_:Vector.<DisplayObject> = undefined;
         var _loc10_:Boolean = false;
         var _loc5_:int = 0;
         var _loc11_:int = 0;
         var _loc9_:int = 0;
         var _loc12_:DisplayObject = null;
         var _loc4_:IFocusDisplayObject = null;
         if(param1 is LayoutViewPort)
         {
            param1 = param1.parent;
         }
         var _loc7_:Boolean = param2 == null;
         if(param1 is IFocusExtras)
         {
            _loc6_ = IFocusExtras(param1);
            _loc8_ = _loc6_.focusExtrasBefore;
            if(_loc8_)
            {
               _loc10_ = false;
               if(param2)
               {
                  _loc5_ = _loc8_.indexOf(param2) + 1;
                  _loc7_ = _loc5_ > 0;
                  _loc10_ = !_loc7_;
               }
               else
               {
                  _loc5_ = 0;
               }
               if(!_loc10_)
               {
                  _loc11_ = int(_loc8_.length);
                  _loc9_ = _loc5_;
                  while(_loc9_ < _loc11_)
                  {
                     _loc12_ = _loc8_[_loc9_];
                     _loc4_ = this.findNextChildFocus(_loc12_);
                     if(this.isValidFocus(_loc4_))
                     {
                        return _loc4_;
                     }
                     _loc9_++;
                  }
               }
            }
         }
         if(param2 && !_loc7_)
         {
            _loc5_ = param1.getChildIndex(param2) + 1;
            _loc7_ = _loc5_ > 0;
         }
         else
         {
            _loc5_ = 0;
         }
         _loc11_ = param1.numChildren;
         _loc9_ = _loc5_;
         while(_loc9_ < _loc11_)
         {
            _loc12_ = param1.getChildAt(_loc9_);
            _loc4_ = this.findNextChildFocus(_loc12_);
            if(this.isValidFocus(_loc4_))
            {
               return _loc4_;
            }
            _loc9_++;
         }
         if(param1 is IFocusExtras)
         {
            _loc8_ = _loc6_.focusExtrasAfter;
            if(_loc8_)
            {
               _loc10_ = false;
               if(param2 && !_loc7_)
               {
                  _loc5_ = _loc8_.indexOf(param2) + 1;
                  _loc7_ = _loc5_ > 0;
                  _loc10_ = !_loc7_;
               }
               else
               {
                  _loc5_ = 0;
               }
               if(!_loc10_)
               {
                  _loc11_ = int(_loc8_.length);
                  _loc9_ = _loc5_;
                  while(_loc9_ < _loc11_)
                  {
                     _loc12_ = _loc8_[_loc9_];
                     _loc4_ = this.findNextChildFocus(_loc12_);
                     if(this.isValidFocus(_loc4_))
                     {
                        return _loc4_;
                     }
                     _loc9_++;
                  }
               }
            }
         }
         if(param3 && param1 != this._root)
         {
            return this.findNextContainerFocus(param1.parent,param1,true);
         }
         return null;
      }
      
      protected function findPreviousChildFocus(param1:DisplayObject) : IFocusDisplayObject
      {
         var _loc4_:DisplayObjectContainer = null;
         var _loc2_:IFocusDisplayObject = null;
         var _loc3_:IFocusDisplayObject = null;
         if(param1 is DisplayObjectContainer && !(param1 is IFocusDisplayObject) || param1 is IFocusContainer && Boolean(IFocusContainer(param1).isChildFocusEnabled))
         {
            _loc4_ = DisplayObjectContainer(param1);
            _loc2_ = this.findPreviousContainerFocus(_loc4_,null,false);
            if(_loc2_)
            {
               return _loc2_;
            }
         }
         if(param1 is IFocusDisplayObject)
         {
            _loc3_ = IFocusDisplayObject(param1);
            if(this.isValidFocus(_loc3_))
            {
               return _loc3_;
            }
         }
         return null;
      }
      
      protected function findNextChildFocus(param1:DisplayObject) : IFocusDisplayObject
      {
         var _loc3_:IFocusDisplayObject = null;
         var _loc4_:DisplayObjectContainer = null;
         var _loc2_:IFocusDisplayObject = null;
         if(param1 is IFocusDisplayObject)
         {
            _loc3_ = IFocusDisplayObject(param1);
            if(this.isValidFocus(_loc3_))
            {
               return _loc3_;
            }
         }
         if(param1 is DisplayObjectContainer && !(param1 is IFocusDisplayObject) || param1 is IFocusContainer && Boolean(IFocusContainer(param1).isChildFocusEnabled))
         {
            _loc4_ = DisplayObjectContainer(param1);
            _loc2_ = this.findNextContainerFocus(_loc4_,null,false);
            if(_loc2_)
            {
               return _loc2_;
            }
         }
         return null;
      }
      
      protected function findFocusAtRelativePosition(param1:DisplayObjectContainer, param2:String) : IFocusDisplayObject
      {
         var _loc5_:int = 0;
         var _loc8_:IFocusDisplayObject = null;
         var _loc6_:Vector.<IFocusDisplayObject> = new Vector.<IFocusDisplayObject>(0);
         findAllFocusableObjects(param1,_loc6_);
         if(this._focus === null)
         {
            if(_loc6_.length > 0)
            {
               return _loc6_[0];
            }
            return null;
         }
         var _loc7_:Rectangle = this._focus.getBounds(this._focus.stage,Pool.getRectangle());
         var _loc3_:IFocusDisplayObject = null;
         var _loc4_:int = int(_loc6_.length);
         _loc5_ = 0;
         while(_loc5_ < _loc4_)
         {
            _loc8_ = _loc6_[_loc5_];
            if(_loc8_ !== this._focus)
            {
               if(isBetterFocusForRelativePosition(_loc8_,_loc3_,_loc7_,param2))
               {
                  _loc3_ = _loc8_;
               }
            }
            _loc5_++;
         }
         Pool.putRectangle(_loc7_);
         if(_loc3_ === null)
         {
            return this._focus;
         }
         return _loc3_;
      }
      
      protected function findAllFocusableObjects(param1:DisplayObject, param2:Vector.<IFocusDisplayObject>) : void
      {
         var _loc8_:IFocusDisplayObject = null;
         var _loc9_:IFocusExtras = null;
         var _loc6_:Vector.<DisplayObject> = undefined;
         var _loc5_:int = 0;
         var _loc7_:int = 0;
         var _loc3_:DisplayObject = null;
         var _loc4_:DisplayObjectContainer = null;
         if(param1 is IFocusDisplayObject)
         {
            _loc8_ = IFocusDisplayObject(param1);
            if(isValidFocus(_loc8_))
            {
               param2[param2.length] = _loc8_;
            }
         }
         if(param1 is IFocusExtras)
         {
            _loc9_ = IFocusExtras(param1);
            _loc6_ = _loc9_.focusExtrasBefore;
            _loc5_ = int(_loc6_.length);
            _loc7_ = 0;
            while(_loc7_ < _loc5_)
            {
               _loc3_ = _loc6_[_loc7_];
               findAllFocusableObjects(_loc3_,param2);
               _loc7_++;
            }
         }
         if(param1 is IFocusDisplayObject)
         {
            if(param1 is IFocusContainer && Boolean(IFocusContainer(param1).isChildFocusEnabled))
            {
               _loc4_ = DisplayObjectContainer(param1);
               _loc5_ = _loc4_.numChildren;
               _loc7_ = 0;
               while(_loc7_ < _loc5_)
               {
                  _loc3_ = _loc4_.getChildAt(_loc7_);
                  findAllFocusableObjects(_loc3_,param2);
                  _loc7_++;
               }
            }
         }
         else if(param1 is DisplayObjectContainer)
         {
            _loc4_ = DisplayObjectContainer(param1);
            _loc5_ = _loc4_.numChildren;
            _loc7_ = 0;
            while(_loc7_ < _loc5_)
            {
               _loc3_ = _loc4_.getChildAt(_loc7_);
               findAllFocusableObjects(_loc3_,param2);
               _loc7_++;
            }
         }
         if(param1 is IFocusExtras)
         {
            _loc6_ = _loc9_.focusExtrasAfter;
            _loc5_ = int(_loc6_.length);
            _loc7_ = 0;
            while(_loc7_ < _loc5_)
            {
               _loc3_ = _loc6_[_loc7_];
               findAllFocusableObjects(_loc3_,param2);
               _loc7_++;
            }
         }
      }
      
      protected function isValidFocus(param1:IFocusDisplayObject) : Boolean
      {
         if(param1 === null || param1.focusManager !== this)
         {
            return false;
         }
         if(!param1.isFocusEnabled)
         {
            if(param1.focusOwner === null || !isValidFocus(param1.focusOwner))
            {
               return false;
            }
         }
         var _loc2_:IFeathersControl = param1 as IFeathersControl;
         if(_loc2_ !== null && !_loc2_.isEnabled)
         {
            return false;
         }
         return true;
      }
      
      protected function stage_mouseFocusChangeHandler(param1:FocusEvent) : void
      {
         if(param1.relatedObject)
         {
            this.focus = null;
            return;
         }
         param1.preventDefault();
      }
      
      protected function stage_keyDownHandler(param1:KeyboardEvent) : void
      {
         var _loc4_:IFocusDisplayObject = null;
         var _loc3_:String = null;
         if(param1.keyLocation != 4 && !DeviceCapabilities.simulateDPad)
         {
            return;
         }
         if(param1.keyCode != 38 && param1.keyCode != 40 && param1.keyCode != 37 && param1.keyCode != 39)
         {
            return;
         }
         if(param1.isDefaultPrevented())
         {
            return;
         }
         var _loc2_:IFocusDisplayObject = this._focus;
         if(_loc2_ !== null && _loc2_.focusOwner !== null)
         {
            _loc4_ = _loc2_.focusOwner;
         }
         else
         {
            _loc3_ = "right";
            switch(int(param1.keyCode) - 37)
            {
               case 0:
                  _loc3_ = "left";
                  if(_loc2_ !== null && _loc2_.nextLeftFocus !== null)
                  {
                     _loc4_ = _loc2_.nextLeftFocus;
                  }
                  break;
               case 1:
                  _loc3_ = "top";
                  if(_loc2_ !== null && _loc2_.nextUpFocus !== null)
                  {
                     _loc4_ = _loc2_.nextUpFocus;
                  }
                  break;
               case 2:
                  _loc3_ = "right";
                  if(_loc2_ !== null && _loc2_.nextRightFocus !== null)
                  {
                     _loc4_ = _loc2_.nextRightFocus;
                  }
                  break;
               case 3:
                  _loc3_ = "bottom";
                  if(_loc2_ !== null && _loc2_.nextDownFocus !== null)
                  {
                     _loc4_ = _loc2_.nextDownFocus;
                  }
            }
            if(_loc4_ === null)
            {
               _loc4_ = findFocusAtRelativePosition(this._root,_loc3_);
            }
         }
         if(_loc4_ !== this._focus)
         {
            param1.preventDefault();
            this.focus = _loc4_;
         }
         if(this._focus)
         {
            this._focus.showFocus();
         }
      }
      
      protected function stage_gestureDirectionalTapHandler(param1:TransformGestureEvent) : void
      {
         if(param1.isDefaultPrevented())
         {
            return;
         }
         var _loc2_:String = null;
         if(param1.offsetY < 0)
         {
            _loc2_ = "top";
         }
         else if(param1.offsetY > 0)
         {
            _loc2_ = "bottom";
         }
         else if(param1.offsetX > 0)
         {
            _loc2_ = "right";
         }
         else if(param1.offsetX < 0)
         {
            _loc2_ = "left";
         }
         if(_loc2_ === null)
         {
            return;
         }
         var _loc3_:IFocusDisplayObject = findFocusAtRelativePosition(this._root,_loc2_);
         if(_loc3_ !== this._focus)
         {
            param1.preventDefault();
            this.focus = _loc3_;
         }
         if(this._focus)
         {
            this._focus.showFocus();
         }
      }
      
      protected function stage_keyFocusChangeHandler(param1:FocusEvent) : void
      {
         var _loc3_:IFocusDisplayObject = null;
         if(param1.keyCode != 9 && param1.keyCode != 0)
         {
            return;
         }
         var _loc2_:IFocusDisplayObject = this._focus;
         if(_loc2_ && _loc2_.focusOwner)
         {
            _loc3_ = _loc2_.focusOwner;
         }
         else if(param1.shiftKey)
         {
            if(_loc2_)
            {
               if(_loc2_.previousTabFocus)
               {
                  _loc3_ = _loc2_.previousTabFocus;
               }
               else
               {
                  _loc3_ = this.findPreviousContainerFocus(_loc2_.parent,DisplayObject(_loc2_),true);
               }
            }
            if(!_loc3_)
            {
               _loc3_ = this.findPreviousContainerFocus(this._root,null,false);
            }
         }
         else
         {
            if(_loc2_)
            {
               if(_loc2_.nextTabFocus)
               {
                  _loc3_ = _loc2_.nextTabFocus;
               }
               else if(_loc2_ is IFocusContainer && Boolean(IFocusContainer(_loc2_).isChildFocusEnabled))
               {
                  _loc3_ = this.findNextContainerFocus(DisplayObjectContainer(_loc2_),null,true);
               }
               else
               {
                  _loc3_ = this.findNextContainerFocus(_loc2_.parent,DisplayObject(_loc2_),true);
               }
            }
            if(!_loc3_)
            {
               _loc3_ = this.findNextContainerFocus(this._root,null,false);
            }
         }
         if(_loc3_)
         {
            param1.preventDefault();
         }
         this.focus = _loc3_;
         if(this._focus)
         {
            this._focus.showFocus();
         }
      }
      
      protected function topLevelContainer_addedHandler(param1:Event) : void
      {
         this.setFocusManager(DisplayObject(param1.target));
      }
      
      protected function topLevelContainer_removedHandler(param1:Event) : void
      {
         this.clearFocusManager(DisplayObject(param1.target));
      }
      
      protected function topLevelContainer_touchHandler(param1:TouchEvent) : void
      {
         var _loc5_:IFocusDisplayObject = null;
         var _loc3_:IFocusDisplayObject = null;
         var _loc2_:DisplayObject = null;
         var _loc4_:IFocusDisplayObject = null;
         if(Capabilities.os.indexOf("tvOS") != -1)
         {
            return;
         }
         var _loc6_:Touch = param1.getTouch(this._root,"began");
         if(!_loc6_)
         {
            return;
         }
         if(this._focus !== null && this._focus.maintainTouchFocus)
         {
            return;
         }
         var _loc7_:IFocusDisplayObject = null;
         var _loc8_:DisplayObject = _loc6_.target;
         do
         {
            if(_loc8_ is IFocusDisplayObject)
            {
               _loc5_ = IFocusDisplayObject(_loc8_);
               if(this.isValidFocus(_loc5_))
               {
                  if(!_loc7_ || !(_loc5_ is IFocusContainer) || !IFocusContainer(_loc5_).isChildFocusEnabled)
                  {
                     _loc7_ = _loc5_;
                  }
               }
            }
         }
         while(_loc8_ = _loc8_.parent, _loc8_);
         loop2:
         while(true)
         {
            if(this._focus !== null && _loc7_ !== null)
            {
               _loc3_ = this._focus.focusOwner;
               if(_loc3_ === _loc7_)
               {
                  return;
               }
               _loc2_ = DisplayObject(_loc7_);
               while(true)
               {
                  if(_loc2_ == null)
                  {
                     break loop2;
                  }
                  _loc4_ = _loc2_ as IFocusDisplayObject;
                  if(_loc4_ !== null)
                  {
                     _loc3_ = _loc4_.focusOwner;
                     switch(_loc3_)
                     {
                        case null:
                           if(_loc4_.isFocusEnabled)
                           {
                              break;
                           }
                           continue;
                        case this._focus:
                           addr0116:
                           _loc7_ = _loc3_;
                     }
                     break loop2;
                  }
                  _loc2_ = _loc2_.parent;
               }
               if(_loc3_ === this._focus)
               {
                  §§goto(addr0116);
               }
               §§goto(addr0119);
            }
            break;
         }
         this.focus = _loc7_;
      }
      
      protected function nativeFocus_focusOutHandler(param1:FocusEvent) : void
      {
         var _loc3_:Object = param1.currentTarget;
         var _loc2_:Stage = this._starling.nativeStage;
         if(_loc2_.focus !== null && _loc2_.focus !== _loc3_)
         {
            if(_loc3_ is IEventDispatcher)
            {
               IEventDispatcher(_loc3_).removeEventListener("focusOut",nativeFocus_focusOutHandler);
            }
         }
         else if(this._focus !== null)
         {
            if(this._focus is INativeFocusOwner && INativeFocusOwner(this._focus).nativeFocus !== _loc3_)
            {
               return;
            }
            if(_loc3_ is InteractiveObject)
            {
               _loc2_.focus = InteractiveObject(_loc3_);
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
