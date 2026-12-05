package de.sponsorads.thesign.view.pages
{
   import com.greensock.TweenLite;
   import com.greensock.TweenMax;
   import de.sponsorads.thesign.view.components.PageContent;
   import feathers.controls.Button;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class Episodeinfo extends Page implements IPage
   {
      
      private var content:PageContent;
      
      private var bg:Image;
      
      private var container:Sprite;
      
      private var title:Label;
      
      private var desc:Label;
      
      private var submitBtn:Button;
      
      private var currentEpisode:Number = 1;
      
      private var currentNode:Object;
      
      private var episodeInfos:Object = {
         1:{
            "background":"episodeinfo_bg",
            "title":"Episode 1",
            "description":"episodeinfo_desc"
         },
         2:{
            "background":"episodeinfo2_bg",
            "title":"Episode 2",
            "description":"episodeinfo2_desc"
         },
         3:{
            "background":"episodeinfo3_bg",
            "title":"Episode 3",
            "description":"episodeinfo3_desc"
         },
         4:{
            "background":"episodeinfo4_bg",
            "title":"Episode 4",
            "description":"episodeinfo4_desc"
         },
         5:{
            "background":"episodeinfo5_bg",
            "title":"Episode 5",
            "description":"episodeinfo5_desc"
         }
      };
      
      public function Episodeinfo()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         content = new PageContent();
         content.x = 0;
         content.y = 0;
         addChild(content);
         content.setBg("bg_chat",false,true);
         container = new Sprite();
         addChild(container);
         title = new Label();
         title.width = app.config.stageWidth;
         title.x = 0;
         title.y = 420 * app.config.stageScaleY;
         title.text = "";
         title.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",54 * app.config.stageScaleY,16777215,"center",-4);
         title.textRendererProperties.wordWrap = false;
         title.touchable = false;
         container.addChild(title);
         desc = new Label();
         desc.width = app.config.stageWidth * 0.8;
         desc.text = "";
         desc.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",36 * app.config.stageScaleY,16777215,"left",6);
         desc.textRendererProperties.wordWrap = true;
         desc.touchable = false;
         container.addChild(desc);
         submitBtn = new Button();
         submitBtn.width = 300 * app.config.stageScaleY;
         submitBtn.height = 97 * app.config.stageScaleY;
         submitBtn.name = "confirm";
         submitBtn.defaultSkin = app.assets.getTextureAsImage("button_genderconfirm_bg");
         submitBtn.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32 * app.config.stageScaleY,13348069,"center");
         submitBtn.defaultLabelProperties.wordWrap = false;
         submitBtn.label = app.langModel.getLang("start");
         submitBtn.addEventListener("triggered",onSubmit);
         container.addChild(submitBtn);
         submitBtn.alignPivot("center","bottom");
         submitBtn.x = app.config.stageWidth * 0.5;
         submitBtn.y = app.config.stageHeight - 100 * app.config.stageScaleY;
         this.visible = false;
      }
      
      private function onSubmit(evt:Event) : void
      {
         var tutEpisode:Object = null;
         if(currentEpisode == 1)
         {
            tutEpisode = app.tutorialsModel.getTutorialByKind("episodeinfo");
            if(tutEpisode)
            {
               tutEpisode.status = 1;
               app.tutorialsModel.saveTutorial(tutEpisode,{"status":1});
            }
            app.loadFirstPage();
         }
         else
         {
            TweenLite.to(this,0,{
               "delay":1.2,
               "onComplete":app.nodesModel.prepareNextChapter,
               "onCompleteParams":[currentNode]
            });
            app.addPage("ContainerPage");
         }
      }
      
      public function setEpisode(episode:Number, node:Object = null) : void
      {
         var episodeInfo:Object = null;
         app.log("setEpisode " + episode);
         currentEpisode = episode;
         currentNode = node;
         if(episodeInfos[currentEpisode] != null)
         {
            episodeInfo = episodeInfos[currentEpisode];
         }
         else
         {
            episodeInfo = episodeInfos[1];
         }
         app.log("setEpisode bg " + episodeInfo.background);
         if(bg != null)
         {
            container.removeChild(bg);
         }
         bg = app.assets.getTextureAsImage(episodeInfo.background);
         bg.width = 640 * app.config.stageScaleY;
         bg.height = 720 * app.config.stageScaleY;
         bg.x = 0;
         bg.y = 0;
         container.addChildAt(bg,0);
         var bgRatio:Number = bg.height / bg.width;
         bg.width = app.config.stageWidth;
         bg.height = bg.width * bgRatio;
         title.text = app.langModel.getLang(episodeInfo.title);
         title.validate();
         desc.text = app.langModel.getLang(episodeInfo.description);
         desc.validate();
         desc.alignPivot("center","top");
         desc.x = app.config.stageWidth * 0.5;
         desc.y = title.y + title.height + 70 * app.config.stageScaleY;
         container.alpha = 0;
      }
      
      override public function show(animation:String = "none") : void
      {
         this.removeEventListener("hideIsFinished",hideFinished);
         app.log("Episodeinfo show");
         super.show(animation);
         if(currentEpisode > 1)
         {
            TweenMax.fromTo(container,1,{"alpha":0},{
               "delay":0.3,
               "alpha":1
            });
         }
         else
         {
            container.alpha = 1;
         }
      }
      
      override public function hide(direction:String = "none") : void
      {
         this.addEventListener("hideIsFinished",hideFinished);
         super.hide(direction);
      }
      
      private function hideFinished(evt:Event) : void
      {
         this.removeEventListener("hideIsFinished",hideFinished);
         this.visible = false;
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

