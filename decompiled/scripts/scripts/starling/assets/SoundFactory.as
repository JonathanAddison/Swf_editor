package starling.assets
{
   import flash.media.Sound;
   import flash.utils.ByteArray;
   import starling.utils.ByteArrayUtil;
   
   public class SoundFactory extends AssetFactory
   {
      
      private static const MAGIC_NUMBERS_A:Array = [255,251];
      
      private static const MAGIC_NUMBERS_B:Array = [73,68,51];
      
      public function SoundFactory()
      {
         super();
         addMimeTypes("audio/mp3","audio/mpeg3","audio/mpeg");
         addExtensions("mp3");
      }
      
      override public function canHandle(reference:AssetReference) : Boolean
      {
         var byteData:ByteArray = null;
         if(reference.data is Sound || Boolean(super.canHandle(reference)))
         {
            return true;
         }
         if(reference.data is ByteArray)
         {
            byteData = reference.data as ByteArray;
            return ByteArrayUtil.startsWithBytes(byteData,MAGIC_NUMBERS_A) || ByteArrayUtil.startsWithBytes(byteData,MAGIC_NUMBERS_B);
         }
         return false;
      }
      
      override public function create(reference:AssetReference, helper:AssetFactoryHelper, onComplete:Function, onError:Function) : void
      {
         var sound:Sound = reference.data as Sound;
         var bytes:ByteArray = reference.data as ByteArray;
         if(bytes)
         {
            try
            {
               sound = new Sound();
               sound.loadCompressedDataFromByteArray(bytes,bytes.length);
            }
            catch(e:Error)
            {
               onError("Could not load sound data: " + e.message);
               return;
            }
         }
         onComplete(reference.name,sound);
      }
   }
}

