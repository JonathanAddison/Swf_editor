package starling.assets
{
   import flash.utils.ByteArray;
   import starling.utils.ByteArrayUtil;
   
   public class JsonFactory extends AssetFactory
   {
      
      public function JsonFactory()
      {
         super();
         addExtensions("json");
         addMimeTypes("application/json","text/json");
      }
      
      override public function canHandle(reference:AssetReference) : Boolean
      {
         return super.canHandle(reference) || reference.data is ByteArray && ByteArrayUtil.startsWithString(reference.data as ByteArray,"{");
      }
      
      override public function create(reference:AssetReference, helper:AssetFactoryHelper, onComplete:Function, onError:Function) : void
      {
         var bytes:ByteArray = null;
         var object:Object = null;
         try
         {
            bytes = reference.data as ByteArray;
            object = JSON.parse(bytes.readUTFBytes(bytes.length));
            onComplete(reference.name,object);
         }
         catch(e:Error)
         {
            onError("Could not parse JSON: " + e.message);
         }
      }
   }
}

