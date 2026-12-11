package de.sponsorads.thesign.view.components
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   
   public class GalleryEntry extends MainView
   {
      
      public static const COLOR_HOVER:uint = 15132390;
      
      public static const COLOR_NORMAL:uint = 16777215;
      
      public static const ENTRY_CLICKED:String = "mediaEntryClicked";
      
      private var bg:Image;
      
      private var avatar:Image;
      
      private var title:Label;
      
      private var desc:Label;
      
      private var line:Image;
      
      private var icon:Image;
      
      private var currentColor:uint = 16777215;
      
      public var media:Object;
      
      public var chatType:Object;
      
      public function GalleryEntry(param1:Object)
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
         bg = app.assets.getTextureAsImage("bg_clear");
         bg.x = 0;
         bg.y = 0;
         bg.alpha = 0;
         addChild(bg);
         this.setAvatar();
         this.setIcon();
         title = new Label();
         title.width = app.config.stageWidth;
         title.x = avatar.x + avatar.width + 20 * app.config.stageScaleY;
         title.text = app.langModel.getLang(this.chatType.name);
         title.textRendererProperties.wordWrap = false;
         title.touchable = false;
         addChild(title);
         desc = new Label();
         desc.x = title.x;
         desc.text = app.langModel.getLang(media.title);
         desc.touchable = false;
         addChild(desc);
         line = app.assets.getTextureAsImage("line2");
         line.width = 490 * app.config.stageScaleY;
         line.height = Math.max(1,1 * app.config.stageScaleY);
         line.x = title.x;
         line.y = avatar.y + avatar.height + 20 * app.config.stageScaleY;
         addChild(line);
         bg.width = app.config.stageWidth;
         bg.height = height;
         bg.color = currentColor;
         this.addEventListener("touch",touchHandler);
         app.chatTypesModel.addEventListener("chatTypeAvatarHasBeenChanged",setAvatar);
         updateState();
      }
      
      public function setAvatar(param1:Event = null) : void
      {
         if(param1 && param1.data.chattype_id != this.chatType.id)
         {
            return;
         }
         setAvatarFinished();
      }
      
      private function setAvatarFinished() : void
      {
         if(avatar && this.contains(avatar))
         {
            this.removeChild(avatar);
         }
         avatar = app.assets.getTextureAsImage("avatar_" + this.chatType.avatar);
         if(avatar == null)
         {
            avatar = app.assets.getTextureAsImage("trans");
         }
         avatar.width = 100 * app.config.stageScaleY;
         avatar.height = 100 * app.config.stageScaleY;
         avatar.x = 20 * app.config.stageScaleY;
         avatar.y = 23 * app.config.stageScaleY;
         addChild(avatar);
      }
      
      public function updateState() : void
      {
         title.y = 30 * app.config.stageScaleY;
         desc.y = title.y + 48 * app.config.stageScaleY;
         desc.width = app.config.stageWidth * 0.56;
         desc.textRendererProperties.wordWrap = false;
         desc.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",30 * app.config.stageScaleY,8092539,"left",-2);
         title.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-bold",35 * app.config.stageScaleY,2039583,"left",-2);
      }
      
      public function setUnlocked() : void
      {
         this.media.is_unlocked = 1;
         this.setIcon();
      }
      
      private function setIcon() : void
      {
         var _loc1_:String = null;
         if(icon != null)
         {
            this.removeChild(icon);
            icon = null;
         }
         if(media.is_unlocked == 0)
         {
            _loc1_ = "media_picture_locked";
         }
         else
         {
            _loc1_ = "media_picture";
         }
         icon = app.assets.getTextureAsImage(_loc1_);
         icon.width = 65 * app.config.stageScaleY;
         icon.height = 50 * app.config.stageScaleY;
         icon.y = 60 * app.config.stageScaleY;
         addChildAt(icon,1);
         icon.alignPivot("right","top");
         icon.x = app.config.stageWidth - 30 * app.config.stageScaleY;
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
         if(media.filename != null && media.filename != "")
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
      
      public function show() : void
      {
         this.visible = true;
      }
      
      public function hide() : void
      {
         this.visible = false;
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         app.chatTypesModel.removeEventListener("chatTypeAvatarHasBeenChanged",setAvatar);
         this.removeEventListener("touch",touchHandler);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

