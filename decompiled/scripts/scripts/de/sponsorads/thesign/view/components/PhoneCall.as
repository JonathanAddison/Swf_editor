package de.sponsorads.thesign.view.components
{
   import com.distriqt.extension.mediaplayer.MediaPlayer;
   import com.distriqt.extension.mediaplayer.audio.AudioPlayer;
   import com.distriqt.extension.mediaplayer.audio.AudioPlayerOptions;
   import com.distriqt.extension.mediaplayer.events.AudioPlayerEvent;
   import com.distriqt.extension.mediaplayer.events.MediaErrorEvent;
   import com.greensock.TweenLite;
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import flash.events.Event;
   import flash.filesystem.File;
   import flash.media.Sound;
   import flash.media.SoundChannel;
   import flash.media.SoundTransform;
   import flash.utils.clearInterval;
   import flash.utils.clearTimeout;
   import flash.utils.setInterval;
   import flash.utils.setTimeout;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   
   public class PhoneCall extends MainView
   {
      
      public static const PHONECALL_FINISHED:String = "phonecallIsFinished";
      
      private const FILEEXT_VIDEO:String = ".mp4";
      
      private const FILEEXT_AUDIO:String = ".mp3";
      
      private var node:Object;
      
      private var calltype:String;
      
      private var avatarFile:String;
      
      private var callerName:String;
      
      private var filename:String;
      
      private var language:String;
      
      private var bgloadSprite:Sprite;
      
      private var bgloader:BgloadInline;
      
      private var counterTime:Number;
      
      private var counterIntervall:uint;
      
      private var callFile:SoundChannel;
      
      private var callingSound:SoundChannel;
      
      private var sprite_container:Sprite;
      
      private var sprite_wecker:Sprite;
      
      private var sprite_sound:Sprite;
      
      private var sprite_cancel:Sprite;
      
      private var sprite_confirm:Sprite;
      
      private var sprite_auflegen:Sprite;
      
      private var trans:Image;
      
      private var label_caller:Label;
      
      private var label_calltype:Label;
      
      private var avatar_caller:Image;
      
      private var label_wecker:Label;
      
      private var icon_wecker:Image;
      
      private var label_sound:Label;
      
      private var icon_sound:Image;
      
      private var label_cancel:Label;
      
      private var icon_cancel:Image;
      
      private var label_confirm:Label;
      
      private var icon_confirm:Image;
      
      private var label_time:Label;
      
      private var label_auflegen:Label;
      
      private var icon_auflegen:Image;
      
      private var soundObject:Sound;
      
      private var callAudioPlayer:AudioPlayer;
      
      private var callingAudioPlayer:AudioPlayer;
      
      private var _phoneVib:PhoneVibration;
      
      private var ausgehendTimeout:uint;
      
      public function PhoneCall()
      {
         super();
         if(MediaPlayer.isSupported)
         {
            this.prepareAudioPlayer();
         }
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function prepareAudioPlayer() : void
      {
         var options:AudioPlayerOptions = new AudioPlayerOptions();
         this.callAudioPlayer = MediaPlayer.service.createAudioPlayer(options);
         this.callingAudioPlayer = MediaPlayer.service.createAudioPlayer(options);
         this.callAudioPlayer.addEventListener("audioplayer:complete",onAudioCompleted);
         this.callAudioPlayer.addEventListener("mediaplayer:error",onAudioError);
      }
      
      private function onAddedToStage(event:starling.events.Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         trans = app.assets.getTextureAsImage("trans");
         trans.width = app.config.stageWidth;
         trans.height = app.config.stageHeight;
         trans.x = 0;
         trans.y = 0;
         trans.alpha = 0.95;
         this.addChild(trans);
         sprite_container = new Sprite();
         sprite_container.x = 0;
         sprite_container.y = 0;
         addChild(sprite_container);
         label_caller = new Label();
         label_caller.width = app.config.stageWidth;
         label_caller.x = 0;
         label_caller.y = 80 * app.config.stageScaleY;
         label_caller.text = app.langModel.getLang("Unbekannt");
         label_caller.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",62 * app.config.stageScaleY,16777215,"center",-4);
         label_caller.textRendererProperties.wordWrap = false;
         sprite_container.addChild(label_caller);
         label_caller.validate();
         label_calltype = new Label();
         label_calltype.width = app.config.stageWidth;
         label_calltype.x = 0;
         label_calltype.y = label_caller.y + label_caller.height + 20 * app.config.stageScaleY;
         label_calltype.text = app.langModel.getLang("Mobil");
         label_calltype.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",42 * app.config.stageScaleY,16777215,"center",-4);
         label_calltype.textRendererProperties.wordWrap = false;
         sprite_container.addChild(label_calltype);
         label_calltype.validate();
         avatar_caller = app.assets.getTextureAsImage("anruf_avatar");
         avatar_caller.width = 327 * app.config.stageScaleY;
         avatar_caller.height = 340 * app.config.stageScaleY;
         sprite_container.addChild(avatar_caller);
         avatar_caller.alignPivot("center","top");
         avatar_caller.x = app.config.stageWidth * 0.5;
         avatar_caller.y = label_calltype.y + label_calltype.height + 70 * app.config.stageScaleY;
         sprite_wecker = new Sprite();
         sprite_wecker.x = 130 * app.config.stageScaleY;
         sprite_wecker.y = avatar_caller.y + avatar_caller.height + 70 * app.config.stageScaleY;
         sprite_container.addChild(sprite_wecker);
         icon_wecker = app.assets.getTextureAsImage("icon_wecker");
         icon_wecker.width = 44 * app.config.stageScaleY;
         icon_wecker.height = 44 * app.config.stageScaleY;
         icon_wecker.x = 0;
         icon_wecker.y = 0;
         sprite_wecker.addChild(icon_wecker);
         label_wecker = new Label();
         label_wecker.x = 0;
         label_wecker.y = icon_wecker.y + icon_wecker.height + 6 * app.config.stageScaleY;
         label_wecker.text = app.langModel.getLang("Erinnerung");
         label_wecker.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",22 * app.config.stageScaleY,16777215,"center",-4);
         label_wecker.textRendererProperties.wordWrap = false;
         sprite_wecker.addChild(label_wecker);
         label_wecker.validate();
         icon_wecker.alignPivot("center","top");
         icon_wecker.x = label_wecker.width * 0.5;
         sprite_sound = new Sprite();
         sprite_sound.x = app.config.stageWidth - 210 * app.config.stageScaleY;
         sprite_sound.y = sprite_wecker.y - 5 * app.config.stageScaleY;
         sprite_container.addChild(sprite_sound);
         icon_sound = app.assets.getTextureAsImage("icon_stumm");
         icon_sound.width = 44 * app.config.stageScaleY;
         icon_sound.height = 44 * app.config.stageScaleY;
         icon_sound.x = 0;
         icon_sound.y = 0;
         sprite_sound.addChild(icon_sound);
         label_sound = new Label();
         label_sound.x = 0;
         label_sound.y = icon_sound.y + icon_sound.height + 6 * app.config.stageScaleY;
         label_sound.text = app.langModel.getLang("Stumm");
         label_sound.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",22 * app.config.stageScaleY,16777215,"center",-4);
         label_sound.textRendererProperties.wordWrap = false;
         sprite_sound.addChild(label_sound);
         label_sound.validate();
         icon_sound.alignPivot("center","top");
         icon_sound.x = label_sound.width * 0.5;
         sprite_cancel = new Sprite();
         sprite_cancel.x = 180 * app.config.stageScaleY;
         sprite_cancel.y = sprite_wecker.y + sprite_wecker.height + 30 * app.config.stageScaleY;
         sprite_container.addChild(sprite_cancel);
         icon_cancel = app.assets.getTextureAsImage("btn_auflegen");
         icon_cancel.width = 206 * app.config.stageScaleY;
         icon_cancel.height = 172 * app.config.stageScaleY;
         icon_cancel.x = -105 * app.config.stageScaleY;
         icon_cancel.y = 0;
         sprite_cancel.addChild(icon_cancel);
         label_cancel = new Label();
         label_cancel.width = icon_cancel.width;
         label_cancel.x = -105 * app.config.stageScaleY;
         label_cancel.y = icon_cancel.y + icon_cancel.height + 6 * app.config.stageScaleY;
         label_cancel.text = app.langModel.getLang("Ablehnen");
         label_cancel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32 * app.config.stageScaleY,16777215,"center",-4);
         label_cancel.textRendererProperties.wordWrap = false;
         sprite_cancel.addChild(label_cancel);
         label_cancel.validate();
         sprite_confirm = new Sprite();
         sprite_confirm.x = app.config.stageWidth - 350 * app.config.stageScaleY;
         sprite_confirm.y = sprite_cancel.y;
         sprite_container.addChild(sprite_confirm);
         icon_confirm = app.assets.getTextureAsImage("btn_annehmen");
         icon_confirm.width = 206 * app.config.stageScaleY;
         icon_confirm.height = 172 * app.config.stageScaleY;
         icon_confirm.x = 75 * app.config.stageScaleY;
         icon_confirm.y = 0;
         sprite_confirm.addChild(icon_confirm);
         label_confirm = new Label();
         label_confirm.width = icon_confirm.width;
         label_confirm.x = 75 * app.config.stageScaleY;
         label_confirm.y = icon_confirm.y + icon_confirm.height + 6 * app.config.stageScaleY;
         label_confirm.text = app.langModel.getLang("Annehmen");
         label_confirm.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32 * app.config.stageScaleY,16777215,"center",-4);
         label_confirm.textRendererProperties.wordWrap = false;
         sprite_confirm.addChild(label_confirm);
         label_confirm.validate();
         label_time = new Label();
         label_time.width = app.config.stageWidth;
         label_time.x = 0;
         label_time.y = label_caller.y + label_caller.height + 80 * app.config.stageScaleY;
         label_time.text = "";
         sprite_container.addChild(label_time);
         label_time.visible = false;
         sprite_auflegen = new Sprite();
         sprite_auflegen.x = 150 * app.config.stageScaleY;
         sprite_auflegen.y = sprite_wecker.y + sprite_wecker.height + 30 * app.config.stageScaleY;
         sprite_container.addChild(sprite_auflegen);
         icon_auflegen = app.assets.getTextureAsImage("btn_auflegen");
         icon_auflegen.width = 206 * app.config.stageScaleY;
         icon_auflegen.height = 172 * app.config.stageScaleY;
         icon_auflegen.x = 0;
         icon_auflegen.y = 0;
         sprite_auflegen.addChild(icon_auflegen);
         label_auflegen = new Label();
         label_auflegen.width = icon_cancel.width;
         label_auflegen.x = 0;
         label_auflegen.y = icon_cancel.y + icon_cancel.height + 6 * app.config.stageScaleY;
         label_auflegen.text = app.langModel.getLang("Auflegen");
         label_auflegen.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",24 * app.config.stageScaleY,16777215,"center",-4);
         label_auflegen.textRendererProperties.wordWrap = false;
         sprite_auflegen.addChild(label_auflegen);
         label_auflegen.validate();
         sprite_auflegen.alignPivot("center","top");
         sprite_auflegen.x = app.config.stageWidth * 0.5;
         this.visible = false;
      }
      
      private function prepareBackgroundload() : void
      {
         app.log("PhoneCall. prepareBackgroundload");
         bgloadSprite = new Sprite();
         addChild(bgloadSprite);
         var fileext:String = this.node.nodePayload.filetype && this.node.nodePayload.filetype == "video" ? ".mp4" : ".mp3";
         bgloader = new BgloadInline([filename + fileext],240 * app.config.stageScaleY,language,onBgloadFinished);
         bgloadSprite.addChild(bgloader);
         bgloadSprite.alignPivot("center","top");
         bgloadSprite.x = app.config.stageWidth * 0.5;
         bgloadSprite.y = app.config.stageHeight * 0.5;
         bgloader.startBgload();
         sprite_container.visible = false;
      }
      
      private function onBgloadFinished(success:Boolean = true) : void
      {
         app.log("PhoneCall. onBgloadFinished");
         bgloadSprite.visible = false;
         bgloader = null;
         sprite_container.visible = true;
         prepareCall();
      }
      
      private function onAudioLoaded(evt:AudioPlayerEvent) : void
      {
      }
      
      private function onAudioCompleted(evt:AudioPlayerEvent) : void
      {
         hide();
      }
      
      private function onAudioError(evt:MediaErrorEvent) : void
      {
         hide();
      }
      
      private function onCounterUpdate() : void
      {
         this.counterTime++;
         var firstCounter:Number = 0;
         var secondCounter:Number = 0;
         var firstNr:String = "00";
         var secondNr:String = "00";
         if(this.counterTime > 60)
         {
            firstCounter = Math.round(this.counterTime / 60);
         }
         secondCounter = Math.max(0,this.counterTime - firstCounter * 60);
         if(firstCounter > 0 && firstCounter < 10)
         {
            firstNr = "0" + String(firstCounter);
         }
         else
         {
            firstNr = String(firstCounter);
         }
         if(secondCounter < 10)
         {
            secondNr = "0" + String(secondCounter);
         }
         else
         {
            secondNr = String(secondCounter);
         }
         this.label_time.text = firstNr + ":" + secondNr;
      }
      
      private function onWeckerTouch(evt:TouchEvent = null) : void
      {
         var touch:Touch = evt == null ? null : evt.getTouch(this);
         if(touch == null || touch != null && touch.phase == "ended")
         {
         }
      }
      
      private function onSoundTouch(evt:TouchEvent = null) : void
      {
         var touch:Touch = evt == null ? null : evt.getTouch(this);
         if(touch == null || touch != null && touch.phase == "ended")
         {
         }
      }
      
      private function onCancelTouch(evt:TouchEvent = null) : void
      {
         var touch:Touch = evt == null ? null : evt.getTouch(this);
         if(touch == null || touch != null && touch.phase == "ended")
         {
            this.hide();
         }
      }
      
      private function onAuflegenTouch(evt:TouchEvent = null) : void
      {
         var touch:Touch = evt == null ? null : evt.getTouch(this);
         if(touch == null || touch != null && touch.phase == "ended")
         {
            this.hide();
         }
      }
      
      private function startCounter() : void
      {
         this.counterIntervall = setInterval(onCounterUpdate,1000);
         this.onCounterUpdate();
      }
      
      private function onConfirmTouch(evt:TouchEvent = null) : void
      {
         var touch:Touch = evt == null ? null : evt.getTouch(this);
         if(touch == null || touch != null && touch.phase == "ended")
         {
            sprite_auflegen.visible = true;
            label_time.visible = true;
            sprite_cancel.visible = false;
            sprite_confirm.visible = false;
            sprite_auflegen.addEventListener("touch",onAuflegenTouch);
            this.startCounter();
            playCallFile();
         }
      }
      
      private function playCallFile() : void
      {
         app.log("PhoneCall. playCallFile");
         removeCalling();
         if(this.node.nodePayload.filetype && this.node.nodePayload.filetype == "video")
         {
            this.playVideoFile();
         }
         else
         {
            this.playSoundFile();
         }
      }
      
      private function playVideoFile() : void
      {
         app.log("PhoneCall. playVideoFile");
         this.filename += ".mp4";
         if(MediaPlayer.isSupported)
         {
            app.playVideo(this.filename,onPlayCallFileFinished,false,false,false);
         }
         else
         {
            app.playVideo(this.filename,onPlayCallFileFinished,false,false,false);
         }
      }
      
      private function playSoundFile() : void
      {
         var targetSoundFile:File;
         var fileToFetch:File;
         var language:String = app.settingsModel.getLangugeString();
         var filenameOrig:String = this.filename;
         app.log("PhoneCall. playSoundFile. filename: " + filename);
         if(MediaPlayer.isSupported)
         {
            if(language != "de")
            {
               this.filename = "assets/sound/" + language + "/" + this.filename + "_" + language + ".mp3";
               targetSoundFile = prepareTargetSoundFile(this.filename);
            }
            if(language == "de" || targetSoundFile == null || !targetSoundFile.exists)
            {
               this.filename = "assets/sound/" + this.filename + ".mp3";
               targetSoundFile = prepareTargetSoundFile(this.filename);
            }
            if(app.ablauftestActive())
            {
               if(targetSoundFile == null || !targetSoundFile.exists)
               {
                  app.dispatchAblauftestUpdate({
                     "kind":"log",
                     "message":"PhoneCall is missing: " + this.filename
                  });
               }
            }
            if(targetSoundFile == null || !targetSoundFile.exists)
            {
               app.log("PhoneCall. playSoundFile. File missing");
               onPlayCallFileFinished();
               return;
            }
            this.callAudioPlayer.load(targetSoundFile.nativePath);
            this.callAudioPlayer.play();
            if(app.ablauftestActive())
            {
               setTimeout(function():void
               {
                  onAuflegenTouch();
               },200);
            }
         }
         else
         {
            if(language != "de")
            {
               this.filename = this.filename + "_" + language;
            }
            this.soundObject = app.assets.getSound(this.filename);
            if(!this.soundObject)
            {
               fileToFetch = null;
               if(language != "de")
               {
                  fileToFetch = File.applicationStorageDirectory.resolvePath("assets/sound/" + language + "/" + this.filename + ".mp3");
               }
               if(language == "de" || fileToFetch == null || !fileToFetch.exists)
               {
                  this.filename = filenameOrig;
                  fileToFetch = File.applicationStorageDirectory.resolvePath("assets/sound/" + this.filename + ".mp3");
               }
               app.assets.enqueue(fileToFetch);
               app.assets.loadQueue((function():*
               {
                  var onComplete:Function;
                  return onComplete = function():void
                  {
                     try
                     {
                        startSound();
                     }
                     catch(e:Error)
                     {
                     }
                  };
               })());
            }
            else
            {
               this.startSound();
            }
         }
      }
      
      private function prepareTargetSoundFile(filepath:String) : File
      {
         var targetSoundFile:File = null;
         var sourceSoundFile:File = null;
         targetSoundFile = File.applicationStorageDirectory.resolvePath(filename);
         if(targetSoundFile == null || !targetSoundFile.exists)
         {
            sourceSoundFile = File.applicationDirectory.resolvePath(filename);
            if(sourceSoundFile != null && Boolean(sourceSoundFile.exists))
            {
               sourceSoundFile.copyTo(targetSoundFile,false);
               targetSoundFile = File.applicationStorageDirectory.resolvePath(filename);
            }
         }
         return targetSoundFile;
      }
      
      private function startSound() : void
      {
         var soundTransform:SoundTransform;
         var playObject:SoundChannel;
         app.log("PhoneCall. startSound");
         this.soundObject = app.assets.getSound(this.filename);
         if(this.soundObject == null)
         {
            app.log("PhoneCall. startSound. soundObject NULL");
            app.backgroundloadsModel.resetFile(filename);
            return;
         }
         soundTransform = new SoundTransform();
         soundTransform.volume = 1;
         playObject = app.assets.playSound(this.filename,1200,0,soundTransform);
         this.callFile = playObject;
         this.callFile.addEventListener("soundComplete",onPlayCallFileFinished);
         if(app.ablauftestActive())
         {
            setTimeout(function():void
            {
               onAuflegenTouch();
            },200);
         }
      }
      
      private function onPlayCallFileFinished(evt:flash.events.Event = null) : void
      {
         hide();
      }
      
      private function removeCallFile() : void
      {
         if(MediaPlayer.isSupported)
         {
            if(this.callAudioPlayer != null)
            {
               this.callAudioPlayer.stop();
            }
         }
         else if(this.callFile != null)
         {
            this.callFile.stop();
            this.callFile.removeEventListener("soundComplete",onPlayCallFileFinished);
            this.callFile = null;
         }
      }
      
      private function playCalling() : void
      {
         var fileName:String = null;
         var filePath:String = null;
         var targetSoundFile:File = null;
         var sourceSoundFile:File = null;
         var soundTransform:SoundTransform = null;
         var playObject:SoundChannel = null;
         if(this.calltype == "ausgehend")
         {
            fileName = "freizeichen";
         }
         else
         {
            fileName = "Klingelton";
         }
         if(MediaPlayer.isSupported)
         {
            filePath = "assets/sound/" + fileName + ".mp3";
            targetSoundFile = File.applicationStorageDirectory.resolvePath(filePath);
            if(targetSoundFile == null || !targetSoundFile.exists)
            {
               sourceSoundFile = File.applicationDirectory.resolvePath(filePath);
               sourceSoundFile.copyTo(targetSoundFile,false);
               targetSoundFile = File.applicationStorageDirectory.resolvePath(filePath);
            }
            this.callingAudioPlayer.load(targetSoundFile.nativePath);
            this.callingAudioPlayer.play(99999);
         }
         else
         {
            soundTransform = new SoundTransform();
            soundTransform.volume = 1;
            playObject = app.assets.playSound(fileName,40,9999999,soundTransform);
            this.callingSound = playObject;
         }
         startPhoneVibration();
         if(this.calltype == "ausgehend" && this.filename != null && this.filename != "")
         {
            this.ausgehendTimeout = setTimeout(onStartAusgehendCall,2500);
         }
      }
      
      private function onStartAusgehendCall() : void
      {
         this.startCounter();
         this.playCallFile();
      }
      
      private function removeCalling() : void
      {
         if(MediaPlayer.isSupported)
         {
            if(this.callingAudioPlayer != null)
            {
               this.callingAudioPlayer.stop();
            }
         }
         else if(this.callingSound != null)
         {
            this.callingSound.stop();
            this.callingSound = null;
         }
         stopPhoneVibration();
      }
      
      private function playAuflegen() : void
      {
         app.playSound("auflegen");
      }
      
      private function setupAvatar() : void
      {
         if(avatar_caller && sprite_container.contains(avatar_caller))
         {
            sprite_container.removeChild(avatar_caller);
         }
         avatar_caller = app.assets.getTextureAsImage(this.avatarFile);
         avatar_caller.width = 327 * app.config.stageScaleY;
         avatar_caller.height = 340 * app.config.stageScaleY;
         sprite_container.addChild(avatar_caller);
         avatar_caller.alignPivot("center","top");
         avatar_caller.x = app.config.stageWidth * 0.5;
         avatar_caller.y = label_calltype.y + label_calltype.height + 70 * app.config.stageScaleY;
      }
      
      private function prepareCall() : void
      {
         var call_number:String = null;
         playCalling();
         setupAvatar();
         label_caller.text = this.callerName;
         label_time.visible = true;
         if(this.node.nodePayload.filetype && this.node.nodePayload.filetype == "video")
         {
            label_time.text = app.langModel.getLang("Videoanruf...");
            label_time.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32 * app.config.stageScaleY,14838272,"center",-4);
         }
         else
         {
            label_time.text = app.langModel.getLang("Anruf...");
            label_time.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32 * app.config.stageScaleY,16777215,"center",-4);
         }
         if(this.calltype == "ausgehend")
         {
            call_number = String(app.settingsModel.getSetting("activationcode_call"));
            label_caller.text = call_number;
            label_time.visible = true;
            sprite_cancel.visible = false;
            sprite_confirm.visible = false;
            sprite_auflegen.visible = true;
            sprite_auflegen.addEventListener("touch",onAuflegenTouch);
         }
         else
         {
            sprite_auflegen.visible = false;
            sprite_cancel.visible = true;
            sprite_confirm.visible = true;
            label_caller.text = this.callerName;
         }
      }
      
      public function setInfos(filename:String = "", avatarFile:String = "", callerName:String = "", calltype:* = "eingehend") : void
      {
         this.filename = filename;
         this.avatarFile = avatarFile;
         this.callerName = callerName;
         this.calltype = calltype;
         this.language = app.settingsModel.getLangugeString();
         var fileext:String = this.node.nodePayload.filetype && this.node.nodePayload.filetype == "video" ? ".mp4" : ".mp3";
         if(app.backgroundloadsModel.isFileInBackgroundload(filename + fileext,language) && !app.backgroundloadsModel.isFileLoaded(filename + fileext,language))
         {
            prepareBackgroundload();
         }
         else
         {
            prepareCall();
         }
      }
      
      public function setNode(node:Object) : void
      {
         this.node = node;
         this.filename = this.node["nodePayload"]["filename"];
         this.avatarFile = this.node["nodePayload"]["avatar_anruf"];
         this.callerName = app.langModel.getLang(this.node["nodePayload"]["name_anruf"]);
         this.calltype = this.node["nodePayload"]["kind"];
         this.language = app.settingsModel.getLangugeString();
         var fileext:String = this.node.nodePayload.filetype && this.node.nodePayload.filetype == "video" ? ".mp4" : ".mp3";
         if(app.backgroundloadsModel.isFileInBackgroundload(filename + fileext,language) && !app.backgroundloadsModel.isFileLoaded(filename + fileext,language))
         {
            prepareBackgroundload();
         }
         else
         {
            prepareCall();
         }
      }
      
      public function show() : void
      {
         sprite_wecker.addEventListener("touch",onWeckerTouch);
         sprite_sound.addEventListener("touch",onSoundTouch);
         sprite_cancel.addEventListener("touch",onCancelTouch);
         sprite_confirm.addEventListener("touch",onConfirmTouch);
         counterTime = 0;
         this.alpha = 0;
         this.visible = true;
         TweenLite.to(this,0.4,{
            "alpha":1,
            "onComplete":showFinished
         });
      }
      
      private function showFinished() : void
      {
         if(app.ablauftestActive())
         {
            this.onConfirmTouch();
         }
      }
      
      public function hide() : void
      {
         label_time.text = app.langModel.getLang("Anruf beendet");
         clearTimeout(this.ausgehendTimeout);
         removeCalling();
         removeCallFile();
         playAuflegen();
         clearInterval(counterIntervall);
         sprite_auflegen.removeEventListener("touch",onAuflegenTouch);
         sprite_wecker.removeEventListener("touch",onWeckerTouch);
         sprite_sound.removeEventListener("touch",onSoundTouch);
         sprite_cancel.removeEventListener("touch",onCancelTouch);
         sprite_confirm.removeEventListener("touch",onConfirmTouch);
         TweenLite.to(this,0.4,{
            "delay":0.7,
            "alpha":0,
            "onComplete":hideFinished
         });
      }
      
      private function hideFinished() : void
      {
         this.dispatchEventWith("phonecallIsFinished",false,{"node":this.node});
         this.visible = false;
      }
      
      private function startPhoneVibration() : void
      {
         if(_phoneVib == null)
         {
            return;
         }
         _phoneVib = PhoneVibration.instance;
         _phoneVib.startVibration();
      }
      
      private function stopPhoneVibration() : void
      {
         if(_phoneVib == null)
         {
            return;
         }
         _phoneVib.stopVibration();
      }
      
      private function onRemovedFromStage(event:starling.events.Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         this.callingAudioPlayer = null;
         this.callAudioPlayer = null;
         stopPhoneVibration();
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

