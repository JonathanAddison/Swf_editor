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
      
      public function BgloadWrapper(day:int = -1, type:String = "default", cb:Function = null)
      {
         super();
         this.type = type;
         this.callback = cb;
         this.language = app.settingsModel.getLangugeString();
         this.day = day;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         var file:File;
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
      
      private function onBgloadProgress(evt:Event) : void
      {
         switch(evt.data.kind)
         {
            case "file_progress":
            case "network_changed":
               break;
            case "file_finished":
               sendBgloadProgress(evt.data);
         }
      }
      
      private function bgloadFinished(success:Boolean = true) : void
      {
         app.backgroundLoader.removeEventListener("bgload_progress",onBgloadProgress);
         sendBgloadProgress({"has_finished":1});
         clearInterval(time_passed_interval);
         if(this.callback != null)
         {
            this.callback(success);
            this.callback = null;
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
      
      private function onRemovedFromStage(event:Event) : void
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

