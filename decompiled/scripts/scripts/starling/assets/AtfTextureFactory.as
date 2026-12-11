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
      
      override public function canHandle(param1:AssetReference) : Boolean
      {
         return param1.data is ByteArray && AtfData.isAtfData(param1.data as ByteArray);
      }
      
      override public function create(param1:AssetReference, param2:AssetFactoryHelper, param3:Function, param4:Function) : void
      {
         var reference:AssetReference = param1;
         var helper:AssetFactoryHelper = param2;
         var onComplete:Function = param3;
         var onError:Function = param4;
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
                  helper.loadDataFromUrl(url,function(param1:ByteArray):void
                  {
                     var data:ByteArray = param1;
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
         var onReloadError:* = function(param1:String):void
         {
            helper.log("Texture restoration failed for " + reference.url + ". " + param1);
            helper.onEndRestore();
         };
         helper.executeWhenContextReady(createTexture);
      }
   }
}

