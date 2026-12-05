package feathers.utils.display
{
   import starling.display.DisplayObject;
   
   public function getDisplayObjectDepthFromStage(target:DisplayObject) : int
   {
      if(!target.stage)
      {
         return -1;
      }
      var count:int = 0;
      while(target.parent !== null)
      {
         target = target.parent;
         count++;
      }
      return count;
   }
}

