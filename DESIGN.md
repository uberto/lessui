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
- **Status**: Basic implementation with test coverage for success, empty results, errors, and directory-specific searches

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
- **Description**: Displays the "Hello World" message and will be extended to include the search interface

### Future Components (To Be Implemented)

#### `/lib/less_ui_web/live/search_live.ex` (To be implemented)
- **Role**: Search interface LiveView component
- **Description**: Will provide the search form and display search results

#### `/lib/less_ui_web/live/pdf_viewer_live.ex` (To be implemented)
- **Role**: PDF viewer LiveView component
- **Description**: Will integrate with PDF.js to display PDF documents

## Data Flow

1. User accesses the application at the root URL "/"
2. The router directs the request to the HomeLive LiveView component
3. HomeLive renders the "Hello World" message
4. (Future) User will enter a search query
5. (Future) The search query will be sent to the external CLI search tool
6. (Future) Results will be displayed and the user can view PDFs

## Development Roadmap

1. ✅ Create basic Phoenix LiveView application with "Hello World"
2. ✅ Implement basic search functionality with test coverage
3. Implement external CLI tool integration for search
4. Add PDF viewing capabilities with PDF.js
5. Implement UI for displaying search results
6. Add testing for all components
