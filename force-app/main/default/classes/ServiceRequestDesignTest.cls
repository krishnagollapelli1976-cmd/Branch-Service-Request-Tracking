@IsTest
private class ServiceRequestDesignTest {

    @IsTest
    static void testHighPriorityWithoutDueDate() {
        Service_Request__c request = new Service_Request__c(
            Priority__c = 'High'
        );

        ServiceRequestValidator validator =
            new ServiceRequestValidator();

        List<String> errors = validator.validate(
            new List<Service_Request__c>{ request }
        );

        System.assertEquals(1, errors.size());
        System.assert(errors[0].contains('Due Date is required'));
    }

    @IsTest
    static void testHighPriorityWithDueDate() {
        Service_Request__c request = new Service_Request__c(
            Priority__c = 'High',
            Due_Date__c = Date.today().addDays(2)
        );

        ServiceRequestValidator validator =
            new ServiceRequestValidator();

        List<String> errors = validator.validate(
            new List<Service_Request__c>{ request }
        );

        System.assertEquals(0, errors.size());
    }

    @IsTest
    static void testMediumPriorityWithoutDueDate() {
        Service_Request__c request = new Service_Request__c(
            Priority__c = 'Medium'
        );

        ServiceRequestValidator validator =
            new ServiceRequestValidator();

        List<String> errors = validator.validate(
            new List<Service_Request__c>{ request }
        );

        System.assertEquals(0, errors.size());
    }

    @IsTest
    static void testNullCollection() {
        ServiceRequestValidator validator =
            new ServiceRequestValidator();

        List<String> errors = validator.validate(null);

        System.assertEquals(1, errors.size());
    }

    @IsTest
    static void testNullRecordInCollection() {
        ServiceRequestValidator validator =
            new ServiceRequestValidator();

        List<Service_Request__c> requests =
            new List<Service_Request__c>{ null };

        List<String> errors = validator.validate(requests);

        System.assertEquals(1, errors.size());
    }

    @IsTest
    static void testHelperMethods() {
        Service_Request__c request = new Service_Request__c(
            Priority__c = 'High',
            Due_Date__c = Date.today()
        );

        System.assertEquals(
            true,
            ServiceRequestHelper.isHighPriority(request)
        );

        System.assertEquals(
            true,
            ServiceRequestHelper.hasDueDate(request)
        );

        System.assertEquals(
            false,
            ServiceRequestHelper.isHighPriority(null)
        );
    }

    @IsTest
    static void testServiceWithDependencyInjection() {
        ServiceRequestService service =
            new ServiceRequestService(
                new ServiceRequestValidator(),
                new ServiceRequestRepository()
            );

        List<String> errors = service.validateRequests(
            new List<Service_Request__c>{
                new Service_Request__c(Priority__c = 'Medium')
            }
        );

        System.assertEquals(0, errors.size());
        System.assertEquals(
            0,
            service.getOpenRequests(null).size()
        );
        System.assertEquals(null, service.getRequest(null));
    }
}