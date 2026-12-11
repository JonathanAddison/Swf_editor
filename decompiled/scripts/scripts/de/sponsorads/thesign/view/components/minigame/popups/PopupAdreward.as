package de.sponsorads.thesign.view.components.minigame.popups
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.controls.text.BitmapFontTextRenderer;
   import feathers.core.ITextRenderer;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.events.Event;
   
   public class PopupAdreward extends MainView
   {
      
      private var trans:Image;
      
      private var titleLabel:Label;
      
      private var textLabel:Label;
      
      private var rewardLabel:Label;
      
      private var rewardIcon:Image;
      
      private var level:Object;
      
      public function PopupAdreward(param1:Object)
      {
         super();
         this.level = param1;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         var earned_amount:Number;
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
         titleLabel.y = 30;
         titleLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         titleLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",36,16777215,"center",7);
         titleLabel.textRendererProperties.wordWrap = true;
         titleLabel.text = app.langModel.getLang("Video-Bonus");
         titleLabel.touchable = false;
         addChild(titleLabel);
         titleLabel.validate();
         textLabel = new Label();
         textLabel.width = trans.width - 40;
         textLabel.x = 20;
         textLabel.y = titleLabel.y + titleLabel.height + 30;
         textLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         textLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",26,9237228,"center",7);
         textLabel.textRendererProperties.wordWrap = true;
         textLabel.text = app.langModel.getLang("reward_bonus_popup");
         textLabel.touchable = false;
         addChild(textLabel);
         textLabel.validate();
         rewardIcon = app.assets.getTextureAsImage("bic_icon");
         rewardIcon.width = 45;
         rewardIcon.height = 63;
         addChild(rewardIcon);
         rewardIcon.alignPivot("center","top");
         rewardIcon.x = trans.width * 0.5;
         rewardIcon.y = textLabel.y + textLabel.height + 30;
         earned_amount = app.gamelevelsModel.getLevelWins(level);
         rewardLabel = new Label();
         rewardLabel.width = trans.width;
         rewardLabel.x = 0;
         rewardLabel.y = rewardIcon.y + rewardIcon.height + 10;
         rewardLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         rewardLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",36,9237228,"center",7);
         rewardLabel.textRendererProperties.wordWrap = true;
         rewardLabel.text = "" + earned_amount;
         rewardLabel.touchable = false;
         addChild(rewardLabel);
         rewardLabel.validate();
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

