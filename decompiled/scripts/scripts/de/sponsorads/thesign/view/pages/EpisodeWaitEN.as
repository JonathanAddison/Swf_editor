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
      
      private function onAddedToStage(param1:Event) : void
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
         var _loc2_:Number = 0;
         var _loc1_:Number = followTitle.y + followTitle.height + 15 * app.config.stageScaleY;
         if(settings != null && settings["link_fb"] != null && settings["link_fb"] != "")
         {
            followFb = new Button();
            followFb.width = 94 * app.config.stageScaleY;
            followFb.height = 94 * app.config.stageScaleY;
            followFb.x = 0;
            followFb.y = _loc1_;
            followFb.defaultSkin = app.assets.getTextureAsImage("endscreen_fb");
            followFb.addEventListener("triggered",gotoFb);
            followWrapper.addChild(followFb);
            _loc2_ = followFb.x + followFb.width + 30 * app.config.stageScaleY;
         }
         if(settings != null && settings["link_insta"] != null && settings["link_insta"] != "")
         {
            followInsta = new Button();
            followInsta.width = 94 * app.config.stageScaleY;
            followInsta.height = 94 * app.config.stageScaleY;
            followInsta.x = _loc2_;
            followInsta.y = _loc1_;
            followInsta.defaultSkin = app.assets.getTextureAsImage("endscreen_insta");
            followInsta.addEventListener("triggered",gotoInsta);
            followWrapper.addChild(followInsta);
            _loc2_ = followInsta.x + followInsta.width + 30 * app.config.stageScaleY;
         }
         if(settings != null && settings["link_tiktok"] != null && settings["link_tiktok"] != "")
         {
            followTiktok = new Button();
            followTiktok.width = 94 * app.config.stageScaleY;
            followTiktok.height = 94 * app.config.stageScaleY;
            followTiktok.x = _loc2_;
            followTiktok.y = _loc1_;
            followTiktok.defaultSkin = app.assets.getTextureAsImage("endscreen_tiktok");
            followTiktok.addEventListener("triggered",gotoTiktok);
            followWrapper.addChild(followTiktok);
            _loc2_ = followTiktok.x + followTiktok.width + 30 * app.config.stageScaleY;
         }
         if(settings != null && settings["link_forum"] != null && settings["link_forum"] != "")
         {
            followForum = new Button();
            followForum.width = 94 * app.config.stageScaleY;
            followForum.height = 94 * app.config.stageScaleY;
            followForum.x = _loc2_;
            followForum.y = _loc1_;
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
      
      private function onGoBack(param1:Event) : void
      {
         closeBtn.removeEventListener("triggered",onGoBack);
         app.playSound("click");
         app.addPage("ContainerPage");
         hide("left");
      }
      
      private function setApps() : void
      {
         var _loc8_:Sprite = null;
         var _loc1_:Image = null;
         var _loc13_:Button = null;
         var _loc4_:Label = null;
         var _loc7_:Label = null;
         var _loc14_:Label = null;
         var _loc2_:int = 0;
         var _loc10_:String = null;
         var _loc5_:String = null;
         var _loc12_:String = null;
         var _loc6_:String = null;
         var _loc11_:Function = null;
         var _loc3_:Sprite = new Sprite();
         var _loc9_:Number = 0;
         _loc2_ = 0;
         while(_loc2_ <= 1)
         {
            _loc10_ = _loc2_ == 0 ? "endscreen_logo_sieben" : "endscreen_logo_sieben2";
            _loc5_ = _loc2_ == 0 ? app.langModel.getLang("episodewait_sieben_title") : app.langModel.getLang("episodewait_endgame_title");
            _loc12_ = _loc2_ == 0 ? app.langModel.getLang("episodewait_sieben_subtitle") : app.langModel.getLang("episodewait_endgame_subtitle");
            _loc6_ = _loc2_ == 0 ? app.langModel.getLang("episodewait_sieben_desc") : app.langModel.getLang("episodewait_endgame_desc");
            _loc11_ = _loc2_ == 0 ? onGotoStoreSieben : onGotoStoreSieben2;
            _loc8_ = new Sprite();
            _loc8_.x = _loc9_;
            _loc8_.y = 0;
            _loc1_ = app.assets.getTextureAsImage("endscreen_bg");
            _loc1_.scale9Grid = new Rectangle(15,15,15,15);
            _loc1_.width = 50 * app.config.stageScaleY;
            _loc1_.height = 50;
            _loc1_.x = 0;
            _loc1_.y = 0;
            _loc8_.addChild(_loc1_);
            _loc13_ = new Button();
            _loc13_.width = 128 * app.config.stageScaleY;
            _loc13_.height = 128 * app.config.stageScaleY;
            _loc13_.x = 30 * app.config.stageScaleY;
            _loc13_.y = 25 * app.config.stageScaleY;
            _loc13_.defaultSkin = app.assets.getTextureAsImage(_loc10_);
            _loc13_.addEventListener("triggered",gotoInsta);
            _loc8_.addChild(_loc13_);
            _loc4_ = new Label();
            _loc4_.width = 240 * app.config.stageScaleX;
            _loc4_.x = _loc13_.x;
            _loc4_.y = _loc13_.y + _loc13_.height + 5 * app.config.stageScaleY;
            _loc4_.text = _loc5_;
            _loc4_.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",30 * app.config.stageScaleY,16777215,"center",0);
            _loc4_.textRendererProperties.wordWrap = false;
            _loc4_.touchable = false;
            _loc8_.addChild(_loc4_);
            _loc4_.validate();
            _loc7_ = new Label();
            _loc7_.width = _loc4_.width;
            _loc7_.x = _loc13_.x;
            _loc7_.y = _loc4_.y + _loc4_.height + 5 * app.config.stageScaleY;
            _loc7_.text = _loc12_;
            _loc7_.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",24 * app.config.stageScaleY,16777215,"center",0);
            _loc7_.textRendererProperties.wordWrap = false;
            _loc7_.touchable = false;
            _loc8_.addChild(_loc7_);
            _loc7_.validate();
            _loc14_ = new Label();
            _loc14_.width = _loc4_.width;
            _loc14_.x = _loc13_.x;
            _loc14_.y = _loc7_.y + _loc7_.height + 10 * app.config.stageScaleY;
            _loc14_.text = _loc6_;
            _loc14_.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",24 * app.config.stageScaleY,14798065,"center",0);
            _loc14_.textRendererProperties.wordWrap = true;
            _loc14_.touchable = false;
            _loc8_.addChild(_loc14_);
            _loc14_.validate();
            _loc8_.addEventListener("touch",_loc11_);
            _loc3_.addChild(_loc8_);
            _loc1_.width = _loc8_.width + 30 * app.config.stageScaleY;
            _loc1_.height = _loc8_.height + 20 * app.config.stageScaleY;
            _loc13_.alignPivot("center","top");
            _loc13_.x = _loc1_.width * 0.5;
            _loc9_ += _loc8_.width + 10 * app.config.stageScaleY;
            _loc2_++;
         }
         appsSprite.addChild(_loc3_);
      }
      
      private function onWriteReviewAndroid(param1:Event) : void
      {
         app.gotoStore("android");
      }
      
      private function onWriteReviewIos(param1:Event) : void
      {
         app.gotoStore("ios");
      }
      
      private function onGotoStoreSieben(param1:TouchEvent) : void
      {
         var _loc2_:String = null;
         var _loc3_:Touch = param1.getTouch(this);
         if(_loc3_ != null)
         {
            if(_loc3_.phase == "ended")
            {
               if(app.config.os == "ios")
               {
                  _loc2_ = "https://apps.apple.com/app/sieben-t%C3%B6dliche-offenbarung/id1400688819";
               }
               else
               {
                  _loc2_ = "https://play.google.com/store/apps/details?id=air.de.sponsorads.sieben";
               }
               navigateToURL(new URLRequest(_loc2_));
            }
         }
      }
      
      private function onGotoStoreSieben2(param1:TouchEvent) : void
      {
         var _loc2_:String = null;
         var _loc3_:Touch = param1.getTouch(this);
         if(_loc3_ != null)
         {
            if(_loc3_.phase == "ended")
            {
               if(app.config.os == "ios")
               {
                  _loc2_ = "https://apps.apple.com/app/sieben-endgame/id1476673731?action=write-review";
               }
               else
               {
                  _loc2_ = "https://play.google.com/store/apps/details?id=air.de.sponsorads.endgame";
               }
               navigateToURL(new URLRequest(_loc2_));
            }
         }
      }
      
      private function setRatingButtons() : void
      {
         var _loc1_:Sprite = new Sprite();
         ratingsAndroid = new Button();
         ratingsAndroid.width = 96 * app.config.stageScaleY;
         ratingsAndroid.height = 96 * app.config.stageScaleY;
         ratingsAndroid.x = 0;
         ratingsAndroid.y = 0;
         ratingsAndroid.defaultSkin = app.assets.getTextureAsImage("endscreen_store_google");
         ratingsAndroid.addEventListener("triggered",onWriteReviewAndroid);
         _loc1_.addChild(ratingsAndroid);
         ratingsAndroidTitle = new Label();
         ratingsAndroidTitle.width = 96 * app.config.stageScaleY;
         ratingsAndroidTitle.x = ratingsAndroid.x;
         ratingsAndroidTitle.y = ratingsAndroid.y + ratingsAndroid.height + 5 * app.config.stageScaleY;
         ratingsAndroidTitle.text = "Google Play";
         ratingsAndroidTitle.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",17 * app.config.stageScaleY,16777215,"start",0);
         ratingsAndroidTitle.textRendererProperties.wordWrap = false;
         ratingsAndroidTitle.touchable = false;
         _loc1_.addChild(ratingsAndroidTitle);
         ratingsIos = new Button();
         ratingsIos.width = 96 * app.config.stageScaleY;
         ratingsIos.height = 96 * app.config.stageScaleY;
         ratingsIos.x = ratingsAndroidTitle.x + ratingsAndroidTitle.width + 35 * app.config.stageScaleX + 32 * app.config.stageScaleY;
         ratingsIos.y = 0;
         ratingsIos.defaultSkin = app.assets.getTextureAsImage("endscreen_store_apple");
         ratingsIos.addEventListener("triggered",onWriteReviewIos);
         _loc1_.addChild(ratingsIos);
         ratingsIosTitle = new Label();
         ratingsIosTitle.width = ratingsAndroidTitle.width;
         ratingsIosTitle.x = ratingsIos.x;
         ratingsIosTitle.y = ratingsIos.y + ratingsIos.height + 5 * app.config.stageScaleY;
         ratingsIosTitle.text = "App Store";
         ratingsIosTitle.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",18 * app.config.stageScaleY,16777215,"center",0);
         ratingsIosTitle.textRendererProperties.wordWrap = false;
         ratingsIosTitle.touchable = false;
         _loc1_.addChild(ratingsIosTitle);
         ratingsIosTitle.validate();
         ratingsSprite.addChild(_loc1_);
         _loc1_.alignPivot("center","top");
         _loc1_.x = app.config.stageWidth * 0.5;
         _loc1_.y = ratingsDesc.y + ratingsDesc.height + 15 * app.config.stageScaleY;
      }
      
      public function setEpisode(param1:Number) : void
      {
         app.log("EpisodeWaitEN setEpisode " + param1);
         settings = app.episodesettingsModel.getSettings();
         if(settings == null)
         {
            app.log("EpisodeWaitEN setEpisode. No settings found!");
            return;
         }
         titleLabel.text = app.langModel.getLang("episodewait_title").replace("%s",param1 - 1);
         title2Label.text = app.langModel.getLang("episodewait_nextepisode").replace("%s",param1);
         titleDateLabel.text = app.episodesettingsModel.getStartFormatted(param1);
         ratingsTitle.text = app.langModel.getLang("episodewait_ratingtitle").replace("%s",param1 - 1);
         setFollowButtons();
      }
      
      private function gotoFb(param1:Event) : void
      {
         if(settings != null && settings["link_fb"] != null && settings["link_fb"] != "")
         {
            navigateToURL(new URLRequest(settings["link_fb"]));
         }
      }
      
      private function gotoInsta(param1:Event) : void
      {
         if(settings != null && settings["link_insta"] != null && settings["link_insta"] != "")
         {
            navigateToURL(new URLRequest(settings["link_insta"]));
         }
      }
      
      private function gotoTiktok(param1:Event) : void
      {
         if(settings != null && settings["link_tiktok"] != null && settings["link_tiktok"] != "")
         {
            navigateToURL(new URLRequest(settings["link_tiktok"]));
         }
      }
      
      private function gotoForum(param1:Event) : void
      {
         if(settings != null && settings["link_forum"] != null && settings["link_forum"] != "")
         {
            navigateToURL(new URLRequest(settings["link_forum"]));
         }
      }
      
      override public function show(param1:String = "none") : void
      {
         this.removeEventListener("hideIsFinished",hideFinished);
         closeBtn.addEventListener("triggered",onGoBack);
         this.visible = true;
         super.show(param1);
      }
      
      override public function hide(param1:String = "none") : void
      {
         this.addEventListener("hideIsFinished",hideFinished);
         super.hide(param1);
      }
      
      private function hideFinished(param1:Event) : void
      {
         this.removeEventListener("hideIsFinished",hideFinished);
         this.visible = false;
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

