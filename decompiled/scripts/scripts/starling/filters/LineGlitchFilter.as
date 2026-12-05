package starling.filters
{
   import starling.effects.LineGlitchEffect;
   import starling.rendering.FilterEffect;
   
   public class LineGlitchFilter extends FragmentFilter
   {
      
      private var _size:Number;
      
      private var _angle:Number;
      
      private var _distance:Number;
      
      public function LineGlitchFilter(size:Number = 2, angle:Number = 45, distance:Number = 0.01)
      {
         super();
         this._size = size;
         this._angle = angle;
         this._distance = distance;
         this.padding.setTo(1,1,1,1);
      }
      
      public function get size() : Number
      {
         return this._size;
      }
      
      public function set size(value:Number) : void
      {
         if(value <= 0)
         {
            value = 1;
         }
         this._size = value;
         FilterUtil.applyEffectProperty("_size",this._size,this.effect,setRequiresRedraw);
      }
      
      public function get angle() : Number
      {
         return this._angle;
      }
      
      public function set angle(value:Number) : void
      {
         this._angle = value;
         FilterUtil.applyEffectProperty("_angle",this._angle,this.effect,setRequiresRedraw);
      }
      
      public function get distance() : Number
      {
         return this._distance;
      }
      
      public function set distance(value:Number) : void
      {
         this._distance = value;
         FilterUtil.applyEffectProperty("_distance",this._distance,this.effect,setRequiresRedraw);
      }
      
      override protected function createEffect() : FilterEffect
      {
         var effect:LineGlitchEffect = new LineGlitchEffect();
         effect._size = this._size;
         effect._angle = this._angle;
         effect._distance = this._distance;
         return effect;
      }
   }
}

