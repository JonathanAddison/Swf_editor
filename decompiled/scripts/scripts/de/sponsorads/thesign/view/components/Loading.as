package de.sponsorads.thesign.view.components
{
   import com.emibap.textureAtlas.DynamicAtlas;
   import starling.core.Starling;
   import starling.display.MovieClip;
   import starling.display.Sprite;
   import starling.events.Event;
   import starling.textures.TextureAtlas;
   
   public class Loading extends Sprite
   {
      
      private var atlas:TextureAtlas;
      
      private var _loadingSprite:Sprite;
      
      private var _loading_white:MovieClip;
      
      private var _loading_black:MovieClip;
      
      private var _loading_blue:MovieClip;
      
      private var mc:LoadingAnim;
      
      private var _x:Number;
      
      private var _y:Number;
      
      private var _scale:Number;
      
      private var _app:App;
      
      public function Loading(x:Number = 0, y:Number = 0, scale:Number = 1)
      {
         super();
         _app = App.getInstance();
         _x = x;
         _y = y;
         _scale = scale;
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.removeEventListener("addedToStage",onAddedToStage);
         _loadingSprite = new Sprite();
         _loadingSprite.visible = false;
         addChild(_loadingSprite);
         this.x = 0;
         this.y = 0;
         createClipsFromContainer();
      }
      
      private function createClipsFromContainer() : void
      {
         try
         {
            mc = new LoadingAnim();
            atlas = DynamicAtlas.fromMovieClipContainer(mc,1,0,true,true);
            _loading_white = new MovieClip(atlas.getTextures("anim_white"),60);
            _loading_black = new MovieClip(atlas.getTextures("anim_black"),60);
            _loading_blue = new MovieClip(atlas.getTextures("anim_blue"),60);
            _loadingSprite.addChild(_loading_white);
            _loadingSprite.addChild(_loading_black);
            _loadingSprite.addChild(_loading_blue);
            Starling.juggler.add(_loading_white);
            Starling.juggler.add(_loading_black);
            Starling.juggler.add(_loading_blue);
            scaleClips();
         }
         catch(e:Error)
         {
            trace("error creating animation from swc:",e.message);
         }
      }
      
      private function scaleClips() : void
      {
         _loading_black.visible = false;
         _loading_blue.visible = false;
         _loading_white.visible = false;
         _loading_white.scaleX = _loading_white.scaleY = _scale;
         _loading_black.scaleX = _loading_black.scaleY = _scale;
         _loading_blue.scaleX = _loading_blue.scaleY = _scale;
         _loadingSprite.addChild(_loading_black);
         _loadingSprite.addChild(_loading_blue);
         _loadingSprite.addChild(_loading_white);
         _loadingSprite.x = _x - _loadingSprite.width / 2;
         _loadingSprite.y = _y - _loadingSprite.height / 2;
      }
      
      public function startLoading(color:String = "black") : void
      {
         _loadingSprite.visible = true;
         switch(color)
         {
            case "white":
               if(_loading_white != null)
               {
                  _loading_white.play();
                  _loading_white.visible = true;
                  _loading_black.visible = false;
                  _loading_blue.visible = false;
               }
               break;
            case "black":
               if(_loading_black != null)
               {
                  _loading_black.play();
                  _loading_white.visible = false;
                  _loading_black.visible = true;
                  _loading_blue.visible = false;
               }
               break;
            default:
               if(_loading_blue != null)
               {
                  _loading_blue.play();
                  _loading_white.visible = false;
                  _loading_black.visible = false;
                  _loading_blue.visible = true;
               }
         }
      }
      
      public function stopLoading() : void
      {
         try
         {
            _loading_white.visible = false;
            _loading_blue.visible = false;
            _loading_black.visible = false;
            _loadingSprite.visible = false;
            _loading_white.stop();
            _loading_blue.stop();
            _loading_black.stop();
         }
         catch(e:Error)
         {
         }
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         if(atlas != null)
         {
            atlas.dispose();
            atlas = null;
         }
         _loading_black.stop();
         Starling.juggler.remove(_loading_black);
         _loadingSprite.removeChild(_loading_black);
         _loading_black.dispose();
         _loading_blue.stop();
         Starling.juggler.remove(_loading_blue);
         _loadingSprite.removeChild(_loading_blue);
         _loading_blue.dispose();
         _loading_white.stop();
         Starling.juggler.remove(_loading_white);
         _loadingSprite.removeChild(_loading_white);
         _loading_white.dispose();
         mc = null;
         this.removeEventListener("removedFromStage",onRemovedFromStage);
      }
   }
}

