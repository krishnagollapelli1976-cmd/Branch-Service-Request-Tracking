@IsTest
private class ServiceRequestDashboardControllerTest {

    private static Branch__c createBranch(String code) {
        Branch__c branch = new Branch__c(
            Name = 'Dashboard Test Branch',
            Branch_Code__c = code,
            IFSC_Code__c = 'DASH0000001',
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
        String priority,
        String status
    ) {
        return new Service_Request__c(
            Request_Type__c = 'Other',
            Description__c = 'Dashboard controller test',
            Priority__c = priority,
            Status__c = status,
            Branch__c = branchId
        );
    }

    @IsTest
    static void testDashboardData() {
        Branch__c branch = createBranch('DASH001');

        insert new List<Service_Request__c>{
            createRequest(branch.Id, 'High', 'New'),
            createRequest(branch.Id, 'Medium', 'Assigned'),
            createRequest(branch.Id, 'Low', 'Resolved'),
            createRequest(branch.Id, 'High', 'In Progress')
        };

        Test.startTest();
        ServiceRequestDashboardController.DashboardData result =
            ServiceRequestDashboardController.getDashboardData(branch.Id);
        Test.stopTest();

        System.assertEquals(3, result.requests.size());
        System.assertEquals(4, result.totalRequests);
        System.assertEquals(3, result.openRequests);
        System.assertEquals(4, result.statusCounts.size());
        System.assertEquals(3, result.priorityCounts.size());
    }

    @IsTest
    static void testNullBranchId() {
        Test.startTest();
        ServiceRequestDashboardController.DashboardData result =
            ServiceRequestDashboardController.getDashboardData(null);
        Test.stopTest();

        System.assertEquals(0, result.requests.size());
        System.assertEquals(0, result.totalRequests);
        System.assertEquals(0, result.openRequests);
        System.assertEquals(0, result.statusCounts.size());
        System.assertEquals(0, result.priorityCounts.size());
    }

    @IsTest
    static void testBranchWithoutRequests() {
        Branch__c branch = createBranch('DASH002');

        Test.startTest();
        ServiceRequestDashboardController.DashboardData result =
            ServiceRequestDashboardController.getDashboardData(branch.Id);
        Test.stopTest();

        System.assertEquals(0, result.requests.size());
        System.assertEquals(0, result.totalRequests);
        System.assertEquals(0, result.openRequests);
        System.assertEquals(0, result.statusCounts.size());
        System.assertEquals(0, result.priorityCounts.size());
    }
}