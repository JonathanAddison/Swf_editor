package de.sponsorads.thesign.view.components.contactdetails
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import flash.filesystem.File;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class MediaDetails extends MainView
   {
      
      private var mediaContent:Sprite;
      
      private var mediaTitle:Label;
      
      private var mediaNone:Label;
      
      private var mediaLine:Image;
      
      private var medias:Array;
      
      private var is_clickable:Boolean = true;
      
      private var chatType:Object;
      
      public function MediaDetails()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         mediaTitle = new Label();
         mediaTitle.width = app.config.stageWidth;
         mediaTitle.x = 30 * app.config.stageScaleX;
         mediaTitle.y = 0;
         mediaTitle.text = app.langModel.getLang("Medien");
         mediaTitle.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",34 * app.config.stageScaleY,16777215,"left",-4);
         mediaTitle.textRendererProperties.wordWrap = false;
         mediaTitle.touchable = false;
         addChild(mediaTitle);
         mediaContent = new Sprite();
         mediaContent.x = 0;
         mediaContent.y = 0;
         addChild(mediaContent);
         mediaLine = app.assets.getTextureAsImage("line_white");
         mediaLine.width = app.config.stageWidth - 40 * app.config.stageScaleY;
         mediaLine.height = 2 * app.config.stageScaleY;
         mediaLine.x = 20 * app.config.stageScaleY;
         mediaLine.color = 2236962;
         addChild(mediaLine);
         app.addEventListener("premiumAvailable",checkPremium);
      }
      
      private function checkPremium(param1:Event) : void
      {
         this.loadPreviews();
      }
      
      public function setChatType(param1:Object) : void
      {
         this.chatType = param1;
      }
      
      public function loadPreviews() : void
      {
         var queueCount:int;
         var i:int;
         var filepath:String;
         var filenameOrig:String;
         var filenameParts:Array;
         var filename:String;
         var fileStorage:File;
         var language:String = app.settingsModel.getLangugeString();
         this.medias = app.mediaModel.getMediaByChatTypeId(this.chatType.id,true);
         queueCount = 0;
         i = 0;
         while(i < this.medias.length)
         {
            if(this.medias[i].filename_preview != null && this.medias[i].filename_preview != "null" && this.medias[i].filename_preview != "")
            {
               filepath = this.medias[i].filepath;
               filenameOrig = this.medias[i].filename_preview;
               filenameParts = filenameOrig.split(".");
               filename = filenameParts[0];
               if(language != "de")
               {
                  filename = filenameParts[0] + "_" + language;
               }
               if(!app.assets.checkStandaloneTextureName(filename) === true)
               {
                  if(language != "de")
                  {
                     filename = filenameParts[0] + "_" + language;
                     fileStorage = File.applicationStorageDirectory.resolvePath("assets/picture/" + language + "/" + filename + ".jpg");
                  }
                  if(language == "de" || fileStorage == null || !fileStorage.exists)
                  {
                     filename = filenameParts[0];
                     fileStorage = File.applicationStorageDirectory.resolvePath("assets/picture/" + filename + ".jpg");
                  }
               }
               if(fileStorage != null && Boolean(fileStorage.exists))
               {
                  app.assets.enqueue(fileStorage);
                  queueCount = queueCount + 1;
               }
            }
            i = i + 1;
         }
         if(queueCount > 0)
         {
            app.assets.loadQueue((function():*
            {
               var onComplete:Function;
               return onComplete = function():void
               {
                  try
                  {
                     setMedia();
                  }
                  catch(e:Error)
                  {
                  }
               };
            })());
         }
         else
         {
            this.setMedia();
         }
      }
      
      public function unloadContent() : void
      {
         while(mediaContent.numChildren > 0)
         {
            mediaContent.removeChildAt(0);
         }
      }
      
      public function setMedia() : void
      {
         var _loc1_:MediaEntryDetails = null;
         var _loc4_:Number = NaN;
         this.unloadContent();
         var _loc3_:Number = 0;
         var _loc2_:Number = 0;
         _loc4_ = 0;
         while(_loc4_ < medias.length)
         {
            _loc1_ = new MediaEntryDetails(medias[_loc4_]);
            _loc1_.x = _loc2_;
            _loc1_.y = _loc3_;
            _loc1_.addEventListener("mediaEntryClicked",onMediaListEntryClicked);
            mediaContent.addChild(_loc1_);
            _loc2_ += _loc1_.width + 20 * app.config.stageScaleX;
            if((_loc4_ + 1) % 4 == 0)
            {
               _loc2_ = 0;
               _loc3_ += _loc1_.height + 20 * app.config.stageScaleX;
            }
            _loc4_++;
         }
         if(mediaContent.numChildren == 0)
         {
            mediaNone = new Label();
            mediaNone.width = app.config.stageWidth;
            mediaNone.x = 0;
            mediaNone.y = 0;
            mediaNone.text = app.langModel.getLang("Keine Medien-Einträge gefunden");
            mediaNone.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",24 * app.config.stageScaleY,16777215,"left",-4);
            mediaNone.textRendererProperties.wordWrap = false;
            mediaNone.touchable = false;
            mediaContent.addChild(mediaNone);
         }
         app.dispatchBgLoadFinished();
      }
      
      public function positionItems() : void
      {
         mediaContent.x = 30 * app.config.stageScaleX;
         mediaContent.y = mediaTitle.y + mediaTitle.height + 15 * app.config.stageScaleY;
         mediaLine.y = mediaContent.y + mediaContent.height + 30 * app.config.stageScaleY;
      }
      
      private function onMediaListEntryClicked(param1:Event) : void
      {
         if(!this.is_clickable)
         {
            return;
         }
         app.playSound("click");
         var _loc3_:int = int(app.settingsModel.getSetting("premium_media"));
         var _loc4_:Boolean = app.settingsModel.hasPremium();
         var _loc2_:MediaEntryDetails = MediaEntryDetails(param1.currentTarget);
         if(_loc3_ == 1 && _loc2_.media.is_premium != 0 && !_loc4_)
         {
            app.showPaymentOverlay("default",true);
         }
         else
         {
            _loc2_.showContent();
         }
      }
      
      public function setClickable(param1:Boolean) : void
      {
         this.is_clickable = param1;
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         app.removeEventListener("premiumAvailable",checkPremium);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

