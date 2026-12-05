package de.sponsorads.thesign.view.components.contactdetails
{
   import com.greensock.TweenMax;
   import de.sponsorads.thesign.view.MainView;
   import flash.net.URLRequest;
   import flash.net.navigateToURL;
   import starling.display.Image;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   import starling.filters.RadialBlurFilter;
   
   public class MediaEntryDetails extends MainView
   {
      
      public static const ENTRY_CLICKED:String = "mediaEntryClicked";
      
      public var media:Object;
      
      public var chatType:Object;
      
      private var premium:Image;
      
      private var preview:Image;
      
      public function MediaEntryDetails(media:Object)
      {
         super();
         this.media = media;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         chatType = app.chatTypesModel.getTypeById(media.chat_type_id);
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
         var filename:String = null;
         var blur:RadialBlurFilter = null;
         if(preview != null && contains(preview))
         {
            removeChild(preview);
         }
         if(premium != null && contains(premium))
         {
            removeChild(premium);
         }
         var language:String = app.settingsModel.getLangugeString();
         var filenameOrig:String = this.media.filename_preview;
         var filenameParts:Array = filenameOrig.split(".");
         var lang:String = app.backgroundloadsModel.getLangOfFile(filenameOrig + ".jpg");
         if(language != "de" && lang != "default")
         {
            filename = filenameParts[0] + "_" + language;
         }
         else
         {
            filename = filenameParts[0];
         }
         if(app.assets.checkStandaloneTextureName(filename) === true)
         {
            preview = app.assets.getTextureAsImage(filename);
         }
         else
         {
            preview = app.assets.getTextureAsImage("gallery_locked_preview");
         }
         preview.width = 130 * app.config.stageScaleX;
         preview.height = 130 * app.config.stageScaleX;
         addChild(preview);
         var premium_active:int = int(app.settingsModel.getSetting("premium_media"));
         var premiumBought:Boolean = app.settingsModel.hasPremium();
         if(premium_active == 1 && media.is_premium == 1)
         {
            if(media.is_unlocked != 1 && !premiumBought)
            {
               blur = new RadialBlurFilter(10,10,0.35);
               preview.filter = blur;
            }
            premium = app.assets.getTextureAsImage("star_icon");
            premium.width = 36 * app.config.stageScaleY;
            premium.height = 36 * app.config.stageScaleY;
            addChild(premium);
            premium.alignPivot("right","bottom");
            premium.x = preview.x + preview.width - 5 * app.config.stageScaleY;
            premium.y = preview.y + preview.height - 5 * app.config.stageScaleY;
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
         switch(media.kind)
         {
            case "picture":
               if(media.filename != null && media.filename != "")
               {
                  pictureData = {
                     "filename":media.filename,
                     "scale_type":"vertical"
                  };
                  app.showFullscreenPicture(pictureData,100,100);
               }
               break;
            case "video":
               if(media.filename != null && media.filename != "")
               {
                  app.playVideo(media.filename,null,false);
               }
               break;
            case "audio":
               if(media.filename != null && media.filename != "")
               {
                  app.startAudioplayer({"nodePayload":{"filename":media.filename}});
               }
               break;
            case "call":
               if(media.filename != null && media.filename != "")
               {
                  app.startPhoneCall({"nodePayload":{
                     "filename":media.filename,
                     "name_anruf":media.name_anruf,
                     "avatar_anruf":media.avatar_anruf
                  }});
               }
               break;
            case "link":
               if(media.filename != null && media.filename != "")
               {
                  navigateToURL(new URLRequest(app.langModel.getLang(media.filename)));
               }
         }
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

