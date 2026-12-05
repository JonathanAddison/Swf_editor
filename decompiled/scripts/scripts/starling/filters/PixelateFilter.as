package starling.filters
{
   import starling.effects.PixelateEffect;
   import starling.rendering.FilterEffect;
   
   public class PixelateFilter extends FragmentFilter
   {
      
      private var _sizeX:int;
      
      private var _sizeY:int;
      
      public function PixelateFilter(sizeX:int = 8, sizeY:int = 8)
      {
         super();
         this._sizeX = sizeX;
         this._sizeY = sizeY;
      }
      
      public function get sizeX() : int
      {
         return this._sizeX;
      }
      
      public function set sizeX(value:int) : void
      {
         this._sizeX = value;
         FilterUtil.applyEffectProperty("_sizeX",this._sizeX,this.effect,setRequiresRedraw);
      }
      
      public function get sizeY() : int
      {
         return this._sizeY;
      }
      
      public function set sizeY(value:int) : void
      {
         this._sizeY = value;
         FilterUtil.applyEffectProperty("_sizeY",this._sizeY,this.effect,setRequiresRedraw);
      }
      
      override protected function createEffect() : FilterEffect
      {
         var effect:PixelateEffect = new PixelateEffect();
         effect._sizeX = this._sizeX;
         effect._sizeY = this._sizeY;
         return effect;
      }
   }
}

