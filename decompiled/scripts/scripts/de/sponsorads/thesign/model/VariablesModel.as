package de.sponsorads.thesign.model
{
   public final class VariablesModel extends MainModel
   {
      
      public static const UPDATE:String = "modelWasUpdated";
      
      public static const INIT:String = "modelWasInitiated";
      
      private var _variables:Array;
      
      public function VariablesModel()
      {
         super();
         app.db.query("SELECT * FROM variables",init);
      }
      
      public function init(param1:Array) : void
      {
         _variables = param1;
         dispatchEventWith("modelWasInitiated");
      }
      
      public function onExecFinish(param1:int = 0) : void
      {
         dispatchEventWith("modelWasUpdated");
      }
      
      public function getVariableById(param1:Number) : Object
      {
         var _loc2_:int = 0;
         while(_loc2_ < _variables.length)
         {
            if(_variables[_loc2_].id == param1)
            {
               if(_variables[_loc2_].name == "currency")
               {
                  _variables[_loc2_].value = int(app.settingsModel.getSetting("currency"));
               }
               return _variables[_loc2_];
            }
            _loc2_++;
         }
         return null;
      }
      
      public function getVariableByName(param1:String) : Object
      {
         if(_variables == null)
         {
            app.log("getVariableByName. _variables is null");
            return null;
         }
         var _loc2_:int = 0;
         while(_loc2_ < _variables.length)
         {
            if(_variables[_loc2_].name == param1)
            {
               return _variables[_loc2_];
            }
            _loc2_++;
         }
         return null;
      }
      
      public function insertVars(param1:String) : String
      {
         var _loc2_:int = 0;
         while(_loc2_ < _variables.length)
         {
            if(_variables[_loc2_].type == "input")
            {
               param1 = param1.replace(new RegExp("%" + _variables[_loc2_]["name"] + "%","g"),_variables[_loc2_].value);
            }
            _loc2_++;
         }
         return param1;
      }
      
      public function saveVariable(param1:Object, param2:Function = null) : void
      {
         app.db.query("UPDATE variables SET value = \'" + param1.value + "\', value_default = \'" + param1.value_default + "\' WHERE id = " + param1.id,param2);
      }
      
      public function get variables() : Array
      {
         return this._variables;
      }
   }
}

