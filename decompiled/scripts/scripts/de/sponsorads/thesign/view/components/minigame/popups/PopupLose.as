package de.sponsorads.thesign.view.components.minigame.popups
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.controls.text.BitmapFontTextRenderer;
   import feathers.core.ITextRenderer;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.events.Event;
   
   public class PopupLose extends MainView
   {
      
      private var trans:Image;
      
      private var titleLabel:Label;
      
      private var bonuszuegeTitleLabel:Label;
      
      private var bonuszuegeLabel:Label;
      
      private var bonuszuegeAmountLabel:Label;
      
      private var textLabel:Label;
      
      private var heartLabel:Label;
      
      private var heartIcon:Image;
      
      public var level:Object;
      
      public function PopupLose(param1:Object)
      {
         super();
         this.level = param1;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         var bonusturns:Number;
         var turns:Number;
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
         titleLabel.text = app.langModel.getLang("lose_title_popup");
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
         textLabel.text = app.langModel.getLang("lose_heart_popup");
         textLabel.touchable = false;
         addChild(textLabel);
         textLabel.validate();
         heartIcon = app.assets.getTextureAsImage("herzen_icon_1");
         heartIcon.width = 100;
         heartIcon.height = 89;
         addChild(heartIcon);
         heartIcon.alignPivot("center","top");
         heartIcon.x = trans.width * 0.5;
         heartIcon.y = textLabel.y + textLabel.height + 20;
         heartLabel = new Label();
         heartLabel.width = trans.width;
         heartLabel.x = 0;
         heartLabel.y = heartIcon.y + heartIcon.height + 0;
         heartLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         heartLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",36,9237228,"center",7);
         heartLabel.textRendererProperties.wordWrap = true;
         heartLabel.text = "-1";
         heartLabel.touchable = false;
         addChild(heartLabel);
         heartLabel.validate();
         bonusturns = app.gamelevelsModel.getNextBonusturn(this.level);
         turns = app.gamelevelsModel.getTurnsMax(this.level);
         if(bonusturns > 0 && app.adsActive() && app.isAdReady("bonusturns"))
         {
            bonuszuegeTitleLabel = new Label();
            bonuszuegeTitleLabel.width = trans.width - 30;
            bonuszuegeTitleLabel.x = 15;
            bonuszuegeTitleLabel.y = heartLabel.y + heartLabel.height + 30;
            bonuszuegeTitleLabel.textRendererFactory = function():ITextRenderer
            {
               return new BitmapFontTextRenderer();
            };
            bonuszuegeTitleLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",28,5546338,"center",7);
            bonuszuegeTitleLabel.textRendererProperties.wordWrap = true;
            if(this.level.bonusturns == 0)
            {
               if(bonusturns == 1)
               {
                  bonuszuegeTitleLabel.text = app.langModel.getLang("lose_bonusturn_popup");
               }
               else
               {
                  bonuszuegeTitleLabel.text = app.langModel.getLang("lose_bonusturns_popup").replace("%s",bonusturns);
               }
            }
            else if(bonusturns == 1)
            {
               bonuszuegeTitleLabel.text = app.langModel.getLang("lose_wantbonusturn");
            }
            else
            {
               bonuszuegeTitleLabel.text = app.langModel.getLang("lose_wantbonusturns").replace("%s",bonusturns);
            }
            bonuszuegeTitleLabel.touchable = false;
            addChild(bonuszuegeTitleLabel);
            bonuszuegeTitleLabel.validate();
            bonuszuegeLabel = new Label();
            bonuszuegeLabel.x = 15;
            bonuszuegeLabel.y = bonuszuegeTitleLabel.y + bonuszuegeTitleLabel.height + 30;
            bonuszuegeLabel.textRendererFactory = function():ITextRenderer
            {
               return new BitmapFontTextRenderer();
            };
            bonuszuegeLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",38,9237228,"left",7);
            bonuszuegeLabel.textRendererProperties.wordWrap = true;
            bonuszuegeLabel.text = app.langModel.getLang("turns") + ": " + turns;
            bonuszuegeLabel.touchable = false;
            addChild(bonuszuegeLabel);
            bonuszuegeLabel.validate();
            bonuszuegeLabel.alignPivot("center","top");
            bonuszuegeLabel.x = trans.width * 0.5;
            bonuszuegeAmountLabel = new Label();
            bonuszuegeAmountLabel.y = bonuszuegeLabel.y;
            bonuszuegeAmountLabel.textRendererFactory = function():ITextRenderer
            {
               return new BitmapFontTextRenderer();
            };
            bonuszuegeAmountLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",38,3063598,"left",7);
            bonuszuegeAmountLabel.textRendererProperties.wordWrap = true;
            bonuszuegeAmountLabel.text = "+" + bonusturns;
            bonuszuegeAmountLabel.touchable = false;
            addChild(bonuszuegeAmountLabel);
            bonuszuegeAmountLabel.validate();
            bonuszuegeAmountLabel.x = bonuszuegeLabel.x + bonuszuegeLabel.width * 0.5 + 5;
         }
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

