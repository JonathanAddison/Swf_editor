package de.sponsorads.thesign.view.components.contactdetails
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   
   public class NotesEntryDetails extends MainView
   {
      
      public static const ENTRY_CLICKED:String = "noteEntryClicked";
      
      private var noteIcon:Image;
      
      private var noteTitle:Label;
      
      private var noteRead:Image;
      
      private var smileySprite:Sprite;
      
      private var premium:Image;
      
      public var note:Object;
      
      public var chatType:Object;
      
      public function NotesEntryDetails(note:Object)
      {
         super();
         this.note = note;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         chatType = app.chatTypesModel.getTypeById(note.chat_type_id);
         var premium_active:int = int(app.settingsModel.getSetting("premium_notes"));
         if(premium_active == 0 || note.is_premium != 1)
         {
            noteIcon = app.assets.getTextureAsImage("icon_notes");
            noteIcon.width = 32 * app.config.stageScaleY;
            noteIcon.height = 32 * app.config.stageScaleY;
            noteIcon.x += 4 * app.config.stageScaleX;
            noteIcon.y = 0;
            addChild(noteIcon);
         }
         else if(note.is_premium == 1)
         {
            premium = app.assets.getTextureAsImage("star_icon");
            premium.width = 36 * app.config.stageScaleY;
            premium.height = 36 * app.config.stageScaleY;
            premium.x = 0;
            premium.y -= 6 * app.config.stageScaleX;
            addChild(premium);
         }
         noteTitle = new Label();
         noteTitle.height = 46 * app.config.stageScaleY;
         if(premium_active != 1 || premium_active == 1 && note.is_premium != 1)
         {
            noteTitle.x = noteIcon.x + noteIcon.width + 15 * app.config.stageScaleX;
         }
         else if(premium_active == 1 && note.is_premium == 1)
         {
            noteTitle.x = premium.x + premium.width + 15 * app.config.stageScaleX;
         }
         noteTitle.y = 1 * app.config.stageScaleY;
         noteTitle.text = app.langModel.getLang(this.note.text_id);
         noteTitle.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",24 * app.config.stageScaleY,5223077,"left",-4);
         noteTitle.textRendererProperties.wordWrap = true;
         noteTitle.touchable = true;
         addChild(noteTitle);
         setSmileys();
         if(smileySprite != null)
         {
            noteTitle.validate();
            smileySprite.x = noteTitle.x + noteTitle.width + 5 * app.config.stageScaleY;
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
         if(note.text_smiley != null && note.text_smiley != "null" && note.text_smiley != "")
         {
            smileySprite = new Sprite();
            addChild(smileySprite);
            smileyCount = 1;
            if(note.text_smileycount != null && note.text_smileycount != "null" && note.text_smileycount != "")
            {
               smileyCount = int(note.text_smileycount);
            }
            smileyX = 0;
            for(i = 0; i < smileyCount; )
            {
               smiley = app.assets.getTextureAsImage(note.text_smiley);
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
                  this.dispatchEventWith("noteEntryClicked",false,null);
               }
            }
         }
      }
      
      public function showContent() : void
      {
         var pictureData:Object = null;
         var filename:String = app.langModel.getLang(note.filename);
         app.log("Notes showContent " + note.filename + "; " + filename);
         if(filename != null && filename != "")
         {
            pictureData = {
               "filename":filename,
               "scale_type":"vertical"
            };
            app.showFullscreenPicture(pictureData,100,100);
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

