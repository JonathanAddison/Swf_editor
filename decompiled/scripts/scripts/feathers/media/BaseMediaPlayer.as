package feathers.media
{
   import feathers.controls.LayoutGroup;
   import feathers.layout.AnchorLayout;
   import starling.display.DisplayObject;
   import starling.display.DisplayObjectContainer;
   import starling.errors.AbstractClassError;
   import starling.events.Event;
   
   public class BaseMediaPlayer extends LayoutGroup implements IMediaPlayer
   {
      
      public function BaseMediaPlayer()
      {
         super();
         if(Object(this).constructor === BaseMediaPlayer)
         {
            throw new AbstractClassError();
         }
         this.addEventListener("added",mediaPlayer_addedHandler);
         this.addEventListener("removed",mediaPlayer_removedHandler);
      }
      
      override protected function initialize() : void
      {
         if(this._layout === null)
         {
            this.ignoreNextStyleRestriction();
            this.layout = new AnchorLayout();
         }
         super.initialize();
      }
      
      protected function handleAddedChild(child:DisplayObject) : void
      {
         var container:DisplayObjectContainer = null;
         var childCount:int = 0;
         var i:int = 0;
         if(child is IMediaPlayerControl)
         {
            IMediaPlayerControl(child).mediaPlayer = this;
         }
         if(child is DisplayObjectContainer)
         {
            container = DisplayObjectContainer(child);
            childCount = container.numChildren;
            for(i = 0; i < childCount; )
            {
               child = container.getChildAt(i);
               this.handleAddedChild(child);
               i++;
            }
         }
      }
      
      protected function handleRemovedChild(child:DisplayObject) : void
      {
         var container:DisplayObjectContainer = null;
         var childCount:int = 0;
         var i:int = 0;
         if(child is IMediaPlayerControl)
         {
            IMediaPlayerControl(child).mediaPlayer = null;
         }
         if(child is DisplayObjectContainer)
         {
            container = DisplayObjectContainer(child);
            childCount = container.numChildren;
            for(i = 0; i < childCount; )
            {
               child = container.getChildAt(i);
               this.handleRemovedChild(child);
               i++;
            }
         }
      }
      
      protected function mediaPlayer_addedHandler(event:Event) : void
      {
         var addedChild:DisplayObject = DisplayObject(event.target);
         this.handleAddedChild(addedChild);
      }
      
      protected function mediaPlayer_removedHandler(event:Event) : void
      {
         var removedChild:DisplayObject = DisplayObject(event.target);
         this.handleRemovedChild(removedChild);
      }
   }
}

