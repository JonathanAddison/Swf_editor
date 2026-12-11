package de.sponsorads.thesign.view.pages
{
   import de.sponsorads.thesign.view.components.PageContent;
   import feathers.controls.Button;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import flash.net.URLRequest;
   import flash.net.navigateToURL;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class GameOver extends Page implements IPage
   {
      
      private var content:PageContent;
      
      private var bg:Image;
      
      private var title:Label;
      
      private var desc:Label;
      
      private var submitBtn:Button;
      
      private var socialSprite:Sprite;
      
      private var fbBtn:Button;
      
      private var instaBtn:Button;
      
      private var twitterBtn:Button;
      
      public function GameOver()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         content = new PageContent();
         content.x = 0;
         content.y = 0;
         addChild(content);
         content.setBg("bg_chat",false,true);
         bg = app.assets.getTextureAsImage("episodeinfo4_bg");
         bg.width = 640 * app.config.stageScaleY;
         bg.height = 720 * app.config.stageScaleY;
         bg.x = 0;
         bg.y = 0;
         addChild(bg);
         var _loc2_:Number = bg.height / bg.width;
         bg.width = app.config.stageWidth;
         bg.height = bg.width * _loc2_;
         title = new Label();
         title.width = app.config.stageWidth;
         title.x = 0;
         title.y = 300 * app.config.stageScaleY;
         title.text = app.langModel.getLang("Ende Episode 1");
         title.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",54 * app.config.stageScaleY,16777215,"center",-4);
         title.textRendererProperties.wordWrap = false;
         title.touchable = false;
         addChild(title);
         title.validate();
         desc = new Label();
         desc.width = app.config.stageWidth * 0.8;
         desc.text = app.langModel.getLang("episodeend_desc");
         desc.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",36 * app.config.stageScaleY,16777215,"left",6);
         desc.textRendererProperties.wordWrap = true;
         desc.touchable = false;
         addChild(desc);
         desc.validate();
         desc.alignPivot("center","top");
         desc.x = app.config.stageWidth * 0.5;
         desc.y = title.y + title.height + 70 * app.config.stageScaleY;
         socialSprite = new Sprite();
         addChild(socialSprite);
         fbBtn = new Button();
         fbBtn.width = 128 * app.config.stageScaleY;
         fbBtn.height = 128 * app.config.stageScaleY;
         fbBtn.x = 0;
         fbBtn.y = 0;
         fbBtn.defaultSkin = app.assets.getTextureAsImage("btn_fb");
         fbBtn.addEventListener("triggered",gotoFb);
         socialSprite.addChild(fbBtn);
         instaBtn = new Button();
         instaBtn.width = 128 * app.config.stageScaleY;
         instaBtn.height = 128 * app.config.stageScaleY;
         instaBtn.x = fbBtn.x + fbBtn.width + 30 * app.config.stageScaleY;
         instaBtn.y = 0;
         instaBtn.defaultSkin = app.assets.getTextureAsImage("btn_insta");
         instaBtn.addEventListener("triggered",gotoInsta);
         socialSprite.addChild(instaBtn);
         socialSprite.alignPivot("center","bottom");
         socialSprite.x = app.config.stageWidth * 0.5;
         socialSprite.y = app.config.stageHeight - 50 * app.config.stageScaleY;
         submitBtn = new Button();
         submitBtn.width = 300 * app.config.stageScaleY;
         submitBtn.height = 97 * app.config.stageScaleY;
         submitBtn.name = "confirm";
         submitBtn.defaultSkin = app.assets.getTextureAsImage("button_genderconfirm_bg");
         submitBtn.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32 * app.config.stageScaleY,13348069,"center");
         submitBtn.defaultLabelProperties.wordWrap = false;
         submitBtn.label = app.langModel.getLang("Ok");
         submitBtn.addEventListener("triggered",onSubmit);
         addChild(submitBtn);
         submitBtn.alignPivot("center","bottom");
         submitBtn.x = app.config.stageWidth * 0.5;
         submitBtn.y = socialSprite.y - socialSprite.height - 50 * app.config.stageScaleY;
         this.visible = false;
      }
      
      private function gotoFb(param1:Event) : void
      {
         navigateToURL(new URLRequest("https://www.facebook.com/The-Sign-114135680360826"));
      }
      
      private function gotoInsta(param1:Event) : void
      {
         navigateToURL(new URLRequest("https://www.instagram.com/thesignapp"));
      }
      
      private function gotoTwitter(param1:Event) : void
      {
         navigateToURL(new URLRequest(""));
      }
      
      private function onSubmit(param1:Event) : void
      {
         app.addPage("ContainerPage");
      }
      
      override public function show(param1:String = "none") : void
      {
         this.removeEventListener("hideIsFinished",hideFinished);
         super.show(param1);
      }
      
      override public function hide(param1:String = "none") : void
      {
         this.addEventListener("hideIsFinished",hideFinished);
         super.hide(param1);
      }
      
      private function hideFinished(param1:Event) : void
      {
         this.removeEventListener("hideIsFinished",hideFinished);
         this.visible = false;
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

