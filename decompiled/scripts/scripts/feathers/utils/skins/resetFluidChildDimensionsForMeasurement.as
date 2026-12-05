package feathers.utils.skins
{
   import feathers.core.IMeasureDisplayObject;
   import starling.display.DisplayObject;
   
   public function resetFluidChildDimensionsForMeasurement(child:DisplayObject, parentExplicitWidth:Number, parentExplicitHeight:Number, parentExplicitMinWidth:Number, parentExplicitMinHeight:Number, parentExplicitMaxWidth:Number, parentExplicitMaxHeight:Number, childExplicitWidth:Number, childExplicitHeight:Number, childExplicitMinWidth:Number, childExplicitMinHeight:Number, childExplicitMaxWidth:Number, childExplicitMaxHeight:Number) : void
   {
      var childMinWidth:Number = NaN;
      var childMinHeight:Number = NaN;
      var childMaxWidth:Number = NaN;
      var childMaxHeight:Number = NaN;
      if(child === null)
      {
         return;
      }
      var needsWidth:Boolean = parentExplicitWidth !== parentExplicitWidth;
      var needsHeight:Boolean = parentExplicitHeight !== parentExplicitHeight;
      if(needsWidth)
      {
         child.width = childExplicitWidth;
      }
      else
      {
         child.width = parentExplicitWidth;
      }
      if(needsHeight)
      {
         child.height = childExplicitHeight;
      }
      else
      {
         child.height = parentExplicitHeight;
      }
      var measureChild:IMeasureDisplayObject = child as IMeasureDisplayObject;
      if(measureChild !== null)
      {
         compilerWorkaround = childMinWidth = parentExplicitMinWidth;
         if(childMinWidth !== childMinWidth || childExplicitMinWidth > childMinWidth)
         {
            childMinWidth = childExplicitMinWidth;
         }
         measureChild.minWidth = childMinWidth;
         compilerWorkaround = childMinHeight = parentExplicitMinHeight;
         if(childMinHeight !== childMinHeight || childExplicitMinHeight > childMinHeight)
         {
            childMinHeight = childExplicitMinHeight;
         }
         measureChild.minHeight = childMinHeight;
         compilerWorkaround = childMaxWidth = parentExplicitMaxWidth;
         if(childMaxWidth !== childMaxWidth || childExplicitMaxWidth < childMaxWidth)
         {
            childMaxWidth = childExplicitMaxWidth;
         }
         measureChild.maxWidth = childMaxWidth;
         compilerWorkaround = childMaxHeight = parentExplicitMaxHeight;
         if(childMaxHeight !== childMaxHeight || childExplicitMaxHeight < childMaxHeight)
         {
            childMaxHeight = childExplicitMaxHeight;
         }
         measureChild.maxHeight = childMaxHeight;
      }
   }
}

var compilerWorkaround:Object;
