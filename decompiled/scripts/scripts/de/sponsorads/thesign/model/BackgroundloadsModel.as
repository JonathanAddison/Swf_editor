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
      
      public function init(data:Array) : void
      {
         _files = data;
         dispatchEventWith("modelWasInitiated");
      }
      
      public function onExecFinish(id:int = 0) : void
      {
         dispatchEventWith("modelWasUpdated");
      }
      
      public function getFileSize(filesize:String, language:String) : Number
      {
         var i:int = 0;
         var sizeArr:Array = null;
         if(filesize.indexOf(":") === -1)
         {
            return parseFloat(filesize);
         }
         var filesizes:Array = filesize.split("|");
         for(i = 0; i < filesizes.length; )
         {
            if(filesizes[i].indexOf(language) > -1)
            {
               sizeArr = filesizes[i].split(":");
               if(sizeArr.length == 2)
               {
                  return parseFloat(sizeArr[1]);
               }
            }
            i++;
         }
         return 0;
      }
      
      public function hasDayFinishedLoading(day:int) : Boolean
      {
         var i:int = 0;
         var lang:String = String(app.settingsModel.getSetting("language"));
         var variable:Object = app.variablesModel.getVariableByName("geschlecht");
         var bgloadsortpreload:Number = Number(app.settingsModel.getSetting("bgloadsortpreload"));
         if(bgloadsortpreload <= 0)
         {
            bgloadsortpreload = -1;
         }
         if(_files == null)
         {
            return true;
         }
         i = 0;
         while(i < _files.length)
         {
            if(!(_files[i]["sort"] != null && _files[i]["sort"] >= bgloadsortpreload))
            {
               if(!(_files[i]["languages"] != null && _files[i]["languages"] != "" && _files[i]["languages"].indexOf(lang) < 0))
               {
                  if((_files[i].lang == "default" || _files[i].lang == lang) && _files[i].day <= day && (_files[i].status != "loaded" && _files[i].loadtries < 5))
                  {
                     return false;
                  }
               }
            }
            i++;
         }
         return true;
      }
      
      public function resetFile(filename:String) : void
      {
         var i:int = 0;
         if(_files != null)
         {
            for(i = 0; i < _files.length; )
            {
               if(_files[i].filename == filename)
               {
                  _files[i].status = "notloaded";
                  _files[i].loadtries = 0;
                  app.db.query("UPDATE backgroundloads SET status = \'notloaded\', loadtries = 0 WHERE filename = \'" + filename + "\'");
                  break;
               }
               i++;
            }
         }
      }
      
      public function resetFailedFiles(resetAll:Boolean = false, cb:Function = null) : void
      {
         var i:int;
         var gallery:Array = app.galleriesModel.galleries;
         if(gallery != null)
         {
            for(i = 0; i < gallery.length; )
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
            for(i = 0; i < _files.length; )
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
         app.db.query("UPDATE galleries SET status_preview = \'notloaded\', loadtries_preview = 0 WHERE status_preview = \'error\'",function(data:Object = null):void
         {
            if(cb != null)
            {
               cb();
            }
         });
      }
      
      public function hasGalleryFinishedLoading(gallery_group_id:int) : Boolean
      {
         var i:int = 0;
         var lang:String = String(app.settingsModel.getSetting("language"));
         var gallery:Array = app.galleriesModel.getAvailableGalleriesByGroup(gallery_group_id);
         for(i = 0; i < gallery.length; )
         {
            if(gallery[i].is_available == 1 && (gallery[i].lang == "default" || gallery[i].lang == lang))
            {
               if(gallery[i].status != "loaded" && gallery[i].loadtries < 5)
               {
                  return false;
               }
               if(gallery[i].filename_preview != null && gallery[i].filename_preview != "null" && gallery[i].filename_preview != "" && gallery[i].status_preview != "loaded" && gallery[i].loadtries_preview < 5)
               {
                  return false;
               }
            }
            i++;
         }
         return true;
      }
      
      public function getLangOfFile(filename:String) : String
      {
         var i:int = 0;
         for(i = 0; i < _files.length; )
         {
            if(_files[i].filename == filename)
            {
               return _files[i].lang;
            }
            i++;
         }
         return "";
      }
      
      public function isFileInBackgroundload(filename:String, language:String) : Boolean
      {
         var i:int = 0;
         app.log("isFileInBackgroundload (" + _files.length + "). filename: " + filename + ": language: " + language);
         for(i = 0; i < _files.length; )
         {
            if(_files[i].filename == filename && (_files[i].lang == "default" || _files[i].lang == language))
            {
               app.log("isFileInBackgroundload. TRUE. filename: " + _files[i].filename + ". Sprache: " + _files[i].lang);
               return true;
            }
            i++;
         }
         return false;
      }
      
      public function isFileLoaded(filename:String, language:String) : Boolean
      {
         var i:int = 0;
         app.log("BackgroundloadsModel. isFileLoaded");
         for(i = 0; i < _files.length; )
         {
            if(_files[i].filename == filename && (_files[i].lang == "default" || _files[i].lang == language) && _files[i].status == "loaded")
            {
               app.log("isFileLoaded. TRUE. filename: " + _files[i].filename + ". Sprache: " + _files[i].lang + ". Status: " + _files[i].status);
               return true;
            }
            i++;
         }
         return false;
      }
      
      public function getFilesByFilenames(filenames:Array, lang:String) : Array
      {
         var i:int = 0;
         var j:int = 0;
         var filesToReturn:Array = [];
         for(i = 0; i < filenames.length; )
         {
            for(j = 0; j < _files.length; )
            {
               if(_files[j].filename == filenames[i] && (_files[j].lang == "default" || _files[j].lang == lang) && _files[j].status != "loaded")
               {
                  filesToReturn.push(_files[j]);
               }
               j++;
            }
            i++;
         }
         return filesToReturn;
      }
      
      public function getFileByFilename(filename:String, lang:String) : Object
      {
         var j:int = 0;
         app.log("BackgroundloadsModel. getFileByFilename. " + filename + "; " + lang);
         for(j = 0; j < _files.length; )
         {
            if(_files[j].filename == filename && (_files[j].lang == "default" || _files[j].lang == lang) && _files[j].status != "loaded")
            {
               return _files[j];
            }
            j++;
         }
         return null;
      }
      
      public function getUnfinishedGalleryFiles(gallery_group_id:int) : Array
      {
         var i:int = 0;
         var lang:String = String(app.settingsModel.getSetting("language"));
         var gallery:Array = app.galleriesModel.getAvailableGalleriesByGroup(gallery_group_id);
         var filesByGallery:Array = [];
         for(i = 0; i < gallery.length; )
         {
            if(gallery[i].is_available == 1 && (gallery[i].lang == "default" || gallery[i].lang == lang))
            {
               if(gallery[i].status != "loaded" && gallery[i].loadtries < 5)
               {
                  gallery[i].type = "gallery";
                  filesByGallery.push({
                     "id":gallery[i].id,
                     "is_preview":false,
                     "type":"gallery",
                     "filepath":gallery[i].filepath,
                     "filename":gallery[i].filename,
                     "filesize":gallery[i].filesize,
                     "lang":gallery[i].lang,
                     "filetype":gallery[i].filetype,
                     "loadtries":gallery[i].loadtries,
                     "status":gallery[i].status
                  });
               }
               if(gallery[i].filename_preview != null && gallery[i].filename_preview != "null" && gallery[i].filename_preview != "" && gallery[i].status_preview != "loaded" && gallery[i].loadtries_preview < 5)
               {
                  gallery[i].type = "gallery";
                  filesByGallery.push({
                     "id":gallery[i].id,
                     "is_preview":true,
                     "type":"gallery",
                     "filepath":gallery[i].filepath,
                     "filename":gallery[i].filename_preview,
                     "filesize":gallery[i].filesize,
                     "lang":gallery[i].lang,
                     "filetype":gallery[i].filetype,
                     "loadtries":gallery[i].loadtries_preview,
                     "status":gallery[i].status_preview
                  });
               }
            }
            i++;
         }
         return filesByGallery;
      }
      
      public function getUnfinishedReflinkFiles() : Array
      {
         var i:int = 0;
         var reflinks:Array = app.reflinksModel.reflinks;
         var files:Array = [];
         if(reflinks != null && reflinks.length > 0)
         {
            for(i = 0; i < reflinks.length; )
            {
               if(reflinks[i].status != "loaded" && reflinks[i].loadtries < 5)
               {
                  reflinks[i].type = "reflink";
                  files.push(reflinks[i]);
               }
               i++;
            }
         }
         return files;
      }
      
      public function getUnfinishedFilesUntilDay(day:int) : Array
      {
         var i:int = 0;
         var lang:String = String(app.settingsModel.getSetting("language"));
         var variable:Object = app.variablesModel.getVariableByName("geschlecht");
         var bgloadsortpreload:Number = Number(app.settingsModel.getSetting("bgloadsortpreload"));
         var filesByDay:Array = [];
         if(_files && _files.length > 0)
         {
            for(i = 0; i < _files.length; )
            {
               if(!(_files[i]["sort"] != null && _files[i]["sort"] >= bgloadsortpreload))
               {
                  if(!(_files[i]["languages"] != null && _files[i]["languages"] != "null" && _files[i]["languages"] != "" && _files[i]["languages"].indexOf(lang) < 0))
                  {
                     if((_files[i].lang == "default" || _files[i].lang == lang) && _files[i].day <= day && (_files[i].status != "loaded" && _files[i].loadtries < 5))
                     {
                        _files[i].type = "default";
                        filesByDay.push(_files[i]);
                     }
                  }
               }
               i++;
            }
         }
         return filesByDay;
      }
      
      public function save(entry:Object, cb:Function = null) : void
      {
         app.db.query("UPDATE backgroundloads SET status = \'" + entry.status + "\', loadtries = \'" + entry.loadtries + "\' WHERE id = " + entry.id,cb);
      }
      
      public function get files() : Array
      {
         return _files;
      }
      
      public function set files(value:Array) : void
      {
         _files = value;
      }
   }
}

