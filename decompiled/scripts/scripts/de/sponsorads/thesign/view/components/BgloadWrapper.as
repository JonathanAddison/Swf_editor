package de.sponsorads.thesign.view.components
{
   import com.greensock.TweenMax;
   import de.sponsorads.thesign.view.MainView;
   import flash.filesystem.File;
   import flash.utils.clearInterval;
   import flash.utils.setInterval;
   import starling.display.Image;
   import starling.events.Event;
   
   public class BgloadWrapper extends MainView
   {
      
      private var language:String;
      
      private var day:int;
      
      private var type:String;
      
      private var callback:Function;
      
      private var stats_id:int = 0;
      
      private var time_passed_interval:uint;
      
      private var time_passed:int = 0;
      
      private var bgloader:Bgload;
      
      private var bg:Image;
      
      private var bg2:Image;
      
      private var has_started:Boolean = false;
      
      public function BgloadWrapper(param1:int = -1, param2:String = "default", param3:Function = null)
      {
         super();
         this.type = param2;
         this.callback = param3;
         this.language = app.settingsModel.getLangugeString();
         this.day = param1;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         var file:File;
         var event:Event = param1;
         this.removeEventListener("addedToStage",onAddedToStage);
         bg = app.assets.getTextureAsImage("trans_white");
         bg.width = app.config.stageWidth;
         bg.height = app.config.stageHeight;
         bg.x = 0;
         bg.y = 0;
         bg.alpha = 0;
         this.addChild(bg);
         file = File.applicationDirectory.resolvePath("assets/graphics/content/fadetexts/fadetext_bg1.jpg");
         app.assets.enqueue(file);
         app.assets.loadQueue((function():*
         {
            var onComplete:Function;
            return onComplete = function():void
            {
               try
               {
                  setupWrapper();
               }
               catch(e:Error)
               {
               }
            };
         })());
      }
      
      private function setupWrapper() : void
      {
         bg2 = app.assets.getTextureAsImage("fadetext_bg1");
         bg2.width = app.config.stageWidth;
         bg2.height = app.config.stageHeight;
         bg2.x = 0;
         bg2.y = 0;
         addChild(bg2);
         bgloader = new Bgload(day,type,bgloadFinished);
         addChild(bgloader);
         bgloader.alignPivot("center","center");
         bgloader.x = app.config.stageWidth * 0.5;
         bgloader.y = app.config.stageHeight * 0.4;
         if(has_started)
         {
            this.startBgload();
         }
      }
      
      public function startBgload() : void
      {
         app.log("BgloadWrapper startBgload" + this.day);
         app.backgroundLoader.addEventListener("bgload_progress",onBgloadProgress);
         if(bgloader != null)
         {
            bgloader.startBgload(this.type,this.day);
         }
         else
         {
            has_started = true;
         }
         time_passed_interval = setInterval(onTimePassed,1000);
      }
      
      private function onTimePassed() : void
      {
         time_passed += 1000;
      }
      
      private function onBgloadProgress(param1:Event) : void
      {
         switch(param1.data.kind)
         {
            case "file_progress":
            case "network_changed":
               break;
            case "file_finished":
               sendBgloadProgress(param1.data);
         }
      }
      
      private function bgloadFinished(param1:Boolean = true) : void
      {
         app.backgroundLoader.removeEventListener("bgload_progress",onBgloadProgress);
         sendBgloadProgress({"has_finished":1});
         clearInterval(time_passed_interval);
         if(this.callback != null)
         {
            this.callback(param1);
            this.callback = null;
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
      
      private function onRemovedFromStage(param1:Event) : void
      {
         app.backgroundLoader.removeEventListener("bgload_progress",onBgloadProgress);
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         clearInterval(time_passed_interval);
         if(bgloader != null)
         {
            TweenMax.killTweensOf(bgloader);
            bgloader = null;
         }
         if(bg2 != null)
         {
            TweenMax.killTweensOf(bg2);
         }
         TweenMax.killTweensOf(this);
         TweenMax.killTweensOf(bg);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

