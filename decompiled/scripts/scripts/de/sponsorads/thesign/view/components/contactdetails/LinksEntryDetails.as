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
      
      public function LinksEntryDetails(link:Object)
      {
         super();
         this.link = link;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         chatType = app.chatTypesModel.getTypeById(link.chat_type_id);
         var premium_active:int = int(app.settingsModel.getSetting("premium_links"));
         if(premium_active != 1 || link.is_premium != 1)
         {
            linkIcon = app.assets.getTextureAsImage("icon_links");
            linkIcon.width = 32 * app.config.stageScaleY;
            linkIcon.height = 32 * app.config.stageScaleY;
            linkIcon.x += 4 * app.config.stageScaleX;
            linkIcon.y = 0;
            addChild(linkIcon);
         }
         else if(premium_active == 1 && link.is_premium == 1)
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
         if(premium_active != 1 || premium_active == 1 && link.is_premium != 1)
         {
            linkTitle.x = linkIcon.x + linkIcon.width + 15 * app.config.stageScaleX;
         }
         else if(premium_active == 1 && link.is_premium == 1)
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
         var smileyCount:int = 0;
         var smiley:Image = null;
         var smileyX:int = 0;
         var i:int = 0;
         if(link.text_smiley != null && link.text_smiley != "null" && link.text_smiley != "")
         {
            smileySprite = new Sprite();
            addChild(smileySprite);
            smileyCount = 1;
            if(link.text_smileycount != null && link.text_smileycount != "null" && link.text_smileycount != "")
            {
               smileyCount = int(link.text_smileycount);
            }
            smileyX = 0;
            for(i = 0; i < smileyCount; )
            {
               smiley = app.assets.getTextureAsImage(link.text_smiley);
               smiley.width = 46 * app.config.stageScaleY;
               smiley.height = 46 * app.config.stageScaleY;
               smiley.x = smileyX;
               smiley.y = 0;
               smileySprite.addChild(smiley);
               smileyX = smiley.x + smiley.width + 2 * app.config.stageScaleY;
               i++;
            }
         }
      }
      
      private function touchHandler(evt:TouchEvent) : void
      {
         var touch:Touch = evt.getTouch(this);
         if(touch != null)
         {
            if(touch.phase != "hover")
            {
               if(touch.phase == "ended")
               {
                  this.dispatchEventWith("linkEntryClicked",false,null);
               }
            }
         }
      }
      
      public function showContent() : void
      {
         var link:String = app.langModel.getLang(this.link.link_url);
         app.log("link showContent " + this.link.link_url + "; " + link);
         if(link != null && link != "")
         {
            app.log("link showContent #2");
            navigateToURL(new URLRequest(link),"_blank");
         }
      }
      
      private function onRemovedFromStage(event:Event) : void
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

