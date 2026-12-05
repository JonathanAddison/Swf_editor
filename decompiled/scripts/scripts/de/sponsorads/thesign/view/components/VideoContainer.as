package de.sponsorads.thesign.view.components
{
   import com.distriqt.extension.mediaplayer.MediaPlayer;
   import com.distriqt.extension.mediaplayer.MediaPlayerOptions;
   import com.distriqt.extension.mediaplayer.MediaPlayerView;
   import com.distriqt.extension.mediaplayer.events.MediaErrorEvent;
   import com.distriqt.extension.mediaplayer.events.MediaPlayerEvent;
   import com.distriqt.extension.mediaplayer.events.MediaProgressEvent;
   import com.greensock.TweenLite;
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.ImageLoader;
   import feathers.media.VideoPlayer;
   import flash.filesystem.File;
   import flash.geom.Rectangle;
   import flash.utils.setTimeout;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class VideoContainer extends MainView
   {
      
      private var fileName:String = "";
      
      private var cbFinish:Function;
      
      private var fadeout:Boolean;
      
      private var bg:Image;
      
      private var fade_fg:Image;
      
      private var playerSprite:Sprite;
      
      private var videoFile:File;
      
      private var _loader:ImageLoader;
      
      private var _player:VideoPlayer;
      
      private var isStream:Boolean = false;
      
      private var showControls:Boolean = false;
      
      private var filepath:String = null;
      
      private var _playerNative:MediaPlayerView;
      
      private var filename:String;
      
      private var language:String;
      
      private var bgloadSprite:Sprite;
      
      private var bgloader:BgloadInline;
      
      public function VideoContainer(cbFinish:Function, fadeout:Boolean = false)
      {
         super();
         this.cbFinish = cbFinish;
         this.fadeout = fadeout;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function preparePlayerNative() : void
      {
         var options:MediaPlayerOptions = new MediaPlayerOptions();
         options.backgroundColour = 0;
         options.viewport = new Rectangle(0,0,app.config.stageWidth,app.config.stageHeight);
         options.autoPlay = true;
         options.controlsEnabled = this.showControls;
         this._playerNative = MediaPlayer.service.createPlayerView(options);
         this._playerNative.setFullscreen(true);
         this._playerNative.addEventListener("mediaplayer:complete",onNativePlayerComplete);
         this._playerNative.addEventListener("mediaplayer:ready",onNativePlayerReady);
         this._playerNative.addEventListener("mediaplayer:error",onNativePlayerError);
         this._playerNative.addEventListener("fullscreen:exit",onFullscreenExit);
         this._playerNative.addEventListener("fullscreen:enter",onFullscreenEnter);
         this._playerNative.addEventListener("mediaplayer:stopped",onNativePlayerStopped);
      }
      
      private function onFullscreenExit(event:MediaPlayerEvent) : void
      {
         this.endVideo();
      }
      
      private function onFullscreenEnter(event:MediaPlayerEvent) : void
      {
      }
      
      private function onNativePlayerComplete(event:MediaPlayerEvent) : void
      {
         this.endVideo();
      }
      
      private function onNativePlayerReady(event:MediaPlayerEvent) : void
      {
         bg.visible = true;
      }
      
      private function onNativePlayerPaused(event:MediaPlayerEvent) : void
      {
      }
      
      private function onNativePlayerStopped(event:MediaPlayerEvent) : void
      {
      }
      
      private function onNativePlayerProgress(event:MediaProgressEvent) : void
      {
      }
      
      private function onNativePlayerError(event:MediaErrorEvent) : void
      {
         app.backgroundloadsModel.resetFile(filename);
         if(Boolean(cbFinish))
         {
            cbFinish();
            cbFinish = null;
         }
      }
      
      private function endVideo() : void
      {
         bg.visible = false;
         this._playerNative.stop();
         this._playerNative.destroy();
         this._playerNative = null;
         if(Boolean(cbFinish))
         {
            cbFinish();
            cbFinish = null;
         }
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         bg = app.assets.getTextureAsImage("trans");
         bg.width = app.config.stageWidth;
         bg.height = app.config.stageHeight;
         bg.x = 0;
         bg.y = 0;
         bg.color = 0;
         bg.alpha = 1;
         addChild(bg);
         playerSprite = new Sprite();
         playerSprite.x = 0;
         playerSprite.y = 0;
         addChild(playerSprite);
         fade_fg = app.assets.getTextureAsImage("trans_white");
         fade_fg.width = app.config.stageWidth;
         fade_fg.height = app.config.stageHeight;
         fade_fg.x = 0;
         fade_fg.y = 0;
         fade_fg.alpha = 0;
         addChild(fade_fg);
         fade_fg.visible = false;
      }
      
      private function prepareBackgroundload() : void
      {
         app.log("VideoContainer. prepareBackgroundload");
         playerSprite.visible = false;
         bgloadSprite = new Sprite();
         addChild(bgloadSprite);
         bgloader = new BgloadInline([filename],340,language,onBgloadFinished);
         bgloadSprite.addChild(bgloader);
         bgloadSprite.alignPivot("center","center");
         bgloadSprite.x = app.config.stageWidth * 0.5;
         bgloadSprite.y = app.config.stageHeight * 0.5;
         bgloader.startBgload();
      }
      
      private function onBgloadFinished(success:Boolean = true) : void
      {
         app.log("VideoContainer. onBgloadFinished");
         bgloadSprite.visible = false;
         playerSprite.visible = true;
         bgloader = null;
         playVideoFinish();
      }
      
      public function startVideo() : void
      {
         if(MediaPlayer.isSupported)
         {
            this._playerNative.play();
         }
         else if(_player != null && !_player.isPlaying)
         {
            _player.play();
         }
      }
      
      public function pauseVideo() : void
      {
         if(MediaPlayer.isSupported)
         {
            this._playerNative.pause();
         }
         else if(_player != null && _player.isPlaying)
         {
         }
      }
      
      public function playVideo(name:String, isStream:Boolean, showControls:Boolean, filepath:String = null) : void
      {
         app.log("VideoContainer. playVideo");
         this.isStream = isStream;
         this.showControls = showControls;
         this.filepath = filepath ? filepath : "assets/video/";
         this.filename = name;
         this.language = app.settingsModel.getLangugeString();
         if(app.backgroundloadsModel.isFileInBackgroundload(filename,language) && !app.backgroundloadsModel.isFileLoaded(filename,language))
         {
            prepareBackgroundload();
         }
         else
         {
            playVideoFinish();
         }
      }
      
      public function playVideoFinish() : void
      {
         var fileLoaded:Boolean;
         var resolvedFileName:Object;
         var language:String;
         var targetSoundFile:File;
         var sourceSoundFile:File;
         app.log("VideoContainer. playVideoFinish. " + filename);
         if(MediaPlayer.isSupported)
         {
            this.preparePlayerNative();
         }
         if(!isStream)
         {
            fileLoaded = !app.backgroundloadsModel.isFileInBackgroundload(this.filename,this.language) || app.backgroundloadsModel.isFileLoaded(this.filename,this.language);
            if(fileLoaded)
            {
               resolvedFileName = this.resolveFileName(filename);
               this.videoFile = resolvedFileName.file;
               this.fileName = resolvedFileName.name;
            }
            else
            {
               this.videoFile = null;
            }
            if(this.videoFile == null || !this.videoFile.exists || this.videoFile.size <= 0)
            {
               app.log("playVideo NOT FOUND. " + filename);
               app.backgroundloadsModel.resetFile(filename);
               this.videoFinished();
               return;
            }
         }
         else
         {
            language = app.settingsModel.getLangugeString();
            this.fileName = this.fileName.replace("_langtoken.","_" + language + ".");
            this.showControls = true;
         }
         app.log("playVideo " + this.fileName);
         if(MediaPlayer.isSupported)
         {
            if(!isStream)
            {
               targetSoundFile = File.applicationStorageDirectory.resolvePath(this.fileName);
               if(targetSoundFile == null || !targetSoundFile.exists || targetSoundFile.size <= 0)
               {
                  sourceSoundFile = File.applicationDirectory.resolvePath(this.fileName);
                  if(sourceSoundFile != null && Boolean(sourceSoundFile.exists))
                  {
                     sourceSoundFile.copyTo(targetSoundFile,false);
                     targetSoundFile = File.applicationStorageDirectory.resolvePath(this.fileName);
                  }
               }
               if(targetSoundFile == null || !targetSoundFile.exists || targetSoundFile.size <= 0)
               {
                  app.backgroundloadsModel.resetFile(filename);
                  this.videoFinished();
                  return;
               }
               this._playerNative.load(targetSoundFile.nativePath);
            }
            else
            {
               this._playerNative.load(this.fileName);
            }
            if(app.ablauftestActive())
            {
               setTimeout(function():void
               {
                  videoFinished();
               },2000);
            }
         }
         else
         {
            app.log("playVideo normal");
            if(!isStream)
            {
               if(videoFile == null || videoFile.exists === false || videoFile.size <= 0)
               {
                  app.log("playVideo not found");
                  this.videoFinished();
                  return;
               }
            }
            if(_player != null && this.contains(_player))
            {
               this.removeChild(_player);
            }
            _player = new VideoPlayer();
            _player.fullScreenDisplayState = "fullScreen";
            _player.setSize(app.config.stageWidth,app.config.stageHeight);
            _player.autoPlay = true;
            _player.addEventListener("ready",videoPlayer_readyHandler);
            _player.addEventListener("complete",onVideoComplete);
            _player.addEventListener("ioError",onVideoIOError);
            _player.addEventListener("securityError",onVideoSecurityError);
            playerSprite.addChild(_player);
            _loader = new ImageLoader();
            _loader.width = app.config.stageWidth;
            _loader.height = app.config.stageHeight;
            _player.addChild(_loader);
            try
            {
               if(!isStream)
               {
                  _player.videoSource = videoFile.url;
               }
               else
               {
                  _player.videoSource = this.fileName;
               }
            }
            catch(e:Error)
            {
               videoFinished();
            }
         }
      }
      
      public function resolveFileName(name:String) : Object
      {
         var fileLocal:File = null;
         var fileStorage:File = null;
         var language:String = app.settingsModel.getLangugeString();
         var filenameParts:Array = name.split(".");
         var filePath:String = this.filepath + language + "/" + filenameParts[0] + "_" + language;
         if(filenameParts.length > 1)
         {
            filePath = filePath + "." + filenameParts[1];
         }
         else
         {
            filePath += ".mp4";
         }
         app.log("resolveFileName (" + this.filepath + ") " + name + " ; " + filePath);
         if(language != "de")
         {
            fileLocal = File.applicationDirectory.resolvePath(filePath);
            fileStorage = File.applicationStorageDirectory.resolvePath(filePath);
         }
         if(language == "de" || !fileLocal.exists && !fileStorage.exists)
         {
            filePath = this.filepath + filenameParts[0] + "." + filenameParts[1];
            fileLocal = File.applicationDirectory.resolvePath(filePath);
            fileStorage = File.applicationStorageDirectory.resolvePath(filePath);
         }
         if(fileLocal != null && Boolean(fileLocal.exists))
         {
            return {
               "file":fileLocal,
               "name":filePath
            };
         }
         if(fileStorage != null && Boolean(fileStorage.exists))
         {
            return {
               "file":fileStorage,
               "name":filePath
            };
         }
         return {
            "file":null,
            "name":""
         };
      }
      
      private function videoPlayer_readyHandler(event:Event) : void
      {
         try
         {
            bg.visible = true;
            this.stage.starling.skipUnchangedFrames = false;
            setTimeout(function():void
            {
               _loader.source = _player.texture;
            },100);
         }
         catch(e:Error)
         {
         }
         if(app.ablauftestActive())
         {
            setTimeout(function():void
            {
               videoFinished();
            },2000);
         }
      }
      
      private function onVideoComplete(event:Event = null) : void
      {
         fade_fg.visible = true;
         videoFinished();
      }
      
      private function onVideoIOError(event:Event = null) : void
      {
         app.backgroundloadsModel.resetFile(filename);
         fade_fg.visible = true;
         videoFinished();
      }
      
      private function onVideoSecurityError(event:Event = null) : void
      {
         app.backgroundloadsModel.resetFile(filename);
         fade_fg.visible = true;
         videoFinished();
      }
      
      private function videoFinished() : void
      {
         this.stage.starling.skipUnchangedFrames = true;
         bg.visible = false;
         if(cbFinish != null)
         {
            cbFinish();
            cbFinish = null;
         }
      }
      
      public function stopVideo() : void
      {
         if(MediaPlayer.isSupported)
         {
            this._playerNative.stop();
         }
         else if(_player != null && _player.isPlaying)
         {
            _player.stop();
         }
      }
      
      public function get loader() : ImageLoader
      {
         return _loader;
      }
      
      public function get player() : VideoPlayer
      {
         return _player;
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         removeEventListener("removedFromStage",onRemovedFromStage);
         if(_playerNative != null)
         {
            _playerNative.removeEventListener("mediaplayer:complete",onNativePlayerComplete);
            _playerNative.removeEventListener("mediaplayer:ready",onNativePlayerReady);
            _playerNative.removeEventListener("mediaplayer:progress",onNativePlayerProgress);
            _playerNative.removeEventListener("mediaplayer:error",onNativePlayerError);
            _playerNative.destroy();
            _playerNative = null;
         }
         if(bg != null)
         {
            TweenLite.killTweensOf(bg);
            bg.visible = false;
         }
         if(fade_fg != null)
         {
            TweenLite.killTweensOf(fade_fg);
            fade_fg.visible = false;
         }
         _playerNative = null;
         videoFile = null;
         fileName = "";
         cbFinish = null;
      }
      
      override public function dispose() : void
      {
         super.dispose();
         if(playerSprite != null && _player != null)
         {
            playerSprite.removeChild(_player);
            _player = null;
         }
         if(_loader != null)
         {
            _loader.source = null;
            _loader = null;
         }
      }
   }
}

