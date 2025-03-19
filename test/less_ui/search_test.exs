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
  end
end
