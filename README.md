# Branch Service Request Tracking

A Salesforce CRM application for managing customer service requests across bank branches.

## Business Overview

The application is intended to help branch employees register, assign, prioritize, track, and escalate customer service requests. It will provide centralized request visibility, role-based access, automation, and service-performance reporting.

## Planned Salesforce Capabilities

- Custom objects for Branch, Service Request, and Request Update
- Salesforce Flow automation and approval processes
- Apex classes, triggers, and automated tests
- Lightning Web Components
- Role-based security and sharing
- Reports and dashboards

## Repository Structure

- `force-app/main/default/` — Salesforce DX metadata
- `manifest/` — Metadata deployment/retrieval manifest
- `docs/` — Architecture, data dictionary, security, automation, tests, and screenshots

## Project Status

Initial repository scaffold. Features will be documented as they are implemented and tested.

## Important

This repository structure does not itself mean Salesforce metadata has been created or deployed. Only verified implementation artifacts will be added.

## G.2 – JavaScript, HTML and CSS

The Service Request Dashboard frontend was developed using Lightning Web Components.

### JavaScript Implementation

The JavaScript controller manages component properties, service request data, table column definitions, and calculated summary values.

The component supports branch information, request records, status summaries, and priority summaries through public component properties.

Calculated values include total requests, open requests, and the number of high, medium, and low priority requests.

### HTML Implementation

The HTML template defines the dashboard user interface using Salesforce Lightning Base Components.

The dashboard includes a header, branch information, summary cards, request status summary, priority summary, and a service request data table.

The lightning-datatable component presents service request information in a structured tabular format.

### CSS Implementation

The CSS stylesheet provides the dashboard layout, summary card styling, spacing, colors, typography, and responsive behavior.

CSS Grid and media queries are used to adapt the dashboard layout to desktop, tablet, and mobile screen sizes.

### Component Structure

The component follows the standard Lightning Web Component file structure, separating JavaScript logic, HTML presentation, CSS styling, and Salesforce metadata configuration.

Apex data integration and dynamic loading, empty, and error states are handled in the subsequent Epic G implementation tasks.
:::
