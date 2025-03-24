defmodule LessUiWeb.HomeLiveTest do
  use LessUiWeb.ConnCase, async: true
  import Phoenix.LiveViewTest

  describe "Home LiveView" do
    test "renders search form", %{conn: conn} do
      {:ok, view, _html} = live(conn, "/")
      
      assert has_element?(view, "h1", "LESS-UI")
      assert has_element?(view, "input[name='search[query]']")
      assert has_element?(view, "button[type='submit']", "Search")
    end
    
    test "performs search and displays results", %{conn: conn} do
      # Setup test environment
      Application.put_env(:less_ui, :env, :test)
      
      {:ok, view, _html} = live(conn, "/")
      
      # Submit search form with a test query
      view
      |> element("form")
      |> render_submit(%{search: %{query: "test query"}})
      
      # Wait for async search to complete
      :timer.sleep(100)
      
      # Verify results are displayed
      assert has_element?(view, "h2", "Search Results")
      assert has_element?(view, "button", "View PDF")
    end
    
    test "shows PDF viewer when clicking View PDF button", %{conn: conn} do
      # Setup test environment
      Application.put_env(:less_ui, :env, :test)
      
      {:ok, view, _html} = live(conn, "/")
      
      # Submit search form with a test query
      view
      |> element("form")
      |> render_submit(%{search: %{query: "test query"}})
      
      # Wait for async search to complete
      :timer.sleep(100)
      
      # Click the first View PDF button - use the first one in the list
      [first_button | _] = Floki.find(render(view), "button[phx-click='view_pdf']")
      file = Floki.attribute(first_button, "phx-value-file") |> List.first()
      page = Floki.attribute(first_button, "phx-value-page") |> List.first()
      
      view
      |> render_click("view_pdf", %{"file" => file, "page" => page})
      
      # Verify PDF viewer is displayed
      assert has_element?(view, "div.pdf-viewer")
      assert has_element?(view, "button[phx-click='close_pdf']")
    end
    
    test "closes PDF viewer when clicking Close button", %{conn: conn} do
      # Setup test environment
      Application.put_env(:less_ui, :env, :test)
      
      {:ok, view, _html} = live(conn, "/")
      
      # Submit search form with a test query
      view
      |> element("form")
      |> render_submit(%{search: %{query: "test query"}})
      
      # Wait for async search to complete
      :timer.sleep(100)
      
      # Click the first View PDF button - use the first one in the list
      [first_button | _] = Floki.find(render(view), "button[phx-click='view_pdf']")
      file = Floki.attribute(first_button, "phx-value-file") |> List.first()
      page = Floki.attribute(first_button, "phx-value-page") |> List.first()
      
      view
      |> render_click("view_pdf", %{"file" => file, "page" => page})
      
      # Verify PDF viewer is displayed
      assert has_element?(view, "div.pdf-viewer")
      
      # Click Close button
      view
      |> element("button[phx-click='close_pdf']")
      |> render_click()
      
      # Verify PDF viewer is closed
      refute has_element?(view, "div.pdf-viewer")
    end
  end
end
