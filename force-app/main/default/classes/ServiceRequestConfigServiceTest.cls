@IsTest
private class ServiceRequestConfigServiceTest {

    @IsTest
    static void testTransactionComplaintPolicy() {
        Service_Request_Policy__mdt policy =
            ServiceRequestConfigService.getActivePolicy(
                'Transaction Complaint'
            );

        System.assertNotEquals(
            null,
            policy,
            'Transaction Complaint policy should exist.'
        );

        System.assertEquals(true, policy.Active__c);
        System.assertEquals('High', policy.Default_Priority__c);
        System.assertEquals(true, policy.Due_Date_Required__c);
        System.assertEquals(2, policy.Default_Due_Days__c);
        System.assertEquals(1, policy.Escalation_Days__c);
    }

    @IsTest
    static void testOtherPolicy() {
        Service_Request_Policy__mdt policy =
            ServiceRequestConfigService.getActivePolicy('Other');

        System.assertNotEquals(null, policy);
        System.assertEquals('Low', policy.Default_Priority__c);
        System.assertEquals(false, policy.Due_Date_Required__c);
    }

    @IsTest
    static void testMissingPolicy() {
        Service_Request_Policy__mdt policy =
            ServiceRequestConfigService.getActivePolicy(
                'Unknown Request Type'
            );

        System.assertEquals(null, policy);
    }

    @IsTest
    static void testBlankRequestType() {
        System.assertEquals(
            null,
            ServiceRequestConfigService.getActivePolicy(null)
        );

        System.assertEquals(
            null,
            ServiceRequestConfigService.getActivePolicy('')
        );
    }

    @IsTest
    static void testHierarchySettings() {
        Branch_Service_Settings__c settings =
            new Branch_Service_Settings__c(
                SetupOwnerId = UserInfo.getOrganizationId(),
                Enable_Automation__c = true,
                Enable_Escalation__c = false,
                Enable_Email_Notifications__c = true,
                Support_Email__c = 'support@example.com'
            );

        insert settings;

        Branch_Service_Settings__c result =
            ServiceRequestConfigService.getSettings();

        System.assertEquals(true, result.Enable_Automation__c);
        System.assertEquals(false, result.Enable_Escalation__c);
        System.assertEquals(true, result.Enable_Email_Notifications__c);
        System.assertEquals(
            'support@example.com',
            result.Support_Email__c
        );
    }

    @IsTest
    static void testConfigurationHelperMethods() {
        Branch_Service_Settings__c settings =
            new Branch_Service_Settings__c(
                SetupOwnerId = UserInfo.getOrganizationId(),
                Enable_Automation__c = true,
                Enable_Escalation__c = false,
                Enable_Email_Notifications__c = true,
                Support_Email__c = 'support@example.com'
            );

        insert settings;

        System.assertEquals(
            true,
            ServiceRequestConfigService.isAutomationEnabled()
        );

        System.assertEquals(
            false,
            ServiceRequestConfigService.isEscalationEnabled()
        );

        System.assertEquals(
            true,
            ServiceRequestConfigService.areEmailNotificationsEnabled()
        );

        System.assertEquals(
            'support@example.com',
            ServiceRequestConfigService.getSupportEmail()
        );
    }
}