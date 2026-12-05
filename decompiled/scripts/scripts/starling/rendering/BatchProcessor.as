package starling.rendering
{
   import flash.geom.Matrix;
   import starling.display.Mesh;
   import starling.display.MeshBatch;
   import starling.utils.MeshSubset;
   
   internal class BatchProcessor
   {
      
      private static var sMeshSubset:MeshSubset = new MeshSubset();
      
      private var _batches:Vector.<MeshBatch>;
      
      private var _batchPool:BatchPool;
      
      private var _currentBatch:MeshBatch;
      
      private var _currentStyleType:Class;
      
      private var _onBatchComplete:Function;
      
      private var _cacheToken:BatchToken;
      
      public function BatchProcessor()
      {
         super();
         _batches = new Vector.<MeshBatch>(0);
         _batchPool = new BatchPool();
         _cacheToken = new BatchToken();
      }
      
      public function dispose() : void
      {
         for each(var batch:MeshBatch in _batches)
         {
            batch.dispose();
         }
         _batches.length = 0;
         _batchPool.purge();
         _currentBatch = null;
         _onBatchComplete = null;
      }
      
      public function addMesh(mesh:Mesh, state:RenderState, subset:MeshSubset = null, ignoreTransformations:Boolean = false) : void
      {
         var matrix:Matrix = null;
         var alpha:Number = NaN;
         if(subset == null)
         {
            subset = sMeshSubset;
            subset.vertexID = subset.indexID = 0;
            subset.numVertices = mesh.numVertices;
            subset.numIndices = mesh.numIndices;
         }
         else
         {
            if(subset.numVertices < 0)
            {
               subset.numVertices = mesh.numVertices - subset.vertexID;
            }
            if(subset.numIndices < 0)
            {
               subset.numIndices = mesh.numIndices - subset.indexID;
            }
         }
         if(subset.numVertices > 0)
         {
            if(_currentBatch == null || !_currentBatch.canAddMesh(mesh,subset.numVertices))
            {
               finishBatch();
               _currentStyleType = mesh.style.type;
               _currentBatch = _batchPool.get(_currentStyleType);
               _currentBatch.blendMode = state ? state.blendMode : mesh.blendMode;
               _cacheToken.setTo(_batches.length);
               _batches[_batches.length] = _currentBatch;
            }
            matrix = state ? state._modelviewMatrix : null;
            alpha = state ? state._alpha : 1;
            _currentBatch.addMeshAt(mesh,-1,-1,matrix,alpha,subset,ignoreTransformations);
            _cacheToken.vertexID += subset.numVertices;
            _cacheToken.indexID += subset.numIndices;
         }
      }
      
      public function finishBatch() : void
      {
         var meshBatch:MeshBatch = _currentBatch;
         if(meshBatch)
         {
            _currentBatch = null;
            _currentStyleType = null;
            if(_onBatchComplete != null)
            {
               _onBatchComplete(meshBatch);
            }
         }
      }
      
      public function clear() : void
      {
         var i:int = 0;
         var numBatches:int = int(_batches.length);
         for(i = 0; i < numBatches; )
         {
            _batchPool.put(_batches[i]);
            i++;
         }
         _batches.length = 0;
         _currentBatch = null;
         _currentStyleType = null;
         _cacheToken.reset();
      }
      
      public function getBatchAt(batchID:int) : MeshBatch
      {
         return _batches[batchID];
      }
      
      public function trim() : void
      {
         _batchPool.purge();
      }
      
      public function fillToken(token:BatchToken) : BatchToken
      {
         token.batchID = _cacheToken.batchID;
         token.vertexID = _cacheToken.vertexID;
         token.indexID = _cacheToken.indexID;
         return token;
      }
      
      public function get numBatches() : int
      {
         return _batches.length;
      }
      
      public function get onBatchComplete() : Function
      {
         return _onBatchComplete;
      }
      
      public function set onBatchComplete(value:Function) : void
      {
         _onBatchComplete = value;
      }
   }
}

import flash.utils.Dictionary;
import starling.display.MeshBatch;

class BatchPool
{
   
   private var _batchLists:Dictionary;
   
   public function BatchPool()
   {
      super();
      _batchLists = new Dictionary();
   }
   
   public function purge() : void
   {
      var i:int = 0;
      for each(var batchList:Array in _batchLists)
      {
         for(i = 0; i < batchList.length; )
         {
            batchList[i].dispose();
            i++;
         }
         batchList.length = 0;
      }
   }
   
   public function get(styleType:Class) : MeshBatch
   {
      var batchList:Array = _batchLists[styleType];
      if(batchList == null)
      {
         batchList = [];
         _batchLists[styleType] = batchList;
      }
      if(batchList.length > 0)
      {
         return batchList.pop();
      }
      return new MeshBatch();
   }
   
   public function put(meshBatch:MeshBatch) : void
   {
      var styleType:Class = meshBatch.style.type;
      var batchList:Array = _batchLists[styleType];
      if(batchList == null)
      {
         batchList = [];
         _batchLists[styleType] = batchList;
      }
      meshBatch.clear();
      batchList[batchList.length] = meshBatch;
   }
}
