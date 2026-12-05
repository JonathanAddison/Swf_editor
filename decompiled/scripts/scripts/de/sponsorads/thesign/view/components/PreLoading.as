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
      
      public function PreLoading(x:Number = 0, y:Number = 0, scale:Number = 1)
      {
         super();
         _app = App.getInstance();
         _x = x + 5;
         _y = y;
         _scale = scale;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         this.x = 0;
         this.y = 0;
         createClipsFromContainer();
      }
      
      private function createClipsFromContainer() : void
      {
         var mc:PreloadAnim = null;
         try
         {
            mc = new PreloadAnim();
            atlas = DynamicAtlas.fromMovieClipContainer(mc,1,0,true,true);
            _loadingSprite = new MovieClip(atlas.getTextures("anim"),60);
            addChild(_loadingSprite);
            Starling.juggler.add(_loadingSprite);
            scaleClips();
         }
         catch(e:Error)
         {
            trace("error creating animation from swc:",e.message);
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
      
      private function onRemovedFromStage(event:Event) : void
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

