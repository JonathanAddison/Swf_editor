package starling.assets
{
   import flash.media.Sound;
   import flash.media.SoundChannel;
   import flash.media.SoundTransform;
   import flash.net.URLRequest;
   import flash.system.System;
   import flash.utils.ByteArray;
   import flash.utils.Dictionary;
   import flash.utils.describeType;
   import flash.utils.getQualifiedClassName;
   import flash.utils.setTimeout;
   import starling.core.Starling;
   import starling.events.EventDispatcher;
   import starling.text.BitmapFont;
   import starling.textures.Texture;
   import starling.textures.TextureAtlas;
   import starling.textures.TextureOptions;
   import starling.utils.MathUtil;
   import starling.utils.execute;
   
   public class AssetManager extends EventDispatcher
   {
      
      private static const NO_NAME:String = "unnamed";
      
      private static var sNoNameCount:int = 0;
      
      private static const NAME_REGEX:RegExp = /(([^?\/\\]+?)(?:\.([\w\-]+))?)(?:\?.*)?$/;
      
      private static var sNames:Vector.<String> = new Vector.<String>(0);
      
      private var _starling:Starling;
      
      private var _assets:Dictionary;
      
      private var _verbose:Boolean;
      
      private var _numConnections:int;
      
      private var _dataLoader:DataLoader;
      
      private var _textureOptions:TextureOptions;
      
      private var _queue:Vector.<AssetReference>;
      
      private var _registerBitmapFontsWithFontFace:Boolean;
      
      private var _assetFactories:Vector.<AssetFactory>;
      
      private var _numRestoredTextures:int;
      
      private var _numLostTextures:int;
      
      public function AssetManager(scaleFactor:Number = 1)
      {
         super();
         _assets = new Dictionary();
         _verbose = true;
         _textureOptions = new TextureOptions(scaleFactor);
         _queue = new Vector.<AssetReference>(0);
         _numConnections = 3;
         _dataLoader = new DataLoader();
         _assetFactories = new Vector.<AssetFactory>(0);
         registerFactory(new BitmapTextureFactory());
         registerFactory(new AtfTextureFactory());
         registerFactory(new SoundFactory());
         registerFactory(new JsonFactory());
         registerFactory(new XmlFactory());
         registerFactory(new ByteArrayFactory(),-100);
      }
      
      private static function comparePriorities(a:Object, b:Object) : int
      {
         if(a.priority == b.priority)
         {
            return 0;
         }
         return a.priority > b.priority ? -1 : 1;
      }
      
      private static function getDictionaryKeys(dictionary:Dictionary, prefix:String = "", out:Vector.<String> = null) : Vector.<String>
      {
         if(out == null)
         {
            out = new Vector.<String>(0);
         }
         if(dictionary)
         {
            for(var name:String in dictionary)
            {
               if(name.indexOf(prefix) == 0)
               {
                  out[out.length] = name;
               }
            }
            out.sort(1);
         }
         return out;
      }
      
      private static function getUniqueName() : String
      {
         return "unnamed-" + sNoNameCount++;
      }
      
      public function dispose() : void
      {
         purgeQueue();
         for each(var store:Dictionary in _assets)
         {
            for each(var asset:Object in store)
            {
               disposeAsset(asset);
            }
         }
      }
      
      public function purge() : void
      {
         log("Purging all assets, emptying queue");
         purgeQueue();
         dispose();
         _assets = new Dictionary();
      }
      
      public function enqueue(... assets) : void
      {
         var typeXml:XML = null;
         var childNode:XML = null;
         for each(var asset:Object in assets)
         {
            if(asset is Array)
            {
               enqueue.apply(this,asset);
            }
            else if(asset is Class)
            {
               typeXml = describeType(asset);
               if(_verbose)
               {
                  log("Looking for static embedded assets in \'" + typeXml.@name.split("::").pop() + "\'");
               }
               for each(childNode in typeXml.constant.(@type == "Class"))
               {
                  enqueueSingle(asset[childNode.@name],childNode.@name);
               }
               for each(childNode in typeXml.variable.(@type == "Class"))
               {
                  enqueueSingle(asset[childNode.@name],childNode.@name);
               }
            }
            else if(getQualifiedClassName(asset) == "flash.filesystem::File")
            {
               if(!asset["exists"])
               {
                  log("File or directory not found: \'" + asset["url"] + "\'");
               }
               else if(!asset["isHidden"])
               {
                  if(asset["isDirectory"])
                  {
                     enqueue.apply(this,asset["getDirectoryListing"]());
                  }
                  else
                  {
                     enqueueSingle(asset);
                  }
               }
            }
            else if(asset is String || asset is URLRequest || asset is AssetManager)
            {
               enqueueSingle(asset);
            }
            else
            {
               log("Ignoring unsupported asset type: " + getQualifiedClassName(asset));
            }
         }
      }
      
      public function enqueueSingle(asset:Object, name:String = null, options:TextureOptions = null) : String
      {
         if(asset is Class)
         {
            asset = new asset();
         }
         var assetReference:AssetReference = new AssetReference(asset);
         assetReference.name = name || getNameFromUrl(assetReference.url) || getUniqueName();
         assetReference.extension = getExtensionFromUrl(assetReference.url);
         assetReference.textureOptions = options || _textureOptions;
         var logName:String = getFilenameFromUrl(assetReference.url) || assetReference.name;
         _queue.push(assetReference);
         log("Enqueuing \'" + logName + "\'");
         return assetReference.name;
      }
      
      public function dequeue(... assetNames) : void
      {
         _queue = _queue.filter(function(asset:AssetReference, i:int, v:*):Boolean
         {
            return assetNames.indexOf(asset.name) == -1;
         });
      }
      
      public function purgeQueue() : void
      {
         _queue.length = 0;
         _dataLoader.close();
         dispatchEventWith("cancel");
      }
      
      public function loadQueue(onComplete:Function, onError:Function = null, onProgress:Function = null) : void
      {
         var factoryHelper:AssetFactoryHelper;
         var i:int;
         var self:AssetManager;
         var canceled:Boolean;
         var queue:Vector.<AssetReference>;
         var numAssets:int;
         var numComplete:int;
         var numConnections:int;
         var assetProgress:Vector.<Number>;
         var postProcessors:Vector.<AssetPostProcessor>;
         var loadNextAsset:* = function():void
         {
            var j:int = 0;
            if(canceled)
            {
               return;
            }
            j = 0;
            while(j < numAssets)
            {
               if(assetProgress[j] < 0)
               {
                  loadFromQueue(queue,assetProgress,j,factoryHelper,onAssetLoaded,onAssetProgress,onAssetLoadError,onError);
                  break;
               }
               j++;
            }
         };
         var onAssetLoaded:* = function(name:String = null, asset:Object = null, type:String = null):void
         {
            if(canceled && asset)
            {
               disposeAsset(asset);
            }
            else
            {
               if(name && asset)
               {
                  addAsset(name,asset,type);
               }
               numComplete++;
               if(numComplete == numAssets)
               {
                  postProcessors.sort(comparePriorities);
                  setTimeout(runPostProcessors,1);
               }
               else
               {
                  setTimeout(loadNextAsset,1);
               }
            }
         };
         var onAssetLoadError:* = function(error:String, asset:AssetReference):void
         {
            if(!canceled)
            {
               starling.utils.execute(onError,error,asset);
               onAssetLoaded();
            }
         };
         var onAssetProgress:* = function(ratio:Number):void
         {
            if(!canceled)
            {
               starling.utils.execute(onProgress,ratio * 0.95);
            }
         };
         var addPostProcessor:* = function(processorFunc:Function, priority:int):void
         {
            postProcessors.push(new AssetPostProcessor(processorFunc,priority));
         };
         var runPostProcessors:* = function():void
         {
            if(!canceled)
            {
               if(postProcessors.length)
               {
                  try
                  {
                     postProcessors.shift().execute(self);
                  }
                  catch(e:Error)
                  {
                     starling.utils.execute(onError,e.message);
                  }
                  setTimeout(runPostProcessors,1);
               }
               else
               {
                  finish();
               }
            }
         };
         var onCanceled:* = function():void
         {
            canceled = true;
            removeEventListener("cancel",onCanceled);
         };
         var finish:* = function():void
         {
            onCanceled();
            starling.utils.execute(onProgress,1);
            starling.utils.execute(onComplete,self);
         };
         if(_queue.length == 0)
         {
            finish();
            return;
         }
         addEventListener("cancel",onCanceled);
         factoryHelper = new AssetFactoryHelper();
         factoryHelper.getNameFromUrlFunc = getNameFromUrl;
         factoryHelper.getExtensionFromUrlFunc = getExtensionFromUrl;
         factoryHelper.addPostProcessorFunc = addPostProcessor;
         factoryHelper.addAssetFunc = addAsset;
         factoryHelper.onRestoreFunc = onAssetRestored;
         factoryHelper.dataLoader = _dataLoader;
         factoryHelper.logFunc = log;
         self = this;
         canceled = false;
         queue = _queue.concat();
         numAssets = int(queue.length);
         numComplete = 0;
         numConnections = MathUtil.min(_numConnections,numAssets);
         assetProgress = new Vector.<Number>(numAssets,true);
         postProcessors = new Vector.<AssetPostProcessor>(0);
         _starling = Starling.current;
         _queue.length = 0;
         for(i = 0; i < numAssets; )
         {
            assetProgress[i] = -1;
            i = i + 1;
         }
         for(i = 0; i < numConnections; )
         {
            loadNextAsset();
            i = i + 1;
         }
      }
      
      private function loadFromQueue(queue:Vector.<AssetReference>, progressRatios:Vector.<Number>, index:int, helper:AssetFactoryHelper, onComplete:Function, onProgress:Function, onError:Function, onIntermediateError:Function) : void
      {
         var onLoadComplete:* = function(data:Object, mimeType:String = null, name:String = null, extension:String = null):void
         {
            if(_starling)
            {
               _starling.makeCurrent();
            }
            onLoadProgress(1);
            if(data)
            {
               reference.data = data;
            }
            if(name)
            {
               reference.name = name;
            }
            if(extension)
            {
               reference.extension = extension;
            }
            if(mimeType)
            {
               reference.mimeType = mimeType;
            }
            var assetFactory:AssetFactory = getFactoryFor(reference);
            if(assetFactory == null)
            {
               starling.utils.execute(onAnyError,"Warning: no suitable factory found for \'" + reference.name + "\'");
            }
            else
            {
               assetFactory.create(reference,helper,onComplete,onFactoryError);
            }
         };
         var onLoadProgress:* = function(ratio:Number):void
         {
            var k:int = 0;
            var r:Number = NaN;
            progressRatios[index] = ratio;
            var totalRatio:Number = 0;
            var multiplier:Number = 1 / referenceCount;
            for(k = 0; k < referenceCount; )
            {
               r = progressRatios[k];
               if(r > 0)
               {
                  totalRatio += multiplier * r;
               }
               k++;
            }
            starling.utils.execute(onProgress,MathUtil.min(totalRatio,1));
         };
         var onLoadError:* = function(error:String):void
         {
            onLoadProgress(1);
            starling.utils.execute(onAnyError,"Error loading " + reference.name + ": " + error);
         };
         var onAnyError:* = function(error:String):void
         {
            log(error);
            starling.utils.execute(onError,error,reference);
         };
         var onFactoryError:* = function(error:String):void
         {
            starling.utils.execute(onAnyError,"Error creating " + reference.name + ": " + error);
         };
         var onManagerComplete:* = function():void
         {
            onComplete(reference.name,reference.data);
         };
         var referenceCount:int = int(queue.length);
         var reference:AssetReference = queue[index];
         progressRatios[index] = 0;
         if(reference.url)
         {
            _dataLoader.load(reference.url,onLoadComplete,onLoadError,onLoadProgress);
         }
         else if(reference.data is AssetManager)
         {
            (reference.data as AssetManager).loadQueue(onManagerComplete,onIntermediateError,onLoadProgress);
         }
         else
         {
            setTimeout(onLoadComplete,1,reference.data);
         }
      }
      
      private function getFactoryFor(asset:AssetReference) : AssetFactory
      {
         var i:int = 0;
         var factory:AssetFactory = null;
         var numFactories:int = int(_assetFactories.length);
         for(i = 0; i < numFactories; )
         {
            factory = _assetFactories[i];
            if(factory.canHandle(asset))
            {
               return factory;
            }
            i++;
         }
         return null;
      }
      
      private function onAssetRestored(finished:Boolean) : void
      {
         if(finished)
         {
            _numRestoredTextures++;
            if(_starling)
            {
               _starling.stage.setRequiresRedraw();
            }
            if(_numRestoredTextures == _numLostTextures)
            {
               dispatchEventWith("texturesRestored");
            }
         }
         else
         {
            _numLostTextures++;
         }
      }
      
      public function addAsset(name:String, asset:Object, type:String = null) : void
      {
         if(!type)
         {
            type = AssetType.fromAsset(asset);
         }
         var store:Dictionary = _assets[type];
         if(store == null)
         {
            store = new Dictionary();
            _assets[type] = store;
         }
         log("Adding " + type + " \'" + name + "\'");
         var prevAsset:Object = store[name];
         if(prevAsset && prevAsset != asset)
         {
            log("Warning: name was already in use; disposing the previous " + type);
            disposeAsset(prevAsset);
         }
         store[name] = asset;
      }
      
      public function getAsset(type:String, name:String, recursive:Boolean = true) : Object
      {
         var managerStore:Dictionary = null;
         var asset:Object = null;
         var atlasStore:Dictionary = null;
         var texture:Texture = null;
         if(recursive)
         {
            managerStore = _assets["assetManager"];
            if(managerStore)
            {
               for each(var manager:AssetManager in managerStore)
               {
                  asset = manager.getAsset(type,name,true);
                  if(asset)
                  {
                     return asset;
                  }
               }
            }
            if(type == "texture")
            {
               atlasStore = _assets["textureAtlas"];
               if(atlasStore)
               {
                  for each(var atlas:TextureAtlas in atlasStore)
                  {
                     texture = atlas.getTexture(name);
                     if(texture)
                     {
                        return texture;
                     }
                  }
               }
            }
         }
         var store:Dictionary = _assets[type];
         if(store)
         {
            return store[name];
         }
         return null;
      }
      
      public function getAssetNames(assetType:String, prefix:String = "", recursive:Boolean = true, out:Vector.<String> = null) : Vector.<String>
      {
         var managerStore:Dictionary = null;
         var atlasStore:Dictionary = null;
         if(!out)
         {
            out = new Vector.<String>();
         }
         if(recursive)
         {
            managerStore = _assets["assetManager"];
            if(managerStore)
            {
               for each(var manager:AssetManager in managerStore)
               {
                  manager.getAssetNames(assetType,prefix,true,out);
               }
            }
            if(assetType == "texture")
            {
               atlasStore = _assets["textureAtlas"];
               if(atlasStore)
               {
                  for each(var atlas:TextureAtlas in atlasStore)
                  {
                     atlas.getNames(prefix,out);
                  }
               }
            }
         }
         getDictionaryKeys(_assets[assetType],prefix,out);
         out.sort(1);
         return out;
      }
      
      public function removeAsset(assetType:String, name:String, dispose:Boolean = true) : void
      {
         var asset:Object = null;
         var store:Dictionary = _assets[assetType];
         if(store)
         {
            asset = store[name];
            if(asset)
            {
               log("Removing " + assetType + " \'" + name + "\'");
               if(dispose)
               {
                  disposeAsset(asset);
               }
               delete store[name];
            }
         }
      }
      
      public function getTexture(name:String) : Texture
      {
         return getAsset("texture",name) as Texture;
      }
      
      public function getTextures(prefix:String = "", out:Vector.<Texture> = null) : Vector.<Texture>
      {
         if(out == null)
         {
            out = new Vector.<Texture>(0);
         }
         for each(var name:String in getTextureNames(prefix,sNames))
         {
            out[out.length] = getTexture(name);
         }
         sNames.length = 0;
         return out;
      }
      
      public function getTextureNames(prefix:String = "", out:Vector.<String> = null) : Vector.<String>
      {
         return getAssetNames("texture",prefix,true,out);
      }
      
      public function getTextureAtlas(name:String) : TextureAtlas
      {
         return getAsset("textureAtlas",name) as TextureAtlas;
      }
      
      public function getTextureAtlasNames(prefix:String = "", out:Vector.<String> = null) : Vector.<String>
      {
         return getAssetNames("textureAtlas",prefix,true,out);
      }
      
      public function getSound(name:String) : Sound
      {
         return getAsset("sound",name) as Sound;
      }
      
      public function getSoundNames(prefix:String = "", out:Vector.<String> = null) : Vector.<String>
      {
         return getAssetNames("sound",prefix,true,out);
      }
      
      public function playSound(name:String, startTime:Number = 0, loops:int = 0, transform:SoundTransform = null) : SoundChannel
      {
         var sound:Sound = getSound(name);
         if(sound)
         {
            return sound.play(startTime,loops,transform);
         }
         return null;
      }
      
      public function getXml(name:String) : XML
      {
         return getAsset("xml",name) as XML;
      }
      
      public function getXmlNames(prefix:String = "", out:Vector.<String> = null) : Vector.<String>
      {
         return getAssetNames("xml",prefix,true,out);
      }
      
      public function getObject(name:String) : Object
      {
         return getAsset("object",name);
      }
      
      public function getObjectNames(prefix:String = "", out:Vector.<String> = null) : Vector.<String>
      {
         return getAssetNames("object",prefix,true,out);
      }
      
      public function getByteArray(name:String) : ByteArray
      {
         return getAsset("byteArray",name) as ByteArray;
      }
      
      public function getByteArrayNames(prefix:String = "", out:Vector.<String> = null) : Vector.<String>
      {
         return getAssetNames("byteArray",prefix,true,out);
      }
      
      public function getBitmapFont(name:String) : BitmapFont
      {
         return getAsset("bitmapFont",name) as BitmapFont;
      }
      
      public function getBitmapFontNames(prefix:String = "", out:Vector.<String> = null) : Vector.<String>
      {
         return getAssetNames("bitmapFont",prefix,true,out);
      }
      
      public function getAssetManager(name:String) : AssetManager
      {
         return getAsset("assetManager",name) as AssetManager;
      }
      
      public function getAssetManagerNames(prefix:String = "", out:Vector.<String> = null) : Vector.<String>
      {
         return getAssetNames("assetManager",prefix,true,out);
      }
      
      public function removeTexture(name:String, dispose:Boolean = true) : void
      {
         removeAsset("texture",name,dispose);
      }
      
      public function removeTextureAtlas(name:String, dispose:Boolean = true) : void
      {
         removeAsset("textureAtlas",name,dispose);
      }
      
      public function removeSound(name:String) : void
      {
         removeAsset("sound",name);
      }
      
      public function removeXml(name:String, dispose:Boolean = true) : void
      {
         removeAsset("xml",name,dispose);
      }
      
      public function removeObject(name:String) : void
      {
         removeAsset("object",name);
      }
      
      public function removeByteArray(name:String, dispose:Boolean = true) : void
      {
         removeAsset("byteArray",name,dispose);
      }
      
      public function removeBitmapFont(name:String, dispose:Boolean = true) : void
      {
         removeAsset("bitmapFont",name,dispose);
      }
      
      public function removeAssetManager(name:String, dispose:Boolean = true) : void
      {
         removeAsset("assetManager",name,dispose);
      }
      
      public function registerFactory(factory:AssetFactory, priority:int = 0) : void
      {
         factory.priority = priority;
         _assetFactories.push(factory);
         _assetFactories.sort(comparePriorities);
      }
      
      private function getFilenameFromUrl(url:String) : String
      {
         var matches:Array = null;
         if(url)
         {
            matches = NAME_REGEX.exec(decodeURIComponent(url));
            if(matches && matches.length > 1)
            {
               return matches[1];
            }
         }
         return null;
      }
      
      protected function getNameFromUrl(url:String) : String
      {
         var matches:Array = null;
         if(url)
         {
            matches = NAME_REGEX.exec(decodeURIComponent(url));
            if(matches && matches.length > 2)
            {
               return matches[2];
            }
         }
         return null;
      }
      
      protected function getExtensionFromUrl(url:String) : String
      {
         var matches:Array = null;
         if(url)
         {
            matches = NAME_REGEX.exec(decodeURIComponent(url));
            if(matches && matches.length > 3)
            {
               return matches[3];
            }
         }
         return "";
      }
      
      protected function disposeAsset(asset:Object) : void
      {
         if(asset is ByteArray)
         {
            (asset as ByteArray).clear();
         }
         if(asset is XML)
         {
            System.disposeXML(asset as XML);
         }
         if("dispose" in asset)
         {
            asset["dispose"]();
         }
      }
      
      protected function log(message:String) : void
      {
         if(_verbose)
         {
            trace("[AssetManager]",message);
         }
      }
      
      public function get verbose() : Boolean
      {
         return _verbose;
      }
      
      public function set verbose(value:Boolean) : void
      {
         _verbose = value;
      }
      
      public function get numQueuedAssets() : int
      {
         return _queue.length;
      }
      
      public function get numConnections() : int
      {
         return _numConnections;
      }
      
      public function set numConnections(value:int) : void
      {
         _numConnections = MathUtil.min(1,value);
      }
      
      public function get textureOptions() : TextureOptions
      {
         return _textureOptions;
      }
      
      public function set textureOptions(value:TextureOptions) : void
      {
         _textureOptions.copyFrom(value);
      }
      
      public function get dataLoader() : DataLoader
      {
         return _dataLoader;
      }
      
      public function set dataLoader(value:DataLoader) : void
      {
         _dataLoader = value;
      }
      
      public function get registerBitmapFontsWithFontFace() : Boolean
      {
         return _registerBitmapFontsWithFontFace;
      }
      
      public function set registerBitmapFontsWithFontFace(value:Boolean) : void
      {
         _registerBitmapFontsWithFontFace = value;
      }
   }
}

import starling.assets.AssetManager;

class AssetPostProcessor
{
   
   private var _priority:int;
   
   private var _callback:Function;
   
   public function AssetPostProcessor(callback:Function, priority:int)
   {
      super();
      if(callback == null || callback.length != 1)
      {
         throw new ArgumentError("callback must be a function accepting one \'AssetStore\' parameter");
      }
      _callback = callback;
      _priority = priority;
   }
   
   internal function execute(store:AssetManager) : void
   {
      _callback(store);
   }
   
   public function get priority() : int
   {
      return _priority;
   }
}
