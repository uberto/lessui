# LESS-UI Design Document

## Project Overview
LESS-UI is a local PDF search web application built with Elixir Phoenix (LiveView), an external CLI search tool, and PDF.js for in-browser PDF viewing.

## Application Structure

### Core Files and Directories

#### `/lib/less_ui.ex`
- **Role**: Entry point for the application
- **Description**: Contains the main application module that starts the supervision tree

#### `/lib/less_ui/search.ex`
- **Role**: Search functionality
- **Description**: Handles interaction with the external CLI search tool
- **Status**: ✅ Implemented with configurable search command and documents path. Includes test coverage for success, empty results, errors, and directory-specific searches

#### `/lib/less_ui_web.ex`
- **Role**: Web-related module definitions
- **Description**: Defines common imports and aliases for controllers, views, and other web-related modules

#### `/lib/less_ui_web/endpoint.ex`
- **Role**: HTTP endpoint configuration
- **Description**: Defines the HTTP endpoint for the Phoenix application, including socket handlers and static file serving

#### `/lib/less_ui_web/router.ex`
- **Role**: URL routing
- **Description**: Maps URLs to controllers or LiveView components

### LiveView Components

#### `/lib/less_ui_web/live/home_live.ex`
- **Role**: Main page LiveView component
- **Description**: ✅ Implements the search interface with a search form and results display. Includes PDF viewer modal (placeholder for PDF.js integration)

### Future Components

#### `/lib/less_ui_web/live/pdf_viewer_component.ex` (To be implemented)
- **Role**: PDF viewer component
- **Description**: Will integrate with PDF.js to display PDF documents

## Data Flow

1. User accesses the application at the root URL "/"
2. The router directs the request to the HomeLive LiveView component
3. HomeLive renders the search interface
4. ✅ User enters a search query and submits the form
5. ✅ The search query is sent to the external CLI search tool (currently using a mock script)
6. ✅ Results are displayed with file information, page numbers, and text snippets
7. User can click on a result to view the PDF (PDF.js integration pending)

### Key Files

#### `/bin/mock_search.sh`
- **Role**: Mock search script for development and testing
- **Description**: ✅ Simulates the external CLI search tool's output format with deterministic results based on query content

## Development Roadmap

1. ✅ Create basic Phoenix LiveView application with "Hello World"
2. ✅ Implement basic search functionality with test coverage
3. ✅ Implement external CLI tool integration for search (with mock script)
4. ✅ Implement UI for displaying search results
5. ✅ Make search command and documents path configurable
6. Add PDF viewing capabilities with PDF.js
7. Add testing for all components
