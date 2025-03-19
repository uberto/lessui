defmodule LessUi.Search do
  @moduledoc """
  Provides search functionality for PDF documents using an external CLI tool.
  """

  @doc """
  Searches for the given query in PDF documents.
  
  ## Parameters
  
    * `query` - The search query string
    * `directory` - Optional directory path to search in (defaults to configured path)
    * `options` - Additional search options
  
  ## Returns
  
    * `{:ok, results}` - List of search results
    * `{:error, reason}` - Error with reason
  """
  @spec search(String.t(), String.t() | nil, keyword()) :: {:ok, list(map())} | {:error, any()}
  def search(query, _directory \\ nil, _options \\ []) do
    # This is a placeholder implementation
    # In a real implementation, this would call the external CLI tool
    
    # Mock successful search result for now
    {:ok, [
      %{
        file: "sample.pdf",
        page: 1,
        text: "This is a sample text containing the query '#{query}'",
        score: 0.95
      }
    ]}
  end
  
  @doc """
  Simulates a search that returns empty results.
  Used for testing the case when no matches are found.
  """
  @spec search_with_empty_results(String.t(), String.t() | nil, keyword()) :: {:ok, list()}
  def search_with_empty_results(_query, _directory \\ nil, _options \\ []) do
    {:ok, []}
  end
  
  @doc """
  Simulates a search that returns an error.
  Used for testing error handling.
  """
  @spec search_with_error(String.t(), String.t() | nil, keyword()) :: {:error, String.t()}
  def search_with_error(_query, _directory \\ nil, _options \\ []) do
    {:error, "An error occurred during the search operation"}
  end
  
  @doc """
  Simulates a search in a specific directory.
  Used for testing directory-specific searches.
  """
  @spec search_with_directory(String.t(), String.t(), keyword()) :: {:ok, list(map())}
  def search_with_directory(query, directory, _options \\ []) do
    {:ok, [
      %{
        file: "#{directory}/document1.pdf",
        page: 2,
        text: "This is a sample text from #{directory} containing the query '#{query}'",
        score: 0.87
      }
    ]}
  end
end
