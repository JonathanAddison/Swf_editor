package de.sponsorads.thesign.view.components
{
   import de.sponsorads.thesign.view.MainView;
   import flash.desktop.NativeApplication;
   import flash.events.Event;
   import flash.utils.clearInterval;
   import flash.utils.clearTimeout;
   import flash.utils.setInterval;
   import flash.utils.setTimeout;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   
   public class BgloadInline extends MainView
   {
      
      private static const BGLOADBAR_WIDTH:int = 273;
      
      private static const CONNECTIONINFO_DELAY:int = 15000;
      
      private var lang:String;
      
      private var filenames:Array;
      
      private var barWidth:Number;
      
      private var callback:Function;
      
      private var filesToLoad:Array;
      
      private var filesLoaded:int = 0;
      
      private var stats_id:int = 0;
      
      private var time_passed_interval:uint;
      
      private var time_passed:int = 0;
      
      private var bgloadSprite:Sprite;
      
      private var bgloadBg:Image;
      
      private var bgloadBar:ScrollImage;
      
      private var connectionInfoTimer:uint;
      
      public function BgloadInline(filenames:Array, width:Number = 273, lang:String = "default", cb:Function = null)
      {
         super();
         this.filenames = filenames;
         this.lang = lang;
         this.barWidth = width;
         this.callback = cb;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:starling.events.Event) : void
      {
         bgloadSprite = new Sprite();
         bgloadSprite.y = 0;
         bgloadBg = app.assets.getTextureAsImage("bgload_bar");
         bgloadBg.width = barWidth * app.config.stageScaleX;
         bgloadBg.height = 6 * app.config.stageScaleY;
         bgloadBg.x = 0;
         bgloadBg.y = 0;
         bgloadBg.color = 2368548;
         bgloadSprite.addChild(bgloadBg);
         bgloadBar = new ScrollImage(app.assets.getTexture("bgload_bar"));
         bgloadBar.x = bgloadBg.x;
         bgloadBar.y = bgloadBg.y;
         bgloadBar.width = barWidth * app.config.stageScaleX;
         bgloadBar.height = 6 * app.config.stageScaleY;
         bgloadBar.clipMaskRight = barWidth;
         bgloadBar.color = 16777215;
         bgloadSprite.addChild(bgloadBar);
         addChild(bgloadSprite);
         bgloadBar.clipMaskRight = 0;
         NativeApplication.nativeApplication.addEventListener("activate",onAppActivate);
         NativeApplication.nativeApplication.addEventListener("deactivate",onAppDeactivate);
         this.addEventListener("touch",onTouch);
      }
      
      private function onTouch(evt:TouchEvent = null) : void
      {
         var touch:Touch = evt.getTouch(this);
         if(touch != null)
         {
            if(touch.phase != "hover")
            {
               if(touch.phase == "ended")
               {
                  showConnectionInfo();
               }
            }
         }
         else
         {
            showConnectionInfo();
         }
      }
      
      private function showConnectionInfo() : void
      {
         app.showPopup(app.langModel.getLang("connection_needed"));
      }
      
      private function onAppActivate(evt:flash.events.Event) : void
      {
         this.startBgload();
      }
      
      private function onAppDeactivate(evt:flash.events.Event) : void
      {
         this.stopBgload();
      }
      
      public function startBgload() : void
      {
         connectionInfoTimer = setTimeout(showConnectionInfo,15000);
         app.backgroundLoader.stopLoading();
         app.backgroundLoader.addEventListener("bgload_progress",onBgloadProgress);
         filesToLoad = app.backgroundloadsModel.getFilesByFilenames(filenames,lang);
         if(filesToLoad.length == 0)
         {
            bgloadDone(true);
         }
         else
         {
            app.backgroundLoader.addFilesToLoad(filesToLoad);
         }
         time_passed_interval = setInterval(onTimePassed,1000);
      }
      
      private function onTimePassed() : void
      {
         time_passed += 1000;
      }
      
      public function stopBgload() : void
      {
         clearTimeout(connectionInfoTimer);
         app.backgroundLoader.stopLoading();
      }
      
      private function bgloadDone(success:Boolean = true) : void
      {
         clearTimeout(connectionInfoTimer);
         app.backgroundLoader.removeEventListener("bgload_progress",onBgloadProgress);
         clearInterval(time_passed_interval);
         if(this.callback != null)
         {
            this.callback(success);
            this.callback = null;
         }
      }
      
      private function onBgloadProgress(evt:starling.events.Event) : void
      {
         var i:int = 0;
         var fileFound:Boolean = false;
         switch(evt.data.kind)
         {
            case "file_progress":
            case "network_changed":
               try
               {
                  if(evt.data.networkReachable)
                  {
                     if(evt.data.fileToLoad != null)
                     {
                        fileFound = false;
                        for(i = 0; i < filesToLoad.length; )
                        {
                           if(filesToLoad[i].id == evt.data.fileToLoad.id)
                           {
                              fileFound = true;
                              break;
                           }
                           i++;
                        }
                        if(fileFound)
                        {
                           bgloadBar.clipMaskRight = Math.min(273,273 * (evt.data.fileToLoad.file_progress / 100));
                        }
                     }
                  }
               }
               catch(e:*)
               {
                  app.log("BgloadInline. onBgloadProgress. ERR #1 " + e);
               }
               break;
            case "file_finished":
               for(i = 0; i < filesToLoad.length; )
               {
                  if(filesToLoad[i].id == evt.data.fileToLoad.id)
                  {
                     filesLoaded += 1;
                     break;
                  }
                  i++;
               }
               if(filesLoaded >= filesToLoad.length)
               {
                  bgloadDone(true);
                  evt.data.has_finished = 1;
               }
               sendBgloadProgress(evt.data);
         }
      }
      
      private function sendBgloadProgress(payload:Object) : void
      {
         payload.stats_id = stats_id;
         payload.time_passed = time_passed;
         app.settingsModel.sendStatsBackgroundloads(payload,sendBgloadProgressFinish);
      }
      
      private function sendBgloadProgressFinish(data:Object = null) : void
      {
         if(data != null && data["id"] != null)
         {
            stats_id = data["id"];
         }
      }
      
      private function onRemovedFromStage(event:starling.events.Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         this.removeEventListener("touch",onTouch);
         app.backgroundLoader.removeEventListener("bgload_progress",onBgloadProgress);
         NativeApplication.nativeApplication.removeEventListener("activate",onAppActivate);
         NativeApplication.nativeApplication.removeEventListener("deactivate",onAppDeactivate);
         clearTimeout(connectionInfoTimer);
         clearInterval(time_passed_interval);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

