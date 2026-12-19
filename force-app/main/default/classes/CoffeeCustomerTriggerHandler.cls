public with sharing class CoffeeCustomerTriggerHandler extends BaseTriggerHandler {
    protected override void beforeInsert() {
        List<Coffee_Customer__c> customerList = (List<Coffee_Customer__c>) Trigger.new;
        CoffeeCustomerDomain.normalizePhoneFormat(customerList);
         CoffeeCustomerDomain.checkPhoneDuplicates(customerList);
    }
    
    protected override void beforeUpdate() {
        List<Coffee_Customer__c> phoneChangedCustomerList = obtainPhoneChangedCustomerList(
            (List<Coffee_Customer__c>) Trigger.new);
        
        CoffeeCustomerDomain.normalizePhoneFormat(phoneChangedCustomerList);
         CoffeeCustomerDomain.checkPhoneDuplicates(phoneChangedCustomerList);
    }
    
    
    private List<Coffee_Customer__c> obtainPhoneChangedCustomerList(List<Coffee_Customer__c> customerList) {
        List<Coffee_Customer__c> phoneChangedCustomerList = new List<Coffee_Customer__c>();
        Map<Id, Coffee_Customer__c> customerOldMap = (Map<Id, Coffee_Customer__c>) Trigger.oldMap;
        for (Coffee_Customer__c customer : customerList) {
            Coffee_Customer__c oldCustomer = customerOldMap.get(customer.Id);
            if (customer.Phone__c != oldCustomer.Phone__c) {
                phoneChangedCustomerList.add(customer);
            }
        }
        return phoneChangedCustomerList;
    }
}