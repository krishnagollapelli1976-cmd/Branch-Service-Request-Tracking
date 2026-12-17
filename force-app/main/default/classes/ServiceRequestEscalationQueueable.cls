public class ServiceRequestEscalationQueueable
    implements Queueable {

    private Set<Id> requestIds;

    public ServiceRequestEscalationQueueable(Set<Id> requestIds) {
        this.requestIds = requestIds == null
            ? new Set<Id>()
            : new Set<Id>(requestIds);
    }

    public void execute(QueueableContext context) {
        ServiceRequestEscalationService.processRequests(requestIds);
    }
}