package de.sponsorads.thesign.view.components.purchase_overlays.lifes
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.events.Event;
   
   public class LifesOverlayEntryWhatsapp extends MainView
   {
      
      private var itemBg:Image;
      
      private var itemBgIcon:Image;
      
      private var itemIcon:Image;
      
      private var itemFg:Image;
      
      private var itemDesc:Label;
      
      private var itemPrice:Label;
      
      public function LifesOverlayEntryWhatsapp()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         var share_heart_amount:Number = Number(app.settingsModel.getSetting("share_heart_whatsapp_reward"));
         itemBg = app.assets.getTextureAsImage("item_buy_bg");
         itemBg.width = 600 * app.config.stageScaleY;
         itemBg.height = 178 * app.config.stageScaleY;
         itemBg.x = 0;
         itemBg.y = 0;
         addChild(itemBg);
         itemBgIcon = app.assets.getTextureAsImage("h2");
         itemBgIcon.width = 115 * app.config.stageScaleY;
         itemBgIcon.height = 115 * app.config.stageScaleY;
         itemBgIcon.x = 78 * app.config.stageScaleY;
         itemBgIcon.y = 34 * app.config.stageScaleY;
         addChild(itemBgIcon);
         itemFg = app.assets.getTextureAsImage("payitem_font-back");
         itemFg.width = 310 * app.config.stageScaleY;
         itemFg.height = 142 * app.config.stageScaleY;
         itemFg.color = 513;
         addChild(itemFg);
         itemFg.alignPivot("right","top");
         itemFg.x = itemBg.width;
         itemFg.y = 20 * app.config.stageScaleY;
         itemIcon = app.assets.getTextureAsImage("ico-whats");
         itemIcon.width = 59 * app.config.stageScaleY;
         itemIcon.height = 58 * app.config.stageScaleY;
         itemIcon.x = 250 * app.config.stageScaleY;
         itemIcon.y = 101 * app.config.stageScaleY;
         addChild(itemIcon);
         itemDesc = new Label();
         itemDesc.width = 300 * app.config.stageScaleY;
         itemDesc.text = app.langModel.getLang("x Herzen").replace("%s",share_heart_amount);
         itemDesc.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",46 * app.config.stageScaleY,59369,"center",-4);
         itemDesc.textRendererProperties.wordWrap = false;
         addChild(itemDesc);
         itemDesc.validate();
         itemDesc.alignPivot("right","top");
         itemDesc.x = itemBg.width - 10 * app.config.stageScaleY;
         itemDesc.y = 30 * app.config.stageScaleY;
         itemPrice = new Label();
         itemPrice.width = 300 * app.config.stageScaleY;
         itemPrice.text = app.langModel.getLang("heart_whatsapp_share_desc");
         itemPrice.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",28 * app.config.stageScaleY,16776959,"center",-4);
         itemPrice.textRendererProperties.wordWrap = false;
         addChild(itemPrice);
         itemPrice.validate();
         itemPrice.alignPivot("right","top");
         itemPrice.x = itemDesc.x;
         itemPrice.y = itemDesc.y + itemDesc.height + 37 * app.config.stageScaleY;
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

