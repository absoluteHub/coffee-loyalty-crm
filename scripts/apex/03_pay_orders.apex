// Moves test orders from New to Paid, then cancels every 20th of them.
// Points and customer statistics are created by the order trigger.
// Run until the log shows "remaining: 0". Orders from the last 2 days stay New.

final Integer BATCH_SIZE = 250;
final Integer CANCEL_EVERY = 20;

List<Coffee_Order__c> orderList = [
    SELECT Id
      FROM Coffee_Order__c
     WHERE Status__c = 'New'
       AND Order_Date__c < LAST_N_DAYS:2
     ORDER BY Order_Date__c
     LIMIT :BATCH_SIZE
];

for (Coffee_Order__c order : orderList) {
    order.Status__c = 'Paid';
}
update orderList;

List<Coffee_Order__c> orderToCancelList = new List<Coffee_Order__c>();
for (Integer i = 0; i < orderList.size(); i += CANCEL_EVERY) {
    orderToCancelList.add(new Coffee_Order__c(Id = orderList[i].Id, Status__c = 'Cancelled'));
}
update orderToCancelList;

Integer remainingCount = [
    SELECT COUNT()
      FROM Coffee_Order__c
     WHERE Status__c = 'New'
       AND Order_Date__c < LAST_N_DAYS:2
];

System.debug('Paid: ' + orderList.size()
    + ', cancelled: ' + orderToCancelList.size()
    + ', remaining: ' + remainingCount);
