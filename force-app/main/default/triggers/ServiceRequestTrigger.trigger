trigger ServiceRequestTrigger on Service_Request__c (before insert, before update) {

    if (Trigger.isBefore && Trigger.isInsert) {
        ServiceRequestTriggerHandler.beforeInsert(Trigger.new);
    }

    if (Trigger.isBefore && Trigger.isUpdate) {
        ServiceRequestTriggerHandler.beforeUpdate(Trigger.new);
    }
}
