/**
 * Runs in system mode: purchase statistics are calculated only by automation
 * and must include all paid orders, regardless of user access.
 */
public without sharing class CoffeeCustomerService {
    public static void recalculateCustomers(Set<Id> customerIdSet) {
        Map<Id, Coffee_Customer__c> customerToUpdateMap = new Map<Id, Coffee_Customer__c>();
        
        for (Id customerId : customerIdSet) {
            customerToUpdateMap.put(customerId, new Coffee_Customer__c(
                Id = customerId,
            First_Purchase_Date__c = null,
            Last_Purchase_Date__c = null,
            Total_Spent__c = 0));
        }
        
        List<AggregateResult> resultList = [
            SELECT Coffee_Customer__c, MIN(Order_Date__c) minDate, MAX(Order_Date__c) maxDate, SUM(Final_Price__c) totalSpent
            FROM Coffee_Order__c
            WHERE Coffee_Customer__c IN :customerIdSet
            AND Status__c = 'Paid'
            WITH SYSTEM_MODE
            GROUP BY Coffee_Customer__c
        ];
        
        for (AggregateResult result : resultList) {
            Datetime firstPurchaseDate = (Datetime) result.get('minDate');
            Datetime lastPurchaseDate = (Datetime) result.get('maxDate');
            Decimal totalSpent = (Decimal) result.get('totalSpent');
            Id customerId = (Id) result.get('Coffee_Customer__c');
            
            Coffee_Customer__c customer = customerToUpdateMap.get(customerId);
            customer.First_Purchase_Date__c = firstPurchaseDate.date();
            customer.Last_Purchase_Date__c = lastPurchaseDate.date();
            customer.Total_Spent__c = totalSpent;
        }
        update customerToUpdateMap.values();
    }
}