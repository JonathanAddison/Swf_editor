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
      
      private function onAddedToStage(event:Event) : void
      {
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
            var scrollBar:ScrollBar = new ScrollBar();
            scrollBar.direction = "vertical";
            scrollBar.trackLayoutMode = "single";
            scrollBar.thumbProperties.defaultSkin = scrollimage;
            scrollBar.thumbProperties.downSkin = scrollimage;
            scrollBar.thumbProperties.height = scrollimage.height;
            return scrollBar;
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
         var entry:GalleryEntry = null;
         var i:Number = NaN;
         for(app.log("setGallery " + chatType.id + " ; " + chatType.gallery_group_id); listContainer.numChildren > 0; )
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
         var medias:Array = app.galleriesModel.getAvailableGalleriesByGroup(chatType.gallery_group_id);
         var y:Number = 15 * app.config.stageScaleY;
         for(i = 0; i < medias.length; )
         {
            entry = new GalleryEntry(medias[i]);
            entry.x = 0;
            entry.y = y;
            entry.addEventListener("mediaEntryClicked",onListEntryClicked);
            listContainer.addChild(entry);
            y += entry.height;
            i++;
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
      
      private function finishBgLoad(success:Boolean) : void
      {
         app.log("Gallery finishBgLoad. Success: " + success);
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
            setMedia();
         }
      }
      
      private function onListEntryClicked(evt:Event) : void
      {
         app.log("onListEntryClicked " + listContainer.isScrolling);
         if(listContainer.isScrolling)
         {
            return;
         }
         var entry:GalleryEntry = GalleryEntry(evt.currentTarget);
         latestClickedEntry = entry;
         if(entry.media.is_unlocked == 0)
         {
            app.showPopup(app.langModel.getLang("galleryphoto_unlock"),"choice",onUnlockConfirm);
            return;
         }
         entry.showContent();
         app.playSound("click");
      }
      
      private function onUnlockConfirm(success:Boolean) : void
      {
         if(success)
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
      
      private function onUnlockEntry(evt:Event = null) : void
      {
         app.removeEventListener("adHasBeenFinished",onUnlockEntry);
         if(latestClickedEntry == null)
         {
            return;
         }
         if(evt == null || evt.data.result == "success")
         {
            latestClickedEntry.media.is_unlocked = 1;
            app.galleriesModel.save(latestClickedEntry.media);
            latestClickedEntry.setUnlocked();
         }
      }
      
      public function setChatType(chatType:Object) : void
      {
         this.chatType = chatType;
         backBtn.setLabel(app.langModel.getLang(chatType.name));
         this.setMedia();
      }
      
      private function onScrollComplete(evt:Event) : void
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
      
      private function onScrolling(evt:Event) : void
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
         var cachePosLimitObj:Number = NaN;
         var obj:DisplayObject = null;
         listContainer.validate();
         this.current_refresh_val = 0;
         var cachePosLimit:Number = listContainer.verticalScrollPosition + listContainer.height;
         var numChildren:int = listContainer.numChildren;
         var i:int = 0;
         while(i < numChildren)
         {
            obj = listContainer.getChildAt(i);
            cachePosLimitObj = obj.y + obj.height;
            if(obj.visible == true && (obj.y > cachePosLimit || cachePosLimitObj < listContainer.verticalScrollPosition))
            {
               GalleryEntry(obj).hide();
            }
            else if(obj.visible == false && cachePosLimitObj >= listContainer.verticalScrollPosition && obj.y <= cachePosLimit)
            {
               GalleryEntry(obj).show();
            }
            i++;
         }
      }
      
      public function setMaxHeight() : void
      {
         this.maxHeight = app.config.stageHeight - (header.y + header.height);
         listContainer.y = -(19 * app.config.stageScaleY);
         listContainer.height = this.maxHeight + 28 * app.config.stageScaleY;
         listContainer.validate();
      }
      
      override public function show(animation:String = "none") : void
      {
         backBtn.addEventListener("backClicked",onGoBack);
         super.show(animation);
      }
      
      override public function hide(direction:String = "none") : void
      {
         backBtn.removeEventListener("backClicked",onGoBack);
         super.hide(direction);
      }
      
      private function hideFinished(evt:Event) : void
      {
         this.visible = false;
      }
      
      private function onGoBack(evt:Event) : void
      {
         backBtn.removeEventListener("backClicked",onGoBack);
         app.playSound("click");
         app.pushContactDetails(chatType);
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

