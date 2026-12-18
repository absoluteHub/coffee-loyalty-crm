public with sharing class OrderMenuItemTriggerHandler extends BaseTriggerHandler {
    protected override void beforeInsert() {
        fillUnitPriceFromMenu((List<Order_Menu_Item__c>) Trigger.new);
    }
    
    protected override void beforeUpdate() {
        refillUnitPriceOnMenuItemChange((List<Order_Menu_Item__c>) Trigger.new,
        (Map<Id, Order_Menu_Item__c>) Trigger.oldMap);
    }
    
    private void fillUnitPriceFromMenu(List<Order_Menu_Item__c> orderMenuItemList) {
        Set<Id> menuItemIdSet = new Set<Id>();
        
        for (Order_Menu_Item__c orderMenuItem : orderMenuItemList) {
            menuItemIdSet.add(orderMenuItem.Menu_Item__c);
        }
        
        Map<Id, Menu_Item__c> menuItemMap = new Map<Id, Menu_Item__c>([
            SELECT Id, Price__c 
            FROM Menu_Item__c
            WHERE Id IN :menuItemIdSet
            WITH USER_MODE
        ]);
        
        for (Order_Menu_Item__c orderMenuItem : orderMenuItemList) {
            orderMenuItem.Unit_Price__c = menuItemMap.get(orderMenuItem.Menu_Item__c).Price__c;
        }
    }
    
    private void refillUnitPriceOnMenuItemChange(List<Order_Menu_Item__c> orderMenuItemList,
    Map<Id, Order_Menu_Item__c> oldOrderMenuItemMap) {
        List<Order_Menu_Item__c> changedOrderMenuItemList = new List<Order_Menu_Item__c>();
        
        for (Order_Menu_Item__c orderMenuItem : orderMenuItemList) {
            Order_Menu_Item__c oldOrderMenuItem = oldOrderMenuItemMap.get(orderMenuItem.Id);
            if (orderMenuItem.Menu_Item__c != oldOrderMenuItem.Menu_Item__c) {
                changedOrderMenuItemList.add(orderMenuItem);
            }
        }
        if (!changedOrderMenuItemList.isEmpty()) {
            fillUnitPriceFromMenu(changedOrderMenuItemList);
        }
    }
}