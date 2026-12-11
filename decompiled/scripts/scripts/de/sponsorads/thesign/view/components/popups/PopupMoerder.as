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
      
      private function onAddedToStage(param1:Event) : void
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
      
      private function onScrollComplete(param1:Event) : void
      {
         this.checkArrows(this.contentContainer.horizontalPageIndex);
      }
      
      private function onArrowClicked(param1:Event) : void
      {
         var _loc2_:int = 0;
         var _loc3_:Button = Button(param1.currentTarget);
         if(_loc3_.name == "bwd")
         {
            _loc2_ = Math.max(0,contentContainer.horizontalPageIndex - 1);
         }
         else if(_loc3_.name == "fwd")
         {
            _loc2_ = Math.min(contentContainer.horizontalPageCount - 1,contentContainer.horizontalPageIndex + 1);
         }
         scrollMoerderTo(_loc2_);
      }
      
      private function scrollMoerderTo(param1:Number) : void
      {
         contentContainer.scrollToPageIndex(param1,0);
         this.checkArrows(param1);
      }
      
      private function checkArrows(param1:Number) : void
      {
         if(param1 == 0)
         {
            btnBwd.visible = false;
         }
         else
         {
            btnBwd.visible = true;
         }
         if(param1 == contentContainer.horizontalPageCount - 1)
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
         var _loc1_:int = 0;
         var _loc2_:* = 0;
         _loc1_ = 0;
         while(_loc1_ < moerder_choices_current.length)
         {
            if(current_choice == moerder_choices_current[_loc1_].title)
            {
               _loc2_ = _loc1_;
               break;
            }
            _loc1_++;
         }
         contentContainer.scrollToPageIndex(_loc2_,0,0);
      }
      
      public function setupChoices() : void
      {
         var _loc4_:Sprite = null;
         var _loc2_:Image = null;
         var _loc7_:Label = null;
         var _loc6_:int = 0;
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
         var _loc5_:Object = app.variablesModel.getVariableByName("geschlecht");
         var _loc3_:String = _loc5_.value;
         var _loc1_:Number = 0;
         _loc6_ = 0;
         while(_loc6_ < moerder_choices_current.length)
         {
            if(!(_loc3_ == "female" && (moerder_choices_current[_loc6_].title == "Lea" || moerder_choices_current[_loc6_].title == "Nora")))
            {
               if(!(_loc3_ == "male" && (moerder_choices_current[_loc6_].title == "Sevi" || moerder_choices_current[_loc6_].title == "Damian")))
               {
                  _loc4_ = new Sprite();
                  _loc4_.x = _loc1_;
                  contentContainer.addChild(_loc4_);
                  _loc7_ = new Label();
                  _loc7_.width = bg.width;
                  _loc7_.x = 0;
                  _loc7_.y = 2;
                  _loc7_.text = app.langModel.getLang(moerder_choices_current[_loc6_].title);
                  _loc7_.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",44,16777215,"center");
                  _loc7_.textRendererProperties.wordWrap = false;
                  _loc4_.addChild(_loc7_);
                  _loc7_.validate();
                  _loc2_ = app.assets.getTextureAsImage(moerder_choices_current[_loc6_].avatar);
                  _loc2_.width = 230;
                  _loc2_.height = 230;
                  _loc2_.x = 0;
                  _loc2_.y = _loc7_.y + _loc7_.height + 15;
                  _loc4_.addChild(_loc2_);
                  _loc2_.alignPivot("center","top");
                  _loc2_.x = bg.width * 0.5;
                  _loc1_ += this.bg.width;
               }
            }
            _loc6_++;
         }
      }
      
      private function onBtnAction(param1:Event) : void
      {
         var _loc5_:int = 0;
         var _loc2_:Object = null;
         var _loc3_:Object = null;
         var _loc4_:Button;
         switch((_loc4_ = Button(param1.currentTarget)).name)
         {
            case "tippen":
               _loc5_ = contentContainer.horizontalPageIndex;
               if(this.moerder_choices_current != null)
               {
                  _loc2_ = this.moerder_choices_current[_loc5_];
                  if(_loc2_ != null)
                  {
                     _loc3_ = app.variablesModel.getVariableByName("murderresult");
                     if(_loc3_ != null)
                     {
                        _loc3_.value = _loc2_.title;
                        app.variablesModel.saveVariable(_loc3_);
                     }
                     app.settingsModel.setSetting("moerder_tipp_current",_loc2_.title);
                     app.settingsModel.saveEvent({
                        "kind":"moerder_tipp",
                        "name":_loc2_.title,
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
         var _loc1_:Number = 0.6;
         TweenLite.to(optionsChosen,_loc1_,{"alpha":0});
         TweenLite.to(titleChosenLabel,_loc1_,{"alpha":0});
         optionsChoice.alpha = 0;
         optionsChoice.visible = true;
         titleChoosingLabel.alpha = 0;
         titleChoosingLabel.visible = true;
         btnFwd.alpha = 0;
         btnFwd.visible = true;
         TweenLite.to(optionsChoice,_loc1_,{"alpha":1});
         TweenLite.to(titleChoosingLabel,_loc1_,{"alpha":1});
         TweenLite.to(subtitleLabel,_loc1_,{"alpha":0});
         TweenLite.to(btnFwd,_loc1_,{"alpha":1});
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
      
      public function show(param1:Function = null, param2:String = "popup") : void
      {
         _cb_close = param1;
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
         app.playSound(param2);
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
      
      private function onRemovedFromStage(param1:Event) : void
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

