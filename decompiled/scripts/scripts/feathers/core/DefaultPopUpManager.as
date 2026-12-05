package feathers.core
{
   import flash.utils.Dictionary;
   import starling.display.DisplayObject;
   import starling.display.DisplayObjectContainer;
   import starling.display.Quad;
   import starling.display.Stage;
   import starling.events.Event;
   import starling.events.ResizeEvent;
   
   public class DefaultPopUpManager implements IPopUpManager
   {
      
      protected var _popUps:Vector.<DisplayObject> = new Vector.<DisplayObject>(0);
      
      protected var _popUpToOverlay:Dictionary = new Dictionary(true);
      
      protected var _popUpToFocusManager:Dictionary = new Dictionary(true);
      
      protected var _centeredPopUps:Vector.<DisplayObject> = new Vector.<DisplayObject>(0);
      
      protected var _overlayFactory:Function = defaultOverlayFactory;
      
      protected var _ignoreRemoval:Boolean = false;
      
      protected var _root:DisplayObjectContainer;
      
      public function DefaultPopUpManager(root:DisplayObjectContainer = null)
      {
         super();
         this.root = root;
      }
      
      public static function defaultOverlayFactory() : DisplayObject
      {
         var quad:Quad = new Quad(100,100,0);
         quad.alpha = 0;
         return quad;
      }
      
      public function get popUpCount() : int
      {
         return this._popUps.length;
      }
      
      public function get overlayFactory() : Function
      {
         return this._overlayFactory;
      }
      
      public function set overlayFactory(value:Function) : void
      {
         this._overlayFactory = value;
      }
      
      public function get root() : DisplayObjectContainer
      {
         return this._root;
      }
      
      public function set root(value:DisplayObjectContainer) : void
      {
         var i:int = 0;
         var popUp:DisplayObject = null;
         var overlay:DisplayObject = null;
         if(this._root == value)
         {
            return;
         }
         var popUpCount:int = int(this._popUps.length);
         var oldIgnoreRemoval:Boolean = this._ignoreRemoval;
         this._ignoreRemoval = true;
         for(i = 0; i < popUpCount; )
         {
            popUp = this._popUps[i];
            overlay = DisplayObject(_popUpToOverlay[popUp]);
            popUp.removeFromParent(false);
            if(overlay)
            {
               overlay.removeFromParent(false);
            }
            i++;
         }
         this._ignoreRemoval = oldIgnoreRemoval;
         this._root = value;
         for(i = 0; i < popUpCount; )
         {
            popUp = this._popUps[i];
            overlay = DisplayObject(_popUpToOverlay[popUp]);
            if(overlay)
            {
               this._root.addChild(overlay);
            }
            this._root.addChild(popUp);
            i++;
         }
      }
      
      public function addPopUp(popUp:DisplayObject, isModal:Boolean = true, isCentered:Boolean = true, customOverlayFactory:Function = null) : DisplayObject
      {
         var overlay:DisplayObject = null;
         if(isModal)
         {
            if(customOverlayFactory == null)
            {
               customOverlayFactory = this._overlayFactory;
            }
            if(customOverlayFactory == null)
            {
               customOverlayFactory = defaultOverlayFactory;
            }
            overlay = customOverlayFactory();
            overlay.width = this._root.stage.stageWidth;
            overlay.height = this._root.stage.stageHeight;
            this._root.addChild(overlay);
            this._popUpToOverlay[popUp] = overlay;
         }
         this._popUps.push(popUp);
         this._root.addChild(popUp);
         popUp.addEventListener("removedFromStage",popUp_removedFromStageHandler);
         if(this._popUps.length == 1)
         {
            this._root.stage.addEventListener("resize",stage_resizeHandler);
         }
         if(isModal && FocusManager.isEnabledForStage(this._root.stage) && popUp is DisplayObjectContainer)
         {
            this._popUpToFocusManager[popUp] = FocusManager.pushFocusManager(DisplayObjectContainer(popUp));
         }
         if(isCentered)
         {
            if(popUp is IFeathersControl)
            {
               popUp.addEventListener("resize",popUp_resizeHandler);
            }
            this._centeredPopUps.push(popUp);
            this.centerPopUp(popUp);
         }
         return popUp;
      }
      
      public function removePopUp(popUp:DisplayObject, dispose:Boolean = false) : DisplayObject
      {
         var index:int = this._popUps.indexOf(popUp);
         if(index < 0)
         {
            throw new ArgumentError("Display object is not a pop-up.");
         }
         popUp.removeFromParent(dispose);
         return popUp;
      }
      
      public function removeAllPopUps(dispose:Boolean = false) : void
      {
         var i:int = 0;
         var popUp:DisplayObject = null;
         var popUps:Vector.<DisplayObject> = this._popUps.slice();
         var popUpCount:int = int(popUps.length);
         for(i = 0; i < popUpCount; )
         {
            popUp = popUps[i];
            if(this.isPopUp(popUp))
            {
               this.removePopUp(popUp,dispose);
            }
            i++;
         }
      }
      
      public function isPopUp(popUp:DisplayObject) : Boolean
      {
         return this._popUps.indexOf(popUp) >= 0;
      }
      
      public function isTopLevelPopUp(popUp:DisplayObject) : Boolean
      {
         var i:int = 0;
         var otherPopUp:DisplayObject = null;
         var overlay:DisplayObject = null;
         for(var lastIndex:int,i = lastIndex = this._popUps.length - 1; i >= 0; )
         {
            otherPopUp = this._popUps[i];
            if(otherPopUp == popUp)
            {
               return true;
            }
            overlay = this._popUpToOverlay[otherPopUp] as DisplayObject;
            if(overlay)
            {
               return false;
            }
            i--;
         }
         return false;
      }
      
      public function centerPopUp(popUp:DisplayObject) : void
      {
         var stage:Stage = this._root.stage;
         if(popUp is IValidating)
         {
            IValidating(popUp).validate();
         }
         popUp.x = popUp.pivotX + Math.round((stage.stageWidth - popUp.width) / 2);
         popUp.y = popUp.pivotY + Math.round((stage.stageHeight - popUp.height) / 2);
      }
      
      protected function popUp_resizeHandler(event:Event) : void
      {
         var popUp:DisplayObject = DisplayObject(event.currentTarget);
         var index:int = this._centeredPopUps.indexOf(popUp);
         if(index < 0)
         {
            return;
         }
         this.centerPopUp(popUp);
      }
      
      protected function popUp_removedFromStageHandler(event:Event) : void
      {
         if(this._ignoreRemoval)
         {
            return;
         }
         var popUp:DisplayObject = DisplayObject(event.currentTarget);
         popUp.removeEventListener("removedFromStage",popUp_removedFromStageHandler);
         var index:int = this._popUps.indexOf(popUp);
         this._popUps.removeAt(index);
         var overlay:DisplayObject = DisplayObject(this._popUpToOverlay[popUp]);
         if(overlay)
         {
            overlay.removeFromParent(true);
            delete _popUpToOverlay[popUp];
         }
         var focusManager:IFocusManager = this._popUpToFocusManager[popUp] as IFocusManager;
         if(focusManager)
         {
            delete this._popUpToFocusManager[popUp];
            FocusManager.removeFocusManager(focusManager);
         }
         index = this._centeredPopUps.indexOf(popUp);
         if(index >= 0)
         {
            if(popUp is IFeathersControl)
            {
               popUp.removeEventListener("resize",popUp_resizeHandler);
            }
            this._centeredPopUps.removeAt(index);
         }
         if(_popUps.length == 0)
         {
            this._root.stage.removeEventListener("resize",stage_resizeHandler);
         }
      }
      
      protected function stage_resizeHandler(event:ResizeEvent) : void
      {
         var i:int = 0;
         var popUp:DisplayObject = null;
         var overlay:DisplayObject = null;
         var stage:Stage = this._root.stage;
         var popUpCount:int = int(this._popUps.length);
         for(i = 0; i < popUpCount; )
         {
            popUp = this._popUps[i];
            overlay = DisplayObject(this._popUpToOverlay[popUp]);
            if(overlay)
            {
               overlay.width = stage.stageWidth;
               overlay.height = stage.stageHeight;
            }
            i++;
         }
         popUpCount = int(this._centeredPopUps.length);
         for(i = 0; i < popUpCount; )
         {
            popUp = this._centeredPopUps[i];
            centerPopUp(popUp);
            i++;
         }
      }
   }
}

