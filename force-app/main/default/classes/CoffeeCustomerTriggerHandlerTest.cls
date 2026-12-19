@IsTest
private class CoffeeCustomerTriggerHandlerTest {
    private static final String FORMAT_ERROR = 'Phone must be in the format';
    private static final String DUPLICATE_ERROR = 'A customer with this phone already exists.';

    @IsTest
    static void shouldNormalizePhoneWithSpacesAndHyphens() {
        Coffee_Customer__c customer = TestDataFactoryCoffeeCustomer.createCoffeeCustomer('Andrey', '+38 034 133-23-42');

        Test.startTest();
        Database.SaveResult result = Database.insert(customer, false);
        Test.stopTest();

        Assert.isTrue(result.isSuccess(), 'Customer with valid phone should be saved');
        customer = [SELECT Phone__c FROM Coffee_Customer__c WHERE Id = :customer.Id];
        Assert.areEqual('+380341332342', customer.Phone__c, 'Phone should be saved without spaces and hyphens');
    }

    @IsTest
    static void shouldRejectInvalidPhoneFormat() {
        Coffee_Customer__c customer = TestDataFactoryCoffeeCustomer.createCoffeeCustomer('Andrey', '3803133232423');

        Test.startTest();
        Database.SaveResult result = Database.insert(customer, false);
        Test.stopTest();

        assertSaveFailed(result, FORMAT_ERROR);
    }

    @IsTest
    static void shouldRejectDuplicateOfExistingPhone() {
        insert TestDataFactoryCoffeeCustomer.createCoffeeCustomer('Andrey', '+380313323432');
        Coffee_Customer__c customerWithDuplicatePhone =
            TestDataFactoryCoffeeCustomer.createCoffeeCustomer('Sergey', '+380313323432');

        Test.startTest();
        Database.SaveResult result = Database.insert(customerWithDuplicatePhone, false);
        Test.stopTest();

        assertSaveFailed(result, DUPLICATE_ERROR);
    }

    @IsTest
    static void shouldRejectDuplicatePhoneInSameBatch() {
        List<Coffee_Customer__c> customerList = new List<Coffee_Customer__c>{
            TestDataFactoryCoffeeCustomer.createCoffeeCustomer('Andrey', '+380313323432'),
            TestDataFactoryCoffeeCustomer.createCoffeeCustomer('Sergey', '+380313323432')
        };

        Test.startTest();
        List<Database.SaveResult> resultList = Database.insert(customerList, false);
        Test.stopTest();

        Assert.isTrue(resultList[0].isSuccess(), 'First customer with this phone should be saved');
        assertSaveFailed(resultList[1], DUPLICATE_ERROR);
    }

    @IsTest
    static void shouldAllowUpdateWithoutPhoneChange() {
        Coffee_Customer__c customer = TestDataFactoryCoffeeCustomer.createCoffeeCustomer('Andrey', '+380313323432');
        insert customer;

        Test.startTest();
        Database.SaveResult result = Database.update(new Coffee_Customer__c(Id = customer.Id, Name = 'Sergey'), false);
        Test.stopTest();

        Assert.isTrue(result.isSuccess(), 'Customer should not be treated as a duplicate of himself');
    }

    @IsTest
    static void shouldRejectPhoneChangeToExistingPhone() {
        Coffee_Customer__c customer = TestDataFactoryCoffeeCustomer.createCoffeeCustomer('Andrey', '+380313323432');
        Coffee_Customer__c secondCustomer = TestDataFactoryCoffeeCustomer.createCoffeeCustomer('Sergey', '+380313545244');
        insert new List<Coffee_Customer__c>{ customer, secondCustomer };

        Test.startTest();
        Database.SaveResult result = Database.update(
            new Coffee_Customer__c(Id = customer.Id, Phone__c = secondCustomer.Phone__c), false
        );
        Test.stopTest();

        assertSaveFailed(result, DUPLICATE_ERROR);
    }

    @IsTest
    static void shouldInsertBulkCustomers() {
        List<Coffee_Customer__c> customerList = TestDataFactoryCoffeeCustomer.createCoffeeCustomerList('Sergey', 200);

        Test.startTest();
        insert customerList;
        Test.stopTest();

        Assert.areEqual(200, [SELECT COUNT() FROM Coffee_Customer__c], 'All 200 customers should be saved');
    }

    @IsTest
    static void shouldNotFailOnEmptyPhone() {
        Coffee_Customer__c customer = TestDataFactoryCoffeeCustomer.createCoffeeCustomer('Andrey', null);

        Test.startTest();
        Database.SaveResult result = Database.insert(customer, false);
        Test.stopTest();

        Assert.isFalse(result.isSuccess(), 'Customer without phone should not be saved');
        Assert.areEqual(
            StatusCode.REQUIRED_FIELD_MISSING,
            result.getErrors()[0].getStatusCode(),
            'Empty phone should give a required field error, not an exception in the trigger'
        );
    }

    private static void assertSaveFailed(Database.SaveResult result, String expectedMessage) {
        Assert.isFalse(result.isSuccess(), 'Record should not be saved');
        String actualMessage = result.getErrors()[0].getMessage();
        Assert.isTrue(actualMessage.contains(expectedMessage), 'Unexpected error: ' + actualMessage);
    }
}