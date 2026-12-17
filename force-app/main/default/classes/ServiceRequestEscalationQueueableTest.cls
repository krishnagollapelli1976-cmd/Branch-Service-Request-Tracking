@IsTest
private class ServiceRequestEscalationQueueableTest {

    private static Branch__c createBranch() {

        Branch__c branch = new Branch__c(
            Name = 'Async Test Branch',
            Branch_Code__c = 'ASY001',
            IFSC_Code__c = 'ASYQ0000001',
            City__c = 'Visakhapatnam',
            State__c = 'Andhra Pradesh',
            Priority__c = 'Medium',
            Request_Type__c = 'Other'
        );

        insert branch;
        return branch;
    }

    private static void configureSettings(
        Boolean automationEnabled,
        Boolean escalationEnabled
    ) {
        Branch_Service_Settings__c settings =
            Branch_Service_Settings__c.getOrgDefaults();

        if (settings == null) {
            settings = new Branch_Service_Settings__c();
            settings.SetupOwnerId = UserInfo.getOrganizationId();
        }

        settings.Enable_Automation__c = automationEnabled;
        settings.Enable_Escalation__c = escalationEnabled;
        settings.Enable_Email_Notifications__c = false;

        if (settings.Id == null) {
            insert settings;
        } else {
            update settings;
        }
    }

    private static Service_Request__c createRequest(
        Id branchId,
        String requestType,
        String priority,
        String status,
        Date dueDate
    ) {
        return new Service_Request__c(
            Request_Type__c = requestType,
            Description__c = 'Asynchronous Apex test request',
            Priority__c = priority,
            Status__c = status,
            Due_Date__c = dueDate,
            Branch__c = branchId
        );
    }

    @IsTest
    static void testEligibleRequestEscalated() {

        configureSettings(true, true);

        Branch__c branch = createBranch();

        Service_Request__c request = createRequest(
            branch.Id,
            'Transaction Complaint',
            'Medium',
            'New',
            Date.today().addDays(-3)
        );

        insert request;

        Test.startTest();

        Id jobId = System.enqueueJob(
            new ServiceRequestEscalationQueueable(
                new Set<Id>{request.Id}
            )
        );

        Test.stopTest();

        Service_Request__c updatedRequest = [
            SELECT Priority__c
            FROM Service_Request__c
            WHERE Id = :request.Id
        ];

        System.assertEquals('High', updatedRequest.Priority__c);
        System.assertNotEquals(null, jobId);

        List<Request_Update__c> history = [
            SELECT Id, Update_Type__c, Update_Details__c
            FROM Request_Update__c
            WHERE Service_Request__c = :request.Id
        ];

        System.assertEquals(1, history.size());
        System.assertEquals('Escalation', history[0].Update_Type__c);
    }

    @IsTest
    static void testRequestNotYetEligible() {

        configureSettings(true, true);

        Branch__c branch = createBranch();

        Service_Request__c request = createRequest(
            branch.Id,
            'Transaction Complaint',
            'Medium',
            'New',
            Date.today()
        );

        insert request;

        Test.startTest();

        System.enqueueJob(
            new ServiceRequestEscalationQueueable(
                new Set<Id>{request.Id}
            )
        );

        Test.stopTest();

        Service_Request__c result = [
            SELECT Priority__c
            FROM Service_Request__c
            WHERE Id = :request.Id
        ];

        System.assertEquals('Medium', result.Priority__c);
    }

    @IsTest
    static void testAlreadyHighPrioritySkipped() {

        configureSettings(true, true);

        Branch__c branch = createBranch();

        Service_Request__c request = createRequest(
            branch.Id,
            'Transaction Complaint',
            'High',
            'New',
            Date.today().addDays(-5)
        );

        insert request;

        Test.startTest();

        System.enqueueJob(
            new ServiceRequestEscalationQueueable(
                new Set<Id>{request.Id}
            )
        );

        Test.stopTest();

        Integer historyCount = [
            SELECT COUNT()
            FROM Request_Update__c
            WHERE Service_Request__c = :request.Id
        ];

        System.assertEquals(0, historyCount);
    }

    @IsTest
    static void testResolvedRequestSkipped() {

        configureSettings(true, true);

        Branch__c branch = createBranch();

        Service_Request__c request = createRequest(
            branch.Id,
            'Transaction Complaint',
            'Medium',
            'Resolved',
            Date.today().addDays(-5)
        );

        request.Resolution_Notes__c = 'Issue resolved successfully.';
        insert request;

        Test.startTest();

        System.enqueueJob(
            new ServiceRequestEscalationQueueable(
                new Set<Id>{request.Id}
            )
        );

        Test.stopTest();

        Service_Request__c result = [
            SELECT Priority__c
            FROM Service_Request__c
            WHERE Id = :request.Id
        ];

        System.assertEquals('Medium', result.Priority__c);
    }

    @IsTest
    static void testEscalationDisabled() {

        configureSettings(true, false);

        Branch__c branch = createBranch();

        Service_Request__c request = createRequest(
            branch.Id,
            'Transaction Complaint',
            'Medium',
            'New',
            Date.today().addDays(-5)
        );

        insert request;

        Test.startTest();

        System.enqueueJob(
            new ServiceRequestEscalationQueueable(
                new Set<Id>{request.Id}
            )
        );

        Test.stopTest();

        Service_Request__c result = [
            SELECT Priority__c
            FROM Service_Request__c
            WHERE Id = :request.Id
        ];

        System.assertEquals('Medium', result.Priority__c);
    }

    @IsTest
    static void testEmptyAndNullRequestIds() {

        Test.startTest();

        System.enqueueJob(
            new ServiceRequestEscalationQueueable(null)
        );

        System.enqueueJob(
            new ServiceRequestEscalationQueueable(new Set<Id>())
        );

        Test.stopTest();

        System.assert(true);
    }

    @IsTest
    static void testBulkEscalation() {

        configureSettings(true, true);

        Branch__c branch = createBranch();

        List<Service_Request__c> requests =
            new List<Service_Request__c>();

        for (Integer i = 0; i < 10; i++) {
            requests.add(
                createRequest(
                    branch.Id,
                    'Transaction Complaint',
                    'Medium',
                    'New',
                    Date.today().addDays(-3)
                )
            );
        }

        insert requests;

        Set<Id> requestIds = new Set<Id>();

        for (Service_Request__c request : requests) {
            requestIds.add(request.Id);
        }

        Test.startTest();

        System.enqueueJob(
            new ServiceRequestEscalationQueueable(requestIds)
        );

        Test.stopTest();

        Integer escalatedCount = [
            SELECT COUNT()
            FROM Service_Request__c
            WHERE Id IN :requestIds
            AND Priority__c = 'High'
        ];

        Integer historyCount = [
            SELECT COUNT()
            FROM Request_Update__c
            WHERE Service_Request__c IN :requestIds
            AND Update_Type__c = 'Escalation'
        ];

        System.assertEquals(10, escalatedCount);
        System.assertEquals(10, historyCount);
    }
}