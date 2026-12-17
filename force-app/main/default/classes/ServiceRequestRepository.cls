public inherited sharing class ServiceRequestRepository {

    public List<Service_Request__c> getOpenRequests(Id branchId) {
        if (branchId == null) {
            return new List<Service_Request__c>();
        }

        return [
            SELECT Id, Name, Status__c, Priority__c,
                   Due_Date__c, Branch__c, Description__c
            FROM Service_Request__c
            WHERE Branch__c = :branchId
            AND Status__c NOT IN ('Resolved', 'Closed')
            ORDER BY CreatedDate DESC
        ];
    }

    public Service_Request__c getById(Id requestId) {
        if (requestId == null) {
            return null;
        }

        List<Service_Request__c> requests = [
            SELECT Id, Name, Status__c, Priority__c,
                   Due_Date__c, Branch__c, Description__c
            FROM Service_Request__c
            WHERE Id = :requestId
            LIMIT 1
        ];

        return requests.isEmpty() ? null : requests[0];
    }
}