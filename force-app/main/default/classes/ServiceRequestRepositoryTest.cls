@IsTest
private class ServiceRequestRepositoryTest {

    private static Branch__c createBranch() {
        Branch__c branch = new Branch__c(
            Name = 'SOQL Test Branch',
            Branch_Code__c = 'SQL001',
            IFSC_Code__c = 'SOQL0000001',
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
        String requestType,
        String priority,
        String status
    ) {
        return new Service_Request__c(
            Request_Type__c = requestType,
            Description__c = 'SOQL repository test',
            Priority__c = priority,
            Status__c = status,
            Branch__c = branchId
        );
    }

    @IsTest
    static void testGetOpenRequests() {
        Branch__c branch = createBranch();

        insert new List<Service_Request__c>{
            createRequest(branch.Id, 'Other', 'Medium', 'New'),
            createRequest(branch.Id, 'Other', 'High', 'Resolved'),
            createRequest(branch.Id, 'Other', 'Low', 'In Progress')
        };

        Test.startTest();
        List<Service_Request__c> results =
            new ServiceRequestRepository().getOpenRequests(branch.Id);
        Test.stopTest();

        System.assertEquals(2, results.size());
    }

    @IsTest
    static void testGetByIdAndNullId() {
        Branch__c branch = createBranch();
        Service_Request__c request =
            createRequest(branch.Id, 'Other', 'Medium', 'New');
        insert request;

        ServiceRequestRepository repository =
            new ServiceRequestRepository();

        System.assertEquals(null, repository.getById(null));
        System.assertEquals(request.Id, repository.getById(request.Id).Id);
    }

    @IsTest
    static void testGetByIds() {
        Branch__c branch = createBranch();

        List<Service_Request__c> requests =
            new List<Service_Request__c>{
                createRequest(branch.Id, 'Other', 'Medium', 'New'),
                createRequest(branch.Id, 'Other', 'High', 'Assigned')
            };
        insert requests;

        Set<Id> requestIds = new Set<Id>{
            requests[0].Id, requests[1].Id
        };

        ServiceRequestRepository repository =
            new ServiceRequestRepository();

        System.assertEquals(2, repository.getByIds(requestIds).size());
        System.assertEquals(0, repository.getByIds(null).size());
        System.assertEquals(0, repository.getByIds(new Set<Id>()).size());
    }

    @IsTest
    static void testRelationshipQueries() {
        Branch__c branch = createBranch();

        Contact customer = new Contact(
            LastName = 'SOQL Customer'
        );
        insert customer;

        Service_Request__c request =
            createRequest(branch.Id, 'Other', 'Medium', 'New');
        request.Customer__c = customer.Id;
        insert request;

        Request_Update__c updateRecord = new Request_Update__c(
            Name = 'SOQL Test Update',
            Service_Request__c = request.Id,
            Update_Details__c = 'Initial customer update',
            Update_Date__c = Date.today(),
            Update_Type__c = 'Status Update'
        );
        insert updateRecord;

        Test.startTest();
        List<Service_Request__c> results =
            new ServiceRequestRepository().getRequestsWithRelationships(
                new Set<Id>{request.Id}
            );
        Test.stopTest();

        System.assertEquals(1, results.size());
        System.assertEquals(
            'SOQL Test Branch',
            results[0].Branch__r.Name
        );
        System.assertEquals(
            'SOQL Customer',
            results[0].Customer__r.Name
        );
        System.assertEquals(
            1,
            results[0].Request_Update_History__r.size()
        );
    }

    @IsTest
    static void testAggregateQueries() {
        Branch__c branch = createBranch();

        insert new List<Service_Request__c>{
            createRequest(branch.Id, 'Other', 'Medium', 'New'),
            createRequest(branch.Id, 'Other', 'Medium', 'New'),
            createRequest(branch.Id, 'Other', 'High', 'Assigned')
        };

        ServiceRequestRepository repository =
            new ServiceRequestRepository();

        Test.startTest();
        List<AggregateResult> statusResults =
            repository.getRequestCountsByStatus(branch.Id);

        List<AggregateResult> priorityResults =
            repository.getRequestCountsByPriority(branch.Id);
        Test.stopTest();

        System.assertEquals(2, statusResults.size());
        System.assertEquals(2, priorityResults.size());

        Integer totalByStatus = 0;
        for (AggregateResult result : statusResults) {
            totalByStatus += (Integer) result.get('total');
        }

        Integer totalByPriority = 0;
        for (AggregateResult result : priorityResults) {
            totalByPriority += (Integer) result.get('total');
        }

        System.assertEquals(3, totalByStatus);
        System.assertEquals(3, totalByPriority);

        System.assertEquals(
            0,
            repository.getRequestCountsByStatus(null).size()
        );
        System.assertEquals(
            0,
            repository.getRequestCountsByPriority(null).size()
        );
    }
}