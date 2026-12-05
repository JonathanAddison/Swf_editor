package de.sponsorads.thesign.view.components.minigame.boosts
{
   import com.greensock.TweenMax;
   import feathers.controls.Label;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.events.Event;
   
   public class BlockBoost extends Boost
   {
      
      public var boostSetting:Object;
      
      public var currentAmount:Number = -1;
      
      private var boost:Image;
      
      private var boostLabel:Label;
      
      public function BlockBoost()
      {
         super();
         this.type = "block";
         this.boostSetting = app.gameboostsModel.getBoostByType(type);
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         this.isActivated = app.tutorialsModel.getTutorialByKind("boost_block_activation").status == 1;
         this.setActivated(this.isActivated);
         boostLabel = new Label();
         boostLabel.width = 40 * app.config.stageScaleY;
         boostLabel.text = "0";
         boostLabel.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",20 * app.config.stageScaleY,16777215,"center");
         boostLabel.textRendererProperties.wordWrap = false;
         addChild(boostLabel);
         boostLabel.validate();
         boostLabel.alignPivot("center","center");
         boostLabel.x = 16 * app.config.stageScaleY;
         boostLabel.y = 23 * app.config.stageScaleY + boostLabel.height * 0.5;
         if(this.isActivated == 1)
         {
            boostLabel.visible = true;
         }
         else
         {
            boostLabel.visible = false;
         }
         app.gameboostsModel.addEventListener("boostHasChanged",onBoostChanged);
         this.setAmount(boostSetting.amount);
      }
      
      public function setActivated(bool:Boolean) : void
      {
         this.isActivated = bool;
         var textureName:String = this.isActivated ? "boost_icon_block" : "boost_icon_empty";
         if(boost != null && this.contains(boost))
         {
            this.removeChild(boost);
         }
         boost = app.assets.getTextureAsImage(textureName);
         boost.width = 101 * app.config.stageScaleY;
         boost.height = 64 * app.config.stageScaleY;
         boost.x = 0;
         boost.y = 0;
         addChildAt(boost,0);
         if(boostLabel != null)
         {
            if(this.isActivated)
            {
               boostLabel.visible = true;
            }
            else
            {
               boostLabel.visible = false;
            }
         }
      }
      
      private function onBoostChanged(evt:Event) : void
      {
         if(boostSetting.amount != this.currentAmount)
         {
            this.setAmount(boostSetting.amount);
         }
      }
      
      public function setAmount(amount:Number) : void
      {
         currentAmount = amount;
         if(amount > 99)
         {
            boostLabel.text = "99";
         }
         else
         {
            boostLabel.text = amount > 0 ? String(amount) : "+";
         }
         TweenMax.to(boostLabel,0.2,{
            "scaleX":1.6,
            "scaleY":1.6
         });
         TweenMax.to(boostLabel,0.2,{
            "delay":0.2,
            "scaleX":1,
            "scaleY":1
         });
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         this.removeEventListener("removedFromStage",onRemovedFromStage);
         TweenMax.killTweensOf(boostLabel);
         app.gameboostsModel.removeEventListener("boostHasChanged",onBoostChanged);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

