package de.sponsorads.thesign.view.pages
{
   import de.sponsorads.thesign.view.components.PageContent;
   import feathers.controls.Button;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import flash.geom.Rectangle;
   import flash.net.URLRequest;
   import flash.net.navigateToURL;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   
   public class EpisodeWaitEN extends Page implements IPage
   {
      
      private var settings:Object;
      
      private var content:PageContent;
      
      private var titleSprite:Sprite;
      
      private var titleBg:Image;
      
      private var titleLabel:Label;
      
      private var title2Label:Label;
      
      private var titleDateLabel:Label;
      
      private var title3Label:Label;
      
      private var appsSprite:Sprite;
      
      private var ratingsSprite:Sprite;
      
      private var ratingsBg:Image;
      
      private var ratingsTitle:Label;
      
      private var ratingsAndroidTitle:Label;
      
      private var ratingsIosTitle:Label;
      
      private var ratingsDesc:Label;
      
      private var ratingsAndroid:Button;
      
      private var ratingsIos:Button;
      
      private var followWrapper:Sprite;
      
      private var followSprite:Sprite;
      
      private var followTitle:Label;
      
      private var followFb:Button;
      
      private var followInsta:Button;
      
      private var followTiktok:Button;
      
      private var followForum:Button;
      
      private var closeBtn:Button;
      
      public function EpisodeWaitEN()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         app.log("EpisodeWaitEN #1");
         content = new PageContent();
         content.x = 0;
         content.y = 0;
         addChild(content);
         content.setBg("bg_chat",false,true);
         settings = app.episodesettingsModel.getSettings();
         if(settings == null)
         {
            app.log("EpisodeWaitEN. No settings found!");
         }
         closeBtn = new Button();
         closeBtn.width = 84 * app.config.stageScaleY;
         closeBtn.height = 84 * app.config.stageScaleY;
         closeBtn.x = app.config.stageWidth - closeBtn.width - 20 * app.config.stageScaleY;
         closeBtn.y = 20 * app.config.stageScaleY;
         closeBtn.name = "close";
         closeBtn.defaultSkin = app.assets.getTextureAsImage("endscreen_closebtn");
         closeBtn.addEventListener("triggered",onGoBack);
         content.addChild(closeBtn);
         titleSprite = new Sprite();
         titleSprite.x = 20 * app.config.stageScaleY;
         titleSprite.y = closeBtn.y + closeBtn.height + 5 * app.config.stageScaleY;
         content.addChild(titleSprite);
         titleBg = app.assets.getTextureAsImage("endscreen_title_bg");
         titleBg.scale9Grid = new Rectangle(30,30,30,30);
         titleBg.width = app.config.stageWidth - 40 * app.config.stageScaleY;
         titleBg.height = 150;
         titleSprite.addChild(titleBg);
         titleLabel = new Label();
         titleLabel.width = titleBg.width - 40 * app.config.stageScaleY;
         titleLabel.text = "You’ve reached the end of Episode 1";
         titleLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",36 * app.config.stageScaleY,16777215,"center",0);
         titleLabel.textRendererProperties.wordWrap = true;
         titleLabel.touchable = false;
         titleSprite.addChild(titleLabel);
         titleLabel.validate();
         titleLabel.alignPivot("center","top");
         titleLabel.x = titleBg.width * 0.5;
         titleLabel.y = 10 * app.config.stageScaleY;
         title2Label = new Label();
         title2Label.width = titleLabel.width;
         title2Label.text = "Episode 2 will soon be released:";
         title2Label.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",30 * app.config.stageScaleY,14798065,"center",0);
         title2Label.textRendererProperties.wordWrap = false;
         title2Label.touchable = false;
         titleSprite.addChild(title2Label);
         title2Label.validate();
         title2Label.alignPivot("center","top");
         title2Label.x = titleBg.width * 0.5;
         title2Label.y = titleLabel.y + titleLabel.height + 20 * app.config.stageScaleY;
         titleDateLabel = new Label();
         titleDateLabel.width = titleLabel.width;
         titleDateLabel.text = "May 15, 2021";
         titleDateLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",32 * app.config.stageScaleY,16777215,"center",0);
         titleDateLabel.textRendererProperties.wordWrap = false;
         titleDateLabel.touchable = false;
         titleSprite.addChild(titleDateLabel);
         titleDateLabel.validate();
         titleDateLabel.alignPivot("center","top");
         titleDateLabel.x = titleBg.width * 0.5;
         titleDateLabel.y = title2Label.y + title2Label.height + 10 * app.config.stageScaleY;
         title3Label = new Label();
         title3Label.width = titleLabel.width;
         title3Label.text = app.langModel.getLang("episodewait_subtitle");
         title3Label.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",30 * app.config.stageScaleY,14798065,"center",0);
         title3Label.textRendererProperties.wordWrap = true;
         title3Label.touchable = false;
         titleSprite.addChild(title3Label);
         title3Label.validate();
         title3Label.alignPivot("center","top");
         title3Label.x = titleBg.width * 0.5;
         title3Label.y = titleDateLabel.y + titleDateLabel.height + 10 * app.config.stageScaleY;
         titleBg.height = title3Label.y + title3Label.height + 20 * app.config.stageScaleY;
         appsSprite = new Sprite();
         appsSprite.x = 20 * app.config.stageScaleY;
         appsSprite.y = titleSprite.y + titleSprite.height + 10 * app.config.stageScaleY;
         content.addChild(appsSprite);
         setApps();
         ratingsSprite = new Sprite();
         ratingsSprite.x = 20 * app.config.stageScaleY;
         ratingsSprite.y = appsSprite.y + appsSprite.height + 10 * app.config.stageScaleY;
         content.addChild(ratingsSprite);
         ratingsBg = app.assets.getTextureAsImage("endscreen_title_bg");
         ratingsBg.width = app.config.stageWidth - 40 * app.config.stageScaleY;
         ratingsBg.height = 30 * app.config.stageScaleY;
         ratingsBg.x = 0;
         ratingsBg.y = 0;
         ratingsSprite.addChild(ratingsBg);
         ratingsTitle = new Label();
         ratingsTitle.width = ratingsBg.width - 40 * app.config.stageScaleY;
         ratingsTitle.text = "Did you enjoy Episode 1?";
         ratingsTitle.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",26 * app.config.stageScaleY,16777215,"center",0);
         ratingsTitle.textRendererProperties.wordWrap = false;
         ratingsTitle.touchable = false;
         ratingsSprite.addChild(ratingsTitle);
         ratingsTitle.validate();
         ratingsTitle.alignPivot("center","top");
         ratingsTitle.x = ratingsBg.width * 0.5;
         ratingsTitle.y = 10 * app.config.stageScaleY;
         ratingsDesc = new Label();
         ratingsDesc.width = app.config.stageWidth;
         ratingsDesc.text = app.langModel.getLang("episodewait_ratingsubtitle");
         ratingsDesc.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",25 * app.config.stageScaleY,14798065,"center",0);
         ratingsDesc.textRendererProperties.wordWrap = false;
         ratingsDesc.touchable = false;
         ratingsSprite.addChild(ratingsDesc);
         ratingsDesc.validate();
         ratingsDesc.alignPivot("center","top");
         ratingsDesc.x = ratingsTitle.x;
         ratingsDesc.y = ratingsTitle.y + ratingsTitle.height + 10 * app.config.stageScaleY;
         setRatingButtons();
         ratingsBg.height = 246 * app.config.stageScaleY;
         followSprite = new Sprite();
         followSprite.x = 0;
         followSprite.y = ratingsSprite.y + ratingsSprite.height + 30 * app.config.stageScaleY;
         content.addChild(followSprite);
         followTitle = new Label();
         followTitle.width = app.config.stageWidth;
         followTitle.x = 0;
         followTitle.y = 0;
         followTitle.text = app.langModel.getLang("episodewait_followus");
         followTitle.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",26 * app.config.stageScaleY,16777215,"center",0);
         followTitle.textRendererProperties.wordWrap = false;
         followTitle.touchable = false;
         followSprite.addChild(followTitle);
         followTitle.validate();
         followWrapper = new Sprite();
         followSprite.addChild(followWrapper);
         this.visible = false;
      }
      
      private function setFollowButtons() : void
      {
         while(followWrapper.numChildren > 0)
         {
            followWrapper.removeChildAt(0);
         }
         var followX:Number = 0;
         var followY:Number = followTitle.y + followTitle.height + 15 * app.config.stageScaleY;
         if(settings != null && settings["link_fb"] != null && settings["link_fb"] != "")
         {
            followFb = new Button();
            followFb.width = 94 * app.config.stageScaleY;
            followFb.height = 94 * app.config.stageScaleY;
            followFb.x = 0;
            followFb.y = followY;
            followFb.defaultSkin = app.assets.getTextureAsImage("endscreen_fb");
            followFb.addEventListener("triggered",gotoFb);
            followWrapper.addChild(followFb);
            followX = followFb.x + followFb.width + 30 * app.config.stageScaleY;
         }
         if(settings != null && settings["link_insta"] != null && settings["link_insta"] != "")
         {
            followInsta = new Button();
            followInsta.width = 94 * app.config.stageScaleY;
            followInsta.height = 94 * app.config.stageScaleY;
            followInsta.x = followX;
            followInsta.y = followY;
            followInsta.defaultSkin = app.assets.getTextureAsImage("endscreen_insta");
            followInsta.addEventListener("triggered",gotoInsta);
            followWrapper.addChild(followInsta);
            followX = followInsta.x + followInsta.width + 30 * app.config.stageScaleY;
         }
         if(settings != null && settings["link_tiktok"] != null && settings["link_tiktok"] != "")
         {
            followTiktok = new Button();
            followTiktok.width = 94 * app.config.stageScaleY;
            followTiktok.height = 94 * app.config.stageScaleY;
            followTiktok.x = followX;
            followTiktok.y = followY;
            followTiktok.defaultSkin = app.assets.getTextureAsImage("endscreen_tiktok");
            followTiktok.addEventListener("triggered",gotoTiktok);
            followWrapper.addChild(followTiktok);
            followX = followTiktok.x + followTiktok.width + 30 * app.config.stageScaleY;
         }
         if(settings != null && settings["link_forum"] != null && settings["link_forum"] != "")
         {
            followForum = new Button();
            followForum.width = 94 * app.config.stageScaleY;
            followForum.height = 94 * app.config.stageScaleY;
            followForum.x = followX;
            followForum.y = followY;
            followForum.defaultSkin = app.assets.getTextureAsImage("endscreen_icon_forum");
            followForum.addEventListener("triggered",gotoForum);
            followWrapper.addChild(followForum);
         }
         if(followWrapper.numChildren > 1)
         {
            followWrapper.visible = true;
            followWrapper.alignPivot("center","top");
            followWrapper.y = followTitle.y + followTitle.height + 10 * app.config.stageScaleY;
            followWrapper.x = app.config.stageWidth * 0.5;
         }
         else
         {
            followWrapper.visible = false;
            followTitle.visible = false;
         }
         followSprite.alignPivot("center","top");
         followSprite.x = app.config.stageWidth * 0.5;
      }
      
      private function onGoBack(evt:Event) : void
      {
         closeBtn.removeEventListener("triggered",onGoBack);
         app.playSound("click");
         app.addPage("ContainerPage");
         hide("left");
      }
      
      private function setApps() : void
      {
         var sprite:Sprite = null;
         var bg:Image = null;
         var btn:Button = null;
         var title:Label = null;
         var subtitle:Label = null;
         var desc:Label = null;
         var i:int = 0;
         var logo:String = null;
         var titleTxt:String = null;
         var subTitleTxt:String = null;
         var descTxt:String = null;
         var callback:Function = null;
         var wrapper:Sprite = new Sprite();
         var x:Number = 0;
         for(i = 0; i <= 1; )
         {
            logo = i == 0 ? "endscreen_logo_sieben" : "endscreen_logo_sieben2";
            titleTxt = i == 0 ? app.langModel.getLang("episodewait_sieben_title") : app.langModel.getLang("episodewait_endgame_title");
            subTitleTxt = i == 0 ? app.langModel.getLang("episodewait_sieben_subtitle") : app.langModel.getLang("episodewait_endgame_subtitle");
            descTxt = i == 0 ? app.langModel.getLang("episodewait_sieben_desc") : app.langModel.getLang("episodewait_endgame_desc");
            callback = i == 0 ? onGotoStoreSieben : onGotoStoreSieben2;
            sprite = new Sprite();
            sprite.x = x;
            sprite.y = 0;
            bg = app.assets.getTextureAsImage("endscreen_bg");
            bg.scale9Grid = new Rectangle(15,15,15,15);
            bg.width = 50 * app.config.stageScaleY;
            bg.height = 50;
            bg.x = 0;
            bg.y = 0;
            sprite.addChild(bg);
            btn = new Button();
            btn.width = 128 * app.config.stageScaleY;
            btn.height = 128 * app.config.stageScaleY;
            btn.x = 30 * app.config.stageScaleY;
            btn.y = 25 * app.config.stageScaleY;
            btn.defaultSkin = app.assets.getTextureAsImage(logo);
            btn.addEventListener("triggered",gotoInsta);
            sprite.addChild(btn);
            title = new Label();
            title.width = 240 * app.config.stageScaleX;
            title.x = btn.x;
            title.y = btn.y + btn.height + 5 * app.config.stageScaleY;
            title.text = titleTxt;
            title.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",30 * app.config.stageScaleY,16777215,"center",0);
            title.textRendererProperties.wordWrap = false;
            title.touchable = false;
            sprite.addChild(title);
            title.validate();
            subtitle = new Label();
            subtitle.width = title.width;
            subtitle.x = btn.x;
            subtitle.y = title.y + title.height + 5 * app.config.stageScaleY;
            subtitle.text = subTitleTxt;
            subtitle.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",24 * app.config.stageScaleY,16777215,"center",0);
            subtitle.textRendererProperties.wordWrap = false;
            subtitle.touchable = false;
            sprite.addChild(subtitle);
            subtitle.validate();
            desc = new Label();
            desc.width = title.width;
            desc.x = btn.x;
            desc.y = subtitle.y + subtitle.height + 10 * app.config.stageScaleY;
            desc.text = descTxt;
            desc.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",24 * app.config.stageScaleY,14798065,"center",0);
            desc.textRendererProperties.wordWrap = true;
            desc.touchable = false;
            sprite.addChild(desc);
            desc.validate();
            sprite.addEventListener("touch",callback);
            wrapper.addChild(sprite);
            bg.width = sprite.width + 30 * app.config.stageScaleY;
            bg.height = sprite.height + 20 * app.config.stageScaleY;
            btn.alignPivot("center","top");
            btn.x = bg.width * 0.5;
            x += sprite.width + 10 * app.config.stageScaleY;
            i++;
         }
         appsSprite.addChild(wrapper);
      }
      
      private function onWriteReviewAndroid(evt:Event) : void
      {
         app.gotoStore("android");
      }
      
      private function onWriteReviewIos(evt:Event) : void
      {
         app.gotoStore("ios");
      }
      
      private function onGotoStoreSieben(evt:TouchEvent) : void
      {
         var link:String = null;
         var touch:Touch = evt.getTouch(this);
         if(touch != null)
         {
            if(touch.phase == "ended")
            {
               if(app.config.os == "ios")
               {
                  link = "https://apps.apple.com/app/sieben-t%C3%B6dliche-offenbarung/id1400688819";
               }
               else
               {
                  link = "https://play.google.com/store/apps/details?id=air.de.sponsorads.sieben";
               }
               navigateToURL(new URLRequest(link));
            }
         }
      }
      
      private function onGotoStoreSieben2(evt:TouchEvent) : void
      {
         var link:String = null;
         var touch:Touch = evt.getTouch(this);
         if(touch != null)
         {
            if(touch.phase == "ended")
            {
               if(app.config.os == "ios")
               {
                  link = "https://apps.apple.com/app/sieben-endgame/id1476673731?action=write-review";
               }
               else
               {
                  link = "https://play.google.com/store/apps/details?id=air.de.sponsorads.endgame";
               }
               navigateToURL(new URLRequest(link));
            }
         }
      }
      
      private function setRatingButtons() : void
      {
         var spr:Sprite = new Sprite();
         ratingsAndroid = new Button();
         ratingsAndroid.width = 96 * app.config.stageScaleY;
         ratingsAndroid.height = 96 * app.config.stageScaleY;
         ratingsAndroid.x = 0;
         ratingsAndroid.y = 0;
         ratingsAndroid.defaultSkin = app.assets.getTextureAsImage("endscreen_store_google");
         ratingsAndroid.addEventListener("triggered",onWriteReviewAndroid);
         spr.addChild(ratingsAndroid);
         ratingsAndroidTitle = new Label();
         ratingsAndroidTitle.width = 96 * app.config.stageScaleY;
         ratingsAndroidTitle.x = ratingsAndroid.x;
         ratingsAndroidTitle.y = ratingsAndroid.y + ratingsAndroid.height + 5 * app.config.stageScaleY;
         ratingsAndroidTitle.text = "Google Play";
         ratingsAndroidTitle.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",17 * app.config.stageScaleY,16777215,"start",0);
         ratingsAndroidTitle.textRendererProperties.wordWrap = false;
         ratingsAndroidTitle.touchable = false;
         spr.addChild(ratingsAndroidTitle);
         ratingsIos = new Button();
         ratingsIos.width = 96 * app.config.stageScaleY;
         ratingsIos.height = 96 * app.config.stageScaleY;
         ratingsIos.x = ratingsAndroidTitle.x + ratingsAndroidTitle.width + 35 * app.config.stageScaleX + 32 * app.config.stageScaleY;
         ratingsIos.y = 0;
         ratingsIos.defaultSkin = app.assets.getTextureAsImage("endscreen_store_apple");
         ratingsIos.addEventListener("triggered",onWriteReviewIos);
         spr.addChild(ratingsIos);
         ratingsIosTitle = new Label();
         ratingsIosTitle.width = ratingsAndroidTitle.width;
         ratingsIosTitle.x = ratingsIos.x;
         ratingsIosTitle.y = ratingsIos.y + ratingsIos.height + 5 * app.config.stageScaleY;
         ratingsIosTitle.text = "App Store";
         ratingsIosTitle.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",18 * app.config.stageScaleY,16777215,"center",0);
         ratingsIosTitle.textRendererProperties.wordWrap = false;
         ratingsIosTitle.touchable = false;
         spr.addChild(ratingsIosTitle);
         ratingsIosTitle.validate();
         ratingsSprite.addChild(spr);
         spr.alignPivot("center","top");
         spr.x = app.config.stageWidth * 0.5;
         spr.y = ratingsDesc.y + ratingsDesc.height + 15 * app.config.stageScaleY;
      }
      
      public function setEpisode(episode:Number) : void
      {
         app.log("EpisodeWaitEN setEpisode " + episode);
         settings = app.episodesettingsModel.getSettings();
         if(settings == null)
         {
            app.log("EpisodeWaitEN setEpisode. No settings found!");
            return;
         }
         titleLabel.text = app.langModel.getLang("episodewait_title").replace("%s",episode - 1);
         title2Label.text = app.langModel.getLang("episodewait_nextepisode").replace("%s",episode);
         titleDateLabel.text = app.episodesettingsModel.getStartFormatted(episode);
         ratingsTitle.text = app.langModel.getLang("episodewait_ratingtitle").replace("%s",episode - 1);
         setFollowButtons();
      }
      
      private function gotoFb(evt:Event) : void
      {
         if(settings != null && settings["link_fb"] != null && settings["link_fb"] != "")
         {
            navigateToURL(new URLRequest(settings["link_fb"]));
         }
      }
      
      private function gotoInsta(evt:Event) : void
      {
         if(settings != null && settings["link_insta"] != null && settings["link_insta"] != "")
         {
            navigateToURL(new URLRequest(settings["link_insta"]));
         }
      }
      
      private function gotoTiktok(evt:Event) : void
      {
         if(settings != null && settings["link_tiktok"] != null && settings["link_tiktok"] != "")
         {
            navigateToURL(new URLRequest(settings["link_tiktok"]));
         }
      }
      
      private function gotoForum(evt:Event) : void
      {
         if(settings != null && settings["link_forum"] != null && settings["link_forum"] != "")
         {
            navigateToURL(new URLRequest(settings["link_forum"]));
         }
      }
      
      override public function show(animation:String = "none") : void
      {
         this.removeEventListener("hideIsFinished",hideFinished);
         closeBtn.addEventListener("triggered",onGoBack);
         this.visible = true;
         super.show(animation);
      }
      
      override public function hide(direction:String = "none") : void
      {
         this.addEventListener("hideIsFinished",hideFinished);
         super.hide(direction);
      }
      
      private function hideFinished(evt:Event) : void
      {
         this.removeEventListener("hideIsFinished",hideFinished);
         this.visible = false;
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

