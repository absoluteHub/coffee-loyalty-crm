trigger CoffeeCustomerTrigger on Coffee_Customer__c (before insert, before update) {
    new CoffeeCustomerTriggerHandler().run();
}