package de.sponsorads.thesign.view.components
{
   import com.greensock.TweenLite;
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Button;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class MyNumberpad extends MainView
   {
      
      private var numpadSprite:Sprite;
      
      private var loading:Loading;
      
      private var btn_x:Button;
      
      private var btn_confirm:Button;
      
      private var callback:Function;
      
      public function MyNumberpad(param1:Function)
      {
         super();
         this.callback = param1;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         var _loc5_:Button = null;
         this.removeEventListener("addedToStage",onAddedToStage);
         numpadSprite = new Sprite();
         numpadSprite.x = 0;
         numpadSprite.y = 0;
         addChild(numpadSprite);
         var _loc3_:Number = 0;
         var _loc4_:Number = 0;
         _loc5_ = new Button();
         _loc5_.width = 100 * app.config.stageScaleY;
         _loc5_.height = 100 * app.config.stageScaleY;
         _loc5_.x = _loc3_;
         _loc5_.y = _loc4_;
         _loc5_.name = "1";
         _loc5_.defaultSkin = app.assets.getTextureAsImage("numpad_1");
         _loc5_.addEventListener("triggered",onNumpadClicked);
         numpadSprite.addChild(_loc5_);
         _loc3_ += _loc5_.width + 3 * app.config.stageScaleY;
         _loc5_ = new Button();
         _loc5_.width = 100 * app.config.stageScaleY;
         _loc5_.height = 100 * app.config.stageScaleY;
         _loc5_.x = _loc3_;
         _loc5_.y = _loc4_;
         _loc5_.name = "2";
         _loc5_.defaultSkin = app.assets.getTextureAsImage("numpad_2");
         _loc5_.addEventListener("triggered",onNumpadClicked);
         numpadSprite.addChild(_loc5_);
         _loc3_ += _loc5_.width + 3 * app.config.stageScaleY;
         _loc5_ = new Button();
         _loc5_.width = 100 * app.config.stageScaleY;
         _loc5_.height = 100 * app.config.stageScaleY;
         _loc5_.x = _loc3_;
         _loc5_.y = _loc4_;
         _loc5_.name = "3";
         _loc5_.defaultSkin = app.assets.getTextureAsImage("numpad_3");
         _loc5_.addEventListener("triggered",onNumpadClicked);
         numpadSprite.addChild(_loc5_);
         _loc3_ += _loc5_.width + 3;
         _loc5_ = new Button();
         _loc5_.width = 100 * app.config.stageScaleY;
         _loc5_.height = 100 * app.config.stageScaleY;
         _loc5_.x = _loc3_;
         _loc5_.y = _loc4_;
         _loc5_.name = "4";
         _loc5_.defaultSkin = app.assets.getTextureAsImage("numpad_4");
         _loc5_.addEventListener("triggered",onNumpadClicked);
         numpadSprite.addChild(_loc5_);
         _loc3_ += _loc5_.width + 3;
         _loc5_ = new Button();
         _loc5_.width = 100 * app.config.stageScaleY;
         _loc5_.height = 100 * app.config.stageScaleY;
         _loc5_.x = _loc3_;
         _loc5_.y = _loc4_;
         _loc5_.name = "5";
         _loc5_.defaultSkin = app.assets.getTextureAsImage("numpad_5");
         _loc5_.addEventListener("triggered",onNumpadClicked);
         numpadSprite.addChild(_loc5_);
         _loc3_ += _loc5_.width + 3;
         btn_x = new Button();
         btn_x.width = 100 * app.config.stageScaleY;
         btn_x.height = 100 * app.config.stageScaleY;
         btn_x.x = _loc3_;
         btn_x.y = _loc4_;
         btn_x.name = "x";
         btn_x.defaultSkin = app.assets.getTextureAsImage("numpad_x");
         btn_x.addEventListener("triggered",onNumpadClicked);
         numpadSprite.addChild(btn_x);
         _loc3_ = 0;
         _loc4_ += _loc5_.height + 3;
         _loc5_ = new Button();
         _loc5_.width = 100 * app.config.stageScaleY;
         _loc5_.height = 100 * app.config.stageScaleY;
         _loc5_.x = _loc3_;
         _loc5_.y = _loc4_;
         _loc5_.name = "6";
         _loc5_.defaultSkin = app.assets.getTextureAsImage("numpad_6");
         _loc5_.addEventListener("triggered",onNumpadClicked);
         numpadSprite.addChild(_loc5_);
         _loc3_ += _loc5_.width + 3;
         _loc5_ = new Button();
         _loc5_.width = 100 * app.config.stageScaleY;
         _loc5_.height = 100 * app.config.stageScaleY;
         _loc5_.x = _loc3_;
         _loc5_.y = _loc4_;
         _loc5_.name = "7";
         _loc5_.defaultSkin = app.assets.getTextureAsImage("numpad_7");
         _loc5_.addEventListener("triggered",onNumpadClicked);
         numpadSprite.addChild(_loc5_);
         _loc3_ += _loc5_.width + 3;
         _loc5_ = new Button();
         _loc5_.width = 100 * app.config.stageScaleY;
         _loc5_.height = 100 * app.config.stageScaleY;
         _loc5_.x = _loc3_;
         _loc5_.y = _loc4_;
         _loc5_.name = "8";
         _loc5_.defaultSkin = app.assets.getTextureAsImage("numpad_8");
         _loc5_.addEventListener("triggered",onNumpadClicked);
         numpadSprite.addChild(_loc5_);
         _loc3_ += _loc5_.width + 3;
         _loc5_ = new Button();
         _loc5_.width = 100 * app.config.stageScaleY;
         _loc5_.height = 100 * app.config.stageScaleY;
         _loc5_.x = _loc3_;
         _loc5_.y = _loc4_;
         _loc5_.name = "9";
         _loc5_.defaultSkin = app.assets.getTextureAsImage("numpad_9");
         _loc5_.addEventListener("triggered",onNumpadClicked);
         numpadSprite.addChild(_loc5_);
         _loc3_ += _loc5_.width + 3;
         _loc5_ = new Button();
         _loc5_.width = 100 * app.config.stageScaleY;
         _loc5_.height = 100 * app.config.stageScaleY;
         _loc5_.x = _loc3_;
         _loc5_.y = _loc4_;
         _loc5_.name = "0";
         _loc5_.defaultSkin = app.assets.getTextureAsImage("numpad_0");
         _loc5_.addEventListener("triggered",onNumpadClicked);
         numpadSprite.addChild(_loc5_);
         _loc3_ += _loc5_.width + 3;
         btn_confirm = new Button();
         btn_confirm.width = 100 * app.config.stageScaleY;
         btn_confirm.height = 100 * app.config.stageScaleY;
         btn_confirm.x = _loc3_;
         btn_confirm.y = _loc4_;
         btn_confirm.name = "confirm";
         btn_confirm.defaultSkin = app.assets.getTextureAsImage("numpad_confirm");
         btn_confirm.addEventListener("triggered",onNumpadClicked);
         numpadSprite.addChild(btn_confirm);
         loading = new Loading(0,0,0.5 * app.config.stageScaleY);
         loading.touchable = false;
         numpadSprite.addChild(loading);
         var _loc2_:Number = (btn_confirm.height - loading.height) / 2 + 4;
         loading.x = _loc3_ + btn_confirm.width - loading.width + _loc2_;
         loading.y = _loc4_ + btn_confirm.height - loading.height + _loc2_;
      }
      
      private function onNumpadClicked(param1:Event) : void
      {
         var _loc2_:Button = Button(param1.currentTarget);
         this.playSound();
         switch(_loc2_.name)
         {
            case "confirm":
               if(Boolean(callback))
               {
                  callback("confirm");
               }
               break;
            case "x":
               callback("x");
               break;
            default:
               callback("input",_loc2_.name);
         }
      }
      
      public function playSound() : void
      {
         app.playSound("click");
      }
      
      public function startLoading() : void
      {
         btn_confirm.visible = false;
         btn_x.visible = false;
         loading.startLoading("white");
      }
      
      public function stopLoading() : void
      {
         loading.stopLoading();
         btn_x.visible = true;
         btn_confirm.visible = true;
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         TweenLite.killTweensOf(numpadSprite);
         numpadSprite.removeChild(loading);
         loading.dispose();
         loading = null;
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

