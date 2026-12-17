public inherited sharing class ServiceRequestConfigService {

    public static Service_Request_Policy__mdt getActivePolicy(
        String requestType
    ) {
        if (String.isBlank(requestType)) {
            return null;
        }

        List<Service_Request_Policy__mdt> policies = [
            SELECT DeveloperName, MasterLabel, Active__c,
                   Request_Type__c, Default_Priority__c,
                   Due_Date_Required__c, Default_Due_Days__c,
                   Escalation_Days__c
            FROM Service_Request_Policy__mdt
            WHERE Request_Type__c = :requestType
            AND Active__c = true
            LIMIT 1
        ];

        return policies.isEmpty() ? null : policies[0];
    }

    public static Map<String, Service_Request_Policy__mdt>
        getActivePolicies(Set<String> requestTypes) {

        Map<String, Service_Request_Policy__mdt> result =
            new Map<String, Service_Request_Policy__mdt>();

        if (requestTypes == null || requestTypes.isEmpty()) {
            return result;
        }

        for (Service_Request_Policy__mdt policy : [
            SELECT DeveloperName, MasterLabel, Active__c,
                   Request_Type__c, Default_Priority__c,
                   Due_Date_Required__c, Default_Due_Days__c,
                   Escalation_Days__c
            FROM Service_Request_Policy__mdt
            WHERE Request_Type__c IN :requestTypes
            AND Active__c = true
        ]) {
            result.put(policy.Request_Type__c, policy);
        }

        return result;
    }

    public static Branch_Service_Settings__c getSettings() {
        Branch_Service_Settings__c settings =
            Branch_Service_Settings__c.getOrgDefaults();

        if (settings == null) {
            settings = new Branch_Service_Settings__c();
            settings.Enable_Automation__c = true;
            settings.Enable_Escalation__c = true;
            settings.Enable_Email_Notifications__c = false;
        }

        return settings;
    }

    public static Boolean isAutomationEnabled() {
        return getSettings().Enable_Automation__c == true;
    }

    public static Boolean isEscalationEnabled() {
        return getSettings().Enable_Escalation__c == true;
    }

    public static Boolean areEmailNotificationsEnabled() {
        return getSettings().Enable_Email_Notifications__c == true;
    }

    public static String getSupportEmail() {
        return getSettings().Support_Email__c;
    }
}