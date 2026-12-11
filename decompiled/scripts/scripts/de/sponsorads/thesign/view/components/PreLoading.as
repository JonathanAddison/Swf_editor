package de.sponsorads.thesign.view.components
{
   import com.emibap.textureAtlas.DynamicAtlas;
   import starling.core.Starling;
   import starling.display.MovieClip;
   import starling.display.Sprite;
   import starling.events.Event;
   import starling.textures.TextureAtlas;
   
   public class PreLoading extends Sprite
   {
      
      private var _loadingSprite:MovieClip;
      
      private var atlas:TextureAtlas;
      
      private var _x:Number;
      
      private var _y:Number;
      
      private var _scale:Number;
      
      private var _app:App;
      
      public function PreLoading(param1:Number = 0, param2:Number = 0, param3:Number = 1)
      {
         super();
         _app = App.getInstance();
         _x = param1 + 5;
         _y = param2;
         _scale = param3;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(param1:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         this.x = 0;
         this.y = 0;
         createClipsFromContainer();
      }
      
      private function createClipsFromContainer() : void
      {
         var _loc1_:PreloadAnim = null;
         try
         {
            _loc1_ = new PreloadAnim();
            atlas = DynamicAtlas.fromMovieClipContainer(_loc1_,1,0,true,true);
            _loadingSprite = new MovieClip(atlas.getTextures("anim"),60);
            addChild(_loadingSprite);
            Starling.juggler.add(_loadingSprite);
            scaleClips();
         }
         catch(e:Error)
         {
         }
      }
      
      private function scaleClips() : void
      {
         _loadingSprite.x = _x;
         _loadingSprite.y = _y;
         _loadingSprite.visible = false;
         _loadingSprite.scaleX = _loadingSprite.scaleY = _scale;
         addChild(_loadingSprite);
      }
      
      public function startLoading() : void
      {
         _loadingSprite.visible = true;
         _loadingSprite.play();
      }
      
      public function stopLoading() : void
      {
         _loadingSprite.visible = false;
         _loadingSprite.stop();
      }
      
      private function onRemovedFromStage(param1:Event) : void
      {
         _loadingSprite.stop();
         this.removeEventListener("removedFromStage",onRemovedFromStage);
      }
      
      override public function dispose() : void
      {
         if(atlas != null)
         {
            atlas.dispose();
            atlas = null;
         }
         _loadingSprite.stop();
         Starling.juggler.remove(_loadingSprite);
         _loadingSprite.dispose();
         _loadingSprite = null;
         super.dispose();
      }
   }
}

