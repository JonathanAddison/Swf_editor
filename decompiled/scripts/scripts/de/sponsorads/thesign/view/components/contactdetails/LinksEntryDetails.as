package de.sponsorads.thesign.view.components.contactdetails
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import flash.net.URLRequest;
   import flash.net.navigateToURL;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   
   public class LinksEntryDetails extends MainView
   {
      
      public static const ENTRY_CLICKED:String = "linkEntryClicked";
      
      private var linkIcon:Image;
      
      private var linkTitle:Label;
      
      private var smileySprite:Sprite;
      
      private var premium:Image;
      
      public var link:Object;
      
      public var chatType:Object;
      
      public function LinksEntryDetails(param1:Object)
      {
         super();
         this.link = param1;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         chatType = app.chatTypesModel.getTypeById(link.chat_type_id);
         var _loc2_:int = int(app.settingsModel.getSetting("premium_links"));
         if(_loc2_ != 1 || link.is_premium != 1)
         {
            linkIcon = app.assets.getTextureAsImage("icon_links");
            linkIcon.width = 32 * app.config.stageScaleY;
            linkIcon.height = 32 * app.config.stageScaleY;
            linkIcon.x += 4 * app.config.stageScaleX;
            linkIcon.y = 0;
            addChild(linkIcon);
         }
         else if(_loc2_ == 1 && link.is_premium == 1)
         {
            premium = app.assets.getTextureAsImage("star_icon");
            premium.width = 36 * app.config.stageScaleY;
            premium.height = 36 * app.config.stageScaleY;
            premium.x = 0;
            premium.y -= 4 * app.config.stageScaleX;
            addChild(premium);
         }
         linkTitle = new Label();
         linkTitle.height = 46 * app.config.stageScaleY;
         if(_loc2_ != 1 || _loc2_ == 1 && link.is_premium != 1)
         {
            linkTitle.x = linkIcon.x + linkIcon.width + 15 * app.config.stageScaleX;
         }
         else if(_loc2_ == 1 && link.is_premium == 1)
         {
            linkTitle.x = premium.x + premium.width + 15 * app.config.stageScaleX;
         }
         linkTitle.y = 3 * app.config.stageScaleY;
         linkTitle.text = app.langModel.getLang(this.link.text_id);
         linkTitle.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",24 * app.config.stageScaleY,5223077,"left",-4);
         linkTitle.textRendererProperties.wordWrap = false;
         linkTitle.touchable = true;
         addChild(linkTitle);
         setSmileys();
         if(smileySprite != null)
         {
            linkTitle.validate();
            smileySprite.x = linkTitle.x + linkTitle.width + 5 * app.config.stageScaleY;
            smileySprite.y = -(6 * app.config.stageScaleY);
         }
         this.addEventListener("touch",touchHandler);
      }
      
      private function setSmileys() : void
      {
         var _loc2_:int = 0;
         var _loc4_:Image = null;
         var _loc1_:int = 0;
         var _loc3_:int = 0;
         if(link.text_smiley != null && link.text_smiley != "null" && link.text_smiley != "")
         {
            smileySprite = new Sprite();
            addChild(smileySprite);
            _loc2_ = 1;
            if(link.text_smileycount != null && link.text_smileycount != "null" && link.text_smileycount != "")
            {
               _loc2_ = int(link.text_smileycount);
            }
            _loc1_ = 0;
            _loc3_ = 0;
            while(_loc3_ < _loc2_)
            {
               _loc4_ = app.assets.getTextureAsImage(link.text_smiley);
               _loc4_.width = 46 * app.config.stageScaleY;
               _loc4_.height = 46 * app.config.stageScaleY;
               _loc4_.x = _loc1_;
               _loc4_.y = 0;
               smileySprite.addChild(_loc4_);
               _loc1_ = _loc4_.x + _loc4_.width + 2 * app.config.stageScaleY;
               _loc3_++;
            }
         }
      }
      
      private function touchHandler(param1:TouchEvent) : void
      {
         var _loc2_:Touch = param1.getTouch(this);
         if(_loc2_ != null)
         {
            if(_loc2_.phase != "hover")
            {
               if(_loc2_.phase == "ended")
               {
                  this.dispatchEventWith("linkEntryClicked",false,null);
               }
            }
         }
      }
      
      public function showContent() : void
      {
         var _loc1_:String = app.langModel.getLang(this.link.link_url);
         app.log("link showContent " + this.link.link_url + "; " + _loc1_);
         if(_loc1_ != null && _loc1_ != "")
         {
            app.log("link showContent #2");
            navigateToURL(new URLRequest(_loc1_),"_blank");
         }
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         this.removeEventListener("touch",touchHandler);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

