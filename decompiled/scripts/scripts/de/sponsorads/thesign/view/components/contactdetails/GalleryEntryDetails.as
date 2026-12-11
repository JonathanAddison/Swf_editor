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
      
      public function GalleryEntryDetails(param1:Object)
      {
         super();
         this.media = param1;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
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
         var _loc7_:String = null;
         var _loc2_:String = null;
         var _loc3_:PixelateFilter = null;
         var _loc6_:String = String(app.settingsModel.getSetting("gallery_preview_type"));
         if(preview != null && contains(preview))
         {
            removeChild(preview);
         }
         if(premium != null && contains(premium))
         {
            removeChild(premium);
         }
         var _loc1_:Boolean = app.settingsModel.hasPremium();
         var _loc4_:Boolean = _loc1_ || media.is_unlocked == 1;
         var _loc5_:String = app.settingsModel.getLangugeString();
         if(_loc4_ && this.media.filename_preview_premium != null && this.media.filename_preview_premium != "null" && this.media.filename_preview_premium != "")
         {
            _loc7_ = this.media.filename_preview_premium;
         }
         else
         {
            _loc7_ = this.media.filename_preview;
         }
         var _loc8_:Array = _loc7_.split(".");
         if(_loc5_ != "de" && this.media.lang != "default")
         {
            _loc2_ = _loc8_[0] + "_" + _loc5_;
         }
         else
         {
            _loc2_ = _loc8_[0];
         }
         if(!_loc4_ && (_loc6_ == null || _loc6_ == "default") || app.assets.checkStandaloneTextureName(_loc2_) === false)
         {
            _loc2_ = "gallery_locked_preview";
         }
         preview = app.assets.getTextureAsImage(_loc2_);
         preview.width = 130 * app.config.stageScaleX;
         preview.height = 130 * app.config.stageScaleX;
         addChild(preview);
         if(!_loc4_)
         {
            if(_loc6_ == "pixelate")
            {
               _loc3_ = new PixelateFilter();
               _loc3_.sizeX = 5;
               _loc3_.sizeY = 5;
               preview.filter = _loc3_;
            }
            else if(_loc6_ == "blur")
            {
               preview.filter = new BlurFilter(3,3);
            }
            if(_loc2_ != "gallery_locked_preview")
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
      
      private function touchHandler(param1:TouchEvent) : void
      {
         var _loc2_:Touch = param1.getTouch(this);
         if(_loc2_ != null)
         {
            if(_loc2_.phase != "hover")
            {
               if(_loc2_.phase == "ended")
               {
                  this.dispatchEventWith("mediaEntryClicked",false,null);
               }
            }
         }
      }
      
      public function showContent() : void
      {
         var _loc1_:Object = null;
         app.log("Media showContent " + media.kind + " " + media.filepath + " " + media.filename);
         if(media.filetype == "video")
         {
            app.playVideo(media.filename,null,false,false,false);
         }
         else if(media.filename != null && media.filename != "")
         {
            _loc1_ = {
               "filepath":media.filepath,
               "filename":media.filename,
               "scale_type":"vertical",
               "description":media.description
            };
            app.showFullscreenPicture(_loc1_,100,100);
         }
      }
      
      public function setUnlocked() : void
      {
         this.media.is_unlocked = 1;
         this.setPreview();
      }
      
      private function onRemovedFromStage(param1:Event) : void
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

