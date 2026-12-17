public class ServiceRequestHelper {

    public static Boolean isHighPriority(Service_Request__c request) {
        return request != null && request.Priority__c == 'High';
    }

    public static Boolean hasDueDate(Service_Request__c request) {
        return request != null && request.Due_Date__c != null;
    }
}