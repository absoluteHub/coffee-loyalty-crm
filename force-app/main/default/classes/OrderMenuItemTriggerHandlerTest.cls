@IsTest
private class OrderMenuItemTriggerHandlerTest {
    
    @TestSetup
    static void makeData() {
        Menu_Item__c menuItem = TestDataFactoryMenuItem.createMenuItem('Latte', 'Drink', 100);
        insert menuItem;
        Coffee_Order__c order = new Coffee_Order__c();
        insert order;
    }
    
    @IsTest
    static void shouldCopyMenuPriceOnInsert() {
        Menu_Item__c menuItem = [SELECT Id FROM Menu_Item__c LIMIT 1];
        Coffee_Order__c order = [SELECT Id FROM Coffee_Order__c LIMIT 1];
        Order_Menu_Item__c orderMenuItem = TestDataFactoryOrderMenuItem.createOrderMenuItem(order.Id, menuItem.Id, 2);
        
        Test.startTest();
        insert orderMenuItem;
        Test.stopTest();
        
        orderMenuItem = [SELECT Unit_Price__c FROM Order_Menu_Item__c WHERE Id = :orderMenuItem.Id];
        
        Assert.areEqual(100, orderMenuItem.Unit_Price__c, 'Unit price should be equal menu item price');
    }
    
    @IsTest
    static void shouldUpdatePriceWhenMenuItemChanged() {
        Menu_Item__c menuItem = [SELECT Id FROM Menu_Item__c LIMIT 1];
        Menu_Item__c changeMenuItem = TestDataFactoryMenuItem.createMenuItem('Cappuccino', 'Drink', 200);
        insert changeMenuItem;
        
        Coffee_Order__c order = [SELECT Id FROM Coffee_Order__c LIMIT 1];
        Order_Menu_Item__c orderMenuItem = TestDataFactoryOrderMenuItem.createOrderMenuItem(order.Id, menuItem.Id, 2);
        insert orderMenuItem;
        
        Test.startTest();
        update new Order_Menu_Item__c(Id = orderMenuItem.id, Menu_Item__c = changeMenuItem.Id);
        Test.stopTest();
        
        orderMenuItem = [SELECT Unit_Price__c FROM Order_Menu_Item__c WHERE Id = :orderMenuItem.Id];
        Assert.areEqual(200, orderMenuItem.Unit_Price__c, 'After change menu item the price should change too');
    }
    
    @IsTest
    static void shouldKeepPriceWhenOnlyQuantityChanged() {
        Menu_Item__c menuItem = [SELECT Id FROM Menu_Item__c LIMIT 1];
        Coffee_Order__c order = [SELECT Id FROM Coffee_Order__c LIMIT 1];
        Order_Menu_Item__c orderMenuItem = TestDataFactoryOrderMenuItem.createOrderMenuItem(order.Id, menuItem.Id, 2);
        insert orderMenuItem;
        
        menuItem.Price__c = 200;
        update menuItem;
        
        Test.startTest();
        update new Order_Menu_Item__c(Id = orderMenuItem.Id, Quantity__c = 5);
        Test.stopTest();
        
        orderMenuItem = [SELECT Unit_Price__c FROM Order_Menu_Item__c WHERE Id = :orderMenuItem.Id];
        Assert.areEqual(100, orderMenuItem.Unit_Price__c, 'If change not menu item the price should not change');
    }
    
    @IsTest
    static void shouldCopyMenuPriceForBulkInsert() {
        Menu_Item__c menuItem = [SELECT Id FROM Menu_Item__c LIMIT 1];
        Coffee_Order__c order = [SELECT Id FROM Coffee_Order__c LIMIT 1];
        List<Order_Menu_Item__c> orderMenuItemList = TestDataFactoryOrderMenuItem.createOrderMenuItemList(order.Id,
        menuItem.Id, 2, 200);
        
        Test.startTest();
        insert orderMenuItemList;
        Test.stopTest();
        
        orderMenuItemList = [SELECT Unit_Price__c FROM Order_Menu_Item__c];
        Assert.areEqual(200, orderMenuItemList.size(), 'All 200 lines should be inserted');
        
        for (Order_Menu_Item__c orderMenuItem : orderMenuItemList) {
            Assert.areEqual(100, orderMenuItem.Unit_Price__c, 'Each line should get the menu price');
        }
    }
}