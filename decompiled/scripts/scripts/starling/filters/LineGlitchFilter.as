package starling.filters
{
   import starling.effects.LineGlitchEffect;
   import starling.rendering.FilterEffect;
   
   public class LineGlitchFilter extends FragmentFilter
   {
      
      private var _size:Number;
      
      private var _angle:Number;
      
      private var _distance:Number;
      
      public function LineGlitchFilter(param1:Number = 2, param2:Number = 45, param3:Number = 0.01)
      {
         super();
         this._size = param1;
         this._angle = param2;
         this._distance = param3;
         this.padding.setTo(1,1,1,1);
      }
      
      public function get size() : Number
      {
         return this._size;
      }
      
      public function set size(param1:Number) : void
      {
         if(param1 <= 0)
         {
            param1 = 1;
         }
         this._size = param1;
         FilterUtil.applyEffectProperty("_size",this._size,this.effect,setRequiresRedraw);
      }
      
      public function get angle() : Number
      {
         return this._angle;
      }
      
      public function set angle(param1:Number) : void
      {
         this._angle = param1;
         FilterUtil.applyEffectProperty("_angle",this._angle,this.effect,setRequiresRedraw);
      }
      
      public function get distance() : Number
      {
         return this._distance;
      }
      
      public function set distance(param1:Number) : void
      {
         this._distance = param1;
         FilterUtil.applyEffectProperty("_distance",this._distance,this.effect,setRequiresRedraw);
      }
      
      override protected function createEffect() : FilterEffect
      {
         var _loc1_:LineGlitchEffect = new LineGlitchEffect();
         _loc1_._size = this._size;
         _loc1_._angle = this._angle;
         _loc1_._distance = this._distance;
         return _loc1_;
      }
   }
}

