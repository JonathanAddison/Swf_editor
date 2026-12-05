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
      
      private function leadingZero(num:Number) : String
      {
         if(num < 10)
         {
            return "0" + num;
         }
         return num.toString();
      }
      
      public function getCurrentDate() : String
      {
         var myDate1:Date = new Date();
         return myDate1.toString();
      }
      
      public function getTime(timeStamp:Object = null) : String
      {
         if(timeStamp == null)
         {
            timeStamp = new Date().time;
         }
         var date:Date = new Date(timeStamp);
         var time:String = this.leadingZero(date.hours) + ":" + this.leadingZero(date.minutes);
         this.getFormattedDay(timeStamp);
         return time;
      }
      
      public function getFormattedDay(timeStamp:Object) : String
      {
         var dayWeekDiff:int = 0;
         var months:Array = [app.langModel.getLang("januar"),app.langModel.getLang("februar"),app.langModel.getLang("maerz"),app.langModel.getLang("april"),app.langModel.getLang("mai"),app.langModel.getLang("juni"),app.langModel.getLang("juli"),app.langModel.getLang("august"),app.langModel.getLang("september"),app.langModel.getLang("oktober"),app.langModel.getLang("november"),app.langModel.getLang("dezember")];
         var days:Array = [app.langModel.getLang("sonntag"),app.langModel.getLang("montag"),app.langModel.getLang("dienstag"),app.langModel.getLang("mittwoch"),app.langModel.getLang("donnerstag"),app.langModel.getLang("freitag"),app.langModel.getLang("samstag")];
         var currentDate:Date = new Date();
         var currentDayOfMonth:int = currentDate.date;
         var currentDayOfWeek:int = currentDate.day;
         var currentMonth:int = currentDate.month;
         var currentYear:int = currentDate.fullYear;
         var date:Date = new Date(timeStamp);
         var dayOfMonth:int = date.date;
         var dayOfWeek:int = date.day;
         var month:int = date.month;
         var year:int = date.fullYear;
         var formattedDay:String = dayOfMonth + ". " + months[month] + " " + year;
         if(currentYear == year && currentMonth == month && dayOfMonth == currentDayOfMonth)
         {
            formattedDay = app.langModel.getLang("heute");
         }
         else if(currentYear == year && currentMonth == month && dayOfMonth + 1 == currentDayOfMonth)
         {
            formattedDay = app.langModel.getLang("gestern");
         }
         else if(currentYear == year && currentMonth == month && currentDayOfWeek > dayOfWeek)
         {
            dayWeekDiff = currentDayOfWeek - dayOfWeek;
            if(currentDayOfMonth - dayOfMonth == dayWeekDiff)
            {
               formattedDay = days[dayOfWeek];
            }
         }
         return formattedDay;
      }
   }
}

