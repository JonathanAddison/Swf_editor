package com.greensock.easing
{
   public final class SineInOut extends Ease
   {
      
      public static var ease:SineInOut = new SineInOut();
      
      public function SineInOut()
      {
         super();
      }
      
      override public function getRatio(p:Number) : Number
      {
         return -0.5 * (Math.cos(Math.PI * p) - 1);
      }
   }
}

