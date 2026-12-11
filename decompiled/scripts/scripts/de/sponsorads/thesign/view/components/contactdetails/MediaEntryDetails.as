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
      
      public function MediaEntryDetails(param1:Object)
      {
         super();
         this.media = param1;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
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
         var _loc2_:String = null;
         var _loc4_:RadialBlurFilter = null;
         if(preview != null && contains(preview))
         {
            removeChild(preview);
         }
         if(premium != null && contains(premium))
         {
            removeChild(premium);
         }
         var _loc5_:String = app.settingsModel.getLangugeString();
         var _loc6_:String = this.media.filename_preview;
         var _loc8_:Array = _loc6_.split(".");
         var _loc7_:String = app.backgroundloadsModel.getLangOfFile(_loc6_ + ".jpg");
         if(_loc5_ != "de" && _loc7_ != "default")
         {
            _loc2_ = _loc8_[0] + "_" + _loc5_;
         }
         else
         {
            _loc2_ = _loc8_[0];
         }
         if(app.assets.checkStandaloneTextureName(_loc2_) === true)
         {
            preview = app.assets.getTextureAsImage(_loc2_);
         }
         else
         {
            preview = app.assets.getTextureAsImage("gallery_locked_preview");
         }
         preview.width = 130 * app.config.stageScaleX;
         preview.height = 130 * app.config.stageScaleX;
         addChild(preview);
         var _loc3_:int = int(app.settingsModel.getSetting("premium_media"));
         var _loc1_:Boolean = app.settingsModel.hasPremium();
         if(_loc3_ == 1 && media.is_premium == 1)
         {
            if(media.is_unlocked != 1 && !_loc1_)
            {
               _loc4_ = new RadialBlurFilter(10,10,0.35);
               preview.filter = _loc4_;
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
         switch(media.kind)
         {
            case "picture":
               if(media.filename != null && media.filename != "")
               {
                  _loc1_ = {
                     "filename":media.filename,
                     "scale_type":"vertical"
                  };
                  app.showFullscreenPicture(_loc1_,100,100);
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

