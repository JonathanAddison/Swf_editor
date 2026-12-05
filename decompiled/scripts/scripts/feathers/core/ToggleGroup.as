package feathers.core
{
   import flash.errors.IllegalOperationError;
   import starling.events.Event;
   import starling.events.EventDispatcher;
   
   public class ToggleGroup extends EventDispatcher
   {
      
      protected var _items:Vector.<IToggle> = new Vector.<IToggle>();
      
      protected var _ignoreChanges:Boolean = false;
      
      protected var _isSelectionRequired:Boolean = true;
      
      protected var _selectedIndex:int = -1;
      
      public function ToggleGroup()
      {
         super();
      }
      
      public function get isSelectionRequired() : Boolean
      {
         return this._isSelectionRequired;
      }
      
      public function set isSelectionRequired(value:Boolean) : void
      {
         if(this._isSelectionRequired == value)
         {
            return;
         }
         this._isSelectionRequired = value;
         if(this._isSelectionRequired && this._selectedIndex < 0 && this._items.length > 0)
         {
            this.selectedIndex = 0;
         }
      }
      
      public function get selectedItem() : IToggle
      {
         if(this._selectedIndex < 0)
         {
            return null;
         }
         return this._items[this._selectedIndex];
      }
      
      public function set selectedItem(value:IToggle) : void
      {
         this.selectedIndex = this._items.indexOf(value);
      }
      
      public function get selectedIndex() : int
      {
         return this._selectedIndex;
      }
      
      public function set selectedIndex(value:int) : void
      {
         var i:int = 0;
         var item:IToggle = null;
         var itemCount:int = int(this._items.length);
         if(value < -1 || value >= itemCount)
         {
            throw new RangeError("Index " + value + " is out of range " + itemCount + " for ToggleGroup.");
         }
         var hasChanged:Boolean = this._selectedIndex != value;
         this._selectedIndex = value;
         var oldIgnoreChanges:Boolean = this._ignoreChanges;
         this._ignoreChanges = true;
         for(i = 0; i < itemCount; )
         {
            item = this._items[i];
            item.isSelected = i == value;
            i++;
         }
         this._ignoreChanges = oldIgnoreChanges;
         if(hasChanged)
         {
            this.dispatchEventWith("change");
         }
      }
      
      public function get numItems() : int
      {
         return this._items.length;
      }
      
      public function addItem(item:IToggle) : void
      {
         if(!item)
         {
            throw new ArgumentError("IToggle passed to ToggleGroup addItem() must not be null.");
         }
         var index:int = this._items.indexOf(item);
         if(index >= 0)
         {
            throw new IllegalOperationError("Cannot add an item to a ToggleGroup more than once.");
         }
         this._items.push(item);
         if(this._selectedIndex < 0 && this._isSelectionRequired)
         {
            this.selectedItem = item;
         }
         else
         {
            item.isSelected = false;
         }
         item.addEventListener("change",item_changeHandler);
         if(item is IGroupedToggle)
         {
            IGroupedToggle(item).toggleGroup = this;
         }
      }
      
      public function removeItem(item:IToggle) : void
      {
         var maxSelectedIndex:int = 0;
         var index:int = this._items.indexOf(item);
         if(index < 0)
         {
            return;
         }
         this._items.removeAt(index);
         item.removeEventListener("change",item_changeHandler);
         if(item is IGroupedToggle)
         {
            IGroupedToggle(item).toggleGroup = null;
         }
         if(this._selectedIndex > index)
         {
            this.selectedIndex -= 1;
         }
         else if(this._selectedIndex == index)
         {
            if(this._isSelectionRequired)
            {
               maxSelectedIndex = this._items.length - 1;
               if(this._selectedIndex > maxSelectedIndex)
               {
                  this.selectedIndex = maxSelectedIndex;
               }
               else
               {
                  this.dispatchEventWith("change");
               }
            }
            else
            {
               this.selectedIndex = -1;
            }
         }
      }
      
      public function removeAllItems() : void
      {
         var i:int = 0;
         var item:IToggle = null;
         var itemCount:int = int(this._items.length);
         for(i = 0; i < itemCount; )
         {
            item = this._items.shift();
            item.removeEventListener("change",item_changeHandler);
            if(item is IGroupedToggle)
            {
               IGroupedToggle(item).toggleGroup = null;
            }
            i++;
         }
         this.selectedIndex = -1;
      }
      
      public function hasItem(item:IToggle) : Boolean
      {
         var index:int = this._items.indexOf(item);
         return index >= 0;
      }
      
      public function getItemAt(index:int) : IToggle
      {
         return this._items[index];
      }
      
      public function getItemIndex(item:IToggle) : int
      {
         return this._items.indexOf(item);
      }
      
      public function setItemIndex(item:IToggle, index:int) : void
      {
         var oldIndex:int = this._items.indexOf(item);
         if(oldIndex < 0)
         {
            throw new ArgumentError("Attempting to set index of an item that has not been added to this ToggleGroup.");
         }
         if(oldIndex == index)
         {
            return;
         }
         this._items.removeAt(oldIndex);
         this._items.insertAt(index,item);
         if(this._selectedIndex >= 0)
         {
            if(this._selectedIndex == oldIndex)
            {
               this.selectedIndex = index;
            }
            else if(oldIndex < this._selectedIndex && index > this._selectedIndex)
            {
               this.selectedIndex--;
            }
            else if(oldIndex > this._selectedIndex && index < this._selectedIndex)
            {
               this.selectedIndex++;
            }
         }
      }
      
      protected function item_changeHandler(event:Event) : void
      {
         if(this._ignoreChanges)
         {
            return;
         }
         var item:IToggle = IToggle(event.currentTarget);
         var index:int = this._items.indexOf(item);
         if(item.isSelected || this._isSelectionRequired && this._selectedIndex == index)
         {
            this.selectedIndex = index;
         }
         else if(!item.isSelected)
         {
            this.selectedIndex = -1;
         }
      }
   }
}

