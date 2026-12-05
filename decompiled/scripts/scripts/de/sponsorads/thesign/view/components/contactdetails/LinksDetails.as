package de.sponsorads.thesign.view.components.contactdetails
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class LinksDetails extends MainView
   {
      
      private var linkContent:Sprite;
      
      private var linkTitle:Label;
      
      private var linkNone:Label;
      
      private var linkLine:Image;
      
      private var links:Array;
      
      private var is_clickable:Boolean = true;
      
      private var chatType:Object;
      
      public function LinksDetails()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         linkTitle = new Label();
         linkTitle.width = app.config.stageWidth;
         linkTitle.x = 30 * app.config.stageScaleX;
         linkTitle.y = 0;
         linkTitle.text = app.langModel.getLang("Links");
         linkTitle.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",34 * app.config.stageScaleY,16777215,"left",-4);
         linkTitle.textRendererProperties.wordWrap = false;
         linkTitle.touchable = false;
         addChild(linkTitle);
         linkContent = new Sprite();
         linkContent.x = 0;
         linkContent.y = 0;
         addChild(linkContent);
         linkLine = app.assets.getTextureAsImage("line_white");
         linkLine.width = app.config.stageWidth - 40 * app.config.stageScaleY;
         linkLine.height = 2 * app.config.stageScaleY;
         linkLine.x = 20 * app.config.stageScaleY;
         linkLine.color = 2236962;
         addChild(linkLine);
      }
      
      public function setChatType(chatType:Object) : void
      {
         this.chatType = chatType;
         setLinks();
      }
      
      public function unloadContent() : void
      {
         while(linkContent.numChildren > 0)
         {
            linkContent.removeChildAt(0);
         }
      }
      
      public function setLinks() : void
      {
         var entry:LinksEntryDetails = null;
         var i:Number = NaN;
         this.unloadContent();
         links = app.linksModel.getLinkByChatTypeId(chatType.id);
         var y:Number = 0;
         var x:Number = 0;
         for(i = 0; i < links.length; )
         {
            entry = new LinksEntryDetails(links[i]);
            entry.x = x;
            entry.y = y;
            entry.addEventListener("linkEntryClicked",onLinkListEntryClicked);
            linkContent.addChild(entry);
            y += entry.height + 10 * app.config.stageScaleX;
            i++;
         }
         if(linkContent.numChildren == 0)
         {
            linkNone = new Label();
            linkNone.width = app.config.stageWidth;
            linkNone.x = 0;
            linkNone.y = 0;
            linkNone.text = app.langModel.getLang("Keine Links gefunden");
            linkNone.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",24 * app.config.stageScaleY,16777215,"left",-4);
            linkNone.textRendererProperties.wordWrap = false;
            linkNone.touchable = false;
            linkContent.addChild(linkNone);
         }
         app.dispatchBgLoadFinished();
      }
      
      public function positionItems() : void
      {
         linkContent.x = 30 * app.config.stageScaleX;
         linkContent.y = linkTitle.y + linkTitle.height + 15 * app.config.stageScaleY;
         linkLine.y = linkContent.y + linkContent.height + 30 * app.config.stageScaleY;
      }
      
      private function onLinkListEntryClicked(evt:Event) : void
      {
         if(!this.is_clickable)
         {
            return;
         }
         app.playSound("click");
         var premium_active:int = int(app.settingsModel.getSetting("premium_links"));
         var premium:Boolean = app.settingsModel.hasPremium();
         var entry:LinksEntryDetails = LinksEntryDetails(evt.currentTarget);
         if(premium_active == 1 && entry.link.is_premium != 0 && !premium)
         {
            app.showPaymentOverlay("default",true);
         }
         else
         {
            entry.showContent();
         }
      }
      
      public function setClickable(bool:Boolean) : void
      {
         this.is_clickable = bool;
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

