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
      
      public function ScrollImage(param1:Texture)
      {
         super(param1);
         _clipMask = new Rectangle(0,0,width,height);
      }
      
      public function animateClip(param1:String, param2:Number, param3:Number = 1, param4:Function = null) : void
      {
         if(param1 == "right")
         {
            if(param4 != null)
            {
               _current_tween = TweenLite.to(this,param3,{
                  "clipMaskRight":param2,
                  "onComplete":param4
               });
            }
            else
            {
               _current_tween = TweenLite.to(this,param3,{"clipMaskRight":param2});
            }
         }
         else if(param1 == "left")
         {
            if(param4 != null)
            {
               _current_tween = TweenLite.to(this,param3,{
                  "clipMaskLeft":param2,
                  "onComplete":param4
               });
            }
            else
            {
               _current_tween = TweenLite.to(this,param3,{"clipMaskLeft":param2});
            }
         }
      }
      
      private function updateUVs() : void
      {
         var _loc1_:Number = 1 / texture.width;
         var _loc3_:Number = 1 / texture.height;
         setVertexPosition(0,_clipMask.left,_clipMask.top);
         setVertexPosition(1,_clipMask.right,_clipMask.top);
         setVertexPosition(2,_clipMask.left,_clipMask.bottom);
         setVertexPosition(3,_clipMask.right,_clipMask.bottom);
         var _loc4_:Number = (_scrollX + _clipMask.left) * _loc1_;
         var _loc5_:Number = (_scrollY + _clipMask.top) * _loc3_;
         var _loc6_:Number = (_scrollX + _clipMask.right) * _loc1_;
         var _loc2_:Number = (_scrollY + _clipMask.bottom) * _loc3_;
         setTexCoords(0,_loc4_,_loc5_);
         setTexCoords(1,_loc6_,_loc5_);
         setTexCoords(2,_loc4_,_loc2_);
         setTexCoords(3,_loc6_,_loc2_);
         setVertexDataChanged();
      }
      
      public function get scrollX() : int
      {
         return _scrollX;
      }
      
      public function set scrollX(param1:int) : void
      {
         _scrollX = param1 % texture.width;
         updateUVs();
      }
      
      public function get scrollY() : int
      {
         return _scrollY;
      }
      
      public function set scrollY(param1:int) : void
      {
         _scrollY = param1 % texture.height;
         updateUVs();
      }
      
      public function get clipMaskLeft() : Number
      {
         return _clipMask.left;
      }
      
      public function set clipMaskLeft(param1:Number) : void
      {
         try
         {
            _clipMask.left = param1;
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
      
      public function set clipMaskTop(param1:Number) : void
      {
         try
         {
            _clipMask.top = param1;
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
      
      public function set clipMaskRight(param1:Number) : void
      {
         try
         {
            _clipMask.right = param1;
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
      
      public function set clipMaskBottom(param1:Number) : void
      {
         try
         {
            _clipMask.bottom = param1;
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

