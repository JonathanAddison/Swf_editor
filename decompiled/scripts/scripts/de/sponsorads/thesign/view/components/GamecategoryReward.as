package de.sponsorads.thesign.view.components
{
   import de.sponsorads.thesign.view.MainView;
   import de.sponsorads.thesign.view.components.minigame.popups.PopupReward;
   import feathers.controls.Button;
   import feathers.text.BitmapFontTextFormat;
   import starling.events.Event;
   
   public class GamecategoryReward extends MainView
   {
      
      private var rewardBtn:Button;
      
      public var category:Object;
      
      public function GamecategoryReward(category:Object)
      {
         super();
         this.category = category;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         this.checkForOpenReward();
      }
      
      public function checkForOpenReward() : void
      {
         var catRewardReady:Boolean = app.gamelevelsModel.isCatRewardReady(this.category);
         if(rewardBtn == null && catRewardReady && category.reward_received == 0)
         {
            rewardBtn = new Button();
            rewardBtn.width = 400 * app.config.stageScaleY;
            rewardBtn.height = 82 * app.config.stageScaleY;
            rewardBtn.name = "";
            rewardBtn.defaultSkin = app.assets.getTextureAsImage("gamecategory_reward_btn");
            rewardBtn.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",22 * app.config.stageScaleY,17488,"center");
            rewardBtn.defaultLabelProperties.wordWrap = false;
            rewardBtn.label = app.langModel.getLang("fetch_reward");
            rewardBtn.addEventListener("triggered",onFetchReward);
            addChild(rewardBtn);
            rewardBtn.x = 0;
            rewardBtn.y = 0;
         }
      }
      
      private function onFetchReward(evt:Event) : void
      {
         if(category.reward_received != 0)
         {
            return;
         }
         var reward_type:String = this.category.reward_end_type;
         var reward_amount:Number = Number(this.category.reward_end_value);
         category.reward_received = 1;
         app.gamecategoriesModel.saveCategory(category,{"reward_received":1});
         switch(reward_type)
         {
            case "currency":
               app.changeCurrency(reward_amount);
               break;
            case "lifes":
               app.changeLifes(reward_amount);
               break;
            case "boost_key":
               app.changeBoostAmount("key",reward_amount);
               break;
            case "boost_bomb":
               app.changeBoostAmount("bomb",reward_amount);
               break;
            case "boost_block":
               app.changeBoostAmount("block",reward_amount);
         }
         var popupReward:PopupReward = new PopupReward(reward_type,reward_amount);
         app.showPopupSprite(popupReward,"info",null,null,"minigame");
         rewardBtn.removeEventListener("triggered",onFetchReward);
         removeChild(rewardBtn);
         rewardBtn = null;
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

