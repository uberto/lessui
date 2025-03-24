# PDF Viewer Documentation

## Overview

LESS-UI integrates PDF.js to provide in-browser PDF viewing capabilities. The PDF viewer allows users to view search results directly in the application without needing to download the PDF files or use an external viewer.

## Features

- **In-browser PDF rendering**: View PDF documents directly in the web application
- **Page navigation**: Navigate through PDF documents using:
  - Previous/Next page buttons
  - Direct page number input
  - Page count display
- **Modal interface**: PDF viewer opens in a modal dialog for easy viewing and navigation
- **Integration with search results**: Jump directly to the specific page mentioned in search results

## Implementation Details

### Components

1. **PDF.js Library**: An open-source JavaScript library for rendering PDFs in the browser
2. **PDF Viewer Hook**: A LiveView JavaScript hook that handles PDF loading and rendering
3. **PDF Controller**: An Elixir controller that serves PDF files from the server
4. **LiveView Integration**: Integration with the LiveView component for a seamless user experience

### File Structure

- `assets/js/hooks/pdf_viewer.js`: JavaScript hook for PDF.js integration
- `lib/less_ui_web/controllers/pdf_controller.ex`: Controller for serving PDF files
- `lib/less_ui_web/live/home_live.ex`: LiveView component with PDF viewer modal

## Usage

### For Users

1. Enter a search query in the search box
2. View the search results
3. Click "View PDF" on any result to open the PDF viewer
4. Use the navigation controls to browse through the PDF:
   - Click "Previous" or "Next" to move between pages
   - Enter a page number in the input field to jump to a specific page
   - View the current page number and total pages in the document

### For Developers

#### Adding the PDF Viewer to a LiveView Component

```elixir
# In your LiveView template
<div id="pdf-viewer" 
     phx-update="ignore" 
     phx-hook="PdfViewer" 
     data-pdf-url={pdf_url} 
     data-pdf-page={page_number}>
  <div class="navigation-controls">
    <!-- Navigation controls here -->
  </div>
  <div id="pdf-container"></div>
</div>
```

#### Handling PDF View Events

```elixir
# In your LiveView module
def handle_event("view_pdf", %{"file" => file, "page" => page}, socket) do
  {page_num, _} = Integer.parse(page)
  filename = Path.basename(file)
  pdf_url = ~p"/pdf/#{filename}"
  {:noreply, socket |> assign(:selected_pdf, %{file: pdf_url, page: page_num})}
end
```

## Troubleshooting

- **PDF not displaying**: Ensure the PDF file exists in the documents directory and the path is correct
- **Page navigation issues**: Check the browser console for any JavaScript errors
- **PDF.js loading errors**: Verify that the PDF.js library is properly loaded in the application

## Future Enhancements

- Zoom controls for adjusting the PDF view
- Text selection and copying
- PDF search functionality within the viewer
- Annotations and highlighting
