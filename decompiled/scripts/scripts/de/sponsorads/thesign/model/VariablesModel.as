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
      
      public function init(data:Array) : void
      {
         _variables = data;
         dispatchEventWith("modelWasInitiated");
      }
      
      public function onExecFinish(id:int = 0) : void
      {
         dispatchEventWith("modelWasUpdated");
      }
      
      public function getVariableById(var_id:Number) : Object
      {
         var i:int = 0;
         while(i < _variables.length)
         {
            if(_variables[i].id == var_id)
            {
               if(_variables[i].name == "currency")
               {
                  _variables[i].value = int(app.settingsModel.getSetting("currency"));
               }
               return _variables[i];
            }
            i++;
         }
         return null;
      }
      
      public function getVariableByName(name:String) : Object
      {
         if(_variables == null)
         {
            app.log("getVariableByName. _variables is null");
            return null;
         }
         var i:int = 0;
         while(i < _variables.length)
         {
            if(_variables[i].name == name)
            {
               return _variables[i];
            }
            i++;
         }
         return null;
      }
      
      public function insertVars(text:String) : String
      {
         var i:int = 0;
         while(i < _variables.length)
         {
            if(_variables[i].type == "input")
            {
               text = text.replace(new RegExp("%" + _variables[i]["name"] + "%","g"),_variables[i].value);
            }
            i++;
         }
         return text;
      }
      
      public function saveVariable(variable:Object, cb:Function = null) : void
      {
         app.db.query("UPDATE variables SET value = \'" + variable.value + "\', value_default = \'" + variable.value_default + "\' WHERE id = " + variable.id,cb);
      }
      
      public function get variables() : Array
      {
         return this._variables;
      }
   }
}

