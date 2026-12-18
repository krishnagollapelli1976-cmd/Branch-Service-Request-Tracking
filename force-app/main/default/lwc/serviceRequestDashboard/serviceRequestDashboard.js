import { LightningElement, wire } from 'lwc';
import getDashboardData from '@salesforce/apex/ServiceRequestDashboardController.getDashboardData';
import { refreshApex } from '@salesforce/apex';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class ServiceRequestDashboard extends LightningElement {

    branchId;
    branchName = 'Select a Branch';

    requests = [];
    statusCounts = [];
    priorityCounts = [];

    totalRequests = 0;
    openRequests = 0;

    isLoading = false;
    errorMessage = '';

    wiredDashboardResult;

    columns = [
        { label: 'Request Number', fieldName: 'Name', type: 'text' },
        { label: 'Status', fieldName: 'Status__c', type: 'text' },
        { label: 'Priority', fieldName: 'Priority__c', type: 'text' },
        { label: 'Due Date', fieldName: 'Due_Date__c', type: 'date' },
        { label: 'Description', fieldName: 'Description__c', type: 'text', wrapText: true }
    ];

    @wire(getDashboardData, { branchId: '$branchId' })
    wiredDashboard(result) {
        this.wiredDashboardResult = result;

        if (result.data) {
            this.requests = result.data.requests || [];
            this.statusCounts = result.data.statusCounts || [];
            this.priorityCounts = result.data.priorityCounts || [];
            this.totalRequests = result.data.totalRequests || 0;
            this.openRequests = result.data.openRequests || 0;

            this.errorMessage = '';
            this.isLoading = false;
        } else if (result.error) {
            this.requests = [];
            this.statusCounts = [];
            this.priorityCounts = [];
            this.totalRequests = 0;
            this.openRequests = 0;

            this.errorMessage =
                result.error.body?.message || 'Unable to load service requests.';

            this.isLoading = false;

            this.showToast(
                'Dashboard Error',
                this.errorMessage,
                'error'
            );
        }
    }

    get highPriorityRequests() {
        return this.requests.filter(
            request => request.Priority__c === 'High'
        ).length;
    }

    get mediumPriorityRequests() {
        return this.requests.filter(
            request => request.Priority__c === 'Medium'
        ).length;
    }

    get lowPriorityRequests() {
        return this.requests.filter(
            request => request.Priority__c === 'Low'
        ).length;
    }

    get hasRequests() {
        return this.requests.length > 0;
    }

    get hasStatusCounts() {
        return this.statusCounts.length > 0;
    }

    get hasPriorityCounts() {
        return this.priorityCounts.length > 0;
    }

    get hasError() {
        return Boolean(this.errorMessage);
    }

    get showEmptyState() {
        return !this.isLoading &&
            !this.hasError &&
            Boolean(this.branchId) &&
            this.requests.length === 0;
    }

    handleBranchChange(event) {
        this.branchId = event.detail.recordId;
        this.branchName = event.detail.recordId
            ? event.detail.recordId
            : 'Select a Branch';

        this.requests = [];
        this.statusCounts = [];
        this.priorityCounts = [];
        this.totalRequests = 0;
        this.openRequests = 0;
        this.errorMessage = '';
        this.isLoading = Boolean(this.branchId);
    }

    async handleRefresh() {
        if (!this.branchId) {
            this.showToast(
                'Select a Branch',
                'Please select a branch before refreshing.',
                'warning'
            );
            return;
        }

        this.isLoading = true;

        try {
            await refreshApex(this.wiredDashboardResult);

            this.showToast(
                'Success',
                'Dashboard data refreshed successfully.',
                'success'
            );
        } catch (error) {
            this.errorMessage =
                error.body?.message || 'Unable to refresh dashboard data.';

            this.showToast(
                'Refresh Failed',
                this.errorMessage,
                'error'
            );
        } finally {
            this.isLoading = false;
        }
    }

    handleRetry() {
        this.handleRefresh();
    }

    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title,
                message,
                variant
            })
        );
    }
}