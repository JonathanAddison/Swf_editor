package feathers.text
{
   import feathers.core.IFeathersControl;
   import feathers.core.IStateContext;
   import feathers.core.IStateObserver;
   import feathers.core.IToggle;
   import starling.events.Event;
   import starling.events.EventDispatcher;
   import starling.text.TextFormat;
   
   public class FontStylesSet extends EventDispatcher
   {
      
      protected var _stateToFormat:Object = null;
      
      protected var _format:TextFormat;
      
      protected var _disabledFormat:TextFormat;
      
      protected var _selectedFormat:TextFormat;
      
      public function FontStylesSet()
      {
         super();
      }
      
      public function get format() : TextFormat
      {
         return this._format;
      }
      
      public function set format(value:TextFormat) : void
      {
         if(this._format === value)
         {
            return;
         }
         if(this._format !== null)
         {
            this._format.removeEventListener("change",format_changeHandler);
         }
         this._format = value;
         if(this._format !== null)
         {
            this._format.addEventListener("change",format_changeHandler);
         }
         this.dispatchEventWith("change");
      }
      
      public function get disabledFormat() : TextFormat
      {
         return this._disabledFormat;
      }
      
      public function set disabledFormat(value:TextFormat) : void
      {
         if(this._disabledFormat === value)
         {
            return;
         }
         if(this._disabledFormat !== null)
         {
            this._disabledFormat.removeEventListener("change",format_changeHandler);
         }
         this._disabledFormat = value;
         if(this._disabledFormat !== null)
         {
            this._disabledFormat.addEventListener("change",format_changeHandler);
         }
         this.dispatchEventWith("change");
      }
      
      public function get selectedFormat() : TextFormat
      {
         return this._selectedFormat;
      }
      
      public function set selectedFormat(value:TextFormat) : void
      {
         if(this._selectedFormat === value)
         {
            return;
         }
         if(this._selectedFormat !== null)
         {
            this._selectedFormat.removeEventListener("change",format_changeHandler);
         }
         this._selectedFormat = value;
         if(this._selectedFormat !== null)
         {
            this._selectedFormat.addEventListener("change",format_changeHandler);
         }
         this.dispatchEventWith("change");
      }
      
      public function dispose() : void
      {
         this.format = null;
         this.disabledFormat = null;
         this.selectedFormat = null;
         for(var state:String in this._stateToFormat)
         {
            this.setFormatForState(state,null);
         }
      }
      
      public function getFormatForState(state:String) : TextFormat
      {
         if(this._stateToFormat === null)
         {
            return null;
         }
         return TextFormat(this._stateToFormat[state]);
      }
      
      public function setFormatForState(state:String, value:TextFormat) : void
      {
         var oldFormat:TextFormat = null;
         if(value !== null)
         {
            if(this._stateToFormat === null)
            {
               this._stateToFormat = {};
            }
            else
            {
               oldFormat = TextFormat(this._stateToFormat[state]);
            }
            if(oldFormat !== null)
            {
               oldFormat.removeEventListener("change",format_changeHandler);
            }
            this._stateToFormat[state] = value;
            value.addEventListener("change",format_changeHandler);
         }
         else if(this._stateToFormat !== null)
         {
            oldFormat = TextFormat(this._stateToFormat[state]);
            if(oldFormat !== null)
            {
               oldFormat.removeEventListener("change",format_changeHandler);
               delete this._stateToFormat[state];
            }
         }
      }
      
      public function getTextFormatForTarget(target:IFeathersControl) : TextFormat
      {
         var textFormat:TextFormat = null;
         var stateContext:IStateContext = null;
         var currentState:String = null;
         if(target is IStateObserver)
         {
            stateContext = IStateObserver(target).stateContext;
         }
         if(stateContext !== null)
         {
            if(this._stateToFormat !== null)
            {
               currentState = stateContext.currentState;
               if(currentState in this._stateToFormat)
               {
                  textFormat = TextFormat(this._stateToFormat[currentState]);
               }
            }
            if(textFormat === null && this._disabledFormat !== null && stateContext is IFeathersControl && !IFeathersControl(stateContext).isEnabled)
            {
               textFormat = this._disabledFormat;
            }
            if(textFormat === null && this._selectedFormat !== null && stateContext is IToggle && Boolean(IToggle(stateContext).isSelected))
            {
               textFormat = this._selectedFormat;
            }
         }
         else if(this._disabledFormat !== null && !target.isEnabled)
         {
            textFormat = this._disabledFormat;
         }
         if(textFormat === null)
         {
            textFormat = this._format;
         }
         return textFormat;
      }
      
      protected function format_changeHandler(event:Event) : void
      {
         this.dispatchEventWith("change");
      }
   }
}

