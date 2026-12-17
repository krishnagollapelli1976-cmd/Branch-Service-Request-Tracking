public inherited sharing class ServiceRequestService {

    private IServiceRequestValidator validator;
    private ServiceRequestRepository repository;

    public ServiceRequestService() {
        this(
            new ServiceRequestValidator(),
            new ServiceRequestRepository()
        );
    }

    public ServiceRequestService(
        IServiceRequestValidator validator,
        ServiceRequestRepository repository
    ) {
        if (validator == null || repository == null) {
            throw new IllegalArgumentException(
                'Validator and repository are required.'
            );
        }

        this.validator = validator;
        this.repository = repository;
    }

    public List<String> validateRequests(
        List<Service_Request__c> requests
    ) {
        return validator.validate(requests);
    }

    public List<Service_Request__c> getOpenRequests(Id branchId) {
        return repository.getOpenRequests(branchId);
    }

    public Service_Request__c getRequest(Id requestId) {
        return repository.getById(requestId);
    }
}