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
      
      public function MyNumberpad(cb:Function)
      {
         super();
         this.callback = cb;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         var btn:Button = null;
         this.removeEventListener("addedToStage",onAddedToStage);
         numpadSprite = new Sprite();
         numpadSprite.x = 0;
         numpadSprite.y = 0;
         addChild(numpadSprite);
         var x:Number = 0;
         var y:Number = 0;
         btn = new Button();
         btn.width = 100 * app.config.stageScaleY;
         btn.height = 100 * app.config.stageScaleY;
         btn.x = x;
         btn.y = y;
         btn.name = "1";
         btn.defaultSkin = app.assets.getTextureAsImage("numpad_1");
         btn.addEventListener("triggered",onNumpadClicked);
         numpadSprite.addChild(btn);
         x += btn.width + 3 * app.config.stageScaleY;
         btn = new Button();
         btn.width = 100 * app.config.stageScaleY;
         btn.height = 100 * app.config.stageScaleY;
         btn.x = x;
         btn.y = y;
         btn.name = "2";
         btn.defaultSkin = app.assets.getTextureAsImage("numpad_2");
         btn.addEventListener("triggered",onNumpadClicked);
         numpadSprite.addChild(btn);
         x += btn.width + 3 * app.config.stageScaleY;
         btn = new Button();
         btn.width = 100 * app.config.stageScaleY;
         btn.height = 100 * app.config.stageScaleY;
         btn.x = x;
         btn.y = y;
         btn.name = "3";
         btn.defaultSkin = app.assets.getTextureAsImage("numpad_3");
         btn.addEventListener("triggered",onNumpadClicked);
         numpadSprite.addChild(btn);
         x += btn.width + 3;
         btn = new Button();
         btn.width = 100 * app.config.stageScaleY;
         btn.height = 100 * app.config.stageScaleY;
         btn.x = x;
         btn.y = y;
         btn.name = "4";
         btn.defaultSkin = app.assets.getTextureAsImage("numpad_4");
         btn.addEventListener("triggered",onNumpadClicked);
         numpadSprite.addChild(btn);
         x += btn.width + 3;
         btn = new Button();
         btn.width = 100 * app.config.stageScaleY;
         btn.height = 100 * app.config.stageScaleY;
         btn.x = x;
         btn.y = y;
         btn.name = "5";
         btn.defaultSkin = app.assets.getTextureAsImage("numpad_5");
         btn.addEventListener("triggered",onNumpadClicked);
         numpadSprite.addChild(btn);
         x += btn.width + 3;
         btn_x = new Button();
         btn_x.width = 100 * app.config.stageScaleY;
         btn_x.height = 100 * app.config.stageScaleY;
         btn_x.x = x;
         btn_x.y = y;
         btn_x.name = "x";
         btn_x.defaultSkin = app.assets.getTextureAsImage("numpad_x");
         btn_x.addEventListener("triggered",onNumpadClicked);
         numpadSprite.addChild(btn_x);
         x = 0;
         y += btn.height + 3;
         btn = new Button();
         btn.width = 100 * app.config.stageScaleY;
         btn.height = 100 * app.config.stageScaleY;
         btn.x = x;
         btn.y = y;
         btn.name = "6";
         btn.defaultSkin = app.assets.getTextureAsImage("numpad_6");
         btn.addEventListener("triggered",onNumpadClicked);
         numpadSprite.addChild(btn);
         x += btn.width + 3;
         btn = new Button();
         btn.width = 100 * app.config.stageScaleY;
         btn.height = 100 * app.config.stageScaleY;
         btn.x = x;
         btn.y = y;
         btn.name = "7";
         btn.defaultSkin = app.assets.getTextureAsImage("numpad_7");
         btn.addEventListener("triggered",onNumpadClicked);
         numpadSprite.addChild(btn);
         x += btn.width + 3;
         btn = new Button();
         btn.width = 100 * app.config.stageScaleY;
         btn.height = 100 * app.config.stageScaleY;
         btn.x = x;
         btn.y = y;
         btn.name = "8";
         btn.defaultSkin = app.assets.getTextureAsImage("numpad_8");
         btn.addEventListener("triggered",onNumpadClicked);
         numpadSprite.addChild(btn);
         x += btn.width + 3;
         btn = new Button();
         btn.width = 100 * app.config.stageScaleY;
         btn.height = 100 * app.config.stageScaleY;
         btn.x = x;
         btn.y = y;
         btn.name = "9";
         btn.defaultSkin = app.assets.getTextureAsImage("numpad_9");
         btn.addEventListener("triggered",onNumpadClicked);
         numpadSprite.addChild(btn);
         x += btn.width + 3;
         btn = new Button();
         btn.width = 100 * app.config.stageScaleY;
         btn.height = 100 * app.config.stageScaleY;
         btn.x = x;
         btn.y = y;
         btn.name = "0";
         btn.defaultSkin = app.assets.getTextureAsImage("numpad_0");
         btn.addEventListener("triggered",onNumpadClicked);
         numpadSprite.addChild(btn);
         x += btn.width + 3;
         btn_confirm = new Button();
         btn_confirm.width = 100 * app.config.stageScaleY;
         btn_confirm.height = 100 * app.config.stageScaleY;
         btn_confirm.x = x;
         btn_confirm.y = y;
         btn_confirm.name = "confirm";
         btn_confirm.defaultSkin = app.assets.getTextureAsImage("numpad_confirm");
         btn_confirm.addEventListener("triggered",onNumpadClicked);
         numpadSprite.addChild(btn_confirm);
         loading = new Loading(0,0,0.5 * app.config.stageScaleY);
         loading.touchable = false;
         numpadSprite.addChild(loading);
         var hdiff:Number = (btn_confirm.height - loading.height) / 2 + 4;
         loading.x = x + btn_confirm.width - loading.width + hdiff;
         loading.y = y + btn_confirm.height - loading.height + hdiff;
      }
      
      private function onNumpadClicked(evt:Event) : void
      {
         var btn:Button = Button(evt.currentTarget);
         this.playSound();
         switch(btn.name)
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
               callback("input",btn.name);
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
      
      private function onRemovedFromStage(event:Event) : void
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

