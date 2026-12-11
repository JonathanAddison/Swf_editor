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
      
      private function onAddedToStage(param1:Event) : void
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
      
      public function setChatType(param1:Object) : void
      {
         this.chatType = param1;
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
         var _loc1_:LinksEntryDetails = null;
         var _loc4_:Number = NaN;
         this.unloadContent();
         links = app.linksModel.getLinkByChatTypeId(chatType.id);
         var _loc3_:Number = 0;
         var _loc2_:Number = 0;
         _loc4_ = 0;
         while(_loc4_ < links.length)
         {
            _loc1_ = new LinksEntryDetails(links[_loc4_]);
            _loc1_.x = _loc2_;
            _loc1_.y = _loc3_;
            _loc1_.addEventListener("linkEntryClicked",onLinkListEntryClicked);
            linkContent.addChild(_loc1_);
            _loc3_ += _loc1_.height + 10 * app.config.stageScaleX;
            _loc4_++;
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
      
      private function onLinkListEntryClicked(param1:Event) : void
      {
         if(!this.is_clickable)
         {
            return;
         }
         app.playSound("click");
         var _loc3_:int = int(app.settingsModel.getSetting("premium_links"));
         var _loc4_:Boolean = app.settingsModel.hasPremium();
         var _loc2_:LinksEntryDetails = LinksEntryDetails(param1.currentTarget);
         if(_loc3_ == 1 && _loc2_.link.is_premium != 0 && !_loc4_)
         {
            app.showPaymentOverlay("default",true);
         }
         else
         {
            _loc2_.showContent();
         }
      }
      
      public function setClickable(param1:Boolean) : void
      {
         this.is_clickable = param1;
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

