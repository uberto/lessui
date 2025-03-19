defmodule LessUiWeb.HomeLive do
  use LessUiWeb, :live_view

  @impl true
  def mount(_params, _session, socket) do
    {:ok, socket}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="container mx-auto px-4 py-8">
      <h1 class="text-3xl font-bold mb-4">Hello World!</h1>
      <p class="mb-4">Welcome to LESS-UI, a Local PDF Search Web Application</p>
    </div>
    """
  end
end
