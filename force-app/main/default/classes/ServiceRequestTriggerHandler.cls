public class ServiceRequestTriggerHandler {

    public static void beforeInsert(List<Service_Request__c> requests) {
        validateRequests(requests);
    }

    public static void beforeUpdate(List<Service_Request__c> requests) {
        validateRequests(requests);
    }

    private static void validateRequests(List<Service_Request__c> requests) {
        ServiceRequestService service = new ServiceRequestService();

        List<String> errors = service.validateRequests(requests);

        for (String errorMessage : errors) {
            if (!errorMessage.startsWith('Service Request at index ')) {
                continue;
            }

            Integer separator = errorMessage.indexOf(': ');
            if (separator < 0) {
                continue;
            }

            String indexText = errorMessage.substring(
                'Service Request at index '.length(),
                separator
            );

            Integer recordIndex = Integer.valueOf(indexText);

            if (recordIndex >= 0 && recordIndex < requests.size()) {
                requests[recordIndex].addError(
                    errorMessage.substring(separator + 2)
                );
            }
        }
    }
}
