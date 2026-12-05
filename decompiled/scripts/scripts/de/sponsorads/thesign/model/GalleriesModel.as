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
      
      public function init(data:Array) : void
      {
         _galleries = data;
         dispatchEventWith("modelWasInitiated");
      }
      
      public function onExecFinish(id:int = 0) : void
      {
         dispatchEventWith("modelWasUpdated");
      }
      
      public function setAvailableById(id:int) : void
      {
         var entry:Object = getGalleryById(id);
         if(entry == null)
         {
            return;
         }
         entry.sort = this.getHighestSort() + 1;
         entry.is_available = 1;
         this.save(entry);
         app.backgroundLoader.startLoadingGallery(entry.gallery_group_id);
         var success:Boolean = app.toast.setGallery(entry);
         if(success)
         {
            app.toast.show();
         }
      }
      
      public function getGalleryGroupIds() : Array
      {
         var i:int = 0;
         var group_ids:Array = [];
         if(galleries != null)
         {
            for(i = 0; i < galleries.length; )
            {
               if(group_ids.indexOf(galleries[i].gallery_group_id) == -1)
               {
                  group_ids.push(galleries[i].gallery_group_id);
               }
               i++;
            }
         }
         return group_ids;
      }
      
      public function getHighestSort() : int
      {
         var i:int = 0;
         var sort:int = 0;
         for(i = 0; i < _galleries.length; )
         {
            if(_galleries[i].sort > sort)
            {
               sort = int(_galleries[i].sort);
            }
            i++;
         }
         return sort;
      }
      
      public function getGalleryById(id:int) : Object
      {
         var i:int = 0;
         for(i = 0; i < _galleries.length; )
         {
            if(_galleries[i].gallery_id == id)
            {
               return _galleries[i];
            }
            i++;
         }
         return null;
      }
      
      public function getGalleryByDBId(id:int) : Object
      {
         var i:int = 0;
         for(i = 0; i < _galleries.length; )
         {
            if(_galleries[i].id == id)
            {
               return _galleries[i];
            }
            i++;
         }
         return null;
      }
      
      public function getGalleriesByGroup(gallery_group_id:int) : Array
      {
         var i:int = 0;
         var entries:Array = [];
         for(i = 0; i < _galleries.length; )
         {
            if(_galleries[i].gallery_group_id == gallery_group_id)
            {
               entries.push(_galleries[i]);
            }
            i++;
         }
         return entries;
      }
      
      public function getAvailableGalleriesByGroup(gallery_group_id:int) : Array
      {
         var i:int = 0;
         var lang:String = String(app.settingsModel.getSetting("language"));
         var entries:Array = [];
         for(i = 0; i < _galleries.length; )
         {
            if((_galleries[i].lang == "default" || _galleries[i].lang == lang) && _galleries[i].is_available == 1 && _galleries[i].gallery_group_id == gallery_group_id)
            {
               entries.push(_galleries[i]);
            }
            i++;
         }
         return entries.sortOn("sort",2);
      }
      
      public function save(entry:Object, cb:Function = null) : void
      {
         if(entry.type)
         {
            delete entry.type;
         }
         var galleryEntry:Object = this.getGalleryByDBId(entry.id);
         if(galleryEntry)
         {
            for(var index:String in entry)
            {
               galleryEntry[index] = entry[index];
            }
            app.db.query("UPDATE galleries SET is_available = \'" + galleryEntry.is_available + "\', is_unlocked = \'" + galleryEntry.is_unlocked + "\', status = \'" + galleryEntry.status + "\', loadtries = \'" + galleryEntry.loadtries + "\', status_preview = \'" + galleryEntry.status_preview + "\', loadtries_preview = \'" + galleryEntry.loadtries_preview + "\', sort = " + galleryEntry.sort + " WHERE id = " + galleryEntry.id,cb);
         }
      }
      
      public function get galleries() : Array
      {
         return _galleries;
      }
      
      public function set galleries(value:Array) : void
      {
         _galleries = value;
      }
   }
}

