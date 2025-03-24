defmodule LessUiWeb.PdfControllerTest do
  use LessUiWeb.ConnCase, async: true

  describe "PDF Controller" do
    test "serves PDF file when it exists", %{conn: conn} do
      # Use one of the existing PDF files in the documents directory
      documents_path = Path.join([File.cwd!() || ".", "documents"])
      filename = "design.pdf"
      
      # Ensure the file exists
      pdf_path = Path.join(documents_path, filename)
      assert File.exists?(pdf_path), "Test PDF file #{pdf_path} does not exist"
      
      # Make the request to the PDF controller
      conn = get(conn, ~p"/pdf/#{filename}")
      
      # Assert that the response is successful and has the correct content type
      assert conn.status == 200
      assert get_content_type(conn) =~ "application/pdf"
      assert get_resp_header(conn, "content-disposition") == ["inline; filename=\"#{filename}\""]
    end
    
    test "returns 404 when PDF file does not exist", %{conn: conn} do
      # Make the request to the PDF controller with a non-existent file
      conn = get(conn, ~p"/pdf/nonexistent.pdf")
      
      # Assert that the response is a 404
      assert conn.status == 404
    end
    
    test "sanitizes filename to prevent directory traversal", %{conn: conn} do
      # Make the request to the PDF controller with a path traversal attempt
      conn = get(conn, "/pdf/..%2Fconfig%2Fconfig.exs")
      
      # Assert that the response is a 404 (since we sanitize the filename)
      assert conn.status == 404
    end
  end
  
  # Helper function to get content type from response
  defp get_content_type(conn) do
    [content_type] = get_resp_header(conn, "content-type")
    content_type
  end
end
