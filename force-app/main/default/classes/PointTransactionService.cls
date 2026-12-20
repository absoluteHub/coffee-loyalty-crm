/**
 * Runs in system mode: point transactions are created only by automation,
 * users have read-only access to them.
 */
public without sharing class PointTransactionService {
    public static void awardPoints(List<Coffee_Order__c> orderList) {
        Loyalty_Setting__mdt loyaltySetting = Loyalty_Setting__mdt.getInstance('Default');
        if (loyaltySetting == null) {
            throw new IllegalArgumentException('Loyalty settings are not configured');
        }

        List<Point_Transaction__c> pointTransactionList = new List<Point_Transaction__c>();
        for (Coffee_Order__c order : orderList) {
            pointTransactionList.add(new Point_Transaction__c(
                Coffee_Customer__c = order.Coffee_Customer__c,
                Coffee_Order__c = order.Id,
                Type__c = 'Earned',
                Points__c = (order.Final_Price__c * loyaltySetting.Points_Percent__c / 100)
                    .setScale(0, System.RoundingMode.HALF_UP)
            ));
        }
        insert pointTransactionList;
    }

    public static void reversePoints(List<Coffee_Order__c> orderList) {
        Set<Id> orderIdSet = new Set<Id>();
        for (Coffee_Order__c order : orderList) {
            orderIdSet.add(order.Id);
        }

        List<Point_Transaction__c> reversalPointTransactionList = new List<Point_Transaction__c>();
        for (Point_Transaction__c pointTransaction : [
            SELECT Coffee_Customer__c, Coffee_Order__c, Points__c
              FROM Point_Transaction__c
             WHERE Coffee_Order__c IN :orderIdSet
               AND Type__c = 'Earned'
              WITH SYSTEM_MODE
        ]) {
            reversalPointTransactionList.add(new Point_Transaction__c(
                Coffee_Customer__c = pointTransaction.Coffee_Customer__c,
                Coffee_Order__c = pointTransaction.Coffee_Order__c,
                Type__c = 'Reversal',
                Points__c = -pointTransaction.Points__c
            ));
        }
        insert reversalPointTransactionList;
    }
}