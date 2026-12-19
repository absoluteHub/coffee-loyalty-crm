/**
 * SYSTEM_MODE and without sharing: the duplicate check must see phones of all customers, regardless of user access.
 */
public without sharing class CoffeeCustomerDomain {
    private static final String PHONE_PATTERN = '^\\+38\\d{10}$';
    
    public static void normalizePhoneFormat(List<Coffee_Customer__c> customerList) {
        for (Coffee_Customer__c customer : customerList) {
            if (customer.Phone__c != null) {
                String customerPhone =  customer.Phone__c.replaceAll('[^+\\d]', '');
                if (!Pattern.matches(PHONE_PATTERN, customerPhone)) {
                    customer.Phone__c.addError('Phone must be in the format +380XXXXXXXXX.');
                }
                customer.Phone__c = customerPhone;
            }
        }
    }
    
    public static void checkPhoneDuplicates(List<Coffee_Customer__c> customerList) {
        if (customerList.isEmpty()) {
            return;
        }
        
        Set<String> customerPhoneSet = new Set<String>();
        Set<Id> customerIdSet = new Set<Id>();
        
        for (Coffee_Customer__c customer : customerList) {
            if (customerPhoneSet.contains(customer.Phone__c)) {
                customer.Phone__c.addError('A customer with this phone already exists.');
            }
            customerPhoneSet.add(customer.Phone__c);
            customerIdSet.add(customer.Id);
        }
        
        Set<String> existingPhoneSet = new Set<String>();
        
        for (Coffee_Customer__c customer : [
            SELECT Phone__c FROM Coffee_Customer__c
            WHERE Phone__c IN :customerPhoneSet
            AND Id NOT IN :customerIdSet
            WITH SYSTEM_MODE
        ]) {
            existingPhoneSet.add(customer.Phone__c);
        }
        
        for (Coffee_Customer__c customer : customerList) {
            if (existingPhoneSet.contains(customer.Phone__c)) {
                customer.Phone__c.addError('A customer with this phone already exists.');
            }
        }
    }
}