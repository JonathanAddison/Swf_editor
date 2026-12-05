package feathers.core
{
   import flash.utils.Proxy;
   import flash.utils.flash_proxy;
   
   use namespace flash_proxy;
   
   public final dynamic class PropertyProxy extends Proxy
   {
      
      private var _subProxyName:String;
      
      private var _onChangeCallbacks:Vector.<Function> = new Vector.<Function>(0);
      
      private var _names:Array = [];
      
      private var _storage:Object = {};
      
      public function PropertyProxy(onChangeCallback:Function = null)
      {
         super();
         if(onChangeCallback != null)
         {
            this._onChangeCallbacks[this._onChangeCallbacks.length] = onChangeCallback;
         }
      }
      
      public static function fromObject(source:Object, onChangeCallback:Function = null) : PropertyProxy
      {
         var newValue:PropertyProxy = new PropertyProxy(onChangeCallback);
         for(var propertyName:String in source)
         {
            newValue[propertyName] = source[propertyName];
         }
         return newValue;
      }
      
      override flash_proxy function hasProperty(name:*) : Boolean
      {
         return this._storage.hasOwnProperty(name);
      }
      
      override flash_proxy function getProperty(name:*) : *
      {
         var nameAsString:String = null;
         var subProxy:PropertyProxy = null;
         if(this.flash_proxy::isAttribute(name))
         {
            nameAsString = name is QName ? QName(name).localName : name.toString();
            if(!this._storage.hasOwnProperty(nameAsString))
            {
               subProxy = new PropertyProxy(subProxy_onChange);
               subProxy._subProxyName = nameAsString;
               this._storage[nameAsString] = subProxy;
               this._names[this._names.length] = nameAsString;
               this.fireOnChangeCallback(nameAsString);
            }
            return this._storage[nameAsString];
         }
         return this._storage[name];
      }
      
      override flash_proxy function setProperty(name:*, value:*) : void
      {
         var nameAsString:String = name is QName ? QName(name).localName : name.toString();
         this._storage[nameAsString] = value;
         if(this._names.indexOf(nameAsString) < 0)
         {
            this._names[this._names.length] = nameAsString;
         }
         this.fireOnChangeCallback(nameAsString);
      }
      
      override flash_proxy function deleteProperty(name:*) : Boolean
      {
         var nameAsString:String = name is QName ? QName(name).localName : name.toString();
         var index:int = this._names.indexOf(nameAsString);
         if(index >= 0)
         {
            this._names.removeAt(index);
         }
         var result:Boolean = delete this._storage[nameAsString];
         if(result)
         {
            this.fireOnChangeCallback(nameAsString);
         }
         return result;
      }
      
      override flash_proxy function nextNameIndex(index:int) : int
      {
         if(index < this._names.length)
         {
            return index + 1;
         }
         return 0;
      }
      
      override flash_proxy function nextName(index:int) : String
      {
         return this._names[index - 1];
      }
      
      override flash_proxy function nextValue(index:int) : *
      {
         var name:* = this._names[index - 1];
         return this._storage[name];
      }
      
      public function addOnChangeCallback(callback:Function) : void
      {
         this._onChangeCallbacks[this._onChangeCallbacks.length] = callback;
      }
      
      public function removeOnChangeCallback(callback:Function) : void
      {
         var index:int = this._onChangeCallbacks.indexOf(callback);
         if(index < 0)
         {
            return;
         }
         if(index == 0)
         {
            this._onChangeCallbacks.shift();
            return;
         }
         var lastIndex:int = this._onChangeCallbacks.length - 1;
         if(index == lastIndex)
         {
            this._onChangeCallbacks.pop();
            return;
         }
         this._onChangeCallbacks.removeAt(index);
      }
      
      public function toString() : String
      {
         var result:String = "[object PropertyProxy";
         for(var propertyName:String in this)
         {
            result += " " + propertyName;
         }
         return result + "]";
      }
      
      private function fireOnChangeCallback(forName:String) : void
      {
         var i:int = 0;
         var callback:Function = null;
         var callbackCount:int = int(this._onChangeCallbacks.length);
         for(i = 0; i < callbackCount; )
         {
            callback = this._onChangeCallbacks[i] as Function;
            callback(this,forName);
            i++;
         }
      }
      
      private function subProxy_onChange(proxy:PropertyProxy, name:String) : void
      {
         this.fireOnChangeCallback(proxy._subProxyName);
      }
   }
}

