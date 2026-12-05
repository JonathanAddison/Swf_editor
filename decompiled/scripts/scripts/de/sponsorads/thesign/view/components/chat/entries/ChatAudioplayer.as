package de.sponsorads.thesign.view.components.chat.entries
{
   import com.greensock.TweenLite;
   import com.greensock.TweenMax;
   import de.sponsorads.thesign.view.components.BgloadInline;
   import feathers.controls.Button;
   import feathers.controls.Label;
   import feathers.controls.Slider;
   import feathers.skins.ImageSkin;
   import feathers.text.BitmapFontTextFormat;
   import flash.events.Event;
   import flash.filesystem.File;
   import flash.geom.Rectangle;
   import flash.media.Sound;
   import flash.media.SoundChannel;
   import flash.media.SoundTransform;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.EnterFrameEvent;
   import starling.events.Event;
   
   public class ChatAudioplayer extends ChatEntry implements IChatEntry
   {
      
      private const NAME_PADDING:Number = -10;
      
      private const BUBBLE_PADDING:Number = 15;
      
      protected const FILE_EXT:String = ".mp3";
      
      private var _status:String;
      
      private var _inactiveEntry:Boolean = false;
      
      private var initialized:Boolean = false;
      
      private var transitionTween:TweenLite;
      
      private var showArrow:Boolean;
      
      private var sound:Boolean;
      
      private var chatType:Object;
      
      private var chatTypeChapter:Object;
      
      private var bubbleSprite:Sprite;
      
      private var bubble_arrow:Image;
      
      private var bubble:Image;
      
      private var filename:String;
      
      private var language:String;
      
      private var bgloadSprite:Sprite;
      
      private var bgloader:BgloadInline;
      
      private var avatar:ChatEntryAvatar;
      
      private var name_label:Label;
      
      private var playerSprite:Sprite;
      
      private var playButton:Button;
      
      private var pauseButton:Button;
      
      private var slider:Slider;
      
      private var timecurrent_label:Label;
      
      private var timemax_label:Label;
      
      private var soundObject:Sound;
      
      private var soundChannel:SoundChannel;
      
      private var soundTransform:SoundTransform;
      
      private var soundLength:Number;
      
      private var soundPausePosition:Number = 0;
      
      public function ChatAudioplayer(node:Object, sound:Boolean = true, showArrow:Boolean = true, gap:Number = 0)
      {
         super();
         this._type = "audioplayer";
         this.node = node;
         this.chatTypeChapter = app.chatTypesModel.getTypeById(this.node.chat_type_id);
         if(this.node.nodePayload.chat_type_id != null)
         {
            this.chatType = app.chatTypesModel.getTypeById(this.node.nodePayload.chat_type_id);
         }
         if(this.node.nodePayload.chat_type_id == null || this.chatType == null)
         {
            this.chatType = this.chatTypeChapter;
         }
         this.sound = sound;
         this.showArrow = showArrow;
         this._gap = gap;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:starling.events.Event) : void
      {
         var name_label_color:int;
         this.removeEventListener("addedToStage",onAddedToStage);
         this.setAvatar();
         bubbleSprite = new Sprite();
         if(this.chatType != null && this.chatTypeChapter.is_groupchat == "1")
         {
            bubbleSprite.x = 90 * app.config.stageScaleY;
         }
         else
         {
            bubbleSprite.x = 0;
         }
         bubbleSprite.y = 0;
         addChild(bubbleSprite);
         bubble_arrow = app.assets.getTextureAsImage("bubble_arrow");
         bubble_arrow.width = 24 * app.config.stageScaleY;
         bubble_arrow.height = 20 * app.config.stageScaleY;
         bubble_arrow.x = 11;
         bubble_arrow.y = 15;
         bubbleSprite.addChild(bubble_arrow);
         if(!this.showArrow)
         {
            bubble_arrow.visible = false;
         }
         bubble = app.assets.getTextureAsImage("message_bg");
         if(this.chatType != null && this.chatTypeChapter.is_groupchat == "1")
         {
            bubble.width = (app.config.stageWidth - bubbleSprite.x) * 0.91;
         }
         else
         {
            bubble.width = (app.config.stageWidth - bubbleSprite.x) * 0.85;
         }
         bubble.height = 134;
         bubble.x = bubble_arrow.width + 7;
         bubble.y = 0;
         bubble.scale9Grid = new Rectangle(25,25,25,25);
         bubble.alignPivot("left","top");
         bubbleSprite.addChild(bubble);
         if(this.chatType != null && this.chatTypeChapter.is_groupchat == "1")
         {
            name_label_color = 12570728;
            if(chatType.color_groupchat != null && chatType.color_groupchat != "null" && chatType.color_groupchat != "")
            {
               name_label_color = int(uint(chatType.color_groupchat));
            }
            name_label = new Label();
            name_label.text = app.langModel.getLang(this.chatType.name);
            name_label.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",26 * app.config.stageScaleY,name_label_color,"left",2);
            name_label.textRendererProperties.wordWrap = true;
            bubbleSprite.addChild(name_label);
            name_label.validate();
            name_label.alignPivot("left","top");
            name_label.x = bubble.x + 25 * app.config.stageScaleX;
            name_label.y = bubble.y + 15 * app.config.stageScaleY;
         }
         playerSprite = new Sprite();
         playerSprite.x = 0;
         if(name_label != null)
         {
            playerSprite.y = name_label.y + name_label.height + -10 * app.config.stageScaleY;
         }
         else
         {
            playerSprite.y = 0;
         }
         bubbleSprite.addChild(playerSprite);
         playerSprite.visible = false;
         playButton = new Button();
         playButton.width = 68 * app.config.stageScaleY;
         playButton.height = 70 * app.config.stageScaleY;
         playButton.x = bubble_arrow.width + 16 * app.config.stageScaleY;
         playButton.y = 16 * app.config.stageScaleY;
         playButton.name = "play";
         playButton.defaultSkin = app.assets.getTextureAsImage("mediaplayer_play");
         playButton.addEventListener("triggered",onPlayClicked);
         playerSprite.addChild(playButton);
         pauseButton = new Button();
         pauseButton.width = 68 * app.config.stageScaleY;
         pauseButton.height = 70 * app.config.stageScaleY;
         pauseButton.x = bubble_arrow.width + 16 * app.config.stageScaleY;
         pauseButton.y = 16 * app.config.stageScaleY;
         pauseButton.name = "pause";
         pauseButton.defaultSkin = app.assets.getTextureAsImage("mediaplayer_pause");
         pauseButton.addEventListener("triggered",onPauseClicked);
         playerSprite.addChild(pauseButton);
         pauseButton.visible = false;
         slider = new Slider();
         slider.width = app.config.stageWidth * 0.5;
         slider.x = pauseButton.width + pauseButton.x + 20 * app.config.stageScaleY;
         slider.y = 25 * app.config.stageScaleY;
         slider.minimum = 0;
         slider.maximum = 100;
         slider.value = 0;
         slider.touchable = false;
         slider.direction = "horizontal";
         slider.trackLayoutMode = "single";
         slider.trackInteractionMode = "toValue";
         slider.thumbFactory = function():Button
         {
            var button:Button = new Button();
            var skin:ImageSkin = new ImageSkin(app.assets.getTexture("mediaplayer_slider_btn"));
            skin.scale9Grid = new Rectangle(2,3,1,6);
            button.defaultSkin = skin;
            return button;
         };
         slider.minimumTrackFactory = function():Button
         {
            var track:Button = new Button();
            var skin:ImageSkin = new ImageSkin(app.assets.getTexture("mediaplayer_slider_line"));
            skin.scale9Grid = new Rectangle(2,3,1,6);
            track.defaultSkin = skin;
            return track;
         };
         playerSprite.addChild(slider);
         slider.validate();
         timecurrent_label = new Label();
         timecurrent_label.x = slider.x;
         timecurrent_label.y = slider.y + slider.height + 5 * app.config.stageScaleY;
         timecurrent_label.text = "00:00";
         timecurrent_label.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",24 * app.config.stageScaleY,8618885,"left",2);
         timecurrent_label.textRendererProperties.wordWrap = false;
         timecurrent_label.alignPivot("left","top");
         playerSprite.addChild(timecurrent_label);
         timecurrent_label.validate();
         timemax_label = new Label();
         timemax_label.text = "00:00";
         timemax_label.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",24 * app.config.stageScaleY,8618885,"left",2);
         timemax_label.textRendererProperties.wordWrap = false;
         timemax_label.alignPivot("left","top");
         playerSprite.addChild(timemax_label);
         timemax_label.validate();
         timemax_label.alignPivot("right","top");
         timemax_label.x = slider.x + slider.width;
         timemax_label.y = slider.y + slider.height + 5 * app.config.stageScaleY;
         setBubbleText();
         this.filename = this.node.nodePayload.filename;
         this.language = app.settingsModel.getLangugeString();
         if(app.backgroundloadsModel.isFileInBackgroundload(filename + ".mp3",language) && !app.backgroundloadsModel.isFileLoaded(filename + ".mp3",language))
         {
            prepareBackgroundload();
         }
         else
         {
            prepareFile();
         }
      }
      
      protected function prepareBackgroundload() : void
      {
         app.log("ChatAudioplayer-Overlay. prepareBackgroundload");
         playerSprite.visible = false;
         bgloadSprite = new Sprite();
         bubbleSprite.addChild(bgloadSprite);
         bgloader = new BgloadInline([filename + ".mp3"],bubbleSprite.width - 40 * app.config.stageScaleY,language,onBgloadFinished);
         bgloadSprite.addChild(bgloader);
         bgloadSprite.alignPivot("center","top");
         bgloadSprite.x = bubbleSprite.width * 0.5;
         bgloadSprite.y = bubbleSprite.height * 0.5;
         bgloader.startBgload();
      }
      
      protected function onBgloadFinished(success:Boolean = true) : void
      {
         app.log("ChatAudioplayer-Overlay. onBgloadFinished [" + success + "]");
         bgloadSprite.visible = false;
         bgloader = null;
         prepareFile();
      }
      
      protected function prepareFile() : void
      {
         var filenameOrig:String;
         var fileToFetch:File;
         app.log("ChatAudioplayer-Overlay. prepareFile");
         if(bgloadSprite != null)
         {
            bgloadSprite.visible = false;
         }
         filenameOrig = this.filename;
         fileToFetch = null;
         app.log("AudioPlayer-Overlay. prepareFile. filenameOrig " + filenameOrig);
         if(language != "de")
         {
            this.filename = this.filename + "_" + language;
            this.soundObject = app.assets.getSound(this.filename);
            if(this.soundObject == null)
            {
               app.log("AudioPlayer-Overlay. Fetching. #1  assets/sound/" + language + "/" + this.filename + ".mp3");
               fileToFetch = File.applicationStorageDirectory.resolvePath("assets/sound/" + language + "/" + this.filename + ".mp3");
               if(fileToFetch == null || !fileToFetch.exists)
               {
                  app.log("AudioPlayer-Overlay. Fetching. #1. NOT FOUND");
               }
            }
         }
         if(language == "de" || this.soundObject == null && (fileToFetch == null || !fileToFetch.exists))
         {
            this.filename = filenameOrig;
            this.soundObject = app.assets.getSound(this.filename);
            if(this.soundObject == null)
            {
               fileToFetch = File.applicationStorageDirectory.resolvePath("assets/sound/" + this.filename + ".mp3");
            }
         }
         if(this.soundObject == null && fileToFetch != null && Boolean(fileToFetch.exists))
         {
            app.log("AudioPlayer file found " + fileToFetch.nativePath);
            app.assets.enqueue(fileToFetch);
            app.assets.loadQueue((function():*
            {
               var onComplete:Function;
               return onComplete = function():void
               {
                  try
                  {
                     initSound();
                  }
                  catch(e:Error)
                  {
                     app.log("AudioPlayer load err " + e);
                  }
               };
            })());
         }
         else
         {
            app.log("AudioPlayer file not found");
            this.initSound();
         }
      }
      
      private function setAvatar() : void
      {
         if(this.chatType == null || this.chatTypeChapter.is_groupchat != "1" || !this.showArrow)
         {
            return;
         }
         if(avatar && this.contains(avatar))
         {
            this.removeChild(avatar);
         }
         avatar = new ChatEntryAvatar(this.chatType,this.chatTypeChapter);
         avatar.x = 0;
         avatar.y = 0;
         addChild(avatar);
      }
      
      private function initSound() : void
      {
         app.log("AudioPlayer initSound");
         this.soundObject = app.assets.getSound(this.filename);
         if(this.soundObject == null)
         {
            app.log("AudioPlayer initSound soundObject is null");
            return;
         }
         this.soundLength = Math.round(this.soundObject.length / this.soundObject.bytesLoaded * this.soundObject.bytesTotal / 1000);
         this.setMaxLength();
         playSound();
         this.hide();
         playerSprite.visible = true;
      }
      
      private function onSliderInteractionBeginn(evt:starling.events.Event) : void
      {
         if(this.soundChannel == null || pauseButton.visible == false)
         {
            return;
         }
         removeEventListener("enterFrame",onUpdateTimes);
         this.soundChannel.stop();
         this.soundChannel.removeEventListener("soundComplete",onSoundComplete);
      }
      
      private function onSliderInteractionEnd(evt:starling.events.Event) : void
      {
         if(this.soundChannel == null || pauseButton.visible == false)
         {
            return;
         }
         this.soundPausePosition = this.soundObject.length * (slider.value / 100);
         this.onPlayClicked();
      }
      
      private function onSliderChanged(evt:starling.events.Event) : void
      {
      }
      
      private function onPlayClicked(evt:starling.events.Event = null) : void
      {
         if(this.soundObject == null)
         {
            return;
         }
         if(this.soundTransform == null)
         {
            this.soundTransform = new SoundTransform();
            this.soundTransform.volume = 1;
         }
         if(this.soundChannel == null)
         {
            app.log("AudioPlayer onPlayClicked #1");
            this.soundChannel = this.soundObject.play(0,0,this.soundTransform);
            this.soundChannel.addEventListener("soundComplete",onSoundComplete);
         }
         else
         {
            app.log("AudioPlayer onPlayClicked #2");
            this.soundChannel = this.soundObject.play(this.soundPausePosition,0,this.soundTransform);
            this.soundChannel.addEventListener("soundComplete",onSoundComplete);
         }
         addEventListener("enterFrame",onUpdateTimes);
         this.showPauseButton();
      }
      
      private function onUpdateTimes(e:EnterFrameEvent) : void
      {
         if(this.soundChannel == null || this.soundObject == null)
         {
            return;
         }
         var minutes:Number = Math.round(this.soundChannel.position / 1000 / 60);
         var seconds:Number = Math.round(this.soundChannel.position / 1000 - minutes * 60);
         var newText:String = "";
         if(minutes < 10)
         {
            newText += "0";
         }
         newText += minutes + ":";
         if(seconds < 10)
         {
            newText += "0";
         }
         newText += seconds;
         timecurrent_label.text = newText;
         slider.value = Math.round(this.soundChannel.position / this.soundObject.length * 100);
      }
      
      private function onSoundComplete(evt:flash.events.Event) : void
      {
         this.soundPausePosition = 0;
         this.showPlayButton();
         removeEventListener("enterFrame",onUpdateTimes);
      }
      
      private function onPauseClicked(evt:starling.events.Event) : void
      {
         removeEventListener("enterFrame",onUpdateTimes);
         if(this.soundChannel != null)
         {
            this.soundChannel.removeEventListener("soundComplete",onSoundComplete);
            this.soundPausePosition = this.soundChannel.position;
            this.soundChannel.stop();
         }
         this.showPlayButton();
      }
      
      private function setMaxLength() : void
      {
         var minutes:Number = Math.round(this.soundLength / 60);
         var seconds:Number = Math.round(this.soundLength - minutes * 60);
         var newText:String = "";
         if(minutes < 10)
         {
            newText += "0";
         }
         newText += minutes + ":";
         if(seconds < 10)
         {
            newText += "0";
         }
         newText += seconds;
         this.timemax_label.text = newText;
      }
      
      private function showPlayButton() : void
      {
         slider.touchable = false;
         slider.removeEventListener("beginInteraction",onSliderInteractionBeginn);
         slider.removeEventListener("endInteraction",onSliderInteractionEnd);
         slider.removeEventListener("change",onSliderChanged);
         if(playButton.visible == false)
         {
            TweenMax.killTweensOf(playButton);
            TweenMax.killTweensOf(pauseButton);
            playButton.alpha = 0;
            playButton.visible = true;
            TweenMax.to(pauseButton,0.3,{
               "alpha":0,
               "onComplete":function():void
               {
                  pauseButton.visible = false;
               }
            });
            TweenMax.to(playButton,0.3,{"alpha":1});
         }
      }
      
      private function showPauseButton() : void
      {
         slider.touchable = true;
         slider.addEventListener("beginInteraction",onSliderInteractionBeginn);
         slider.addEventListener("endInteraction",onSliderInteractionEnd);
         slider.addEventListener("change",onSliderChanged);
         if(pauseButton.visible == false)
         {
            TweenMax.killTweensOf(playButton);
            TweenMax.killTweensOf(pauseButton);
            pauseButton.alpha = 0;
            pauseButton.visible = true;
            TweenMax.to(playButton,0.3,{
               "alpha":0,
               "onComplete":function():void
               {
                  playButton.visible = false;
               }
            });
            TweenMax.to(pauseButton,0.3,{"alpha":1});
         }
      }
      
      private function playSound() : void
      {
         if(sound)
         {
            app.playSound("message_annie");
         }
      }
      
      public function setBubbleText() : void
      {
         bubble.height = playerSprite.y + playerSprite.height + 40 * app.config.stageScaleY;
         bubble.width = playerSprite.x + playerSprite.width + 35 * app.config.stageScaleY;
      }
      
      public function show() : void
      {
         var delay:Number = NaN;
         this.status = "listEntryIsVisible";
         if(this.initialized)
         {
            delay = 0;
         }
         else
         {
            delay = 0;
         }
         if(delay > 0)
         {
            if(this.transitionTween != null)
            {
               this.transitionTween.kill();
            }
            this.alpha = 0;
            this.transitionTween = TweenLite.to(this,delay,{"alpha":1});
         }
         else
         {
            this.alpha = 1;
         }
         if(!this.initialized)
         {
            if(this.sound && !app.settingsModel.isSkipDelayActive())
            {
               TweenMax.fromTo(bubbleSprite,0.6,{"y":150 * app.config.stageScaleY},{
                  "delay":0,
                  "y":0
               });
            }
            this.initialized = true;
         }
         this.visible = true;
      }
      
      public function hide() : void
      {
         this.status = "listEntryIsHidden";
         if(this.initialized)
         {
            if(false)
            {
               if(this.transitionTween != null)
               {
                  this.transitionTween.kill();
               }
               this.transitionTween = TweenLite.to(this,0,{
                  "alpha":0,
                  "onComplete":hideFinished
               });
            }
            else
            {
               this.alpha = 0;
               this.hideFinished();
            }
         }
         else
         {
            this.hideFinished();
         }
      }
      
      private function hideFinished() : void
      {
         this.visible = false;
      }
      
      public function get status() : String
      {
         return this._status;
      }
      
      public function set status(value:String) : void
      {
         this._status = value;
      }
      
      private function onRemovedFromStage(event:starling.events.Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         removeEventListener("enterFrame",onUpdateTimes);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
      
      public function get inactiveEntry() : Boolean
      {
         return false;
      }
      
      public function set inactiveEntry(value:Boolean) : void
      {
      }
      
      public function updateTime(day:int) : void
      {
      }
      
      public function refreshContent() : void
      {
      }
   }
}

