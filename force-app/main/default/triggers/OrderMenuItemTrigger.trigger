trigger OrderMenuItemTrigger on Order_Menu_Item__c (before insert, before update) {
    new OrderMenuItemTriggerHandler().run();
}