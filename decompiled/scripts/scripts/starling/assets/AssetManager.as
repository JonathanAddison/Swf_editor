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
      
      public function AssetManager(param1:Number = 1)
      {
         super();
         _assets = new Dictionary();
         _verbose = true;
         _textureOptions = new TextureOptions(param1);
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
      
      private static function comparePriorities(param1:Object, param2:Object) : int
      {
         if(param1.priority == param2.priority)
         {
            return 0;
         }
         return param1.priority > param2.priority ? -1 : 1;
      }
      
      private static function getDictionaryKeys(param1:Dictionary, param2:String = "", param3:Vector.<String> = null) : Vector.<String>
      {
         if(param3 == null)
         {
            param3 = new Vector.<String>(0);
         }
         if(param1)
         {
            for(var _loc4_:String in param1)
            {
               if(_loc4_.indexOf(param2) == 0)
               {
                  param3[param3.length] = _loc4_;
               }
            }
            param3.sort(1);
         }
         return param3;
      }
      
      private static function getUniqueName() : String
      {
         return "unnamed-" + sNoNameCount++;
      }
      
      public function dispose() : void
      {
         purgeQueue();
         for each(var _loc1_:Dictionary in _assets)
         {
            for each(var _loc2_:Object in _loc1_)
            {
               disposeAsset(_loc2_);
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
      
      public function enqueue(... rest) : void
      {
         var _loc2_:XML = null;
         var _loc4_:XML = null;
         for each(var _loc3_:Object in rest)
         {
            if(_loc3_ is Array)
            {
               enqueue.apply(this,_loc3_);
            }
            else if(_loc3_ is Class)
            {
               _loc2_ = describeType(_loc3_);
               if(_verbose)
               {
                  log("Looking for static embedded assets in \'" + _loc2_.@name.split("::").pop() + "\'");
               }
               for each(_loc4_ in _loc2_.constant.(@type == "Class"))
               {
                  enqueueSingle(_loc3_[_loc4_.@name],_loc4_.@name);
               }
               for each(_loc4_ in _loc2_.variable.(@type == "Class"))
               {
                  enqueueSingle(_loc3_[_loc4_.@name],_loc4_.@name);
               }
            }
            else if(getQualifiedClassName(_loc3_) == "flash.filesystem::File")
            {
               if(!_loc3_["exists"])
               {
                  log("File or directory not found: \'" + _loc3_["url"] + "\'");
               }
               else if(!_loc3_["isHidden"])
               {
                  if(_loc3_["isDirectory"])
                  {
                     enqueue.apply(this,_loc3_["getDirectoryListing"]());
                  }
                  else
                  {
                     enqueueSingle(_loc3_);
                  }
               }
            }
            else if(_loc3_ is String || _loc3_ is URLRequest || _loc3_ is AssetManager)
            {
               enqueueSingle(_loc3_);
            }
            else
            {
               log("Ignoring unsupported asset type: " + getQualifiedClassName(_loc3_));
            }
         }
      }
      
      public function enqueueSingle(param1:Object, param2:String = null, param3:TextureOptions = null) : String
      {
         if(param1 is Class)
         {
            param1 = new param1();
         }
         var _loc5_:AssetReference = new AssetReference(param1);
         _loc5_.name = param2 || getNameFromUrl(_loc5_.url) || getUniqueName();
         _loc5_.extension = getExtensionFromUrl(_loc5_.url);
         _loc5_.textureOptions = param3 || _textureOptions;
         var _loc4_:String = getFilenameFromUrl(_loc5_.url) || _loc5_.name;
         _queue.push(_loc5_);
         log("Enqueuing \'" + _loc4_ + "\'");
         return _loc5_.name;
      }
      
      public function dequeue(... rest) : void
      {
         var assetNames:Array = rest;
         _queue = _queue.filter(function(param1:AssetReference, param2:int, param3:*):Boolean
         {
            return assetNames.indexOf(param1.name) == -1;
         });
      }
      
      public function purgeQueue() : void
      {
         _queue.length = 0;
         _dataLoader.close();
         dispatchEventWith("cancel");
      }
      
      public function loadQueue(param1:Function, param2:Function = null, param3:Function = null) : void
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
         var onComplete:Function = param1;
         var onError:Function = param2;
         var onProgress:Function = param3;
         var loadNextAsset:* = function():void
         {
            var _loc1_:int = 0;
            if(canceled)
            {
               return;
            }
            _loc1_ = 0;
            while(_loc1_ < numAssets)
            {
               if(assetProgress[_loc1_] < 0)
               {
                  loadFromQueue(queue,assetProgress,_loc1_,factoryHelper,onAssetLoaded,onAssetProgress,onAssetLoadError,onError);
                  break;
               }
               _loc1_++;
            }
         };
         var onAssetLoaded:* = function(param1:String = null, param2:Object = null, param3:String = null):void
         {
            if(canceled && param2)
            {
               disposeAsset(param2);
            }
            else
            {
               if(param1 && param2)
               {
                  addAsset(param1,param2,param3);
               }
               numComplete = numComplete + 1;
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
         var onAssetLoadError:* = function(param1:String, param2:AssetReference):void
         {
            if(!canceled)
            {
               starling.utils.execute(onError,param1,param2);
               onAssetLoaded();
            }
         };
         var onAssetProgress:* = function(param1:Number):void
         {
            if(!canceled)
            {
               starling.utils.execute(onProgress,param1 * 0.95);
            }
         };
         var addPostProcessor:* = function(param1:Function, param2:int):void
         {
            postProcessors.push(new AssetPostProcessor(param1,param2));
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
         i = 0;
         while(i < numAssets)
         {
            assetProgress[i] = -1;
            i = i + 1;
         }
         i = 0;
         while(i < numConnections)
         {
            loadNextAsset();
            i = i + 1;
         }
      }
      
      private function loadFromQueue(param1:Vector.<AssetReference>, param2:Vector.<Number>, param3:int, param4:AssetFactoryHelper, param5:Function, param6:Function, param7:Function, param8:Function) : void
      {
         var queue:Vector.<AssetReference> = param1;
         var progressRatios:Vector.<Number> = param2;
         var index:int = param3;
         var helper:AssetFactoryHelper = param4;
         var onComplete:Function = param5;
         var onProgress:Function = param6;
         var onError:Function = param7;
         var onIntermediateError:Function = param8;
         var onLoadComplete:* = function(param1:Object, param2:String = null, param3:String = null, param4:String = null):void
         {
            if(_starling)
            {
               _starling.makeCurrent();
            }
            onLoadProgress(1);
            if(param1)
            {
               reference.data = param1;
            }
            if(param3)
            {
               reference.name = param3;
            }
            if(param4)
            {
               reference.extension = param4;
            }
            if(param2)
            {
               reference.mimeType = param2;
            }
            var _loc5_:AssetFactory = getFactoryFor(reference);
            if(_loc5_ == null)
            {
               starling.utils.execute(onAnyError,"Warning: no suitable factory found for \'" + reference.name + "\'");
            }
            else
            {
               _loc5_.create(reference,helper,onComplete,onFactoryError);
            }
         };
         var onLoadProgress:* = function(param1:Number):void
         {
            var _loc5_:int = 0;
            var _loc2_:Number = NaN;
            progressRatios[index] = param1;
            var _loc3_:Number = 0;
            var _loc4_:Number = 1 / referenceCount;
            _loc5_ = 0;
            while(_loc5_ < referenceCount)
            {
               _loc2_ = progressRatios[_loc5_];
               if(_loc2_ > 0)
               {
                  _loc3_ += _loc4_ * _loc2_;
               }
               _loc5_++;
            }
            starling.utils.execute(onProgress,MathUtil.min(_loc3_,1));
         };
         var onLoadError:* = function(param1:String):void
         {
            onLoadProgress(1);
            starling.utils.execute(onAnyError,"Error loading " + reference.name + ": " + param1);
         };
         var onAnyError:* = function(param1:String):void
         {
            log(param1);
            starling.utils.execute(onError,param1,reference);
         };
         var onFactoryError:* = function(param1:String):void
         {
            starling.utils.execute(onAnyError,"Error creating " + reference.name + ": " + param1);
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
      
      private function getFactoryFor(param1:AssetReference) : AssetFactory
      {
         var _loc4_:int = 0;
         var _loc2_:AssetFactory = null;
         var _loc3_:int = int(_assetFactories.length);
         _loc4_ = 0;
         while(_loc4_ < _loc3_)
         {
            _loc2_ = _assetFactories[_loc4_];
            if(_loc2_.canHandle(param1))
            {
               return _loc2_;
            }
            _loc4_++;
         }
         return null;
      }
      
      private function onAssetRestored(param1:Boolean) : void
      {
         if(param1)
         {
            _numRestoredTextures = _numRestoredTextures + 1;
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
            _numLostTextures = _numLostTextures + 1;
         }
      }
      
      public function addAsset(param1:String, param2:Object, param3:String = null) : void
      {
         if(!param3)
         {
            param3 = AssetType.fromAsset(param2);
         }
         var _loc4_:Dictionary = _assets[param3];
         if(_loc4_ == null)
         {
            _loc4_ = new Dictionary();
            _assets[param3] = _loc4_;
         }
         log("Adding " + param3 + " \'" + param1 + "\'");
         var _loc5_:Object = _loc4_[param1];
         if(_loc5_ && _loc5_ != param2)
         {
            log("Warning: name was already in use; disposing the previous " + param3);
            disposeAsset(_loc5_);
         }
         _loc4_[param1] = param2;
      }
      
      public function getAsset(param1:String, param2:String, param3:Boolean = true) : Object
      {
         var _loc5_:Dictionary = null;
         var _loc10_:Object = null;
         var _loc4_:Dictionary = null;
         var _loc8_:Texture = null;
         if(param3)
         {
            _loc5_ = _assets["assetManager"];
            if(_loc5_)
            {
               for each(var _loc6_:AssetManager in _loc5_)
               {
                  _loc10_ = _loc6_.getAsset(param1,param2,true);
                  if(_loc10_)
                  {
                     return _loc10_;
                  }
               }
            }
            if(param1 == "texture")
            {
               _loc4_ = _assets["textureAtlas"];
               if(_loc4_)
               {
                  for each(var _loc7_:TextureAtlas in _loc4_)
                  {
                     _loc8_ = _loc7_.getTexture(param2);
                     if(_loc8_)
                     {
                        return _loc8_;
                     }
                  }
               }
            }
         }
         var _loc9_:Dictionary = _assets[param1];
         if(_loc9_)
         {
            return _loc9_[param2];
         }
         return null;
      }
      
      public function getAssetNames(param1:String, param2:String = "", param3:Boolean = true, param4:Vector.<String> = null) : Vector.<String>
      {
         var _loc6_:Dictionary = null;
         var _loc5_:Dictionary = null;
         if(!param4)
         {
            param4 = new Vector.<String>();
         }
         if(param3)
         {
            _loc6_ = _assets["assetManager"];
            if(_loc6_)
            {
               for each(var _loc7_:AssetManager in _loc6_)
               {
                  _loc7_.getAssetNames(param1,param2,true,param4);
               }
            }
            if(param1 == "texture")
            {
               _loc5_ = _assets["textureAtlas"];
               if(_loc5_)
               {
                  for each(var _loc8_:TextureAtlas in _loc5_)
                  {
                     _loc8_.getNames(param2,param4);
                  }
               }
            }
         }
         getDictionaryKeys(_assets[param1],param2,param4);
         param4.sort(1);
         return param4;
      }
      
      public function removeAsset(param1:String, param2:String, param3:Boolean = true) : void
      {
         var _loc5_:Object = null;
         var _loc4_:Dictionary = _assets[param1];
         if(_loc4_)
         {
            _loc5_ = _loc4_[param2];
            if(_loc5_)
            {
               log("Removing " + param1 + " \'" + param2 + "\'");
               if(param3)
               {
                  disposeAsset(_loc5_);
               }
               delete _loc4_[param2];
            }
         }
      }
      
      public function getTexture(param1:String) : Texture
      {
         return getAsset("texture",param1) as Texture;
      }
      
      public function getTextures(param1:String = "", param2:Vector.<Texture> = null) : Vector.<Texture>
      {
         if(param2 == null)
         {
            param2 = new Vector.<Texture>(0);
         }
         for each(var _loc3_:String in getTextureNames(param1,sNames))
         {
            param2[param2.length] = getTexture(_loc3_);
         }
         sNames.length = 0;
         return param2;
      }
      
      public function getTextureNames(param1:String = "", param2:Vector.<String> = null) : Vector.<String>
      {
         return getAssetNames("texture",param1,true,param2);
      }
      
      public function getTextureAtlas(param1:String) : TextureAtlas
      {
         return getAsset("textureAtlas",param1) as TextureAtlas;
      }
      
      public function getTextureAtlasNames(param1:String = "", param2:Vector.<String> = null) : Vector.<String>
      {
         return getAssetNames("textureAtlas",param1,true,param2);
      }
      
      public function getSound(param1:String) : Sound
      {
         return getAsset("sound",param1) as Sound;
      }
      
      public function getSoundNames(param1:String = "", param2:Vector.<String> = null) : Vector.<String>
      {
         return getAssetNames("sound",param1,true,param2);
      }
      
      public function playSound(param1:String, param2:Number = 0, param3:int = 0, param4:SoundTransform = null) : SoundChannel
      {
         var _loc5_:Sound = getSound(param1);
         if(_loc5_)
         {
            return _loc5_.play(param2,param3,param4);
         }
         return null;
      }
      
      public function getXml(param1:String) : XML
      {
         return getAsset("xml",param1) as XML;
      }
      
      public function getXmlNames(param1:String = "", param2:Vector.<String> = null) : Vector.<String>
      {
         return getAssetNames("xml",param1,true,param2);
      }
      
      public function getObject(param1:String) : Object
      {
         return getAsset("object",param1);
      }
      
      public function getObjectNames(param1:String = "", param2:Vector.<String> = null) : Vector.<String>
      {
         return getAssetNames("object",param1,true,param2);
      }
      
      public function getByteArray(param1:String) : ByteArray
      {
         return getAsset("byteArray",param1) as ByteArray;
      }
      
      public function getByteArrayNames(param1:String = "", param2:Vector.<String> = null) : Vector.<String>
      {
         return getAssetNames("byteArray",param1,true,param2);
      }
      
      public function getBitmapFont(param1:String) : BitmapFont
      {
         return getAsset("bitmapFont",param1) as BitmapFont;
      }
      
      public function getBitmapFontNames(param1:String = "", param2:Vector.<String> = null) : Vector.<String>
      {
         return getAssetNames("bitmapFont",param1,true,param2);
      }
      
      public function getAssetManager(param1:String) : AssetManager
      {
         return getAsset("assetManager",param1) as AssetManager;
      }
      
      public function getAssetManagerNames(param1:String = "", param2:Vector.<String> = null) : Vector.<String>
      {
         return getAssetNames("assetManager",param1,true,param2);
      }
      
      public function removeTexture(param1:String, param2:Boolean = true) : void
      {
         removeAsset("texture",param1,param2);
      }
      
      public function removeTextureAtlas(param1:String, param2:Boolean = true) : void
      {
         removeAsset("textureAtlas",param1,param2);
      }
      
      public function removeSound(param1:String) : void
      {
         removeAsset("sound",param1);
      }
      
      public function removeXml(param1:String, param2:Boolean = true) : void
      {
         removeAsset("xml",param1,param2);
      }
      
      public function removeObject(param1:String) : void
      {
         removeAsset("object",param1);
      }
      
      public function removeByteArray(param1:String, param2:Boolean = true) : void
      {
         removeAsset("byteArray",param1,param2);
      }
      
      public function removeBitmapFont(param1:String, param2:Boolean = true) : void
      {
         removeAsset("bitmapFont",param1,param2);
      }
      
      public function removeAssetManager(param1:String, param2:Boolean = true) : void
      {
         removeAsset("assetManager",param1,param2);
      }
      
      public function registerFactory(param1:AssetFactory, param2:int = 0) : void
      {
         param1.priority = param2;
         _assetFactories.push(param1);
         _assetFactories.sort(comparePriorities);
      }
      
      private function getFilenameFromUrl(param1:String) : String
      {
         var _loc2_:Array = null;
         if(param1)
         {
            _loc2_ = NAME_REGEX.exec(decodeURIComponent(param1));
            if(_loc2_ && _loc2_.length > 1)
            {
               return _loc2_[1];
            }
         }
         return null;
      }
      
      protected function getNameFromUrl(param1:String) : String
      {
         var _loc2_:Array = null;
         if(param1)
         {
            _loc2_ = NAME_REGEX.exec(decodeURIComponent(param1));
            if(_loc2_ && _loc2_.length > 2)
            {
               return _loc2_[2];
            }
         }
         return null;
      }
      
      protected function getExtensionFromUrl(param1:String) : String
      {
         var _loc2_:Array = null;
         if(param1)
         {
            _loc2_ = NAME_REGEX.exec(decodeURIComponent(param1));
            if(_loc2_ && _loc2_.length > 3)
            {
               return _loc2_[3];
            }
         }
         return "";
      }
      
      protected function disposeAsset(param1:Object) : void
      {
         if(param1 is ByteArray)
         {
            (param1 as ByteArray).clear();
         }
         if(param1 is XML)
         {
            System.disposeXML(param1 as XML);
         }
         if("dispose" in param1)
         {
            param1["dispose"]();
         }
      }
      
      protected function log(param1:String) : void
      {
         if(_verbose)
         {
            trace("[AssetManager]",param1);
         }
      }
      
      public function get verbose() : Boolean
      {
         return _verbose;
      }
      
      public function set verbose(param1:Boolean) : void
      {
         _verbose = param1;
      }
      
      public function get numQueuedAssets() : int
      {
         return _queue.length;
      }
      
      public function get numConnections() : int
      {
         return _numConnections;
      }
      
      public function set numConnections(param1:int) : void
      {
         _numConnections = MathUtil.min(1,param1);
      }
      
      public function get textureOptions() : TextureOptions
      {
         return _textureOptions;
      }
      
      public function set textureOptions(param1:TextureOptions) : void
      {
         _textureOptions.copyFrom(param1);
      }
      
      public function get dataLoader() : DataLoader
      {
         return _dataLoader;
      }
      
      public function set dataLoader(param1:DataLoader) : void
      {
         _dataLoader = param1;
      }
      
      public function get registerBitmapFontsWithFontFace() : Boolean
      {
         return _registerBitmapFontsWithFontFace;
      }
      
      public function set registerBitmapFontsWithFontFace(param1:Boolean) : void
      {
         _registerBitmapFontsWithFontFace = param1;
      }
   }
}

import starling.assets.AssetManager;

class AssetPostProcessor
{
   
   private var _priority:int;
   
   private var _callback:Function;
   
   public function AssetPostProcessor(param1:Function, param2:int)
   {
      super();
      if(param1 == null || param1.length != 1)
      {
         throw new ArgumentError("callback must be a function accepting one \'AssetStore\' parameter");
      }
      _callback = param1;
      _priority = param2;
   }
   
   internal function execute(param1:AssetManager) : void
   {
      _callback(param1);
   }
   
   public function get priority() : int
   {
      return _priority;
   }
}
