package de.sponsorads.thesign.view.components.contactdetails
{
   import com.greensock.TweenMax;
   import de.sponsorads.thesign.view.MainView;
   import starling.display.Image;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   import starling.filters.BlurFilter;
   import starling.filters.PixelateFilter;
   
   public class GalleryEntryDetails extends MainView
   {
      
      public static const ENTRY_CLICKED:String = "mediaEntryClicked";
      
      public var media:Object;
      
      public var chatType:Object;
      
      private var premium:Image;
      
      private var preview:Image;
      
      public function GalleryEntryDetails(media:Object)
      {
         super();
         this.media = media;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         chatType = app.chatTypesModel.getTypeByGalleryGroupId(media.gallery_group_id);
         this.setPreview();
         this.addEventListener("touch",touchHandler);
      }
      
      private function setPreview() : void
      {
         if(preview != null && contains(preview))
         {
            TweenMax.to(this,0.3,{
               "alpha":0,
               "onComplete":setPreviewFinished
            });
         }
         else
         {
            this.setPreviewFinished();
         }
      }
      
      private function setPreviewFinished() : void
      {
         var filenameOrig:String = null;
         var filename:String = null;
         var pixelate:PixelateFilter = null;
         var previewType:String = String(app.settingsModel.getSetting("gallery_preview_type"));
         if(preview != null && contains(preview))
         {
            removeChild(preview);
         }
         if(premium != null && contains(premium))
         {
            removeChild(premium);
         }
         var premiumState:Boolean = app.settingsModel.hasPremium();
         var isUnlocked:Boolean = premiumState || media.is_unlocked == 1;
         var language:String = app.settingsModel.getLangugeString();
         if(isUnlocked && this.media.filename_preview_premium != null && this.media.filename_preview_premium != "null" && this.media.filename_preview_premium != "")
         {
            filenameOrig = this.media.filename_preview_premium;
         }
         else
         {
            filenameOrig = this.media.filename_preview;
         }
         var filenameParts:Array = filenameOrig.split(".");
         if(language != "de" && this.media.lang != "default")
         {
            filename = filenameParts[0] + "_" + language;
         }
         else
         {
            filename = filenameParts[0];
         }
         if(!isUnlocked && (previewType == null || previewType == "default") || app.assets.checkStandaloneTextureName(filename) === false)
         {
            filename = "gallery_locked_preview";
         }
         preview = app.assets.getTextureAsImage(filename);
         preview.width = 130 * app.config.stageScaleX;
         preview.height = 130 * app.config.stageScaleX;
         addChild(preview);
         if(!isUnlocked)
         {
            if(previewType == "pixelate")
            {
               pixelate = new PixelateFilter();
               pixelate.sizeX = 5;
               pixelate.sizeY = 5;
               preview.filter = pixelate;
            }
            else if(previewType == "blur")
            {
               preview.filter = new BlurFilter(3,3);
            }
            if(filename != "gallery_locked_preview")
            {
               premium = app.assets.getTextureAsImage("star_icon");
               premium.width = 36 * app.config.stageScaleY;
               premium.height = 36 * app.config.stageScaleY;
               addChild(premium);
               premium.alignPivot("right","top");
               premium.x = preview.x + preview.width - 5 * app.config.stageScaleY;
               premium.y = 5 * app.config.stageScaleY;
            }
         }
         TweenMax.fromTo(this,0.2,{"alpha":0},{
            "delay":0.2,
            "alpha":1
         });
      }
      
      private function touchHandler(evt:TouchEvent) : void
      {
         var touch:Touch = evt.getTouch(this);
         if(touch != null)
         {
            if(touch.phase != "hover")
            {
               if(touch.phase == "ended")
               {
                  this.dispatchEventWith("mediaEntryClicked",false,null);
               }
            }
         }
      }
      
      public function showContent() : void
      {
         var pictureData:Object = null;
         app.log("Media showContent " + media.kind + " " + media.filepath + " " + media.filename);
         if(media.filetype == "video")
         {
            app.playVideo(media.filename,null,false,false,false);
         }
         else if(media.filename != null && media.filename != "")
         {
            pictureData = {
               "filepath":media.filepath,
               "filename":media.filename,
               "scale_type":"vertical",
               "description":media.description
            };
            app.showFullscreenPicture(pictureData,100,100);
         }
      }
      
      public function setUnlocked() : void
      {
         this.media.is_unlocked = 1;
         this.setPreview();
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         this.removeEventListener("touch",touchHandler);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

