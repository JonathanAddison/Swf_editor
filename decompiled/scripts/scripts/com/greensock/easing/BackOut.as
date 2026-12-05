package com.greensock.easing
{
   public final class BackOut extends Ease
   {
      
      public static var ease:BackOut = new BackOut();
      
      public function BackOut(overshoot:Number = 1.70158)
      {
         super();
         _p1 = overshoot;
      }
      
      public function config(overshoot:Number = 1.70158) : BackOut
      {
         return new BackOut(overshoot);
      }
      
      override public function getRatio(p:Number) : Number
      {
         p = p - 1;
         return p * p * ((_p1 + 1) * p + _p1) + 1;
      }
   }
}

