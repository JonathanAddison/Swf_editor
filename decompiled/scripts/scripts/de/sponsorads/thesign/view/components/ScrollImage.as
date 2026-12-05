package de.sponsorads.thesign.view.components
{
   import com.greensock.TweenLite;
   import flash.geom.Rectangle;
   import starling.display.Image;
   import starling.textures.Texture;
   
   public class ScrollImage extends Image
   {
      
      private var _scrollX:Number = 0;
      
      private var _scrollY:Number = 0;
      
      private var _clipMask:Rectangle;
      
      private var _current_tween:TweenLite;
      
      public function ScrollImage(texture:Texture)
      {
         super(texture);
         _clipMask = new Rectangle(0,0,width,height);
      }
      
      public function animateClip(direction:String, clipTo:Number, seconds:Number = 1, cb:Function = null) : void
      {
         if(direction == "right")
         {
            if(cb != null)
            {
               _current_tween = TweenLite.to(this,seconds,{
                  "clipMaskRight":clipTo,
                  "onComplete":cb
               });
            }
            else
            {
               _current_tween = TweenLite.to(this,seconds,{"clipMaskRight":clipTo});
            }
         }
         else if(direction == "left")
         {
            if(cb != null)
            {
               _current_tween = TweenLite.to(this,seconds,{
                  "clipMaskLeft":clipTo,
                  "onComplete":cb
               });
            }
            else
            {
               _current_tween = TweenLite.to(this,seconds,{"clipMaskLeft":clipTo});
            }
         }
      }
      
      private function updateUVs() : void
      {
         var ratioX:Number = 1 / texture.width;
         var ratioY:Number = 1 / texture.height;
         setVertexPosition(0,_clipMask.left,_clipMask.top);
         setVertexPosition(1,_clipMask.right,_clipMask.top);
         setVertexPosition(2,_clipMask.left,_clipMask.bottom);
         setVertexPosition(3,_clipMask.right,_clipMask.bottom);
         var scrollLeft:Number = (_scrollX + _clipMask.left) * ratioX;
         var scrollTop:Number = (_scrollY + _clipMask.top) * ratioY;
         var scrollRight:Number = (_scrollX + _clipMask.right) * ratioX;
         var scrollBottom:Number = (_scrollY + _clipMask.bottom) * ratioY;
         setTexCoords(0,scrollLeft,scrollTop);
         setTexCoords(1,scrollRight,scrollTop);
         setTexCoords(2,scrollLeft,scrollBottom);
         setTexCoords(3,scrollRight,scrollBottom);
         setVertexDataChanged();
      }
      
      public function get scrollX() : int
      {
         return _scrollX;
      }
      
      public function set scrollX(value:int) : void
      {
         _scrollX = value % texture.width;
         updateUVs();
      }
      
      public function get scrollY() : int
      {
         return _scrollY;
      }
      
      public function set scrollY(value:int) : void
      {
         _scrollY = value % texture.height;
         updateUVs();
      }
      
      public function get clipMaskLeft() : Number
      {
         return _clipMask.left;
      }
      
      public function set clipMaskLeft(n:Number) : void
      {
         try
         {
            _clipMask.left = n;
            updateUVs();
         }
         catch(e:TypeError)
         {
            _current_tween = null;
         }
      }
      
      public function get clipMaskTop() : Number
      {
         return _clipMask.top;
      }
      
      public function set clipMaskTop(n:Number) : void
      {
         try
         {
            _clipMask.top = n;
            updateUVs();
         }
         catch(e:TypeError)
         {
            _current_tween = null;
         }
      }
      
      public function get clipMaskRight() : Number
      {
         return _clipMask.right;
      }
      
      public function set clipMaskRight(n:Number) : void
      {
         try
         {
            _clipMask.right = n;
            updateUVs();
         }
         catch(e:TypeError)
         {
            _current_tween = null;
         }
      }
      
      public function get clipMaskBottom() : Number
      {
         return _clipMask.bottom;
      }
      
      public function set clipMaskBottom(n:Number) : void
      {
         try
         {
            _clipMask.bottom = n;
            updateUVs();
         }
         catch(e:TypeError)
         {
            _current_tween = null;
         }
      }
      
      override public function dispose() : void
      {
         try
         {
            _current_tween = null;
         }
         catch(e:TypeError)
         {
         }
         super.dispose();
      }
   }
}

