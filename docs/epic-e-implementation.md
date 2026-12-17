# Epic E – Apex Development and Configuration

## 1. Overview

Epic E implements the Apex application layer for the Branch Service Request Tracking system.

The implementation follows object-oriented programming principles, separation of responsibilities, dependency injection, reusable configuration services, and unit testing.

## 2. E.1 – Object-Oriented Design

### Apex Components

| Component | Responsibility |
|---|---|
| IServiceRequestValidator | Defines the validation contract |
| ServiceRequestHelper | Provides reusable helper methods |
| ServiceRequestValidator | Validates service requests |
| ServiceRequestRepository | Retrieves service request records |
| ServiceRequestService | Coordinates validation and repository operations |
| ServiceRequestDesignTest | Tests object-oriented design and validation |

### Design Principles

- Abstraction through an interface.
- Encapsulation of validation and repository responsibilities.
- Dependency injection through the service constructor.
- Reusable helper methods.
- Separation of business logic and data access.

### E.1 Testing

The original design test suite contained seven test methods and passed successfully.

The design test class was subsequently updated to use Custom Metadata policies as part of E.2.

## 3. E.2 – Custom Metadata Types and Custom Settings

### 3.1 Custom Metadata Type

**Label:** Service Request Policy

**API Name:** Service_Request_Policy__mdt

Purpose: Store request-specific business policies that can be changed through Salesforce Setup without modifying Apex code.

#### Fields

| Field | Type | Purpose |
|---|---|---|
| Active__c | Checkbox | Enables or disables a policy |
| Request_Type__c | Text (100) | Applicable request type |
| Default_Priority__c | Text (20) | Configured default priority |
| Due_Date_Required__c | Checkbox | Determines whether a due date is required |
| Default_Due_Days__c | Number (3,0) | Configured due-date interval |
| Escalation_Days__c | Number (3,0) | Configured escalation interval |

#### Sample Policy Records

| Request Type | Priority | Due Date Required | Due Days | Escalation Days |
|---|---|---|---:|---:|
| Cheque Book Request | Medium | No | 5 | 2 |
| Account Update | Medium | No | 3 | 1 |
| Transaction Complaint | High | Yes | 2 | 1 |
| Debit/Credit Card Issue | High | Yes | 1 | 1 |
| Other | Low | No | 5 | 3 |

These values are initial configuration defaults.

### 3.2 Hierarchy Custom Setting

**Label:** Branch Service Settings

**API Name:** Branch_Service_Settings__c

Purpose: Store organization-level and hierarchy-specific application settings.

#### Fields

| Field | Type | Purpose |
|---|---|---|
| Enable_Automation__c | Checkbox | Controls automation configuration |
| Enable_Escalation__c | Checkbox | Controls escalation configuration |
| Enable_Email_Notifications__c | Checkbox | Controls email notification configuration |
| Support_Email__c | Email | Stores the support email address |

#### Organization-Level Configuration

| Setting | Configured Value |
|---|---|
| Enable Automation | True |
| Enable Escalation | True |
| Enable Email Notifications | False |
| Support Email | support@example.com |

Note: support@example.com is a placeholder and should be replaced with the intended support address.

### 3.3 Apex Configuration Service

**Class:** ServiceRequestConfigService

Responsibilities:

- Retrieve an active policy for a request type.
- Retrieve multiple policies using a bulk query.
- Retrieve organization-level Hierarchy Custom Settings.
- Provide helper methods for automation, escalation, and email notification configuration.
- Retrieve the support email address.

### 3.4 Policy-Driven Validation

**Class:** ServiceRequestValidator

The validator retrieves active Custom Metadata policies and checks whether the applicable request type requires a due date.

The implementation collects request types before querying policies, avoiding a SOQL query for every individual record.

The validation behavior is now driven by Custom Metadata rather than the original hardcoded High Priority condition.

Important: The existing Salesforce High Priority validation rule remains a separate database-level rule. It has not been replaced by the Apex policy service.

## 4. Deployment Details

Salesforce CLI was used to deploy the metadata and Apex classes to the Developer Edition org.

### Deployed Components

- Service_Request_Policy__mdt
- Six Custom Metadata fields
- Five Custom Metadata records
- Branch_Service_Settings__c
- Four Custom Setting fields
- ServiceRequestConfigService
- ServiceRequestConfigServiceTest
- Updated ServiceRequestValidator
- Updated ServiceRequestDesignTest

### Test Results

| Test Suite | Tests | Result |
|---|---:|---|
| ServiceRequestConfigServiceTest | 6 | Passed |
| ServiceRequestDesignTest | 8 | Passed |
| Total | 14 | Passed |

**Pass Rate: 100%**

Test Run ID: 707g700001Ksn5K

Configuration Service Deployment ID: 0Afg700000OSE5TCAX

## 5. Architecture

The configuration service provides a centralized interface between Apex business logic and Salesforce configuration.

```text
Service Request
      |
      v
ServiceRequestService
      |
      v
ServiceRequestValidator
      |
      v
ServiceRequestConfigService
      |
      +-------------------------+
      |                         |
      v                         v
Service Request Policy     Branch Service
Custom Metadata             Hierarchy Setting
      |                         |
      v                         v
Request Policies           Application Settings
```

## 6. Screenshots and Evidence

Save screenshots in:

`docs/screenshots/epic-e-apex/`

Recommended screenshot names:

| Filename | Evidence |
|---|---|
| E-01-Apex-Class-Architecture.png | Apex classes in VS Code |
| E-02-Apex-Test-Results.png | Original E.1 test results |
| E-03-Custom-Metadata-Type.png | Service Request Policy type |
| E-04-Custom-Metadata-Records.png | Five policy records |
| E-05-Hierarchy-Custom-Setting.png | Branch Service Settings definition |
| E-06-Organization-Settings.png | Saved organization-level settings |
| E-07-Configuration-Service.png | Configuration service source |
| E-08-Integrated-Test-Results.png | 14 passing tests |

Only add actual screenshots after capturing them from Salesforce or VS Code.

## 7. Completion Summary

Epic E.1 established the Apex object-oriented foundation.

Epic E.2 introduced configurable business policies and organization-level settings, followed by an Apex configuration service and policy-driven validation.

The implementation has been deployed and the latest E.2 test run passed all 14 tests.

Further work in Epic E includes trigger and handler development, SOQL, asynchronous Apex, governor-limit handling, and UML documentation.
---

# E.3 – Apex Trigger and Handler

## Objective
Implement a bulk-safe Apex trigger architecture for Service Request validation.

## Components

### ServiceRequestTrigger
Object: Service_Request__c

Events:
- Before Insert
- Before Update

The trigger delegates execution to ServiceRequestTriggerHandler.

### ServiceRequestTriggerHandler
Responsibilities:
- Handles before-insert processing.
- Handles before-update processing.
- Calls ServiceRequestService.
- Reuses the existing ServiceRequestValidator.
- Maps indexed validation errors to the corresponding records.
- Uses addError() to prevent invalid records from being saved.

### ServiceRequestTriggerHandlerTest
Test scenarios:
1. Reject Transaction Complaint without Due Date.
2. Allow valid Other request.
3. Reject invalid update.
4. Process 200 valid records in a single bulk insert.
5. Reject only the invalid record in a mixed batch.

## Architecture

ServiceRequestTrigger
        |
        v
ServiceRequestTriggerHandler
        |
        v
ServiceRequestService
        |
        v
ServiceRequestValidator
        |
        v
ServiceRequestConfigService
        |
        v
Service Request Policy Custom Metadata

## Deployment

Deployment Status: Successful
Deployment ID: 0Afg700000OTBThCAP
API Version: 66.0

## Test Results

Test Class: ServiceRequestTriggerHandlerTest
Test Run ID: 707g700001Kskgb

Tests Executed: 5
Tests Passed: 5
Tests Failed: 0
Pass Rate: 100%

Bulk Test: 200 records successfully inserted.
Mixed Batch Test: Only the invalid record was rejected.

## Screenshots

Save the following screenshots in:

docs/screenshots/epic-e-apex/

- E-03-Service-Request-Trigger.png
- E-04-Trigger-Handler-Code.png
- E-05-Trigger-Test-Results.png

---

# E.4 – SOQL Implementation

## Objective
Implement efficient and reusable SOQL queries through the ServiceRequestRepository class.

## Implemented Methods

### getOpenRequests(Id branchId)
Retrieves open Service Requests for a particular branch.
Excludes Resolved and Closed requests.
Uses branch filtering and descending CreatedDate ordering.

### getById(Id requestId)
Retrieves one Service Request using its record ID.
Uses LIMIT 1 and handles null IDs.

### getByIds(Set<Id> requestIds)
Retrieves multiple Service Requests using an ID collection.
Uses the IN operator and handles null or empty collections.

### getRequestsWithRelationships(Set<Id> requestIds)
Implements relationship queries.

Child-to-parent:
- Branch__r.Name
- Branch__r.Branch_Code__c
- Customer__r.Name

Parent-to-child:
- Request_Update_History__r

### getRequestCountsByStatus(Id branchId)
Uses COUNT(Id) and GROUP BY Status__c to calculate request counts by status.

### getRequestCountsByPriority(Id branchId)
Uses COUNT(Id) and GROUP BY Priority__c to calculate request counts by priority.

## SOQL Best Practices

- Select only required fields.
- Use bind variables.
- Avoid SOQL queries inside loops.
- Use collection-based queries for bulk processing.
- Handle null and empty collections.
- Use aggregate queries for reporting calculations.
- Respect record-sharing behavior through inherited sharing.

## Architecture

ServiceRequestService
        |
        v
ServiceRequestRepository
        |
        v
SOQL Queries
        |
        +---- Service_Request__c
        |
        +---- Branch__c
        |
        +---- Contact
        |
        +---- Request_Update__c

## Deployment

Deployment Status: Successful
Deployment ID: 0Afg700000OTGhtCAH
API Version: 66.0

## Test Results

Test Class: ServiceRequestRepositoryTest
Test Run ID: 707g700001KtUyC

Tests Executed: 5
Tests Passed: 5
Tests Failed: 0
Pass Rate: 100%

Test coverage scenarios:
1. Open request filtering.
2. Single-record retrieval and null ID handling.
3. Bulk retrieval and empty collection handling.
4. Parent-child relationship queries.
5. Aggregate queries grouped by status and priority.

## Screenshots

Save in docs/screenshots/epic-e-apex/

- E-06-SOQL-Repository.png
- E-07-Relationship-Queries.png
- E-08-Aggregate-Query-Results.png
- E-09-SOQL-Test-Results.png

## E.5 – Asynchronous Apex

### Objective
Implement asynchronous processing for Service Request escalation using Queueable Apex.

### Components Implemented

ServiceRequestEscalationService
Contains the escalation business logic. It retrieves the requested Service Records, checks automation settings and active policy metadata, evaluates escalation thresholds, updates eligible requests to High priority, and creates Request Update history records.

ServiceRequestEscalationQueueable
Implements the Queueable interface and executes escalation processing asynchronously for explicitly supplied Service Request IDs.

ServiceRequestEscalationQueueableTest
Validates asynchronous escalation behavior, configuration controls, eligibility conditions, and bulk processing.

### Business Rules
Automation must be enabled in Branch Service Settings.
Escalation must be enabled.
Only requests with active escalation policies are considered.
Requests without due dates are skipped.
Resolved and Closed requests are skipped.
Requests already having High priority are skipped.
Eligible requests are escalated to High priority.
An Escalation history record is created for each successfully escalated request.

### Existing Automation
The existing scheduled Flow, Overdue_Service_Request_Escalation, remains active and independently handles daily overdue escalation. Queueable Apex provides a separate asynchronous processing mechanism and is not itself scheduled.

### Test Results
Test Class: ServiceRequestEscalationQueueableTest
Tests Executed: 7
Tests Passed: 7
Tests Failed: 0
Pass Rate: 100%
Test Run ID: 707g700001KvLA9

### Deployment
Deployment Status: Succeeded
Deployment ID: 0Afg700000OQVC4CAP


## E.7 – UML Class Diagram

### Objective
Represent the Apex architecture of the Branch Service Request Tracking application using a UML class diagram.

### Diagram Location
docs/diagrams/epic-e-class-diagram.mmd

### Architecture Covered
The diagram represents the Service Request validation interface and implementation, service and repository layers, configuration service, trigger and handler, asynchronous Queueable escalation service, and associated test classes.

### Design Relationships
The ServiceRequestValidator implements IServiceRequestValidator.
ServiceRequestService uses the validator and repository.
ServiceRequestTrigger delegates execution to ServiceRequestTriggerHandler.
ServiceRequestTriggerHandler invokes ServiceRequestService.
ServiceRequestEscalationQueueable invokes ServiceRequestEscalationService.
ServiceRequestEscalationService uses ServiceRequestConfigService.

