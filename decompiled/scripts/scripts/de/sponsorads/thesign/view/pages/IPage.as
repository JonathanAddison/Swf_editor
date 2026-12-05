package de.sponsorads.thesign.view.pages
{
   public interface IPage
   {
      
      function show(param1:String = "none") : void;
      
      function hide(param1:String = "none") : void;
      
      function dispose() : void;
   }
}

