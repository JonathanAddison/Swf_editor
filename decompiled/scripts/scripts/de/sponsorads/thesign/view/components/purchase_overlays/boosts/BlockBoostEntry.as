package de.sponsorads.thesign.view.components.purchase_overlays.boosts
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.events.Event;
   
   public class BlockBoostEntry extends MainView
   {
      
      public var item:Object;
      
      private var itemBgIcon:Image;
      
      private var itemBg:Image;
      
      private var itemIcon:Image;
      
      private var itemFg:Image;
      
      private var itemDesc:Label;
      
      private var itemPrice:Label;
      
      public function BlockBoostEntry(param1:Object)
      {
         super();
         this.item = param1;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         itemBg = app.assets.getTextureAsImage("item_buy_bg");
         itemBg.width = 600 * app.config.stageScaleY;
         itemBg.height = 178 * app.config.stageScaleY;
         itemBg.x = 0;
         itemBg.y = 0;
         addChild(itemBg);
         itemBgIcon = app.assets.getTextureAsImage("ico-block");
         itemBgIcon.width = 115 * app.config.stageScaleY;
         itemBgIcon.height = 115 * app.config.stageScaleY;
         itemBgIcon.x = 75 * app.config.stageScaleY;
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
         itemDesc = new Label();
         itemDesc.width = 260 * app.config.stageScaleY;
         itemDesc.text = app.langModel.getLang("x Block-Boosts").replace("%s",item.quantity);
         itemDesc.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",33 * app.config.stageScaleY,59369,"center",-4);
         itemDesc.textRendererProperties.wordWrap = false;
         addChild(itemDesc);
         itemDesc.validate();
         itemDesc.alignPivot("right","top");
         itemDesc.x = itemBg.width - 10 * app.config.stageScaleY;
         itemDesc.y = 30 * app.config.stageScaleY;
         itemPrice = new Label();
         itemPrice.width = 260 * app.config.stageScaleY;
         itemPrice.text = item.price + " BicS";
         itemPrice.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",42 * app.config.stageScaleY,16776959,"center",-4);
         itemPrice.textRendererProperties.wordWrap = false;
         addChild(itemPrice);
         itemPrice.validate();
         itemPrice.alignPivot("right","top");
         itemPrice.x = itemDesc.x;
         itemPrice.y = itemDesc.y + itemDesc.height + 37 * app.config.stageScaleY;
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

