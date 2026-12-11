package starling.filters
{
   import starling.effects.SineWaveEffect;
   import starling.rendering.FilterEffect;
   
   public class SineWaveFilter extends FragmentFilter
   {
      
      private static const MIN_PADDING:int = 25;
      
      private var _amplitude:Number;
      
      private var _ticker:Number;
      
      private var _frequency:Number;
      
      private var _isHorizontal:Boolean = true;
      
      private var _alpha:Number = 1;
      
      public function SineWaveFilter(param1:Number = 0, param2:Number = 0, param3:Number = 0)
      {
         super();
         this._amplitude = param1;
         this._frequency = param2;
         this._ticker = param3;
         this.padding.setToUniform(param1 * 2);
      }
      
      public function get amplitude() : Number
      {
         return this._amplitude;
      }
      
      public function set amplitude(param1:Number) : void
      {
         this._amplitude = param1;
         FilterUtil.applyEffectProperty("_amplitude",this._amplitude,this.effect,setRequiresRedraw);
      }
      
      public function get frequency() : Number
      {
         return this._frequency;
      }
      
      public function set frequency(param1:Number) : void
      {
         this._frequency = param1;
         FilterUtil.applyEffectProperty("_frequency",this._frequency,this.effect,setRequiresRedraw);
      }
      
      public function get ticker() : Number
      {
         return this._ticker;
      }
      
      public function set ticker(param1:Number) : void
      {
         this._ticker = param1;
         FilterUtil.applyEffectProperty("_ticker",this._ticker,this.effect,setRequiresRedraw);
      }
      
      public function get alpha() : Number
      {
         return this._alpha;
      }
      
      public function set alpha(param1:Number) : void
      {
         this._alpha = param1;
         FilterUtil.applyEffectProperty("_alpha",this._alpha,this.effect,setRequiresRedraw);
      }
      
      public function get isHorizontal() : Boolean
      {
         return this._isHorizontal;
      }
      
      public function set isHorizontal(param1:Boolean) : void
      {
         this._isHorizontal = param1;
         FilterUtil.applyEffectProperty("_isHorizontal",this._isHorizontal,this.effect,setRequiresRedraw);
      }
      
      override protected function createEffect() : FilterEffect
      {
         var _loc1_:SineWaveEffect = new SineWaveEffect();
         _loc1_._amplitude = this._amplitude;
         _loc1_._frequency = this._frequency;
         _loc1_._ticker = this._ticker;
         _loc1_._alpha = this._alpha;
         _loc1_._isHorizontal = this._isHorizontal;
         return _loc1_;
      }
   }
}

