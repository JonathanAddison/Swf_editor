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
      
      private function onAddedToStage(event:Event) : void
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
      
      private function checkPremium(evt:Event) : void
      {
         this.loadPreviews();
      }
      
      public function setChatType(chatType:Object) : void
      {
         this.chatType = chatType;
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
         for(i = 0; i < this.medias.length; )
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
                  queueCount++;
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
         var entry:MediaEntryDetails = null;
         var i:Number = NaN;
         this.unloadContent();
         var y:Number = 0;
         var x:Number = 0;
         for(i = 0; i < medias.length; )
         {
            entry = new MediaEntryDetails(medias[i]);
            entry.x = x;
            entry.y = y;
            entry.addEventListener("mediaEntryClicked",onMediaListEntryClicked);
            mediaContent.addChild(entry);
            x += entry.width + 20 * app.config.stageScaleX;
            if((i + 1) % 4 == 0)
            {
               x = 0;
               y += entry.height + 20 * app.config.stageScaleX;
            }
            i++;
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
      
      private function onMediaListEntryClicked(evt:Event) : void
      {
         if(!this.is_clickable)
         {
            return;
         }
         app.playSound("click");
         var premium_active:int = int(app.settingsModel.getSetting("premium_media"));
         var premium:Boolean = app.settingsModel.hasPremium();
         var entry:MediaEntryDetails = MediaEntryDetails(evt.currentTarget);
         if(premium_active == 1 && entry.media.is_premium != 0 && !premium)
         {
            app.showPaymentOverlay("default",true);
         }
         else
         {
            entry.showContent();
         }
      }
      
      public function setClickable(bool:Boolean) : void
      {
         this.is_clickable = bool;
      }
      
      private function onRemovedFromStage(event:Event) : void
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

