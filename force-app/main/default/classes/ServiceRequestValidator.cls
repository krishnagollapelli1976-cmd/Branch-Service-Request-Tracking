public class ServiceRequestValidator implements IServiceRequestValidator {

    public List<String> validate(List<Service_Request__c> requests) {
        List<String> errors = new List<String>();

        if (requests == null) {
            errors.add('Service Request collection cannot be null.');
            return errors;
        }

        for (Integer i = 0; i < requests.size(); i++) {
            Service_Request__c request = requests[i];

            if (request == null) {
                errors.add('Service Request at index ' + i + ' cannot be null.');
                continue;
            }

            if (ServiceRequestHelper.isHighPriority(request)
                && !ServiceRequestHelper.hasDueDate(request)) {
                errors.add(
                    'Service Request at index ' + i +
                    ': Due Date is required for High Priority requests.'
                );
            }
        }

        return errors;
    }
}