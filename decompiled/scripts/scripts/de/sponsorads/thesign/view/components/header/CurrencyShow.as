package de.sponsorads.thesign.view.components.header
{
   import com.greensock.TweenMax;
   import de.sponsorads.thesign.view.MainView;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import flash.utils.clearInterval;
   import flash.utils.setInterval;
   import starling.display.Image;
   import starling.events.Event;
   import starling.events.Touch;
   import starling.events.TouchEvent;
   
   public class CurrencyShow extends MainView
   {
      
      public static var offer_animated:Boolean = true;
      
      public static const UPDATE_FINISHED:String = "currencyUpdateFinished";
      
      public static var ANIMATION_SPEED:Number = 0.6;
      
      private var direction:String;
      
      private var bg:Image;
      
      public var currencyLabel:Label;
      
      private var offerLabel:Label;
      
      private var currencyIcon:Image;
      
      private var offerIntervall:uint;
      
      private var offerAnimationIntervall:uint;
      
      public var nextCurrency:Number = 0;
      
      public var currentCurrency:Number = 0;
      
      public function CurrencyShow(param1:String)
      {
         super();
         this.direction = param1;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         bg = app.assets.getTextureAsImage("trans");
         bg.width = 170 * app.config.stageScaleY;
         if(this.direction == "left")
         {
            bg.height = 86 * app.config.stageScaleY;
         }
         else
         {
            bg.height = 106 * app.config.stageScaleY;
         }
         bg.x = 0;
         bg.y = 0;
         bg.alpha = 0;
         addChild(bg);
         var _loc2_:String = this.direction == "left" ? "left" : "right";
         currencyIcon = app.assets.getTextureAsImage("bics_icon");
         currencyIcon.width = 28 * app.config.stageScaleY;
         currencyIcon.height = 26 * app.config.stageScaleY;
         addChild(currencyIcon);
         this.currentCurrency = Number(app.settingsModel.getSetting("currency"));
         this.nextCurrency = this.currentCurrency;
         currencyLabel = new Label();
         currencyLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",40 * app.config.stageScaleY,16777215,_loc2_,-4);
         currencyLabel.textRendererProperties.wordWrap = false;
         if(app.settingsModel.hasFlat())
         {
            currencyLabel.text = app.langModel.getLang("flat");
         }
         else
         {
            currencyLabel.text = String(this.currentCurrency);
         }
         addChild(currencyLabel);
         this.dispatchUpdate();
         app.addEventListener("currencyHasChanged",setCurrency);
         app.addEventListener("paymentOpened",paymentOpened);
         this.addEventListener("touch",onShowPaymentOverlay);
         app.settingsModel.addEventListener("inappEventStarted",onInappEventStart);
         app.settingsModel.addEventListener("inappEventStopped",onInappEventStop);
      }
      
      private function paymentOpened(param1:Event) : void
      {
         CurrencyShow.offer_animated = false;
         clearInterval(this.offerAnimationIntervall);
      }
      
      private function onInappEventStart(param1:Event) : void
      {
         CurrencyShow.offer_animated = true;
         this.setOfferLabel();
      }
      
      private function onInappEventStop(param1:Event) : void
      {
         if(offerLabel != null)
         {
            clearInterval(this.offerAnimationIntervall);
            offerLabel.visible = false;
            CurrencyShow.offer_animated = false;
         }
      }
      
      private function setOfferLabel() : void
      {
         if((app.settingsModel.isInappOfferActive() || app.settingsModel.isStartOfferActive()) && this.direction == "right")
         {
            offerLabel.visible = true;
            offerIntervall = setInterval(checkOfferCd,30000);
            if(CurrencyShow.offer_animated)
            {
               this.offerAnimationIntervall = setInterval(function():void
               {
                  var currentX:Number = offerLabel.x;
                  var newX:Number = offerLabel.x - 20 * app.config.stageScaleX;
                  var rotationUsed:Number = 0.4;
                  offerLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",18 * app.config.stageScaleY,14672384,"right",-4);
                  TweenMax.to(offerLabel,0.2,{
                     "x":newX,
                     "scaleX":1.8,
                     "scaleY":1.8,
                     "rotation":rotationUsed,
                     "onComplete":function():void
                     {
                        TweenMax.fromTo(offerLabel,0.1,{"rotation":rotationUsed},{
                           "rotation":rotationUsed * -1,
                           "repeat":20,
                           "yoyo":true,
                           "onComplete":function():void
                           {
                              offerLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",18 * app.config.stageScaleY,16777215,"right",-4);
                              TweenMax.to(offerLabel,0.3,{
                                 "x":currentX,
                                 "scaleX":1,
                                 "scaleY":1,
                                 "rotation":0
                              });
                           }
                        });
                     }
                  });
               },10000);
            }
         }
         else
         {
            offerLabel.visible = false;
            clearInterval(this.offerAnimationIntervall);
         }
      }
      
      private function checkOfferCd() : void
      {
         if(!(app.settingsModel.isInappOfferActive() || app.settingsModel.isStartOfferActive()))
         {
            offerLabel.visible = false;
            clearInterval(this.offerIntervall);
            clearInterval(this.offerAnimationIntervall);
         }
      }
      
      public function deactivateClickEvents() : void
      {
         this.removeEventListener("touch",onShowPaymentOverlay);
      }
      
      private function onShowPaymentOverlay(param1:TouchEvent) : void
      {
         var _loc2_:Touch = param1.getTouch(this);
         if(_loc2_ != null && _loc2_.phase == "ended")
         {
            CurrencyShow.offer_animated = false;
            clearInterval(this.offerAnimationIntervall);
            this.playSound();
            app.showPaymentOverlay();
         }
      }
      
      public function setCurrency(param1:Event = null) : void
      {
         if(app.settingsModel.hasFlat())
         {
            currencyLabel.text = app.langModel.getLang("flat");
            dispatchUpdate();
         }
         else
         {
            this.nextCurrency = Number(app.settingsModel.getSetting("currency"));
            if(this.direction != "left")
            {
               TweenMax.killTweensOf(this);
               TweenMax.killTweensOf(currencyLabel);
               TweenMax.to(currencyLabel,0.3,{
                  "scaleX":2.3,
                  "scaleY":2.3
               });
               TweenMax.to(this,ANIMATION_SPEED,{
                  "currentCurrency":nextCurrency,
                  "onUpdate":onAnimateCurrency,
                  "onComplete":onAnimateCurrencyFinished
               });
            }
            currencyLabel.text = String(app.settingsModel.getSetting("currency"));
         }
      }
      
      private function onAnimateCurrency() : void
      {
         currencyLabel.text = String(Math.round(this.currentCurrency));
      }
      
      private function onAnimateCurrencyFinished() : void
      {
         TweenMax.to(currencyLabel,0.3,{
            "scaleX":1,
            "scaleY":1,
            "onComplete":dispatchUpdate
         });
      }
      
      private function dispatchUpdate() : void
      {
         currencyLabel.validate();
         if(this.direction == "left")
         {
            currencyLabel.alignPivot("left","center");
            currencyLabel.x = 0;
            currencyLabel.y = bg.height * 0.5;
            currencyIcon.alignPivot("left","center");
            currencyIcon.x = currencyLabel.x + currencyLabel.width + 5 * app.config.stageScaleY;
            currencyIcon.y = currencyLabel.y;
            return;
         }
         currencyIcon.alignPivot("right","center");
         currencyIcon.x = bg.width;
         currencyIcon.y = bg.height * 0.5;
         currencyLabel.alignPivot("center","center");
         currencyLabel.y = currencyIcon.y;
         var _loc1_:Number = currencyIcon.x - (currencyIcon.width + currencyLabel.width * 0.5 + 5 * app.config.stageScaleY);
         TweenMax.killTweensOf(currencyLabel);
         TweenMax.to(currencyLabel,0.1,{"x":_loc1_});
      }
      
      public function playSound() : void
      {
         app.playSound("click");
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         clearInterval(this.offerAnimationIntervall);
         clearInterval(this.offerIntervall);
         TweenMax.killTweensOf(offerLabel);
         TweenMax.killTweensOf(currencyLabel);
         app.removeEventListener("paymentOpened",paymentOpened);
         app.removeEventListener("currencyHasChanged",setCurrency);
         this.removeEventListener("touch",onShowPaymentOverlay);
         app.settingsModel.removeEventListener("inappEventStarted",onInappEventStart);
         app.settingsModel.removeEventListener("inappEventStopped",onInappEventStop);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

