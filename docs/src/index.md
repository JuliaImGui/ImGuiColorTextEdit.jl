```@meta
CurrentModule = ImGuiColorTextEdit
```

# ImGuiColorTextEdit.jl

Julia bindings for
[ImGuiColorTextEdit](https://github.com/goossens/ImGuiColorTextEdit), a
syntax-highlighting code editor widget for [Dear ImGui](https://github.com/ocornut/imgui).
It's meant to be used with programs
written with [CImGui.jl](https://juliaimgui.github.io/ImGuiDocs.jl/cimgui), and
like CImGui.jl most of the code is generated automatically from the
[cimCTE](https://github.com/cimgui/cimCTE) C bindings.

Things to be aware of:
- All positions and indices (lines, columns, cursors, etc) are 0-based, just
  like the upstream C++ API.
- The functions are named after the upstream methods with the class prefix
  stripped, and dispatch on their first argument. e.g. `TextEditor::SetText()`
  and `TextDiff::SetText()` are both [`SetText()`](@ref), called as
  `SetText(editor, "...")` and `SetText(diff, "...", "...")`.
- Enum values are prefixed with the name of their enum,
  e.g. `TextEditor::Color::keyword` is `Color_keyword`.

Here's a quick example:
```julia
using ImGuiColorTextEdit: ImGuiColorTextEdit as cte, TextEditor

using CImGui: CImGui as ig

# Set up the backend for CImGui
using GLFW: GLFW
using ModernGL: ModernGL
ig.set_backend(:GlfwOpenGL3)

editor = TextEditor()
cte.SetLanguage(editor, cte.LookupLanguage("C++"))
cte.SetText(editor, "int main() { return 0; }\n")

ctx = ig.CreateContext()
ig.render(ctx) do
    ig.Begin("Editor")
    cte.Render(editor, "##editor")
    ig.End()
end
```

There's a slightly larger example in
[`examples/editor.jl`](https://github.com/JuliaImGui/ImGuiColorTextEdit.jl/blob/master/examples/editor.jl),
which you can run with:
```bash
julia --project=examples examples/editor.jl
```

Note that you will need to instantiate the `examples/` environment first.
