package starling.textures
{
   import flash.geom.Point;
   import flash.geom.Rectangle;
   import flash.utils.Dictionary;
   import starling.display.Image;
   import starling.utils.StringUtil;
   
   public class TextureAtlas
   {
      
      private static const NAME_REGEX:RegExp = /(.+?)\d+$/;
      
      private static var sNames:Vector.<String> = new Vector.<String>(0);
      
      private var _atlasTexture:Texture;
      
      private var _subTextures:Dictionary;
      
      private var _subTextureNames:Vector.<String>;
      
      public function TextureAtlas(texture:Texture, data:* = null)
      {
         super();
         _subTextures = new Dictionary();
         _atlasTexture = texture;
         if(data)
         {
            parseAtlasData(data);
         }
      }
      
      public function dispose() : void
      {
         _atlasTexture.dispose();
      }
      
      protected function parseAtlasData(data:*) : void
      {
         if(data is XML)
         {
            parseAtlasXml(data as XML);
            return;
         }
         throw new ArgumentError("TextureAtlas only supports XML data");
      }
      
      protected function parseAtlasXml(atlasXml:XML) : void
      {
         var name:String = null;
         var x:Number = NaN;
         var y:Number = NaN;
         var width:Number = NaN;
         var height:Number = NaN;
         var frameX:Number = NaN;
         var frameY:Number = NaN;
         var frameWidth:Number = NaN;
         var frameHeight:Number = NaN;
         var pivotX:Number = NaN;
         var pivotY:Number = NaN;
         var rotated:Boolean = false;
         var matches:Array = null;
         var baseName:String = null;
         var pivot:Point = null;
         var scale:Number = _atlasTexture.scale;
         var region:Rectangle = new Rectangle();
         var frame:Rectangle = new Rectangle();
         var pivotPoints:Dictionary = new Dictionary();
         for each(var subTexture:XML in atlasXml.SubTexture)
         {
            name = StringUtil.clean(subTexture.@name);
            x = Number(parseFloat(subTexture.@x) / scale || 0);
            y = Number(parseFloat(subTexture.@y) / scale || 0);
            width = Number(parseFloat(subTexture.@width) / scale || 0);
            height = Number(parseFloat(subTexture.@height) / scale || 0);
            frameX = Number(parseFloat(subTexture.@frameX) / scale || 0);
            frameY = Number(parseFloat(subTexture.@frameY) / scale || 0);
            frameWidth = Number(parseFloat(subTexture.@frameWidth) / scale || 0);
            frameHeight = Number(parseFloat(subTexture.@frameHeight) / scale || 0);
            pivotX = Number(parseFloat(subTexture.@pivotX) / scale || 0);
            pivotY = Number(parseFloat(subTexture.@pivotY) / scale || 0);
            rotated = StringUtil.parseBoolean(subTexture.@rotated);
            region.setTo(x,y,width,height);
            frame.setTo(frameX,frameY,frameWidth,frameHeight);
            if(frameWidth > 0 && frameHeight > 0)
            {
               addRegion(name,region,frame,rotated);
            }
            else
            {
               addRegion(name,region,null,rotated);
            }
            if(pivotX != 0 || pivotY != 0)
            {
               Image.bindPivotPointToTexture(getTexture(name),pivotX,pivotY);
               pivotPoints[name] = new Point(pivotX,pivotY);
            }
         }
         for(var pivotName:String in pivotPoints)
         {
            matches = pivotName.match(NAME_REGEX);
            if(matches && matches.length > 0)
            {
               baseName = matches[1];
               pivot = pivotPoints[pivotName];
               for(name in _subTextures)
               {
                  if(name.indexOf(baseName) == 0 && !(name in pivotPoints))
                  {
                     Image.bindPivotPointToTexture(_subTextures[name],pivot.x,pivot.y);
                  }
               }
            }
         }
      }
      
      public function getTexture(name:String) : Texture
      {
         return _subTextures[name];
      }
      
      public function getTextures(prefix:String = "", out:Vector.<Texture> = null) : Vector.<Texture>
      {
         if(out == null)
         {
            out = new Vector.<Texture>(0);
         }
         for each(var name:String in getNames(prefix,sNames))
         {
            out[out.length] = getTexture(name);
         }
         sNames.length = 0;
         return out;
      }
      
      public function getNames(prefix:String = "", out:Vector.<String> = null) : Vector.<String>
      {
         var name:String = null;
         if(out == null)
         {
            out = new Vector.<String>(0);
         }
         if(_subTextureNames == null)
         {
            _subTextureNames = new Vector.<String>(0);
            for(name in _subTextures)
            {
               _subTextureNames[_subTextureNames.length] = name;
            }
            _subTextureNames.sort(1);
         }
         for each(name in _subTextureNames)
         {
            if(name.indexOf(prefix) == 0)
            {
               out[out.length] = name;
            }
         }
         return out;
      }
      
      public function getRegion(name:String) : Rectangle
      {
         var subTexture:SubTexture = _subTextures[name];
         return subTexture ? subTexture.region : null;
      }
      
      public function getFrame(name:String) : Rectangle
      {
         var subTexture:SubTexture = _subTextures[name];
         return subTexture ? subTexture.frame : null;
      }
      
      public function getRotation(name:String) : Boolean
      {
         var subTexture:SubTexture = _subTextures[name];
         return subTexture ? subTexture.rotated : false;
      }
      
      public function addRegion(name:String, region:Rectangle, frame:Rectangle = null, rotated:Boolean = false) : void
      {
         addSubTexture(name,new SubTexture(_atlasTexture,region,false,frame,rotated));
      }
      
      public function addSubTexture(name:String, subTexture:SubTexture) : void
      {
         if(subTexture.root != _atlasTexture.root)
         {
            throw new ArgumentError("SubTexture\'s root must be atlas texture.");
         }
         _subTextures[name] = subTexture;
         _subTextureNames = null;
      }
      
      public function removeRegion(name:String) : void
      {
         var subTexture:SubTexture = _subTextures[name];
         if(subTexture)
         {
            subTexture.dispose();
         }
         delete _subTextures[name];
         _subTextureNames = null;
      }
      
      public function removeRegions(prefix:String = "") : void
      {
         for(var name:String in _subTextures)
         {
            if(prefix == "" || name.indexOf(prefix) == 0)
            {
               removeRegion(name);
            }
         }
      }
      
      public function get texture() : Texture
      {
         return _atlasTexture;
      }
   }
}

