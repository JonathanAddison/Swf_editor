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
      
      public function SineWaveFilter(amplitude:Number = 0, frequency:Number = 0, ticker:Number = 0)
      {
         super();
         this._amplitude = amplitude;
         this._frequency = frequency;
         this._ticker = ticker;
         this.padding.setToUniform(amplitude * 2);
      }
      
      public function get amplitude() : Number
      {
         return this._amplitude;
      }
      
      public function set amplitude(value:Number) : void
      {
         this._amplitude = value;
         FilterUtil.applyEffectProperty("_amplitude",this._amplitude,this.effect,setRequiresRedraw);
      }
      
      public function get frequency() : Number
      {
         return this._frequency;
      }
      
      public function set frequency(value:Number) : void
      {
         this._frequency = value;
         FilterUtil.applyEffectProperty("_frequency",this._frequency,this.effect,setRequiresRedraw);
      }
      
      public function get ticker() : Number
      {
         return this._ticker;
      }
      
      public function set ticker(value:Number) : void
      {
         this._ticker = value;
         FilterUtil.applyEffectProperty("_ticker",this._ticker,this.effect,setRequiresRedraw);
      }
      
      public function get alpha() : Number
      {
         return this._alpha;
      }
      
      public function set alpha(value:Number) : void
      {
         this._alpha = value;
         FilterUtil.applyEffectProperty("_alpha",this._alpha,this.effect,setRequiresRedraw);
      }
      
      public function get isHorizontal() : Boolean
      {
         return this._isHorizontal;
      }
      
      public function set isHorizontal(value:Boolean) : void
      {
         this._isHorizontal = value;
         FilterUtil.applyEffectProperty("_isHorizontal",this._isHorizontal,this.effect,setRequiresRedraw);
      }
      
      override protected function createEffect() : FilterEffect
      {
         var effect:SineWaveEffect = new SineWaveEffect();
         effect._amplitude = this._amplitude;
         effect._frequency = this._frequency;
         effect._ticker = this._ticker;
         effect._alpha = this._alpha;
         effect._isHorizontal = this._isHorizontal;
         return effect;
      }
   }
}

