package de.sponsorads.thesign.view.components.contactdetails
{
   import com.greensock.TweenMax;
   import de.sponsorads.thesign.view.MainView;
   import de.sponsorads.thesign.view.components.BgloadWrapper;
   import de.sponsorads.thesign.view.components.popups.PopupGallery;
   import de.sponsorads.thesign.view.components.popups.PopupGalleryWrapper;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import flash.filesystem.File;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class GalleryDetails extends MainView
   {
      
      private var galleryContent:Sprite;
      
      private var galleryTitle:Label;
      
      private var galleryNone:Label;
      
      private var galleryLine:Image;
      
      private var bgloadWrapper:BgloadWrapper;
      
      private var medias:Array;
      
      private var is_clickable:Boolean = true;
      
      private var popupGallery:PopupGallery;
      
      private var popupGalleryWrapper:PopupGalleryWrapper;
      
      private var chatType:Object;
      
      private var latestClickedGalleryEntry:GalleryEntryDetails;
      
      private var hasFlatrate:Boolean = false;
      
      public function GalleryDetails()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         galleryTitle = new Label();
         galleryTitle.width = app.config.stageWidth;
         galleryTitle.x = 30 * app.config.stageScaleX;
         galleryTitle.y = 0;
         galleryTitle.text = app.langModel.getLang("Galerie");
         galleryTitle.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",34 * app.config.stageScaleY,16777215,"left",-4);
         galleryTitle.textRendererProperties.wordWrap = false;
         galleryTitle.touchable = false;
         addChild(galleryTitle);
         galleryContent = new Sprite();
         galleryContent.x = 0;
         galleryContent.y = 0;
         addChild(galleryContent);
         galleryLine = app.assets.getTextureAsImage("line2");
         galleryLine.width = app.config.stageWidth - 40 * app.config.stageScaleY;
         galleryLine.height = 2 * app.config.stageScaleY;
         galleryLine.x = 20 * app.config.stageScaleY;
         addChild(galleryLine);
         app.addEventListener("galleryFlatAvailable",checkFlatrate);
         this.checkFlatrate();
      }
      
      public function checkFlatrate(evt:Event = null) : void
      {
         var hasFlatrateNow:Boolean = app.settingsModel.hasPremium();
         if(!this.hasFlatrate && hasFlatrateNow)
         {
            this.hasFlatrate = hasFlatrateNow;
            if(evt != null)
            {
               this.loadPreviews();
            }
         }
      }
      
      public function setChatType(chatType:Object) : void
      {
         this.chatType = chatType;
      }
      
      public function loadPreviews() : void
      {
         var language:String;
         var queueCount:int;
         var i:int;
         var filepath:String;
         var filenameOrig:String;
         var filenameParts:Array;
         var filename:String;
         var fileStorage:File;
         var fileLocal:File;
         if(!app.backgroundloadsModel.hasGalleryFinishedLoading(chatType.gallery_group_id))
         {
            app.log("loadPreviews NOT finished loading");
            this.startBgLoad();
            return;
         }
         language = app.settingsModel.getLangugeString();
         this.medias = app.galleriesModel.getAvailableGalleriesByGroup(chatType.gallery_group_id);
         queueCount = 0;
         for(i = 0; i < this.medias.length; )
         {
            this.medias[i].is_unlocked ||= this.hasFlatrate;
            if(this.medias[i].filename_preview != null && this.medias[i].filename_preview != "null" && this.medias[i].filename_preview != "")
            {
               filepath = this.medias[i].filepath;
               filenameOrig = this.medias[i].filename_preview;
               filenameParts = filenameOrig.split(".");
               filename = language != "de" ? filenameParts[0] + "_" + language : filenameParts[0];
               if(!app.assets.checkStandaloneTextureName(filename) === true)
               {
                  if(language != "de")
                  {
                     filename = filenameParts[0] + "_" + language;
                     fileLocal = File.applicationDirectory.resolvePath("assets/picture/" + language + "/" + filename + ".jpg");
                  }
                  if(language == "de" || fileLocal == null || !fileLocal.exists)
                  {
                     filename = filenameParts[0];
                     fileLocal = File.applicationDirectory.resolvePath("assets/picture/" + filename + ".jpg");
                  }
                  if((fileLocal == null || !fileLocal.exists) && language != "de")
                  {
                     filename = filenameParts[0] + "_" + language;
                     fileStorage = File.applicationStorageDirectory.resolvePath("assets" + filepath + "" + language + "/" + filename + ".jpg");
                  }
                  if((fileLocal == null || !fileLocal.exists) && (language == "de" || fileStorage == null || !fileStorage.exists))
                  {
                     filename = filenameParts[0];
                     fileStorage = File.applicationStorageDirectory.resolvePath("assets" + filepath + "" + filename + ".jpg");
                  }
               }
               if(fileLocal != null && Boolean(fileLocal.exists))
               {
                  app.assets.enqueue(fileLocal);
                  queueCount++;
               }
               else if(fileStorage != null && Boolean(fileStorage.exists))
               {
                  app.assets.enqueue(fileStorage);
                  queueCount++;
               }
               else
               {
                  app.log("GalleryDetails file not found! " + this.medias[i].filename_preview);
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
                     setGallery();
                  }
                  catch(e:Error)
                  {
                  }
               };
            })());
         }
         else
         {
            setGallery();
         }
      }
      
      public function unloadContent() : void
      {
         while(galleryContent.numChildren > 0)
         {
            galleryContent.removeChildAt(0);
         }
      }
      
      public function setGallery() : void
      {
         var entry:GalleryEntryDetails = null;
         var i:Number = NaN;
         this.unloadContent();
         var y:Number = 0;
         var x:Number = 0;
         for(i = 0; i < medias.length; )
         {
            entry = new GalleryEntryDetails(medias[i]);
            entry.x = x;
            entry.y = y;
            entry.addEventListener("mediaEntryClicked",onGalleryEntryClicked);
            galleryContent.addChild(entry);
            x += entry.width + 20 * app.config.stageScaleX;
            if((i + 1) % 4 == 0)
            {
               x = 0;
               y += entry.height + 20 * app.config.stageScaleX;
            }
            i++;
         }
         if(galleryContent.numChildren == 0)
         {
            galleryNone = new Label();
            galleryNone.width = app.config.stageWidth;
            galleryNone.x = 0;
            galleryNone.y = 0;
            galleryNone.text = app.langModel.getLang("Keine Galerie-Einträge gefunden");
            galleryNone.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",24 * app.config.stageScaleY,16777215,"left",-4);
            galleryNone.textRendererProperties.wordWrap = false;
            galleryNone.touchable = false;
            galleryContent.addChild(galleryNone);
         }
         app.dispatchBgLoadFinished();
      }
      
      private function startBgLoad() : void
      {
         app.log("Gallery startBgLoad " + chatType.gallery_group_id);
         bgloadWrapper = new BgloadWrapper(chatType.gallery_group_id,"gallery",function(success:Boolean):void
         {
            finishBgLoad(success);
         });
         app.addOverlay(bgloadWrapper);
         TweenMax.fromTo(bgloadWrapper,0.4,{"alpha":0},{
            "alpha":1,
            "onComplete":function():void
            {
               bgloadWrapper.startBgload();
            }
         });
      }
      
      private function finishBgLoad(success:Boolean) : void
      {
         TweenMax.fromTo(bgloadWrapper,0.4,{"alpha":1},{
            "alpha":0,
            "onComplete":bgloadWrapperHidden,
            "onCompleteParams":[success]
         });
      }
      
      private function bgloadWrapperHidden(success:Boolean) : void
      {
         if(bgloadWrapper != null)
         {
            app.removeOverlay(bgloadWrapper);
            bgloadWrapper = null;
         }
         if(success)
         {
            loadPreviews();
         }
      }
      
      public function positionItems() : void
      {
         galleryContent.x = 30 * app.config.stageScaleX;
         galleryContent.y = galleryTitle.y + galleryTitle.height + 15 * app.config.stageScaleY;
         galleryLine.y = galleryContent.y + galleryContent.height + 30 * app.config.stageScaleY;
      }
      
      private function onGalleryEntryClicked(evt:Event) : void
      {
         if(!this.is_clickable)
         {
            return;
         }
         var entry:GalleryEntryDetails = GalleryEntryDetails(evt.currentTarget);
         latestClickedGalleryEntry = entry;
         var premium_active:int = int(app.settingsModel.getSetting("premium_galleries"));
         var premium:Boolean = app.settingsModel.hasPremium();
         if(premium_active == 1 && entry.media.is_unlocked == 0 && !premium)
         {
            app.showPaymentOverlay("default",true);
            return;
         }
         entry.showContent();
         app.playSound("click");
      }
      
      private function onGalleryUnlockConfirm(type:String) : void
      {
         var galleryflat:Object = null;
         if(type == "ad")
         {
            if(!app.adsActive() || !app.isAdReady("galleryentry"))
            {
               app.showPopup(app.langModel.getLang("ads_error_novideo"),"info");
            }
            else
            {
               app.settingsModel.saveEvent({
                  "kind":"galleryentry_ad",
                  "entry":latestClickedGalleryEntry.media.id
               });
               app.addEventListener("adHasBeenFinished",onUnlockGalleryEntry);
               app.playAd("galleryentry");
            }
         }
         else if(type == "buy")
         {
            if(false)
            {
               app.settingsModel.setSetting("galleryflat",1);
               app.dispatchGalleryFlatUpdate();
            }
            else
            {
               galleryflat = app.inAppModel.getGalleryFlatrate();
               if(galleryflat != null)
               {
                  app.inAppModel.initPurchase(galleryflat.identifier);
               }
            }
         }
         else if(type == "restore")
         {
            app.inAppModel.startRestore();
         }
      }
      
      private function onUnlockGalleryEntry(evt:Event = null) : void
      {
         app.removeEventListener("adHasBeenFinished",onUnlockGalleryEntry);
         if(latestClickedGalleryEntry == null)
         {
            return;
         }
         if(evt == null || evt.data.result == "success")
         {
            latestClickedGalleryEntry.media.is_unlocked = 1;
            app.galleriesModel.save(latestClickedGalleryEntry.media);
            latestClickedGalleryEntry.setUnlocked();
         }
      }
      
      public function setClickable(bool:Boolean) : void
      {
         this.is_clickable = bool;
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         app.removeEventListener("galleryFlatAvailable",checkFlatrate);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

