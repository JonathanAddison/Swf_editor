package de.sponsorads.thesign.view.components
{
   import com.greensock.TweenMax;
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Button;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import flash.filesystem.File;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class PictureShow extends MainView
   {
      
      private var pictureData:Object;
      
      private var contentWidth:Number;
      
      private var contentHeight:Number;
      
      private var startWidth:Number;
      
      private var startHeight:Number;
      
      private var targetWidth:Number;
      
      private var targetHeight:Number;
      
      private var targetRotation:Number = 0;
      
      private var filepath:String = "";
      
      private var filename:String;
      
      private var language:String;
      
      private var actualTextureName:String;
      
      private var cbClose:Function;
      
      private var trans:Image;
      
      private var picture:Image;
      
      private var btn_close:Button;
      
      private var descriptionSprite:Sprite;
      
      private var descriptionBg:Image;
      
      private var descriptionLabel:Label;
      
      private var bgloadSprite:Sprite;
      
      private var bgloader:BgloadInline;
      
      public function PictureShow(pictureData:Object, contentWidth:Number, contentHeight:Number, cbClose:Function = null)
      {
         super();
         this.pictureData = pictureData;
         this.contentWidth = contentWidth;
         this.contentHeight = contentHeight;
         this.cbClose = cbClose;
         this.language = app.settingsModel.getLangugeString();
         filename = this.pictureData.filename;
         if(this.pictureData.filepath != null)
         {
            filepath = this.pictureData.filepath;
         }
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         trans = app.assets.getTextureAsImage("trans");
         trans.width = app.config.stageWidth;
         trans.height = app.config.stageHeight;
         trans.x = 0;
         trans.y = 0;
         this.addChild(trans);
         var filenameParts:Array = filename.split(".");
         if(filenameParts.length == 2)
         {
            if(app.backgroundloadsModel.isFileInBackgroundload(filename,language) && !app.backgroundloadsModel.isFileLoaded(filename,language))
            {
               prepareBackgroundload();
               return;
            }
            preparePicture();
            return;
         }
         if(app.backgroundloadsModel.isFileInBackgroundload(filename + ".png",language) && !app.backgroundloadsModel.isFileLoaded(filename + ".png",language))
         {
            filename += ".png";
            prepareBackgroundload();
         }
         else if(app.backgroundloadsModel.isFileInBackgroundload(filename + ".jpg",language) && !app.backgroundloadsModel.isFileLoaded(filename + ".jpg",language))
         {
            filename += ".jpg";
            prepareBackgroundload();
         }
         else
         {
            preparePicture();
         }
      }
      
      private function prepareBackgroundload() : void
      {
         app.log("PictureShow. prepareBackgroundload");
         bgloadSprite = new Sprite();
         addChild(bgloadSprite);
         bgloader = new BgloadInline([filename],340,language,onBgloadFinished);
         bgloadSprite.addChild(bgloader);
         bgloadSprite.alignPivot("center","top");
         bgloadSprite.x = app.config.stageWidth * 0.5;
         bgloadSprite.y = app.config.stageHeight * 0.5;
         bgloader.startBgload();
      }
      
      private function onBgloadFinished(success:Boolean = true) : void
      {
         app.log("PictureShow. onBgloadFinished");
         bgloadSprite.visible = false;
         bgloader = null;
         preparePicture();
      }
      
      private function preparePicture() : void
      {
         var file:File;
         var fileStorage:File;
         var fileLocal:File;
         var filenameOrig:String = filename;
         var filenameParts:Array = filenameOrig.split(".");
         app.log("PictureShow. preparePicture. filename: " + filename + "; filepath: " + filepath);
         if(app.assets.checkStandaloneTextureName(filename) === true)
         {
            onPictureLoaded();
            return;
         }
         if(language != "de")
         {
            filename = filename + "_" + language;
         }
         if(app.assets.checkStandaloneTextureName(filename) === true)
         {
            onPictureLoaded();
         }
         else
         {
            filename = filenameOrig;
            if(filepath != "")
            {
               if(language != "de")
               {
                  filename = filenameParts[0] + "_" + language;
                  fileStorage = File.applicationStorageDirectory.resolvePath("assets" + filepath + "/" + language + "/" + filename + "." + filenameParts[1]);
               }
               if(language != "de" && (fileStorage == null || !fileStorage.exists))
               {
                  filename = filenameParts[0];
                  fileStorage = File.applicationStorageDirectory.resolvePath("assets" + filepath + "/" + language + "/" + filename + "." + filenameParts[1]);
               }
               if(language == "de" || fileStorage == null || !fileStorage.exists)
               {
                  filename = filenameOrig;
                  fileStorage = File.applicationStorageDirectory.resolvePath("assets" + filepath + "/" + filename);
               }
            }
            else
            {
               if(language != "de")
               {
                  filename = filename + "_" + language;
                  fileStorage = File.applicationStorageDirectory.resolvePath("assets/picture/" + language + "/" + filename + ".png");
               }
               if(language == "de" || fileStorage == null || !fileStorage.exists)
               {
                  filename = filenameOrig;
                  fileStorage = File.applicationStorageDirectory.resolvePath("assets/picture/" + filename + ".png");
               }
            }
            if(fileStorage == null || !fileStorage.exists)
            {
               if(language != "de")
               {
                  filename = filenameParts[0] + "_" + language + "." + filenameParts[1];
                  fileLocal = File.applicationDirectory.resolvePath("assets/picture/" + language + "/" + filename + ".png");
               }
               if(fileLocal == null || !fileLocal.exists)
               {
                  filename = filenameParts[0];
                  fileLocal = File.applicationDirectory.resolvePath("assets" + filepath + "/" + language + "/" + filename + ".jpg");
               }
               if(language == "de" && fileLocal == null || !fileLocal.exists)
               {
                  filename = filenameOrig;
                  fileLocal = File.applicationDirectory.resolvePath("assets/picture/" + filename + ".png");
               }
               if(fileLocal == null || !fileLocal.exists)
               {
                  filename = filenameParts[0];
                  fileLocal = File.applicationDirectory.resolvePath("assets" + filepath + "/default/" + filename + ".jpg");
               }
               if((fileLocal == null || !fileLocal.exists) && (fileStorage == null || !fileStorage.exists))
               {
                  if(language != "de")
                  {
                     filename = filenameParts[0] + "_" + language;
                     fileStorage = File.applicationStorageDirectory.resolvePath("assets/picture/" + language + "/" + filename + ".jpg");
                     fileLocal = File.applicationDirectory.resolvePath("assets/picture/" + language + "/" + filename + ".jpg");
                  }
                  if(language == "de" || (fileStorage == null || !fileStorage.exists) && (fileLocal == null || !fileLocal.exists))
                  {
                     filename = filenameParts[0];
                     fileStorage = File.applicationStorageDirectory.resolvePath("assets/picture/" + filename + ".jpg");
                     fileLocal = File.applicationDirectory.resolvePath("assets/picture/" + filename + ".jpg");
                  }
               }
            }
            if(fileLocal != null && Boolean(fileLocal.exists))
            {
               file = fileLocal;
            }
            else
            {
               if(!(fileStorage != null && Boolean(fileStorage.exists)))
               {
                  this.hideFinished();
                  return;
               }
               file = fileStorage;
            }
            filenameParts = filename.split(".");
            if(app.assets.checkStandaloneTextureName(filenameParts[0]))
            {
               onPictureLoaded();
            }
            else
            {
               app.assets.enqueue(file);
               app.assets.loadQueue((function():*
               {
                  var onComplete:Function;
                  return onComplete = function():void
                  {
                     try
                     {
                        onPictureLoaded();
                     }
                     catch(e:Error)
                     {
                     }
                  };
               })());
            }
         }
      }
      
      public function onPictureLoaded() : void
      {
         var scaleW:Number = NaN;
         var scaleH:Number = NaN;
         var filenameParts:Array = filename.split(".");
         actualTextureName = filenameParts[0];
         picture = app.assets.getTextureAsImage(actualTextureName);
         picture.x = 0;
         picture.y = 0;
         this.addChild(picture);
         picture.alignPivot("center","center");
         btn_close = new Button();
         btn_close.width = app.config.stageWidth;
         btn_close.height = app.config.stageHeight;
         btn_close.x = 0;
         btn_close.y = 0;
         btn_close.name = "";
         btn_close.addEventListener("triggered",hide);
         btn_close.alpha = 0;
         this.addChild(btn_close);
         this.startWidth = picture.width;
         this.startHeight = picture.height;
         if(this.startWidth < this.startHeight)
         {
            scaleW = this.startWidth / this.startHeight;
            scaleH = this.startHeight / this.startWidth;
            targetHeight = app.config.stageHeight;
            targetWidth = this.targetHeight * scaleW;
            if(targetWidth > app.config.stageWidth)
            {
               targetWidth = app.config.stageWidth;
               targetHeight = targetWidth * scaleH;
            }
         }
         else
         {
            scaleW = this.startWidth / this.startHeight;
            scaleH = this.startHeight / this.startWidth;
            if(this.pictureData.scale_type && this.pictureData.scale_type == "vertical")
            {
               targetWidth = app.config.stageWidth;
               targetHeight = this.targetWidth * scaleH;
               if(targetHeight > app.config.stageHeight)
               {
                  targetHeight = app.config.stageHeight;
                  targetWidth = targetHeight * scaleW;
               }
            }
            else
            {
               targetWidth = app.config.stageHeight;
               targetHeight = this.targetWidth * scaleH;
               if(targetHeight > app.config.stageWidth)
               {
                  targetHeight = app.config.stageWidth;
                  targetWidth = targetHeight * scaleW;
               }
               this.targetRotation = -1.57;
            }
         }
         this.show();
      }
      
      public function show() : void
      {
         TweenMax.fromTo(trans,0.2,{"alpha":0},{"alpha":0.8});
         TweenMax.fromTo(picture,0.3,{
            "x":app.config.stageWidth * 0.5,
            "y":app.config.stageHeight * 0.5,
            "scaleX":contentWidth / startWidth,
            "scaleY":contentHeight / startHeight
         },{
            "delay":0,
            "rotation":this.targetRotation,
            "scaleX":this.targetWidth / this.startWidth,
            "scaleY":this.targetHeight / this.startHeight,
            "onComplete":showFinished
         });
         this.visible = true;
      }
      
      private function showFinished() : void
      {
         TweenMax.to(btn_close,0.2,{"alpha":1});
         if(pictureData.description)
         {
            descriptionSprite = new Sprite();
            addChild(descriptionSprite);
            descriptionSprite.touchable = false;
            descriptionBg = app.assets.getTextureAsImage("trans_white");
            descriptionBg.width = targetWidth;
            descriptionBg.x = 0;
            descriptionBg.y = 0;
            descriptionBg.color = 0;
            descriptionBg.alpha = 0.5;
            descriptionSprite.addChild(descriptionBg);
            descriptionLabel = new Label();
            descriptionLabel.width = descriptionBg.width - 10 * app.config.stageScaleY;
            descriptionLabel.x = 10 * app.config.stageScaleY;
            descriptionLabel.y = 10 * app.config.stageScaleY;
            descriptionLabel.text = app.langModel.getLang(pictureData.description);
            descriptionLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",34 * app.config.stageScaleY,16777215,"center",-4);
            descriptionLabel.textRendererProperties.wordWrap = true;
            descriptionSprite.addChild(descriptionLabel);
            descriptionLabel.validate();
            descriptionBg.height = descriptionLabel.height + descriptionLabel.y * 2;
            descriptionSprite.alignPivot("left","bottom");
            descriptionSprite.x = picture.x - picture.width * 0.5;
            descriptionSprite.y = picture.y - picture.height * 0.5 + targetHeight;
            TweenMax.fromTo(descriptionSprite,0.7,{"alpha":0},{"alpha":1});
         }
      }
      
      public function hide(evt:Event = null) : void
      {
         btn_close.removeEventListener("triggered",hide);
         if(picture != null)
         {
            if(descriptionSprite != null)
            {
               TweenMax.to(descriptionSprite,0.1,{"alpha":0});
            }
            TweenMax.to(btn_close,0.2,{"alpha":0});
            TweenMax.to(trans,0.3,{"alpha":0});
            TweenMax.to(picture,0.3,{
               "alpha":0,
               "rotation":0,
               "scaleX":contentWidth / startWidth,
               "scaleY":contentHeight / startHeight,
               "onComplete":hideFinished
            });
         }
         else
         {
            this.hideFinished();
         }
      }
      
      private function hideFinished() : void
      {
         this.visible = false;
         if(cbClose != null)
         {
            cbClose();
            cbClose = null;
         }
         app.removeOverlay(this);
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         this.pictureData = null;
         if(picture != null)
         {
            app.assets.removeMyTexture(actualTextureName);
         }
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

