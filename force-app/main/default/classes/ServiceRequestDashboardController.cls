public with sharing class ServiceRequestDashboardController {

    public class SummaryItem {
        @AuraEnabled public String label { get; set; }
        @AuraEnabled public Integer count { get; set; }

        public SummaryItem(String label, Integer count) {
            this.label = label;
            this.count = count;
        }
    }

    public class DashboardData {
        @AuraEnabled public List<Service_Request__c> requests { get; set; }
        @AuraEnabled public List<SummaryItem> statusCounts { get; set; }
        @AuraEnabled public List<SummaryItem> priorityCounts { get; set; }
        @AuraEnabled public Integer totalRequests { get; set; }
        @AuraEnabled public Integer openRequests { get; set; }

        public DashboardData() {
            requests = new List<Service_Request__c>();
            statusCounts = new List<SummaryItem>();
            priorityCounts = new List<SummaryItem>();
            totalRequests = 0;
            openRequests = 0;
        }
    }

    @AuraEnabled(cacheable=true)
    public static DashboardData getDashboardData(Id branchId) {

        DashboardData data = new DashboardData();

        if (branchId == null) {
            return data;
        }

        ServiceRequestRepository repository =
            new ServiceRequestRepository();

        data.requests = repository.getOpenRequests(branchId);
        data.openRequests = data.requests.size();

        List<AggregateResult> statusResults =
            repository.getRequestCountsByStatus(branchId);

        for (AggregateResult result : statusResults) {
            Integer countValue = (Integer) result.get('total');

            data.statusCounts.add(
                new SummaryItem(
                    String.valueOf(result.get('status')),
                    countValue
                )
            );

            data.totalRequests += countValue;
        }

        List<AggregateResult> priorityResults =
            repository.getRequestCountsByPriority(branchId);

        for (AggregateResult result : priorityResults) {
            data.priorityCounts.add(
                new SummaryItem(
                    String.valueOf(result.get('priority')),
                    (Integer) result.get('total')
                )
            );
        }

        return data;
    }
}