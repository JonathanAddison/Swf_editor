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
      
      private function onAddedToStage(event:Event) : void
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
         var iconTitleContent:String = app.langModel.getLang("folge uns");
         var iconTitleWidth:Number = iconTitleContent.length > 18 ? 250 : 200;
         iconTitle = new Label();
         iconTitle.width = iconTitleWidth * app.config.stageScaleY;
         iconTitle.text = iconTitleContent;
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
      
      private function onScrollComplete(evt:Event) : void
      {
         setArrows();
      }
      
      private function onArrowClicked(evt:Event) : void
      {
         var btn:Button = Button(evt.currentTarget);
         if(btn.name == "bwd" && appsContainer.horizontalPageIndex > 0)
         {
            appsContainer.scrollToPageIndex(appsContainer.horizontalPageIndex - 1,appsContainer.verticalPageIndex);
         }
         else if(btn.name == "fwd" && appsContainer.horizontalPageIndex < appsContainer.horizontalPageCount - 1)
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
      
      private function onIconClicked(evt:Event) : void
      {
         var btn:Button = Button(evt.currentTarget);
         var url:String = null;
         switch(btn.name)
         {
            case "tiktok":
               url = app.langModel.getLang("tiktok_url");
               break;
            case "fb":
               url = app.langModel.getLang("fb_url");
               break;
            case "insta":
               url = app.langModel.getLang("insta_url");
         }
         if(url != null && url != "")
         {
            navigateToURL(new URLRequest(url));
         }
      }
      
      private function setupAppsStart() : void
      {
         var file:File;
         var i:int;
         app.log("setupAppsStart");
         for(i = 0; i < reflinks.length; )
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
         var entrySprite:Sprite = null;
         var gratisSprite:Sprite = null;
         var appSprite:Sprite = null;
         var gratisBg:Image = null;
         var gratisText:Label = null;
         var appIcon:Image = null;
         var appTitle:Label = null;
         var appDesc:Label = null;
         var codeSprite:Sprite = null;
         var codeTitle:Label = null;
         var code:Label = null;
         var codeDesc:Label = null;
         var reflinkBtn:Button = null;
         var filenameParts:Array = null;
         var i:int = 0;
         var x:Number = 0;
         for(i = 0; i < reflinks.length; )
         {
            filenameParts = reflinks[i].filename.split(".");
            entrySprite = new Sprite();
            entrySprite.x = x;
            entrySprite.y = 0;
            appsContainer.addChild(entrySprite);
            appSprite = new Sprite();
            appSprite.x = 0;
            appSprite.y = 0;
            entrySprite.addChild(appSprite);
            appIcon = app.assets.getTextureAsImage(filenameParts[0]);
            appIcon.width = 350 * app.config.stageScaleY;
            appIcon.height = 350 * app.config.stageScaleY;
            appSprite.addChild(appIcon);
            appIcon.alignPivot("center","top");
            appIcon.x = appsBg.width * 0.5;
            appIcon.y = 10 * app.config.stageScaleY;
            appTitle = new Label();
            appTitle.width = appsBg.width;
            appTitle.x = 0 * app.config.stageScaleY;
            appTitle.y = appIcon.y + appIcon.height + 10 * app.config.stageScaleY;
            appTitle.text = app.langModel.getLang(reflinks[i].title_token);
            appTitle.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",32 * app.config.stageScaleY,16777215,"center",-4);
            appTitle.textRendererProperties.wordWrap = false;
            appTitle.touchable = false;
            appSprite.addChild(appTitle);
            appTitle.validate();
            appDesc = new Label();
            appDesc.width = appsBg.width;
            appDesc.x = 0 * app.config.stageScaleY;
            appDesc.y = appTitle.y + appTitle.height + 5 * app.config.stageScaleY;
            appDesc.text = app.langModel.getLang(reflinks[i].text_token);
            appDesc.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",26 * app.config.stageScaleY,16777215,"center",-4);
            appDesc.textRendererProperties.wordWrap = true;
            appDesc.touchable = false;
            appSprite.addChild(appDesc);
            appDesc.validate();
            if(reflinks[i].premiumcode != null && reflinks[i].premiumcode != "null" && reflinks[i].premiumcode != "")
            {
               codeSprite = new Sprite();
               codeSprite.x = 0;
               codeSprite.y = appDesc.y + appDesc.height + 20 * app.config.stageScaleY;
               entrySprite.addChild(codeSprite);
               gratisSprite = new Sprite();
               gratisSprite.x = 10 * app.config.stageScaleY;
               gratisSprite.y = 0;
               codeSprite.addChild(gratisSprite);
               gratisBg = app.assets.getTextureAsImage("endscreen_gratisstar");
               gratisBg.x = 0;
               gratisBg.y = 0;
               gratisBg.width = 90 * app.config.stageScaleY;
               gratisBg.height = 90 * app.config.stageScaleY;
               gratisSprite.addChild(gratisBg);
               gratisText = new Label();
               gratisText.text = app.langModel.getLang("gratis");
               gratisText.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",18 * app.config.stageScaleY,16777215,"left",-4);
               gratisText.textRendererProperties.wordWrap = false;
               gratisText.touchable = false;
               gratisSprite.addChild(gratisText);
               gratisText.validate();
               gratisText.alignPivot("center","center");
               gratisText.x = gratisBg.width * 0.5;
               gratisText.y = gratisBg.height * 0.5;
               gratisText.rotation = app.config.degreesToRadians(-45);
               codeTitle = new Label();
               codeTitle.x = gratisSprite.x + gratisSprite.width + 20 * app.config.stageScaleY;
               codeTitle.y = 0 * app.config.stageScaleY;
               codeTitle.text = app.langModel.getLang("code");
               codeTitle.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",24 * app.config.stageScaleY,16777215,"left",-4);
               codeTitle.textRendererProperties.wordWrap = false;
               codeTitle.touchable = false;
               codeSprite.addChild(codeTitle);
               codeTitle.validate();
               code = new Label();
               code.x = codeTitle.x + codeTitle.width + 20 * app.config.stageScaleY;
               code.y = codeTitle.y;
               code.text = reflinks[i].premiumcode;
               code.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",25 * app.config.stageScaleY,15602765,"left",-4);
               code.textRendererProperties.wordWrap = false;
               code.touchable = false;
               codeSprite.addChild(code);
               codeDesc = new Label();
               codeDesc.width = 380 * app.config.stageScaleY;
               codeDesc.x = codeTitle.x;
               codeDesc.y = codeTitle.y + codeTitle.height + 10 * app.config.stageScaleY;
               codeDesc.text = app.langModel.getLang("code_value").replace("%s",reflinks[i].premiumcode_value);
               codeDesc.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",24 * app.config.stageScaleY,14180231,"left",0);
               codeDesc.textRendererProperties.wordWrap = true;
               codeDesc.touchable = false;
               codeSprite.addChild(codeDesc);
            }
            reflinkBtn = new Button();
            reflinkBtn.width = appsContainer.width;
            reflinkBtn.height = appsContainer.height;
            reflinkBtn.x = 0;
            reflinkBtn.y = 0;
            reflinkBtn.name = reflinks[i].id;
            reflinkBtn.addEventListener("triggered",onReflinkClicked);
            appsContainer.addChild(reflinkBtn);
            x += appsContainer.width;
            i++;
         }
         setTimeout(setArrows,20);
      }
      
      private function onReflinkClicked(evt:Event) : void
      {
         var i:int = 0;
         if(appsContainer.isScrolling)
         {
            return;
         }
         var btn:Button = Button(evt.currentTarget);
         var id:int = int(btn.name);
         app.reflinksModel.countclick(id);
         for(i = 0; i < reflinks.length; )
         {
            if(reflinks[i].id == id)
            {
               if(reflinks[i].url)
               {
                  navigateToURL(new URLRequest(reflinks[i].url));
               }
               break;
            }
            i++;
         }
      }
      
      override public function show(animation:String = "none") : void
      {
         var tut:Object = null;
         closeBtn.addEventListener("backClicked",onGoBack);
         if(int(app.tutorialsModel.getStatusByKind("first_chatcode")) == 1)
         {
            tut = app.tutorialsModel.getTutorialByKind("first_chatcode");
            tut.status = 0;
            app.tutorialsModel.saveTutorial(tut,{"status":0});
            app.hideTutCircle();
         }
         super.show(animation);
      }
      
      override public function hide(direction:String = "none") : void
      {
         closeBtn.removeEventListener("backClicked",onGoBack);
         super.hide(direction);
      }
      
      private function hideFinished(evt:Event) : void
      {
         this.visible = false;
      }
      
      private function onGoBack(evt:Event) : void
      {
         closeBtn.removeEventListener("backClicked",onGoBack);
         app.playSound("click");
         app.addPage("ContainerPage");
         hide("left");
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

