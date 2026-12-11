package de.sponsorads.thesign.model
{
   public final class BackgroundloadsModel extends MainModel
   {
      
      public static const UPDATE:String = "modelWasUpdated";
      
      public static const INIT:String = "modelWasInitiated";
      
      private var _files:Array;
      
      public function BackgroundloadsModel()
      {
         super();
         app.db.query("SELECT * FROM backgroundloads ORDER BY sort ASC, day ASC",init);
      }
      
      public function init(param1:Array) : void
      {
         _files = param1;
         dispatchEventWith("modelWasInitiated");
      }
      
      public function onExecFinish(param1:int = 0) : void
      {
         dispatchEventWith("modelWasUpdated");
      }
      
      public function getFileSize(param1:String, param2:String) : Number
      {
         var _loc4_:int = 0;
         var _loc5_:Array = null;
         if(param1.indexOf(":") === -1)
         {
            return parseFloat(param1);
         }
         var _loc3_:Array = param1.split("|");
         _loc4_ = 0;
         while(_loc4_ < _loc3_.length)
         {
            if(_loc3_[_loc4_].indexOf(param2) > -1)
            {
               _loc5_ = _loc3_[_loc4_].split(":");
               if(_loc5_.length == 2)
               {
                  return parseFloat(_loc5_[1]);
               }
            }
            _loc4_++;
         }
         return 0;
      }
      
      public function hasDayFinishedLoading(param1:int) : Boolean
      {
         var _loc4_:int = 0;
         var _loc5_:String = String(app.settingsModel.getSetting("language"));
         var _loc3_:Object = app.variablesModel.getVariableByName("geschlecht");
         var _loc2_:Number = Number(app.settingsModel.getSetting("bgloadsortpreload"));
         if(_loc2_ <= 0)
         {
            _loc2_ = -1;
         }
         if(_files == null)
         {
            return true;
         }
         _loc4_ = 0;
         while(_loc4_ < _files.length)
         {
            if(!(_files[_loc4_]["sort"] != null && _files[_loc4_]["sort"] >= _loc2_))
            {
               if(!(_files[_loc4_]["languages"] != null && _files[_loc4_]["languages"] != "" && _files[_loc4_]["languages"].indexOf(_loc5_) < 0))
               {
                  if((_files[_loc4_].lang == "default" || _files[_loc4_].lang == _loc5_) && _files[_loc4_].day <= param1 && (_files[_loc4_].status != "loaded" && _files[_loc4_].loadtries < 5))
                  {
                     return false;
                  }
               }
            }
            _loc4_++;
         }
         return true;
      }
      
      public function resetFile(param1:String) : void
      {
         var _loc2_:int = 0;
         if(_files != null)
         {
            _loc2_ = 0;
            while(_loc2_ < _files.length)
            {
               if(_files[_loc2_].filename == param1)
               {
                  _files[_loc2_].status = "notloaded";
                  _files[_loc2_].loadtries = 0;
                  app.db.query("UPDATE backgroundloads SET status = \'notloaded\', loadtries = 0 WHERE filename = \'" + param1 + "\'");
                  break;
               }
               _loc2_++;
            }
         }
      }
      
      public function resetFailedFiles(param1:Boolean = false, param2:Function = null) : void
      {
         var i:int;
         var resetAll:Boolean = param1;
         var cb:Function = param2;
         var gallery:Array = app.galleriesModel.galleries;
         if(gallery != null)
         {
            i = 0;
            while(i < gallery.length)
            {
               if(resetAll || gallery[i].status != "loaded")
               {
                  gallery[i].status = "notloaded";
                  gallery[i].loadtries = 0;
               }
               if(resetAll || gallery[i].status_preview != "loaded")
               {
                  gallery[i].status_preview = "notloaded";
                  gallery[i].loadtries_preview = 0;
               }
               i = i + 1;
            }
         }
         if(_files != null)
         {
            i = 0;
            while(i < _files.length)
            {
               if(resetAll || _files[i].status != "loaded")
               {
                  _files[i].status = "notloaded";
                  _files[i].loadtries = 0;
               }
               i = i + 1;
            }
         }
         app.db.query("UPDATE backgroundloads SET status = \'notloaded\', loadtries = 0 WHERE status = \'error\'");
         app.db.query("UPDATE reflinks SET status = \'notloaded\', loadtries = 0 WHERE status = \'error\'");
         app.db.query("UPDATE galleries SET status = \'notloaded\', loadtries = 0 WHERE status = \'error\'");
         app.db.query("UPDATE galleries SET status_preview = \'notloaded\', loadtries_preview = 0 WHERE status_preview = \'error\'",function(param1:Object = null):void
         {
            if(cb != null)
            {
               cb();
            }
         });
      }
      
      public function hasGalleryFinishedLoading(param1:int) : Boolean
      {
         var _loc2_:int = 0;
         var _loc3_:String = String(app.settingsModel.getSetting("language"));
         var _loc4_:Array = app.galleriesModel.getAvailableGalleriesByGroup(param1);
         _loc2_ = 0;
         while(_loc2_ < _loc4_.length)
         {
            if(_loc4_[_loc2_].is_available == 1 && (_loc4_[_loc2_].lang == "default" || _loc4_[_loc2_].lang == _loc3_))
            {
               if(_loc4_[_loc2_].status != "loaded" && _loc4_[_loc2_].loadtries < 5)
               {
                  return false;
               }
               if(_loc4_[_loc2_].filename_preview != null && _loc4_[_loc2_].filename_preview != "null" && _loc4_[_loc2_].filename_preview != "" && _loc4_[_loc2_].status_preview != "loaded" && _loc4_[_loc2_].loadtries_preview < 5)
               {
                  return false;
               }
            }
            _loc2_++;
         }
         return true;
      }
      
      public function getLangOfFile(param1:String) : String
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < _files.length)
         {
            if(_files[_loc2_].filename == param1)
            {
               return _files[_loc2_].lang;
            }
            _loc2_++;
         }
         return "";
      }
      
      public function isFileInBackgroundload(param1:String, param2:String) : Boolean
      {
         var _loc3_:int = 0;
         app.log("isFileInBackgroundload (" + _files.length + "). filename: " + param1 + ": language: " + param2);
         _loc3_ = 0;
         while(_loc3_ < _files.length)
         {
            if(_files[_loc3_].filename == param1 && (_files[_loc3_].lang == "default" || _files[_loc3_].lang == param2))
            {
               app.log("isFileInBackgroundload. TRUE. filename: " + _files[_loc3_].filename + ". Sprache: " + _files[_loc3_].lang);
               return true;
            }
            _loc3_++;
         }
         return false;
      }
      
      public function isFileLoaded(param1:String, param2:String) : Boolean
      {
         var _loc3_:int = 0;
         app.log("BackgroundloadsModel. isFileLoaded");
         _loc3_ = 0;
         while(_loc3_ < _files.length)
         {
            if(_files[_loc3_].filename == param1 && (_files[_loc3_].lang == "default" || _files[_loc3_].lang == param2) && _files[_loc3_].status == "loaded")
            {
               app.log("isFileLoaded. TRUE. filename: " + _files[_loc3_].filename + ". Sprache: " + _files[_loc3_].lang + ". Status: " + _files[_loc3_].status);
               return true;
            }
            _loc3_++;
         }
         return false;
      }
      
      public function getFilesByFilenames(param1:Array, param2:String) : Array
      {
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:Array = [];
         _loc3_ = 0;
         while(_loc3_ < param1.length)
         {
            _loc4_ = 0;
            while(_loc4_ < _files.length)
            {
               if(_files[_loc4_].filename == param1[_loc3_] && (_files[_loc4_].lang == "default" || _files[_loc4_].lang == param2) && _files[_loc4_].status != "loaded")
               {
                  _loc5_.push(_files[_loc4_]);
               }
               _loc4_++;
            }
            _loc3_++;
         }
         return _loc5_;
      }
      
      public function getFileByFilename(param1:String, param2:String) : Object
      {
         var _loc3_:int = 0;
         app.log("BackgroundloadsModel. getFileByFilename. " + param1 + "; " + param2);
         _loc3_ = 0;
         while(_loc3_ < _files.length)
         {
            if(_files[_loc3_].filename == param1 && (_files[_loc3_].lang == "default" || _files[_loc3_].lang == param2) && _files[_loc3_].status != "loaded")
            {
               return _files[_loc3_];
            }
            _loc3_++;
         }
         return null;
      }
      
      public function getUnfinishedGalleryFiles(param1:int) : Array
      {
         var _loc3_:int = 0;
         var _loc4_:String = String(app.settingsModel.getSetting("language"));
         var _loc5_:Array = app.galleriesModel.getAvailableGalleriesByGroup(param1);
         var _loc2_:Array = [];
         _loc3_ = 0;
         while(_loc3_ < _loc5_.length)
         {
            if(_loc5_[_loc3_].is_available == 1 && (_loc5_[_loc3_].lang == "default" || _loc5_[_loc3_].lang == _loc4_))
            {
               if(_loc5_[_loc3_].status != "loaded" && _loc5_[_loc3_].loadtries < 5)
               {
                  _loc5_[_loc3_].type = "gallery";
                  _loc2_.push({
                     "id":_loc5_[_loc3_].id,
                     "is_preview":false,
                     "type":"gallery",
                     "filepath":_loc5_[_loc3_].filepath,
                     "filename":_loc5_[_loc3_].filename,
                     "filesize":_loc5_[_loc3_].filesize,
                     "lang":_loc5_[_loc3_].lang,
                     "filetype":_loc5_[_loc3_].filetype,
                     "loadtries":_loc5_[_loc3_].loadtries,
                     "status":_loc5_[_loc3_].status
                  });
               }
               if(_loc5_[_loc3_].filename_preview != null && _loc5_[_loc3_].filename_preview != "null" && _loc5_[_loc3_].filename_preview != "" && _loc5_[_loc3_].status_preview != "loaded" && _loc5_[_loc3_].loadtries_preview < 5)
               {
                  _loc5_[_loc3_].type = "gallery";
                  _loc2_.push({
                     "id":_loc5_[_loc3_].id,
                     "is_preview":true,
                     "type":"gallery",
                     "filepath":_loc5_[_loc3_].filepath,
                     "filename":_loc5_[_loc3_].filename_preview,
                     "filesize":_loc5_[_loc3_].filesize,
                     "lang":_loc5_[_loc3_].lang,
                     "filetype":_loc5_[_loc3_].filetype,
                     "loadtries":_loc5_[_loc3_].loadtries_preview,
                     "status":_loc5_[_loc3_].status_preview
                  });
               }
            }
            _loc3_++;
         }
         return _loc2_;
      }
      
      public function getUnfinishedReflinkFiles() : Array
      {
         var _loc2_:int = 0;
         var _loc3_:Array = app.reflinksModel.reflinks;
         var _loc1_:Array = [];
         if(_loc3_ != null && _loc3_.length > 0)
         {
            _loc2_ = 0;
            while(_loc2_ < _loc3_.length)
            {
               if(_loc3_[_loc2_].status != "loaded" && _loc3_[_loc2_].loadtries < 5)
               {
                  _loc3_[_loc2_].type = "reflink";
                  _loc1_.push(_loc3_[_loc2_]);
               }
               _loc2_++;
            }
         }
         return _loc1_;
      }
      
      public function getUnfinishedFilesUntilDay(param1:int) : Array
      {
         var _loc4_:int = 0;
         var _loc5_:String = String(app.settingsModel.getSetting("language"));
         var _loc3_:Object = app.variablesModel.getVariableByName("geschlecht");
         var _loc2_:Number = Number(app.settingsModel.getSetting("bgloadsortpreload"));
         var _loc6_:Array = [];
         if(_files && _files.length > 0)
         {
            _loc4_ = 0;
            while(_loc4_ < _files.length)
            {
               if(!(_files[_loc4_]["sort"] != null && _files[_loc4_]["sort"] >= _loc2_))
               {
                  if(!(_files[_loc4_]["languages"] != null && _files[_loc4_]["languages"] != "null" && _files[_loc4_]["languages"] != "" && _files[_loc4_]["languages"].indexOf(_loc5_) < 0))
                  {
                     if((_files[_loc4_].lang == "default" || _files[_loc4_].lang == _loc5_) && _files[_loc4_].day <= param1 && (_files[_loc4_].status != "loaded" && _files[_loc4_].loadtries < 5))
                     {
                        _files[_loc4_].type = "default";
                        _loc6_.push(_files[_loc4_]);
                     }
                  }
               }
               _loc4_++;
            }
         }
         return _loc6_;
      }
      
      public function save(param1:Object, param2:Function = null) : void
      {
         app.db.query("UPDATE backgroundloads SET status = \'" + param1.status + "\', loadtries = \'" + param1.loadtries + "\' WHERE id = " + param1.id,param2);
      }
      
      public function get files() : Array
      {
         return _files;
      }
      
      public function set files(param1:Array) : void
      {
         _files = param1;
      }
   }
}

