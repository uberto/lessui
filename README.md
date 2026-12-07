# LESS-UI: Local PDF Search Web Application

LESS-UI is a web application built with Elixir Phoenix (LiveView) that provides a user-friendly interface for searching through PDF documents using an external CLI search tool. The application allows users to search for text within PDFs and view the PDFs directly in the browser using PDF.js.

## About the book

LESS-UI is one of the examples of the book [*Process Over Magic: Beyond Vibe Coding*](https://pragprog.com/titles/ubaidev/process-over-magic-beyond-vibe-coding/) (Uberto Barbini, The Pragmatic Bookshelf).
The book follows how this Phoenix LiveView front end for the [LESS](https://github.com/uberto/less) semantic search tool was built with AI coding assistants, including the in-browser PDF viewer.

## Features

- Search through PDF documents using text queries
- Display search results with file information, page numbers, and text snippets
- View PDFs directly in the browser with full navigation controls:
  - Previous/Next page buttons
  - Direct page number input
  - Page count display
- Configurable search tool and documents path

## Setup and Configuration

### Prerequisites

- Elixir 1.14 or later
- Phoenix 1.7 or later
- Node.js 14 or later (for asset compilation)

### Installation

1. Clone the repository
2. Install dependencies:
   ```bash
   mix setup
   ```

### Configuration

The application can be configured using environment variables or by modifying the configuration files:

- `LESS_UI_DOCUMENTS_PATH`: Path to the directory containing PDF documents (default: `./documents`)
- `LESS_UI_SEARCH_COMMAND`: Path to the search command (default: `./bin/mock_search.sh`)

For development, a mock search script is provided in `bin/mock_search.sh` that simulates the output of the real search tool.

## Running the Application

```bash
# Start the Phoenix server
mix phx.server
```

Visit [`localhost:4000`](http://localhost:4000) in your browser to use the application.

## Testing

Run the test suite with:

```bash
mix test
```

## Usage

1. Enter a search query in the search box
2. Click "Search" to search through the PDF documents
3. View the search results with file information, page numbers, and text snippets
4. Click "View PDF" to open a PDF viewer for a specific result (coming soon)

## Special Query Terms for Testing

- Queries containing "empty" will return no results
- Queries containing "error" will simulate a search error

## Learn More

- [Design Document](./DESIGN.md): Detailed information about the application design and architecture
- [Phoenix Framework](https://www.phoenixframework.org/): Web framework used for this application
- [LiveView](https://hexdocs.pm/phoenix_live_view/Phoenix.LiveView.html): Real-time user interface library
