package feathers.system
{
   import flash.display.Stage;
   import flash.system.Capabilities;
   import starling.core.Starling;
   
   public class DeviceCapabilities
   {
      
      public static var simulateDPad:Boolean = false;
      
      public static var tabletScreenPortraitWidthMinimumInches:Number = 3.5;
      
      public static var tabletScreenLandscapeWidthMinimumInches:Number = 5;
      
      public static var largePhoneScreenPortraitWidthMinimumInches:Number = 2.5;
      
      public static var largePhoneScreenLandscapeWidthMinimumInches:Number = 4.5;
      
      public static var screenPixelWidth:Number = NaN;
      
      public static var screenPixelHeight:Number = NaN;
      
      public static var dpi:int = Capabilities.screenDPI;
      
      public function DeviceCapabilities()
      {
         super();
      }
      
      public static function get tabletScreenMinimumInches() : Number
      {
         return DeviceCapabilities.tabletScreenLandscapeWidthMinimumInches;
      }
      
      public static function set tabletScreenMinimumInches(value:Number) : void
      {
         DeviceCapabilities.tabletScreenLandscapeWidthMinimumInches = value;
      }
      
      public static function isTablet(stage:Stage = null) : Boolean
      {
         var temp:Number = NaN;
         var portraitWidth:Number = screenInchesX(stage);
         var landscapeWidth:Number = screenInchesY(stage);
         if(portraitWidth > landscapeWidth)
         {
            temp = landscapeWidth;
            landscapeWidth = portraitWidth;
            portraitWidth = temp;
         }
         return portraitWidth >= tabletScreenPortraitWidthMinimumInches && landscapeWidth >= tabletScreenLandscapeWidthMinimumInches;
      }
      
      public static function isLargePhone(stage:Stage = null) : Boolean
      {
         var temp:Number = NaN;
         var portraitWidth:Number = screenInchesX(stage);
         var landscapeWidth:Number = screenInchesY(stage);
         if(portraitWidth > landscapeWidth)
         {
            temp = landscapeWidth;
            landscapeWidth = portraitWidth;
            portraitWidth = temp;
         }
         return portraitWidth >= largePhoneScreenPortraitWidthMinimumInches && landscapeWidth >= largePhoneScreenLandscapeWidthMinimumInches && !isTablet(stage);
      }
      
      public static function isPhone(stage:Stage = null) : Boolean
      {
         return !isTablet(stage);
      }
      
      public static function screenInchesX(stage:Stage = null) : Number
      {
         if(stage === null)
         {
            stage = Starling.current.nativeStage;
         }
         var screenWidth:Number = screenPixelWidth;
         if(screenWidth !== screenWidth)
         {
            screenWidth = stage.fullScreenWidth;
         }
         return screenWidth / dpi;
      }
      
      public static function screenInchesY(stage:Stage = null) : Number
      {
         if(stage === null)
         {
            stage = Starling.current.nativeStage;
         }
         var screenHeight:Number = screenPixelHeight;
         if(screenHeight !== screenHeight)
         {
            screenHeight = stage.fullScreenHeight;
         }
         return screenHeight / dpi;
      }
   }
}

