package de.sponsorads.thesign.view.pages
{
   import com.greensock.TweenMax;
   import de.sponsorads.thesign.view.components.GamecategoryListEntry;
   import de.sponsorads.thesign.view.components.Notification;
   import de.sponsorads.thesign.view.components.PageContent;
   import feathers.controls.Button;
   import feathers.controls.Label;
   import feathers.controls.ScrollContainer;
   import feathers.controls.text.BitmapFontTextRenderer;
   import feathers.core.ITextRenderer;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class Apps extends Page implements IPage
   {
      
      public static const LEVEL_CLICKED:String = "levelWasClicked";
      
      private const LIST_REFRESH:int = 30;
      
      private var current_refresh_val:int = 0;
      
      private var bgSprite:Sprite;
      
      private var bg_top:Image;
      
      private var bg_center:Image;
      
      private var bg_bottom:Image;
      
      private var notification:Notification;
      
      private var content:PageContent;
      
      private var scrollimage:Image;
      
      private var btnBwd:Button;
      
      private var btnFwd:Button;
      
      public var categoryContainer:ScrollContainer;
      
      private var noappsLabel:Label;
      
      private var maxHeight:Number = 0;
      
      private var categories:Array;
      
      public function Apps()
      {
         super();
         this.categories = app.gamecategoriesModel.getUnlockedCategories();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         var contentHeight:Number;
         var bg_center_neededheight:Number;
         var bg_center_scale:Number;
         var event:Event = param1;
         app.log("Apps onAddedToStage");
         this.removeEventListener("addedToStage",onAddedToStage);
         bgSprite = new Sprite();
         bgSprite.y = 0;
         if(this.categories.length == 0)
         {
            bgSprite.visible = false;
         }
         content = new PageContent();
         content.x = 0;
         content.y = 0;
         content.visible = false;
         addChild(bgSprite);
         contentHeight = app.config.stageHeight - (115 * app.config.stageScaleY + app.config.getSafeSpace() + 90 * app.config.stageScaleY) + 8 * app.config.stageScaleY;
         bg_top = app.assets.getTextureAsImage("minigame_bg_top");
         bg_top.width = 1560 * app.config.stageScaleY;
         bg_top.height = 220 * app.config.stageScaleY;
         bg_bottom = app.assets.getTextureAsImage("minigame_bg_bottom");
         bg_bottom.width = 1560 * app.config.stageScaleY;
         bg_bottom.height = 239 * app.config.stageScaleY;
         bg_center = app.assets.getTextureAsImage("minigame_bg_center_minigame");
         bg_center.width = 1560 * app.config.stageScaleY;
         bg_center.height = 503 * app.config.stageScaleY;
         bgSprite.addChild(bg_center);
         bgSprite.addChild(bg_top);
         bgSprite.addChild(bg_bottom);
         bg_top.alignPivot("center","top");
         bg_top.x = app.config.stageWidth * 0.5;
         bg_top.y = -(22 * app.config.stageScaleOriginalY);
         bg_bottom.alignPivot("center","bottom");
         bg_bottom.x = app.config.stageWidth * 0.5;
         bg_bottom.y = contentHeight;
         if(app.config.getSafeSpace() > 0)
         {
            bg_center_neededheight = contentHeight - bg_bottom.height - bg_top.height + app.config.getSafeSpace();
            bg_center_scale = bg_center.height / bg_center_neededheight;
            bg_center.height = bg_center_neededheight;
            bg_center.width += bg_center.width * bg_center_scale;
         }
         bg_center.alignPivot("center","top");
         bg_center.x = app.config.stageWidth * 0.5;
         bg_center.y = bg_top.y + bg_top.height;
         addChild(content);
         noappsLabel = new Label();
         noappsLabel.width = app.config.stageWidth;
         noappsLabel.x = 0;
         noappsLabel.y = app.config.stageWidth * 0.3 - 100 * app.config.stageScaleY;
         noappsLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         noappsLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",36 * app.config.stageScaleY,16777215,"center",7);
         noappsLabel.textRendererProperties.wordWrap = true;
         noappsLabel.text = app.langModel.getLang("Keine Apps installiert");
         noappsLabel.touchable = false;
         addChild(noappsLabel);
         noappsLabel.validate();
         scrollimage = app.assets.getTextureAsImage("scrollbar");
         scrollimage.width = 7 * app.config.stageScaleX;
         scrollimage.height = 169 * app.config.stageScaleY;
         categoryContainer = new ScrollContainer();
         categoryContainer.x = 0;
         categoryContainer.y = 10 * app.config.stageScaleY;
         categoryContainer.width = app.config.stageWidth;
         categoryContainer.height = app.config.stageHeight;
         categoryContainer.pageWidth = app.config.stageWidth;
         categoryContainer.snapToPages = true;
         categoryContainer.isChildFocusEnabled = false;
         categoryContainer.decelerationRate = 0.99;
         categoryContainer.hasElasticEdges = true;
         categoryContainer.minimumDragDistance = 0.34;
         categoryContainer.minimumPageThrowVelocity = 3;
         categoryContainer.throwElasticity = 0.05;
         categoryContainer.decelerationRate = 0.99;
         categoryContainer.horizontalScrollPolicy = "on";
         categoryContainer.verticalScrollPolicy = "off";
         categoryContainer.addEventListener("scrollComplete",onScrollComplete);
         categoryContainer.addEventListener("enterFrame",onScrolling);
         content.addChild(categoryContainer);
         btnBwd = new Button();
         btnBwd.width = 56 * app.config.stageScaleY;
         btnBwd.height = 132 * app.config.stageScaleY;
         btnBwd.x = 20 * app.config.stageScaleX;
         btnBwd.y = categoryContainer.y + 10 * app.config.stageScaleY;
         btnBwd.name = "bwd";
         btnBwd.defaultSkin = app.assets.getTextureAsImage("gamecategory_arrow_bwd");
         btnBwd.addEventListener("triggered",onArrowClicked);
         btnBwd.visible = false;
         content.addChild(btnBwd);
         btnFwd = new Button();
         btnFwd.width = 56 * app.config.stageScaleY;
         btnFwd.height = 132 * app.config.stageScaleY;
         btnFwd.name = "fwd";
         btnFwd.defaultSkin = app.assets.getTextureAsImage("gamecategory_arrow_fwd");
         btnFwd.addEventListener("triggered",onArrowClicked);
         if(categories.length <= 1)
         {
            btnFwd.visible = false;
         }
         content.addChild(btnFwd);
         btnFwd.alignPivot("right","top");
         btnFwd.x = app.config.stageWidth - 20 * app.config.stageScaleX;
         btnFwd.y = categoryContainer.y + 10 * app.config.stageScaleY;
         bgSprite.x = 0;
         bgSprite.y = 0;
         notification = new Notification();
         notification.x = 0;
         notification.y = -22 * app.config.stageScaleY;
         content.addChild(notification);
         this.setupLevels();
         if(this.categories.length <= 0)
         {
            btnBwd.visible = false;
            btnFwd.visible = false;
         }
         app.gamecategoriesModel.addEventListener("categoryUnlocked",onCategoryUnlock);
         this.visible = false;
      }
      
      private function onScrollComplete(param1:Event) : void
      {
         this.updateContainerVisiblity();
         this.checkArrows(this.categoryContainer.horizontalPageIndex);
      }
      
      private function onScrolling(param1:Event) : void
      {
         if(!categoryContainer.isScrolling)
         {
            return;
         }
         this.current_refresh_val++;
         if(this.current_refresh_val < 30)
         {
            return;
         }
         this.updateContainerVisiblity();
      }
      
      private function updateContainerVisiblity() : void
      {
         var _loc1_:GamecategoryListEntry = null;
         var _loc4_:int = 0;
         var _loc3_:Number = categoryContainer.horizontalPageIndex - 1;
         var _loc2_:Number = categoryContainer.horizontalPageIndex + 1;
         _loc4_ = 0;
         while(_loc4_ <= categoryContainer.maxHorizontalPageIndex)
         {
            if(categoryContainer.numChildren - 1 >= _loc4_)
            {
               _loc1_ = GamecategoryListEntry(categoryContainer.getChildAt(_loc4_));
               if(_loc4_ < _loc3_ || _loc4_ > _loc2_)
               {
                  _loc1_.hide();
               }
               else
               {
                  _loc1_.show();
               }
            }
            _loc4_++;
         }
      }
      
      private function onArrowClicked(param1:Event) : void
      {
         var _loc2_:int = 0;
         var _loc3_:Button = Button(param1.currentTarget);
         if(_loc3_.name == "bwd")
         {
            _loc2_ = Math.max(0,categoryContainer.horizontalPageIndex - 1);
         }
         else if(_loc3_.name == "fwd")
         {
            _loc2_ = Math.min(categoryContainer.horizontalPageCount - 1,categoryContainer.horizontalPageIndex + 1);
         }
         scrollCategoryTo(_loc2_);
      }
      
      private function checkArrows(param1:Number) : void
      {
         if(param1 == 0)
         {
            btnBwd.visible = false;
         }
         else
         {
            btnBwd.visible = true;
         }
         if(param1 == categoryContainer.horizontalPageCount - 1)
         {
            btnFwd.visible = false;
         }
         else
         {
            btnFwd.visible = true;
         }
      }
      
      private function scrollCategoryTo(param1:Number) : void
      {
         categoryContainer.scrollToPageIndex(param1,0);
         this.checkArrows(param1);
      }
      
      private function setupLevels() : void
      {
         var _loc1_:int = 0;
         app.log("setupLevels " + categories.length);
         if(categories == null || categories.length == 0)
         {
            return;
         }
         _loc1_ = 0;
         while(_loc1_ < this.categories.length)
         {
            this.addCategory(categories[_loc1_]);
            _loc1_++;
         }
         if(this.categories.length > 0)
         {
            noappsLabel.visible = false;
            content.visible = true;
         }
         categoryContainer.validate();
         this.scrollCategoryTo(0);
         this.updateContainerVisiblity();
      }
      
      private function onCategoryUnlock(param1:Event) : void
      {
         var _loc2_:Object = param1.data;
         this.categories.push(_loc2_);
         this.addCategory(_loc2_);
         if(this.categories.length > 0)
         {
            btnBwd.visible = true;
            btnFwd.visible = true;
         }
         if(this.categories.length > 0)
         {
            noappsLabel.visible = false;
            content.visible = true;
         }
         categoryContainer.validate();
         this.scrollCategoryTo(categoryContainer.numChildren - 1);
         if(this.categories.length > 0)
         {
            bgSprite.visible = true;
         }
      }
      
      private function addCategory(param1:Object) : void
      {
         var _loc3_:int = categoryContainer.numChildren;
         var _loc2_:int = app.config.stageWidth * _loc3_;
         var _loc4_:GamecategoryListEntry = new GamecategoryListEntry(param1);
         _loc4_.x = _loc2_;
         _loc4_.addEventListener("levelHasBeenClicked",onChooseLevel);
         categoryContainer.addChild(_loc4_);
         _loc4_.categoryDescription.y = bg_bottom.y - bg_bottom.height - 50 * app.config.stageScaleY;
         _loc4_.hide();
      }
      
      private function updateLevels() : void
      {
         var _loc1_:int = 0;
         var _loc2_:GamecategoryListEntry = null;
         app.log("updateLevels");
         _loc1_ = 0;
         while(_loc1_ < this.categoryContainer.numChildren)
         {
            _loc2_ = GamecategoryListEntry(categoryContainer.getChildAt(_loc1_));
            _loc2_.updateLevels();
            _loc1_++;
         }
         this.updateContainerVisiblity();
      }
      
      private function onChooseLevel(param1:Event) : void
      {
         if(categoryContainer.isScrolling)
         {
            return;
         }
         this.dispatchEventWith("levelWasClicked",false,param1.data);
      }
      
      public function setMaxHeight(param1:Number) : void
      {
         var _loc2_:int = 0;
         var _loc3_:GamecategoryListEntry = null;
         this.maxHeight = param1;
         _loc2_ = 0;
         while(_loc2_ < this.categoryContainer.numChildren)
         {
            _loc3_ = GamecategoryListEntry(categoryContainer.getChildAt(_loc2_));
            _loc3_.categoryDescription.y = bg_bottom.y - bg_bottom.height - 50 * app.config.stageScaleY;
            _loc2_++;
         }
      }
      
      override public function show(param1:String = "none") : void
      {
         var currentCategory:Object;
         var notificationText:String;
         var categoryProgress:Number;
         var animation:String = param1;
         app.log("Apps show");
         this.updateLevels();
         if(app.gamecategoriesModel.getActiveCategory() != null)
         {
            this.categoryContainer.scrollToPageIndex(this.categoryContainer.maxHorizontalPageIndex,0,0);
            this.updateContainerVisiblity();
         }
         this.checkArrows(this.categoryContainer.horizontalPageIndex);
         this.visible = true;
         if(String(app.settingsModel.getSetting("minigame_latestresult")) == "win")
         {
            currentCategory = app.gamecategoriesModel.getActiveCategory();
            if(currentCategory != null)
            {
               if(currentCategory.type == "stars")
               {
                  categoryProgress = app.gamelevelsModel.countEarnedStarsByCatId(currentCategory.id);
                  if(categoryProgress > 0)
                  {
                     notificationText = app.langModel.getLang("Erreiche das Ziel. (Noch %s Sterne)").replace("%s",currentCategory.goal - categoryProgress);
                  }
               }
               else
               {
                  categoryProgress = app.gamelevelsModel.getEarnedStarPctByCatId(currentCategory.id);
                  if(categoryProgress > 0)
                  {
                     app.log("categoryProgress " + categoryProgress + " (" + currentCategory.goal + ")");
                     notificationText = app.langModel.getLang("Erreiche das Ziel. (Noch %s Prozent)").replace("%s",currentCategory.goal - categoryProgress);
                  }
               }
               TweenMax.killTweensOf(notification);
               if(notificationText != null && notificationText != "")
               {
                  TweenMax.to(notification,0,{
                     "delay":5,
                     "onComplete":function():void
                     {
                        notification.setText(notificationText,23,16777215,34410);
                        notification.show();
                        TweenMax.to(notification,0,{
                           "delay":10,
                           "onComplete":function():void
                           {
                              notification.hide();
                           }
                        });
                     }
                  });
               }
            }
         }
      }
      
      override public function hide(param1:String = "none") : void
      {
         notification.hide();
         this.visible = false;
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         app.gamecategoriesModel.removeEventListener("categoryUnlocked",onCategoryUnlock);
         categoryContainer.removeEventListener("scrollComplete",onScrollComplete);
         categoryContainer.removeEventListener("enterFrame",onScrolling);
         this.categories = null;
         content = null;
         categoryContainer = null;
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

