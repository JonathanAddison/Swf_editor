package feathers.core
{
   import flash.utils.Dictionary;
   import starling.core.Starling;
   import starling.display.DisplayObjectContainer;
   import starling.display.Stage;
   
   public class FocusManager
   {
      
      protected static const FOCUS_MANAGER_NOT_ENABLED_ERROR:String = "The specified action is not permitted when the focus manager is not enabled.";
      
      protected static const FOCUS_MANAGER_ROOT_MUST_BE_ON_STAGE_ERROR:String = "A focus manager may not be added or removed for a display object that is not on stage.";
      
      protected static const STAGE_TO_STACK:Dictionary = new Dictionary(true);
      
      public static var focusManagerFactory:Function = defaultFocusManagerFactory;
      
      public function FocusManager()
      {
         super();
      }
      
      public static function getFocusManagerForStage(stage:Stage) : IFocusManager
      {
         var stack:Vector.<IFocusManager> = STAGE_TO_STACK[stage] as Vector.<IFocusManager>;
         if(stack === null || stack.length == 0)
         {
            return null;
         }
         return stack[stack.length - 1];
      }
      
      public static function defaultFocusManagerFactory(root:DisplayObjectContainer) : IFocusManager
      {
         return new DefaultFocusManager(root);
      }
      
      public static function isEnabledForStage(stage:Stage) : Boolean
      {
         var stack:Vector.<IFocusManager> = STAGE_TO_STACK[stage];
         return stack != null;
      }
      
      public static function setEnabledForStage(stage:Stage, isEnabled:Boolean) : void
      {
         var manager:IFocusManager = null;
         var stack:Vector.<IFocusManager> = STAGE_TO_STACK[stage];
         if(isEnabled && stack || !isEnabled && !stack)
         {
            return;
         }
         if(isEnabled)
         {
            STAGE_TO_STACK[stage] = new Vector.<IFocusManager>(0);
            pushFocusManager(stage);
         }
         else
         {
            while(stack.length > 0)
            {
               manager = stack.pop();
               manager.isEnabled = false;
            }
            delete STAGE_TO_STACK[stage];
         }
      }
      
      public static function get focus() : IFocusDisplayObject
      {
         var manager:IFocusManager = getFocusManagerForStage(Starling.current.stage);
         if(manager)
         {
            return manager.focus;
         }
         return null;
      }
      
      public static function set focus(value:IFocusDisplayObject) : void
      {
         var manager:IFocusManager = getFocusManagerForStage(Starling.current.stage);
         if(!manager)
         {
            throw new Error("The specified action is not permitted when the focus manager is not enabled.");
         }
         manager.focus = value;
      }
      
      public static function pushFocusManager(root:DisplayObjectContainer) : IFocusManager
      {
         var oldManager:IFocusManager = null;
         var stage:Stage = root.stage;
         if(!stage)
         {
            throw new ArgumentError("A focus manager may not be added or removed for a display object that is not on stage.");
         }
         var stack:Vector.<IFocusManager> = STAGE_TO_STACK[stage] as Vector.<IFocusManager>;
         if(!stack)
         {
            throw new Error("The specified action is not permitted when the focus manager is not enabled.");
         }
         var manager:IFocusManager = FocusManager.focusManagerFactory(root);
         manager.isEnabled = true;
         if(stack.length > 0)
         {
            oldManager = stack[stack.length - 1];
            oldManager.isEnabled = false;
         }
         stack.push(manager);
         return manager;
      }
      
      public static function removeFocusManager(manager:IFocusManager) : void
      {
         var stage:Stage = manager.root.stage;
         var stack:Vector.<IFocusManager> = STAGE_TO_STACK[stage] as Vector.<IFocusManager>;
         if(!stack)
         {
            throw new Error("The specified action is not permitted when the focus manager is not enabled.");
         }
         var index:int = stack.indexOf(manager);
         if(index < 0)
         {
            return;
         }
         manager.isEnabled = false;
         stack.removeAt(index);
         if(index > 0 && index == stack.length)
         {
            manager = stack[stack.length - 1];
            manager.isEnabled = true;
         }
      }
      
      public function disableAll() : void
      {
         var stage:Stage = null;
         var stack:Vector.<IFocusManager> = undefined;
         var manager:IFocusManager = null;
         for(var key:Object in STAGE_TO_STACK)
         {
            stage = Stage(key);
            stack = STAGE_TO_STACK[stage];
            while(stack.length > 0)
            {
               manager = stack.pop();
               manager.isEnabled = false;
            }
            delete STAGE_TO_STACK[stage];
         }
      }
   }
}

