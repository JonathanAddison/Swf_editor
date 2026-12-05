package feathers.controls.text
{
   import feathers.core.FeathersControl;
   import feathers.core.IStateContext;
   import feathers.core.IStateObserver;
   import feathers.text.FontStylesSet;
   import starling.events.Event;
   
   public class BaseTextRenderer extends FeathersControl implements IStateObserver
   {
      
      protected var _text:String = null;
      
      protected var _stateContext:IStateContext;
      
      protected var _wordWrap:Boolean = false;
      
      protected var _fontStyles:FontStylesSet;
      
      public function BaseTextRenderer()
      {
         super();
      }
      
      public function get text() : String
      {
         return this._text;
      }
      
      public function set text(value:String) : void
      {
         if(this._text == value)
         {
            return;
         }
         this._text = value;
         this.invalidate("data");
      }
      
      public function get stateContext() : IStateContext
      {
         return this._stateContext;
      }
      
      public function set stateContext(value:IStateContext) : void
      {
         if(this._stateContext === value)
         {
            return;
         }
         if(this._stateContext)
         {
            this._stateContext.removeEventListener("stageChange",stateContext_stateChangeHandler);
         }
         this._stateContext = value;
         if(this._stateContext)
         {
            this._stateContext.addEventListener("stageChange",stateContext_stateChangeHandler);
         }
         this.invalidate("state");
      }
      
      public function get wordWrap() : Boolean
      {
         return this._wordWrap;
      }
      
      public function set wordWrap(value:Boolean) : void
      {
         if(this._wordWrap == value)
         {
            return;
         }
         this._wordWrap = value;
         this.invalidate("styles");
      }
      
      public function get fontStyles() : FontStylesSet
      {
         return this._fontStyles;
      }
      
      public function set fontStyles(value:FontStylesSet) : void
      {
         if(this._fontStyles === value)
         {
            return;
         }
         if(this._fontStyles !== null)
         {
            this._fontStyles.removeEventListener("change",fontStylesSet_changeHandler);
         }
         this._fontStyles = value;
         if(this._fontStyles !== null)
         {
            this._fontStyles.addEventListener("change",fontStylesSet_changeHandler);
         }
         this.invalidate("styles");
      }
      
      override public function dispose() : void
      {
         this.stateContext = null;
         this.fontStyles = null;
         super.dispose();
      }
      
      protected function stateContext_stateChangeHandler(event:Event) : void
      {
         this.invalidate("state");
      }
      
      protected function fontStylesSet_changeHandler(event:Event) : void
      {
         this.invalidate("styles");
      }
   }
}

