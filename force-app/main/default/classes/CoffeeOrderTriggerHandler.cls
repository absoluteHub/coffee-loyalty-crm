public with sharing class CoffeeOrderTriggerHandler extends BaseTriggerHandler {
    protected override void afterUpdate() {
        List<Coffee_Order__c> orderNewList = (List<Coffee_Order__c>) Trigger.new;
        Map<Id, Coffee_Order__c> orderOldMap = (Map<Id, Coffee_Order__c>) Trigger.oldMap;
        
        List<Coffee_Order__c> newlyPaidOrderList = obtainNewlyPaidOrderList(orderNewList, orderOldMap);
        if (!newlyPaidOrderList.isEmpty()) {
            PointTransactionService.awardPoints(newlyPaidOrderList);
        }
        
        List<Coffee_Order__c> cancelledPaidOrderList = obtainCancelledPaidOrderList(orderNewList, orderOldMap);
        if (!cancelledPaidOrderList.isEmpty()) {
            PointTransactionService.reversePoints(cancelledPaidOrderList);
        }
        
        Set<Id> recalculateCustomerIdSet = collectCustomerId(newlyPaidOrderList, cancelledPaidOrderList);
        if (!recalculateCustomerIdSet.isEmpty()) {
            CoffeeCustomerService.recalculateCustomers(recalculateCustomerIdSet);
        }
    }
    
    private List<Coffee_Order__c> obtainNewlyPaidOrderList(List<Coffee_Order__c> orderNewList, Map<Id, Coffee_Order__c> orderOldMap) {
        List<Coffee_Order__c> orderList = new List<Coffee_Order__c>();
        
        for (Coffee_Order__c order : orderNewList) {
            Coffee_Order__c oldOrder = orderOldMap.get(order.Id);
            
            if (order.Status__c == 'Paid' && oldOrder.Status__c != 'Paid' && order.Coffee_Customer__c != null) {
                orderList.add(order);
            }
        }
        return orderList;
    }
    
    private List<Coffee_Order__c> obtainCancelledPaidOrderList(List<Coffee_Order__c> orderNewList, Map<Id, Coffee_Order__c> orderOldMap) {
        List<Coffee_Order__c> orderList = new List<Coffee_Order__c>();
        
        for (Coffee_Order__c order : orderNewList) {
            Coffee_Order__c oldOrder = orderOldMap.get(order.Id);
            
            if (order.Status__c == 'Cancelled' && oldOrder.Status__c == 'Paid' && order.Coffee_Customer__c != null) {
                orderList.add(order);
            }
        }
        return orderList;
    }
    
    private Set<Id> collectCustomerId(List<Coffee_Order__c> newlyPaidOrderList, List<Coffee_Order__c> cancelledPaidOrderList) {
        Set<Id> customerIdSet = new Set<Id>();
        
        for (Coffee_Order__c order : newlyPaidOrderList) {
            customerIdSet.add(order.Coffee_Customer__c);
        }
        
        for (Coffee_Order__c order : cancelledPaidOrderList) {
            customerIdSet.add(order.Coffee_Customer__c);
        }

        return customerIdSet;
    }
}