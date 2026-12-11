package starling.filters
{
   import starling.effects.PixelateEffect;
   import starling.rendering.FilterEffect;
   
   public class PixelateFilter extends FragmentFilter
   {
      
      private var _sizeX:int;
      
      private var _sizeY:int;
      
      public function PixelateFilter(param1:int = 8, param2:int = 8)
      {
         super();
         this._sizeX = param1;
         this._sizeY = param2;
      }
      
      public function get sizeX() : int
      {
         return this._sizeX;
      }
      
      public function set sizeX(param1:int) : void
      {
         this._sizeX = param1;
         FilterUtil.applyEffectProperty("_sizeX",this._sizeX,this.effect,setRequiresRedraw);
      }
      
      public function get sizeY() : int
      {
         return this._sizeY;
      }
      
      public function set sizeY(param1:int) : void
      {
         this._sizeY = param1;
         FilterUtil.applyEffectProperty("_sizeY",this._sizeY,this.effect,setRequiresRedraw);
      }
      
      override protected function createEffect() : FilterEffect
      {
         var _loc1_:PixelateEffect = new PixelateEffect();
         _loc1_._sizeX = this._sizeX;
         _loc1_._sizeY = this._sizeY;
         return _loc1_;
      }
   }
}

