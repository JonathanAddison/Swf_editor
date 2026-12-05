package com.greensock.easing
{
   public final class ElasticInOut extends Ease
   {
      
      private static const _2PI:Number = Math.PI * 2;
      
      public static var ease:ElasticInOut = new ElasticInOut();
      
      public function ElasticInOut(amplitude:Number = 1, period:Number = 0.3)
      {
         super();
         _p1 = amplitude || 1;
         _p2 = period || 0.45;
         _p3 = _p2 / _2PI * (Math.asin(1 / _p1) || 0);
      }
      
      public function config(amplitude:Number = 1, period:Number = 0.3) : ElasticInOut
      {
         return new ElasticInOut(amplitude,period);
      }
      
      override public function getRatio(p:Number) : Number
      {
         p = p * 2;
         return p < 1 ? -0.5 * (_p1 * Math.pow(2,10 * (p = p - 1)) * Math.sin((p - _p3) * _2PI / _p2)) : _p1 * Math.pow(2,-10 * (p = p - 1)) * Math.sin((p - _p3) * _2PI / _p2) * 0.5 + 1;
      }
   }
}

