defmodule LessUiWeb.PageControllerTest do
  use LessUiWeb.ConnCase

  test "GET /", %{conn: conn} do
    conn = get(conn, ~p"/")
    assert html_response(conn, 200) =~ "Welcome to LESS-UI, a Local PDF Search Web Application"
  end
end
