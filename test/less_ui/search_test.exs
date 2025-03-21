defmodule LessUi.SearchTest do
  use ExUnit.Case, async: true
  
  alias LessUi.Search
  
  # Set the environment to test
  setup do
    Application.put_env(:less_ui, :env, :test)
    :ok
  end
  
  describe "search/3" do
    test "returns search results for a query" do
      query = "test query"
      
      {:ok, results} = Search.search(query, nil, [test_mode: true])
      
      assert is_list(results)
      assert length(results) > 0
      
      # Check the structure of the first result
      first_result = List.first(results)
      assert is_map(first_result)
      assert Map.has_key?(first_result, :file)
      assert Map.has_key?(first_result, :page)
      assert Map.has_key?(first_result, :text)
      assert Map.has_key?(first_result, :score)
      
      # Check that the query is included in the result text
      assert String.contains?(first_result.text, query)
    end
    
    test "returns empty results when no matches are found" do
      query = "nonexistentquerystring123456789"
      
      {:ok, results} = Search.search(query, nil, [test_mode: true, test_scenario: :empty_results])
      
      assert is_list(results)
      assert Enum.empty?(results)
    end
    
    test "returns error when search fails" do
      query = "error query"
      
      {:error, reason} = Search.search(query, nil, [test_mode: true, test_scenario: :error])
      
      assert is_binary(reason)
      assert String.contains?(reason, "error")
    end
    
    test "can search in a specific directory" do
      query = "directory query"
      directory = "/path/to/documents"
      
      {:ok, results} = Search.search(query, directory, [test_mode: true, test_scenario: :specific_directory])
      
      assert is_list(results)
      assert length(results) > 0
      
      # Check that the directory is used in the file path
      first_result = List.first(results)
      assert String.contains?(first_result.file, directory)
    end
    
    test "search_with_test_results/2 returns expected results" do
      query = "test query"
      
      {:ok, results} = Search.search_with_test_results(query)
      
      assert length(results) == 1
      first_result = List.first(results)
      
      assert first_result.file == "/path/to/documents/sample.pdf"
      assert first_result.page == 5
      assert first_result.score == 0.95
      assert String.contains?(first_result.text, query)
    end
    
    test "search_with_directory/2 returns directory-specific results" do
      query = "directory query"
      directory = "/custom/path"
      
      {:ok, results} = Search.search_with_directory(query, directory)
      
      assert length(results) == 1
      first_result = List.first(results)
      
      assert first_result.file == "#{directory}/document1.pdf"
      assert first_result.page == 2
      assert first_result.score == 0.87
      assert String.contains?(first_result.text, directory)
      assert String.contains?(first_result.text, query)
    end
    
    test "parse_search_results/1 correctly parses search tool output" do
      output = """
      [1] From: /path/to/documents/sample1.pdf (Page 5)
      Score: 0.95
      ────────────────────────────────────────────────────────────────
      This is a sample text from the first document
      ────────────────────────────────────────────────────────────────
      
      [2] From: /path/to/documents/sample2.pdf (Page 10)
      Score: 0.85
      ────────────────────────────────────────────────────────────────
      This is a sample text from the second document
      ────────────────────────────────────────────────────────────────
      """
      
      results = Search.parse_search_results(output)
      
      assert length(results) == 2
      
      [first, second] = results
      
      assert first.file == "/path/to/documents/sample1.pdf"
      assert first.page == 5
      assert first.score == 0.95
      assert first.text == "This is a sample text from the first document"
      
      assert second.file == "/path/to/documents/sample2.pdf"
      assert second.page == 10
      assert second.score == 0.85
      assert second.text == "This is a sample text from the second document"
    end
  end
end
