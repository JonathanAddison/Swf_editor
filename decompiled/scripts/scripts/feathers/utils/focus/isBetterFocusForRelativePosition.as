package feathers.utils.focus
{
   import feathers.core.IFocusDisplayObject;
   import flash.geom.Rectangle;
   import starling.utils.Pool;
   
   public function isBetterFocusForRelativePosition(object1:IFocusDisplayObject, object2:IFocusDisplayObject, focusedRect:Rectangle, relativePosition:String) : Boolean
   {
      var minPrimaryDistance2:Number = NaN;
      var maxPrimaryDistance2:Number = NaN;
      var secondaryDistance2:Number = NaN;
      var onSameAxis2:Boolean = false;
      var rect:Rectangle = object1.getBounds(object1.stage,Pool.getRectangle());
      var minPrimaryDistance1:Number = Number(calculateMinPrimaryAxisDistanceForRelativePosition(focusedRect,rect,relativePosition));
      if(minPrimaryDistance1 == Infinity)
      {
         return false;
      }
      var maxPrimaryDistance1:Number = Number(calculateMaxPrimaryAxisDistanceForRelativePosition(focusedRect,rect,relativePosition));
      var secondaryDistance1:Number = Number(calculateSecondaryAxisDistanceForRelativePosition(focusedRect,rect,relativePosition));
      var onSameAxis1:Boolean = Boolean(itemsAreOnSameAxis(focusedRect,rect,relativePosition));
      if(object2 === null)
      {
         minPrimaryDistance2 = Infinity;
         maxPrimaryDistance2 = Infinity;
         secondaryDistance2 = Infinity;
         onSameAxis2 = false;
      }
      else
      {
         object2.getBounds(object2.stage,rect);
         minPrimaryDistance2 = Number(calculateMinPrimaryAxisDistanceForRelativePosition(focusedRect,rect,relativePosition));
         maxPrimaryDistance2 = Number(calculateMaxPrimaryAxisDistanceForRelativePosition(focusedRect,rect,relativePosition));
         secondaryDistance2 = Number(calculateSecondaryAxisDistanceForRelativePosition(focusedRect,rect,relativePosition));
         onSameAxis2 = Boolean(itemsAreOnSameAxis(focusedRect,rect,relativePosition));
      }
      Pool.putRectangle(rect);
      if(onSameAxis1 && onSameAxis2)
      {
         return minPrimaryDistance1 > 0 && minPrimaryDistance1 < minPrimaryDistance2;
      }
      var isVertical:Boolean = relativePosition === "top" || relativePosition === "bottom";
      if(onSameAxis1)
      {
         if(!isVertical)
         {
            return true;
         }
         if(minPrimaryDistance1 > 0 && minPrimaryDistance1 < maxPrimaryDistance2)
         {
            return true;
         }
      }
      else if(onSameAxis2)
      {
         if(!isVertical)
         {
            return false;
         }
         if(minPrimaryDistance2 > 0 && minPrimaryDistance2 < maxPrimaryDistance1)
         {
            return false;
         }
      }
      var weightedDistance1:Number = 13 * minPrimaryDistance1 * minPrimaryDistance1 + secondaryDistance1 * secondaryDistance1;
      var weightedDistance2:Number = 13 * minPrimaryDistance2 * minPrimaryDistance2 + secondaryDistance2 * secondaryDistance2;
      return weightedDistance1 < weightedDistance2;
   }
}

import flash.geom.Rectangle;

function calculateSecondaryAxisDistanceForRelativePosition(globalRect1:Rectangle, globalRect2:Rectangle, position:String):Number
{
   if(position === "top" || position === "bottom")
   {
      return Math.abs(globalRect1.x + globalRect1.width / 2 - (globalRect2.x + globalRect2.width / 2));
   }
   return Math.abs(globalRect1.y + globalRect1.height / 2 - (globalRect2.y + globalRect2.height / 2));
}
function calculateMaxPrimaryAxisDistanceForRelativePosition(globalRect1:Rectangle, globalRect2:Rectangle, position:String):Number
{
   var result:Number = NaN;
   switch(position)
   {
      case "top":
         if(globalRect1.bottom > globalRect2.bottom || globalRect1.y >= globalRect2.bottom)
         {
            result = globalRect1.bottom - globalRect2.y;
            if(result > 0)
            {
               return result;
            }
         }
         break;
      case "right":
         if(globalRect1.x < globalRect2.x || globalRect1.right <= globalRect2.x)
         {
            result = globalRect2.right - globalRect1.x;
            if(result > 0)
            {
               return result;
            }
         }
         break;
      case "bottom":
         if(globalRect1.y < globalRect2.y || globalRect1.bottom <= globalRect2.y)
         {
            result = globalRect2.bottom - globalRect1.y;
            if(result > 0)
            {
               return result;
            }
         }
         break;
      case "left":
         if(globalRect1.right > globalRect2.right || globalRect1.x >= globalRect2.right)
         {
            result = globalRect1.right - globalRect2.x;
            if(result > 0)
            {
               return result;
            }
         }
   }
   return Infinity;
}
function calculateMinPrimaryAxisDistanceForRelativePosition(globalRect1:Rectangle, globalRect2:Rectangle, position:String):Number
{
   var result:Number = NaN;
   switch(position)
   {
      case "top":
         if(globalRect1.bottom > globalRect2.bottom || globalRect1.y >= globalRect2.bottom)
         {
            result = globalRect1.bottom - globalRect2.bottom;
            if(result > 0)
            {
               return result;
            }
         }
         break;
      case "right":
         if(globalRect1.x < globalRect2.x || globalRect1.right <= globalRect2.x)
         {
            result = globalRect2.x - globalRect1.x;
            if(result > 0)
            {
               return result;
            }
         }
         break;
      case "bottom":
         if(globalRect1.y < globalRect2.y || globalRect1.bottom <= globalRect2.y)
         {
            result = globalRect2.y - globalRect1.y;
            if(result > 0)
            {
               return result;
            }
         }
         break;
      case "left":
         if(globalRect1.right > globalRect2.right || globalRect1.x >= globalRect2.right)
         {
            result = globalRect1.right - globalRect2.right;
            if(result > 0)
            {
               return result;
            }
         }
   }
   return Infinity;
}
function itemsAreOnSameAxis(globalRect1:Rectangle, globalRect2:Rectangle, position:String):Boolean
{
   if(position === "top" || position === "bottom")
   {
      return globalRect1.x <= globalRect2.right && globalRect2.x <= globalRect1.right;
   }
   return globalRect1.y <= globalRect2.bottom && globalRect2.y <= globalRect1.bottom;
}
