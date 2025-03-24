defmodule LessUi.Search do
  @moduledoc """
  Provides search functionality for PDF documents using an external CLI tool.
  """

  @default_documents_path Path.join([File.cwd!() || ".", "documents"])

  # Default search command
  @default_search_command Path.join([File.cwd!() || ".", "bin", "mock_search.sh"])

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
  def search(query, directory \\ nil, options \\ []) do
    # For test environment, use the test-specific functions if specified in options
    if Application.get_env(:less_ui, :env) == :test && Keyword.get(options, :test_mode) do
      case Keyword.get(options, :test_scenario) do
        :empty_results -> search_with_empty_results(query, directory)
        :error -> search_with_error(query, directory)
        :specific_directory -> search_with_directory(query, directory)
        _ -> search_with_test_results(query, directory)
      end
    else
      # Normal execution for non-test environments
      documents_path = directory || Application.get_env(:less_ui, :documents_path, @default_documents_path)
      search_command = Application.get_env(:less_ui, :search_command, @default_search_command)
      
      # Execute the configured search command
      case System.cmd(search_command, [documents_path, query]) do
        {output, 0} ->
          {:ok, parse_search_results(output)}
        {error, _} ->
          {:error, "Search failed: #{error}"}
      end
    end
  rescue
    e -> {:error, "An unexpected error occurred: #{inspect(e)}"}
  end
  
  @doc """
  Parses the output from the search tool into a structured format.
  
  ## Parameters
  
    * `output` - The raw output string from the search tool
  
  ## Returns
  
    * List of search result maps with keys: file, page, text, score
  """
  @spec parse_search_results(String.t()) :: list(map())
  def parse_search_results(output) do
    # Split the output into individual results (separated by blank lines)
    output
    |> String.split("\n\n", trim: true)
    |> Enum.map(&parse_single_result/1)
    |> Enum.filter(&(&1 != nil))
  end
  
  @doc """
  Parses a single search result from the output.
  
  ## Parameters
  
    * `result_text` - The text of a single search result
  
  ## Returns
  
    * Map with keys: file, page, text, score
    * nil if parsing fails
  """
  @spec parse_single_result(String.t()) :: map() | nil
  def parse_single_result(result_text) do
    lines = String.split(result_text, "\n", trim: true)
    
    with [header | rest] <- lines,
         [_, file_and_page] <- Regex.run(~r/\[\d+\] From: (.*)/, header) || [] do
      # Extract file and page number
      {file, page_str} = case Regex.run(~r/(.*) \(Page (\d+)\)/, file_and_page) do
        [_, file, page] -> {file, page}
        _ -> {file_and_page, "1"} # Default to page 1 if not specified
      end
      
      # Extract score
      score_line = Enum.at(rest, 0) || ""
      score = case Regex.run(~r/Score: ([0-9.]+)/, score_line) do
        [_, score_str] -> 
          {score_val, _} = Float.parse(score_str)
          score_val
        _ -> 0.0 # Default score if not found
      end
      
      # Extract page number
      {page, _} = Integer.parse(page_str)
      
      # Find separator lines
      separator_indices = Enum.with_index(rest)
                          |> Enum.filter(fn {line, _} -> String.contains?(line, "─────") end)
                          |> Enum.map(fn {_, idx} -> idx end)
      
      # Extract text between separators
      text = case separator_indices do
        [first, last | _] when first < last -> 
          rest
          |> Enum.slice((first + 1)..(last - 1))
          |> Enum.join("\n")
        _ -> 
          # Fallback if separators aren't found
          rest
          |> Enum.drop(1) # Skip score line
          |> Enum.join("\n")
      end
      
      %{
        file: file,
        page: page,
        text: text,
        score: score
      }
    else
      _ -> nil
    end
  end
  
  @doc """
  Returns predefined test results for testing purposes.
  """
  @spec search_with_test_results(String.t(), String.t() | nil) :: {:ok, list(map())}
  def search_with_test_results(query, _directory \\ nil) do
    {:ok, [
      %{
        file: "/path/to/documents/sample.pdf",
        page: 5,
        text: "This is a sample text containing the query '#{query}'",
        score: 0.95
      }
    ]}
  end
  
  @doc """
  Simulates a search that returns empty results.
  Used for testing the case when no matches are found.
  """
  @spec search_with_empty_results(String.t(), String.t() | nil) :: {:ok, list()}
  def search_with_empty_results(_query, _directory \\ nil) do
    {:ok, []}
  end
  
  @doc """
  Simulates a search that returns an error.
  Used for testing error handling.
  """
  @spec search_with_error(String.t(), String.t() | nil) :: {:error, String.t()}
  def search_with_error(_query, _directory \\ nil) do
    {:error, "An error occurred during the search operation"}
  end
  
  @doc """
  Simulates a search in a specific directory.
  Used for testing directory-specific searches.
  """
  @spec search_with_directory(String.t(), String.t()) :: {:ok, list(map())}
  def search_with_directory(query, directory) do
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
