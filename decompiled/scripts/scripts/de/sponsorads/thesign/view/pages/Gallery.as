package de.sponsorads.thesign.view.pages
{
   import com.greensock.TweenLite;
   import com.greensock.TweenMax;
   import de.sponsorads.thesign.view.components.BgloadWrapper;
   import de.sponsorads.thesign.view.components.GalleryEntry;
   import de.sponsorads.thesign.view.components.PageContent;
   import de.sponsorads.thesign.view.components.header.BackButton;
   import de.sponsorads.thesign.view.components.header.Header;
   import feathers.controls.Label;
   import feathers.controls.ScrollBar;
   import feathers.controls.ScrollContainer;
   import feathers.controls.text.BitmapFontTextRenderer;
   import feathers.core.ITextRenderer;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.DisplayObject;
   import starling.display.Image;
   import starling.events.Event;
   
   public class Gallery extends Page implements IPage
   {
      
      private var header:Header;
      
      private var content:PageContent;
      
      private var bgloadWrapper:BgloadWrapper;
      
      private var backBtn:BackButton;
      
      private var headerTitle:Label;
      
      private var latestClickedEntry:GalleryEntry;
      
      private var chatType:Object;
      
      private var scrollimage:Image;
      
      public var listContainer:ScrollContainer;
      
      private var nomediaLabel:Label;
      
      private var maxHeight:Number = 0;
      
      private const LIST_REFRESH:int = 6;
      
      private var current_refresh_val:int = 0;
      
      public function Gallery()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         var event:Event = param1;
         this.removeEventListener("addedToStage",onAddedToStage);
         content = new PageContent();
         content.x = 0;
         content.y = 0;
         addChild(content);
         content.setBg("bg_chat",false,true);
         header = new Header();
         header.x = 0;
         header.y = 0;
         addChild(header);
         backBtn = new BackButton();
         backBtn.x = 20;
         backBtn.y = header.safeSpace;
         header.addChild(backBtn);
         backBtn.setLabel("Chat");
         headerTitle = new Label();
         headerTitle.width = app.config.stageWidth;
         headerTitle.x = 0;
         headerTitle.y = header.safeSpace + 30 * app.config.stageScaleY;
         headerTitle.text = app.langModel.getLang("Gallery");
         headerTitle.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",33 * app.config.stageScaleY,16777215,"center",-4);
         headerTitle.textRendererProperties.wordWrap = false;
         headerTitle.touchable = false;
         header.addChild(headerTitle);
         content.y = header.y + header.height - 11 * app.config.stageScaleY;
         nomediaLabel = new Label();
         nomediaLabel.width = app.config.stageWidth;
         nomediaLabel.x = 0;
         nomediaLabel.y = app.config.stageWidth * 0.3 - 100 * app.config.stageScaleY;
         nomediaLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         nomediaLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",36 * app.config.stageScaleY,16777215,"center",7);
         nomediaLabel.textRendererProperties.wordWrap = true;
         nomediaLabel.text = app.langModel.getLang(app.langModel.getLang("no_entries"));
         nomediaLabel.touchable = false;
         content.addChild(nomediaLabel);
         nomediaLabel.validate();
         scrollimage = app.assets.getTextureAsImage("scrollbar");
         scrollimage.width = 7 * app.config.stageScaleX;
         scrollimage.height = 169 * app.config.stageScaleY;
         listContainer = new ScrollContainer();
         listContainer.isChildFocusEnabled = true;
         listContainer.decelerationRate = 0.99;
         listContainer.hasElasticEdges = true;
         listContainer.minimumDragDistance = 0.34;
         listContainer.minimumPageThrowVelocity = 3;
         listContainer.throwElasticity = 0.05;
         listContainer.width = app.config.stageWidth - 3;
         listContainer.x = 0;
         listContainer.y = -(19 * app.config.stageScaleY);
         listContainer.horizontalScrollPolicy = "off";
         listContainer.verticalScrollPolicy = "on";
         listContainer.verticalScrollBarFactory = function():ScrollBar
         {
            var _loc1_:ScrollBar = new ScrollBar();
            _loc1_.direction = "vertical";
            _loc1_.trackLayoutMode = "single";
            _loc1_.thumbProperties.defaultSkin = scrollimage;
            _loc1_.thumbProperties.downSkin = scrollimage;
            _loc1_.thumbProperties.height = scrollimage.height;
            return _loc1_;
         };
         listContainer.addEventListener("enterFrame",onScrolling);
         listContainer.addEventListener("scrollComplete",onScrollComplete);
         content.addChild(listContainer);
         this.setMaxHeight();
         this.addEventListener("hideIsFinished",hideFinished);
         this.visible = false;
      }
      
      public function setMedia() : void
      {
         var _loc2_:GalleryEntry = null;
         var _loc4_:Number = NaN;
         app.log("setGallery " + chatType.id + " ; " + chatType.gallery_group_id);
         while(listContainer.numChildren > 0)
         {
            listContainer.removeChildAt(0);
         }
         if(!app.backgroundloadsModel.hasGalleryFinishedLoading(chatType.gallery_group_id))
         {
            app.log("setGallery NOT finished loading");
            this.startBgLoad();
            return;
         }
         app.log("setGallery finished loading");
         var _loc1_:Array = app.galleriesModel.getAvailableGalleriesByGroup(chatType.gallery_group_id);
         var _loc3_:Number = 15 * app.config.stageScaleY;
         _loc4_ = 0;
         while(_loc4_ < _loc1_.length)
         {
            _loc2_ = new GalleryEntry(_loc1_[_loc4_]);
            _loc2_.x = 0;
            _loc2_.y = _loc3_;
            _loc2_.addEventListener("mediaEntryClicked",onListEntryClicked);
            listContainer.addChild(_loc2_);
            _loc3_ += _loc2_.height;
            _loc4_++;
         }
         if(listContainer.numChildren > 0)
         {
            nomediaLabel.visible = false;
         }
         TweenLite.to(this,0,{
            "delay":0.01,
            "onComplete":this.refreshList
         });
      }
      
      private function startBgLoad() : void
      {
         app.log("Gallery startBgLoad " + chatType.gallery_group_id);
         bgloadWrapper = new BgloadWrapper(chatType.gallery_group_id,"gallery",finishBgLoad);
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
         app.log("Gallery finishBgLoad. Success: " + param1);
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
            setMedia();
         }
      }
      
      private function onListEntryClicked(param1:Event) : void
      {
         app.log("onListEntryClicked " + listContainer.isScrolling);
         if(listContainer.isScrolling)
         {
            return;
         }
         var _loc2_:GalleryEntry = GalleryEntry(param1.currentTarget);
         latestClickedEntry = _loc2_;
         if(_loc2_.media.is_unlocked == 0)
         {
            app.showPopup(app.langModel.getLang("galleryphoto_unlock"),"choice",onUnlockConfirm);
            return;
         }
         _loc2_.showContent();
         app.playSound("click");
      }
      
      private function onUnlockConfirm(param1:Boolean) : void
      {
         if(param1)
         {
            if(app.isAdReady("galleryentry"))
            {
               app.settingsModel.saveEvent({
                  "kind":"galleryentry_ad",
                  "entry":latestClickedEntry.media.id
               });
               app.addEventListener("adHasBeenFinished",onUnlockEntry);
               app.playAd("galleryentry");
            }
            else
            {
               onUnlockEntry();
            }
         }
      }
      
      private function onUnlockEntry(param1:Event = null) : void
      {
         app.removeEventListener("adHasBeenFinished",onUnlockEntry);
         if(latestClickedEntry == null)
         {
            return;
         }
         if(param1 == null || param1.data.result == "success")
         {
            latestClickedEntry.media.is_unlocked = 1;
            app.galleriesModel.save(latestClickedEntry.media);
            latestClickedEntry.setUnlocked();
         }
      }
      
      public function setChatType(param1:Object) : void
      {
         this.chatType = param1;
         backBtn.setLabel(app.langModel.getLang(param1.name));
         this.setMedia();
      }
      
      private function onScrollComplete(param1:Event) : void
      {
         if(!this.scrollimage.visible)
         {
            this.scrollimage.alpha = 0;
            this.scrollimage.visible = true;
            TweenLite.to(this.scrollimage,0,{
               "delay":0.2,
               "alpha":1
            });
         }
         refreshList();
      }
      
      private function onScrolling(param1:Event) : void
      {
         if(!listContainer.isScrolling)
         {
            return;
         }
         this.current_refresh_val++;
         if(this.current_refresh_val < 6)
         {
            return;
         }
         this.refreshList();
      }
      
      public function refreshList() : void
      {
         var _loc5_:Number = NaN;
         var _loc1_:DisplayObject = null;
         listContainer.validate();
         this.current_refresh_val = 0;
         var _loc2_:Number = listContainer.verticalScrollPosition + listContainer.height;
         var _loc3_:int = listContainer.numChildren;
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            _loc1_ = listContainer.getChildAt(_loc4_);
            _loc5_ = _loc1_.y + _loc1_.height;
            if(_loc1_.visible == true && (_loc1_.y > _loc2_ || _loc5_ < listContainer.verticalScrollPosition))
            {
               GalleryEntry(_loc1_).hide();
            }
            else if(_loc1_.visible == false && _loc5_ >= listContainer.verticalScrollPosition && _loc1_.y <= _loc2_)
            {
               GalleryEntry(_loc1_).show();
            }
            _loc4_++;
         }
      }
      
      public function setMaxHeight() : void
      {
         this.maxHeight = app.config.stageHeight - (header.y + header.height);
         listContainer.y = -(19 * app.config.stageScaleY);
         listContainer.height = this.maxHeight + 28 * app.config.stageScaleY;
         listContainer.validate();
      }
      
      override public function show(param1:String = "none") : void
      {
         backBtn.addEventListener("backClicked",onGoBack);
         super.show(param1);
      }
      
      override public function hide(param1:String = "none") : void
      {
         backBtn.removeEventListener("backClicked",onGoBack);
         super.hide(param1);
      }
      
      private function hideFinished(param1:Event) : void
      {
         this.visible = false;
      }
      
      private function onGoBack(param1:Event) : void
      {
         backBtn.removeEventListener("backClicked",onGoBack);
         app.playSound("click");
         app.pushContactDetails(chatType);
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

