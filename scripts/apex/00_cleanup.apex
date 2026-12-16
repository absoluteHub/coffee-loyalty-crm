// Deletes all test data. Run until every count in the log is 0.
// Order matters: point transactions, then orders with lines, then customers and menu.

delete [SELECT Id FROM Point_Transaction__c LIMIT 3000];

List<Coffee_Order__c> orderList = [SELECT Id FROM Coffee_Order__c LIMIT 1000];
delete [SELECT Id FROM Order_Menu_Item__c WHERE Coffee_Order__c IN :orderList];
delete orderList;

Integer remainingTransactionCount = [SELECT COUNT() FROM Point_Transaction__c];
Integer remainingOrderCount = [SELECT COUNT() FROM Coffee_Order__c];

if (remainingTransactionCount == 0 && remainingOrderCount == 0) {
    delete [SELECT Id FROM Coffee_Customer__c];
    delete [SELECT Id FROM Menu_Item__c];
}

System.debug('Remaining transactions: ' + remainingTransactionCount
    + ', orders: ' + remainingOrderCount
    + ', customers: ' + [SELECT COUNT() FROM Coffee_Customer__c]
    + ', menu items: ' + [SELECT COUNT() FROM Menu_Item__c]);
