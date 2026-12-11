package de.sponsorads.thesign.model
{
   import com.distriqt.extension.inappbilling.BillingService;
   import com.distriqt.extension.inappbilling.InAppBilling;
   import com.distriqt.extension.inappbilling.Product;
   import com.distriqt.extension.inappbilling.Purchase;
   import com.distriqt.extension.inappbilling.PurchaseRequest;
   import com.distriqt.extension.inappbilling.SubscriptionOffer;
   import com.distriqt.extension.inappbilling.SubscriptionOfferRequest;
   import com.distriqt.extension.inappbilling.SubscriptionPhase;
   import com.distriqt.extension.inappbilling.events.InAppBillingEvent;
   import com.distriqt.extension.inappbilling.events.PurchaseEvent;
   import flash.utils.setTimeout;
   import starling.events.Event;
   
   public class InAppModel extends MainModel
   {
      
      public static const UPDATE:String = "modelWasUpdated";
      
      public static const INIT:String = "modelWasInitiated";
      
      public static const PAYMENTS_UPDATED:String = "paymentsWereUpdated";
      
      public static const PAYMENT_FINISHED:String = "paymentWasFinished";
      
      public static const PRODUCTS_LOADED:String = "productsLoaded";
      
      public static const URL_INFO:String = "getPaymentInfo";
      
      public static const URL_PURCHASE_START:String = "startPurchase";
      
      public static const URL_PURCHASE_FINISH:String = "saveReceipt";
      
      public static const URL_SETSTATUS:String = "setPurchaseStatus";
      
      public var iapIcons:Object = {
         "de.sponsorads.thesign.bits1":"pay1",
         "de.sponsorads.thesign.bits1alternative":"pay1",
         "de.sponsorads.thesign.bits2":"pay2",
         "de.sponsorads.thesign.bits3":"pay3",
         "de.sponsorads.thesign.bits4":"pay4",
         "de.sponsorads.thesign.bits5":"pay4",
         "de.sponsorads.thesign.bits1offer":"pay1",
         "de.sponsorads.thesign.bits2offer":"pay1",
         "de.sponsorads.thesign.bits3offer":"pay2",
         "de.sponsorads.thesign.bits4offer":"pay3",
         "de.sponsorads.thesign.bits5offer":"pay4",
         "de.sponsorads.thesign.flat":"pay5"
      };
      
      private var productId:String;
      
      private var pay_hash:String;
      
      private var paymentStarted:Boolean = false;
      
      private var productsLoaded:Boolean = false;
      
      public var isReady:Boolean = false;
      
      private var _payments:Object;
      
      private var _subOffers:Object = {};
      
      private var _activeSubscription:Object;
      
      private var iaps:Array;
      
      public var prices:Object = {};
      
      private var purchases_restored:int = 0;
      
      private var purchaseCB:Function;
      
      private var infoCB:Function;
      
      private var iapsCB:Function;
      
      private var restoreCB:Function;
      
      public function InAppModel()
      {
         super();
         app.db.query("SELECT * FROM iaps",init);
      }
      
      public function reloadIaps() : void
      {
         app.db.query("SELECT * FROM iaps",reloadIapsFinished);
      }
      
      private function reloadIapsFinished(param1:Array) : void
      {
         iaps = param1;
      }
      
      public function setup() : void
      {
         var _loc1_:BillingService = null;
         var _loc2_:Boolean = false;
         try
         {
            InAppBilling.init();
            if(app.config.os == "ios")
            {
               InAppBilling.service.setServiceType("apple_inapp_purchase");
            }
            else
            {
               InAppBilling.service.setServiceType("google_play_inapp_billing");
            }
            InAppBilling.service.addEventListener("inappbilling:setup:success",onSetupSuccess);
            InAppBilling.service.addEventListener("inappbilling:setup:failure",onSetupFailure);
            InAppBilling.service.addEventListener("purchase:failed",onPurchaseFail);
            InAppBilling.service.addEventListener("purchases:updated",onPurchaseUpdated);
            InAppBilling.service.addEventListener("inappbilling:restore:purchases:success",onRestoreSuccess);
            InAppBilling.service.addEventListener("inappbilling:restore:purchases:failed",onRestoreFailed);
            InAppBilling.service.addEventListener("inappbilling:finish:success",onFinishSuccess);
            InAppBilling.service.addEventListener("inappbilling:finish:failed",onFinishFailed);
            _loc1_ = new BillingService().setGooglePlayPublicKey("MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEA3PqJ0A74dWO9l/LZwFokp1DXrfRkmA/oyQZf/o2aSGs5giFzDgyJDt4rY0+2JnRXIQSI9+SeZmjBeyJW47lzLXGGA9i4TY3IQ6UJ/7B8x08Zy0CQ46ubByANgDlE79jEDKBAOH8Gxa9FDesLfdFRKaibqWMReRazPKw40PxdcBkeRgy5B+XEDAyNrDZgX5K63zJkm9D6WzjRk7h3dbLmJ0fPUsetHf4tEtXJD/gRTBNWMkZ1HGaENaayMj+fS1Me/Tt4v+inhC0TmcTHb8kbF4rLoAc7vYd03rWLGK3++q/LTcT/ofAL4QFd83D+QON+AEsKESbO+QEa4jDqe8j6fQIDAQAB");
            _loc2_ = Boolean(InAppBilling.service.setup(_loc1_));
            app.log("InAppBilling: Version: " + InAppBilling.service.version + ". Supported: " + InAppBilling.isSupported);
            if(!InAppBilling.isSupported)
            {
               startUpdate(fetchPaymentInfoFinish,{},"getPaymentInfo",false,false);
            }
         }
         catch(e:Error)
         {
            app.log("InAppBilling: ERROR " + e.message);
         }
      }
      
      public function init(param1:Array) : void
      {
         iaps = param1;
         dispatchEventWith("modelWasInitiated");
      }
      
      public function fetchPaymentInfo(param1:Function = null, param2:Boolean = false, param3:Boolean = false) : void
      {
         infoCB = param1;
         startUpdate(fetchPaymentInfoFinish,{},"getPaymentInfo",param2,param3);
      }
      
      private function fetchPaymentInfoFinish(param1:Object) : void
      {
         var _loc2_:int = 0;
         app.stopLoading();
         if(param1 != null && param1["con_error"] != null)
         {
            if(param1["con_error"] != 1571)
            {
            }
            if(infoCB != null)
            {
               infoCB(false);
               infoCB = null;
            }
            return;
         }
         this.updateOffer(param1["data"]["offer"]);
         _payments = param1["data"]["payments"];
         this.setActiveSubscription(param1["data"]["subscription"]);
         _loc2_ = 0;
         while(_loc2_ < _payments.length)
         {
            _payments[_loc2_]["price_real"] = _payments[_loc2_]["price"];
            _payments[_loc2_]["price"] = _payments[_loc2_]["description_price"];
            _loc2_++;
         }
         updatePrices();
         app.log("InAppBilling: payments: " + JSON.stringify(_payments));
         if(!this.isReady)
         {
            this.loadProducts();
         }
         if(infoCB != null)
         {
            infoCB(true);
            infoCB = null;
         }
      }
      
      public function startRestore(param1:Function = null) : void
      {
         this.purchases_restored = 0;
         this.restoreCB = param1;
         if(!InAppBilling.isSupported)
         {
            if(this.restoreCB != null)
            {
               this.restoreCB(false);
               this.restoreCB = null;
               return;
            }
         }
         InAppBilling.service.restorePurchases();
      }
      
      private function onFinishSuccess(param1:InAppBillingEvent) : void
      {
         var _loc2_:Array = getSubArray();
         for each(var _loc3_:Purchase in param1.data)
         {
            if(app.config.os == "android" && _loc2_.indexOf(_loc3_.productId) === -1)
            {
               startConsume(_loc3_,0);
            }
            if(app.config.os == "ios")
            {
               startUpdate(onPurchaseSuccessFinish,{
                  "receipt":_loc3_.transactionReceipt,
                  "pay_hash":pay_hash,
                  "productId":_loc3_.productId,
                  "payload":_loc3_,
                  "is_restoration":false
               },"saveReceipt");
            }
            else
            {
               startUpdate(onPurchaseSuccessFinish,{
                  "receipt":_loc3_,
                  "pay_hash":pay_hash,
                  "productId":_loc3_.productId,
                  "payload":_loc3_,
                  "is_restoration":false
               },"saveReceipt");
            }
         }
      }
      
      private function onFinishFailed(param1:InAppBillingEvent) : void
      {
         startUpdate(onRequestFinished,{
            "pay_status":"onFinishFailed",
            "pay_hash":pay_hash,
            "payload":param1.data
         },"setPurchaseStatus");
      }
      
      private function onRestoreSuccess(param1:InAppBillingEvent) : void
      {
         if(this.restoreCB != null)
         {
            this.restoreCB(this.purchases_restored != 0);
            this.restoreCB = null;
         }
      }
      
      private function onRestoreFailed(param1:InAppBillingEvent) : void
      {
         if(this.restoreCB != null)
         {
            this.restoreCB(false);
            this.restoreCB = null;
         }
      }
      
      private function updateOffer(param1:Object = null) : void
      {
         if(param1 != null)
         {
            app.settingsModel.setSetting("payment_offer_start",param1["start"] * 1000);
            app.settingsModel.setSetting("payment_offer_time",param1["time"]);
            app.settingsModel.setSetting("payment_offer_amount",param1["amount"]);
         }
         else
         {
            app.settingsModel.setSetting("payment_offer_start",0);
            app.settingsModel.setSetting("payment_offer_time",0);
         }
      }
      
      private function getSubArray() : Array
      {
         var _loc2_:Array = [];
         for each(var _loc1_:Object in _payments)
         {
            if(_loc1_.iap_type == "sub")
            {
               _loc2_.push(_loc1_.identifier);
            }
         }
         return _loc2_;
      }
      
      private function getPaymentsArray() : Array
      {
         var _loc2_:Array = [];
         for each(var _loc1_:Object in _payments)
         {
            if(_loc1_.iap_type != "sub")
            {
               _loc2_.push(_loc1_.identifier);
            }
         }
         if(_loc2_.length == 0)
         {
            return [];
         }
         var _loc3_:String = String(app.settingsModel.getSetting("inapp_offer_identifier"));
         if(_loc3_ != "" && _loc3_ != null && _loc3_ != "null")
         {
            _loc2_.push(_loc3_);
         }
         return _loc2_;
      }
      
      private function setActiveSubscription(param1:Object) : void
      {
         _activeSubscription = param1;
      }
      
      public function isSubscriptionActive(param1:Boolean = true) : Boolean
      {
         if(_activeSubscription != null && _activeSubscription["is_active"])
         {
            if(param1 && _activeSubscription.has_flatrate == false)
            {
               return true;
            }
            return true;
         }
         return true;
      }
      
      public function getPremiumSub() : Object
      {
         var _loc1_:int = 0;
         _loc1_ = 0;
         while(_loc1_ < iaps.length)
         {
            app.log("iap" + JSON.stringify(iaps[_loc1_]));
            if(iaps[_loc1_].iap_type == "sub" && iaps[_loc1_].flat == 0 && iaps[_loc1_].premium == 1)
            {
               return iaps[_loc1_];
            }
            _loc1_++;
         }
         return null;
      }
      
      public function getPremiumPayment() : Object
      {
         var _loc1_:int = 0;
         _loc1_ = 0;
         while(_loc1_ < iaps.length)
         {
            if(iaps[_loc1_].iap_type == "iap" && iaps[_loc1_].flat == 0 && iaps[_loc1_].premium == 1)
            {
               return iaps[_loc1_];
            }
            _loc1_++;
         }
         return null;
      }
      
      public function getFlatrateSub() : Object
      {
         var _loc1_:int = 0;
         _loc1_ = 0;
         while(_loc1_ < iaps.length)
         {
            if(iaps[_loc1_].iap_type == "sub" && iaps[_loc1_].flat == 1)
            {
               return iaps[_loc1_];
            }
            _loc1_++;
         }
         return null;
      }
      
      public function getFlatratePayment() : Object
      {
         var _loc1_:int = 0;
         _loc1_ = 0;
         while(_loc1_ < iaps.length)
         {
            if(iaps[_loc1_].iap_type == "iap" && iaps[_loc1_].flat == 1)
            {
               return iaps[_loc1_];
            }
            _loc1_++;
         }
         return null;
      }
      
      private function updatePrices() : void
      {
         var _loc2_:int = 0;
         var _loc1_:Array = [];
         _loc1_.push("DELETE FROM iaps");
         for(_loc2_ in _payments)
         {
            _payments[_loc2_]["price"] = _payments[_loc2_]["price"].replace("EUR","€");
            _loc1_.push("INSERT INTO iaps (name, identifier, price, price_real, subtitle, icon, sort, quantity, heart_iap, price_old, flat, gallery_flat, heart_flat, starteroffer, premium, special, iap_type) VALUES (\'" + _payments[_loc2_]["description"] + "\', \'" + _payments[_loc2_]["identifier"] + "\', \'" + _payments[_loc2_]["price"] + "\', \'" + _payments[_loc2_]["price_real"] + "\', \'" + _payments[_loc2_]["subtitle"] + "\', \'" + _payments[_loc2_]["icon"] + "\', " + _payments[_loc2_]["sort"] + ", " + _payments[_loc2_]["quantity"] + ", " + _payments[_loc2_]["heart_iap"] + ", \'" + _payments[_loc2_]["price_old"] + "\', " + _payments[_loc2_]["flat"] + ", " + _payments[_loc2_]["gallery_flat"] + ", " + _payments[_loc2_]["heart_flat"] + ", " + _payments[_loc2_]["starteroffer"] + ", " + _payments[_loc2_]["premium"] + ", " + _payments[_loc2_]["special"] + ", \'" + _payments[_loc2_]["iap_type"] + "\')");
         }
         if(_loc1_.length > 0)
         {
            app.db.transaction(_loc1_,updatePricesFinish);
         }
      }
      
      private function updatePricesFinish(param1:Boolean = true) : void
      {
         reloadIaps();
         dispatchEventWith("paymentsWereUpdated");
      }
      
      public function getIaps(param1:Function) : void
      {
         iapsCB = param1;
         app.db.query("SELECT * FROM iaps WHERE heart_iap = 0 AND heart_flat = 0 AND starteroffer = 0 ORDER BY sort ASC, price ASC",getIapsFinish);
      }
      
      private function getIapsFinish(param1:Array) : void
      {
         if(iapsCB != null)
         {
            iapsCB(param1);
            iapsCB = null;
         }
      }
      
      public function getHeartFlatrate() : Object
      {
         var _loc1_:int = 0;
         _loc1_ = 0;
         while(_loc1_ < this.iaps.length)
         {
            if(iaps[_loc1_].heart_flat == 1)
            {
               return this.iaps[_loc1_];
            }
            _loc1_++;
         }
         return null;
      }
      
      public function getGalleryFlatrate() : Object
      {
         var _loc1_:int = 0;
         _loc1_ = 0;
         while(_loc1_ < this.iaps.length)
         {
            if(iaps[_loc1_].gallery_flat == 1)
            {
               return this.iaps[_loc1_];
            }
            _loc1_++;
         }
         return null;
      }
      
      public function getFlatrate() : Object
      {
         var _loc1_:int = 0;
         _loc1_ = 0;
         while(_loc1_ < this.iaps.length)
         {
            if(iaps[_loc1_].flat == 1 && iaps[_loc1_].iap_type != "sub")
            {
               return this.iaps[_loc1_];
            }
            _loc1_++;
         }
         return null;
      }
      
      public function getSpecialPayment() : Object
      {
         var _loc1_:int = 0;
         _loc1_ = 0;
         while(_loc1_ < this.iaps.length)
         {
            if(iaps[_loc1_].special == 1 && iaps[_loc1_].iap_type != "sub")
            {
               return this.iaps[_loc1_];
            }
            _loc1_++;
         }
         return null;
      }
      
      public function isHeartFlat(param1:String) : Boolean
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < iaps.length)
         {
            if(iaps[_loc2_].heart_flat == 1 && iaps[_loc2_].identifier == param1)
            {
               return true;
            }
            _loc2_++;
         }
         return true;
      }
      
      public function isFlat(param1:String) : Boolean
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < iaps.length)
         {
            if(iaps[_loc2_].flat == 1 && iaps[_loc2_].identifier == param1)
            {
               return true;
            }
            _loc2_++;
         }
         return true;
      }
      
      public function isPremium(param1:String) : Boolean
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < iaps.length)
         {
            if(iaps[_loc2_].premium == 1 && iaps[_loc2_].identifier == param1)
            {
               return true;
            }
            _loc2_++;
         }
         return true;
      }
      
      public function isSubscription(param1:String) : Boolean
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < iaps.length)
         {
            if(iaps[_loc2_].iap_type == "sub" && iaps[_loc2_].identifier == param1)
            {
               return true;
            }
            _loc2_++;
         }
         return true;
      }
      
      public function isPremiumSubscription(param1:String) : Boolean
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < iaps.length)
         {
            if(iaps[_loc2_].iap_type == "sub" && iaps[_loc2_].identifier == param1 && iaps[_loc2_].premium == 1 && iaps[_loc2_].flat == 0)
            {
               return true;
            }
            _loc2_++;
         }
         return true;
      }
      
      public function isSpecial(param1:String) : Boolean
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < iaps.length)
         {
            if(iaps[_loc2_].special == 1 && iaps[_loc2_].identifier == param1)
            {
               return true;
            }
            _loc2_++;
         }
         return true;
      }
      
      public function isStarteroffer(param1:String) : Boolean
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < iaps.length)
         {
            if(iaps[_loc2_].starteroffer == 1 && iaps[_loc2_].identifier == param1)
            {
               return true;
            }
            _loc2_++;
         }
         return false;
      }
      
      public function isGalleryFlat(param1:String) : Boolean
      {
         var _loc2_:int = 0;
         _loc2_ = 0;
         while(_loc2_ < iaps.length)
         {
            if(iaps[_loc2_].gallery_flat == 1 && iaps[_loc2_].identifier == param1)
            {
               return true;
            }
            _loc2_++;
         }
         return true;
      }
      
      private function loadProducts() : void
      {
         app.log("InAppBilling: loadProducts");
         var _loc1_:Array = getPaymentsArray();
         var _loc2_:Array = getSubArray();
         app.log("InAppBilling: loadProducts. productsArr " + JSON.stringify(_loc1_));
         app.log("InAppBilling: loadProducts. subArr " + JSON.stringify(_loc2_));
         if(_loc1_.length == 0)
         {
            app.log("InAppBilling: loadProducts. Skip#1");
            return;
         }
         this.isReady = true;
         InAppBilling.service.addEventListener("inappbilling:products:loaded",onLoadedProducts);
         InAppBilling.service.addEventListener("inappbilling:products:failed",onProductsLoadFail);
         InAppBilling.service.addEventListener("inappbilling:product:invalid",onProductInvalid);
         app.log("InAppBilling: loadProducts. getProducts!");
         InAppBilling.service.getProducts(_loc1_,_loc2_);
      }
      
      public function getPaymentInfoById(param1:String) : Object
      {
         var _loc3_:int = 0;
         var _loc2_:Object = null;
         if(param1 == String(app.settingsModel.getSetting("inapp_offer_identifier")))
         {
            _loc2_ = {
               "identifier":String(app.settingsModel.getSetting("inapp_offer_identifier")),
               "price_real":Number(app.settingsModel.getSetting("inapp_offer_price")),
               "quantity":Number(app.settingsModel.getSetting("inapp_offer_amount"))
            };
         }
         else if(isStarteroffer(param1))
         {
            _loc2_ = {
               "identifier":param1,
               "price_real":Number(app.settingsModel.getSetting("start_offer_price_real")),
               "quantity":Number(app.settingsModel.getSetting("start_offer_amount"))
            };
         }
         if(_loc2_ != null)
         {
            return _loc2_;
         }
         for(_loc3_ in _payments)
         {
            if(_payments[_loc3_].identifier == param1)
            {
               return _payments[_loc3_];
            }
         }
         return null;
      }
      
      public function initPurchase(param1:String, param2:Function = null) : void
      {
         if(paymentStarted)
         {
            return;
         }
         paymentStarted = true;
         purchaseCB = param2;
         if(!InAppBilling.isSupported)
         {
            paymentStarted = false;
            pay_hash = null;
            app.showPopup(app.langModel.getLang("inapp_notavailable"));
         }
         else
         {
            app.startLoading();
            this.productId = param1;
            startUpdate(buyProduct,{"productId":param1},"startPurchase");
         }
      }
      
      public function buyProduct(param1:Object) : void
      {
         app.log("InAppBilling: buyProduct. [productsLoaded: " + productsLoaded + "] data: " + JSON.stringify(param1));
         if(param1["success"] == true)
         {
            pay_hash = param1["data"]["pay_hash"];
            if(this.productsLoaded === true)
            {
               this.startMakePurchase();
            }
            else
            {
               app.stopLoading();
               paymentStarted = false;
               pay_hash = null;
               app.showPopup(app.langModel.getLang("con_error_1571"));
            }
         }
         else
         {
            app.stopLoading();
            paymentStarted = false;
            pay_hash = null;
            if(param1["message"] != null && param1["message"] != "")
            {
               app.showPopup(param1["message"]);
            }
         }
      }
      
      private function startMakePurchase(param1:Event = null) : void
      {
         var _loc3_:SubscriptionOfferRequest = null;
         this.removeEventListener("productsLoaded",startMakePurchase);
         if(param1 != null && param1.data != null && param1.data.success == false)
         {
            app.stopLoading();
            paymentStarted = false;
            pay_hash = null;
            app.showPopup(app.langModel.getLang("con_error_1571"));
            return;
         }
         app.log("InAppBilling: startMakePurchase. productId: " + productId);
         var _loc4_:PurchaseRequest = new PurchaseRequest();
         _loc4_.productId = productId;
         _loc4_.quantity = 1;
         _loc4_.applicationUsername = String(app.settingsModel.getSetting("app_id"));
         var _loc2_:SubscriptionOffer = getSubscriptionOffer(productId);
         if(_loc2_ != null)
         {
            app.log("InAppBilling: startMakePurchase. SubscriptionOffer: " + JSON.stringify(_loc2_));
            _loc3_ = new SubscriptionOfferRequest().setSubscriptionOffer(_loc2_);
            _loc4_.setSubscriptionOfferRequest(_loc3_);
         }
         InAppBilling.service.makePurchase(_loc4_);
      }
      
      private function setSubscriptionOffer(param1:String, param2:SubscriptionOffer) : void
      {
         app.log("InAppBilling: setSubscriptionOffer. productId: " + param1);
         if(_subOffers[param1] == null)
         {
            _subOffers[param1] = [];
         }
         _subOffers[param1].push(param2);
      }
      
      private function getSubscriptionOffer(param1:String) : SubscriptionOffer
      {
         app.log("InAppBilling: getSubscriptionOffer. productId: " + param1);
         if(_subOffers[param1] != null && _subOffers[param1].length > 0)
         {
            return _subOffers[param1][0];
         }
         return null;
      }
      
      private function setPriceString(param1:String, param2:String) : void
      {
         prices[param1] = param2;
      }
      
      private function onLoadedProducts(param1:InAppBillingEvent) : void
      {
         var _loc4_:Product;
         var _loc2_:SubscriptionOffer;
         var _loc3_:SubscriptionPhase;
         app.log("InAppBilling: onLoadedProducts");
         InAppBilling.service.removeEventListener("inappbilling:products:loaded",onLoadedProducts);
         InAppBilling.service.removeEventListener("inappbilling:products:failed",onProductsLoadFail);
         InAppBilling.service.removeEventListener("inappbilling:product:invalid",onProductInvalid);
         try
         {
            for each(_loc4_ in param1.data)
            {
               app.log("InAppBilling: onLoadedProducts: " + _loc4_.id);
               if(_loc4_.subscriptionOffers != null && _loc4_.subscriptionOffers.length > 0)
               {
                  for each(_loc2_ in _loc4_.subscriptionOffers)
                  {
                     app.log("InAppBilling: OFFER: " + _loc2_.id + "[" + JSON.stringify(_loc2_.tags) + "]");
                     for each(_loc3_ in _loc2_.pricingPhases)
                     {
                        app.log("\t PHASE: " + _loc3_.priceString + " - " + _loc3_.numberOfPeriods + "/" + _loc3_.recurrenceMode + " @ [" + _loc3_.subscriptionPeriod.numberOfUnits + " " + _loc3_.subscriptionPeriod.unit + "]");
                        if(_loc3_.currencyCode != "EUR")
                        {
                           setPriceString(_loc4_.id,_loc3_.priceString);
                        }
                        else
                        {
                           setPriceString(_loc4_.id,_loc3_.price + " €");
                        }
                     }
                     setSubscriptionOffer(_loc4_.id,_loc2_);
                  }
               }
               else
               {
                  app.log("product.priceString " + _loc4_.priceString);
                  app.log("product.currencyCode " + _loc4_.currencyCode);
                  app.log("product.currencySymbol " + _loc4_.currencySymbol);
                  if(_loc4_.currencyCode != "EUR")
                  {
                     setPriceString(_loc4_.id,_loc4_.priceString);
                  }
                  else
                  {
                     setPriceString(_loc4_.id,_loc4_.price + " €");
                  }
               }
            }
            updatePrices();
         }
         catch(e:Error)
         {
            app.log("InAppBilling: onLoadedProducts ERROR " + e.message);
         }
         app.log("InAppBilling: onLoadedProducts #2");
         this.productsLoaded = true;
         this.dispatchEventWith("productsLoaded",false,{"success":true});
      }
      
      private function onProductsLoadFail(param1:InAppBillingEvent) : void
      {
         app.log("InAppBilling: onProductsLoadFail " + param1.errorCode + ": " + param1.message);
         InAppBilling.service.removeEventListener("inappbilling:products:loaded",onLoadedProducts);
         InAppBilling.service.removeEventListener("inappbilling:products:failed",onProductsLoadFail);
         InAppBilling.service.removeEventListener("inappbilling:product:invalid",onProductInvalid);
         this.productsLoaded = false;
         this.dispatchEventWith("productsLoaded",false,{"success":false});
         if(this.paymentStarted)
         {
            this.removeEventListener("productsLoaded",startMakePurchase);
            app.showPopup(app.langModel.getLang("inapp_productloadfailed"));
            app.stopLoading();
            this.paymentStarted = false;
            pay_hash = null;
            startUpdate(onRequestFinished,{
               "pay_status":"ProductsLoadFail",
               "pay_hash":pay_hash,
               "payload":param1.data
            },"setPurchaseStatus");
            if(purchaseCB != null)
            {
               purchaseCB(false);
               purchaseCB = null;
            }
         }
      }
      
      private function onProductInvalid(param1:InAppBillingEvent) : void
      {
         app.log("InAppBilling: onProductInvalid " + param1.errorCode + ": " + param1.message);
         InAppBilling.service.removeEventListener("inappbilling:products:loaded",onLoadedProducts);
         InAppBilling.service.removeEventListener("inappbilling:products:failed",onProductsLoadFail);
         InAppBilling.service.removeEventListener("inappbilling:product:invalid",onProductInvalid);
         this.productsLoaded = false;
         if(this.paymentStarted)
         {
            this.removeEventListener("productsLoaded",startMakePurchase);
            app.showPopup(app.langModel.getLang("inapp_productinvalid"));
            startUpdate(onRequestFinished,{
               "pay_status":"ProductInvalid",
               "pay_hash":pay_hash,
               "payload":param1.data
            },"setPurchaseStatus",false,false);
            if(purchaseCB != null)
            {
               purchaseCB(false);
               purchaseCB = null;
            }
            app.stopLoading();
         }
      }
      
      private function getAndConsumePurchases() : void
      {
         if(app.config.os == "android" && Boolean(InAppBilling.service.isGetPurchasesSupported))
         {
            InAppBilling.service.addEventListener("get:purchases:complete",getPurchasesCompleteHandler);
            InAppBilling.service.addEventListener("get:purchases:failed",getPurchasesFailedHandler);
            InAppBilling.service.getPurchases();
         }
      }
      
      private function getPurchasesCompleteHandler(param1:PurchaseEvent) : void
      {
         InAppBilling.service.removeEventListener("get:purchases:complete",getPurchasesCompleteHandler);
         InAppBilling.service.removeEventListener("get:purchases:failed",getPurchasesFailedHandler);
         var _loc2_:Array = getSubArray();
         for each(var _loc3_:Purchase in param1.data)
         {
            if(_loc3_.transactionState == "transaction:purchased")
            {
               if(app.config.os == "android" && _loc2_.indexOf(_loc3_.productId) === -1)
               {
                  startConsume(_loc3_,0);
               }
            }
         }
      }
      
      private function getPurchasesFailedHandler(param1:PurchaseEvent) : void
      {
         InAppBilling.service.removeEventListener("get:purchases:complete",getPurchasesCompleteHandler);
         InAppBilling.service.removeEventListener("get:purchases:failed",getPurchasesFailedHandler);
      }
      
      private function onPurchaseFail(param1:PurchaseEvent) : void
      {
         app.log("InAppBilling: purchase failed [" + app.config.os + "] [" + param1.errorCode + "] :: " + param1.message);
         app.log("InAppBilling: purchase failed data: " + JSON.stringify(param1.data));
         var _loc2_:Purchase = null;
         if(param1.data != null && param1.data[0] != null)
         {
            _loc2_ = Purchase(param1.data[0]);
            if(app.config.os != "android")
            {
               InAppBilling.service.finishPurchase(_loc2_);
            }
         }
         switch(param1.errorCode)
         {
            case "1":
            case "-1005":
               break;
            case "7":
               getAndConsumePurchases();
               break;
            case "3":
            case "5":
            case "6":
            case "-2":
            case "8":
            case "4":
            case "-1":
            case "2":
         }
         startUpdate(onRequestFinished,{
            "pay_status":param1.errorCode + "_" + param1.message,
            "pay_hash":pay_hash,
            "payload":null
         },"setPurchaseStatus");
         app.showPopup(app.langModel.getLang("inapp_failed_524"));
         paymentStarted = false;
         pay_hash = null;
         if(purchaseCB != null)
         {
            purchaseCB(false);
            purchaseCB = null;
         }
         app.stopLoading();
      }
      
      private function onPurchaseUpdated(param1:PurchaseEvent) : void
      {
         var _loc3_:Array = [];
         for each(var _loc2_:Purchase in param1.data)
         {
            _loc3_.push(_loc2_);
         }
         processPendingPurchases(_loc3_);
      }
      
      private function getPendingPurchases() : void
      {
         var _loc1_:Array = InAppBilling.service.getPendingPurchases();
         processPendingPurchases(_loc1_);
      }
      
      private function processPendingPurchases(param1:Array) : void
      {
         var _loc2_:String = null;
         var _loc4_:Boolean = false;
         for each(var _loc3_:Purchase in param1)
         {
            switch(_loc3_.transactionState)
            {
               case "transaction:purchasing":
               case "transaction:deferred":
                  break;
               case "transaction:purchased":
                  this.onPurchaseSuccess(_loc3_);
                  break;
               case "transaction:restored":
                  break;
               case "transaction:refunded":
                  break;
               case "transaction:removed":
                  break;
               case "transaction:unknown":
               case "transaction:failed":
               case "transaction:cancelled":
               case "transaction:notallowed":
                  InAppBilling.service.finishPurchase(_loc3_);
                  startUpdate(onRequestFinished,{
                     "pay_status":_loc3_.transactionState,
                     "pay_hash":pay_hash,
                     "payload":_loc3_
                  },"setPurchaseStatus");
                  paymentStarted = false;
                  pay_hash = null;
                  app.stopLoading();
                  break;
               case "transaction:restored":
                  _loc2_ = Purchase(_loc3_).productId;
                  _loc4_ = false;
                  if(_loc4_)
                  {
                     app.settingsModel.saveEvent({
                        "kind":"restore",
                        "productId":_loc2_
                     });
                  }
                  InAppBilling.service.finishPurchase(_loc3_);
                  ++this.purchases_restored;
            }
         }
      }
      
      private function onPurchaseSuccess(param1:Purchase) : void
      {
         if(!paymentStarted)
         {
            return;
         }
         InAppBilling.service.finishPurchase(param1);
      }
      
      private function startConsume(param1:Purchase, param2:int = 2000) : void
      {
         var purchase:Purchase = param1;
         var delay:int = param2;
         app.log("startConsume");
         (function(param1:Purchase):void
         {
            var purch:Purchase = param1;
            setTimeout(function():void
            {
               InAppBilling.service.addEventListener("inappbilling:consume:success",onConsumeSucess,false,0,true);
               InAppBilling.service.addEventListener("inappbilling:consume:failed",onConsumeFail,false,0,true);
               InAppBilling.service.consumePurchase(purch);
            },delay);
         })(purchase);
      }
      
      private function onPurchaseSuccessFinish(param1:Object) : void
      {
         if(!paymentStarted)
         {
            return;
         }
         paymentStarted = false;
         pay_hash = null;
         app.stopLoading();
         if(param1 != null && (param1["con_error"] != null || param1["success"] == true))
         {
            unlockInapp(this.productId);
         }
         else if(param1["message"] != null && param1["message"] != "")
         {
            app.showPopup(param1["message"]);
         }
         else
         {
            app.showPopup(app.langModel.getLang("inapp_failed_77684"));
         }
         if(purchaseCB != null)
         {
            purchaseCB(true);
            purchaseCB = null;
         }
      }
      
      private function onConsumeSucess(param1:InAppBillingEvent) : void
      {
         app.log("InAppBilling. onConsumeSucess");
         InAppBilling.service.removeEventListener("inappbilling:consume:success",onConsumeSucess);
         InAppBilling.service.removeEventListener("inappbilling:consume:failed",onConsumeFail);
      }
      
      private function onConsumeFail(param1:InAppBillingEvent) : void
      {
         app.log("InAppBilling. onConsumeFail");
         InAppBilling.service.removeEventListener("inappbilling:consume:success",onConsumeSucess);
         InAppBilling.service.removeEventListener("inappbilling:consume:failed",onConsumeFail);
         startUpdate(onRequestFinished,{
            "pay_status":"consume_failed",
            "pay_hash":pay_hash,
            "payload":param1
         },"setPurchaseStatus");
         setTimeout(getPendingPurchases,3000);
      }
      
      private function unlockSubscriptionFinish(param1:Object = null) : void
      {
         fetchPaymentInfoFinish(param1);
         app.dispatchGalleryFlatUpdate();
         app.dispatchPremiumUpdate();
         app.dispatchCurrencyChange();
      }
      
      private function unlockInapp(param1:String) : void
      {
         var _loc5_:Number = Number(NaN);
         var _loc2_:Number = Number(NaN);
         _loc5_ = Number(NaN);
         var _loc4_:Object = this.getPaymentInfoById(param1);
         var _loc3_:Number = 0;
         if(_loc4_ != null)
         {
            _loc3_ = Number(_loc4_.price_real);
         }
         if(isSubscription(param1))
         {
            if(isPremiumSubscription(param1))
            {
               if(int(app.settingsModel.getSetting("sub_reward_received")) != 1)
               {
                  app.changeCurrency(_loc4_.quantity,true);
                  app.settingsModel.setSetting("sub_reward_received",1);
               }
            }
            startUpdate(unlockSubscriptionFinish,{},"getPaymentInfo",false,false);
         }
         else if(isPremium(param1))
         {
            app.settingsModel.setSetting("premium",1);
            app.settingsModel.setSetting("galleryflat",1);
            app.dispatchGalleryFlatUpdate();
            app.dispatchPremiumUpdate();
         }
         else if(isSpecial(param1))
         {
            app.settingsModel.setSetting("premium",1);
            app.settingsModel.setSetting("galleryflat",1);
            app.dispatchGalleryFlatUpdate();
            app.dispatchPremiumUpdate();
            app.changeCurrency(_loc4_.quantity,true);
         }
         else if(isFlat(param1))
         {
            app.settingsModel.setSetting("premium",1);
            app.settingsModel.setSetting("galleryflat",1);
            app.dispatchGalleryFlatUpdate();
            app.dispatchPremiumUpdate();
            app.settingsModel.setSetting("has_flatrate",1);
            app.changeCurrency(_loc4_.quantity,true);
         }
         else if(isHeartFlat(param1))
         {
            app.settingsModel.setSetting("heart_flatrate",1);
            app.dispatchLifesChange();
         }
         else if(isStarteroffer(param1))
         {
            app.settingsModel.setSetting("start_offer_bought",1);
            app.settingsModel.saveEvent({
               "kind":"purchase_specialoffer",
               "productId":param1,
               "revenue":_loc3_
            });
            _loc5_ = Number(app.settingsModel.getSetting("start_offer_amount_hearts"));
            if(_loc5_ > 0)
            {
               app.changeLifes(_loc5_);
            }
            _loc2_ = Number(app.settingsModel.getSetting("start_offer_amount"));
            if(_loc2_ > 0)
            {
               app.changeCurrency(_loc2_,true);
            }
            app.settingsModel.dispatchInappEventStop();
         }
         else if(param1 == String(app.settingsModel.getSetting("inapp_offer_identifier")))
         {
            app.settingsModel.setSetting("inapp_offer_bought",1);
            app.settingsModel.saveEvent({
               "kind":"purchase_specialoffer",
               "productId":param1,
               "revenue":_loc3_
            });
            _loc5_ = Number(app.settingsModel.getSetting("inapp_offer_amount_hearts"));
            if(_loc5_ > 0)
            {
               app.changeLifes(_loc5_);
            }
            app.settingsModel.dispatchInappEventStop();
         }
         else
         {
            if(_loc4_.quantity >= 999999)
            {
               app.settingsModel.setSetting("has_flatrate",1);
               app.settingsModel.setSetting("premium",1);
            }
            app.changeCurrency(_loc4_.quantity,true);
         }
         app.settingsModel.saveEvent({
            "kind":"purchase",
            "productId":param1,
            "revenue":_loc3_
         });
         dispatchEventWith("paymentWasFinished");
      }
      
      private function onSetupSuccess(param1:InAppBillingEvent) : void
      {
         app.log("InAppBilling. onSetupSuccess");
         startUpdate(fetchPaymentInfoFinish,{},"getPaymentInfo",false,false);
         InAppBilling.service.removeEventListener("inappbilling:setup:success",onSetupSuccess);
         InAppBilling.service.removeEventListener("inappbilling:setup:failure",onSetupFailure);
      }
      
      private function onSetupFailure(param1:InAppBillingEvent) : void
      {
         app.log("InAppBilling. onSetupFailure");
         InAppBilling.service.removeEventListener("inappbilling:setup:success",onSetupSuccess);
         InAppBilling.service.removeEventListener("inappbilling:setup:failure",onSetupFailure);
         paymentStarted = false;
         pay_hash = null;
         app.stopLoading();
      }
      
      public function startUpdate(param1:Function, param2:Object = null, param3:String = null, param4:Boolean = true, param5:Boolean = false) : void
      {
         if(param3 == null)
         {
            param3 = "getPaymentInfo";
         }
         con.sendRequest(param3,param2,param1,param4,param5,true);
      }
      
      public function onRequestFinished(param1:Object) : void
      {
         if(param1["success"] != true && param1["message"] != null && param1["message"] != "")
         {
            app.showPopup(param1["message"]);
         }
      }
      
      public function get payments() : Object
      {
         return _payments;
      }
      
      public function softDispose() : void
      {
         purchaseCB = null;
         infoCB = null;
         iapsCB = null;
         if(InAppBilling.isSupported)
         {
            this.removeEventListener("productsLoaded",startMakePurchase);
            InAppBilling.service.removeEventListener("inappbilling:setup:success",onSetupSuccess);
            InAppBilling.service.removeEventListener("inappbilling:setup:failure",onSetupFailure);
            InAppBilling.service.removeEventListener("purchase:failed",onPurchaseFail);
            InAppBilling.service.removeEventListener("purchases:updated",onPurchaseUpdated);
         }
      }
   }
}

