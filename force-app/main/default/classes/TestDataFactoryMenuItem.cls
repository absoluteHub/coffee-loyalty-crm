@IsTest
public class TestDataFactoryMenuItem {
    public static Menu_Item__c createMenuItem(String name, String type, Decimal price) {
        return new Menu_Item__c(Name = name, Type__c = type, Price__c = price);
    }
    
    public static List<Menu_Item__c> createMenuItemList(String name, String type, Decimal price, Integer count) {
        List<Menu_Item__c> menuItemList = new List<Menu_Item__c>();
        for (Integer i = 0; i < count; i++) {
           menuItemList.add(createMenuItem(name, type, price));
        }
        return menuItemList;
    }
}