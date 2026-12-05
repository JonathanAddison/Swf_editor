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
   
   public class ContactCall extends Page implements IPage
   {
      
      private var header:Header;
      
      private var content:PageContent;
      
      private var backBtn:BackButton;
      
      private var headerTitle:Label;
      
      private var inputSprite:Sprite;
      
      private var titleIcon:Image;
      
      private var title:Label;
      
      private var line:Image;
      
      private var caller_name:Label;
      
      private var caller_number:Label;
      
      private var inputBg:Image;
      
      private var inputPrompt:Label;
      
      private var inputText:Label;
      
      private var numberpad:MyNumberpad;
      
      public function ContactCall()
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
         headerTitle = new Label();
         headerTitle.width = app.config.stageWidth;
         headerTitle.x = 0;
         headerTitle.y = header.safeSpace + 30 * app.config.stageScaleY;
         headerTitle.text = app.langModel.getLang("contact_call");
         headerTitle.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",33 * app.config.stageScaleY,52162,"center",-4);
         headerTitle.textRendererProperties.wordWrap = false;
         headerTitle.touchable = false;
         header.addChild(headerTitle);
         content.y = header.y + header.height - 11 * app.config.stageScaleY;
         titleIcon = app.assets.getTextureAsImage("icon_kontakt_anrufen");
         titleIcon.width = 155 * app.config.stageScaleY;
         titleIcon.height = 137 * app.config.stageScaleY;
         content.addChild(titleIcon);
         titleIcon.alignPivot("center","center");
         titleIcon.x = app.config.stageWidth * 0.5;
         titleIcon.y = 150 * app.config.stageScaleY;
         title = new Label();
         title.width = app.config.stageWidth;
         title.x = 0;
         title.y = 250 * app.config.stageScaleY;
         title.text = app.langModel.getLang("contact_call");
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
         line.y = 350 * app.config.stageScaleY;
         caller_name = new Label();
         caller_name.width = app.config.stageWidth - 40 * app.config.stageScaleY;
         caller_name.x = 20 * app.config.stageScaleY;
         caller_name.y = 450 * app.config.stageScaleY;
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
         inputPrompt.text = app.langModel.getLang("enternumber");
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
         inputSprite.y = 600 * app.config.stageScaleY;
         numberpad = new MyNumberpad(onNumpadClicked);
         content.addChild(numberpad);
         numberpad.y = app.config.stageHeight;
         numberpad.x = (app.config.stageWidth - numberpad.width) * 0.5;
         this.addEventListener("hideIsFinished",hideFinished);
         this.visible = false;
      }
      
      public function playSound() : void
      {
         app.playSound("click");
      }
      
      private function onNumpadClicked(type:String, value:String = null) : void
      {
         switch(type)
         {
            case "confirm":
               numberpad.startLoading();
               TweenLite.to(this,0,{
                  "delay":0.5,
                  "onComplete":onStartCall
               });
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
               inputText.text += value;
               inputPrompt.visible = false;
         }
      }
      
      private function onStartCall() : void
      {
         var node:Object = null;
         var call_number:String = String(app.settingsModel.getSetting("activationcode_call"));
         if(call_number != null && call_number != "" && call_number != "null" && call_number == inputText.text)
         {
            node = app.nodesModel.getNodeByPhonenumber(inputText.text);
            if(node != null)
            {
               inputText.text = "";
               app.startPhoneCall(node);
               app.phoneCall.addEventListener("phonecallIsFinished",onPhoneCallFinished);
            }
            else
            {
               app.showPopup(app.langModel.getLang("phonenumber_notfound"));
            }
         }
         else
         {
            app.showPopup(app.langModel.getLang("phonenumber_notfound"));
         }
         numberpad.stopLoading();
      }
      
      private function onPhoneCallFinished(evt:Event) : void
      {
         app.phoneCall.removeEventListener("phonecallIsFinished",onPhoneCallFinished);
         app.settingsModel.setSetting("activationcode_call","");
         app.dispatchEventWith("contactCallUpdate");
         app.forceNextMessage(evt.data.node);
         this.onGoBack();
      }
      
      private function revealAnimation() : void
      {
         TweenMax.to(numberpad,0.3,{"y":750 * app.config.stageScaleY});
      }
      
      private function setCurrentInfo() : void
      {
         var number:String = String(app.settingsModel.getSetting("activationcode_call"));
         var node:Object = app.nodesModel.getNodeByPhonenumber(number);
         caller_name.text = app.langModel.getLang(node.nodePayload.name_anruf);
         caller_name.validate();
         caller_number.text = number;
         caller_number.y = caller_name.y + caller_name.height + 20 * app.config.stageScaleY;
      }
      
      override public function show(animation:String = "none") : void
      {
         var tut:Object = null;
         var activationcode_call:String = null;
         this.setCurrentInfo();
         setTimeout(revealAnimation,300);
         if(int(app.tutorialsModel.getStatusByKind("first_call")) == 1)
         {
            app.showPopup(app.langModel.getLang("first_call_tut"));
            tut = app.tutorialsModel.getTutorialByKind("first_call");
            tut.status = 2;
            app.tutorialsModel.saveTutorial(tut,{"status":2});
            app.hideTutCircle();
         }
         backBtn.addEventListener("backClicked",onGoBack);
         super.show(animation);
         if(app.ablauftestActive())
         {
            inputText.text = "";
            activationcode_call = String(app.settingsModel.getSetting("activationcode_call"));
            if(activationcode_call != "" && activationcode_call != null && activationcode_call != "null")
            {
               inputText.text = activationcode_call;
            }
            if(inputText.text != "")
            {
               setTimeout(onStartCall,50);
            }
         }
      }
      
      override public function hide(direction:String = "none") : void
      {
         backBtn.removeEventListener("backClicked",onGoBack);
         super.hide(direction);
      }
      
      private function hideFinished(evt:Event) : void
      {
         this.visible = false;
         numberpad.y = app.config.stageHeight;
      }
      
      private function onGoBack(evt:Event = null) : void
      {
         backBtn.removeEventListener("backClicked",onGoBack);
         app.playSound("click");
         app.addPage("ContainerPage");
         hide("left");
      }
      
      private function onRemovedFromStage(event:Event) : void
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

