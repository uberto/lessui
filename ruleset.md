## **PROJECT: LESS-UI a Local PDF Search Web Application**  
**Tech Stack:** Elixir Phoenix (LiveView), External CLI Search Tool, PDF.js  

### **FEATURES**
- Search interface for users to query documents.
- Uses an external CLI tool for vector-based search.
- Returns up to 10 relevant matches (configurable).
- Displays matching text snippets.
- Embeds an in-browser PDF viewer for reading results.

### **ARCHITECTURE**  
- **Single Phoenix Application** for backend + frontend.  
- **External CLI Search Tool**: Called via system commands, returns JSON results.  
- **Local PDF Storage**: Filesystem-based storage, served via Phoenix.  
- **LiveView UI**: Real-time search experience, no separate frontend.  

### **SEARCH TOOL INTEGRATION**  
#### **Command to Execute Search**
```bash
poetry run python -m less.searcher /path/to/your/documents "search query"
```
#### **Expected CLI Response Format**
```
[1] From: sample_document.pdf (Page 3)
Score: 0.92
────────────────────────────────────────────────────────────────
Matching text snippet with context...
────────────────────────────────────────────────────────────────
```
- Each entry contains: **Filename**, **Page Number**, **Relevance Score**, **Snippet**.  
- Phoenix backend **parses this output** and structures results for UI display.  

### **DATA FLOW**  
1. User submits a **query** in LiveView UI.  
2. Phoenix **executes CLI tool**, captures output.  
3. Backend **parses search results** into structured format.  
4. UI **displays matches** with text snippets & PDF links.  
5. On selection, UI **renders the PDF page** using PDF.js.  

### **TESTING STRATEGY**  
#### **Unit Tests (ExUnit)**
```elixir
defmodule MyApp.SearchTest do
  use ExUnit.Case, async: true
  alias MyApp.Search

  test "search_query/1 returns expected results" do
    query = "example"
    results = Search.search_query(query)
    assert length(results) > 0
  end
end
```
#### **Acceptance Tests (Hound)**
```elixir
defmodule MyAppWeb.SearchFeatureTest do
  use MyAppWeb.ConnCase
  use Hound.Helpers

  setup do
    Hound.start_session()
    :ok
  end

  test "user searches and sees results" do
    navigate_to("http://localhost:4000")
    fill_field({:name, "search"}, "example query")
    click({:css, "button[type=submit]"})
    assert visible_page_text() =~ "Search Results"
  end

  teardown do
    Hound.end_session()
  end
end
```

### **DESIGN PRINCIPLES (FOUR RULES OF SIMPLE DESIGN)**
1. **Passes tests**: Features must have automated test coverage.  
2. **Expresses intent clearly**: Code must be easy to understand.  
3. **Avoids duplication**: No redundant logic.  
4. **Minimal components**: Reduce complexity, keep architecture simple.  

### **SECURITY CONSIDERATIONS** (Future Milestone)  
- No **authentication** required in v1.  
- Sanitize and validate **search queries** to prevent injection.  
- Restrict **CLI execution** to prevent command injection risks.  

### **Windsurf Agent Rules**
1. **Run tests after making changes—always validate correctness.**
2. **Check Git diffs before finalizing modifications.**
3. **No automatic commits—all commits need explicit approval.**
4. **Verify after every task—once a task is done, run all tests again to catch any regressions.**

