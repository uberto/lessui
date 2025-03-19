defmodule LessUi.SearchTest do
  use ExUnit.Case, async: true
  
  alias LessUi.Search
  
  describe "search/3" do
    test "returns search results for a query" do
      query = "test query"
      
      {:ok, results} = Search.search(query)
      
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
      
      {:ok, results} = Search.search_with_empty_results(query)
      
      assert is_list(results)
      assert Enum.empty?(results)
    end
    
    test "returns error when search fails" do
      query = "error query"
      
      {:error, reason} = Search.search_with_error(query)
      
      assert is_binary(reason)
      assert String.contains?(reason, "error")
    end
    
    test "can search in a specific directory" do
      query = "directory query"
      directory = "/path/to/documents"
      
      {:ok, results} = Search.search_with_directory(query, directory)
      
      assert is_list(results)
      assert length(results) > 0
      
      # Check that the directory is used in the file path
      first_result = List.first(results)
      assert String.contains?(first_result.file, directory)
    end
  end
end
