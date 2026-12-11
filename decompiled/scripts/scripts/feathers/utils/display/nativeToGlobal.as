package feathers.utils.display
{
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import starling.core.Starling;
   
   public function nativeToGlobal(param1:Point, param2:Starling = null, param3:Point = null) : Point
   {
      if(param2 === null)
      {
         param2 = Starling.current;
      }
      var _loc8_:Number = 1;
      if(param2.supportHighResolutions)
      {
         _loc8_ = param2.nativeStage.contentsScaleFactor;
      }
      var _loc6_:Number = param2.contentScaleFactor / _loc8_;
      var _loc5_:Rectangle = param2.viewPort;
      var _loc4_:Number = (param1.x - _loc5_.x) / _loc6_;
      var _loc7_:Number = (param1.y - _loc5_.y) / _loc6_;
      if(param3 === null)
      {
         param3 = new Point(_loc4_,_loc7_);
      }
      else
      {
         param3.setTo(_loc4_,_loc7_);
      }
      return param3;
   }
}

