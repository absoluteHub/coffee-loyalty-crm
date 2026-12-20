@IsTest
private class CoffeeOrderTriggerHandlerTest {

    @TestSetup
    static void makeData() {
        Coffee_Customer__c customer = TestDataFactoryCoffeeCustomer.createCoffeeCustomer('Sergey', '+380984364253');
        insert customer;

        Menu_Item__c menuItem = TestDataFactoryMenuItem.createMenuItem('Latte', 'Drink', 100);
        insert menuItem;

        Coffee_Order__c order = TestDataFactoryCoffeeOrder.createCoffeeOrder(customer.Id, 'New');
        order.Order_Date__c = Datetime.newInstance(2026, 11, 1, 10, 0, 0);
        insert order;

        insert TestDataFactoryOrderMenuItem.createOrderMenuItem(order.Id, menuItem.Id, 2);
    }

    @IsTest
    static void shouldAwardPointsAndUpdateStatisticsWhenOrderPaid() {
        Coffee_Order__c order = [SELECT Coffee_Customer__c FROM Coffee_Order__c LIMIT 1];

        Test.startTest();
        update new Coffee_Order__c(Id = order.Id, Status__c = 'Paid');
        Test.stopTest();

        Point_Transaction__c pointTransaction = [
            SELECT Points__c FROM Point_Transaction__c
            WHERE Coffee_Order__c = :order.Id AND Type__c = 'Earned'
        ];
        Coffee_Customer__c customer = [
            SELECT Points_Balance__c, Total_Spent__c, First_Purchase_Date__c, Last_Purchase_Date__c
            FROM Coffee_Customer__c WHERE Id = :order.Coffee_Customer__c
        ];

        Assert.areEqual(20, pointTransaction.Points__c, 'Order for 200 should give 20 points');
        Assert.areEqual(20, customer.Points_Balance__c, 'Customer balance should be 20');
        Assert.areEqual(200, customer.Total_Spent__c, 'Total spent should be 200');
        Assert.areEqual(Date.newInstance(2026, 11, 1), customer.First_Purchase_Date__c, 'First purchase date should be order date');
        Assert.areEqual(Date.newInstance(2026, 11, 1), customer.Last_Purchase_Date__c, 'Last purchase date should be order date');
    }

    @IsTest
    static void shouldNotAwardPointsWithoutCustomer() {
        Coffee_Order__c order = [SELECT Id FROM Coffee_Order__c LIMIT 1];

        Test.startTest();
        update new Coffee_Order__c(Id = order.Id, Coffee_Customer__c = null, Status__c = 'Paid');
        Test.stopTest();

        Assert.areEqual(0, [SELECT COUNT() FROM Point_Transaction__c], 'Walk-in order should not get points');
    }

    @IsTest
    static void shouldReversePointsWhenPaidOrderCancelled() {
        Coffee_Order__c order = [SELECT Coffee_Customer__c FROM Coffee_Order__c LIMIT 1];
        update new Coffee_Order__c(Id = order.Id, Status__c = 'Paid');

        Test.startTest();
        update new Coffee_Order__c(Id = order.Id, Status__c = 'Cancelled');
        Test.stopTest();

        Point_Transaction__c reversal = [
            SELECT Points__c FROM Point_Transaction__c
            WHERE Coffee_Order__c = :order.Id AND Type__c = 'Reversal'
        ];
        Coffee_Customer__c customer = [
            SELECT Points_Balance__c, Total_Spent__c, Last_Purchase_Date__c
            FROM Coffee_Customer__c WHERE Id = :order.Coffee_Customer__c
        ];

        Assert.areEqual(-20, reversal.Points__c, 'Reversal should take back 20 points');
        Assert.areEqual(0, customer.Points_Balance__c, 'Balance should be 0');
        Assert.areEqual(0, customer.Total_Spent__c, 'Total spent should be 0');
        Assert.isNull(customer.Last_Purchase_Date__c, 'Last purchase date should be cleared');
    }

    @IsTest
    static void shouldNotReversePointsWhenNewOrderCancelled() {
        Coffee_Order__c order = [SELECT Id FROM Coffee_Order__c LIMIT 1];

        Test.startTest();
        update new Coffee_Order__c(Id = order.Id, Status__c = 'Cancelled');
        Test.stopTest();

        Assert.areEqual(0, [SELECT COUNT() FROM Point_Transaction__c], 'Unpaid order has no points to reverse');
    }

    @IsTest
    static void shouldMoveLastPurchaseDateBackWhenLatestOrderCancelled() {
        Coffee_Order__c firstOrder = [SELECT Coffee_Customer__c FROM Coffee_Order__c LIMIT 1];
        Menu_Item__c menuItem = [SELECT Id FROM Menu_Item__c LIMIT 1];

        Coffee_Order__c secondOrder = TestDataFactoryCoffeeOrder.createCoffeeOrder(firstOrder.Coffee_Customer__c, 'New');
        secondOrder.Order_Date__c = Datetime.newInstance(2026, 12, 1, 10, 0, 0);
        insert secondOrder;
        insert TestDataFactoryOrderMenuItem.createOrderMenuItem(secondOrder.Id, menuItem.Id, 2);

        update new List<Coffee_Order__c>{
            new Coffee_Order__c(Id = firstOrder.Id, Status__c = 'Paid'),
            new Coffee_Order__c(Id = secondOrder.Id, Status__c = 'Paid')
        };

        Test.startTest();
        update new Coffee_Order__c(Id = secondOrder.Id, Status__c = 'Cancelled');
        Test.stopTest();

        Coffee_Customer__c customer = [
            SELECT Total_Spent__c, Last_Purchase_Date__c
            FROM Coffee_Customer__c WHERE Id = :firstOrder.Coffee_Customer__c
        ];
        Assert.areEqual(Date.newInstance(2026, 11, 1), customer.Last_Purchase_Date__c, 'Last purchase date should move back to first order');
        Assert.areEqual(200, customer.Total_Spent__c, 'Only first order should count');
    }

    @IsTest
    static void shouldAwardPointsForBulkPayment() {
        Coffee_Customer__c customer = [SELECT Id FROM Coffee_Customer__c LIMIT 1];
        Menu_Item__c menuItem = [SELECT Id FROM Menu_Item__c LIMIT 1];

        List<Coffee_Order__c> orderList = TestDataFactoryCoffeeOrder.createCoffeeOrderList(customer.Id, 'New', 200);
        for (Coffee_Order__c order : orderList) {
            order.Order_Date__c = Datetime.now();
        }
        insert orderList;

        List<Order_Menu_Item__c> orderMenuItemList = new List<Order_Menu_Item__c>();
        for (Coffee_Order__c order : orderList) {
            orderMenuItemList.add(TestDataFactoryOrderMenuItem.createOrderMenuItem(order.Id, menuItem.Id, 2));
            order.Status__c = 'Paid';
        }
        insert orderMenuItemList;

        Test.startTest();
        update orderList;
        Test.stopTest();

        customer = [SELECT Points_Balance__c, Total_Spent__c FROM Coffee_Customer__c WHERE Id = :customer.Id];
        Assert.areEqual(200, [SELECT COUNT() FROM Point_Transaction__c], 'Every paid order should get points');
        Assert.areEqual(4000, customer.Points_Balance__c, '200 orders by 20 points');
        Assert.areEqual(40000, customer.Total_Spent__c, '200 orders by 200');
    }
}