package starling.assets
{
   import flash.utils.ByteArray;
   import starling.textures.AtfData;
   import starling.textures.Texture;
   
   public class AtfTextureFactory extends AssetFactory
   {
      
      public function AtfTextureFactory()
      {
         super();
         addExtensions("atf");
      }
      
      override public function canHandle(reference:AssetReference) : Boolean
      {
         return reference.data is ByteArray && AtfData.isAtfData(reference.data as ByteArray);
      }
      
      override public function create(reference:AssetReference, helper:AssetFactoryHelper, onComplete:Function, onError:Function) : void
      {
         var createTexture:* = function():void
         {
            var texture:Texture;
            var url:String;
            reference.textureOptions.onReady = function():void
            {
               onComplete(reference.name,texture);
            };
            texture = null;
            url = reference.url;
            try
            {
               texture = Texture.fromData(reference.data,reference.textureOptions);
            }
            catch(e:Error)
            {
               onError(e.message);
            }
            if(url && texture)
            {
               texture.root.onRestore = function():void
               {
                  helper.onBeginRestore();
                  helper.loadDataFromUrl(url,function(data:ByteArray):void
                  {
                     helper.executeWhenContextReady(function():void
                     {
                        try
                        {
                           texture.root.uploadAtfData(data);
                        }
                        catch(e:Error)
                        {
                           helper.log("Texture restoration failed: " + e.message);
                        }
                        helper.onEndRestore();
                     });
                  },onReloadError);
               };
            }
            reference.data = null;
         };
         var onReloadError:* = function(error:String):void
         {
            helper.log("Texture restoration failed for " + reference.url + ". " + error);
            helper.onEndRestore();
         };
         helper.executeWhenContextReady(createTexture);
      }
   }
}

