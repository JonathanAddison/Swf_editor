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
      
      public function BgloadInline(param1:Array, param2:Number = 273, param3:String = "default", param4:Function = null)
      {
         super();
         this.filenames = param1;
         this.lang = param3;
         this.barWidth = param2;
         this.callback = param4;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:starling.events.Event) : void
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
      
      private function onTouch(param1:TouchEvent = null) : void
      {
         var _loc2_:Touch = param1.getTouch(this);
         if(_loc2_ != null)
         {
            if(_loc2_.phase != "hover")
            {
               if(_loc2_.phase == "ended")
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
      
      private function onAppActivate(param1:flash.events.Event) : void
      {
         this.startBgload();
      }
      
      private function onAppDeactivate(param1:flash.events.Event) : void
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
      
      private function bgloadDone(param1:Boolean = true) : void
      {
         clearTimeout(connectionInfoTimer);
         app.backgroundLoader.removeEventListener("bgload_progress",onBgloadProgress);
         clearInterval(time_passed_interval);
         if(this.callback != null)
         {
            this.callback(param1);
            this.callback = null;
         }
      }
      
      private function onBgloadProgress(param1:starling.events.Event) : void
      {
         var _loc2_:int = 0;
         var _loc3_:Boolean = false;
         switch(param1.data.kind)
         {
            case "file_progress":
            case "network_changed":
               try
               {
                  if(param1.data.networkReachable)
                  {
                     if(param1.data.fileToLoad != null)
                     {
                        _loc3_ = false;
                        _loc2_ = 0;
                        while(_loc2_ < filesToLoad.length)
                        {
                           if(filesToLoad[_loc2_].id == param1.data.fileToLoad.id)
                           {
                              _loc3_ = true;
                              break;
                           }
                           _loc2_++;
                        }
                        if(_loc3_)
                        {
                           bgloadBar.clipMaskRight = Math.min(273,273 * (param1.data.fileToLoad.file_progress / 100));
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
               _loc2_ = 0;
               while(_loc2_ < filesToLoad.length)
               {
                  if(filesToLoad[_loc2_].id == param1.data.fileToLoad.id)
                  {
                     filesLoaded += 1;
                     break;
                  }
                  _loc2_++;
               }
               if(filesLoaded >= filesToLoad.length)
               {
                  bgloadDone(true);
                  param1.data.has_finished = 1;
               }
               sendBgloadProgress(param1.data);
         }
      }
      
      private function sendBgloadProgress(param1:Object) : void
      {
         param1.stats_id = stats_id;
         param1.time_passed = time_passed;
         app.settingsModel.sendStatsBackgroundloads(param1,sendBgloadProgressFinish);
      }
      
      private function sendBgloadProgressFinish(param1:Object = null) : void
      {
         if(param1 != null && param1["id"] != null)
         {
            stats_id = param1["id"];
         }
      }
      
      private function onRemovedFromStage(param1:starling.events.Event) : void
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

