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
   import com.distriqt.extension.inappbilling.events.ProductEvent;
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
      
      private var productsLoading:Boolean = false;
      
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
      
      private function reloadIapsFinished(data:Array) : void
      {
         iaps = data;
      }
      
      public function setup() : void
      {
         var serviceType:String = null;
         var service:BillingService = null;
         var success:Boolean = false;
         try
         {
            serviceType = app.config.os == "ios" ? "apple_inapp_purchase" : "google_play_inapp_billing";
            InAppBilling.service.addEventListener("inappbilling:setup:success",onSetupSuccess);
            InAppBilling.service.addEventListener("inappbilling:setup:failure",onSetupFailure);
            InAppBilling.service.addEventListener("purchase_failed",onPurchaseFail);
            InAppBilling.service.addEventListener("purchases_updated",onPurchaseUpdated);
            InAppBilling.service.addEventListener("restore_purchases_success",onRestoreSuccess);
            InAppBilling.service.addEventListener("restore_purchases_failed",onRestoreFailed);
            service = new BillingService(serviceType).setGooglePlayPublicKey("MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEA3PqJ0A74dWO9l/LZwFokp1DXrfRkmA/oyQZf/o2aSGs5giFzDgyJDt4rY0+2JnRXIQSI9+SeZmjBeyJW47lzLXGGA9i4TY3IQ6UJ/7B8x08Zy0CQ46ubByANgDlE79jEDKBAOH8Gxa9FDesLfdFRKaibqWMReRazPKw40PxdcBkeRgy5B+XEDAyNrDZgX5K63zJkm9D6WzjRk7h3dbLmJ0fPUsetHf4tEtXJD/gRTBNWMkZ1HGaENaayMj+fS1Me/Tt4v+inhC0TmcTHb8kbF4rLoAc7vYd03rWLGK3++q/LTcT/ofAL4QFd83D+QON+AEsKESbO+QEa4jDqe8j6fQIDAQAB");
            success = Boolean(InAppBilling.service.setup(service));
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
      
      public function init(data:Array) : void
      {
         iaps = data;
         dispatchEventWith("modelWasInitiated");
      }
      
      public function fetchPaymentInfo(cb:Function = null, showLoader:Boolean = false, showError:Boolean = false) : void
      {
         infoCB = cb;
         startUpdate(fetchPaymentInfoFinish,{},"getPaymentInfo",showLoader,showError);
      }
      
      private function fetchPaymentInfoFinish(data:Object) : void
      {
         var i:int = 0;
         app.stopLoading();
         if(data != null && data["con_error"] != null)
         {
            if(data["con_error"] == 1571)
            {
            }
            if(infoCB != null)
            {
               infoCB(false);
               infoCB = null;
            }
            return;
         }
         this.updateOffer(data["data"]["offer"]);
         _payments = data["data"]["payments"];
         this.setActiveSubscription(data["data"]["subscription"]);
         i = 0;
         while(i < _payments.length)
         {
            _payments[i]["price_real"] = _payments[i]["price"];
            _payments[i]["price"] = _payments[i]["description_price"];
            i++;
         }
         updatePrices();
         app.log("InAppBilling: payments: " + JSON.stringify(_payments));
         if(!this.productsLoaded && !this.productsLoading)
         {
            this.loadProducts();
         }
         if(infoCB != null)
         {
            infoCB(true);
            infoCB = null;
         }
      }
      
      public function startRestore(cb:Function = null) : void
      {
         this.purchases_restored = 0;
         this.restoreCB = cb;
         if(!InAppBilling.isSupported)
         {
            if(this.restoreCB != null)
            {
               this.restoreCB(false);
               this.restoreCB = null;
            }
            return;
         }
         InAppBilling.service.restorePurchases();
      }
      
      private function onRestoreSuccess(event:PurchaseEvent) : void
      {
         if(this.restoreCB != null)
         {
            this.restoreCB(this.purchases_restored != 0);
            this.restoreCB = null;
         }
      }
      
      private function onRestoreFailed(event:PurchaseEvent) : void
      {
         if(this.restoreCB != null)
         {
            this.restoreCB(false);
            this.restoreCB = null;
         }
      }
      
      private function updateOffer(offer:Object = null) : void
      {
         if(offer != null)
         {
            app.settingsModel.setSetting("payment_offer_start",offer["start"] * 1000);
            app.settingsModel.setSetting("payment_offer_time",offer["time"]);
            app.settingsModel.setSetting("payment_offer_amount",offer["amount"]);
         }
         else
         {
            app.settingsModel.setSetting("payment_offer_start",0);
            app.settingsModel.setSetting("payment_offer_time",0);
         }
      }
      
      private function getSubArray() : Array
      {
         var entries:Array = [];
         for each(var entry:Object in _payments)
         {
            if(entry.iap_type == "sub")
            {
               entries.push(entry.identifier);
            }
         }
         return entries;
      }
      
      private function getPaymentsArray() : Array
      {
         var entries:Array = [];
         for each(var entry:Object in _payments)
         {
            if(entry.iap_type != "sub")
            {
               entries.push(entry.identifier);
            }
         }
         if(entries.length == 0)
         {
            return [];
         }
         var inapp_offer:String = String(app.settingsModel.getSetting("inapp_offer_identifier"));
         if(inapp_offer != "" && inapp_offer != null && inapp_offer != "null")
         {
            entries.push(inapp_offer);
         }
         return entries;
      }
      
      private function setActiveSubscription(subscription:Object) : void
      {
         _activeSubscription = subscription;
      }
      
      public function isSubscriptionActive(flatrate:Boolean = false) : Boolean
      {
         if(_activeSubscription != null && _activeSubscription["is_active"])
         {
            if(flatrate && _activeSubscription.has_flatrate == false)
            {
               return false;
            }
            return true;
         }
         return false;
      }
      
      public function getPremiumSub() : Object
      {
         var i:int = 0;
         i = 0;
         while(i < iaps.length)
         {
            app.log("iap" + JSON.stringify(iaps[i]));
            if(iaps[i].iap_type == "sub" && iaps[i].flat == 0 && iaps[i].premium == 1)
            {
               return iaps[i];
            }
            i++;
         }
         return null;
      }
      
      public function getPremiumPayment() : Object
      {
         var i:int = 0;
         i = 0;
         while(i < iaps.length)
         {
            if(iaps[i].iap_type == "iap" && iaps[i].flat == 0 && iaps[i].premium == 1)
            {
               return iaps[i];
            }
            i++;
         }
         return null;
      }
      
      public function getFlatrateSub() : Object
      {
         var i:int = 0;
         i = 0;
         while(i < iaps.length)
         {
            if(iaps[i].iap_type == "sub" && iaps[i].flat == 1)
            {
               return iaps[i];
            }
            i++;
         }
         return null;
      }
      
      public function getFlatratePayment() : Object
      {
         var i:int = 0;
         i = 0;
         while(i < iaps.length)
         {
            if(iaps[i].iap_type == "iap" && iaps[i].flat == 1)
            {
               return iaps[i];
            }
            i++;
         }
         return null;
      }
      
      public function getSubscriptionPayment() : Object
      {
         var i:int = 0;
         i = 0;
         while(i < iaps.length)
         {
            if(iaps[i].iap_type == "sub")
            {
               return iaps[i];
            }
            i++;
         }
         return null;
      }
      
      private function updatePrices() : void
      {
         var i:int = 0;
         var stmts:Array = [];
         stmts.push("DELETE FROM iaps");
         for(i in _payments)
         {
            _payments[i]["price"] = _payments[i]["price"].replace("EUR","€");
            stmts.push("INSERT INTO iaps (name, identifier, price, price_real, subtitle, icon, sort, quantity, heart_iap, price_old, flat, gallery_flat, heart_flat, starteroffer, premium, special, iap_type) VALUES (\'" + _payments[i]["description"] + "\', \'" + _payments[i]["identifier"] + "\', \'" + _payments[i]["price"] + "\', \'" + _payments[i]["price_real"] + "\', \'" + _payments[i]["subtitle"] + "\', \'" + _payments[i]["icon"] + "\', " + _payments[i]["sort"] + ", " + _payments[i]["quantity"] + ", " + _payments[i]["heart_iap"] + ", \'" + _payments[i]["price_old"] + "\', " + _payments[i]["flat"] + ", " + _payments[i]["gallery_flat"] + ", " + _payments[i]["heart_flat"] + ", " + _payments[i]["starteroffer"] + ", " + _payments[i]["premium"] + ", " + _payments[i]["special"] + ", \'" + _payments[i]["iap_type"] + "\')");
         }
         if(stmts.length > 0)
         {
            app.db.transaction(stmts,updatePricesFinish);
         }
      }
      
      private function updatePricesFinish(success:Boolean = true) : void
      {
         reloadIaps();
         dispatchEventWith("paymentsWereUpdated");
      }
      
      public function getIaps(cb:Function) : void
      {
         iapsCB = cb;
         app.db.query("SELECT * FROM iaps WHERE heart_iap = 0 AND heart_flat = 0 AND starteroffer = 0 ORDER BY sort ASC, price ASC",getIapsFinish);
      }
      
      private function getIapsFinish(data:Array) : void
      {
         if(iapsCB != null)
         {
            iapsCB(data);
            iapsCB = null;
         }
      }
      
      public function getHeartFlatrate() : Object
      {
         var i:int = 0;
         i = 0;
         while(i < this.iaps.length)
         {
            if(iaps[i].heart_flat == 1)
            {
               return this.iaps[i];
            }
            i++;
         }
         return null;
      }
      
      public function getGalleryFlatrate() : Object
      {
         var i:int = 0;
         i = 0;
         while(i < this.iaps.length)
         {
            if(iaps[i].gallery_flat == 1)
            {
               return this.iaps[i];
            }
            i++;
         }
         return null;
      }
      
      public function getFlatrate() : Object
      {
         var i:int = 0;
         i = 0;
         while(i < this.iaps.length)
         {
            if(iaps[i].flat == 1 && iaps[i].iap_type != "sub")
            {
               return this.iaps[i];
            }
            i++;
         }
         return null;
      }
      
      public function getSpecialPayment() : Object
      {
         var i:int = 0;
         i = 0;
         while(i < this.iaps.length)
         {
            if(iaps[i].special == 1 && iaps[i].iap_type != "sub")
            {
               return this.iaps[i];
            }
            i++;
         }
         return null;
      }
      
      public function isHeartFlat(identifier:String) : Boolean
      {
         var i:int = 0;
         i = 0;
         while(i < iaps.length)
         {
            if(iaps[i].heart_flat == 1 && iaps[i].identifier == identifier)
            {
               return true;
            }
            i++;
         }
         return false;
      }
      
      public function isFlat(identifier:String) : Boolean
      {
         var i:int = 0;
         i = 0;
         while(i < iaps.length)
         {
            if(iaps[i].flat == 1 && iaps[i].identifier == identifier)
            {
               return true;
            }
            i++;
         }
         return true;
      }
      
      public function isPremium(identifier:String) : Boolean
      {
         var i:int = 0;
         i = 0;
         while(i < iaps.length)
         {
            if(iaps[i].premium == 1 && iaps[i].identifier == identifier)
            {
               return true;
            }
            i++;
         }
         return false;
      }
      
      public function isSubscription(identifier:String) : Boolean
      {
         var i:int = 0;
         i = 0;
         while(i < iaps.length)
         {
            if(iaps[i].iap_type == "sub" && iaps[i].identifier == identifier)
            {
               return true;
            }
            i++;
         }
         return false;
      }
      
      public function isPremiumSubscription(identifier:String) : Boolean
      {
         var i:int = 0;
         i = 0;
         while(i < iaps.length)
         {
            if(iaps[i].iap_type == "sub" && iaps[i].identifier == identifier && iaps[i].premium == 1 && iaps[i].flat == 0)
            {
               return true;
            }
            i++;
         }
         return false;
      }
      
      public function isSpecial(identifier:String) : Boolean
      {
         var i:int = 0;
         i = 0;
         while(i < iaps.length)
         {
            if(iaps[i].special == 1 && iaps[i].identifier == identifier)
            {
               return true;
            }
            i++;
         }
         return false;
      }
      
      public function isStarteroffer(identifier:String) : Boolean
      {
         var i:int = 0;
         i = 0;
         while(i < iaps.length)
         {
            if(iaps[i].starteroffer == 1 && iaps[i].identifier == identifier)
            {
               return true;
            }
            i++;
         }
         return false;
      }
      
      public function isGalleryFlat(identifier:String) : Boolean
      {
         var i:int = 0;
         i = 0;
         while(i < iaps.length)
         {
            if(iaps[i].gallery_flat == 1 && iaps[i].identifier == identifier)
            {
               return true;
            }
            i++;
         }
         return false;
      }
      
      private function loadProducts() : void
      {
         app.log("InAppBilling: loadProducts");
         var productsArr:Array = getPaymentsArray();
         var subArr:Array = getSubArray();
         app.log("InAppBilling: loadProducts. productsArr " + JSON.stringify(productsArr));
         app.log("InAppBilling: loadProducts. subArr " + JSON.stringify(subArr));
         if(productsArr.length == 0)
         {
            app.log("InAppBilling: loadProducts. Skip#1");
            return;
         }
         this.isReady = true;
         InAppBilling.service.addEventListener("products_loaded",onLoadedProducts);
         InAppBilling.service.addEventListener("products_failed",onProductsLoadFail);
         InAppBilling.service.addEventListener("product_invalid",onProductInvalid);
         app.log("InAppBilling: loadProducts. getProducts!");
         this.productsLoading = true;
         if(!InAppBilling.service.getProducts(productsArr,subArr))
         {
            app.log("InAppBilling: loadProducts. getProducts lieferte false");
            this.productsLoading = false;
            InAppBilling.service.removeEventListener("products_loaded",onLoadedProducts);
            InAppBilling.service.removeEventListener("products_failed",onProductsLoadFail);
            InAppBilling.service.removeEventListener("product_invalid",onProductInvalid);
         }
      }
      
      public function getPaymentInfoById(id:String) : Object
      {
         var i:int = 0;
         var obj:Object = null;
         if(id == String(app.settingsModel.getSetting("inapp_offer_identifier")))
         {
            obj = {
               "identifier":String(app.settingsModel.getSetting("inapp_offer_identifier")),
               "price_real":Number(app.settingsModel.getSetting("inapp_offer_price")),
               "quantity":Number(app.settingsModel.getSetting("inapp_offer_amount"))
            };
         }
         else if(isStarteroffer(id))
         {
            obj = {
               "identifier":id,
               "price_real":Number(app.settingsModel.getSetting("start_offer_price_real")),
               "quantity":Number(app.settingsModel.getSetting("start_offer_amount"))
            };
         }
         if(obj != null)
         {
            return obj;
         }
         for(i in _payments)
         {
            if(_payments[i].identifier == id)
            {
               return _payments[i];
            }
         }
         return null;
      }
      
      public function initPurchase(productId:String, cb:Function = null) : void
      {
         paymentStarted = true;
         purchaseCB = cb;
         if(!InAppBilling.isSupported)
         {
            paymentStarted = false;
            pay_hash = null;
            app.showPopup(app.langModel.getLang("inapp_notavailable"));
         }
         else
         {
            app.startLoading();
            this.productId = productId;
            startUpdate(buyProduct,{"productId":productId},"startPurchase");
         }
      }
      
      public function buyProduct(data:Object) : void
      {
         app.log("InAppBilling: buyProduct. [productsLoaded: " + productsLoaded + "] data: " + JSON.stringify(data));
         if(data["success"] == true)
         {
            pay_hash = data["data"]["pay_hash"];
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
            if(data["message"] != null && data["message"] != "")
            {
               app.showPopup(data["message"]);
            }
         }
      }
      
      private function startMakePurchase(evt:Event = null) : void
      {
         var offerRequest:SubscriptionOfferRequest = null;
         this.removeEventListener("productsLoaded",startMakePurchase);
         if(evt != null && evt.data != null && evt.data.success == false)
         {
            app.stopLoading();
            paymentStarted = false;
            pay_hash = null;
            app.showPopup(app.langModel.getLang("con_error_1571"));
            return;
         }
         app.log("InAppBilling: startMakePurchase. productId: " + productId);
         var purchaseRequest:PurchaseRequest = new PurchaseRequest();
         purchaseRequest.productId = productId;
         purchaseRequest.quantity = 1;
         purchaseRequest.applicationUsername = String(app.settingsModel.getSetting("app_id"));
         var offer:SubscriptionOffer = getSubscriptionOffer(productId);
         if(offer != null)
         {
            app.log("InAppBilling: startMakePurchase. SubscriptionOffer: " + JSON.stringify(offer));
            offerRequest = new SubscriptionOfferRequest().setSubscriptionOffer(offer);
            purchaseRequest.setSubscriptionOfferRequest(offerRequest);
         }
         app.stopLoading();
         if(!InAppBilling.service.makePurchase(purchaseRequest))
         {
            app.log("InAppBilling: startMakePurchase. makePurchase lieferte false");
            startUpdate(onRequestFinished,{
               "pay_status":"make_purchase_rejected",
               "pay_hash":pay_hash,
               "payload":null
            },"setPurchaseStatus");
            paymentStarted = false;
            pay_hash = null;
            app.showPopup(app.langModel.getLang("inapp_failed_524"));
            if(purchaseCB != null)
            {
               purchaseCB(false);
               purchaseCB = null;
            }
         }
      }
      
      private function setSubscriptionOffer(productId:String, offer:SubscriptionOffer) : void
      {
         app.log("InAppBilling: setSubscriptionOffer. productId: " + productId);
         if(_subOffers[productId] == null)
         {
            _subOffers[productId] = [];
         }
         _subOffers[productId].push(offer);
      }
      
      private function getSubscriptionOffer(productId:String) : SubscriptionOffer
      {
         app.log("InAppBilling: getSubscriptionOffer. productId: " + productId);
         if(_subOffers[productId] != null && _subOffers[productId].length > 0)
         {
            return _subOffers[productId][0];
         }
         return null;
      }
      
      private function setPriceString(productId:String, priceString:String) : void
      {
         prices[productId] = priceString;
      }
      
      private function onLoadedProducts(event:ProductEvent) : void
      {
         var product:Product;
         var offer:SubscriptionOffer;
         var phase:SubscriptionPhase;
         app.log("InAppBilling: onLoadedProducts");
         InAppBilling.service.removeEventListener("products_loaded",onLoadedProducts);
         InAppBilling.service.removeEventListener("products_failed",onProductsLoadFail);
         InAppBilling.service.removeEventListener("product_invalid",onProductInvalid);
         this.productsLoading = false;
         try
         {
            for each(product in event.products)
            {
               app.log("InAppBilling: onLoadedProducts: " + product.id);
               if(product.subscriptionOffers != null && product.subscriptionOffers.length > 0)
               {
                  for each(offer in product.subscriptionOffers)
                  {
                     app.log("InAppBilling: OFFER: " + offer.id + "[" + JSON.stringify(offer.tags) + "]");
                     for each(phase in offer.pricingPhases)
                     {
                        app.log("\t PHASE: " + phase.priceString + " - " + phase.numberOfPeriods + "/" + phase.recurrenceMode + " @ [" + phase.subscriptionPeriod.numberOfUnits + " " + phase.subscriptionPeriod.unit + "]");
                        if(phase.currencyCode != "EUR")
                        {
                           setPriceString(product.id,phase.priceString);
                        }
                        else
                        {
                           setPriceString(product.id,phase.price + " €");
                        }
                     }
                     setSubscriptionOffer(product.id,offer);
                  }
               }
               else
               {
                  app.log("product.priceString " + product.priceString);
                  app.log("product.currencyCode " + product.currencyCode);
                  app.log("product.currencySymbol " + product.currencySymbol);
                  if(product.currencyCode != "EUR")
                  {
                     setPriceString(product.id,product.priceString);
                  }
                  else
                  {
                     setPriceString(product.id,product.price + " €");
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
      
      private function onProductsLoadFail(event:ProductEvent) : void
      {
         app.log("InAppBilling: onProductsLoadFail " + event.errorCode + ": " + event.message);
         InAppBilling.service.removeEventListener("products_loaded",onLoadedProducts);
         InAppBilling.service.removeEventListener("products_failed",onProductsLoadFail);
         InAppBilling.service.removeEventListener("product_invalid",onProductInvalid);
         this.productsLoading = false;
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
               "payload":event.products
            },"setPurchaseStatus");
            if(purchaseCB != null)
            {
               purchaseCB(false);
               purchaseCB = null;
            }
         }
      }
      
      private function onProductInvalid(event:ProductEvent) : void
      {
         app.log("InAppBilling: onProductInvalid " + event.errorCode + ": " + event.message);
         InAppBilling.service.removeEventListener("products_loaded",onLoadedProducts);
         InAppBilling.service.removeEventListener("products_failed",onProductsLoadFail);
         InAppBilling.service.removeEventListener("product_invalid",onProductInvalid);
         this.productsLoading = false;
         this.productsLoaded = false;
         if(this.paymentStarted)
         {
            this.removeEventListener("productsLoaded",startMakePurchase);
            app.showPopup(app.langModel.getLang("inapp_productinvalid"));
            startUpdate(onRequestFinished,{
               "pay_status":"ProductInvalid",
               "pay_hash":pay_hash,
               "payload":event.products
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
            InAppBilling.service.addEventListener("get_purchases_complete",getPurchasesCompleteHandler);
            InAppBilling.service.addEventListener("get_purchases_failed",getPurchasesFailedHandler);
            InAppBilling.service.getPurchases();
         }
      }
      
      private function getPurchasesCompleteHandler(event:PurchaseEvent) : void
      {
         InAppBilling.service.removeEventListener("get_purchases_complete",getPurchasesCompleteHandler);
         InAppBilling.service.removeEventListener("get_purchases_failed",getPurchasesFailedHandler);
         var subscriptionPayment:Object = getSubscriptionPayment();
         for each(var purchase:Purchase in event.data)
         {
            if(purchase.transactionState == "transaction:purchased")
            {
               if(app.config.os == "android" && (subscriptionPayment == null || purchase.productId != subscriptionPayment.identifier))
               {
                  startConsume(purchase,0);
               }
            }
         }
      }
      
      private function getPurchasesFailedHandler(event:PurchaseEvent) : void
      {
         InAppBilling.service.removeEventListener("get_purchases_complete",getPurchasesCompleteHandler);
         InAppBilling.service.removeEventListener("get_purchases_failed",getPurchasesFailedHandler);
      }
      
      private function onPurchaseFail(event:PurchaseEvent) : void
      {
         app.log("InAppBilling: purchase failed [" + app.config.os + "] [" + event.errorCode + "] :: " + event.message);
         app.log("InAppBilling: purchase failed data: " + JSON.stringify(event.data));
         var purchase:Purchase = null;
         if(event.data != null && event.data[0] != null)
         {
            purchase = Purchase(event.data[0]);
            if(app.config.os != "android")
            {
               InAppBilling.service.finishPurchase(purchase);
            }
         }
         switch(event.errorCode)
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
            "pay_status":event.errorCode + "_" + event.message,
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
      
      private function onPurchaseUpdated(event:PurchaseEvent) : void
      {
         var pendingPurchases:Array = [];
         for each(var purchase:Purchase in event.data)
         {
            pendingPurchases.push(purchase);
         }
         processPendingPurchases(pendingPurchases);
      }
      
      private function getPendingPurchases() : void
      {
         var pendingPurchases:Array = InAppBilling.service.getPendingPurchases();
         processPendingPurchases(pendingPurchases);
      }
      
      private function processPendingPurchases(pendingPurchases:Array) : void
      {
         var subscriptionPayment:Object = null;
         var restoredProductId:String = null;
         var restoreSuccess:Boolean = false;
         if(pendingPurchases.length == 0)
         {
            if(paymentStarted)
            {
               paymentStarted = false;
               pay_hash = null;
               app.stopLoading();
            }
            return;
         }
         app.startLoading();
         for each(var purchase:Purchase in pendingPurchases)
         {
            switch(purchase.transactionState)
            {
               case "transaction:purchasing":
               case "transaction:deferred":
                  break;
               case "transaction:purchased":
                  this.onPurchaseSuccess(purchase);
                  break;
               case "transaction:refunded":
                  break;
               case "transaction:removed":
                  break;
               case "transaction:unknown":
               case "transaction:failed":
               case "transaction:cancelled":
               case "transaction:notallowed":
                  subscriptionPayment = getSubscriptionPayment();
                  if(app.config.os != "android" || subscriptionPayment != null && purchase.productId == subscriptionPayment.identifier)
                  {
                     InAppBilling.service.finishPurchase(purchase);
                  }
                  else
                  {
                     startConsume(purchase,0);
                  }
                  startUpdate(onRequestFinished,{
                     "pay_status":purchase.transactionState,
                     "pay_hash":pay_hash,
                     "payload":purchase
                  },"setPurchaseStatus");
                  paymentStarted = false;
                  pay_hash = null;
                  app.stopLoading();
                  break;
               case "transaction:restored":
                  restoredProductId = Purchase(purchase).productId;
                  restoreSuccess = false;
                  if(restoreSuccess)
                  {
                     app.settingsModel.saveEvent({
                        "kind":"restore",
                        "productId":restoredProductId
                     });
                  }
                  subscriptionPayment = getSubscriptionPayment();
                  if(app.config.os != "android" || subscriptionPayment != null && purchase.productId == subscriptionPayment.identifier)
                  {
                     InAppBilling.service.finishPurchase(purchase);
                  }
                  else
                  {
                     startConsume(purchase,0);
                  }
                  ++this.purchases_restored;
            }
         }
      }
      
      private function onPurchaseSuccess(purchase:Purchase) : void
      {
         var subscriptionPayment:Object = getSubscriptionPayment();
         if(app.config.os != "android" || subscriptionPayment != null && purchase.productId == subscriptionPayment.identifier)
         {
            InAppBilling.service.finishPurchase(purchase);
         }
         else
         {
            startConsume(purchase,0);
         }
         if(!paymentStarted)
         {
            app.log("InAppBilling: Kauf ausserhalb eines Flows bestaetigt: " + purchase.productId);
            startUpdate(onRequestFinished,{
               "pay_status":"purchase_outside_flow",
               "pay_hash":null,
               "productId":purchase.productId,
               "payload":purchase
            },"setPurchaseStatus");
            return;
         }
         if(app.config.os == "ios")
         {
            startUpdate(onPurchaseSuccessFinish,{
               "receipt":purchase.transactionReceipt,
               "pay_hash":pay_hash,
               "productId":purchase.productId,
               "payload":purchase,
               "is_restoration":false
            },"saveReceipt");
         }
         else
         {
            startUpdate(onPurchaseSuccessFinish,{
               "receipt":purchase,
               "pay_hash":pay_hash,
               "productId":purchase.productId,
               "payload":purchase,
               "is_restoration":false
            },"saveReceipt");
         }
      }
      
      private function startConsume(purchase:Purchase, delay:int = 2000) : void
      {
         (function(purch:Purchase):void
         {
            setTimeout(function():void
            {
               InAppBilling.service.addEventListener("consume_success",onConsumeSucess,false,0,true);
               InAppBilling.service.addEventListener("consume_failed",onConsumeFail,false,0,true);
               InAppBilling.service.consumePurchase(purch);
            },delay);
         })(purchase);
      }
      
      private function onPurchaseSuccessFinish(data:Object) : void
      {
         if(!paymentStarted)
         {
            return;
         }
         paymentStarted = false;
         pay_hash = null;
         app.stopLoading();
         if(data != null && (data["con_error"] != null || data["success"] == true))
         {
            unlockInapp(this.productId);
         }
         else if(data["message"] != null && data["message"] != "")
         {
            app.showPopup(data["message"]);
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
      
      private function onConsumeSucess(event:PurchaseEvent) : void
      {
         app.log("InAppBilling. onConsumeSucess");
         InAppBilling.service.removeEventListener("consume_success",onConsumeSucess);
         InAppBilling.service.removeEventListener("consume_failed",onConsumeFail);
      }
      
      private function onConsumeFail(event:PurchaseEvent) : void
      {
         app.log("InAppBilling. onConsumeFail");
         InAppBilling.service.removeEventListener("consume_success",onConsumeSucess);
         InAppBilling.service.removeEventListener("consume_failed",onConsumeFail);
         startUpdate(onRequestFinished,{
            "pay_status":"consume_failed",
            "pay_hash":pay_hash,
            "payload":event
         },"setPurchaseStatus");
         setTimeout(getPendingPurchases,3000);
      }
      
      private function unlockSubscriptionFinish(data:Object = null) : void
      {
         fetchPaymentInfoFinish(data);
         app.dispatchGalleryFlatUpdate();
         app.dispatchPremiumUpdate();
         app.dispatchCurrencyChange();
      }
      
      private function unlockInapp(productId:String) : void
      {
         var amount_hearts:Number = Number(NaN);
         var amount_bics:Number = Number(NaN);
         amount_hearts = Number(NaN);
         var iap:Object = this.getPaymentInfoById(productId);
         var price:Number = 0;
         if(iap != null)
         {
            price = Number(iap.price_real);
         }
         if(isSubscription(productId))
         {
            if(isPremiumSubscription(productId))
            {
               if(int(app.settingsModel.getSetting("sub_reward_received")) != 1)
               {
                  app.changeCurrency(iap.quantity,true);
                  app.settingsModel.setSetting("sub_reward_received",1);
               }
            }
            startUpdate(unlockSubscriptionFinish,{},"getPaymentInfo",false,false);
         }
         else if(isPremium(productId))
         {
            app.settingsModel.setSetting("premium",1);
            app.settingsModel.setSetting("galleryflat",1);
            app.dispatchGalleryFlatUpdate();
            app.dispatchPremiumUpdate();
         }
         else if(isSpecial(productId))
         {
            app.settingsModel.setSetting("premium",1);
            app.settingsModel.setSetting("galleryflat",1);
            app.dispatchGalleryFlatUpdate();
            app.dispatchPremiumUpdate();
            app.changeCurrency(iap.quantity,true);
         }
         else if(isFlat(productId))
         {
            app.settingsModel.setSetting("premium",1);
            app.settingsModel.setSetting("galleryflat",1);
            app.dispatchGalleryFlatUpdate();
            app.dispatchPremiumUpdate();
            app.settingsModel.setSetting("has_flatrate",1);
            app.changeCurrency(iap.quantity,true);
         }
         else if(isHeartFlat(productId))
         {
            app.settingsModel.setSetting("heart_flatrate",1);
            app.dispatchLifesChange();
         }
         else if(isStarteroffer(productId))
         {
            app.settingsModel.setSetting("start_offer_bought",1);
            app.settingsModel.saveEvent({
               "kind":"purchase_specialoffer",
               "productId":productId,
               "revenue":price
            });
            amount_hearts = Number(app.settingsModel.getSetting("start_offer_amount_hearts"));
            if(amount_hearts > 0)
            {
               app.changeLifes(amount_hearts);
            }
            amount_bics = Number(app.settingsModel.getSetting("start_offer_amount"));
            if(amount_bics > 0)
            {
               app.changeCurrency(amount_bics,true);
            }
            app.settingsModel.dispatchInappEventStop();
         }
         else if(productId == String(app.settingsModel.getSetting("inapp_offer_identifier")))
         {
            app.settingsModel.setSetting("inapp_offer_bought",1);
            app.settingsModel.saveEvent({
               "kind":"purchase_specialoffer",
               "productId":productId,
               "revenue":price
            });
            amount_hearts = Number(app.settingsModel.getSetting("inapp_offer_amount_hearts"));
            if(amount_hearts > 0)
            {
               app.changeLifes(amount_hearts);
            }
            app.settingsModel.dispatchInappEventStop();
         }
         else
         {
            if(iap.quantity >= 999999)
            {
               app.settingsModel.setSetting("has_flatrate",1);
               app.settingsModel.setSetting("premium",1);
            }
            app.changeCurrency(iap.quantity,true);
         }
         app.settingsModel.saveEvent({
            "kind":"purchase",
            "productId":productId,
            "revenue":price
         });
         dispatchEventWith("paymentWasFinished");
      }
      
      private function onSetupSuccess(event:InAppBillingEvent) : void
      {
         app.log("InAppBilling. onSetupSuccess");
         startUpdate(fetchPaymentInfoFinish,{},"getPaymentInfo",false,false);
         InAppBilling.service.removeEventListener("inappbilling:setup:success",onSetupSuccess);
         InAppBilling.service.removeEventListener("inappbilling:setup:failure",onSetupFailure);
      }
      
      private function onSetupFailure(event:InAppBillingEvent) : void
      {
         app.log("InAppBilling. onSetupFailure");
         InAppBilling.service.removeEventListener("inappbilling:setup:success",onSetupSuccess);
         InAppBilling.service.removeEventListener("inappbilling:setup:failure",onSetupFailure);
         paymentStarted = false;
         pay_hash = null;
         app.stopLoading();
      }
      
      public function startUpdate(callback:Function, data:Object = null, url:String = null, showLoader:Boolean = true, showError:Boolean = false) : void
      {
         if(url == null)
         {
            url = "getPaymentInfo";
         }
         con.sendRequest(url,data,callback,showLoader,showError,true);
      }
      
      public function onRequestFinished(data:Object) : void
      {
         if(data["success"] != true && data["message"] != null && data["message"] != "")
         {
            app.showPopup(data["message"]);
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
            InAppBilling.service.removeEventListener("purchase_failed",onPurchaseFail);
            InAppBilling.service.removeEventListener("purchases_updated",onPurchaseUpdated);
         }
      }
   }
}

