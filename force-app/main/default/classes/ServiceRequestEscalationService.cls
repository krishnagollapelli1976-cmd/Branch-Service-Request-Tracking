public inherited sharing class ServiceRequestEscalationService {

    public static void processRequests(Set<Id> requestIds) {

        if (requestIds == null || requestIds.isEmpty()) {
            return;
        }

        if (!ServiceRequestConfigService.isAutomationEnabled()
            || !ServiceRequestConfigService.isEscalationEnabled()) {
            return;
        }

        List<Service_Request__c> requests = [
            SELECT Id, Name, Request_Type__c, Priority__c,
                   Status__c, Due_Date__c
            FROM Service_Request__c
            WHERE Id IN :requestIds
        ];

        Set<String> requestTypes = new Set<String>();

        for (Service_Request__c request : requests) {
            if (!String.isBlank(request.Request_Type__c)) {
                requestTypes.add(request.Request_Type__c);
            }
        }

        Map<String, Service_Request_Policy__mdt> policies =
            ServiceRequestConfigService.getActivePolicies(requestTypes);

        List<Service_Request__c> requestsToUpdate =
            new List<Service_Request__c>();

        List<Request_Update__c> historyRecords =
            new List<Request_Update__c>();

        Date todayDate = Date.today();

        for (Service_Request__c request : requests) {

            if (request.Due_Date__c == null
                || request.Priority__c == 'High'
                || request.Status__c == 'Resolved'
                || request.Status__c == 'Closed') {
                continue;
            }

            Service_Request_Policy__mdt policy =
                policies.get(request.Request_Type__c);

            if (policy == null || policy.Escalation_Days__c == null) {
                continue;
            }

            Integer escalationDays =
                policy.Escalation_Days__c.intValue();

            if (escalationDays < 0) {
                continue;
            }

            Date escalationDate =
                todayDate.addDays(-escalationDays);

            if (request.Due_Date__c <= escalationDate) {

                request.Priority__c = 'High';
                requestsToUpdate.add(request);

                historyRecords.add(
                    new Request_Update__c(
                        Name = 'Escalation - ' + request.Name,
                        Service_Request__c = request.Id,
                        Update_Date__c = todayDate,
                        Update_Type__c = 'Escalation',
                        Update_Details__c =
                            'Request escalated to High priority. ' +
                            'Configured escalation threshold: ' +
                            escalationDays + ' day(s).'
                    )
                );
            }
        }

        if (!requestsToUpdate.isEmpty()) {
            update requestsToUpdate;
            insert historyRecords;
        }
    }
}