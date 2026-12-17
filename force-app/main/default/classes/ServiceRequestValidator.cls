public class ServiceRequestValidator implements IServiceRequestValidator {

    public List<String> validate(List<Service_Request__c> requests) {
        List<String> errors = new List<String>();

        if (requests == null) {
            errors.add('Service Request collection cannot be null.');
            return errors;
        }

        Set<String> requestTypes = new Set<String>();

        for (Service_Request__c request : requests) {
            if (request != null && !String.isBlank(request.Request_Type__c)) {
                requestTypes.add(request.Request_Type__c);
            }
        }

        Map<String, Service_Request_Policy__mdt> policies =
            ServiceRequestConfigService.getActivePolicies(requestTypes);

        for (Integer i = 0; i < requests.size(); i++) {
            Service_Request__c request = requests[i];

            if (request == null) {
                errors.add('Service Request at index ' + i + ' cannot be null.');
                continue;
            }

            Service_Request_Policy__mdt policy =
                policies.get(request.Request_Type__c);

            if (policy != null
                && policy.Due_Date_Required__c == true
                && request.Due_Date__c == null) {

                errors.add(
                    'Service Request at index ' + i +
                    ': Due Date is required for request type ' +
                    request.Request_Type__c + '.'
                );
            }
        }

        return errors;
    }
}