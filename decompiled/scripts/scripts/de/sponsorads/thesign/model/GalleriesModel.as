package de.sponsorads.thesign.model
{
   public final class GalleriesModel extends MainModel
   {
      
      public static const UPDATE:String = "modelWasUpdated";
      
      public static const INIT:String = "modelWasInitiated";
      
      private var _galleries:Array;
      
      public function GalleriesModel()
      {
         super();
         app.db.query("SELECT * FROM galleries ORDER BY sort ASC",init);
      }
      
      public function init(param1:Array) : void
      {
         _galleries = param1;
         dispatchEventWith("modelWasInitiated");
      }
      
      public function onExecFinish(param1:int = 0) : void
      {
         dispatchEventWith("modelWasUpdated");
      }
      
      public function setAvailableById(param1:int) : void
      {
         var _loc2_:Object = getGalleryById(param1);
         if(_loc2_ == null)
         {
            return;
         }
         _loc2_.sort = this.getHighestSort() + 1;
         _loc2_.is_available = 1;
         this.save(_loc2_);
         app.backgroundLoader.startLoadingGallery(_loc2_.gallery_group_id);
         var _loc3_:Boolean = app.toast.setGallery(_loc2_);
         if(_loc3_)
         {
            app.toast.show();
         }
      }
      
      public function getGalleryGroupIds() : Array
      {
         var _loc2_:int = 0;
         var _loc1_:Array = [];
         if(galleries != null)
         {
            _loc2_ = 0;
            while(_loc2_ < galleries.length)
            {
               if(_loc1_.indexOf(galleries[_loc2_].gallery_group_id) == -1)
               {
                  _loc1_.push(galleries[_loc2_].gallery_group_id);
               }
               _loc2_++;
            }
         }
         return _loc1_;
      }
      
      public function getHighestSort() : int
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         _loc1_ = 0;
         while(_loc1_ < _galleries.length)
         {
            if(_galleries[_loc1_].sort > _loc2_)
            {
               _loc2_ = int(_galleries[_loc1_].sort);
            }
            _loc1_++;
         }
         return _loc2_;
      }
      
      public function getGalleryById(param1:int) : Object
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < _galleries.length)
         {
            if(_galleries[_loc2_].gallery_id == param1)
            {
               return _galleries[_loc2_];
            }
            _loc2_++;
         }
         return null;
      }
      
      public function getGalleryByDBId(param1:int) : Object
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < _galleries.length)
         {
            if(_galleries[_loc2_].id == param1)
            {
               return _galleries[_loc2_];
            }
            _loc2_++;
         }
         return null;
      }
      
      public function getGalleriesByGroup(param1:int) : Array
      {
         var _loc3_:int = 0;
         var _loc2_:Array = [];
         _loc3_ = 0;
         while(_loc3_ < _galleries.length)
         {
            if(_galleries[_loc3_].gallery_group_id == param1)
            {
               _loc2_.push(_galleries[_loc3_]);
            }
            _loc3_++;
         }
         return _loc2_;
      }
      
      public function getAvailableGalleriesByGroup(param1:int) : Array
      {
         var _loc3_:int = 0;
         var _loc4_:String = String(app.settingsModel.getSetting("language"));
         var _loc2_:Array = [];
         _loc3_ = 0;
         while(_loc3_ < _galleries.length)
         {
            if((_galleries[_loc3_].lang == "default" || _galleries[_loc3_].lang == _loc4_) && _galleries[_loc3_].is_available == 1 && _galleries[_loc3_].gallery_group_id == param1)
            {
               _loc2_.push(_galleries[_loc3_]);
            }
            _loc3_++;
         }
         return _loc2_.sortOn("sort",2);
      }
      
      public function save(param1:Object, param2:Function = null) : void
      {
         if(param1.type)
         {
            delete param1.type;
         }
         var _loc3_:Object = this.getGalleryByDBId(param1.id);
         if(_loc3_)
         {
            for(var _loc4_:String in param1)
            {
               _loc3_[_loc4_] = param1[_loc4_];
            }
            app.db.query("UPDATE galleries SET is_available = \'" + _loc3_.is_available + "\', is_unlocked = \'" + _loc3_.is_unlocked + "\', status = \'" + _loc3_.status + "\', loadtries = \'" + _loc3_.loadtries + "\', status_preview = \'" + _loc3_.status_preview + "\', loadtries_preview = \'" + _loc3_.loadtries_preview + "\', sort = " + _loc3_.sort + " WHERE id = " + _loc3_.id,param2);
         }
      }
      
      public function get galleries() : Array
      {
         return _galleries;
      }
      
      public function set galleries(param1:Array) : void
      {
         _galleries = param1;
      }
   }
}

