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
      
      private function onAddedToStage(param1:Event) : void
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
      
      public function checkFlatrate(param1:Event = null) : void
      {
         var _loc2_:Boolean = app.settingsModel.hasPremium();
         if(!this.hasFlatrate && _loc2_)
         {
            this.hasFlatrate = _loc2_;
            if(param1 != null)
            {
               this.loadPreviews();
            }
         }
      }
      
      public function setChatType(param1:Object) : void
      {
         this.chatType = param1;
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
         i = 0;
         while(i < this.medias.length)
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
                  queueCount = queueCount + 1;
               }
               else if(fileStorage != null && Boolean(fileStorage.exists))
               {
                  app.assets.enqueue(fileStorage);
                  queueCount = queueCount + 1;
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
         var _loc1_:GalleryEntryDetails = null;
         var _loc4_:Number = NaN;
         this.unloadContent();
         var _loc3_:Number = 0;
         var _loc2_:Number = 0;
         _loc4_ = 0;
         while(_loc4_ < medias.length)
         {
            _loc1_ = new GalleryEntryDetails(medias[_loc4_]);
            _loc1_.x = _loc2_;
            _loc1_.y = _loc3_;
            _loc1_.addEventListener("mediaEntryClicked",onGalleryEntryClicked);
            galleryContent.addChild(_loc1_);
            _loc2_ += _loc1_.width + 20 * app.config.stageScaleX;
            if((_loc4_ + 1) % 4 == 0)
            {
               _loc2_ = 0;
               _loc3_ += _loc1_.height + 20 * app.config.stageScaleX;
            }
            _loc4_++;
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
         bgloadWrapper = new BgloadWrapper(chatType.gallery_group_id,"gallery",function(param1:Boolean):void
         {
            finishBgLoad(param1);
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
      
      private function finishBgLoad(param1:Boolean) : void
      {
         TweenMax.fromTo(bgloadWrapper,0.4,{"alpha":1},{
            "alpha":0,
            "onComplete":bgloadWrapperHidden,
            "onCompleteParams":[param1]
         });
      }
      
      private function bgloadWrapperHidden(param1:Boolean) : void
      {
         if(bgloadWrapper != null)
         {
            app.removeOverlay(bgloadWrapper);
            bgloadWrapper = null;
         }
         if(param1)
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
      
      private function onGalleryEntryClicked(param1:Event) : void
      {
         if(!this.is_clickable)
         {
            return;
         }
         var _loc2_:GalleryEntryDetails = GalleryEntryDetails(param1.currentTarget);
         latestClickedGalleryEntry = _loc2_;
         var _loc3_:int = int(app.settingsModel.getSetting("premium_galleries"));
         var _loc4_:Boolean = app.settingsModel.hasPremium();
         if(_loc3_ == 1 && _loc2_.media.is_unlocked == 0 && !_loc4_)
         {
            app.showPaymentOverlay("default",true);
            return;
         }
         _loc2_.showContent();
         app.playSound("click");
      }
      
      private function onGalleryUnlockConfirm(param1:String) : void
      {
         var _loc2_:Object = null;
         if(param1 == "ad")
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
         else if(param1 == "buy")
         {
            _loc2_ = app.inAppModel.getGalleryFlatrate();
            if(_loc2_ != null)
            {
               app.inAppModel.initPurchase(_loc2_.identifier);
            }
         }
         else if(param1 == "restore")
         {
            app.inAppModel.startRestore();
         }
      }
      
      private function onUnlockGalleryEntry(param1:Event = null) : void
      {
         app.removeEventListener("adHasBeenFinished",onUnlockGalleryEntry);
         if(latestClickedGalleryEntry == null)
         {
            return;
         }
         if(param1 == null || param1.data.result == "success")
         {
            latestClickedGalleryEntry.media.is_unlocked = 1;
            app.galleriesModel.save(latestClickedGalleryEntry.media);
            latestClickedGalleryEntry.setUnlocked();
         }
      }
      
      public function setClickable(param1:Boolean) : void
      {
         this.is_clickable = param1;
      }
      
      private function onRemovedFromStage(param1:Event) : void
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

