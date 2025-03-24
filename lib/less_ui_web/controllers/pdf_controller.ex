defmodule LessUiWeb.PdfController do
  use LessUiWeb, :controller

  @documents_path Path.join([File.cwd!() || ".", "documents"])

  @doc """
  Serves a PDF file from the documents directory.
  """
  def show(conn, %{"filename" => filename}) do
    # Sanitize the filename to prevent directory traversal attacks
    sanitized_filename = Path.basename(filename)
    pdf_path = Path.join(@documents_path, sanitized_filename)

    if File.exists?(pdf_path) do
      conn
      |> put_resp_content_type("application/pdf")
      |> put_resp_header("content-disposition", "inline; filename=\"#{sanitized_filename}\"")
      |> send_file(200, pdf_path)
    else
      conn
      |> put_status(:not_found)
      |> put_view(LessUiWeb.ErrorHTML)
      |> render("404.html")
    end
  end
end
