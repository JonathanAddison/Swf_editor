package de.sponsorads.thesign.view.components.chat.entries
{
   import com.greensock.TweenLite;
   import com.greensock.TweenMax;
   import com.greensock.easing.Sine;
   import de.sponsorads.thesign.view.components.BgloadInline;
   import de.sponsorads.thesign.view.components.Loading;
   import de.sponsorads.thesign.view.components.chat.FileContainer;
   import feathers.controls.Button;
   import feathers.controls.Label;
   import feathers.controls.ScrollContainer;
   import feathers.text.BitmapFontTextFormat;
   import flash.filesystem.File;
   import flash.geom.Rectangle;
   import flash.net.URLRequest;
   import flash.net.navigateToURL;
   import flash.utils.setTimeout;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   import starling.filters.RadialBlurFilter;
   
   public class Picture extends ChatEntry implements IChatEntry
   {
      
      public static const EVENT_PICTUREREADY:String = "pictureIsReady";
      
      public static const EVENT_PICTURECLOSED:String = "pictureWasClosed";
      
      public static const CLICK_FINGER_DELAY:Number = 10;
      
      private var _status:String;
      
      private var _inactiveEntry:Boolean = false;
      
      private var initialized:Boolean = false;
      
      private var transitionTween:TweenLite;
      
      private var language:String;
      
      private var filename:String;
      
      private var filename_preview:String;
      
      private var chatKind:Object;
      
      private var chatType:Object;
      
      private var chatTypeChapter:Object;
      
      private var sound:Boolean;
      
      private var showArrow:Boolean;
      
      private var bubbleSprite:Sprite;
      
      private var timeSprite:Sprite;
      
      private var avatar:ChatEntryAvatar;
      
      private var bubble_arrow:Image;
      
      private var bubble:Image;
      
      private var name_label:Label;
      
      private var pictureContent:ScrollContainer;
      
      private var fileContainer:FileContainer;
      
      private var picture:Image;
      
      private var btn_show:Button;
      
      public var starIcon:Image;
      
      private var bgloadSprite:Sprite;
      
      private var bgloader:BgloadInline;
      
      public var clickFinger:Image;
      
      private var time_label:Label;
      
      private var pictureFilter:RadialBlurFilter;
      
      private var loading:Loading;
      
      private var isPicture:Boolean = true;
      
      public var current_pct:int = 0;
      
      public var current_blur:int = 10;
      
      private var posX:Number;
      
      private var appearDelay:Boolean;
      
      public function Picture(node:Object, sound:Boolean = true, showArrow:Boolean = true, gap:Number = 0)
      {
         super();
         this._type = "picture";
         language = app.settingsModel.getLangugeString();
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
         this.chatKind = app.chatKindsModel.getKindById(Number(app.settingsModel.getSetting("current_chatkind")));
         this.sound = sound;
         this.showArrow = showArrow;
         this._gap = gap;
         this.initialized = !this.sound;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         var name_label_color:int = 0;
         this.removeEventListener("addedToStage",onAddedToStage);
         app.log("ChatPicture (" + this.node.id + ") addToStage " + this.node.nodePayload.filename);
         this.setAvatar();
         bubbleSprite = new Sprite();
         bubbleSprite.x = 0;
         bubbleSprite.y = 0;
         addChild(bubbleSprite);
         if(node.nodePayload.side == null || node.nodePayload.side == "left")
         {
            bubble_arrow = app.assets.getTextureAsImage("bubble_arrow");
            bubble_arrow.x = 11;
         }
         else
         {
            bubble_arrow = app.assets.getTextureAsImage("bubble_arrow_right");
            bubble_arrow.x = app.config.stageWidth - 11;
            bubble_arrow.alignPivot("right","top");
         }
         bubble_arrow.width = 24 * app.config.stageScaleY;
         bubble_arrow.height = 20 * app.config.stageScaleY;
         bubble_arrow.y = 15;
         bubbleSprite.addChild(bubble_arrow);
         if(!this.showArrow)
         {
            bubble_arrow.visible = false;
         }
         if(node.nodePayload.side == null || node.nodePayload.side == "left")
         {
            bubble = app.assets.getTextureAsImage("message_bg");
            bubble.alignPivot("left","top");
            bubble.x = bubble_arrow.width + 7;
         }
         else
         {
            bubble = app.assets.getTextureAsImage("message_right_bg");
            bubble.alignPivot("right","top");
            bubble.x = bubble_arrow.x - bubble_arrow.width + 7;
         }
         bubble.y = 0;
         bubble.scale9Grid = new Rectangle(15,15,15,15);
         bubbleSprite.addChild(bubble);
         if(node.nodePayload.side == null || node.nodePayload.side == "left")
         {
            if(this.chatType != null && this.chatTypeChapter.is_groupchat == "1")
            {
               name_label_color = 12570728;
               if(chatType.color_groupchat != null && chatType.color_groupchat != "null" && chatType.color_groupchat != "")
               {
                  name_label_color = int(uint(chatType.color_groupchat));
               }
               name_label = new Label();
               name_label.x = bubble.x + 25 * app.config.stageScaleX;
               name_label.y = bubble.y + 5;
               name_label.text = app.langModel.getLang(this.chatType.name);
               name_label.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",26 * app.config.stageScaleY,name_label_color,"left",2);
               name_label.textRendererProperties.wordWrap = true;
               name_label.alignPivot("left","top");
               bubbleSprite.addChild(name_label);
               name_label.validate();
            }
         }
         timeSprite = new Sprite();
         bubbleSprite.addChild(timeSprite);
         time_label = new Label();
         time_label.x = 0;
         time_label.y = 2;
         time_label.text = app.nodesModel.getChatEntryTime(this.node,int(app.settingsModel.getSetting("current_day")));
         time_label.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",14 * app.config.stageScaleY,8618885,"left");
         time_label.textRendererProperties.wordWrap = false;
         timeSprite.addChild(time_label);
         time_label.alignPivot("right","top");
         time_label.validate();
         if(node.nodePayload.side != null && node.nodePayload.side != "left")
         {
            bubbleSprite.x = 0;
         }
         else if(this.chatType != null && this.chatTypeChapter.is_groupchat == "1")
         {
            bubbleSprite.x = 90 * app.config.stageScaleY;
         }
         else
         {
            bubbleSprite.x = 0;
         }
         setupPreview();
         app.addEventListener("premiumAvailable",checkPremium);
         time_label.alpha = 0;
         bubbleSprite.alpha = 0;
         setTimeout(show,1);
      }
      
      private function setupClickfinger() : void
      {
         if(clickFinger == null)
         {
            clickFinger = app.assets.getTextureAsImage("click_finger");
            clickFinger.width = 100 * app.config.stageScaleY;
            clickFinger.height = 140 * app.config.stageScaleY;
            bubbleSprite.addChild(clickFinger);
            clickFinger.alignPivot("center","top");
            clickFinger.x = (bubble.x + bubble.width) * 0.5;
            clickFinger.y = (bubble.y + bubble.height) * 0.5 - this.gap * app.config.stageScaleY;
            clickFinger.touchable = false;
            clickFinger.visible = false;
         }
      }
      
      private function showClickfinger(delay:Number = 0) : void
      {
         setupClickfinger();
         if(clickFinger == null)
         {
            return;
         }
         TweenMax.killTweensOf(clickFinger);
         TweenMax.to(clickFinger,0,{
            "delay":delay,
            "onComplete":showClickfingerFinish
         });
      }
      
      private function showClickfingerFinish() : void
      {
         if(clickFinger == null)
         {
            return;
         }
         TweenMax.killTweensOf(clickFinger);
         clickFinger.visible = true;
         TweenMax.to(clickFinger,0.4,{"alpha":1});
         TweenMax.fromTo(clickFinger,1,{
            "scaleX":clickFinger.scaleX + 0.3,
            "scaleY":clickFinger.scaleY + 0.3
         },{
            "scaleX":clickFinger.scaleX,
            "scaleY":clickFinger.scaleY,
            "ease":Sine.easeOut
         });
         TweenMax.to(clickFinger,0.6,{
            "delay":2.5,
            "alpha":0,
            "onComplete":showClickfinger,
            "onCompleteParams":[2]
         });
      }
      
      private function hideClickfinger() : void
      {
         if(clickFinger == null)
         {
            return;
         }
         TweenMax.killTweensOf(clickFinger);
         TweenMax.to(clickFinger,0.2,{"alpha":0});
      }
      
      private function checkPremium(evt:Event) : void
      {
         app.log("Picture checkPremium");
         if(fileContainer != null)
         {
            fileContainer.setPremium();
         }
         if(picture)
         {
            picture.filter = null;
         }
      }
      
      private function onPreviewLoaded(options:Object = null) : void
      {
         var premium_active:int = int(app.settingsModel.getSetting("premium_media"));
         var premium:Boolean = app.settingsModel.hasPremium();
         if(premium_active == 1 && (!premium && node.nodePayload.premium == 1))
         {
            this.setPct(100);
         }
         else if(this.node.status == "finished" || this.node.status == "start" || !isPicture)
         {
            this.setPct(100);
         }
         else if(node.nodePayload.delay_writing != null && node.nodePayload.delay_writing > 0)
         {
            this.loading.startLoading("white");
            this.setPct(100,app.settingsModel.isSkipDelayActive() ? 0.1 : node.nodePayload.delay_writing);
         }
         else
         {
            this.setPct(100);
         }
         timeSprite.x = bubble.x + bubble.width - timeSprite.width - 20;
         timeSprite.y = bubble.y + bubble.height - 20;
         if(this.sound)
         {
            app.playSound("message_annie");
         }
      }
      
      private function setAvatar() : void
      {
         if(node.nodePayload.side != null && node.nodePayload.side != "left")
         {
            return;
         }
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
      
      private function setupPreview() : void
      {
         var type:String = null;
         app.log("Picture (" + this.node.id + "). setupPreview");
         if(node.clicks > 0 && node.nodePayload.filename_clicked != null && node.nodePayload.filename_clicked != "null" && node.nodePayload.filename_clicked != "")
         {
            type = node.nodePayload.type_clicked;
            if(node.nodePayload.filename_clicked_preview != null && node.nodePayload.filename_clicked_preview != "null" && node.nodePayload.filename_clicked_preview != "")
            {
               filename = node.nodePayload.filename_clicked_preview;
            }
            else
            {
               filename = node.nodePayload.filename_preview;
            }
         }
         else
         {
            type = node.nodePayload.type;
            filename = node.nodePayload.filename_preview;
         }
         if(filename == null || filename == "")
         {
            filename = node.nodePayload.filename;
         }
         removePreviews();
         if(type == "sticker" || type == "picture" || type == "video" && filename != null && filename != "")
         {
            if(app.backgroundloadsModel.isFileInBackgroundload(filename + ".png",language) && !app.backgroundloadsModel.isFileLoaded(filename + ".png",language))
            {
               prepareBackgroundload();
            }
            else if(app.backgroundloadsModel.isFileInBackgroundload(filename + ".jpg",language) && !app.backgroundloadsModel.isFileLoaded(filename + ".jpg",language))
            {
               prepareBackgroundload();
            }
            else
            {
               setupAsPicture();
            }
         }
         else
         {
            isPicture = false;
            setupAsFile();
         }
      }
      
      private function prepareBackgroundload() : void
      {
         app.log("Picture (" + this.node.id + "). prepareBackgroundload");
         bubble.width = 271 * app.config.stageScaleX;
         bubble.height = 271 * app.config.stageScaleY;
         bgloadSprite = new Sprite();
         bubbleSprite.addChild(bgloadSprite);
         bgloader = new BgloadInline([filename + ".png",filename + ".jpg"],60 * app.config.stageScaleX,language,onBgloadFinished);
         bgloadSprite.addChild(bgloader);
         bgloadSprite.alignPivot("center","top");
         bgloadSprite.x = bubbleSprite.width * 0.5;
         bgloadSprite.y = bubbleSprite.height * 0.5;
         bgloader.startBgload();
      }
      
      private function onBgloadFinished(success:Boolean = true) : void
      {
         bgloadSprite.visible = false;
         bgloader = null;
         setupAsPicture();
      }
      
      private function removePreviews() : void
      {
         if(pictureContent != null)
         {
            pictureContent.removeRawChild(picture);
            picture = null;
            bubbleSprite.removeChild(pictureContent);
            pictureContent = null;
         }
         if(fileContainer != null)
         {
            bubbleSprite.removeChild(fileContainer);
            fileContainer = null;
         }
      }
      
      private function setupAsPicture() : void
      {
         var type:String;
         var isMissing:Boolean;
         var filenameOrig:String;
         var filePngLocal:File;
         var fileJpgLocal:File;
         var filePng:File;
         var fileJpg:File;
         app.log("Picture (" + this.node.id + "). setupAsPicture");
         if(bgloadSprite != null)
         {
            bgloadSprite.visible = false;
         }
         if(node.clicks > 0 && node.nodePayload.filename_clicked != null && node.nodePayload.filename_clicked != "null" && node.nodePayload.filename_clicked != "")
         {
            if(node.nodePayload.filename_clicked_preview != null && node.nodePayload.filename_clicked_preview != "null" && node.nodePayload.filename_clicked_preview != "")
            {
               filename_preview = node.nodePayload.filename_clicked_preview;
            }
            else
            {
               filename_preview = node.nodePayload.filename_preview;
            }
            filename = node.nodePayload.filename_clicked;
            type = node.nodePayload.type_clicked;
         }
         else
         {
            filename_preview = node.nodePayload.filename_preview;
            filename = node.nodePayload.filename;
            type = node.nodePayload.type;
         }
         pictureContent = new ScrollContainer();
         pictureContent.verticalScrollPolicy = "off";
         pictureContent.horizontalScrollPolicy = "off";
         bubbleSprite.addChild(pictureContent);
         isMissing = false;
         if(filename_preview != null && filename_preview != "")
         {
            filename = filename_preview;
         }
         if(this.language != "de" && app.assets.checkStandaloneTextureName(filename + "_" + this.language))
         {
            app.log("setupAsPicture != de && getTexture found");
            filename = filename + "_" + this.language;
         }
         app.log("setupAsPicture filename " + filename + " ; " + this.language);
         if(app.ablauftestActive())
         {
            if(app.assets.checkStandaloneTextureName(filename) == false)
            {
               app.dispatchAblauftestUpdate({
                  "kind":"log",
                  "message":"Picture is missing: " + filename
               });
               isMissing = true;
            }
         }
         else if(app.assets.checkStandaloneTextureName(filename) == false)
         {
            app.log("Picture is missing: " + filename);
            isMissing = true;
         }
         if(!isMissing && app.assets.checkStandaloneTextureName(filename) === true)
         {
            setupAsPictureFinish();
            return;
         }
         filePngLocal = null;
         fileJpgLocal = null;
         filePng = null;
         fileJpg = null;
         app.log("Picture. Load missing. Language: " + language + ". filename: " + filename);
         filenameOrig = filename;
         if(language != "de")
         {
            filename = filename + "_" + language;
            filePng = File.applicationStorageDirectory.resolvePath("assets/picture/" + language + "/" + filename + ".png");
            fileJpg = File.applicationStorageDirectory.resolvePath("assets/picture/" + language + "/" + filename + ".jpg");
            filePngLocal = File.applicationDirectory.resolvePath("assets/picture/" + language + "/" + filename + ".png");
            fileJpgLocal = File.applicationDirectory.resolvePath("assets/picture/" + language + "/" + filename + ".jpg");
         }
         if(language == "de" || (filePng == null || !filePng.exists) && (fileJpg == null || !fileJpg.exists) && (filePngLocal == null || !filePngLocal.exists) && (fileJpgLocal == null || !fileJpgLocal.exists))
         {
            filename = filenameOrig;
            app.log("Picture. Load missing. #1. filename: " + filename);
            filePng = File.applicationStorageDirectory.resolvePath("assets/picture/" + filename + ".png");
            fileJpg = File.applicationStorageDirectory.resolvePath("assets/picture/" + filename + ".jpg");
            filePngLocal = File.applicationDirectory.resolvePath("assets/picture/" + filename + ".png");
            fileJpgLocal = File.applicationDirectory.resolvePath("assets/picture/" + filename + ".jpg");
         }
         if(filePng != null && Boolean(filePng.exists))
         {
            app.assets.enqueue(filePng);
         }
         if(fileJpg != null && Boolean(fileJpg.exists))
         {
            app.assets.enqueue(fileJpg);
         }
         if(filePngLocal != null && Boolean(filePngLocal.exists))
         {
            app.assets.enqueue(filePngLocal);
         }
         if(fileJpgLocal != null && Boolean(fileJpgLocal.exists))
         {
            app.assets.enqueue(fileJpgLocal);
         }
         app.assets.loadQueue((function():*
         {
            var onComplete:Function;
            return onComplete = function():void
            {
               setupAsPictureFinish();
            };
         })());
      }
      
      private function setupAsPictureFinish() : void
      {
         var pX:Number = NaN;
         var pY:Number = NaN;
         var ratio_w:Number = NaN;
         var ratio_h:Number = NaN;
         var isPreview:Boolean = false;
         if(filename_preview != null && filename_preview != "")
         {
            isPreview = true;
         }
         picture = app.assets.getTextureAsImage(filename);
         picture.x = 0;
         picture.y = 0;
         picture.alignPivot("left","top");
         pictureContent.addChild(picture);
         if(!isPreview)
         {
            pX = 0;
            pY = 0;
            ratio_w = picture.width / picture.height;
            ratio_h = picture.height / picture.width;
            pictureContent.width = 371 * app.config.stageScaleX;
            pictureContent.height = 471 * app.config.stageScaleY;
            if(ratio_w >= 1)
            {
               picture.width = 400 * ratio_w * app.config.stageScaleY;
            }
            else
            {
               picture.width = 400 * app.config.stageScaleY;
            }
            if(ratio_h >= 1)
            {
               picture.height = 400 * ratio_h * app.config.stageScaleY;
            }
            else
            {
               picture.height = 400 * app.config.stageScaleY;
            }
            if(pictureContent.width > picture.width)
            {
               pictureContent.width = picture.width;
            }
            if(pictureContent.height > picture.height)
            {
               pictureContent.height = picture.height;
            }
            pX = picture.width * node.nodePayload.x;
            pY = picture.height * node.nodePayload.y;
            picture.x = pX * -1;
            picture.y = pY * -1;
         }
         else
         {
            ratio_w = picture.width / picture.height;
            ratio_h = picture.height / picture.width;
            if(ratio_w >= 1)
            {
               pictureContent.width = 400 * ratio_w * app.config.stageScaleY;
            }
            else
            {
               pictureContent.width = 400 * app.config.stageScaleY;
            }
            if(ratio_h >= 1)
            {
               pictureContent.height = 400 * ratio_h * app.config.stageScaleY;
            }
            else
            {
               pictureContent.height = 400 * app.config.stageScaleY;
            }
            picture.width = pictureContent.width;
            picture.height = pictureContent.height;
         }
         bubble.width = pictureContent.width + 20;
         bubble.height = pictureContent.height + 25;
         if(node.nodePayload.side == null || node.nodePayload.side == "left")
         {
            pictureContent.x = bubble.x + 10;
            pictureContent.y = bubble.y + 10;
         }
         else
         {
            pictureContent.x = bubble.x - bubble.width + 10;
         }
         if(name_label != null)
         {
            pictureContent.y = name_label.y + name_label.height + 5;
         }
         else
         {
            pictureContent.y = bubble.y + 10;
         }
         bubble.width = pictureContent.width + 20;
         bubble.height = pictureContent.height + pictureContent.y + 10;
         var premium_active:int = int(app.settingsModel.getSetting("premium_media"));
         var premium:Boolean = app.settingsModel.hasPremium();
         if(premium_active == 1 && (!premium && node.nodePayload.premium == 1))
         {
            pictureFilter = new RadialBlurFilter(this.current_blur,this.current_blur,0.35);
            picture.filter = pictureFilter;
         }
         else if(this.node.status != "finished")
         {
            pictureFilter = new RadialBlurFilter(this.current_blur,this.current_blur,0.35);
            picture.filter = pictureFilter;
            loading = new Loading(0,0,0.5 * app.config.stageScaleY);
            loading.touchable = false;
            pictureContent.addChild(loading);
            loading.alignPivot("center","center");
            loading.x = pictureContent.width * 0.5;
            loading.y = pictureContent.height * 0.5;
         }
         if(premium_active == 1 && node.nodePayload.premium == 1)
         {
            starIcon = app.assets.getTextureAsImage("star_icon");
            starIcon.width = 72 * app.config.stageScaleY;
            starIcon.height = 72 * app.config.stageScaleY;
            pictureContent.addChild(starIcon);
            starIcon.touchable = false;
            starIcon.alignPivot("right","bottom");
            starIcon.x = pictureContent.width - 5 * app.config.stageScaleY;
            starIcon.y = pictureContent.height - 5 * app.config.stageScaleY;
         }
         setBtnShow();
         onPreviewLoaded();
      }
      
      private function setupAsFile() : void
      {
         app.log("Picture (" + this.node.id + "). setupAsFile");
         fileContainer = new FileContainer(node);
         fileContainer.scaleX = 0.7;
         fileContainer.scaleY = 0.7;
         bubbleSprite.addChild(fileContainer);
         bubble.width = fileContainer.width + 20;
         bubble.height = fileContainer.height + 25;
         if(node.nodePayload.side == null || node.nodePayload.side == "left")
         {
            fileContainer.x = bubble.x + 10;
            fileContainer.y = bubble.y + 10;
         }
         else
         {
            fileContainer.x = bubble.x - bubble.width + 10;
         }
         if(name_label != null)
         {
            fileContainer.y = name_label.y + name_label.height + 2;
         }
         else
         {
            fileContainer.y = bubble.y + 10;
         }
         bubble.width = fileContainer.width + 20;
         bubble.height = fileContainer.height + fileContainer.y + 10;
         var premium_active:int = int(app.settingsModel.getSetting("premium_media"));
         var premium:Boolean = app.settingsModel.hasPremium();
         if(!(premium_active == 1 && !premium && node.nodePayload.premium == 1))
         {
            if(this.node.status != "finished")
            {
               pictureFilter = new RadialBlurFilter(this.current_blur,this.current_blur,0.35);
               fileContainer.filter = pictureFilter;
               loading = new Loading(0,0,0.5 * app.config.stageScaleY);
               loading.touchable = false;
               fileContainer.addChild(loading);
               loading.alignPivot("center","center");
               loading.x = fileContainer.width * 0.5;
               loading.y = fileContainer.height * 0.5;
            }
         }
         setBtnShow();
         onPreviewLoaded();
      }
      
      private function setBtnShow() : void
      {
         if(btn_show != null)
         {
            bubbleSprite.removeChild(btn_show);
         }
         btn_show = new Button();
         btn_show.width = bubble.width;
         btn_show.height = bubble.height;
         btn_show.x = bubble.x;
         btn_show.y = bubble.y;
         btn_show.name = "menu";
         btn_show.addEventListener("triggered",onShowPicture);
         bubbleSprite.addChild(btn_show);
         if(node.nodePayload.side == null || node.nodePayload.side == "left")
         {
            btn_show.alignPivot("left","top");
         }
         else
         {
            btn_show.alignPivot("right","top");
         }
      }
      
      public function setPct(pct:Number, delay:Number = 0) : void
      {
         if(pct == 100)
         {
            btn_show.touchable = true;
         }
         TweenLite.to(this,delay,{
            "current_pct":pct,
            "onComplete":pictureLoaded
         });
      }
      
      private function pictureLoaded() : void
      {
         var premium_active:int = int(app.settingsModel.getSetting("premium_media"));
         var premium:Boolean = app.settingsModel.hasPremium();
         if(premium_active == 0 || premium || node.nodePayload.premium != 1)
         {
            TweenLite.to(this,0.3,{
               "current_blur":0,
               "onUpdate":onUpdateBlur,
               "onComplete":onUpdateBlurFinished
            });
         }
         if(this.loading != null)
         {
            this.loading.stopLoading();
            if(this.sound)
            {
            }
         }
         if(node.clicks > 0 || (node.nodePayload.load_next_node == null || node.nodePayload.load_next_node == "" || node.nodePayload.load_next_node == 1))
         {
            this.dispatchEventWith("pictureIsReady",false,{"node":node});
         }
         else
         {
            showClickfinger(10);
            if(app.ablauftestActive())
            {
               onShowPicture();
            }
         }
         if(bgloadSprite != null)
         {
            setTimeout(function():void
            {
               app.updateChatlist(chatTypeChapter);
            },1);
         }
      }
      
      private function onUpdateBlur() : void
      {
         if(pictureFilter != null)
         {
            pictureFilter.x = this.current_blur;
            pictureFilter.y = this.current_blur;
         }
      }
      
      private function onUpdateBlurFinished() : void
      {
         if(this.picture != null)
         {
            this.picture.filter = null;
         }
         if(pictureContent != null)
         {
            pictureContent.removeChild(loading);
         }
         if(this.fileContainer != null)
         {
            this.fileContainer.filter = null;
            fileContainer.removeChild(loading);
         }
         loading = null;
      }
      
      private function onShowPicture(evt:Event = null) : void
      {
         var premium_active:int;
         var premium:Boolean;
         var hasClickedState:Boolean;
         var type:String;
         var filename:String;
         var filename_preview:String;
         var pictureData:Object;
         app.log("onShowPicture " + node.clicks);
         hideClickfinger();
         if(!app.ablauftestActive())
         {
            premium_active = int(app.settingsModel.getSetting("premium_media"));
            premium = app.settingsModel.hasPremium();
            if(premium_active == 1 && !premium && node.nodePayload.premium == 1)
            {
               app.showPaymentOverlay("default",true);
               return;
            }
         }
         hasClickedState = node.nodePayload.filename_clicked != null && node.nodePayload.filename_clicked != "null" && node.nodePayload.filename_clicked != "";
         if(node.clicks > 0 && hasClickedState)
         {
            if(node.nodePayload.filename_clicked_preview != null && node.nodePayload.filename_clicked_preview != "null" && node.nodePayload.filename_clicked_preview != "")
            {
               filename_preview = node.nodePayload.filename_clicked_preview;
            }
            else
            {
               filename_preview = node.nodePayload.filename_preview;
            }
            filename = node.nodePayload.filename_clicked;
            type = node.nodePayload.type_clicked;
         }
         else
         {
            filename_preview = node.nodePayload.filename_preview;
            filename = node.nodePayload.filename;
            type = node.nodePayload.type;
         }
         switch(type)
         {
            case "picture":
               if(filename != null && filename != "")
               {
                  pictureData = {
                     "filename":filename,
                     "scale_type":node.nodePayload.scale_type
                  };
                  app.showFullscreenPicture(pictureData,pictureContent.width,pictureContent.height);
               }
               break;
            case "video":
               if(filename != null && filename != "")
               {
                  app.playVideo(filename,null,false);
               }
               break;
            case "audio":
               break;
            case "link":
               if(filename != null && filename != "")
               {
                  if(filename == "sieben_store_link")
                  {
                     app.reflinksModel.countclickNode("Sieben");
                     if(app.config.os == "ios")
                     {
                        navigateToURL(new URLRequest("https://apps.apple.com/app/id1400688819"));
                     }
                     else
                     {
                        navigateToURL(new URLRequest("https://play.google.com/store/apps/details?id=air.de.sponsorads.sieben"));
                     }
                  }
                  else if(filename == "sieben2_store_link")
                  {
                     app.reflinksModel.countclickNode("Sieben Endgame");
                     if(app.config.os == "ios")
                     {
                        navigateToURL(new URLRequest("https://apps.apple.com/app/id1476673731"));
                     }
                     else
                     {
                        navigateToURL(new URLRequest("https://play.google.com/store/apps/details?id=air.de.sponsorads.endgame"));
                     }
                  }
                  else
                  {
                     navigateToURL(new URLRequest(app.langModel.getLang(filename)));
                  }
               }
         }
         node.clicks += 1;
         app.nodesModel.saveNode(node,{"clicks":node.clicks});
         if(hasClickedState && node.clicks == 1)
         {
            app.log("onShowPicture #1");
            setTimeout(function():void
            {
               if(node.nodePayload.filename_clicked_preview != null && node.nodePayload.filename_clicked_preview != "null" && node.nodePayload.filename_clicked_preview != "")
               {
                  filename_preview = node.nodePayload.filename_clicked_preview;
               }
               else
               {
                  filename_preview = node.nodePayload.filename_preview;
               }
               app.log("After first click: " + filename_preview);
               if(filename_preview != null && filename_preview != "null" && filename_preview != "")
               {
                  app.loadPicture(filename_preview,onPictureLoaded);
               }
               else
               {
                  app.loadPicture(filename,onPictureLoaded);
               }
               if(node.nodePayload.load_next_node != null && node.nodePayload.load_next_node == 0)
               {
                  app.log("Picture EVENT_PICTUREREADY #1");
                  dispatchEventWith("pictureIsReady",false,{"node":node});
               }
            },1000);
         }
         else if(node.clicks == 1 && (node.nodePayload.load_next_node != null && node.nodePayload.load_next_node == 0))
         {
            app.log("Picture EVENT_PICTUREREADY #2");
            this.dispatchEventWith("pictureIsReady",false,{"node":node});
         }
      }
      
      private function onPictureLoaded(options:Object = null) : void
      {
         app.log("Picture. onPictureLoaded");
         setupPreview();
      }
      
      public function updateTime(day:int) : void
      {
         time_label.text = app.nodesModel.getChatEntryTime(this.node,day);
      }
      
      public function show() : void
      {
         var delay:Number = NaN;
         this.status = "listEntryIsVisible";
         if(this.initialized)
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
            time_label.alpha = 1;
            bubbleSprite.alpha = 1;
         }
         if(!this.initialized)
         {
            if(this.sound && !app.settingsModel.isSkipDelayActive())
            {
               TweenMax.fromTo(bubbleSprite,0.6,{"y":150 * app.config.stageScaleY},{
                  "delay":0,
                  "y":0
               });
               if(this.avatar != null)
               {
                  TweenMax.fromTo(avatar,0.6,{"y":150 * app.config.stageScaleY},{
                     "delay":0,
                     "y":0
                  });
               }
            }
            this.initialized = true;
         }
         this.bubbleSprite.visible = true;
         this.bubbleSprite.scaleY = 1;
         if(this.avatar != null)
         {
            this.avatar.visible = true;
            this.avatar.scaleY = 1;
            this.avatar.setTouchEvent(true);
         }
         this.visible = true;
      }
      
      public function hide() : void
      {
         this.status = "listEntryIsHidden";
         if(this.avatar != null)
         {
            this.avatar.setTouchEvent(false);
         }
         if(this.initialized)
         {
            if(false)
            {
               if(this.transitionTween != null)
               {
                  this.transitionTween.kill();
               }
               this.transitionTween = TweenLite.to(bubbleSprite,0,{
                  "alpha":0,
                  "onComplete":hideFinished
               });
               TweenLite.to(time_label,0,{"alpha":0});
            }
            else
            {
               time_label.alpha = 0;
               bubbleSprite.alpha = 0;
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
      
      public function get inactiveEntry() : Boolean
      {
         return this._inactiveEntry;
      }
      
      public function set inactiveEntry(value:Boolean) : void
      {
         this._inactiveEntry = value;
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         app.removeEventListener("premiumAvailable",checkPremium);
         if(this.transitionTween != null)
         {
            this.transitionTween = null;
            TweenLite.killTweensOf(this);
         }
         node = null;
         chatKind = null;
         chatType = null;
         chatTypeChapter = null;
         avatar = null;
         if(loading != null)
         {
            if(pictureContent != null)
            {
               pictureContent.removeChild(loading);
            }
            if(fileContainer != null)
            {
               fileContainer.removeChild(loading);
            }
            loading.dispose();
            loading = null;
         }
         TweenLite.killTweensOf(picture);
         TweenLite.killTweensOf(bubbleSprite);
         if(picture != null)
         {
            if(picture.filter != null)
            {
               picture.filter.clearCache();
               picture.filter.dispose();
               picture.filter = null;
               picture.dispose();
            }
            picture = null;
         }
         if(fileContainer != null)
         {
            if(fileContainer.filter != null)
            {
               fileContainer.filter.clearCache();
               fileContainer.filter.dispose();
               fileContainer.filter = null;
               fileContainer.dispose();
            }
            fileContainer = null;
         }
         if(pictureFilter != null)
         {
            pictureFilter.clearCache();
            pictureFilter.dispose();
            pictureFilter = null;
         }
         if(filename != null)
         {
            app.assets.removeMyTexture(filename);
         }
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
      
      public function refreshContent() : void
      {
      }
      
      public function hideTime() : void
      {
         if(this.timeSprite != null)
         {
            this.timeSprite.x = 0;
            this.timeSprite.y = 0;
            this.timeSprite.visible = false;
         }
      }
      
      public function getChatType() : Object
      {
         return this.chatType;
      }
      
      public function arrowShown() : Boolean
      {
         return showArrow;
      }
   }
}

