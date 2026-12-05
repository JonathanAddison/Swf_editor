package de.sponsorads.thesign.view.components
{
   import de.sponsorads.thesign.view.MainView;
   import flash.filesystem.File;
   import starling.display.Image;
   import starling.events.Event;
   
   public class PageBg extends MainView
   {
      
      private var _current_bg:String = "";
      
      private var scaleWidth:Boolean;
      
      private var scaleHeight:Boolean;
      
      private var bg:Image;
      
      private var color:uint = 4294967295;
      
      public function PageBg(current_bg:String = "")
      {
         super();
         this._current_bg = current_bg;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         if(_current_bg != "")
         {
            this.loadBg();
         }
         this.touchable = false;
      }
      
      public function loadBg(bg:String = "", scaleWidth:Boolean = false, scaleHeight:Boolean = false) : void
      {
         if(bg != "")
         {
            this._current_bg = bg;
         }
         if(_current_bg == "")
         {
            return;
         }
         this.scaleWidth = scaleWidth;
         this.scaleHeight = scaleHeight;
         if(app.assets.getTexture(this._current_bg))
         {
            this.setupBg();
         }
         else
         {
            app.assets.enqueue(File.applicationDirectory.resolvePath("assets/graphics/content/bgs/" + this._current_bg + ".jpg"),File.applicationDirectory.resolvePath("assets/graphics/content/bgs/" + this._current_bg + ".png"));
            app.assets.loadQueue((function():*
            {
               var onComplete:Function;
               return onComplete = function():void
               {
                  try
                  {
                     setupBg();
                  }
                  catch(e:Error)
                  {
                  }
               };
            })());
         }
      }
      
      public function setColor(color:uint) : void
      {
         this.color = color;
         if(this.color != -1 && bg)
         {
            bg.color = this.color;
         }
      }
      
      private function setupBg() : void
      {
         bg = app.assets.getTextureAsImage(this._current_bg);
         this.addChild(bg);
         if(this.color != -1)
         {
            bg.color = this.color;
         }
         bg.alignPivot("center","top");
         if(bg.width < app.config.stageWidth)
         {
            bg.height += app.config.stageWidth - bg.width;
            bg.width = app.config.stageWidth;
         }
         if(this.scaleWidth && bg.width > app.config.stageWidth)
         {
            bg.height -= bg.width - app.config.stageWidth;
            bg.width = app.config.stageWidth;
         }
         if(bg.height < app.config.stageHeight)
         {
            if(this.scaleHeight)
            {
               bg.width += app.config.stageHeight - bg.height;
            }
            bg.height = app.config.stageHeight;
         }
         bg.x = app.config.stageWidth * 0.5;
         bg.y = 0;
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
      
      public function get current_bg() : String
      {
         return _current_bg;
      }
   }
}

