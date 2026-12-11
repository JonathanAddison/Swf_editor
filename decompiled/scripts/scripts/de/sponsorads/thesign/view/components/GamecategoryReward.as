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
      
      public function GamecategoryReward(param1:Object)
      {
         super();
         this.category = param1;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         this.checkForOpenReward();
      }
      
      public function checkForOpenReward() : void
      {
         var _loc1_:Boolean = app.gamelevelsModel.isCatRewardReady(this.category);
         if(rewardBtn == null && _loc1_ && category.reward_received == 0)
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
      
      private function onFetchReward(param1:Event) : void
      {
         if(category.reward_received != 0)
         {
            return;
         }
         var _loc3_:String = this.category.reward_end_type;
         var _loc2_:Number = Number(this.category.reward_end_value);
         category.reward_received = 1;
         app.gamecategoriesModel.saveCategory(category,{"reward_received":1});
         switch(_loc3_)
         {
            case "currency":
               app.changeCurrency(_loc2_);
               break;
            case "lifes":
               app.changeLifes(_loc2_);
               break;
            case "boost_key":
               app.changeBoostAmount("key",_loc2_);
               break;
            case "boost_bomb":
               app.changeBoostAmount("bomb",_loc2_);
               break;
            case "boost_block":
               app.changeBoostAmount("block",_loc2_);
         }
         var _loc4_:PopupReward = new PopupReward(_loc3_,_loc2_);
         app.showPopupSprite(_loc4_,"info",null,null,"minigame");
         rewardBtn.removeEventListener("triggered",onFetchReward);
         removeChild(rewardBtn);
         rewardBtn = null;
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

