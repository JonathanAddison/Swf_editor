package feathers.core
{
   import flash.utils.Dictionary;
   import starling.core.Starling;
   import starling.display.DisplayObject;
   import starling.display.DisplayObjectContainer;
   
   public class PopUpManager
   {
      
      protected static const _starlingToPopUpManager:Dictionary = new Dictionary(true);
      
      public static var popUpManagerFactory:Function = defaultPopUpManagerFactory;
      
      public function PopUpManager()
      {
         super();
      }
      
      public static function defaultPopUpManagerFactory() : IPopUpManager
      {
         return new DefaultPopUpManager();
      }
      
      public static function forStarling(starling:Starling) : IPopUpManager
      {
         var factory:Function = null;
         if(!starling)
         {
            throw new ArgumentError("PopUpManager not found. Starling cannot be null.");
         }
         var popUpManager:IPopUpManager = _starlingToPopUpManager[starling];
         if(!popUpManager)
         {
            factory = PopUpManager.popUpManagerFactory;
            if(factory === null)
            {
               factory = PopUpManager.defaultPopUpManagerFactory;
            }
            popUpManager = factory();
            if(!popUpManager.root || !starling.stage.contains(popUpManager.root))
            {
               popUpManager.root = Starling.current.stage;
            }
            PopUpManager._starlingToPopUpManager[starling] = popUpManager;
         }
         return popUpManager;
      }
      
      public static function get overlayFactory() : Function
      {
         return PopUpManager.forStarling(Starling.current).overlayFactory;
      }
      
      public static function set overlayFactory(value:Function) : void
      {
         PopUpManager.forStarling(Starling.current).overlayFactory = value;
      }
      
      public static function defaultOverlayFactory() : DisplayObject
      {
         return DefaultPopUpManager.defaultOverlayFactory();
      }
      
      public static function get root() : DisplayObjectContainer
      {
         return PopUpManager.forStarling(Starling.current).root;
      }
      
      public static function set root(value:DisplayObjectContainer) : void
      {
         PopUpManager.forStarling(Starling.current).root = value;
      }
      
      public static function get popUpCount() : int
      {
         return PopUpManager.forStarling(Starling.current).popUpCount;
      }
      
      public static function addPopUp(popUp:DisplayObject, isModal:Boolean = true, isCentered:Boolean = true, customOverlayFactory:Function = null) : DisplayObject
      {
         return PopUpManager.forStarling(Starling.current).addPopUp(popUp,isModal,isCentered,customOverlayFactory);
      }
      
      public static function removePopUp(popUp:DisplayObject, dispose:Boolean = false) : DisplayObject
      {
         return PopUpManager.forStarling(Starling.current).removePopUp(popUp,dispose);
      }
      
      public static function removeAllPopUps(dispose:Boolean = false) : void
      {
         PopUpManager.forStarling(Starling.current).removeAllPopUps(dispose);
      }
      
      public static function isPopUp(popUp:DisplayObject) : Boolean
      {
         return PopUpManager.forStarling(Starling.current).isPopUp(popUp);
      }
      
      public static function isTopLevelPopUp(popUp:DisplayObject) : Boolean
      {
         return PopUpManager.forStarling(Starling.current).isTopLevelPopUp(popUp);
      }
      
      public static function centerPopUp(popUp:DisplayObject) : void
      {
         PopUpManager.forStarling(Starling.current).centerPopUp(popUp);
      }
   }
}

