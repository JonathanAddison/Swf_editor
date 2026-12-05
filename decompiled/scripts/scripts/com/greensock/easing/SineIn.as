package com.greensock.easing
{
   public final class SineIn extends Ease
   {
      
      private static const _HALF_PI:Number = Math.PI / 2;
      
      public static var ease:SineIn = new SineIn();
      
      public function SineIn()
      {
         super();
      }
      
      override public function getRatio(p:Number) : Number
      {
         return -Math.cos(p * _HALF_PI) + 1;
      }
   }
}

