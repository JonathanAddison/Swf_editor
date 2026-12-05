package de.sponsorads.thesign.view.components
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Button;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   
   public class NotificationWait extends MainView
   {
      
      public static const SKIP_CLICKED:String = "skipClicked";
      
      public static const HACK_CLICKED:String = "hackClicked";
      
      private var category:Object;
      
      private var skipCost:Number;
      
      private var bg:Image;
      
      private var descLabel:Label;
      
      private var progressLabel:Label;
      
      private var btn_togame:Button;
      
      private var btn_topayment:Button;
      
      public function NotificationWait()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         category = app.gamecategoriesModel.getActiveCategory();
         bg = app.assets.getTextureAsImage("nottificationwait_bg");
         bg.width = app.config.stageWidth;
         bg.height = 382 * app.config.stageScaleY;
         bg.x = 0;
         bg.y = 0;
         addChild(bg);
         descLabel = new Label();
         descLabel.width = app.config.stageWidth;
         descLabel.x = 0;
         descLabel.y = 230 * app.config.stageScaleY;
         descLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",36 * app.config.stageScaleY,13303795,"center",-4);
         descLabel.textRendererProperties.wordWrap = false;
         addChild(descLabel);
         progressLabel = new Label();
         progressLabel.width = app.config.stageWidth;
         progressLabel.x = 0;
         progressLabel.y = 319 * app.config.stageScaleY;
         progressLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32 * app.config.stageScaleY,13303795,"center",-4);
         progressLabel.textRendererProperties.wordWrap = false;
         addChild(progressLabel);
         this.updateSkipCosts();
         app.gamelevelsModel.addEventListener("gameWasFinished",updateSkipCosts);
         btn_togame = new Button();
         btn_togame.width = app.config.stageWidth;
         btn_togame.height = 100 * app.config.stageScaleY;
         btn_togame.x = 0;
         btn_togame.y = this.height - this.getRealHeight() + 70 * app.config.stageScaleY;
         btn_togame.name = "togame";
         btn_togame.addEventListener("triggered",onBtnClicked);
         addChild(btn_togame);
         btn_topayment = new Button();
         btn_topayment.width = app.config.stageWidth;
         btn_topayment.height = 100 * app.config.stageScaleY;
         btn_topayment.x = 0;
         btn_topayment.y = btn_togame.y + btn_togame.height;
         btn_topayment.name = "topayment";
         btn_topayment.addEventListener("triggered",onBtnClicked);
         addChild(btn_topayment);
      }
      
      private function onBtnClicked(evt:Event) : void
      {
         var tut:Object = null;
         var btn:Button = Button(evt.currentTarget);
         var btnName:String = btn.name;
         if(btnName == "togame")
         {
            if(int(app.tutorialsModel.getStatusByKind("first_minigame")) == 1)
            {
               tut = app.tutorialsModel.getTutorialByKind("first_minigame");
               tut.status = 2;
               app.hideTutCircle();
               app.tutorialsModel.saveTutorial(tut,{"status":2});
            }
            this.dispatchEventWith("hackClicked");
            app.addPage("ContainerPage",null,"left",{"subpage":"apps"});
         }
         else
         {
            this.dispatchEventWith("skipClicked");
            app.showPopup(app.langModel.getLang("skip_hack_popup").replace("%s",this.skipCost),"choice",buySkip);
         }
      }
      
      private function touchHandler(evt:TouchEvent) : void
      {
         var touch:Touch = evt.getTouch(this);
         if(touch != null && touch.phase == "ended")
         {
            app.showPopup(app.langModel.getLang("skip_hack_popup").replace("%s",this.skipCost),"choice",buySkip);
         }
      }
      
      private function buySkip(success:Boolean) : void
      {
         var activeCategory:Object = null;
         var changeSuccess:Boolean = false;
         if(success)
         {
            activeCategory = app.gamecategoriesModel.getActiveCategory();
            if(activeCategory != null)
            {
               changeSuccess = app.changeCurrency(this.skipCost * -1);
               if(changeSuccess)
               {
                  app.settingsModel.saveEvent({
                     "kind":"game_skipped",
                     "gamecategory_id":activeCategory["id"],
                     "cost":this.skipCost
                  });
                  app.gamecategoriesModel.resolveActiveCategory(true);
               }
               else
               {
                  app.addPendingPurchase("skip_level",1,this.skipCost,retryBuySkip);
               }
            }
         }
      }
      
      private function retryBuySkip(success:Boolean) : void
      {
         if(success)
         {
            buySkip(true);
         }
      }
      
      public function getRealHeight() : Number
      {
         return this.height - 138 * app.config.stageScaleY;
      }
      
      private function updateSkipCosts(evt:Event = null) : void
      {
         this.skipCost = app.gamelevelsModel.getCatSkipCosts(this.category);
         if(category.type == "stars")
         {
            if(category.goal == 1)
            {
               descLabel.text = app.langModel.getLang("star_collecttocontinue");
            }
            else
            {
               descLabel.text = app.langModel.getLang("stars_collecttocontinue").replace("%s",category.goal);
            }
         }
         else
         {
            descLabel.text = app.langModel.getLang("pct_collecttocontinue").replace("%s",category.goal);
         }
         progressLabel.text = app.langModel.getLang("category_skip_desc").replace("%s",this.skipCost);
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         app.gamelevelsModel.removeEventListener("gameWasFinished",updateSkipCosts);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

