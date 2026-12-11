package utils.date
{
   public class DateUtil
   {
      
      private var app:App;
      
      public function DateUtil()
      {
         super();
         this.app = App.getInstance();
      }
      
      private function leadingZero(param1:Number) : String
      {
         if(param1 < 10)
         {
            return "0" + param1;
         }
         return param1.toString();
      }
      
      public function getCurrentDate() : String
      {
         var _loc1_:Date = new Date();
         return _loc1_.toString();
      }
      
      public function getTime(param1:Object = null) : String
      {
         if(param1 == null)
         {
            param1 = new Date().time;
         }
         var _loc2_:Date = new Date(param1);
         var _loc3_:String = this.leadingZero(_loc2_.hours) + ":" + this.leadingZero(_loc2_.minutes);
         this.getFormattedDay(param1);
         return _loc3_;
      }
      
      public function getFormattedDay(param1:Object) : String
      {
         var _loc9_:int = 0;
         var _loc4_:Array = [app.langModel.getLang("januar"),app.langModel.getLang("februar"),app.langModel.getLang("maerz"),app.langModel.getLang("april"),app.langModel.getLang("mai"),app.langModel.getLang("juni"),app.langModel.getLang("juli"),app.langModel.getLang("august"),app.langModel.getLang("september"),app.langModel.getLang("oktober"),app.langModel.getLang("november"),app.langModel.getLang("dezember")];
         var _loc14_:Array = [app.langModel.getLang("sonntag"),app.langModel.getLang("montag"),app.langModel.getLang("dienstag"),app.langModel.getLang("mittwoch"),app.langModel.getLang("donnerstag"),app.langModel.getLang("freitag"),app.langModel.getLang("samstag")];
         var _loc6_:Date = new Date();
         var _loc2_:int = _loc6_.date;
         var _loc13_:int = _loc6_.day;
         var _loc7_:int = _loc6_.month;
         var _loc8_:int = _loc6_.fullYear;
         var _loc3_:Date = new Date(param1);
         var _loc12_:int = _loc3_.date;
         var _loc10_:int = _loc3_.day;
         var _loc11_:int = _loc3_.month;
         var _loc5_:int = _loc3_.fullYear;
         var _loc15_:String = _loc12_ + ". " + _loc4_[_loc11_] + " " + _loc5_;
         if(_loc8_ == _loc5_ && _loc7_ == _loc11_ && _loc12_ == _loc2_)
         {
            _loc15_ = app.langModel.getLang("heute");
         }
         else if(_loc8_ == _loc5_ && _loc7_ == _loc11_ && _loc12_ + 1 == _loc2_)
         {
            _loc15_ = app.langModel.getLang("gestern");
         }
         else if(_loc8_ == _loc5_ && _loc7_ == _loc11_ && _loc13_ > _loc10_)
         {
            _loc9_ = _loc13_ - _loc10_;
            if(_loc2_ - _loc12_ == _loc9_)
            {
               _loc15_ = _loc14_[_loc10_];
            }
         }
         return _loc15_;
      }
   }
}

