package de.sponsorads.thesign.view.components
{
   import com.greensock.TweenMax;
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.controls.text.BitmapFontTextRenderer;
   import feathers.core.ITextRenderer;
   import feathers.text.BitmapFontTextFormat;
   import flash.filesystem.File;
   import starling.display.Image;
   import starling.events.Event;
   
   public class FadeText extends MainView
   {
      
      public static const FADETEXT_HIDE:String = "fadetextHasBeenHidden";
      
      private var node:Object = null;
      
      private var payload:Object = null;
      
      private var returnToList:Boolean;
      
      private var language:String;
      
      private var bg_name:String;
      
      private var textimage_name:String;
      
      private var bgload_cancelled:Boolean = false;
      
      private var bgloader:Bgload;
      
      private var bg:Image;
      
      private var bg2:Image;
      
      private var textimage:Image;
      
      private var fadeText:Label;
      
      public function FadeText(node:Object, returnToList:Boolean = true)
      {
         super();
         this.node = node;
         this.payload = node.nodePayload;
         this.returnToList = returnToList;
         this.language = app.settingsModel.getLangugeString();
         this.bg_name = this.payload.bg;
         this.textimage_name = this.payload.text_image;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         var language:String;
         var file:File;
         var texturePath:String;
         app.log("Fadetext #1 " + this.bg_name + " ; " + this.textimage_name);
         this.removeEventListener("addedToStage",onAddedToStage);
         bg = app.assets.getTextureAsImage("trans_white");
         bg.width = app.config.stageWidth;
         bg.height = app.config.stageHeight;
         bg.x = 0;
         bg.y = 0;
         bg.alpha = 0;
         this.addChild(bg);
         language = app.settingsModel.getLangugeString();
         if(this.bg_name != null && this.bg_name != "" || this.textimage_name != null && this.textimage_name != "")
         {
            if(this.bg_name != null && this.bg_name != "")
            {
               if(this.bg_name.indexOf("_de") >= 0 && language != "de")
               {
                  this.bg_name = this.bg_name.replace("_de","_" + language);
               }
               if(app.assets.checkStandaloneTextureName(this.bg_name) === false)
               {
                  file = File.applicationDirectory.resolvePath("assets/graphics/content/fadetexts/" + this.bg_name + ".png");
                  if(file == null || !file.exists)
                  {
                     file = File.applicationDirectory.resolvePath("assets/graphics/content/fadetexts/" + this.bg_name + ".jpg");
                  }
                  app.assets.enqueue(file);
               }
            }
            if(this.textimage_name != null && this.textimage_name != "")
            {
               texturePath = "assets/graphics/content/fadetexts/";
               if(this.textimage_name.indexOf("_de") >= 0 && language != "de")
               {
                  this.textimage_name = this.textimage_name.replace("_de","_" + language);
                  texturePath = texturePath + language + "/";
               }
               if(app.assets.checkStandaloneTextureName(this.textimage_name) === false)
               {
                  file = File.applicationDirectory.resolvePath(texturePath + this.textimage_name + ".png");
                  if(file == null || !file.exists)
                  {
                     file = File.applicationDirectory.resolvePath(texturePath + this.textimage_name + ".jpg");
                  }
                  app.assets.enqueue(file);
               }
            }
            app.assets.loadQueue((function():*
            {
               var onComplete:Function;
               return onComplete = function():void
               {
                  try
                  {
                     setupFadeText();
                  }
                  catch(e:Error)
                  {
                  }
               };
            })());
         }
         else
         {
            setupFadeText();
         }
      }
      
      private function setupFadeText() : void
      {
         if(bg_name != null && bg_name != "")
         {
            bg2 = app.assets.getTextureAsImage(bg_name);
            bg2.width = app.config.stageWidth;
            bg2.height = app.config.stageHeight;
            bg2.x = 0;
            bg2.y = 0;
            addChild(bg2);
         }
         if(textimage_name != null && textimage_name != "")
         {
            textimage = app.assets.getTextureAsImage(textimage_name);
            addChild(textimage);
            textimage.width *= app.config.stageScaleY;
            textimage.height *= app.config.stageScaleY;
            textimage.alignPivot("center","center");
            textimage.x = app.config.stageWidth * 0.5;
            textimage.y = app.config.stageHeight * 0.3;
         }
         else
         {
            fadeText = new Label();
            fadeText.width = app.config.stageWidth;
            fadeText.y = app.config.stageHeight * 0.4;
            fadeText.text = app.langModel.getLang(payload.text_id);
            fadeText.textRendererFactory = function():ITextRenderer
            {
               return new BitmapFontTextRenderer();
            };
            fadeText.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",46 * app.config.stageScaleY,0,"center",-2);
            fadeText.textRendererProperties.wordWrap = false;
            fadeText.alignPivot("left","top");
            addChild(fadeText);
         }
         show();
      }
      
      private function setupBgload() : void
      {
         var next_day:int = int(node.nodePayload["next_day"]);
         var next_day_finished:Boolean = app.backgroundloadsModel.hasDayFinishedLoading(next_day);
         if(next_day_finished)
         {
            this.hide();
            return;
         }
         bgloader = new Bgload(next_day,"default",onBgloadFinished);
         addChild(bgloader);
         bgloader.alignPivot("center","center");
         bgloader.x = app.config.stageWidth * 0.5;
         if(textimage != null)
         {
            bgloader.y = textimage.y + textimage.height + 100 * app.config.stageScaleY;
         }
         else
         {
            bgloader.y = app.config.stageHeight * 0.5;
         }
         TweenMax.fromTo(bgloader,0.8,{"alpha":0},{
            "alpha":1,
            "onComplete":bgloader.startBgload
         });
      }
      
      private function show() : void
      {
         var delay:Number = app.settingsModel.isSkipDelayActive() ? 0.2 : 1.5;
         TweenMax.fromTo(bg,1,{"alpha":0},{"alpha":1});
         if(bg2 != null)
         {
            TweenMax.fromTo(bg2,1,{"alpha":0},{"alpha":1});
         }
         if(textimage != null)
         {
            TweenMax.fromTo(textimage,1,{"alpha":0},{
               "delay":delay,
               "alpha":1,
               "onComplete":showFinished
            });
         }
         else
         {
            TweenMax.fromTo(fadeText,2,{"alpha":0},{
               "delay":delay,
               "alpha":1,
               "onComplete":showFinished
            });
         }
      }
      
      private function showFinished() : void
      {
         this.setupBgload();
      }
      
      private function onBgloadFinished(success:Boolean) : void
      {
         this.bgload_cancelled = !success;
         if(!success)
         {
            app.dispatchEventWith("bgloadIsNeeded",false,{"day":int(node.nodePayload["next_day"])});
         }
         else
         {
            app.dispatchEventWith("bgloadIsNeeded");
         }
         this.hide();
      }
      
      private function hide() : void
      {
         if(!this.bgload_cancelled)
         {
            if(node.nodePayload["next_day"] != null && node.nodePayload["next_day"] != "")
            {
               app.settingsModel.setSetting("current_day",node.nodePayload["next_day"]);
               app.nodesModel.substractDay(this.node.nodePayload["next_day"]);
               if(node.nodePayload["next_day"] == 1)
               {
               }
            }
            if(node.nodePayload.past_nodes_remove == 1)
            {
               app.nodesModel.removeAllPastNodes(node.id);
               app.chatTypesModel.removeAllPastTypes();
            }
         }
         if(returnToList)
         {
            app.addPage("ContainerPage",null,"left");
         }
         var delay:Number = app.settingsModel.isSkipDelayActive() ? 0.2 : 3.5;
         var delay2:Number = app.settingsModel.isSkipDelayActive() ? 0.6 : 5;
         TweenMax.to(bg,0.5,{
            "delay":delay2,
            "alpha":0,
            "onComplete":hideFinished
         });
         if(bgloader != null)
         {
            TweenMax.fromTo(bgloader,1,{"alpha":1},{"alpha":0});
         }
         if(bg2 != null)
         {
            TweenMax.to(bg2,0.5,{
               "delay":delay2,
               "alpha":0
            });
         }
         if(textimage != null)
         {
            TweenMax.to(textimage,1.5,{
               "delay":delay,
               "alpha":0
            });
         }
         else
         {
            TweenMax.to(fadeText,1.5,{
               "delay":delay,
               "alpha":0
            });
         }
      }
      
      private function hideFinished() : void
      {
         this.dispatchEventWith("fadetextHasBeenHidden",false,{
            "node":node,
            "bgload_cancelled":bgload_cancelled
         });
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         node = null;
         bgloader = null;
         if(textimage != null)
         {
            TweenMax.killTweensOf(textimage);
         }
         else
         {
            TweenMax.killTweensOf(fadeText);
         }
         if(bg2 != null)
         {
            TweenMax.killTweensOf(bg2);
         }
         TweenMax.killTweensOf(this);
         TweenMax.killTweensOf(bg);
         if(textimage_name != null && textimage_name != "")
         {
            app.assets.removeTexture(textimage_name);
         }
         if(bg_name != null && bg_name != "")
         {
            app.assets.removeTexture(bg_name);
         }
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

