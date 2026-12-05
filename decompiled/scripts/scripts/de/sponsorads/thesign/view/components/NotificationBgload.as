package de.sponsorads.thesign.view.components
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Button;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.events.Event;
   
   public class NotificationBgload extends MainView
   {
      
      public static const NOTIFICATIOM_CLICKED:String = "notificationBgloadClicked";
      
      private var bg:Image;
      
      private var descLabel:Label;
      
      private var progressLabel:Label;
      
      private var btn_togame:Button;
      
      private var btn_topayment:Button;
      
      private var dayToLoad:int;
      
      public function NotificationBgload(dayToLoad:int)
      {
         super();
         this.dayToLoad = dayToLoad;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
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
         this.setDescription();
      }
      
      public function getRealHeight() : Number
      {
         return this.height - 138 * app.config.stageScaleY;
      }
      
      private function onBtnClicked(evt:Event) : void
      {
         this.dispatchEventWith("notificationBgloadClicked",false,{"day":dayToLoad});
      }
      
      private function setDescription() : void
      {
         var i:int = 0;
         var filesToLoad:Array = app.backgroundloadsModel.getUnfinishedFilesUntilDay(dayToLoad);
         var sizeToLoad:Number = 0;
         for(i = 0; i < filesToLoad.length; )
         {
            sizeToLoad += filesToLoad[i]["filesize"];
            i++;
         }
         progressLabel.text = app.langModel.getLang("Hier klicken sobald du wieder online bist");
         descLabel.text = app.langModel.getLang("Daten zum Nachladen erforderlich").replace("%s",sizeToLoad);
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

