package de.sponsorads.thesign.view.pages
{
   import com.greensock.TweenLite;
   import com.greensock.TweenMax;
   import de.sponsorads.thesign.view.components.MyNumberpad;
   import de.sponsorads.thesign.view.components.PageContent;
   import de.sponsorads.thesign.view.components.header.BackButton;
   import de.sponsorads.thesign.view.components.header.Header;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import flash.utils.setTimeout;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class ContactAdd extends Page implements IPage
   {
      
      private var header:Header;
      
      private var content:PageContent;
      
      private var backBtn:BackButton;
      
      private var headerTitle:Label;
      
      private var inputSprite:Sprite;
      
      private var titleIcon:Image;
      
      private var title:Label;
      
      private var line:Image;
      
      private var desc:Label;
      
      private var inputBg:Image;
      
      private var inputPrompt:Label;
      
      private var inputText:Label;
      
      private var caller_name:Label;
      
      private var caller_number:Label;
      
      private var numberpad:MyNumberpad;
      
      public function ContactAdd()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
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
         headerTitle = new Label();
         headerTitle.width = app.config.stageWidth;
         headerTitle.x = 0;
         headerTitle.y = header.safeSpace + 30 * app.config.stageScaleY;
         headerTitle.text = app.langModel.getLang("contact_add");
         headerTitle.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",33 * app.config.stageScaleY,16777215,"center",-4);
         headerTitle.textRendererProperties.wordWrap = false;
         headerTitle.touchable = false;
         header.addChild(headerTitle);
         content.y = header.y + header.height - 18 * app.config.stageScaleY;
         titleIcon = app.assets.getTextureAsImage("contact_add_title");
         titleIcon.width = 120 * app.config.stageScaleY;
         titleIcon.height = 117 * app.config.stageScaleY;
         content.addChild(titleIcon);
         titleIcon.alignPivot("center","center");
         titleIcon.x = app.config.stageWidth * 0.5;
         titleIcon.y = 120 * app.config.stageScaleY;
         title = new Label();
         title.width = app.config.stageWidth;
         title.x = 0;
         title.y = 200 * app.config.stageScaleY;
         title.text = app.langModel.getLang("contact_add");
         title.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",38 * app.config.stageScaleY,16777215,"center",-4);
         title.textRendererProperties.wordWrap = false;
         title.touchable = false;
         content.addChild(title);
         line = app.assets.getTextureAsImage("line");
         line.width = 650 * app.config.stageScaleY;
         line.height = 2 * app.config.stageScaleY;
         content.addChild(line);
         line.alignPivot("center","center");
         line.x = app.config.stageWidth * 0.5;
         line.y = 300 * app.config.stageScaleY;
         desc = new Label();
         desc.width = app.config.stageWidth - 40 * app.config.stageScaleY;
         desc.x = 20 * app.config.stageScaleY;
         desc.y = 380 * app.config.stageScaleY;
         desc.text = app.langModel.getLang("enterid_title");
         desc.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",36 * app.config.stageScaleY,16777215,"center",-4);
         desc.textRendererProperties.wordWrap = true;
         desc.touchable = false;
         content.addChild(desc);
         desc.validate();
         caller_name = new Label();
         caller_name.width = app.config.stageWidth - 40 * app.config.stageScaleY;
         caller_name.x = 20 * app.config.stageScaleY;
         caller_name.y = desc.height + desc.y + 50 * app.config.stageScaleY;
         caller_name.text = "";
         caller_name.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",36 * app.config.stageScaleY,16777215,"center",-4);
         caller_name.textRendererProperties.wordWrap = true;
         caller_name.touchable = false;
         content.addChild(caller_name);
         caller_name.validate();
         caller_number = new Label();
         caller_number.width = app.config.stageWidth - 40 * app.config.stageScaleY;
         caller_number.x = 20 * app.config.stageScaleY;
         caller_number.y = caller_name.y + caller_name.height + 20 * app.config.stageScaleY;
         caller_number.text = "";
         caller_number.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32 * app.config.stageScaleY,16777215,"center",-4);
         caller_number.textRendererProperties.wordWrap = true;
         caller_number.touchable = false;
         content.addChild(caller_number);
         inputSprite = new Sprite();
         content.addChild(inputSprite);
         inputBg = app.assets.getTextureAsImage("contact_add_bg");
         inputBg.width = 500 * app.config.stageScaleY;
         inputBg.height = 80 * app.config.stageScaleY;
         inputBg.x = 0;
         inputBg.y = 0;
         inputSprite.addChild(inputBg);
         inputPrompt = new Label();
         inputPrompt.width = inputBg.width - 20 * app.config.stageScaleY;
         inputPrompt.x = 10 * app.config.stageScaleY;
         inputPrompt.y = 25 * app.config.stageScaleY;
         inputPrompt.text = app.langModel.getLang("enterid");
         inputPrompt.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32 * app.config.stageScaleY,13290186,"center",-4);
         inputPrompt.textRendererProperties.wordWrap = false;
         inputPrompt.touchable = false;
         inputSprite.addChild(inputPrompt);
         inputText = new Label();
         inputText.width = inputBg.width - 20 * app.config.stageScaleY;
         inputText.x = 10 * app.config.stageScaleY;
         inputText.y = 20 * app.config.stageScaleY;
         inputText.text = "";
         inputText.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",40 * app.config.stageScaleY,0,"center",-4);
         inputText.textRendererProperties.wordWrap = false;
         inputText.touchable = false;
         inputSprite.addChild(inputText);
         inputSprite.x = (app.config.stageWidth - inputSprite.width) * 0.5;
         inputSprite.y = 620 * app.config.stageScaleY;
         numberpad = new MyNumberpad(onNumpadClicked);
         content.addChild(numberpad);
         numberpad.y = app.config.stageHeight;
         numberpad.x = (app.config.stageWidth - numberpad.width) * 0.5;
         this.addEventListener("hideIsFinished",hideFinished);
         this.visible = false;
      }
      
      private function setCurrentInfo() : void
      {
         var _loc4_:Object = null;
         var _loc5_:String = null;
         var _loc2_:Object = null;
         var _loc3_:Object = null;
         var _loc1_:Object = app.chaptersModel.getActiveActivationcode();
         if(_loc1_ != null)
         {
            _loc5_ = "";
            _loc4_ = app.chatTypesModel.getTypeById(_loc1_.chat_type_id);
            if(_loc4_.is_groupchat == 1)
            {
               _loc2_ = app.nodesModel.getFirstTextStatusFromChapter(_loc1_.sort);
               if(_loc2_ != null && _loc2_.nodePayload != null && _loc2_.nodePayload["chat_type_id"] != null)
               {
                  _loc3_ = app.chatTypesModel.getTypeById(_loc2_.nodePayload["chat_type_id"]);
                  if(_loc3_ != null)
                  {
                     _loc5_ = app.langModel.getLang(_loc3_.name) + " (" + app.langModel.getLang(_loc4_.name + ")");
                  }
               }
            }
            if(_loc5_ == "")
            {
               _loc5_ = app.langModel.getLang(_loc4_.name);
            }
            caller_name.text = _loc5_;
            caller_name.validate();
            caller_number.text = _loc1_.activationcode;
            caller_number.y = caller_name.y + caller_name.height + 20 * app.config.stageScaleY;
            caller_number.validate;
            caller_name.visible = true;
            caller_number.visible = true;
         }
         else
         {
            caller_name.visible = false;
            caller_number.visible = false;
         }
      }
      
      public function playSound() : void
      {
         app.playSound("click");
      }
      
      private function onNumpadClicked(param1:String, param2:String = null) : void
      {
         switch(param1)
         {
            case "confirm":
               numberpad.startLoading();
               if(inputText.text.length == 9)
               {
                  onCheckSkipcode(inputText.text);
               }
               else if(inputText.text.length == 8)
               {
                  onCheckSpecialCode(inputText.text);
               }
               else if(inputText.text.length > 6)
               {
                  onCheckPromotioncode(inputText.text);
               }
               else
               {
                  TweenLite.to(this,0,{
                     "delay":2.5,
                     "onComplete":onFindChapter
                  });
               }
               break;
            case "x":
               if(inputText.text.length > 0)
               {
                  inputText.text = inputText.text.substr(0,inputText.text.length - 1);
                  if(inputText.text.length == 0)
                  {
                     inputPrompt.visible = true;
                  }
               }
               break;
            default:
               inputText.text += param2;
               inputPrompt.visible = false;
         }
      }
      
      private function onCheckSkipcode(param1:String) : void
      {
         app.chaptersModel.checkSkipcode(param1,checkSkipcodeFinish);
      }
      
      private function checkSkipcodeFinish(param1:Number) : void
      {
         if(param1 && param1 > 0)
         {
            app.chaptersModel.skipToChapter(param1);
         }
         else
         {
            app.showPopup(app.langModel.getLang("code_notfound"));
         }
         numberpad.stopLoading();
      }
      
      private function onCheckSpecialCode(param1:String) : void
      {
         var code:String = param1;
         switch(code)
         {
            case "11257435":
               app.settingsModel.toggleSkipDelays();
               inputText.text = "";
               inputPrompt.visible = true;
               break;
            case "12938471":
               app.backgroundloadsModel.resetFailedFiles(true,function():void
               {
                  inputText.text = "";
                  inputPrompt.visible = true;
                  app.showBgloadWrapper();
               });
               break;
            default:
               app.showPopup(app.langModel.getLang("code_notfound"));
         }
         numberpad.stopLoading();
      }
      
      private function onCheckPromotioncode(param1:String) : void
      {
         app.settingsModel.checkPromotioncode(param1,checkPromotioncodeFinish);
      }
      
      private function checkPromotioncodeFinish(param1:Object) : void
      {
         var _loc2_:String = null;
         if(param1 == null || param1["success"] == false)
         {
            app.showPopup(app.langModel.getLang("code_notfound"));
         }
         else
         {
            _loc2_ = "";
            switch(param1["kind"])
            {
               case "currency":
                  _loc2_ = "BicS";
                  app.changeCurrency(param1["amount"]);
                  break;
               case "hearts":
                  _loc2_ = "Herzen";
                  app.changeLifes(param1["amount"]);
                  break;
               case "flatrate":
                  _loc2_ = "Flatrate";
                  app.settingsModel.setSetting("premium",1);
                  app.settingsModel.setSetting("galleryflat",1);
                  app.dispatchGalleryFlatUpdate();
                  app.dispatchPremiumUpdate();
                  app.settingsModel.setSetting("has_flatrate",1);
                  app.changeCurrency(0,true);
                  param1["amount"] = "1x";
                  break;
               case "premium":
                  _loc2_ = "Premium";
                  app.settingsModel.setSetting("premium",1);
                  app.settingsModel.setSetting("galleryflat",1);
                  app.dispatchGalleryFlatUpdate();
                  app.dispatchPremiumUpdate();
                  param1["amount"] = "1x";
            }
            app.showPopup(app.langModel.getLang("code_success_reward").replace("%s1",param1["amount"]).replace("%s2",_loc2_));
            inputText.text = "";
            inputPrompt.visible = true;
         }
         numberpad.stopLoading();
      }
      
      private function onFindChapter() : void
      {
         var _loc1_:Object = app.chaptersModel.getChapterByActivationcode(inputText.text);
         if(_loc1_ != null && _loc1_.activationcode_active == 1)
         {
            if(_loc1_.is_active == 0)
            {
               app.nodesModel.activateChapter(inputText.text);
               inputText.text = "";
               inputPrompt.visible = true;
               app.showPopup(app.langModel.getLang("code_success_contact"));
               _loc1_.activationcode_active = 0;
               app.chaptersModel.saveChapter(_loc1_,{"activationcode_active":0});
            }
            else
            {
               app.showPopup(app.langModel.getLang("code_alreadyadded"));
            }
         }
         else
         {
            app.showPopup(app.langModel.getLang("code_notfound"));
         }
         numberpad.stopLoading();
      }
      
      private function revealAnimation() : void
      {
         var _loc1_:Number = inputSprite.height + inputSprite.y + 70 * app.config.stageScaleY;
         TweenMax.to(numberpad,0.3,{"y":_loc1_});
      }
      
      override public function show(param1:String = "none") : void
      {
         var _loc2_:Object = null;
         inputText.text = "";
         setCurrentInfo();
         setTimeout(revealAnimation,300);
         backBtn.addEventListener("backClicked",onGoBack);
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
         backBtn.removeEventListener("backClicked",onGoBack);
         super.hide(param1);
      }
      
      private function hideFinished(param1:Event) : void
      {
         this.visible = false;
         numberpad.y = app.config.stageHeight;
      }
      
      private function onGoBack(param1:Event) : void
      {
         backBtn.removeEventListener("backClicked",onGoBack);
         app.playSound("click");
         app.addPage("ContainerPage");
         hide("left");
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         TweenLite.killTweensOf(numberpad);
         TweenLite.killTweensOf(this);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

