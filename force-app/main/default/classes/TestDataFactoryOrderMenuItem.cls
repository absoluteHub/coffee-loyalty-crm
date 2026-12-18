@IsTest
public class TestDataFactoryOrderMenuItem {
    public static Order_Menu_Item__c createOrderMenuItem(Id orderId, Id menuItemId, Integer quantity) {
        return new Order_Menu_Item__c(Coffee_Order__c = orderId, Menu_Item__c = menuItemId, Quantity__c = quantity);
    }
    
    public static List<Order_Menu_Item__c> createOrderMenuItemList(Id orderId, Id menuItemId, Integer quantity, Integer count) {
        List<Order_Menu_Item__c> orderMenuItemList = new List<Order_Menu_Item__c>();
        for (Integer i = 0; i < count; i++) {
           orderMenuItemList.add(createOrderMenuItem(orderId, menuItemId, quantity));
        }
        return orderMenuItemList;
    }
}