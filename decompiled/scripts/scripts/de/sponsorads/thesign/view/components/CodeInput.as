package de.sponsorads.thesign.view.components
{
   import com.greensock.TweenMax;
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Button;
   import feathers.controls.Label;
   import feathers.controls.TextInput;
   import feathers.text.BitmapFontTextFormat;
   import flash.filesystem.File;
   import flash.utils.setTimeout;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   
   public class CodeInput extends MainView
   {
      
      public static const FOCUS_SPEED:Number = 0.3;
      
      private var node:Object;
      
      private var callback:Function;
      
      private var language:String;
      
      private var filename:String;
      
      private var filenameParts:Array = [];
      
      private var filenameOrig:String;
      
      private var startWidth:Number;
      
      private var startHeight:Number;
      
      private var targetWidth:Number;
      
      private var targetHeight:Number;
      
      private var targetRotation:Number = 0;
      
      private var defaultPictureScaleX:Number = 1;
      
      private var defaultPictureScaleY:Number = 1;
      
      private var inputSpriteY:Number;
      
      private var content:PageContent;
      
      private var contentSprite:Sprite;
      
      private var pictureSprite:Sprite;
      
      private var picture:Image;
      
      private var inputSprite:Sprite;
      
      private var inputPrompt:Label;
      
      private var inputText:Label;
      
      private var inputBg:Image;
      
      private var numberpad:MyNumberpad;
      
      private var infoInput:TextInput;
      
      private var btn_confirm:Button;
      
      private var bgloadSprite:Sprite;
      
      private var bgloader:BgloadInline;
      
      public function CodeInput(param1:Object, param2:Function)
      {
         super();
         this.node = param1;
         this.callback = param2;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         app.log("CodeInput. onAddedToStage");
         this.removeEventListener("addedToStage",onAddedToStage);
         this.language = app.settingsModel.getLangugeString();
         filename = node.nodePayload["image"];
         filenameParts = filename.split(".");
         filenameOrig = filename;
         content = new PageContent();
         content.x = 0;
         content.y = 0;
         addChild(content);
         content.setBg("trans",false,true);
         contentSprite = new Sprite();
         addChild(contentSprite);
         pictureSprite = new Sprite();
         contentSprite.addChild(pictureSprite);
         inputSprite = new Sprite();
         contentSprite.addChild(inputSprite);
         inputBg = app.assets.getTextureAsImage("contact_add_bg");
         inputBg.width = 500 * app.config.stageScaleY;
         inputBg.height = 80 * app.config.stageScaleY;
         inputBg.x = 0;
         inputBg.y = 0;
         inputSprite.addChild(inputBg);
         inputPrompt = new Label();
         inputPrompt.width = inputBg.width - 20 * app.config.stageScaleY;
         inputPrompt.x = 10 * app.config.stageScaleY;
         inputPrompt.y = 25 * app.config.stageScaleY;
         inputPrompt.text = app.langModel.getLang(node.nodePayload["text_id"]);
         inputPrompt.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32 * app.config.stageScaleY,13290186,"center",-4);
         inputPrompt.textRendererProperties.wordWrap = false;
         inputPrompt.touchable = false;
         inputSprite.addChild(inputPrompt);
         inputText = new Label();
         inputText.width = inputBg.width - 20 * app.config.stageScaleY;
         inputText.x = 10 * app.config.stageScaleY;
         inputText.y = 20 * app.config.stageScaleY;
         inputText.text = "";
         inputText.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",40 * app.config.stageScaleY,0,"center",-4);
         inputText.textRendererProperties.wordWrap = false;
         inputText.touchable = false;
         inputSprite.addChild(inputText);
         numberpad = new MyNumberpad(onNumpadClicked);
         pictureSprite.addChild(numberpad);
         numberpad.alignPivot("center","bottom");
         numberpad.y = app.config.stageHeight - 30 * app.config.stageScaleY - app.config.getSafeSpace();
         numberpad.x = app.config.stageWidth * 0.5;
         if(infoInput != null)
         {
            numberpad.visible = false;
         }
         else
         {
            inputSpriteY = numberpad.y - numberpad.height - 30 * app.config.stageScaleY;
         }
         if(app.backgroundloadsModel.isFileInBackgroundload(filename,language) && !app.backgroundloadsModel.isFileLoaded(filename,language))
         {
            prepareBackgroundload();
         }
         else
         {
            loadPicture();
         }
      }
      
      private function prepareBackgroundload() : void
      {
         app.log("CodeInput. prepareBackgroundload");
         inputSprite.visible = false;
         bgloadSprite = new Sprite();
         content.addChild(bgloadSprite);
         bgloader = new BgloadInline([filename],240 * app.config.stageScaleY,language,onBgloadFinished);
         bgloadSprite.addChild(bgloader);
         bgloadSprite.alignPivot("center","top");
         bgloadSprite.x = app.config.stageWidth * 0.5;
         bgloadSprite.y = app.config.stageHeight * 0.5;
         bgloader.startBgload();
      }
      
      private function onBgloadFinished(param1:Boolean = true) : void
      {
         app.log("CodeInput. onBgloadFinished");
         bgloadSprite.visible = false;
         bgloader = null;
         inputSprite.visible = true;
         loadPicture();
      }
      
      private function onInputFocus(param1:TouchEvent) : void
      {
         var _loc2_:Touch = param1.getTouch(inputBg);
         if(_loc2_ != null)
         {
            if(_loc2_.phase != "hover")
            {
               if(_loc2_.phase == "ended")
               {
                  if(infoInput != null)
                  {
                     infoInput.setFocus();
                     infoInput.text = inputText.text;
                  }
               }
            }
         }
      }
      
      private function loadPicture() : void
      {
         var file:File;
         var fileStorage:File;
         var fileLocal:File;
         if(language != "de")
         {
            if(filenameParts.length > 1)
            {
               filename = filenameParts[0] + "_" + language;
            }
            else
            {
               filename = filename + "_" + language;
            }
         }
         else if(filenameParts.length > 1)
         {
            filename = filenameParts[0];
         }
         app.log("CodeInput. loadPicture. " + filename);
         if(app.assets.checkStandaloneTextureName(filename) === true)
         {
            onPictureLoaded();
         }
         else
         {
            filename = filenameOrig;
            if(language != "de")
            {
               filename = filenameParts[0] + "_" + language;
               fileStorage = File.applicationStorageDirectory.resolvePath("assets/picture/" + language + "/" + filename + "." + filenameParts[1]);
               fileLocal = File.applicationDirectory.resolvePath("assets/picture/" + language + "/" + filename + "." + filenameParts[1]);
            }
            if(language == "de" || (fileStorage == null || !fileStorage.exists) && (fileLocal == null || !fileLocal.exists))
            {
               filename = filenameParts[0];
               fileStorage = File.applicationStorageDirectory.resolvePath("assets/picture/" + filename + "." + filenameParts[1]);
               fileLocal = File.applicationDirectory.resolvePath("assets/picture/" + filename + "." + filenameParts[1]);
            }
            if(fileLocal != null && Boolean(fileLocal.exists))
            {
               file = fileLocal;
            }
            else
            {
               if(!(fileStorage != null && Boolean(fileStorage.exists)))
               {
                  onPictureLoaded();
                  return;
               }
               file = fileStorage;
            }
            if(app.assets.checkStandaloneTextureName(filename))
            {
               onPictureLoaded();
            }
            else if(file == null || !file.exists)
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
      
      private function onPictureLoaded() : void
      {
         var _loc2_:Number = NaN;
         var _loc1_:Number = NaN;
         var _loc3_:Array = filename.split(".");
         picture = app.assets.getTextureAsImage(_loc3_[0]);
         if(picture == null)
         {
            picture = app.assets.getTextureAsImage("trans");
         }
         pictureSprite.addChild(picture);
         this.startWidth = picture.width;
         this.startHeight = picture.height;
         if(this.startWidth < this.startHeight)
         {
            _loc2_ = this.startWidth / this.startHeight;
            _loc1_ = this.startHeight / this.startWidth;
            targetHeight = app.config.stageHeight;
            targetWidth = this.targetHeight * _loc2_;
            if(targetWidth > app.config.stageWidth)
            {
               targetWidth = app.config.stageWidth;
               targetHeight = targetWidth * _loc1_;
            }
         }
         else
         {
            _loc2_ = this.startWidth / this.startHeight;
            _loc1_ = this.startHeight / this.startWidth;
            targetWidth = app.config.stageWidth;
            targetHeight = this.targetWidth * _loc1_;
            if(targetHeight > app.config.stageHeight)
            {
               targetHeight = app.config.stageHeight;
               targetWidth = targetHeight * _loc2_;
            }
         }
         picture.width = targetWidth;
         picture.height = targetHeight;
         picture.alignPivot("center","top");
         picture.x = app.config.stageWidth * 0.5;
         picture.y = 0;
         picture.scaleX = targetWidth / startWidth;
         picture.scaleY = targetHeight / startHeight;
         if(infoInput != null)
         {
            inputSpriteY = pictureSprite.y + pictureSprite.height + 20 * app.config.stageScaleY;
         }
         else
         {
            pictureSprite.swapChildren(numberpad,picture);
         }
         inputSprite.alignPivot("center","bottom");
         inputSprite.x = app.config.stageWidth * 0.5;
         inputSprite.y = inputSpriteY;
         TweenMax.fromTo(picture,0.3,{"alpha":0},{
            "alpha":1,
            "onComplete":codeInputReady
         });
      }
      
      private function codeInputReady() : void
      {
         defaultPictureScaleX = picture.scaleX;
         defaultPictureScaleY = picture.scaleY;
         if(infoInput != null)
         {
            inputBg.addEventListener("touch",onInputFocus);
            setTimeout(function():void
            {
               infoInput.setFocus();
            },1);
         }
         if(app.ablauftestActive())
         {
            setTimeout(function():void
            {
               if(infoInput != null)
               {
                  infoInput.text = "12345";
               }
               if(inputText != null)
               {
                  inputText.text = "12345";
               }
               onConfirm();
            },2000);
         }
      }
      
      private function onConfirm() : void
      {
         if(inputText.text.length == 0)
         {
            return;
         }
         if(btn_confirm != null)
         {
            btn_confirm.visible = false;
         }
         numberpad.startLoading();
         if(Boolean(callback))
         {
            callback(node,inputText.text);
         }
      }
      
      private function onNumpadClicked(param1:String, param2:String = null) : void
      {
         switch(param1)
         {
            case "confirm":
               onConfirm();
               break;
            case "x":
               if(inputText.text.length > 0)
               {
                  inputText.text = inputText.text.substr(0,inputText.text.length - 1);
                  if(inputText.text.length == 0)
                  {
                     inputPrompt.visible = true;
                  }
               }
               break;
            default:
               if(node.nodePayload["maxlength"] && !isNaN(node.nodePayload["maxlength"]) && inputText.text.length >= int(node.nodePayload["maxlength"]))
               {
                  return;
               }
               inputText.text += param2;
               inputPrompt.visible = false;
         }
      }
      
      public function show() : void
      {
         TweenMax.fromTo(this,0.3,{"alpha":0},{"alpha":1});
      }
      
      public function hide() : void
      {
         hideFinished();
      }
      
      private function hideFinished() : void
      {
         this.visible = false;
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

