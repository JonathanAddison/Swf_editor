package de.sponsorads.thesign.view.components
{
   import com.greensock.TweenLite;
   import com.greensock.TweenMax;
   import de.sponsorads.thesign.view.MainView;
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
   
   public class ChatAudioPlayer extends MainView
   {
      
      private const FILE_EXT:String = ".mp3";
      
      private var node:Object;
      
      private var trans:Image;
      
      private var closeBtn:Button;
      
      private var bubbleSprite:Sprite;
      
      private var bubble:Image;
      
      private var playerSprite:Sprite;
      
      private var playButton:Button;
      
      private var pauseButton:Button;
      
      private var slider:Slider;
      
      private var timecurrent_label:Label;
      
      private var timemax_label:Label;
      
      private var filename:String;
      
      private var language:String;
      
      private var bgloadSprite:Sprite;
      
      private var bgloader:BgloadInline;
      
      private var soundObject:Sound;
      
      private var soundChannel:SoundChannel;
      
      private var soundTransform:SoundTransform;
      
      private var soundLength:Number;
      
      private var soundPausePosition:Number = 0;
      
      public function ChatAudioPlayer()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:starling.events.Event) : void
      {
         var event:starling.events.Event = param1;
         this.removeEventListener("addedToStage",onAddedToStage);
         trans = app.assets.getTextureAsImage("trans");
         trans.width = app.config.stageWidth;
         trans.height = app.config.stageHeight;
         trans.x = 0;
         trans.y = 0;
         trans.alpha = 0.95;
         this.addChild(trans);
         bubbleSprite = new Sprite();
         bubbleSprite.x = 0;
         bubbleSprite.y = 0;
         addChild(bubbleSprite);
         bubble = app.assets.getTextureAsImage("message_bg");
         bubble.width = app.config.stageWidth * 0.85;
         bubble.height = 134;
         bubble.x = 0;
         bubble.y = 0;
         bubble.scale9Grid = new Rectangle(25,25,25,25);
         bubble.alignPivot("left","top");
         bubbleSprite.addChild(bubble);
         playerSprite = new Sprite();
         playerSprite.x = 0;
         playerSprite.y = 0;
         addChild(playerSprite);
         playerSprite.visible = false;
         playButton = new Button();
         playButton.width = 38 * app.config.stageScaleY;
         playButton.height = 40 * app.config.stageScaleY;
         playButton.x = 10 * app.config.stageScaleY;
         playButton.y = 25 * app.config.stageScaleY;
         playButton.name = "play";
         playButton.defaultSkin = app.assets.getTextureAsImage("mediaplayer_play");
         playButton.addEventListener("triggered",onPlayClicked);
         playerSprite.addChild(playButton);
         pauseButton = new Button();
         pauseButton.width = 38 * app.config.stageScaleY;
         pauseButton.height = 40 * app.config.stageScaleY;
         pauseButton.x = 10 * app.config.stageScaleY;
         pauseButton.y = 25 * app.config.stageScaleY;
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
            var _loc1_:Button = new Button();
            var _loc2_:ImageSkin = new ImageSkin(app.assets.getTexture("mediaplayer_slider_btn"));
            _loc2_.scale9Grid = new Rectangle(2,3,1,6);
            _loc1_.defaultSkin = _loc2_;
            return _loc1_;
         };
         slider.minimumTrackFactory = function():Button
         {
            var _loc2_:Button = new Button();
            var _loc1_:ImageSkin = new ImageSkin(app.assets.getTexture("mediaplayer_slider_line"));
            _loc1_.scale9Grid = new Rectangle(2,3,1,6);
            _loc2_.defaultSkin = _loc1_;
            return _loc2_;
         };
         playerSprite.addChild(slider);
         slider.validate();
         timecurrent_label = new Label();
         timecurrent_label.x = slider.x;
         timecurrent_label.y = pauseButton.y + pauseButton.height + 9 * app.config.stageScaleY;
         timecurrent_label.text = "00:00";
         timecurrent_label.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",24 * app.config.stageScaleY,16777215,"left",2);
         timecurrent_label.textRendererProperties.wordWrap = true;
         timecurrent_label.alignPivot("left","top");
         playerSprite.addChild(timecurrent_label);
         timecurrent_label.validate();
         timemax_label = new Label();
         timemax_label.text = "00:00";
         timemax_label.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",24 * app.config.stageScaleY,16777215,"left",2);
         timemax_label.textRendererProperties.wordWrap = true;
         timemax_label.alignPivot("left","top");
         playerSprite.addChild(timemax_label);
         timemax_label.validate();
         timemax_label.alignPivot("right","top");
         timemax_label.x = slider.x + slider.width;
         timemax_label.y = pauseButton.y + pauseButton.height + 9 * app.config.stageScaleY;
         playerSprite.alignPivot("center","center");
         playerSprite.x = app.config.stageWidth * 0.5;
         playerSprite.y = app.config.stageHeight * 0.4;
         closeBtn = new Button();
         closeBtn.width = 31 * app.config.stageScaleY;
         closeBtn.height = 36 * app.config.stageScaleY;
         closeBtn.defaultSkin = app.assets.getTextureAsImage("btn_close");
         closeBtn.addEventListener("triggered",hide);
         addChild(closeBtn);
         closeBtn.alignPivot("right","top");
         closeBtn.x = app.config.stageWidth - 35 * app.config.stageScaleY;
         closeBtn.y = 35 * app.config.stageScaleY;
      }
      
      private function loadSound() : void
      {
         this.filename = this.node.nodePayload.filename;
         this.language = app.settingsModel.getLangugeString();
         if(app.backgroundloadsModel.isFileInBackgroundload(filename + ".mp3",language) && !app.backgroundloadsModel.isFileLoaded(filename + ".mp3",language))
         {
            prepareBackgroundload();
         }
         else
         {
            loadSoundFinish();
         }
      }
      
      private function prepareBackgroundload() : void
      {
         app.log("ChatAudioplayer. prepareBackgroundload");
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
      
      private function onBgloadFinished(param1:Boolean = true) : void
      {
         app.log("ChatAudioplayer. onBgloadFinished");
         bgloadSprite.visible = false;
         bgloader = null;
         loadSoundFinish();
      }
      
      private function loadSoundFinish() : void
      {
         var filenameOrig:String = this.filename;
         var fileToFetch:File = null;
         if(language != "de")
         {
            this.filename = this.filename + "_" + language;
            this.soundObject = app.assets.getSound(this.filename);
            if(this.soundObject == null)
            {
               fileToFetch = File.applicationStorageDirectory.resolvePath("assets/sound/" + language + "/" + this.filename + ".mp3");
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
                  }
               };
            })());
         }
         else
         {
            this.initSound();
         }
      }
      
      private function initSound() : void
      {
         this.soundObject = app.assets.getSound(this.filename);
         if(this.soundObject == null)
         {
            app.backgroundloadsModel.resetFile(filename);
            return;
         }
         this.soundLength = Math.round(this.soundObject.length / this.soundObject.bytesLoaded * this.soundObject.bytesTotal / 1000);
         this.setMaxLength();
         setBubbleText();
         playerSprite.visible = true;
      }
      
      public function setBubbleText() : void
      {
         bubble.height = playerSprite.height + 25 * app.config.stageScaleY;
         bubble.width = playerSprite.width + 35 * app.config.stageScaleY;
         bubbleSprite.alignPivot("center","center");
         bubbleSprite.x = playerSprite.x;
         bubbleSprite.y = playerSprite.y - 5 * app.config.stageScaleOriginalY;
      }
      
      private function onSliderInteractionBeginn(param1:starling.events.Event) : void
      {
         if(this.soundChannel == null || pauseButton.visible == false)
         {
            return;
         }
         removeEventListener("enterFrame",onUpdateTimes);
         this.soundChannel.stop();
         this.soundChannel.removeEventListener("soundComplete",onSoundComplete);
      }
      
      private function onSliderInteractionEnd(param1:starling.events.Event) : void
      {
         if(this.soundChannel == null || pauseButton.visible == false)
         {
            return;
         }
         this.soundPausePosition = this.soundObject.length * (slider.value / 100);
         this.onPlayClicked();
      }
      
      private function onSliderChanged(param1:starling.events.Event) : void
      {
      }
      
      private function onPlayClicked(param1:starling.events.Event = null) : void
      {
         if(this.soundObject == null)
         {
            return;
         }
         if(this.soundChannel == null)
         {
            this.soundTransform = new SoundTransform();
            this.soundTransform.volume = 1;
            this.soundChannel = this.soundObject.play(0,0,this.soundTransform);
            this.soundChannel.addEventListener("soundComplete",onSoundComplete);
         }
         else
         {
            this.soundChannel = this.soundObject.play(this.soundPausePosition,0,this.soundTransform);
            this.soundChannel.addEventListener("soundComplete",onSoundComplete);
         }
         addEventListener("enterFrame",onUpdateTimes);
         this.showPauseButton();
      }
      
      private function onUpdateTimes(param1:EnterFrameEvent) : void
      {
         if(this.soundChannel == null || this.soundObject == null)
         {
            return;
         }
         var _loc3_:Number = Math.round(this.soundChannel.position / 1000 / 60);
         var _loc2_:Number = Math.round(this.soundChannel.position / 1000 - _loc3_ * 60);
         var _loc4_:String = "";
         if(_loc3_ < 10)
         {
            _loc4_ += "0";
         }
         _loc4_ += _loc3_ + ":";
         if(_loc2_ < 10)
         {
            _loc4_ += "0";
         }
         _loc4_ += _loc2_;
         timecurrent_label.text = _loc4_;
         slider.value = Math.round(this.soundChannel.position / this.soundObject.length * 100);
      }
      
      private function onSoundComplete(param1:flash.events.Event) : void
      {
         this.soundPausePosition = 0;
         this.showPlayButton();
         removeEventListener("enterFrame",onUpdateTimes);
         this.hide();
      }
      
      private function onPauseClicked(param1:starling.events.Event = null) : void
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
         var _loc2_:Number = Math.round(this.soundLength / 60);
         var _loc1_:Number = Math.round(this.soundLength - _loc2_ * 60);
         var _loc3_:String = "";
         if(_loc2_ < 10)
         {
            _loc3_ += "0";
         }
         _loc3_ += _loc2_ + ":";
         if(_loc1_ < 10)
         {
            _loc3_ += "0";
         }
         _loc3_ += _loc1_;
         this.timemax_label.text = _loc3_;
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
      
      public function setNode(param1:Object) : void
      {
         soundObject = null;
         soundChannel = null;
         soundTransform = null;
         soundLength = 0;
         soundPausePosition = 0;
         timecurrent_label.text = "00:00";
         timemax_label.text = "00:00";
         slider.value = 0;
         this.node = param1;
         this.filename = this.node["nodePayload"]["filename"];
         this.loadSound();
      }
      
      public function show() : void
      {
         this.alpha = 0;
         this.visible = true;
         TweenLite.to(this,0.4,{
            "alpha":1,
            "onComplete":showFinished
         });
      }
      
      private function showFinished() : void
      {
         this.onPlayClicked();
      }
      
      public function hide(param1:starling.events.Event = null) : void
      {
         onPauseClicked();
         TweenLite.to(this,0.4,{
            "delay":0,
            "alpha":0,
            "onComplete":hideFinished
         });
      }
      
      private function hideFinished() : void
      {
         this.dispatchEventWith("phonecallIsFinished",false,{"node":this.node});
         this.visible = false;
      }
      
      private function onRemovedFromStage(param1:starling.events.Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

