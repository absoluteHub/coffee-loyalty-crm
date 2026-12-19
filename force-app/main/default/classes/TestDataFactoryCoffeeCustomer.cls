@IsTest
public class TestDataFactoryCoffeeCustomer {
    private static final String PHONE_PREFIX = '+380500000';

    public static Coffee_Customer__c createCoffeeCustomer(String name, String phone) {
        return new Coffee_Customer__c(Name = name, Phone__c = phone);
    }
    
    public static List<Coffee_Customer__c> createCoffeeCustomerList(String name, Integer count) {
        List<Coffee_Customer__c> customerList = new List<Coffee_Customer__c>();
        for (Integer i = 0; i < count; i++) {
            customerList.add(createCoffeeCustomer(name, PHONE_PREFIX + String.valueOf(i).leftPad(3, '0')));
        }
        return customerList;
    }
}