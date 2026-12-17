public inherited sharing class ServiceRequestRepository {

    // Existing method: open requests for a branch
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

    // Existing method: retrieve one request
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

    // E.4: Bulk retrieval using a Set of IDs
    public List<Service_Request__c> getByIds(Set<Id> requestIds) {
        if (requestIds == null || requestIds.isEmpty()) {
            return new List<Service_Request__c>();
        }

        return [
            SELECT Id, Name, Request_Type__c, Status__c,
                   Priority__c, Due_Date__c, Branch__c
            FROM Service_Request__c
            WHERE Id IN :requestIds
        ];
    }

    // E.4: Child-to-parent and parent-to-child relationship query
    public List<Service_Request__c> getRequestsWithRelationships(
        Set<Id> requestIds
    ) {
        if (requestIds == null || requestIds.isEmpty()) {
            return new List<Service_Request__c>();
        }

        return [
            SELECT Id, Name, Request_Type__c, Status__c, Priority__c,
                   Branch__c, Branch__r.Name, Branch__r.Branch_Code__c,
                   Customer__c, Customer__r.Name,
                   (
                       SELECT Id, Name, Update_Details__c,
                              Update_Date__c, Update_Type__c
                       FROM Request_Update_History__r
                       ORDER BY Update_Date__c DESC
                   )
            FROM Service_Request__c
            WHERE Id IN :requestIds
        ];
    }

    // E.4: Aggregate query - count requests by status
    public List<AggregateResult> getRequestCountsByStatus(Id branchId) {
        if (branchId == null) {
            return new List<AggregateResult>();
        }

        return [
            SELECT Status__c status, COUNT(Id) total
            FROM Service_Request__c
            WHERE Branch__c = :branchId
            GROUP BY Status__c
        ];
    }

    // E.4: Aggregate query - count requests by priority
    public List<AggregateResult> getRequestCountsByPriority(Id branchId) {
        if (branchId == null) {
            return new List<AggregateResult>();
        }

        return [
            SELECT Priority__c priority, COUNT(Id) total
            FROM Service_Request__c
            WHERE Branch__c = :branchId
            GROUP BY Priority__c
        ];
    }
}