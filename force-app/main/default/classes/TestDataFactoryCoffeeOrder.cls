@IsTest
public class TestDataFactoryCoffeeOrder {
    public static Coffee_Order__c createCoffeeOrder(Id customerId, String status) {
        return new Coffee_Order__c(Coffee_Customer__c = customerId, Status__c = status);
    }
    
    public static List<Coffee_Order__c> createCoffeeOrderList(Id customerId, String status, Integer count) {
        List<Coffee_Order__c> orderList = new List<Coffee_Order__c>();
        
        for (Integer i = 0; i < count; i++) {
            orderList.add(createCoffeeOrder(customerId, status));
        }
        return orderList;
    }
}