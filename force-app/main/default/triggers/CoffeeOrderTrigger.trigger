trigger CoffeeOrderTrigger on Coffee_Order__c (after update) {
    new CoffeeOrderTriggerHandler().run();
}