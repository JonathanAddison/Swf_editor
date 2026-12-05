package starling.assets
{
   import flash.utils.ByteArray;
   import starling.text.BitmapFont;
   import starling.text.TextField;
   import starling.textures.Texture;
   import starling.textures.TextureAtlas;
   import starling.utils.ByteArrayUtil;
   
   public class XmlFactory extends AssetFactory
   {
      
      public function XmlFactory()
      {
         super();
         addMimeTypes("application/xml","text/xml");
         addExtensions("xml","fnt");
      }
      
      override public function canHandle(reference:AssetReference) : Boolean
      {
         return super.canHandle(reference) || reference.data is ByteArray && ByteArrayUtil.startsWithString(reference.data as ByteArray,"<");
      }
      
      override public function create(reference:AssetReference, helper:AssetFactoryHelper, onComplete:Function, onError:Function) : void
      {
         var rootNode:String;
         var textureAtlasPostProcessor:* = function(store:AssetManager):void
         {
            var name:String = helper.getNameFromUrl(xml.@imagePath.toString());
            var texture:Texture = store.getTexture(name);
            if(texture)
            {
               store.addAsset(name,new TextureAtlas(texture,xml));
            }
            else
            {
               helper.log("Cannot create atlas: texture \'" + name + "\' is missing.");
            }
         };
         var bitmapFontPostProcessor:* = function(store:AssetManager):void
         {
            var bitmapFont:BitmapFont = null;
            var textureName:String = helper.getNameFromUrl(xml.pages.page.@file.toString());
            var texture:Texture = store.getTexture(textureName);
            var fontName:String = store.registerBitmapFontsWithFontFace ? xml.info.@face.toString() : textureName;
            if(texture)
            {
               bitmapFont = new BitmapFont(texture,xml);
               store.addAsset(fontName,bitmapFont);
               TextField.registerCompositor(bitmapFont,fontName);
            }
            else
            {
               helper.log("Cannot create bitmap font: texture \'" + textureName + "\' is missing.");
            }
         };
         var xml:XML = reference.data as XML;
         var bytes:ByteArray = reference.data as ByteArray;
         if(bytes)
         {
            try
            {
               xml = new XML(bytes);
            }
            catch(e:Error)
            {
               onError("Could not parse XML: " + e.message);
               return;
            }
         }
         rootNode = xml.localName();
         if(rootNode == "TextureAtlas")
         {
            helper.addPostProcessor(textureAtlasPostProcessor,100);
         }
         else if(rootNode == "font")
         {
            helper.addPostProcessor(bitmapFontPostProcessor);
         }
         onComplete(reference.name,xml);
         reference.data = bytes = null;
      }
   }
}

