package de.sponsorads.thesign.view.pages
{
   import com.greensock.TweenLite;
   import com.greensock.TweenMax;
   import com.greensock.easing.Back;
   import de.sponsorads.thesign.view.components.PageContent;
   import de.sponsorads.thesign.view.components.contactdetails.GalleryDetails;
   import de.sponsorads.thesign.view.components.contactdetails.GroupmembersDetails;
   import de.sponsorads.thesign.view.components.contactdetails.LinksDetails;
   import de.sponsorads.thesign.view.components.contactdetails.MediaDetails;
   import de.sponsorads.thesign.view.components.contactdetails.NotesDetails;
   import de.sponsorads.thesign.view.components.header.BackButton;
   import de.sponsorads.thesign.view.components.header.Header;
   import feathers.controls.Button;
   import feathers.controls.Label;
   import feathers.controls.ScrollContainer;
   import feathers.controls.text.TextFieldTextRenderer;
   import feathers.core.ITextRenderer;
   import feathers.text.BitmapFontTextFormat;
   import flash.geom.Rectangle;
   import flash.text.TextFormat;
   import flash.utils.clearTimeout;
   import flash.utils.setTimeout;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   
   public class ContactDetails extends Page implements IPage
   {
      
      private var header:Header;
      
      private var content:PageContent;
      
      private var backBtn:BackButton;
      
      private var headerTitle:Label;
      
      private var avatar_outline:Image;
      
      private var avatarSprite:Sprite;
      
      private var avatar:Image;
      
      private var heartsSprite:Sprite;
      
      private var heartsBg:Image;
      
      private var heart_1:Image;
      
      private var heart_2:Image;
      
      private var heart_3:Image;
      
      private var heart_4:Image;
      
      private var heart_5:Image;
      
      private var contentBg:Image;
      
      private var scrollimage:Image;
      
      private var scrollContent:ScrollContainer;
      
      private var detailsTitle:Label;
      
      private var detailsDesc:Label;
      
      private var statusSprite:Sprite;
      
      private var statusLabel:Label;
      
      private var statusIcon:Image;
      
      private var statusBar:Image;
      
      private var likeBtn:Button;
      
      private var dislikeBtn:Button;
      
      private var groupmembers:GroupmembersDetails;
      
      private var gallery:GalleryDetails;
      
      private var media:MediaDetails;
      
      private var links:LinksDetails;
      
      private var notes:NotesDetails;
      
      private var descSprite:Sprite;
      
      private var descTitle:Label;
      
      private var descLabel:Label;
      
      private var statusLine:Image;
      
      private var notesLine:Image;
      
      private var positionTimeout:uint;
      
      private var likeBtnAction:String = "";
      
      private var chatType:Object;
      
      private var chatTypeBackButton:Object;
      
      public function ContactDetails(chatType:Object)
      {
         super();
         this.chatType = chatType;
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
         header = new Header();
         header.x = 0;
         header.y = 0;
         addChild(header);
         backBtn = new BackButton();
         backBtn.x = 20;
         backBtn.y = header.safeSpace;
         header.addChild(backBtn);
         backBtn.setLabel("Chat");
         headerTitle = new Label();
         headerTitle.width = app.config.stageWidth;
         headerTitle.x = 0;
         headerTitle.y = header.safeSpace + 30 * app.config.stageScaleY;
         headerTitle.text = ".......";
         headerTitle.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",33 * app.config.stageScaleY,16777215,"center",-4);
         headerTitle.textRendererProperties.wordWrap = false;
         headerTitle.touchable = false;
         header.addChild(headerTitle);
         content.y = header.y + header.height - 20 * app.config.stageScaleY;
         contentBg = app.assets.getTextureAsImage("details_scrollbg");
         contentBg.x = 0;
         contentBg.y = 230 * app.config.stageScaleY;
         contentBg.alpha = 0.6;
         contentBg.color = 4144959;
         content.addChild(contentBg);
         scrollimage = app.assets.getTextureAsImage("scrollbar");
         scrollimage.width = 7 * app.config.stageScaleX;
         scrollimage.height = 169 * app.config.stageScaleY;
         scrollContent = new ScrollContainer();
         scrollContent.x = 0;
         scrollContent.y = contentBg.y + 0 * app.config.stageScaleY;
         scrollContent.width = app.config.stageWidth;
         scrollContent.height = app.config.stageHeight - scrollContent.y - header.height;
         scrollContent.isChildFocusEnabled = false;
         scrollContent.decelerationRate = 0.99;
         scrollContent.hasElasticEdges = true;
         scrollContent.minimumDragDistance = 0.34;
         scrollContent.minimumPageThrowVelocity = 3;
         scrollContent.throwElasticity = 0.05;
         scrollContent.decelerationRate = 0.99;
         scrollContent.horizontalScrollPolicy = "off";
         scrollContent.verticalScrollPolicy = "on";
         scrollContent.addEventListener("scrollComplete",onScrollComplete);
         scrollContent.addEventListener("scrollStart",onScrollStart);
         content.addChild(scrollContent);
         detailsTitle = new Label();
         detailsTitle.width = app.config.stageWidth;
         detailsTitle.x = 0;
         detailsTitle.y = 10 * app.config.stageScaleY;
         detailsTitle.text = "";
         detailsTitle.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",44 * app.config.stageScaleY,16777215,"center",-4);
         detailsTitle.textRendererProperties.wordWrap = true;
         detailsTitle.touchable = false;
         scrollContent.addChild(detailsTitle);
         detailsDesc = new Label();
         detailsDesc.width = app.config.stageWidth - 40 * app.config.stageScaleY;
         detailsDesc.x = 20 * app.config.stageScaleY;
         detailsDesc.y = detailsTitle.y + detailsTitle.height + 15 * app.config.stageScaleY;
         detailsDesc.text = "";
         detailsDesc.textRendererProperties.textFormat = new TextFormat("RobotoLightitalic",26 * app.config.stageScaleY,5223077,null,null,null,null,null,"center");
         detailsDesc.textRendererProperties.wordWrap = true;
         detailsDesc.touchable = false;
         detailsDesc.textRendererFactory = function():ITextRenderer
         {
            var textRenderer:TextFieldTextRenderer = new TextFieldTextRenderer();
            textRenderer.embedFonts = true;
            return textRenderer;
         };
         scrollContent.addChild(detailsDesc);
         statusSprite = new Sprite();
         statusSprite.x = 0;
         statusSprite.y = detailsDesc.y + detailsDesc.height + 20 * app.config.stageScaleY;
         scrollContent.addChild(statusSprite);
         if(this.chatType.is_groupchat != 1)
         {
            statusBar = app.assets.getTextureAsImage("beziehungsstatus_bar");
            statusBar.width = app.config.stageWidth - 40 * app.config.stageScaleY;
            statusBar.height = 25 * app.config.stageScaleY;
            statusBar.x = 0;
            statusSprite.addChild(statusBar);
            statusBar.alignPivot("center","center");
            statusBar.x = app.config.stageWidth * 0.5;
            statusBar.y = 20 * app.config.stageScaleY;
            statusLabel = new Label();
            statusLabel.width = app.config.stageWidth;
            statusLabel.x = 0;
            statusLabel.y = 40 * app.config.stageScaleY;
            statusLabel.text = app.langModel.getLang("relationship_neutral");
            statusLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32 * app.config.stageScaleY,16777215,"center",-4);
            statusLabel.textRendererProperties.wordWrap = false;
            statusLabel.touchable = false;
            statusSprite.addChild(statusLabel);
            statusLabel.validate();
            statusLine = app.assets.getTextureAsImage("line2");
            statusLine.width = app.config.stageWidth - 40 * app.config.stageScaleY;
            statusLine.height = 2 * app.config.stageScaleY;
            statusLine.x = 20 * app.config.stageScaleY;
            statusSprite.addChild(statusLine);
         }
         groupmembers = new GroupmembersDetails();
         groupmembers.x = 0;
         scrollContent.addChild(groupmembers);
         groupmembers.addEventListener("show_chattype",onSwitchChattype);
         gallery = new GalleryDetails();
         gallery.x = 0;
         scrollContent.addChild(gallery);
         app.addEventListener("galleryBgloadFinished",onGalleryLoaded);
         media = new MediaDetails();
         media.x = 0;
         scrollContent.addChild(media);
         links = new LinksDetails();
         links.x = 0;
         scrollContent.addChild(links);
         notes = new NotesDetails();
         links.x = 0;
         scrollContent.addChild(notes);
         descSprite = new Sprite();
         descSprite.x = 0;
         scrollContent.addChild(descSprite);
         descTitle = new Label();
         descTitle.width = app.config.stageWidth;
         descTitle.x = 30 * app.config.stageScaleX;
         descTitle.y = 0;
         descTitle.text = "";
         descTitle.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Bold",34 * app.config.stageScaleY,16777215,"left",-4);
         descTitle.textRendererProperties.wordWrap = false;
         descTitle.touchable = false;
         descSprite.addChild(descTitle);
         descLabel = new Label();
         descLabel.width = app.config.stageWidth - 40 * app.config.stageScaleY;
         descLabel.x = 30 * app.config.stageScaleX;
         descLabel.y = 0;
         descLabel.text = "";
         descLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",24 * app.config.stageScaleY,16777215,"left",2);
         descLabel.textRendererProperties.wordWrap = true;
         descLabel.touchable = false;
         descSprite.addChild(descLabel);
         avatarSprite = new Sprite();
         avatarSprite.x = 0;
         avatarSprite.y = 30 * app.config.stageScaleY;
         content.addChild(avatarSprite);
         avatar_outline = app.assets.getTextureAsImage("avatar_outline_details");
         avatar_outline.width = 300 * app.config.stageScaleY;
         avatar_outline.height = 300 * app.config.stageScaleY;
         avatarSprite.addChild(avatar_outline);
         avatar_outline.alignPivot("center","center");
         avatar_outline.x = app.config.stageWidth * 0.5;
         avatar_outline.y = avatar_outline.height * 0.5;
         media.setChatType(chatType);
         gallery.setChatType(chatType);
         groupmembers.setChatType(chatType);
         links.setChatType(chatType);
         notes.setChatType(chatType);
         media.loadPreviews();
         gallery.loadPreviews();
         avatar = app.assets.getTextureAsImage("avatar_" + this.chatType.avatar);
         avatar.width = 250 * app.config.stageScaleY;
         avatar.height = 250 * app.config.stageScaleY;
         avatarSprite.addChild(avatar);
         avatar.alignPivot("center","center");
         avatar.x = app.config.stageWidth * 0.5;
         avatar.y = avatar.height * 0.5 + 23 * app.config.stageScaleY;
         setBeziehungsstatus();
         headerTitle.text = app.langModel.getLang(chatType.name);
         detailsTitle.text = app.langModel.getLang(chatType.name);
         if(chatType.note != null && chatType.note != "null" && chatType.note != "")
         {
            detailsDesc.text = app.langModel.getLang(chatType.note);
         }
         else
         {
            detailsDesc.text = "";
         }
         avatarSprite.addEventListener("touch",onAvatarTouched);
         this.addEventListener("hideIsFinished",hideFinished);
         this.visible = false;
      }
      
      private function onAvatarTouched(evt:TouchEvent) : void
      {
         var pictureData:Object = null;
         var touch:Touch = evt.getTouch(this);
         if(touch != null && touch.phase == "ended")
         {
            pictureData = {
               "filepath":null,
               "filename":"avatar_" + this.chatType.avatar + "-big",
               "scale_type":"vertical",
               "description":null
            };
            app.showFullscreenPicture(pictureData,100,100);
         }
      }
      
      private function onScrollComplete(event:Event) : void
      {
         if(this.media != null)
         {
            this.media.setClickable(true);
         }
         if(this.gallery != null)
         {
            this.gallery.setClickable(true);
         }
         if(this.links != null)
         {
            this.links.setClickable(true);
         }
         if(this.notes != null)
         {
            this.notes.setClickable(true);
         }
      }
      
      private function onScrollStart(event:Event) : void
      {
         if(this.media != null)
         {
            this.media.setClickable(false);
         }
         if(this.gallery != null)
         {
            this.gallery.setClickable(false);
         }
         if(this.links != null)
         {
            this.links.setClickable(false);
         }
         if(this.notes != null)
         {
            this.notes.setClickable(false);
         }
      }
      
      private function onGalleryLoaded(evt:Event) : void
      {
         setTimeout(positionItems,250);
      }
      
      private function positionItems() : void
      {
         gallery.positionItems();
         media.positionItems();
         groupmembers.positionItems();
         links.positionItems();
         notes.positionItems();
         detailsTitle.y = avatarSprite.y + avatarSprite.height - scrollContent.y;
         detailsDesc.y = detailsTitle.y + detailsTitle.height + 15 * app.config.stageScaleY;
         statusSprite.y = detailsDesc.y + detailsDesc.height + 40 * app.config.stageScaleY;
         if(this.chatType.is_groupchat != 1)
         {
            statusLine.y = statusLabel.y + statusLabel.height + 30 * app.config.stageScaleY;
         }
         if(this.chatType != null && this.chatType.is_groupchat == 1)
         {
            groupmembers.visible = true;
            groupmembers.y = statusSprite.y + statusSprite.height + 0 * app.config.stageScaleY;
            gallery.y = groupmembers.y + groupmembers.height + 0 * app.config.stageScaleY;
         }
         else
         {
            groupmembers.visible = false;
            gallery.y = statusSprite.y + statusSprite.height + 0 * app.config.stageScaleY;
         }
         media.y = gallery.y + gallery.height + 20 * app.config.stageScaleY;
         links.y = media.y + media.height + 20 * app.config.stageScaleY;
         notes.y = links.y + links.height + 20 * app.config.stageScaleY;
         descSprite.y = notes.y + notes.height + 20 * app.config.stageScaleY;
         descLabel.y = descTitle.y + descTitle.height + 15 * app.config.stageScaleY;
         avatarSprite.y = 30 * app.config.stageScaleY;
         contentBg.scale9Grid = new Rectangle(30,30,150,20);
         contentBg.width = app.config.stageWidth;
         contentBg.height = scrollContent.height + 20 * app.config.stageScaleY;
         if(likeBtn != null)
         {
            likeBtn.x = avatar_outline.x + avatar_outline.width * 0.5 - 20 * app.config.stageScaleY;
            likeBtn.y = 40 * app.config.stageScaleY;
         }
         if(dislikeBtn != null)
         {
            dislikeBtn.x = avatar_outline.x - avatar_outline.width * 0.5 + 20 * app.config.stageScaleY;
            dislikeBtn.y = 40 * app.config.stageScaleY;
         }
         scrollContent.invalidate();
      }
      
      private function setDesc() : void
      {
         if(chatType.description != null && chatType.description != "null" && chatType.description != "")
         {
            descSprite.visible = true;
            descTitle.text = app.langModel.getLang("Über").replace("%s",app.langModel.getLang(chatType.name));
            descLabel.text = app.langModel.getLang(chatType.description) + "\n\n\n\n\n";
         }
         else
         {
            descSprite.visible = false;
         }
      }
      
      private function setupLikes() : void
      {
         if(heartsSprite != null && avatarSprite.contains(heartsSprite))
         {
            avatarSprite.removeChild(heartsSprite);
            heartsSprite = null;
         }
         if(likeBtn != null && scrollContent.contains(likeBtn))
         {
            scrollContent.removeChild(likeBtn);
            likeBtn = null;
         }
         if(dislikeBtn != null && scrollContent.contains(dislikeBtn))
         {
            scrollContent.removeChild(dislikeBtn);
            dislikeBtn = null;
         }
         if(chatType.has_like == 0)
         {
            return;
         }
         heartsSprite = new Sprite();
         heartsSprite.x = 0;
         heartsSprite.y = 0;
         avatarSprite.addChild(heartsSprite);
         heartsBg = app.assets.getTextureAsImage("like_heartsbg");
         heartsBg.width = 190 * app.config.stageScaleY;
         heartsBg.height = 68 * app.config.stageScaleY;
         heartsBg.x = 0;
         heartsBg.y = 0;
         heartsSprite.addChild(heartsBg);
         this.setLikeHeart(1,0);
         this.setLikeHeart(2,0.1);
         this.setLikeHeart(3,0.2);
         this.setLikeHeart(4,0.3);
         this.setLikeHeart(5,0.4);
         heartsSprite.alignPivot("center","bottom");
         heartsSprite.x = avatar_outline.x + 0 * app.config.stageScaleY;
         heartsSprite.y = avatar_outline.y - avatar_outline.height * 0.5 + 40 * app.config.stageScaleY;
         likeBtn = new Button();
         likeBtn.width = 129 * app.config.stageScaleY;
         likeBtn.height = 159 * app.config.stageScaleY;
         likeBtn.name = "like";
         likeBtn.defaultSkin = app.assets.getTextureAsImage("like_likebtn");
         likeBtn.addEventListener("triggered",onLikeAction);
         content.addChild(likeBtn);
         likeBtn.alignPivot("left","top");
         dislikeBtn = new Button();
         dislikeBtn.width = 132 * app.config.stageScaleY;
         dislikeBtn.height = 160 * app.config.stageScaleY;
         dislikeBtn.name = "dislike";
         dislikeBtn.defaultSkin = app.assets.getTextureAsImage("like_dislikebtn");
         dislikeBtn.addEventListener("triggered",onLikeAction);
         content.addChild(dislikeBtn);
         dislikeBtn.alignPivot("right","top");
      }
      
      private function setLikeHeart(num:Number, delay:Number = 0) : void
      {
         var heartImg:Image;
         if(heartsSprite == null)
         {
            return;
         }
         switch(num)
         {
            case 1:
               heartImg = heart_1;
               break;
            case 2:
               heartImg = heart_2;
               break;
            case 3:
               heartImg = heart_3;
               break;
            case 4:
               heartImg = heart_4;
               break;
            case 5:
               heartImg = heart_5;
         }
         if(heartImg != null && heartsSprite.contains(heartImg))
         {
            TweenMax.to(heartImg,0.8,{
               "scaleX":0,
               "scaleY":0,
               "ease":Back.easeInOut,
               "onComplete":function():void
               {
                  heartsSprite.removeChild(heartImg);
                  heartImg = null;
                  setLikeHeartFinish(num,delay);
               }
            });
         }
         else
         {
            setLikeHeartFinish(num,delay);
         }
      }
      
      private function setLikeHeartFinish(num:Number, delay:Number = 0) : void
      {
         var heartTexture:String = null;
         if(heartsSprite == null)
         {
            return;
         }
         switch(num)
         {
            case 1:
               if(chatType.like_1 == "like")
               {
                  heartTexture = "like_heart_active";
               }
               else if(chatType.like_1 == "dislike")
               {
                  heartTexture = "like_heart_broken";
               }
               else
               {
                  heartTexture = "like_heart_inactive";
               }
               heart_1 = app.assets.getTextureAsImage(heartTexture);
               heart_1.width = 30 * app.config.stageScaleY;
               heart_1.height = 27 * app.config.stageScaleY;
               heart_1.x = 25 * app.config.stageScaleY;
               heart_1.y = 35 * app.config.stageScaleY;
               heart_1.touchable = false;
               heartsSprite.addChild(heart_1);
               heart_1.alignPivot("center","center");
               TweenMax.fromTo(heart_1,0.8,{
                  "scaleX":0,
                  "scaleY":0
               },{
                  "delay":delay,
                  "scaleX":heart_1.scaleX,
                  "scaleY":heart_1.scaleY,
                  "ease":Back.easeInOut
               });
               break;
            case 2:
               if(chatType.like_2 == "like")
               {
                  heartTexture = "like_heart_active";
               }
               else if(chatType.like_2 == "dislike")
               {
                  heartTexture = "like_heart_broken";
               }
               else
               {
                  heartTexture = "like_heart_inactive";
               }
               heart_2 = app.assets.getTextureAsImage(heartTexture);
               heart_2.width = 30 * app.config.stageScaleY;
               heart_2.height = 27 * app.config.stageScaleY;
               heart_2.x = 60 * app.config.stageScaleY;
               heart_2.y = 25 * app.config.stageScaleY;
               heart_2.touchable = false;
               heartsSprite.addChild(heart_2);
               heart_2.alignPivot("center","center");
               TweenMax.fromTo(heart_2,0.8,{
                  "scaleX":0,
                  "scaleY":0
               },{
                  "delay":delay,
                  "scaleX":heart_2.scaleX,
                  "scaleY":heart_2.scaleY,
                  "ease":Back.easeInOut
               });
               break;
            case 3:
               if(chatType.like_3 == "like")
               {
                  heartTexture = "like_heart_active";
               }
               else if(chatType.like_3 == "dislike")
               {
                  heartTexture = "like_heart_broken";
               }
               else
               {
                  heartTexture = "like_heart_inactive";
               }
               heart_3 = app.assets.getTextureAsImage(heartTexture);
               heart_3.width = 30 * app.config.stageScaleY;
               heart_3.height = 27 * app.config.stageScaleY;
               heart_3.x = 95 * app.config.stageScaleY;
               heart_3.y = 20 * app.config.stageScaleY;
               heart_3.touchable = false;
               heartsSprite.addChild(heart_3);
               heart_3.alignPivot("center","center");
               TweenMax.fromTo(heart_3,0.8,{
                  "scaleX":0,
                  "scaleY":0
               },{
                  "delay":delay,
                  "scaleX":heart_3.scaleX,
                  "scaleY":heart_3.scaleY,
                  "ease":Back.easeInOut
               });
               break;
            case 4:
               if(chatType.like_4 == "like")
               {
                  heartTexture = "like_heart_active";
               }
               else if(chatType.like_4 == "dislike")
               {
                  heartTexture = "like_heart_broken";
               }
               else
               {
                  heartTexture = "like_heart_inactive";
               }
               heart_4 = app.assets.getTextureAsImage(heartTexture);
               heart_4.width = 30 * app.config.stageScaleY;
               heart_4.height = 27 * app.config.stageScaleY;
               heart_4.x = 130 * app.config.stageScaleY;
               heart_4.y = 25 * app.config.stageScaleY;
               heart_4.touchable = false;
               heartsSprite.addChild(heart_4);
               heart_4.alignPivot("center","center");
               TweenMax.fromTo(heart_4,0.8,{
                  "scaleX":0,
                  "scaleY":0
               },{
                  "delay":delay,
                  "scaleX":heart_4.scaleX,
                  "scaleY":heart_4.scaleY,
                  "ease":Back.easeInOut
               });
               break;
            case 5:
               if(chatType.like_5 == "like")
               {
                  heartTexture = "like_heart_active";
               }
               else if(chatType.like_5 == "dislike")
               {
                  heartTexture = "like_heart_broken";
               }
               else
               {
                  heartTexture = "like_heart_inactive";
               }
               heart_5 = app.assets.getTextureAsImage(heartTexture);
               heart_5.width = 30 * app.config.stageScaleY;
               heart_5.height = 27 * app.config.stageScaleY;
               heart_5.x = 165 * app.config.stageScaleY;
               heart_5.y = 35 * app.config.stageScaleY;
               heart_5.touchable = false;
               heartsSprite.addChild(heart_5);
               heart_5.alignPivot("center","center");
               TweenMax.fromTo(heart_5,0.8,{
                  "scaleX":0,
                  "scaleY":0
               },{
                  "delay":delay,
                  "scaleX":heart_5.scaleX,
                  "scaleY":heart_5.scaleY,
                  "ease":Back.easeInOut
               });
         }
      }
      
      private function onLikeAction(evt:Event) : void
      {
         if(likeBtnAction != "")
         {
            return;
         }
         if(int(app.tutorialsModel.getStatusByKind("like")) == 1)
         {
            app.hideTutCircle();
         }
         var btn:Button = Button(evt.currentTarget);
         if(!checkIfLikePossible(btn.name))
         {
            app.showPopup(app.langModel.getLang("max_likes_reached"));
            return;
         }
         likeBtnAction = btn.name;
         if(likeBtnAction == "like")
         {
            app.showPopup(app.langModel.getLang("gallery_like_confirm").replace("%s",app.langModel.getLang(chatType.name)),"choice",onLikeActionConfirm);
         }
         else
         {
            app.showPopup(app.langModel.getLang("gallery_dislike_confirm").replace("%s",app.langModel.getLang(chatType.name)),"choice",onLikeActionConfirm);
         }
      }
      
      private function onLikeActionConfirm(success:Boolean) : void
      {
         if(success)
         {
            if(app.isAdReady("like"))
            {
               app.settingsModel.saveEvent({
                  "kind":"like_ad",
                  "chatType":chatType.id
               });
               app.addEventListener("adHasBeenFinished",onLikeActionFinished);
               app.playAd("like");
            }
            else
            {
               onLikeActionFinished();
            }
         }
         else
         {
            likeBtnAction = "";
         }
      }
      
      private function onLikeActionFinished(evt:Event = null) : void
      {
         app.removeEventListener("adHasBeenFinished",onLikeActionFinished);
         if(likeBtnAction == "")
         {
            return;
         }
         if(evt == null || evt != null && evt.data.result == "success")
         {
            if(chatType.like_1 == null || chatType.like_1 == "" || chatType.like_5 != null && chatType.like_5 != "" && chatType.like_1 != likeBtnAction)
            {
               chatType.like_1 = likeBtnAction;
               setLikeHeart(1,0.2);
               app.chatTypesModel.saveLikeByGalleryGroupId(chatType.gallery_group_id,1,likeBtnAction);
            }
            else if(chatType.like_2 == null || chatType.like_2 == "" || chatType.like_5 != null && chatType.like_5 != "" && chatType.like_2 != likeBtnAction)
            {
               chatType.like_2 = likeBtnAction;
               setLikeHeart(2,0.2);
               app.chatTypesModel.saveLikeByGalleryGroupId(chatType.gallery_group_id,2,likeBtnAction);
            }
            else if(chatType.like_3 == null || chatType.like_3 == "" || chatType.like_5 != null && chatType.like_5 != "" && chatType.like_3 != likeBtnAction)
            {
               chatType.like_3 = likeBtnAction;
               setLikeHeart(3,0.2);
               app.chatTypesModel.saveLikeByGalleryGroupId(chatType.gallery_group_id,3,likeBtnAction);
            }
            else if(chatType.like_4 == null || chatType.like_4 == "" || chatType.like_5 != null && chatType.like_5 != "" && chatType.like_4 != likeBtnAction)
            {
               chatType.like_4 = likeBtnAction;
               setLikeHeart(4,0.2);
               app.chatTypesModel.saveLikeByGalleryGroupId(chatType.gallery_group_id,4,likeBtnAction);
            }
            else if(chatType.like_5 == null || chatType.like_5 == "" || chatType.like_5 != null && chatType.like_5 != "" && chatType.like_5 != likeBtnAction)
            {
               if((chatType.like_5 == null || chatType.like_5 == "") && chatType.gallery_group_id > 0)
               {
                  app.showPopup(app.langModel.getLang("gallery_unlocked"));
               }
               chatType.like_5 = likeBtnAction;
               setLikeHeart(5,0.2);
               app.chatTypesModel.saveLikeByGalleryGroupId(chatType.gallery_group_id,5,likeBtnAction);
            }
            if(likeBtnAction == "like")
            {
               chatType.relationship = Math.min(100,chatType.relationship + 1);
            }
            else
            {
               chatType.relationship = Math.max(0,chatType.relationship - 1);
            }
            app.chatTypesModel.saveChatType(chatType,{"relationship":chatType.relationship});
            setBeziehungsstatus();
         }
         likeBtnAction = "";
      }
      
      private function checkIfLikePossible(likeAction:String) : Boolean
      {
         if(chatType.like_5 == null || chatType.like_5 == "" || chatType.like_5 != likeAction)
         {
            return true;
         }
         if(chatType.like_4 == null || chatType.like_4 == "" || chatType.like_4 != likeAction)
         {
            return true;
         }
         if(chatType.like_3 == null || chatType.like_3 == "" || chatType.like_3 != likeAction)
         {
            return true;
         }
         if(chatType.like_2 == null || chatType.like_2 == "" || chatType.like_2 != likeAction)
         {
            return true;
         }
         if(chatType.like_1 == null || chatType.like_1 == "" || chatType.like_1 != likeAction)
         {
            return true;
         }
         return false;
      }
      
      private function setBeziehungsstatus() : void
      {
         var status_icon:String = null;
         if(chatType == null || this.chatType.is_groupchat == 1)
         {
            return;
         }
         var statusIcon_x:Number = 0;
         var statusIcon_y:Number = 0 * app.config.stageScaleY;
         var beziehungsstatus:String = app.langModel.getLang("relationship").replace("%s",chatType.relationship);
         if(chatType.relationship <= 20)
         {
            status_icon = "smiley_status_1";
            statusIcon_x = 80 * app.config.stageScaleX;
         }
         else if(chatType.relationship <= 40)
         {
            status_icon = "smiley_status_2";
            statusIcon_x = 200 * app.config.stageScaleX;
         }
         else if(chatType.relationship <= 60)
         {
            status_icon = "smiley_status_3";
            statusIcon_x = 320 * app.config.stageScaleX;
         }
         else if(chatType.relationship <= 80)
         {
            status_icon = "smiley_status_4";
            statusIcon_x = 440 * app.config.stageScaleX;
         }
         else
         {
            status_icon = "smiley_status_5";
            statusIcon_x = 560 * app.config.stageScaleX;
         }
         if(statusIcon != null)
         {
            statusSprite.removeChild(statusIcon);
            statusIcon = null;
         }
         statusIcon = app.assets.getTextureAsImage(status_icon);
         statusIcon.width = 80 * app.config.stageScaleY;
         statusIcon.height = 80 * app.config.stageScaleY;
         statusSprite.addChild(statusIcon);
         statusIcon.alignPivot("center","center");
         statusIcon.x = statusIcon_x;
         statusIcon.y = statusIcon_y;
         statusLabel.text = beziehungsstatus;
      }
      
      override public function show(animation:String = "none") : void
      {
         var tut:Object = null;
         app.log("show ContactDetails " + animation);
         this.setupLikes();
         this.setDesc();
         clearTimeout(this.positionTimeout);
         this.positionTimeout = setTimeout(positionItems,40);
         backBtn.addEventListener("backClicked",onGoBack);
         if(int(app.tutorialsModel.getStatusByKind("chatdetails")) == 1)
         {
            tut = app.tutorialsModel.getTutorialByKind("chatdetails");
            if(tut)
            {
               tut.status = 2;
               app.tutorialsModel.saveTutorial(tut,{"status":2});
               app.hideTutCircle();
               TweenLite.to(this,0,{
                  "delay":0.4,
                  "onComplete":checkLikeTutorial
               });
            }
            if(int(app.tutorialsModel.getStatusByKind("like")) == 0)
            {
               tut = app.tutorialsModel.getTutorialByKind("like");
               if(tut)
               {
                  tut.status = 1;
                  app.tutorialsModel.saveTutorial(tut,{"status":1});
                  app.showPopup(app.langModel.getLang("tut_like_desc"));
               }
            }
         }
         else
         {
            checkLikeTutorial();
         }
         if(this.scrollContent)
         {
            this.scrollContent.scrollToPosition(0,0,0);
         }
         super.show(animation);
         TweenLite.fromTo(this,0.3,{"x":width},{
            "delay":0.1,
            "x":0
         });
      }
      
      private function checkLikeTutorial() : void
      {
         if(int(app.tutorialsModel.getStatusByKind("like")) == 1)
         {
            app.showTutCircle("like");
         }
      }
      
      override public function hide(direction:String = "none") : void
      {
         var tut:Object = null;
         backBtn.removeEventListener("backClicked",onGoBack);
         if(int(app.tutorialsModel.getStatusByKind("like")) == 1)
         {
            tut = app.tutorialsModel.getTutorialByKind("like");
            tut.status = 2;
            app.tutorialsModel.saveTutorial(tut,{"status":2});
            app.hideTutCircle();
         }
         super.hide(direction);
      }
      
      private function hideFinished(evt:Event) : void
      {
         this.visible = false;
         media.unloadContent();
         links.unloadContent();
         gallery.unloadContent();
         groupmembers.unloadContent();
         app.bottomLayer.removeChild(this);
      }
      
      private function onGoBack(evt:Event) : void
      {
         backBtn.removeEventListener("backClicked",onGoBack);
         app.playSound("click");
         app.popContactDetails();
      }
      
      private function onSwitchChattype(evt:Event) : void
      {
         if(scrollContent.isScrolling)
         {
            return;
         }
         app.playSound("click");
         app.pushContactDetails(evt.data.chatType);
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         app.log("ContactDetails onRemovedFromStage");
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         avatarSprite.removeEventListener("touch",onAvatarTouched);
         clearTimeout(this.positionTimeout);
      }
      
      override public function dispose() : void
      {
         app.log("ContactDetails onRemovedFromStage");
         app.removeEventListener("galleryBgloadFinished",onGalleryLoaded);
         super.dispose();
      }
   }
}

