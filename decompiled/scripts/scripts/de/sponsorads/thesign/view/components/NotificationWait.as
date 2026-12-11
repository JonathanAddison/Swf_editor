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
      
      private function onAddedToStage(param1:Event) : void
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
      
      private function onBtnClicked(param1:Event) : void
      {
         var _loc3_:Object = null;
         var _loc4_:Button = Button(param1.currentTarget);
         var _loc2_:String = _loc4_.name;
         if(_loc2_ == "togame")
         {
            if(int(app.tutorialsModel.getStatusByKind("first_minigame")) == 1)
            {
               _loc3_ = app.tutorialsModel.getTutorialByKind("first_minigame");
               _loc3_.status = 2;
               app.hideTutCircle();
               app.tutorialsModel.saveTutorial(_loc3_,{"status":2});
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
      
      private function touchHandler(param1:TouchEvent) : void
      {
         var _loc2_:Touch = param1.getTouch(this);
         if(_loc2_ != null && _loc2_.phase == "ended")
         {
            app.showPopup(app.langModel.getLang("skip_hack_popup").replace("%s",this.skipCost),"choice",buySkip);
         }
      }
      
      private function buySkip(param1:Boolean) : void
      {
         var _loc3_:Object = null;
         var _loc2_:Boolean = false;
         if(param1)
         {
            _loc3_ = app.gamecategoriesModel.getActiveCategory();
            if(_loc3_ != null)
            {
               _loc2_ = app.changeCurrency(this.skipCost * -1);
               if(_loc2_)
               {
                  app.settingsModel.saveEvent({
                     "kind":"game_skipped",
                     "gamecategory_id":_loc3_["id"],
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
      
      private function retryBuySkip(param1:Boolean) : void
      {
         if(param1)
         {
            buySkip(true);
         }
      }
      
      public function getRealHeight() : Number
      {
         return this.height - 138 * app.config.stageScaleY;
      }
      
      private function updateSkipCosts(param1:Event = null) : void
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
      
      private function onRemovedFromStage(param1:Event) : void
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

