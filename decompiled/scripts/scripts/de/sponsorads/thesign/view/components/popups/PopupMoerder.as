package de.sponsorads.thesign.view.components.popups
{
   import com.greensock.TweenLite;
   import com.greensock.TweenMax;
   import com.greensock.easing.Back;
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Button;
   import feathers.controls.Label;
   import feathers.controls.ScrollContainer;
   import feathers.text.BitmapFontTextFormat;
   import flash.geom.Rectangle;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class PopupMoerder extends MainView
   {
      
      private var stageScale:Number = 0.5;
      
      private var moerder_choices:Array = [{
         "avatar":"avatar_kruger",
         "title":"Prof. Kruger"
      },{
         "avatar":"avatar_gabriela",
         "title":"Gabriela"
      },{
         "avatar":"avatar_cedrik",
         "title":"Cedrik"
      },{
         "avatar":"avatar_jonathan",
         "title":"Jonathan"
      },{
         "avatar":"avatar_yannic",
         "title":"Yannic"
      },{
         "avatar":"avatar_ciara",
         "title":"Ciara"
      },{
         "avatar":"avatar_ruby",
         "title":"Ruby"
      },{
         "avatar":"avatar_taio",
         "title":"Taio"
      },{
         "avatar":"avatar_henry",
         "title":"Henry Fontz"
      },{
         "avatar":"avatar_wolf",
         "title":"Wolf"
      },{
         "avatar":"avatar_norma",
         "title":"Norma Ziegler"
      },{
         "avatar":"avatar_paps",
         "title":"Papa"
      },{
         "avatar":"avatar_mama",
         "title":"Mama"
      },{
         "avatar":"avatar_quentin",
         "title":"Quentin"
      },{
         "avatar":"avatar_leitner",
         "title":"Dr. Leitner"
      },{
         "avatar":"avatar_sevi",
         "title":"Sevi"
      },{
         "avatar":"avatar_lea2",
         "title":"Lea"
      },{
         "avatar":"avatar_schmid",
         "title":"Elke Schmid"
      },{
         "avatar":"avatar_timon",
         "title":"Timon Strasser"
      },{
         "avatar":"avatar_strasser",
         "title":"Helmut Strasser"
      },{
         "avatar":"avatar_nora",
         "title":"Nora"
      },{
         "avatar":"avatar_damian",
         "title":"Damian"
      },{
         "avatar":"avatar_hansaw",
         "title":"HANS"
      },{
         "avatar":"avatar_hannah",
         "title":"Hannah"
      },{
         "avatar":"avatar_silvia",
         "title":"Silvia Winter"
      },{
         "avatar":"avatar_ines",
         "title":"Ines"
      },{
         "avatar":"avatar_tessa",
         "title":"Tessa"
      },{
         "avatar":"avatar_emilia",
         "title":"Emilia"
      },{
         "avatar":"avatar_tina",
         "title":"Tina"
      },{
         "avatar":"avatar_tina2",
         "title":"Emily"
      }];
      
      private var moerder_choices_current:Array;
      
      private var trans:Image;
      
      private var content:Sprite;
      
      private var optionsChosen:Sprite;
      
      private var optionsChoice:Sprite;
      
      private var current_day:int;
      
      private var current_costs:Number;
      
      private var current_choice:String;
      
      private var contentContainer:ScrollContainer;
      
      private var titleChoosingLabel:Label;
      
      private var titleChosenLabel:Label;
      
      private var subtitleLabel:Label;
      
      private var btnBwd:Button;
      
      private var btnFwd:Button;
      
      private var bg:Image;
      
      private var options_chosen_bg:Image;
      
      private var options_choice_bg:Image;
      
      private var btn_belassen:Button;
      
      private var btn_aendern:Button;
      
      private var btn_tippen:Button;
      
      private var _cb_close:Function;
      
      private var hideTween:TweenMax;
      
      public function PopupMoerder()
      {
         super();
         app = App.getInstance();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         this.stageScale = app.config.stageScaleY;
         current_day = int(app.settingsModel.getSetting("current_day"));
         current_choice = String(app.settingsModel.getSetting("moerder_tipp_current"));
         current_costs = Number(app.settingsModel.getSetting("moerder_tipp_costs_" + current_day));
         if(current_costs < 0)
         {
            current_costs = 0;
         }
         content = new Sprite();
         optionsChosen = new Sprite();
         optionsChoice = new Sprite();
         trans = app.assets.getTextureAsImage("trans");
         trans.width = app.config.stageWidth;
         trans.height = app.config.stageHeight;
         trans.x = 0;
         trans.y = 0;
         addChild(trans);
         bg = app.assets.getTextureAsImage("popup_bg");
         bg.width = 440;
         bg.height = 270;
         bg.x = 0;
         bg.y = 0;
         bg.scale9Grid = new Rectangle(25,25,25,25);
         content.addChild(bg);
         options_chosen_bg = app.assets.getTextureAsImage("popup_bottom");
         options_chosen_bg.width = 440;
         options_chosen_bg.height = 60;
         options_chosen_bg.x = 0;
         options_chosen_bg.y = 0;
         options_chosen_bg.scale9Grid = new Rectangle(25,25,25,25);
         optionsChosen.addChild(options_chosen_bg);
         options_choice_bg = app.assets.getTextureAsImage("popup_bottom_info");
         options_choice_bg.width = 440;
         options_choice_bg.height = 60;
         options_choice_bg.x = 0;
         options_choice_bg.y = 0;
         options_choice_bg.scale9Grid = new Rectangle(25,25,25,25);
         optionsChoice.addChild(options_choice_bg);
         titleChoosingLabel = new Label();
         titleChoosingLabel.width = bg.width;
         titleChoosingLabel.x = 0;
         titleChoosingLabel.y = 20;
         titleChoosingLabel.text = app.langModel.getLang("murderpopup_ithink");
         titleChoosingLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",26,16777215,"center");
         titleChoosingLabel.textRendererProperties.wordWrap = true;
         content.addChild(titleChoosingLabel);
         titleChosenLabel = new Label();
         titleChosenLabel.width = bg.width;
         titleChosenLabel.x = 0;
         titleChosenLabel.y = 20;
         titleChosenLabel.text = app.langModel.getLang("murderpopup_youthink");
         titleChosenLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",26,16777215,"center");
         titleChosenLabel.textRendererProperties.wordWrap = true;
         content.addChild(titleChosenLabel);
         titleChosenLabel.validate();
         contentContainer = new ScrollContainer();
         contentContainer.width = bg.width;
         contentContainer.height = 10;
         contentContainer.x = 0;
         contentContainer.y = titleChosenLabel.y + titleChosenLabel.height + 10;
         contentContainer.verticalScrollPolicy = "off";
         contentContainer.horizontalScrollPolicy = "on";
         contentContainer.snapToPages = true;
         contentContainer.pageWidth = bg.width;
         content.addChild(contentContainer);
         this.setupChoices();
         subtitleLabel = new Label();
         subtitleLabel.width = bg.width;
         subtitleLabel.x = 0;
         subtitleLabel.y = 0;
         subtitleLabel.text = app.langModel.getLang("murderpopup_changeforfree");
         subtitleLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",22,16777215,"center");
         subtitleLabel.textRendererProperties.wordWrap = true;
         content.addChild(subtitleLabel);
         btn_tippen = new Button();
         btn_tippen.width = options_chosen_bg.width;
         btn_tippen.height = options_chosen_bg.height;
         btn_tippen.x = 0;
         btn_tippen.y = 10;
         btn_tippen.name = "tippen";
         btn_tippen.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32,16777215,"center");
         btn_tippen.defaultLabelProperties.wordWrap = false;
         btn_tippen.label = app.langModel.getLang("Tipp abgeben");
         optionsChoice.addChild(btn_tippen);
         btn_aendern = new Button();
         btn_aendern.width = options_chosen_bg.width * 0.5;
         btn_aendern.height = options_chosen_bg.height;
         btn_aendern.x = 0;
         btn_aendern.y = 10;
         btn_aendern.name = "aendern";
         btn_aendern.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32,16777215,"center");
         btn_aendern.defaultLabelProperties.wordWrap = false;
         btn_aendern.label = app.langModel.getLang("ändern");
         optionsChosen.addChild(btn_aendern);
         btn_belassen = new Button();
         btn_belassen.width = options_chosen_bg.width * 0.5;
         btn_belassen.height = options_chosen_bg.height;
         btn_belassen.x = options_chosen_bg.width * 0.5;
         btn_belassen.y = 10;
         btn_belassen.name = "belassen";
         btn_belassen.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32,16777215,"center");
         btn_belassen.defaultLabelProperties.wordWrap = false;
         btn_belassen.label = app.langModel.getLang("belassen");
         optionsChosen.addChild(btn_belassen);
         btnBwd = new Button();
         btnBwd.width = 68;
         btnBwd.height = 68;
         btnBwd.x = 20 * app.config.stageScaleX;
         btnBwd.y = contentContainer.y + 170;
         btnBwd.name = "bwd";
         btnBwd.defaultSkin = app.assets.getTextureAsImage("defaultarrow_bwd");
         btnBwd.addEventListener("triggered",onArrowClicked);
         btnBwd.visible = false;
         content.addChild(btnBwd);
         btnFwd = new Button();
         btnFwd.width = 68;
         btnFwd.height = 68;
         btnFwd.name = "fwd";
         btnFwd.defaultSkin = app.assets.getTextureAsImage("defaultarrow_fwd");
         btnFwd.addEventListener("triggered",onArrowClicked);
         content.addChild(btnFwd);
         btnFwd.alignPivot("right","top");
         btnFwd.x = bg.width - 20;
         btnFwd.y = btnBwd.y;
         this.addChild(content);
         content.addChild(optionsChosen);
         content.addChild(optionsChoice);
         optionsChosen.alignPivot("left","bottom");
         optionsChosen.y = bg.y + bg.height;
         optionsChoice.alignPivot("left","bottom");
         optionsChoice.y = bg.y + bg.height;
         this.x = 0;
         this.y = 0;
         this.visible = false;
      }
      
      private function onScrollComplete(evt:Event) : void
      {
         this.checkArrows(this.contentContainer.horizontalPageIndex);
      }
      
      private function onArrowClicked(evt:Event) : void
      {
         var nextPageIndex:int = 0;
         var btn:Button = Button(evt.currentTarget);
         if(btn.name == "bwd")
         {
            nextPageIndex = Math.max(0,contentContainer.horizontalPageIndex - 1);
         }
         else if(btn.name == "fwd")
         {
            nextPageIndex = Math.min(contentContainer.horizontalPageCount - 1,contentContainer.horizontalPageIndex + 1);
         }
         scrollMoerderTo(nextPageIndex);
      }
      
      private function scrollMoerderTo(nextPageIndex:Number) : void
      {
         contentContainer.scrollToPageIndex(nextPageIndex,0);
         this.checkArrows(nextPageIndex);
      }
      
      private function checkArrows(pageIndex:Number) : void
      {
         if(pageIndex == 0)
         {
            btnBwd.visible = false;
         }
         else
         {
            btnBwd.visible = true;
         }
         if(pageIndex == contentContainer.horizontalPageCount - 1)
         {
            btnFwd.visible = false;
         }
         else
         {
            btnFwd.visible = true;
         }
      }
      
      private function setMoerderChoices() : void
      {
         this.moerder_choices_current = this.moerder_choices;
      }
      
      private function setCurrentChoice() : void
      {
         var i:int = 0;
         var currentIndex:* = 0;
         for(i = 0; i < moerder_choices_current.length; )
         {
            if(current_choice == moerder_choices_current[i].title)
            {
               currentIndex = i;
               break;
            }
            i++;
         }
         contentContainer.scrollToPageIndex(currentIndex,0,0);
      }
      
      public function setupChoices() : void
      {
         var choiceSprite:Sprite = null;
         var choiceImage:Image = null;
         var choiceLabel:Label = null;
         var i:int = 0;
         while(contentContainer.numChildren != 0)
         {
            contentContainer.removeChildAt(0);
         }
         this.setMoerderChoices();
         if(this.moerder_choices_current == null || this.moerder_choices_current.length == 0)
         {
            if(_cb_close != null)
            {
               _cb_close("belassen");
            }
            this.hideFinished();
            return;
         }
         var variable:Object = app.variablesModel.getVariableByName("geschlecht");
         var gender:String = variable.value;
         var contentX:Number = 0;
         for(i = 0; i < moerder_choices_current.length; )
         {
            if(!(gender == "female" && (moerder_choices_current[i].title == "Lea" || moerder_choices_current[i].title == "Nora")))
            {
               if(!(gender == "male" && (moerder_choices_current[i].title == "Sevi" || moerder_choices_current[i].title == "Damian")))
               {
                  choiceSprite = new Sprite();
                  choiceSprite.x = contentX;
                  contentContainer.addChild(choiceSprite);
                  choiceLabel = new Label();
                  choiceLabel.width = bg.width;
                  choiceLabel.x = 0;
                  choiceLabel.y = 2;
                  choiceLabel.text = app.langModel.getLang(moerder_choices_current[i].title);
                  choiceLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",44,16777215,"center");
                  choiceLabel.textRendererProperties.wordWrap = false;
                  choiceSprite.addChild(choiceLabel);
                  choiceLabel.validate();
                  choiceImage = app.assets.getTextureAsImage(moerder_choices_current[i].avatar);
                  choiceImage.width = 230;
                  choiceImage.height = 230;
                  choiceImage.x = 0;
                  choiceImage.y = choiceLabel.y + choiceLabel.height + 15;
                  choiceSprite.addChild(choiceImage);
                  choiceImage.alignPivot("center","top");
                  choiceImage.x = bg.width * 0.5;
                  contentX += this.bg.width;
               }
            }
            i++;
         }
      }
      
      private function onBtnAction(evt:Event) : void
      {
         var currentIndex:int = 0;
         var tipp:Object = null;
         var variable:Object = null;
         var btn:Button;
         switch((btn = Button(evt.currentTarget)).name)
         {
            case "tippen":
               currentIndex = contentContainer.horizontalPageIndex;
               if(this.moerder_choices_current != null)
               {
                  tipp = this.moerder_choices_current[currentIndex];
                  if(tipp != null)
                  {
                     variable = app.variablesModel.getVariableByName("murderresult");
                     if(variable != null)
                     {
                        variable.value = tipp.title;
                        app.variablesModel.saveVariable(variable);
                     }
                     app.settingsModel.setSetting("moerder_tipp_current",tipp.title);
                     app.settingsModel.saveEvent({
                        "kind":"moerder_tipp",
                        "name":tipp.title,
                        "day":this.current_day
                     });
                  }
               }
               if(_cb_close != null)
               {
                  _cb_close("tippen");
                  this.hide();
               }
               break;
            case "aendern":
               if(this.current_costs <= 0)
               {
                  this.showTippOptions();
               }
               else if(app.changeCurrency(this.current_costs * -1))
               {
                  app.settingsModel.saveEvent({
                     "kind":"moerder_change",
                     "name":current_choice,
                     "day":this.current_day,
                     "costs":this.current_costs
                  });
                  this.showTippOptions();
               }
               else if(_cb_close != null)
               {
                  _cb_close("payment");
                  this.hide();
               }
               break;
            case "belassen":
               if(_cb_close != null)
               {
                  _cb_close("belassen");
                  this.hide();
               }
         }
      }
      
      private function showTippOptions() : void
      {
         btn_belassen.removeEventListener("triggered",onBtnAction);
         btn_aendern.removeEventListener("triggered",onBtnAction);
         btn_tippen.addEventListener("triggered",onBtnAction);
         var speed:Number = 0.6;
         TweenLite.to(optionsChosen,speed,{"alpha":0});
         TweenLite.to(titleChosenLabel,speed,{"alpha":0});
         optionsChoice.alpha = 0;
         optionsChoice.visible = true;
         titleChoosingLabel.alpha = 0;
         titleChoosingLabel.visible = true;
         btnFwd.alpha = 0;
         btnFwd.visible = true;
         TweenLite.to(optionsChoice,speed,{"alpha":1});
         TweenLite.to(titleChoosingLabel,speed,{"alpha":1});
         TweenLite.to(subtitleLabel,speed,{"alpha":0});
         TweenLite.to(btnFwd,speed,{"alpha":1});
         contentContainer.horizontalScrollPolicy = "on";
         contentContainer.addEventListener("scrollComplete",onScrollComplete);
         this.checkArrows(contentContainer.horizontalPageIndex);
      }
      
      private function setSubtitle() : void
      {
         if(current_costs && current_costs > 0)
         {
            if(current_day >= 6)
            {
               subtitleLabel.text = app.langModel.getLang("murderpopup_lastchance").replace("%s",current_costs);
            }
            else
            {
               subtitleLabel.text = app.langModel.getLang("murderpopup_yousure").replace("%s",current_costs);
            }
         }
         else
         {
            subtitleLabel.text = app.langModel.getLang("murderpopup_changeforfree");
         }
         this.subtitleLabel.validate();
      }
      
      public function show(cb_close:Function = null, sound:String = "popup") : void
      {
         _cb_close = cb_close;
         if(current_choice != null && current_choice != "" && current_choice != "null")
         {
            btnBwd.visible = false;
            btnFwd.visible = false;
            optionsChoice.visible = false;
            optionsChosen.visible = true;
            titleChosenLabel.visible = true;
            titleChoosingLabel.visible = false;
            subtitleLabel.visible = true;
            btn_belassen.addEventListener("triggered",onBtnAction);
            btn_aendern.addEventListener("triggered",onBtnAction);
            contentContainer.horizontalScrollPolicy = "off";
            this.setCurrentChoice();
            this.setSubtitle();
         }
         else
         {
            optionsChoice.visible = true;
            optionsChosen.visible = false;
            titleChosenLabel.visible = false;
            titleChoosingLabel.visible = true;
            subtitleLabel.visible = false;
            btn_tippen.addEventListener("triggered",onBtnAction);
            contentContainer.horizontalScrollPolicy = "on";
            contentContainer.addEventListener("scrollComplete",onScrollComplete);
         }
         bg.height = 500;
         contentContainer.height = bg.height - optionsChoice.height;
         optionsChoice.y = bg.y + bg.height;
         optionsChosen.y = bg.y + bg.height;
         subtitleLabel.y = optionsChosen.y - optionsChosen.height - subtitleLabel.height;
         content.alignPivot("center","center");
         content.x = app.config.stageWidth * 0.5;
         content.y = app.config.stageHeight * 0.5;
         app.playSound(sound);
         this.showFinish();
      }
      
      private function showFinish() : void
      {
         TweenMax.killTweensOf(trans);
         TweenMax.killTweensOf(content);
         this.visible = true;
         TweenMax.fromTo(trans,0.4,{"alpha":0},{"alpha":0.6});
         TweenMax.fromTo(content,0.7,{
            "scaleX":0,
            "scaleY":0,
            "alpha":0
         },{
            "scaleX":this.stageScale,
            "scaleY":this.stageScale,
            "alpha":1,
            "ease":Back.easeInOut
         });
      }
      
      public function hide() : void
      {
         this.hideStart();
      }
      
      private function hideStart() : void
      {
         TweenMax.to(trans,1,{"alpha":0});
         hideTween = TweenMax.to(content,0.7,{
            "scaleX":0,
            "scaleY":0,
            "alpha":0,
            "ease":Back.easeInOut,
            "onComplete":hideFinished
         });
         btn_belassen.removeEventListener("triggered",onBtnAction);
         btn_aendern.removeEventListener("triggered",onBtnAction);
         btn_tippen.removeEventListener("triggered",onBtnAction);
         contentContainer.removeEventListener("scrollComplete",onScrollComplete);
      }
      
      private function hideFinished() : void
      {
         this.visible = false;
         hideTween = null;
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         this._cb_close = null;
         TweenMax.killTweensOf(content);
         TweenMax.killTweensOf(trans);
         btn_belassen.removeEventListener("triggered",onBtnAction);
         btn_aendern.removeEventListener("triggered",onBtnAction);
         btn_tippen.removeEventListener("triggered",onBtnAction);
         contentContainer.removeEventListener("scrollComplete",onScrollComplete);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

