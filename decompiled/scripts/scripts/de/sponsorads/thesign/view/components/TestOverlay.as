package de.sponsorads.thesign.view.components
{
   import com.greensock.TweenLite;
   import com.greensock.TweenMax;
   import de.sponsorads.thesign.view.MainView;
   import de.sponsorads.thesign.view.pages.Chat;
   import feathers.controls.Button;
   import feathers.controls.Label;
   import feathers.controls.ScrollBar;
   import feathers.controls.ScrollContainer;
   import feathers.controls.text.BitmapFontTextRenderer;
   import feathers.core.ITextRenderer;
   import feathers.text.BitmapFontTextFormat;
   import starling.display.Image;
   import starling.display.Sprite;
   import starling.events.Event;
   
   public class TestOverlay extends MainView
   {
      
      private var bg:Image;
      
      private var testContainer:Sprite;
      
      private var testContent:Label;
      
      private var btnStart:Button;
      
      private var btnStop:Button;
      
      private var btnReset:Button;
      
      private var btnToggle:Button;
      
      private var logBg:Image;
      
      private var logContainer:Sprite;
      
      private var logContent:Label;
      
      private var logBtnOpen:Button;
      
      private var logBtnClose:Button;
      
      private var scrollimage:Image;
      
      private var logScrollContainer:ScrollContainer;
      
      private var logMessageCount:int = 0;
      
      public var isShown:Boolean = true;
      
      public var status:String = "stopped";
      
      private var abzweigungen:Array = [];
      
      private var currentNodeId:String = "-";
      
      private var currentChapterId:String = "-";
      
      public function TestOverlay()
      {
         super();
         this.addEventListener("addedToStage",onAddedToStage);
         this.addEventListener("removedFromStage",onRemovedFromStage);
      }
      
      private function onAddedToStage(event:Event) : void
      {
         this.prepareTestContainer();
         this.prepareLogContainer();
         btnToggle.x = app.config.stageWidth - this.testContainer.width - btnToggle.width;
         this.btnToggle.y = 250 * app.config.stageScaleY;
         this.testContainer.x = btnToggle.x + btnToggle.width;
         this.testContainer.y = 250 * app.config.stageScaleY;
         this.logBtnOpen.y = this.testContainer.height + this.testContainer.y;
      }
      
      private function prepareTestContainer() : void
      {
         btnToggle = new Button();
         btnToggle.width = 50 * app.config.stageScaleY;
         btnToggle.height = 50 * app.config.stageScaleY;
         btnToggle.x = 0;
         btnToggle.y = 0;
         btnToggle.name = "3";
         btnToggle.defaultSkin = app.assets.getTextureAsImage("trans2");
         btnToggle.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",22 * app.config.stageScaleY,16777215,"center");
         btnToggle.defaultLabelProperties.wordWrap = false;
         btnToggle.label = "-";
         btnToggle.addEventListener("triggered",onToggle);
         addChild(btnToggle);
         testContainer = new Sprite();
         addChild(testContainer);
         bg = app.assets.getTextureAsImage("trans2");
         bg.width = 220 * app.config.stageScaleY;
         bg.height = 220 * app.config.stageScaleY;
         bg.x = 0;
         bg.y = 0;
         testContainer.addChild(bg);
         testContent = new Label();
         testContent.width = bg.width;
         testContent.x = 0;
         testContent.y = 0;
         testContent.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         testContent.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",22 * app.config.stageScaleY,16777215,"left",7);
         testContent.textRendererProperties.wordWrap = true;
         testContent.text = "";
         testContent.touchable = false;
         testContainer.addChild(testContent);
         this.updateLogContent();
         testContent.validate();
         btnStart = new Button();
         btnStart.width = 100 * app.config.stageScaleY;
         btnStart.height = 50 * app.config.stageScaleY;
         btnStart.x = 2 * app.config.stageScaleY;
         btnStart.y = testContent.height + testContent.y + 15 * app.config.stageScaleY;
         btnStart.name = "3";
         btnStart.defaultSkin = app.assets.getTextureAsImage("trans2");
         btnStart.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",22 * app.config.stageScaleY,16777215,"center");
         btnStart.defaultLabelProperties.wordWrap = false;
         btnStart.label = "Start";
         btnStart.addEventListener("triggered",onStart);
         testContainer.addChild(btnStart);
         btnStop = new Button();
         btnStop.width = 100 * app.config.stageScaleY;
         btnStop.height = 50 * app.config.stageScaleY;
         btnStop.x = btnStart.x;
         btnStop.y = btnStart.y;
         btnStop.name = "3";
         btnStop.defaultSkin = app.assets.getTextureAsImage("trans2");
         btnStop.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",22 * app.config.stageScaleY,16777215,"center");
         btnStop.defaultLabelProperties.wordWrap = false;
         btnStop.label = "Stop";
         btnStop.addEventListener("triggered",onStop);
         testContainer.addChild(btnStop);
         btnReset = new Button();
         btnReset.width = 100 * app.config.stageScaleY;
         btnReset.height = 50 * app.config.stageScaleY;
         btnReset.x = btnStart.width + btnStart.x + 10 * app.config.stageScaleY;
         btnReset.y = btnStart.y;
         btnReset.name = "3";
         btnReset.defaultSkin = app.assets.getTextureAsImage("trans2");
         btnReset.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",22 * app.config.stageScaleY,16777215,"center");
         btnReset.defaultLabelProperties.wordWrap = false;
         btnReset.label = "Reset";
         btnReset.addEventListener("triggered",onReset);
         testContainer.addChild(btnReset);
         app.addEventListener("ablauftestUpdate",onLogReceived);
         this.onStop();
      }
      
      private function prepareLogContainer() : void
      {
         logContainer = new Sprite();
         logContainer.x = 0;
         logContainer.y = 0;
         addChild(logContainer);
         logBg = app.assets.getTextureAsImage("trans2");
         logBg.width = app.config.stageWidth;
         logBg.height = app.config.stageHeight;
         logBg.x = 0;
         logBg.y = 0;
         logContainer.addChild(logBg);
         logBtnOpen = new Button();
         logBtnOpen.width = 100 * app.config.stageScaleY;
         logBtnOpen.height = 50 * app.config.stageScaleY;
         logBtnOpen.x = app.config.stageWidth - logBtnOpen.width;
         logBtnOpen.y = app.config.stageHeight - logBtnOpen.height - 100 * app.config.stageScaleY;
         logBtnOpen.name = "3";
         logBtnOpen.defaultSkin = app.assets.getTextureAsImage("trans2");
         logBtnOpen.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",22 * app.config.stageScaleY,16777215,"center");
         logBtnOpen.defaultLabelProperties.wordWrap = false;
         logBtnOpen.label = "0";
         logBtnOpen.addEventListener("triggered",onLogOpen);
         addChild(logBtnOpen);
         logBtnClose = new Button();
         logBtnClose.width = 100 * app.config.stageScaleY;
         logBtnClose.height = 50 * app.config.stageScaleY;
         logBtnClose.x = app.config.stageWidth - logBtnClose.width - 10 * app.config.stageScaleY;
         logBtnClose.y = y;
         logBtnClose.name = "3";
         logBtnClose.defaultSkin = app.assets.getTextureAsImage("trans2");
         logBtnClose.defaultLabelProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",22 * app.config.stageScaleY,16777215,"center");
         logBtnClose.defaultLabelProperties.wordWrap = false;
         logBtnClose.label = "close";
         logBtnClose.addEventListener("triggered",onLogClose);
         logContainer.addChild(logBtnClose);
         scrollimage = app.assets.getTextureAsImage("scrollbar");
         scrollimage.width = 7 * app.config.stageScaleX;
         scrollimage.height = 169 * app.config.stageScaleY;
         logScrollContainer = new ScrollContainer();
         logScrollContainer.isChildFocusEnabled = true;
         logScrollContainer.decelerationRate = 0.99;
         logScrollContainer.hasElasticEdges = true;
         logScrollContainer.minimumDragDistance = 0.34;
         logScrollContainer.minimumPageThrowVelocity = 3;
         logScrollContainer.throwElasticity = 0.05;
         logScrollContainer.x = 0;
         logScrollContainer.y = logBtnClose.height + logBtnClose.y;
         logScrollContainer.width = app.config.stageWidth - 3;
         logScrollContainer.height = app.config.stageHeight - logScrollContainer.y;
         logScrollContainer.horizontalScrollPolicy = "off";
         logScrollContainer.verticalScrollPolicy = "on";
         logScrollContainer.verticalScrollBarFactory = function():ScrollBar
         {
            var scrollBar:ScrollBar = new ScrollBar();
            scrollBar.direction = "vertical";
            scrollBar.trackLayoutMode = "single";
            scrollBar.thumbProperties.defaultSkin = scrollimage;
            scrollBar.thumbProperties.downSkin = scrollimage;
            scrollBar.thumbProperties.height = scrollimage.height;
            return scrollBar;
         };
         logContainer.addChild(logScrollContainer);
         logContent = new Label();
         logContent.width = app.config.stageWidth;
         logContent.x = 0;
         logContent.y = logBtnClose.y + logBtnClose.height + 50 * app.config.stageScaleY;
         logContent.textRendererFactory = function():ITextRenderer
         {
            return new BitmapFontTextRenderer();
         };
         logContent.textRendererProperties.textFormat = new BitmapFontTextFormat("Roboto-Regular",32 * app.config.stageScaleY,16777215,"left",7);
         logContent.textRendererProperties.wordWrap = true;
         logContent.text = "";
         logContent.touchable = false;
         logScrollContainer.addChild(logContent);
         this.onLogClose();
      }
      
      private function onToggle(evt:Event = null) : void
      {
         this.isShown = !this.isShown;
         TweenMax.killTweensOf(this);
         if(this.isShown)
         {
            TweenMax.to(this,0.4,{"x":0});
         }
         else
         {
            TweenMax.to(this,0.4,{"x":testContainer.width});
         }
      }
      
      private function onLogOpen(evt:Event = null) : void
      {
         this.logContainer.visible = true;
         this.logBtnOpen.visible = false;
      }
      
      private function onLogClose(evt:Event = null) : void
      {
         this.logContainer.visible = false;
         this.logBtnOpen.visible = true;
      }
      
      private function onLogReceived(evt:Event) : void
      {
         var chatType:Object;
         var currentChat:Chat;
         if(evt.data == null)
         {
            return;
         }
         switch(evt.data.kind)
         {
            case "gameover":
               app.log("onLogReceived GAMEOVER");
               break;
            case "abzweigung":
               if(this.abzweigungen.indexOf(evt.data.node_id) < 0)
               {
                  this.abzweigungen.push(evt.data.node_id);
               }
               break;
            case "app_ready":
               this.onStop();
               break;
            case "current_message":
               this.currentNodeId = evt.data.node.id;
               this.currentChapterId = evt.data.node.chapter_id;
               break;
            case "new_chapter":
               if(evt.data.chatType != null)
               {
                  chatType = evt.data.chatType;
                  if(app.currentPageName == "Chat")
                  {
                     currentChat = Chat(app.currentPage);
                     if(currentChat.chatType.id == chatType.id)
                     {
                        return;
                     }
                  }
                  TweenLite.to(this,1,{
                     "onComplete":function(chatType:Object):void
                     {
                        if(Number(app.settingsModel.getSetting("current_chatkind")) > 0)
                        {
                           app.addPage("chat_alternative");
                        }
                        else
                        {
                           app.addPage("Chat",chatType,"left");
                        }
                     },
                     "onCompleteParams":[chatType]
                  });
               }
               else
               {
                  app.log("test chatType not found!");
               }
               break;
            case "log":
               this.addToLog(evt.data.message);
         }
         this.updateLogContent();
      }
      
      private function addToLog(message:String) : void
      {
         this.logMessageCount++;
         this.logContent.text += message + "\n";
         this.logBtnOpen.label = this.logMessageCount + "";
      }
      
      private function updateLogContent() : void
      {
         testContent.text = "Ablauftest: " + this.status + "\nAB-Test: " + (app.settingsModel.getSetting("abtest_id") + "\nAbzweigungen: " + this.abzweigungen.length + "\nNode-Id: " + this.currentNodeId + "\nKapitel: " + this.currentChapterId);
      }
      
      private function onStart(evt:Event = null) : void
      {
         var chatType:Object = null;
         this.status = "running";
         this.btnStop.visible = true;
         this.btnStart.visible = false;
         this.btnReset.visible = false;
         var currentNodes:Array = app.nodesModel.getCurrentNodes();
         if(currentNodes != null && currentNodes.length > 0)
         {
            chatType = app.chatTypesModel.getTypeById(currentNodes[0].chat_type_id);
            if(Number(app.settingsModel.getSetting("current_chatkind")) > 0)
            {
               app.addPage("chat_alternative");
            }
            else
            {
               app.log("addPage Chat #3");
               app.addPage("Chat",chatType,"left");
            }
         }
         else
         {
            app.log("Test onStart no current nodes found");
         }
         this.updateLogContent();
      }
      
      private function onStop(evt:Event = null) : void
      {
         this.status = "stopped";
         this.btnStop.visible = false;
         this.btnStart.visible = true;
         this.btnReset.visible = true;
         this.updateLogContent();
      }
      
      private function onReset(evt:Event = null) : void
      {
         this.status = "restarting..";
         this.btnStop.visible = false;
         this.btnStart.visible = false;
         this.logMessageCount = 0;
         this.logContent.text = "";
         this.logBtnOpen.label = "0";
         this.abzweigungen = [];
         app.settingsModel.restartGame();
         this.updateLogContent();
      }
      
      private function onRemovedFromStage(event:Event) : void
      {
         app.removeEventListener("logMessageReceived",onLogReceived);
      }
      
      override public function dispose() : void
      {
         super.dispose();
      }
   }
}

