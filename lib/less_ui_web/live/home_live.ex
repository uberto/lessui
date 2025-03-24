defmodule LessUiWeb.HomeLive do
  use LessUiWeb, :live_view
  alias LessUi.Search

  @impl true
  def mount(_params, _session, socket) do
    {:ok,
     socket
     |> assign(:query, "")
     |> assign(:results, [])
     |> assign(:search_error, nil)
     |> assign(:loading, false)
     |> assign(:selected_pdf, nil)}
  end

  @impl true
  def handle_event("search", %{"search" => %{"query" => query}}, socket) do
    if String.trim(query) == "" do
      {:noreply, 
       socket
       |> assign(:results, [])
       |> assign(:search_error, nil)
       |> assign(:loading, false)}
    else
      # Show loading state
      socket = 
        socket
        |> assign(:loading, true)
        |> assign(:query, query)
      
      # Perform search asynchronously
      send(self(), {:perform_search, query})
      
      {:noreply, socket}
    end
  end

  @impl true
  def handle_event("view_pdf", %{"file" => file, "page" => page}, socket) do
    # Convert page to integer
    {page_num, _} = Integer.parse(page)
    
    # Extract filename from the full path
    filename = Path.basename(file)
    
    # Log the PDF request for debugging
    IO.puts("Viewing PDF: #{filename}, page #{page_num}")
    
    # Create the URL for the PDF file
    pdf_url = ~p"/pdf/#{filename}"
    
    {:noreply, 
     socket
     |> assign(:selected_pdf, %{file: pdf_url, page: page_num})}
  end

  @impl true
  def handle_event("close_pdf", _params, socket) do
    {:noreply, 
     socket
     |> assign(:selected_pdf, nil)}
  end

  @impl true
  def handle_info({:perform_search, query}, socket) do
    case Search.search(query) do
      {:ok, results} ->
        {:noreply, 
         socket
         |> assign(:results, results)
         |> assign(:search_error, nil)
         |> assign(:loading, false)}
      
      {:error, reason} ->
        {:noreply, 
         socket
         |> assign(:results, [])
         |> assign(:search_error, reason)
         |> assign(:loading, false)}
    end
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="container mx-auto px-4 py-8">
      <h1 class="text-3xl font-bold mb-6">LESS-UI</h1>
      <p class="mb-6 text-lg">Welcome to LESS-UI, a Local PDF Search Web Application</p>
      
      <div class="mb-8">
        <.form for={%{}} as={:search} phx-submit="search" class="flex">
          <input 
            type="text" 
            name="search[query]" 
            value={@query} 
            placeholder="Enter search query..." 
            class="flex-grow px-4 py-2 border border-gray-300 rounded-l-md focus:outline-none focus:ring-2 focus:ring-blue-500 focus:border-transparent"
            autocomplete="off"
          />
          <button 
            type="submit" 
            class="px-4 py-2 bg-blue-500 text-white rounded-r-md hover:bg-blue-600 focus:outline-none focus:ring-2 focus:ring-blue-500 focus:ring-offset-2"
            disabled={@loading}
          >
            <%= if @loading do %>
              <span>Searching...</span>
            <% else %>
              <span>Search</span>
            <% end %>
          </button>
        </.form>
      </div>
      
      <%= if @search_error do %>
        <div class="mb-6 p-4 bg-red-100 text-red-700 rounded-md">
          <p><strong>Error:</strong> <%= @search_error %></p>
        </div>
      <% end %>
      
      <%= if @loading do %>
        <div class="flex justify-center items-center py-12">
          <div class="animate-spin rounded-full h-12 w-12 border-t-2 border-b-2 border-blue-500"></div>
        </div>
      <% else %>
        <%= if @results != [] do %>
          <h2 class="text-xl font-semibold mb-4">Search Results</h2>
          <div class="space-y-6">
            <%= for result <- @results do %>
              <div class="p-4 border border-gray-200 rounded-md hover:shadow-md transition-shadow">
                <div class="flex justify-between items-start mb-2">
                  <h3 class="text-lg font-medium text-blue-600"><%= Path.basename(result.file) %></h3>
                  <span class="text-sm text-gray-500">Page <%= result.page %> | Score: <%= Float.round(result.score, 2) %></span>
                </div>
                <p class="mb-3 text-gray-700"><%= result.text %></p>
                <button 
                  phx-click="view_pdf" 
                  phx-value-file={result.file} 
                  phx-value-page={result.page}
                  class="text-sm px-3 py-1 bg-gray-100 hover:bg-gray-200 text-gray-700 rounded-md transition-colors"
                >
                  View PDF
                </button>
              </div>
            <% end %>
          </div>
        <% else %>
          <%= if @query != "" do %>
            <div class="py-8 text-center text-gray-500">
              <p>No results found for "<%= @query %>"</p>
            </div>
          <% end %>
        <% end %>
      <% end %>
      
      <%= if @selected_pdf do %>
        <div class="fixed inset-0 bg-black bg-opacity-50 flex items-center justify-center z-50">
          <div class="bg-white rounded-lg w-full max-w-5xl h-5/6 flex flex-col">
            <div class="p-4 border-b flex justify-between items-center">
              <h3 class="text-lg font-medium">
                <%= Path.basename(@selected_pdf.file) %> (Page <%= @selected_pdf.page %>)
              </h3>
              <button 
                phx-click="close_pdf"
                class="text-gray-500 hover:text-gray-700 focus:outline-none"
              >
                <svg xmlns="http://www.w3.org/2000/svg" class="h-6 w-6" fill="none" viewBox="0 0 24 24" stroke="currentColor">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M6 18L18 6M6 6l12 12" />
                </svg>
              </button>
            </div>
            <div class="flex-grow p-4 overflow-auto">
              <div id="pdf-viewer" class="pdf-viewer h-full w-full" 
                   phx-update="ignore" 
                   phx-hook="PdfViewer" 
                   data-pdf-url={@selected_pdf.file} 
                   data-pdf-page={@selected_pdf.page}>
                <div class="flex justify-center items-center space-x-4 mb-4">
                  <button id="prev-page" class="px-3 py-1 bg-gray-200 hover:bg-gray-300 rounded-md flex items-center">
                    <svg xmlns="http://www.w3.org/2000/svg" class="h-5 w-5 mr-1" viewBox="0 0 20 20" fill="currentColor">
                      <path fill-rule="evenodd" d="M12.707 5.293a1 1 0 010 1.414L9.414 10l3.293 3.293a1 1 0 01-1.414 1.414l-4-4a1 1 0 010-1.414l4-4a1 1 0 011.414 0z" clip-rule="evenodd" />
                    </svg>
                    Previous
                  </button>
                  <div class="flex items-center">
                    <span class="mr-2">Page</span>
                    <input id="page-num" type="number" min="1" value="1" class="w-12 px-2 py-1 border border-gray-300 rounded-md text-center" />
                    <span class="mx-2">of</span>
                    <span id="page-count">1</span>
                  </div>
                  <button id="next-page" class="px-3 py-1 bg-gray-200 hover:bg-gray-300 rounded-md flex items-center">
                    Next
                    <svg xmlns="http://www.w3.org/2000/svg" class="h-5 w-5 ml-1" viewBox="0 0 20 20" fill="currentColor">
                      <path fill-rule="evenodd" d="M7.293 14.707a1 1 0 010-1.414L10.586 10 7.293 6.707a1 1 0 011.414-1.414l4 4a1 1 0 010 1.414l-4 4a1 1 0 01-1.414 0z" clip-rule="evenodd" />
                    </svg>
                  </button>
                </div>
                <div id="pdf-container" class="h-full w-full bg-gray-100 rounded-md"></div>
              </div>
            </div>
          </div>
        </div>
      <% end %>
    </div>
    """
  end
end
