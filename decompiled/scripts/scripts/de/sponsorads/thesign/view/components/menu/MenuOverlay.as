package de.sponsorads.thesign.view.components.menu
{
   import com.greensock.TweenLite;
   import de.sponsorads.thesign.view.MainView;
   import de.sponsorads.thesign.view.components.PurchaseOverlayCloseButton;
   import de.sponsorads.thesign.view.components.popups.PopupPromocodes;
   import de.sponsorads.thesign.view.components.popups.PopupRate;
   import feathers.controls.Label;
   import feathers.controls.text.BitmapFontTextRenderer;
   import feathers.core.ITextRenderer;
   import feathers.text.BitmapFontTextFormat;
   import flash.net.URLRequest;
   import flash.net.navigateToURL;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   import utils.ImportUtil;
   
   public class MenuOverlay extends MainView
   {
      
      private const ANIMATION_SPEED:Number = 0.2;
      
      private var bg:Image;
      
      private var bg_content:Image;
      
      private var overlaySprite:Sprite;
      
      private var headerSprite:Sprite;
      
      private var itemsSprite:Sprite;
      
      private var headerLabel:Label;
      
      private var closeBtn:PurchaseOverlayCloseButton;
      
      private var langsContainer:MenuLangs;
      
      private var btnImport:MenuOverlayButton;
      
      private var btnUnlock:MenuOverlayButton;
      
      private var btnRate:MenuOverlayButton;
      
      private var btnWebsite:MenuOverlayButton;
      
      private var btnReset:MenuOverlayButton;
      
      private var btnKontakt:MenuOverlayButton;
      
      private var btnPromocodes:MenuOverlayButton;
      
      private var testerlink:MenuOverlayButton;
      
      private var btnAds:MenuAdsButton;
      
      private var btnSavegame:MenuSavegameButton;
      
      public function MenuOverlay()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         var head_bg:Image;
         this.removeEventListener("addedToStage",onAddedToStage);
         bg = app.assets.getTextureAsImage("trans_white");
         bg.width = app.config.stageWidth;
         bg.height = app.config.stageHeight;
         bg.x = 0;
         bg.y = 0;
         bg.color = 0;
         addChild(bg);
         overlaySprite = new Sprite();
         addChild(overlaySprite);
         bg_content = app.assets.getTextureAsImage("trans_white");
         bg_content.width = app.config.stageWidth;
         bg_content.height = 1;
         bg_content.x = 0;
         bg_content.y = 0;
         bg_content.color = 0;
         overlaySprite.addChild(bg_content);
         headerSprite = new Sprite();
         headerSprite.x = 0;
         headerSprite.y = 0;
         overlaySprite.addChild(headerSprite);
         head_bg = app.assets.getTextureAsImage("header_bg");
         head_bg.width = app.config.stageWidth;
         head_bg.height = 90 * app.config.stageScaleY;
         head_bg.x = 0;
         head_bg.y = 0;
         head_bg.color = 4342338;
         headerSprite.addChild(head_bg);
         headerLabel = new Label();
         headerLabel.width = app.config.stageWidth;
         headerLabel.x = 20 * app.config.stageScaleY;
         headerLabel.y = 20 * app.config.stageScaleY;
         headerLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         headerLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",36 * app.config.stageScaleY,16777215,"center",7);
         headerLabel.textRendererProperties.wordWrap = true;
         headerLabel.text = app.langModel.getLang("Menü");
         headerLabel.touchable = false;
         headerSprite.addChild(headerLabel);
         headerLabel.validate();
         closeBtn = new PurchaseOverlayCloseButton();
         headerSprite.addChild(closeBtn);
         closeBtn.alignPivot("left","top");
         closeBtn.x = app.config.stageWidth - closeBtn.width;
         closeBtn.y = 0;
         closeBtn.addEventListener("purchaseOverlayCloseClicked",onHide);
         itemsSprite = new Sprite();
         itemsSprite.x = 0;
         itemsSprite.y = headerSprite.y + headerSprite.height - 15 * app.config.stageScaleY;
         overlaySprite.addChild(itemsSprite);
         this.setupItems();
         bg_content.height = overlaySprite.height;
         this.visible = false;
         bg.addEventListener("touch",touchHandlerBg);
      }
      
      private function touchHandlerBg(evt:TouchEvent) : void
      {
         var touch:Touch = evt.getTouch(this);
         if(touch != null && touch.phase == "ended")
         {
            this.hide();
         }
      }
      
      private function onHide(evt:Event) : void
      {
         this.hide();
      }
      
      private function setupItems() : void
      {
         var language:String = app.settingsModel.getLangugeString();
         this.langsContainer = new MenuLangs();
         this.langsContainer.y = 20 * app.config.stageScaleY;
         itemsSprite.addChild(this.langsContainer);
         this.btnRate = new MenuOverlayButton(app.langModel.getLang("Spiel bewerten"),"rate");
         this.btnRate.x = 0;
         this.btnRate.y = this.langsContainer.y + this.langsContainer.height + 30 * app.config.stageScaleY;
         itemsSprite.addChild(this.btnRate);
         btnRate.addEventListener("touch",onItemClicked);
         this.btnWebsite = new MenuOverlayButton(app.langModel.getLang("Zur Webseite"),"website");
         this.btnWebsite.x = 0;
         this.btnWebsite.y = this.btnRate.y + this.btnRate.height + 30 * app.config.stageScaleY;
         itemsSprite.addChild(this.btnWebsite);
         btnWebsite.addEventListener("touch",onItemClicked);
         var testerlink_url:String = String(app.settingsModel.getSetting("testerlink_url"));
         if(testerlink_url != null && testerlink_url != "" && testerlink_url != "null")
         {
            this.testerlink = new MenuOverlayButton(String(app.settingsModel.getSetting("testerlink_desc")),"testerlink",14811136);
            this.testerlink.x = 0;
            this.testerlink.y = this.btnWebsite.y + this.btnWebsite.height + 30 * app.config.stageScaleY;
            itemsSprite.addChild(this.testerlink);
            testerlink.addEventListener("touch",onItemClicked);
         }
         this.btnPromocodes = new MenuOverlayButton(app.langModel.getLang("Code einlösen"),"promocodes");
         this.btnPromocodes.x = 0;
         if(testerlink_url != null && testerlink_url != "")
         {
            this.btnPromocodes.y = this.testerlink.y + this.testerlink.height + 30 * app.config.stageScaleY;
         }
         else
         {
            this.btnPromocodes.y = this.btnWebsite.y + this.btnWebsite.height + 30 * app.config.stageScaleY;
         }
         itemsSprite.addChild(this.btnPromocodes);
         btnPromocodes.addEventListener("touch",onItemClicked);
         this.btnKontakt = new MenuOverlayButton(app.langModel.getLang("Kontakt zu uns"),"kontakt");
         this.btnKontakt.x = 0;
         this.btnKontakt.y = this.btnPromocodes.y + this.btnPromocodes.height + 30 * app.config.stageScaleY;
         itemsSprite.addChild(this.btnKontakt);
         btnKontakt.addEventListener("touch",onItemClicked);
         this.btnReset = new MenuOverlayButton(app.langModel.getLang("Spiel neustarten"),"restart");
         this.btnReset.x = 0;
         this.btnReset.y = this.btnKontakt.y + this.btnKontakt.height + 30 * app.config.stageScaleY;
         itemsSprite.addChild(this.btnReset);
         btnReset.addEventListener("touch",onItemClicked);
         this.btnSavegame = new MenuSavegameButton();
         this.btnSavegame.x = 0;
         this.btnSavegame.y = this.btnReset.y + this.btnReset.height + 30 * app.config.stageScaleY;
         itemsSprite.addChild(this.btnSavegame);
         btnSavegame.addEventListener("touch",onSavegameClicked);
         overlaySprite.alignPivot("left","bottom");
         overlaySprite.x = 0;
         overlaySprite.y = app.config.stageHeight + overlaySprite.height;
         this.show();
      }
      
      private function onAdItemClicked(evt:TouchEvent) : void
      {
         var touch:Touch = evt.getTouch(this);
         if(touch != null && touch.phase == "ended")
         {
            app.playAd("default");
         }
      }
      
      private function onSavegameClicked(evt:TouchEvent) : void
      {
         var touch:Touch = evt.getTouch(this);
         if(touch != null && touch.phase == "ended")
         {
            this.hide();
            if(btnSavegame.activeCode != null && btnSavegame.activeCode != "")
            {
               app.showPopupSavegame();
            }
            else
            {
               app.showPopupSavegame();
            }
         }
      }
      
      private function onItemClicked(evt:TouchEvent) : void
      {
         var popupPromocodes:PopupPromocodes;
         var writingspeed:String;
         var writingspeedDesc:String;
         var popupRate:PopupRate;
         var tutboost1:Object;
         var tutboost2:Object;
         var tutboost3:Object;
         var i:int;
         var touch:Touch = evt.getTouch(this);
         var target:MenuOverlayButton = MenuOverlayButton(evt.currentTarget);
         var language:String = app.settingsModel.getLangugeString();
         var url:String = "https://the-sign.de/";
         if(language != "de")
         {
            url = "https://the-sign.de/";
         }
         if(touch != null && touch.phase == "ended")
         {
            switch(target.menuType)
            {
               case "promocodes":
                  popupPromocodes = new PopupPromocodes();
                  app.showPopupSprite(popupPromocodes,"info",function():void
                  {
                  },{"btn_ok":app.langModel.getLang("schließen")});
                  this.hide();
                  break;
               case "testerlink":
                  app.settingsModel.saveEvent({"kind":"testerlink_clicked"});
                  navigateToURL(new URLRequest(String(app.settingsModel.getSetting("testerlink_url"))));
                  this.hide();
                  break;
               case "writingspeed":
                  writingspeed = String(app.settingsModel.getSetting("writingspeed"));
                  if(writingspeed == "normal")
                  {
                     app.settingsModel.setSetting("writingspeed","faster");
                  }
                  else if(writingspeed == "faster")
                  {
                     app.settingsModel.setSetting("writingspeed","fastest");
                  }
                  else if(writingspeed == "fastest")
                  {
                     app.settingsModel.setSetting("writingspeed","normal");
                  }
                  writingspeed = String(app.settingsModel.getSetting("writingspeed"));
                  writingspeedDesc = app.langModel.getLang("writingspeed").replace("%s",app.langModel.getLang("writingspeed_" + writingspeed));
                  target.setText(writingspeedDesc);
                  break;
               case "restart":
                  app.showPopup(app.langModel.getLang("restart_desc_popup"),"choice",function(success:Boolean):void
                  {
                     if(success)
                     {
                        app.settingsModel.restartGame();
                     }
                  });
                  break;
               case "switch_language":
                  break;
               case "rate":
                  app.settingsModel.saveEvent({"kind":"rate_clicked"});
                  popupRate = new PopupRate();
                  app.showPopupSprite(popupRate,"info",function():void
                  {
                     app.settingsModel.saveEvent({
                        "kind":"rating",
                        "rating":popupRate.getRating()
                     });
                     if(popupRate.getRating() == 5)
                     {
                        app.gotoStore();
                     }
                     else
                     {
                        app.showPopup(app.langModel.getLang("Vielen Dank für deine Bewertung!"));
                     }
                  },{"btn_ok":app.langModel.getLang("Bewertung senden")});
                  this.hide();
                  break;
               case "website":
                  app.settingsModel.saveEvent({"kind":"website_clicked"});
                  navigateToURL(new URLRequest(url));
                  this.hide();
                  break;
               case "kontakt":
                  app.gotoContactForm();
                  this.hide();
                  break;
               case "import":
                  return;
               case "unlock":
                  return;
            }
         }
      }
      
      public function show() : void
      {
         TweenLite.killTweensOf(this);
         this.visible = true;
         TweenLite.to(bg,0.4,{"alpha":0.6});
         TweenLite.to(overlaySprite,0.2,{"y":app.config.stageHeight});
      }
      
      public function hide() : void
      {
         TweenLite.killTweensOf(this);
         TweenLite.to(bg,0.4,{"alpha":0});
         TweenLite.to(overlaySprite,0.2,{
            "y":app.config.stageHeight + overlaySprite.height,
            "onComplete":hideFinished
         });
      }
      
      private function hideFinished() : void
      {
         this.visible = false;
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         bg.removeEventListener("touch",touchHandlerBg);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

