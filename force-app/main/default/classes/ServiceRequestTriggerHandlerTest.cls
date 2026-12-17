@IsTest
private class ServiceRequestTriggerHandlerTest {

    private static Branch__c createBranch() {
        Branch__c branch = new Branch__c(
            Name = 'Trigger Test Branch',
            Branch_Code__c = 'TRG001',
            IFSC_Code__c = 'TEST0000001',
            City__c = 'Visakhapatnam',
            State__c = 'Andhra Pradesh',
            Priority__c = 'Medium',
            Request_Type__c = 'Other'
        );

        insert branch;
        return branch;
    }

    private static Service_Request__c createRequest(
        Id branchId,
        String requestType
    ) {
        return new Service_Request__c(
            Request_Type__c = requestType,
            Description__c = 'Trigger test request',
            Priority__c = 'Medium',
            Status__c = 'New',
            Branch__c = branchId
        );
    }

    @IsTest
    static void testBeforeInsertRejectsMissingRequiredDueDate() {
        Branch__c branch = createBranch();

        Service_Request__c request =
            createRequest(branch.Id, 'Transaction Complaint');

        Test.startTest();
        Database.SaveResult result = Database.insert(request, false);
        Test.stopTest();

        System.assertEquals(false, result.isSuccess());
        System.assert(
            result.getErrors()[0].getMessage().contains('Due Date is required')
        );
    }

    @IsTest
    static void testBeforeInsertAllowsOtherRequest() {
        Branch__c branch = createBranch();

        Service_Request__c request =
            createRequest(branch.Id, 'Other');

        Test.startTest();
        insert request;
        Test.stopTest();

        System.assertNotEquals(null, request.Id);
    }

    @IsTest
    static void testBeforeUpdateRejectsMissingRequiredDueDate() {
        Branch__c branch = createBranch();

        Service_Request__c request =
            createRequest(branch.Id, 'Other');
        insert request;

        request.Request_Type__c = 'Transaction Complaint';

        Test.startTest();
        Database.SaveResult result = Database.update(request, false);
        Test.stopTest();

        System.assertEquals(false, result.isSuccess());
        System.assert(
            result.getErrors()[0].getMessage().contains('Due Date is required')
        );
    }

    @IsTest
    static void testBulkInsertOfTwoHundredValidRequests() {
        Branch__c branch = createBranch();

        List<Service_Request__c> requests =
            new List<Service_Request__c>();

        for (Integer i = 0; i < 200; i++) {
            requests.add(createRequest(branch.Id, 'Other'));
        }

        Test.startTest();
        insert requests;
        Test.stopTest();

        System.assertEquals(200, requests.size());

        Integer savedCount = [
            SELECT COUNT()
            FROM Service_Request__c
            WHERE Branch__c = :branch.Id
        ];

        System.assertEquals(200, savedCount);
    }

    @IsTest
    static void testMixedBulkInsertRejectsOnlyInvalidRecord() {
        Branch__c branch = createBranch();

        List<Service_Request__c> requests =
            new List<Service_Request__c>{
                createRequest(branch.Id, 'Other'),
                createRequest(branch.Id, 'Transaction Complaint'),
                createRequest(branch.Id, 'Account Update')
            };

        Test.startTest();
        Database.SaveResult[] results = Database.insert(requests, false);
        Test.stopTest();

        System.assertEquals(3, results.size());
        System.assertEquals(true, results[0].isSuccess());
        System.assertEquals(false, results[1].isSuccess());
        System.assertEquals(true, results[2].isSuccess());
    }
}
