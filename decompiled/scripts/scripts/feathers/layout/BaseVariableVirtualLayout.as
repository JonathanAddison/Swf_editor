package feathers.layout
{
   import starling.display.DisplayObject;
   import starling.errors.AbstractClassError;
   import starling.events.EventDispatcher;
   
   public class BaseVariableVirtualLayout extends EventDispatcher
   {
      
      protected var _virtualCache:Array = [];
      
      protected var _useVirtualLayout:Boolean = true;
      
      protected var _typicalItem:DisplayObject;
      
      protected var _hasVariableItemDimensions:Boolean = false;
      
      public function BaseVariableVirtualLayout()
      {
         super();
         if(Object(this).constructor === BaseLinearLayout)
         {
            throw new AbstractClassError();
         }
      }
      
      public function get useVirtualLayout() : Boolean
      {
         return this._useVirtualLayout;
      }
      
      public function set useVirtualLayout(value:Boolean) : void
      {
         if(this._useVirtualLayout == value)
         {
            return;
         }
         this._useVirtualLayout = value;
         this.dispatchEventWith("change");
      }
      
      public function get typicalItem() : DisplayObject
      {
         return this._typicalItem;
      }
      
      public function set typicalItem(value:DisplayObject) : void
      {
         if(this._typicalItem == value)
         {
            return;
         }
         this._typicalItem = value;
         this.dispatchEventWith("change");
      }
      
      public function get hasVariableItemDimensions() : Boolean
      {
         return this._hasVariableItemDimensions;
      }
      
      public function set hasVariableItemDimensions(value:Boolean) : void
      {
         if(this._hasVariableItemDimensions == value)
         {
            return;
         }
         this._hasVariableItemDimensions = value;
         this.dispatchEventWith("change");
      }
      
      public function get requiresLayoutOnScroll() : Boolean
      {
         return this._useVirtualLayout;
      }
      
      public function resetVariableVirtualCache() : void
      {
         this._virtualCache.length = 0;
      }
      
      public function resetVariableVirtualCacheAtIndex(index:int, item:DisplayObject = null) : void
      {
         delete this._virtualCache[index];
         if(item)
         {
            this._virtualCache[index] = item.height;
            this.dispatchEventWith("change");
         }
      }
      
      public function addToVariableVirtualCacheAtIndex(index:int, item:DisplayObject = null) : void
      {
         var heightValue:* = item ? item.height : undefined;
         this._virtualCache.insertAt(index,heightValue);
      }
      
      public function removeFromVariableVirtualCacheAtIndex(index:int) : void
      {
         this._virtualCache.removeAt(index);
      }
   }
}

