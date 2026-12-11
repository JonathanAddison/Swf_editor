package de.sponsorads.thesign.view.components.minigame.popups
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.controls.text.BitmapFontTextRenderer;
   import feathers.core.ITextRenderer;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class PopupReward extends MainView
   {
      
      private var reward_type:String;
      
      private var reward_amount:Number;
      
      private var trans:Image;
      
      private var titleLabel:Label;
      
      private var rewardLabel:Label;
      
      private var rewardIcon:Image;
      
      private var rewardsSprite:Sprite;
      
      public function PopupReward(param1:String, param2:Number)
      {
         super();
         this.reward_type = param1;
         this.reward_amount = param2;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         var rewardImgName:String;
         var rewardImageWidth:Number;
         var rewardImageHeight:Number;
         var event:Event = param1;
         this.removeEventListener("addedToStage",onAddedToStage);
         trans = app.assets.getTextureAsImage("trans");
         trans.width = 440;
         trans.x = 0;
         trans.y = 0;
         trans.visible = false;
         addChild(trans);
         titleLabel = new Label();
         titleLabel.width = trans.width - 40;
         titleLabel.x = 20;
         titleLabel.y = 40 * app.config.stageScaleY;
         titleLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         titleLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32,9237228,"center",7);
         titleLabel.textRendererProperties.wordWrap = true;
         titleLabel.text = app.langModel.getLang(app.langModel.getLang("hack_success_popup"));
         titleLabel.touchable = false;
         addChild(titleLabel);
         titleLabel.validate();
         rewardsSprite = new Sprite();
         addChild(rewardsSprite);
         rewardImgName = "trans_white";
         rewardImageWidth = 0;
         rewardImageHeight = 0;
         switch(reward_type)
         {
            case "currency":
               rewardImgName = "bic_icon";
               rewardImageWidth = 65;
               rewardImageHeight = 62;
               break;
            case "lifes":
               rewardImgName = "herzen_icon_1";
               rewardImageWidth = 65;
               rewardImageHeight = 60;
               break;
            case "boost_key":
               rewardImgName = "boost_key_icon";
               rewardImageWidth = 44;
               rewardImageHeight = 43;
               break;
            case "boost_bomb":
               rewardImgName = "boost_bomb_icon";
               rewardImageWidth = 44;
               rewardImageHeight = 43;
               break;
            case "boost_block":
               rewardImgName = "boost_block_icon";
               rewardImageWidth = 48;
               rewardImageHeight = 46;
         }
         rewardIcon = app.assets.getTextureAsImage(rewardImgName);
         if(rewardIcon == null)
         {
            rewardIcon = app.assets.getTextureAsImage("trans_white");
         }
         rewardIcon.width = rewardImageWidth;
         rewardIcon.height = rewardImageHeight;
         rewardIcon.x = 0;
         rewardIcon.y = 0;
         rewardsSprite.addChild(rewardIcon);
         rewardLabel = new Label();
         rewardLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         rewardLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",35,9237228,"center",7);
         rewardLabel.textRendererProperties.wordWrap = false;
         rewardLabel.text = String(reward_amount);
         rewardLabel.touchable = false;
         rewardsSprite.addChild(rewardLabel);
         rewardLabel.validate();
         rewardLabel.alignPivot("left","center");
         rewardLabel.x = rewardIcon.x + rewardIcon.width + 20;
         rewardLabel.y = rewardIcon.y + rewardIcon.height * 0.5;
         rewardsSprite.alignPivot("center","top");
         rewardsSprite.x = trans.width * 0.5;
         rewardsSprite.y = titleLabel.y + titleLabel.height + 30 * app.config.stageScaleY;
         this.trans.height = this.height + 20 * app.config.stageScaleY;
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

