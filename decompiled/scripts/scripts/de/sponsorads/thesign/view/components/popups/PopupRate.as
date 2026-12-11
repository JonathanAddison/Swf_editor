package de.sponsorads.thesign.view.components.popups
{
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.controls.ToggleButton;
   import feathers.controls.text.BitmapFontTextRenderer;
   import feathers.core.ITextRenderer;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class PopupRate extends MainView
   {
      
      private var trans:Image;
      
      private var titleLabel:Label;
      
      private var textLabel:Label;
      
      private var starSprite:Sprite;
      
      private var star_1:ToggleButton;
      
      private var star_2:ToggleButton;
      
      private var star_3:ToggleButton;
      
      private var star_4:ToggleButton;
      
      private var star_5:ToggleButton;
      
      public function PopupRate()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         var event:Event = param1;
         this.removeEventListener("addedToStage",onAddedToStage);
         trans = app.assets.getTextureAsImage("trans");
         trans.width = 440;
         trans.x = 0;
         trans.y = 0;
         trans.visible = false;
         addChild(trans);
         titleLabel = new Label();
         titleLabel.width = trans.width - 40;
         titleLabel.x = 20;
         titleLabel.y = 30 * app.config.stageScaleY;
         titleLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         titleLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",34,16777215,"center",7);
         titleLabel.textRendererProperties.wordWrap = true;
         titleLabel.text = app.langModel.getLang("Wie gefällt dir The Sign?");
         titleLabel.touchable = false;
         addChild(titleLabel);
         titleLabel.validate();
         textLabel = new Label();
         textLabel.width = trans.width - 40;
         textLabel.x = 20;
         textLabel.y = titleLabel.y + titleLabel.height + 30;
         textLabel.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         textLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",24,7689017,"center",7);
         textLabel.textRendererProperties.wordWrap = true;
         textLabel.text = app.langModel.getLang("Klicke einen Stern zum bewerten");
         textLabel.touchable = false;
         addChild(textLabel);
         textLabel.validate();
         starSprite = new Sprite();
         addChild(starSprite);
         star_1 = new ToggleButton();
         star_1.width = 85;
         star_1.height = 85;
         star_1.x = 0;
         star_1.y = 0;
         star_1.name = "1";
         star_1.defaultSkin = app.assets.getTextureAsImage("star_rating_inactive");
         star_1.defaultSelectedSkin = app.assets.getTextureAsImage("star_rating_active");
         star_1.isSelected = false;
         star_1.isToggle = false;
         star_1.addEventListener("triggered",onStarClicked);
         starSprite.addChild(star_1);
         star_2 = new ToggleButton();
         star_2.width = 85;
         star_2.height = 85;
         star_2.x = star_1.x + star_1.width + 3;
         star_2.y = 0;
         star_2.name = "2";
         star_2.defaultSkin = app.assets.getTextureAsImage("star_rating_inactive");
         star_2.defaultSelectedSkin = app.assets.getTextureAsImage("star_rating_active");
         star_2.isSelected = false;
         star_2.isToggle = false;
         star_2.addEventListener("triggered",onStarClicked);
         starSprite.addChild(star_2);
         star_3 = new ToggleButton();
         star_3.width = 85;
         star_3.height = 85;
         star_3.x = star_2.x + star_2.width + 3;
         star_3.y = 0;
         star_3.name = "3";
         star_3.defaultSkin = app.assets.getTextureAsImage("star_rating_inactive");
         star_3.defaultSelectedSkin = app.assets.getTextureAsImage("star_rating_active");
         star_3.isSelected = false;
         star_3.isToggle = false;
         star_3.addEventListener("triggered",onStarClicked);
         starSprite.addChild(star_3);
         star_4 = new ToggleButton();
         star_4.width = 85;
         star_4.height = 85;
         star_4.x = star_3.x + star_3.width + 3;
         star_4.y = 0;
         star_4.name = "4";
         star_4.defaultSkin = app.assets.getTextureAsImage("star_rating_inactive");
         star_4.defaultSelectedSkin = app.assets.getTextureAsImage("star_rating_active");
         star_4.isSelected = false;
         star_4.isToggle = false;
         star_4.addEventListener("triggered",onStarClicked);
         starSprite.addChild(star_4);
         star_5 = new ToggleButton();
         star_5.width = 85;
         star_5.height = 85;
         star_5.x = star_4.x + star_4.width + 3;
         star_5.y = 0;
         star_5.name = "5";
         star_5.defaultSkin = app.assets.getTextureAsImage("star_rating_inactive");
         star_5.defaultSelectedSkin = app.assets.getTextureAsImage("star_rating_active");
         star_5.isSelected = false;
         star_5.isToggle = false;
         star_5.addEventListener("triggered",onStarClicked);
         starSprite.addChild(star_5);
         starSprite.alignPivot("center","top");
         starSprite.x = trans.width * 0.5;
         starSprite.y = titleLabel.y + titleLabel.height + 80;
         this.trans.height = this.height + 20 * app.config.stageScaleY;
      }
      
      public function getRating() : int
      {
         if(star_5.isSelected)
         {
            return 5;
         }
         if(star_4.isSelected)
         {
            return 4;
         }
         if(star_3.isSelected)
         {
            return 3;
         }
         if(star_2.isSelected)
         {
            return 2;
         }
         if(star_1.isSelected)
         {
            return 1;
         }
         return 0;
      }
      
      private function onStarClicked(param1:Event) : void
      {
         var _loc2_:ToggleButton = ToggleButton(param1.currentTarget);
         switch(_loc2_.name)
         {
            case "1":
               star_1.isSelected = true;
               star_2.isSelected = false;
               star_3.isSelected = false;
               star_4.isSelected = false;
               star_5.isSelected = false;
               break;
            case "2":
               star_1.isSelected = true;
               star_2.isSelected = true;
               star_3.isSelected = false;
               star_4.isSelected = false;
               star_5.isSelected = false;
               break;
            case "3":
               star_1.isSelected = true;
               star_2.isSelected = true;
               star_3.isSelected = true;
               star_4.isSelected = false;
               star_5.isSelected = false;
               break;
            case "4":
               star_1.isSelected = true;
               star_2.isSelected = true;
               star_3.isSelected = true;
               star_4.isSelected = true;
               star_5.isSelected = false;
               break;
            case "5":
               star_1.isSelected = true;
               star_2.isSelected = true;
               star_3.isSelected = true;
               star_4.isSelected = true;
               star_5.isSelected = true;
         }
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

