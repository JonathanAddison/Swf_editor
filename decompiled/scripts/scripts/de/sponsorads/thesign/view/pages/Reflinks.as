package de.sponsorads.thesign.view.pages
{
   import de.sponsorads.thesign.view.components.PageContent;
   import feathers.controls.Button;
   import feathers.controls.Label;
   import feathers.controls.ScrollContainer;
   import feathers.text.BitmapFontTextFormat;
   import flash.filesystem.File;
   import flash.geom.Rectangle;
   import flash.net.URLRequest;
   import flash.net.navigateToURL;
   import flash.utils.setTimeout;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class Reflinks extends Page implements IPage
   {
      
      private var content:PageContent;
      
      private var closeBtn:Button;
      
      private var descSprite:Sprite;
      
      private var descBg:Image;
      
      private var descTitle:Label;
      
      private var desc:Label;
      
      private var appsSprite:Sprite;
      
      private var appsBg:Image;
      
      private var appsContainer:ScrollContainer;
      
      private var iconsSprite:Sprite;
      
      private var iconTitle:Label;
      
      private var tiktok:Button;
      
      private var fb:Button;
      
      private var insta:Button;
      
      private var arrowBwd:Button;
      
      private var arrowFwd:Button;
      
      private var iconsBg:Image;
      
      private var reflinks:Array;
      
      public function Reflinks()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         reflinks = app.reflinksModel.getReflinks();
         content = new PageContent();
         content.x = 0;
         content.y = 0;
         addChild(content);
         content.setBg("bg_chat");
         closeBtn = new Button();
         closeBtn.width = 84 * app.config.stageScaleY;
         closeBtn.height = 84 * app.config.stageScaleY;
         closeBtn.x = app.config.stageWidth - closeBtn.width - 20 * app.config.stageScaleY;
         closeBtn.y = 20 * app.config.stageScaleY;
         closeBtn.name = "close";
         closeBtn.defaultSkin = app.assets.getTextureAsImage("endscreen_closebtn");
         closeBtn.addEventListener("triggered",onGoBack);
         content.addChild(closeBtn);
         descSprite = new Sprite();
         descSprite.x = 0;
         descSprite.y = closeBtn.y + closeBtn.height + 20 * app.config.stageScaleY;
         content.addChild(descSprite);
         descBg = app.assets.getTextureAsImage("endscreen_title_bg");
         descBg.x = 20 * app.config.stageScaleY;
         descBg.y = 0;
         descBg.width = app.config.stageWidth - 40 * app.config.stageScaleY;
         descBg.height = 200 * app.config.stageScaleY;
         descBg.scale9Grid = new Rectangle(20,20,20,20);
         descSprite.addChild(descBg);
         descTitle = new Label();
         descTitle.width = descBg.width - 40 * app.config.stageScaleY;
         descTitle.x = 20 * app.config.stageScaleY;
         descTitle.y = 15 * app.config.stageScaleY;
         descTitle.text = app.langModel.getLang("vielen dank");
         descTitle.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",36 * app.config.stageScaleY,16777215,"center",-4);
         descTitle.textRendererProperties.wordWrap = false;
         descTitle.touchable = false;
         descSprite.addChild(descTitle);
         descTitle.validate();
         desc = new Label();
         desc.width = descBg.width - 60 * app.config.stageScaleY;
         desc.x = 40 * app.config.stageScaleY;
         desc.y = descTitle.y + descTitle.height + 20 * app.config.stageScaleY;
         desc.text = app.langModel.getLang("reflink_maintitle");
         desc.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",26 * app.config.stageScaleY,16777215,"center",7);
         desc.textRendererProperties.wordWrap = true;
         desc.touchable = false;
         descSprite.addChild(desc);
         appsSprite = new Sprite();
         appsSprite.x = 0;
         appsSprite.y = descSprite.y + descSprite.height + 30 * app.config.stageScaleY;
         content.addChild(appsSprite);
         appsBg = app.assets.getTextureAsImage("endscreen_bg");
         appsBg.width = 500 * app.config.stageScaleY;
         appsBg.height = 600 * app.config.stageScaleY;
         appsBg.scale9Grid = new Rectangle(20,20,20,20);
         appsSprite.addChild(appsBg);
         appsBg.alignPivot("center","top");
         appsBg.x = app.config.stageWidth * 0.5;
         appsBg.y = 0;
         appsContainer = new ScrollContainer();
         appsContainer.width = appsBg.width;
         appsContainer.height = appsBg.height;
         appsContainer.pageWidth = appsBg.width;
         appsContainer.snapToPages = true;
         appsContainer.isChildFocusEnabled = false;
         appsContainer.decelerationRate = 0.99;
         appsContainer.hasElasticEdges = true;
         appsContainer.minimumDragDistance = 0.34;
         appsContainer.minimumPageThrowVelocity = 3;
         appsContainer.throwElasticity = 0.05;
         appsContainer.decelerationRate = 0.99;
         appsContainer.horizontalScrollPolicy = "on";
         appsContainer.verticalScrollPolicy = "off";
         appsContainer.addEventListener("scrollComplete",onScrollComplete);
         appsSprite.addChild(appsContainer);
         appsContainer.alignPivot("center","top");
         appsContainer.x = app.config.stageWidth * 0.5;
         appsContainer.y = 20 * app.config.stageScaleY;
         arrowBwd = new Button();
         arrowBwd.width = 104 * app.config.stageScaleY;
         arrowBwd.height = 125 * app.config.stageScaleY;
         arrowBwd.x = arrowBwd.width + 10 * app.config.stageScaleY;
         arrowBwd.y = appsSprite.y + appsBg.y + appsBg.height * 0.5 - arrowBwd.height * 0.5;
         arrowBwd.name = "bwd";
         arrowBwd.defaultSkin = app.assets.getTextureAsImage("endscreen_arrow");
         arrowBwd.addEventListener("triggered",onArrowClicked);
         arrowBwd.scaleX = -1;
         content.addChild(arrowBwd);
         arrowBwd.visible = false;
         arrowFwd = new Button();
         arrowFwd.width = 104 * app.config.stageScaleY;
         arrowFwd.height = 125 * app.config.stageScaleY;
         arrowFwd.x = app.config.stageWidth - arrowFwd.width - 10 * app.config.stageScaleY;
         arrowFwd.y = appsSprite.y + appsBg.y + appsBg.height * 0.5 - arrowBwd.height * 0.5;
         arrowFwd.name = "fwd";
         arrowFwd.defaultSkin = app.assets.getTextureAsImage("endscreen_arrow");
         arrowFwd.addEventListener("triggered",onArrowClicked);
         content.addChild(arrowFwd);
         arrowFwd.visible = false;
         iconsSprite = new Sprite();
         iconsSprite.x = 0;
         iconsSprite.y = appsSprite.y + appsSprite.height + 20 * app.config.stageScaleY;
         content.addChild(iconsSprite);
         iconsBg = app.assets.getTextureAsImage("trans");
         iconsBg.width = app.config.stageWidth;
         iconsBg.height = 70 * app.config.stageScaleY;
         iconsBg.x = 0;
         iconsBg.y = 13 * app.config.stageScaleY;
         iconsBg.color = 0;
         iconsSprite.addChild(iconsBg);
         var _loc3_:String = app.langModel.getLang("folge uns");
         var _loc2_:Number = _loc3_.length > 18 ? 250 : 200;
         iconTitle = new Label();
         iconTitle.width = _loc2_ * app.config.stageScaleY;
         iconTitle.text = _loc3_;
         iconTitle.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",30 * app.config.stageScaleY,16777215,"left",-4);
         iconTitle.textRendererProperties.wordWrap = true;
         iconTitle.touchable = false;
         iconsSprite.addChild(iconTitle);
         iconTitle.validate();
         iconTitle.alignPivot("left","center");
         iconTitle.x = 20 * app.config.stageScaleY;
         iconTitle.y = iconsBg.y + iconsBg.height * 0.5;
         tiktok = new Button();
         tiktok.width = 94 * app.config.stageScaleY;
         tiktok.height = 93 * app.config.stageScaleY;
         tiktok.x = iconTitle.x + iconTitle.width + 30 * app.config.stageScaleY;
         tiktok.y = 0 * app.config.stageScaleY;
         tiktok.name = "tiktok";
         tiktok.defaultSkin = app.assets.getTextureAsImage("endscreen_tiktok");
         tiktok.addEventListener("triggered",onIconClicked);
         iconsSprite.addChild(tiktok);
         fb = new Button();
         fb.width = 94 * app.config.stageScaleY;
         fb.height = 93 * app.config.stageScaleY;
         fb.x = tiktok.x + tiktok.width + 30 * app.config.stageScaleY;
         fb.y = tiktok.y;
         fb.name = "fb";
         fb.defaultSkin = app.assets.getTextureAsImage("endscreen_fb");
         fb.addEventListener("triggered",onIconClicked);
         iconsSprite.addChild(fb);
         insta = new Button();
         insta.width = 94 * app.config.stageScaleY;
         insta.height = 93 * app.config.stageScaleY;
         insta.x = fb.x + fb.width + 39 * app.config.stageScaleY;
         insta.y = tiktok.y;
         insta.name = "insta";
         insta.defaultSkin = app.assets.getTextureAsImage("endscreen_insta");
         insta.addEventListener("triggered",onIconClicked);
         iconsSprite.addChild(insta);
         setupAppsStart();
         this.addEventListener("hideIsFinished",hideFinished);
         this.visible = false;
      }
      
      private function onScrollComplete(param1:Event) : void
      {
         setArrows();
      }
      
      private function onArrowClicked(param1:Event) : void
      {
         var _loc2_:Button = Button(param1.currentTarget);
         if(_loc2_.name == "bwd" && appsContainer.horizontalPageIndex > 0)
         {
            appsContainer.scrollToPageIndex(appsContainer.horizontalPageIndex - 1,appsContainer.verticalPageIndex);
         }
         else if(_loc2_.name == "fwd" && appsContainer.horizontalPageIndex < appsContainer.horizontalPageCount - 1)
         {
            appsContainer.scrollToPageIndex(appsContainer.horizontalPageIndex + 1,appsContainer.verticalPageIndex);
         }
         setArrows();
      }
      
      private function setArrows() : void
      {
         if(appsContainer.horizontalPageIndex == 0)
         {
            arrowBwd.visible = false;
         }
         else
         {
            arrowBwd.visible = true;
         }
         if(appsContainer.horizontalPageIndex >= appsContainer.horizontalPageCount - 1)
         {
            arrowFwd.visible = false;
         }
         else
         {
            arrowFwd.visible = true;
         }
      }
      
      private function onIconClicked(param1:Event) : void
      {
         var _loc2_:Button = Button(param1.currentTarget);
         var _loc3_:String = null;
         switch(_loc2_.name)
         {
            case "tiktok":
               _loc3_ = app.langModel.getLang("tiktok_url");
               break;
            case "fb":
               _loc3_ = app.langModel.getLang("fb_url");
               break;
            case "insta":
               _loc3_ = app.langModel.getLang("insta_url");
         }
         if(_loc3_ != null && _loc3_ != "")
         {
            navigateToURL(new URLRequest(_loc3_));
         }
      }
      
      private function setupAppsStart() : void
      {
         var file:File;
         var i:int;
         app.log("setupAppsStart");
         i = 0;
         while(i < reflinks.length)
         {
            file = File.applicationStorageDirectory.resolvePath("assets/" + reflinks[i].filepath + "" + reflinks[i].filename);
            app.assets.enqueue(file);
            i = i + 1;
         }
         app.assets.loadQueue((function():*
         {
            var onComplete:Function;
            return onComplete = function():void
            {
               try
               {
                  setupApps();
               }
               catch(e:Error)
               {
                  hide();
               }
            };
         })());
      }
      
      private function setupApps() : void
      {
         var _loc9_:Sprite = null;
         var _loc16_:Sprite = null;
         var _loc5_:Sprite = null;
         var _loc11_:Image = null;
         var _loc3_:Label = null;
         var _loc10_:Image = null;
         var _loc6_:Label = null;
         var _loc13_:Label = null;
         var _loc7_:Sprite = null;
         var _loc14_:Label = null;
         var _loc2_:Label = null;
         var _loc1_:Label = null;
         var _loc12_:Button = null;
         var _loc8_:Array = null;
         var _loc4_:int = 0;
         var _loc15_:Number = 0;
         _loc4_ = 0;
         while(_loc4_ < reflinks.length)
         {
            _loc8_ = reflinks[_loc4_].filename.split(".");
            _loc9_ = new Sprite();
            _loc9_.x = _loc15_;
            _loc9_.y = 0;
            appsContainer.addChild(_loc9_);
            _loc5_ = new Sprite();
            _loc5_.x = 0;
            _loc5_.y = 0;
            _loc9_.addChild(_loc5_);
            _loc10_ = app.assets.getTextureAsImage(_loc8_[0]);
            _loc10_.width = 350 * app.config.stageScaleY;
            _loc10_.height = 350 * app.config.stageScaleY;
            _loc5_.addChild(_loc10_);
            _loc10_.alignPivot("center","top");
            _loc10_.x = appsBg.width * 0.5;
            _loc10_.y = 10 * app.config.stageScaleY;
            _loc6_ = new Label();
            _loc6_.width = appsBg.width;
            _loc6_.x = 0 * app.config.stageScaleY;
            _loc6_.y = _loc10_.y + _loc10_.height + 10 * app.config.stageScaleY;
            _loc6_.text = app.langModel.getLang(reflinks[_loc4_].title_token);
            _loc6_.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",32 * app.config.stageScaleY,16777215,"center",-4);
            _loc6_.textRendererProperties.wordWrap = false;
            _loc6_.touchable = false;
            _loc5_.addChild(_loc6_);
            _loc6_.validate();
            _loc13_ = new Label();
            _loc13_.width = appsBg.width;
            _loc13_.x = 0 * app.config.stageScaleY;
            _loc13_.y = _loc6_.y + _loc6_.height + 5 * app.config.stageScaleY;
            _loc13_.text = app.langModel.getLang(reflinks[_loc4_].text_token);
            _loc13_.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",26 * app.config.stageScaleY,16777215,"center",-4);
            _loc13_.textRendererProperties.wordWrap = true;
            _loc13_.touchable = false;
            _loc5_.addChild(_loc13_);
            _loc13_.validate();
            if(reflinks[_loc4_].premiumcode != null && reflinks[_loc4_].premiumcode != "null" && reflinks[_loc4_].premiumcode != "")
            {
               _loc7_ = new Sprite();
               _loc7_.x = 0;
               _loc7_.y = _loc13_.y + _loc13_.height + 20 * app.config.stageScaleY;
               _loc9_.addChild(_loc7_);
               _loc16_ = new Sprite();
               _loc16_.x = 10 * app.config.stageScaleY;
               _loc16_.y = 0;
               _loc7_.addChild(_loc16_);
               _loc11_ = app.assets.getTextureAsImage("endscreen_gratisstar");
               _loc11_.x = 0;
               _loc11_.y = 0;
               _loc11_.width = 90 * app.config.stageScaleY;
               _loc11_.height = 90 * app.config.stageScaleY;
               _loc16_.addChild(_loc11_);
               _loc3_ = new Label();
               _loc3_.text = app.langModel.getLang("gratis");
               _loc3_.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",18 * app.config.stageScaleY,16777215,"left",-4);
               _loc3_.textRendererProperties.wordWrap = false;
               _loc3_.touchable = false;
               _loc16_.addChild(_loc3_);
               _loc3_.validate();
               _loc3_.alignPivot("center","center");
               _loc3_.x = _loc11_.width * 0.5;
               _loc3_.y = _loc11_.height * 0.5;
               _loc3_.rotation = app.config.degreesToRadians(-45);
               _loc14_ = new Label();
               _loc14_.x = _loc16_.x + _loc16_.width + 20 * app.config.stageScaleY;
               _loc14_.y = 0 * app.config.stageScaleY;
               _loc14_.text = app.langModel.getLang("code");
               _loc14_.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",24 * app.config.stageScaleY,16777215,"left",-4);
               _loc14_.textRendererProperties.wordWrap = false;
               _loc14_.touchable = false;
               _loc7_.addChild(_loc14_);
               _loc14_.validate();
               _loc2_ = new Label();
               _loc2_.x = _loc14_.x + _loc14_.width + 20 * app.config.stageScaleY;
               _loc2_.y = _loc14_.y;
               _loc2_.text = reflinks[_loc4_].premiumcode;
               _loc2_.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",25 * app.config.stageScaleY,15602765,"left",-4);
               _loc2_.textRendererProperties.wordWrap = false;
               _loc2_.touchable = false;
               _loc7_.addChild(_loc2_);
               _loc1_ = new Label();
               _loc1_.width = 380 * app.config.stageScaleY;
               _loc1_.x = _loc14_.x;
               _loc1_.y = _loc14_.y + _loc14_.height + 10 * app.config.stageScaleY;
               _loc1_.text = app.langModel.getLang("code_value").replace("%s",reflinks[_loc4_].premiumcode_value);
               _loc1_.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",24 * app.config.stageScaleY,14180231,"left",0);
               _loc1_.textRendererProperties.wordWrap = true;
               _loc1_.touchable = false;
               _loc7_.addChild(_loc1_);
            }
            _loc12_ = new Button();
            _loc12_.width = appsContainer.width;
            _loc12_.height = appsContainer.height;
            _loc12_.x = 0;
            _loc12_.y = 0;
            _loc12_.name = reflinks[_loc4_].id;
            _loc12_.addEventListener("triggered",onReflinkClicked);
            appsContainer.addChild(_loc12_);
            _loc15_ += appsContainer.width;
            _loc4_++;
         }
         setTimeout(setArrows,20);
      }
      
      private function onReflinkClicked(param1:Event) : void
      {
         var _loc2_:int = 0;
         if(appsContainer.isScrolling)
         {
            return;
         }
         var _loc4_:Button = Button(param1.currentTarget);
         var _loc3_:int = int(_loc4_.name);
         app.reflinksModel.countclick(_loc3_);
         _loc2_ = 0;
         while(_loc2_ < reflinks.length)
         {
            if(reflinks[_loc2_].id == _loc3_)
            {
               if(reflinks[_loc2_].url)
               {
                  navigateToURL(new URLRequest(reflinks[_loc2_].url));
               }
               break;
            }
            _loc2_++;
         }
      }
      
      override public function show(param1:String = "none") : void
      {
         var _loc2_:Object = null;
         closeBtn.addEventListener("backClicked",onGoBack);
         if(int(app.tutorialsModel.getStatusByKind("first_chatcode")) == 1)
         {
            _loc2_ = app.tutorialsModel.getTutorialByKind("first_chatcode");
            _loc2_.status = 0;
            app.tutorialsModel.saveTutorial(_loc2_,{"status":0});
            app.hideTutCircle();
         }
         super.show(param1);
      }
      
      override public function hide(param1:String = "none") : void
      {
         closeBtn.removeEventListener("backClicked",onGoBack);
         super.hide(param1);
      }
      
      private function hideFinished(param1:Event) : void
      {
         this.visible = false;
      }
      
      private function onGoBack(param1:Event) : void
      {
         closeBtn.removeEventListener("backClicked",onGoBack);
         app.playSound("click");
         app.addPage("ContainerPage");
         hide("left");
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

