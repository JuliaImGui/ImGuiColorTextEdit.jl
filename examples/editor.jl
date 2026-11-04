# A small example of embedding a TextEditor in a CImGui window. Run it with:
#
#     julia --project=examples examples/editor.jl

using ImGuiColorTextEdit: ImGuiColorTextEdit as cte, TextEditor, TextDiff, Completions, REPLCompleter

using CImGui: CImGui as ig
using GLFW: GLFW
using ModernGL: ModernGL

const INITIAL_TEXT = """
# Completion works like in the REPL, e.g. type \\alpha and press Tab to insert α
# or \\:pizza: to insert 🍕
function mean_and_std(xs::AbstractVector{<:Real})
    μ = sum(xs) / length(xs)
    σ = sqrt(sum((x - μ)^2 for x in xs) / length(xs))
    return μ, σ
end

println(mean_and_std([1.0, 2.0, 3.0]))
"""

"""
Create an editor with some Julia code in it, which completes identifiers in the
document and like the REPL does (including LaTeX names to Unicode symbols).
"""
function make_editor()
    editor = TextEditor()

    cte.SetLanguage(editor, cte.LookupLanguage("Julia"))
    cte.SetPalette(editor, cte.GetDarkPalette())
    cte.SetShowWhitespacesEnabled(editor, false)
    cte.SetInsertSpacesOnTabs(editor, true)
    cte.SetTabSize(editor, 4)
    cte.SetText(editor, INITIAL_TEXT)

    completions = Completions(cte.DocumentCompleter(), REPLCompleter())
    cte.SetAutoCompleteConfig(editor, completions)

    return editor
end

"""
Create a diff widget for showing the changes made to the editor's initial text.
"""
function make_diff()
    diff = TextDiff()

    cte.SetLanguage(diff, cte.LookupLanguage("Julia"))
    cte.SetPalette(diff, cte.GetDarkPalette())
    cte.SetShowWhitespacesEnabled(diff, false)
    cte.SetTabSize(diff, 4)
    cte.SetSideBySideMode(diff, true)

    return diff
end

# The editor's font size. Unlike the other settings this is part of the ImGui
# state rather than the editor's, so we keep track of it ourselves.
const font_size = Ref(15f0)

"""
Load JuliaMono, which has the Unicode symbols that Julia code uses, with the
color emoji from Twemoji merged in (it uses a format that FreeType can render).
"""
function load_fonts()
    fonts_dir = joinpath(@__DIR__, "fonts")
    atlas = unsafe_load(ig.GetIO().Fonts)
    ig.AddFontFromFileTTF(atlas, joinpath(fonts_dir, "JuliaMono-Regular.ttf"), font_size[])

    config = ig.ImFontConfig()
    config.MergeMode = true
    config.FontLoaderFlags = UInt32(ig.lib.ImGuiFreeTypeLoaderFlags_LoadColor)
    ig.AddFontFromFileTTF(atlas, joinpath(fonts_dir, "Twemoji.Mozilla.ttf"), font_size[], config)

    # The atlas keeps its own copy of the config
    ig.Destroy(config)
end

# Whether to show the diff instead of the editor, and the editor's undo index
# when the diff was last updated (so we know when it needs updating again).
const show_diff = Ref(false)
const diff_undo_index = Ref(-1)

"""
Draw a window with `editor` and some controls for it. The controls include a
checkbox to show the changes made to the editor's initial text in `diff`
instead of the editor.
"""
function draw(editor, diff)
    ig.SetNextWindowSize((800, 600), ig.ImGuiCond_FirstUseEver)
    ig.Begin("Editor", C_NULL, ig.ImGuiWindowFlags_MenuBar)

    if ig.BeginMenuBar()
        if ig.BeginMenu("Edit")
            if ig.MenuItem("Undo", "Ctrl+Z", false, cte.CanUndo(editor))
                cte.Undo(editor)
            end
            if ig.MenuItem("Redo", "Ctrl+Y", false, cte.CanRedo(editor))
                cte.Redo(editor)
            end

            ig.Separator()

            if ig.MenuItem("Select all")
                cte.SelectAll(editor)
            end

            ig.EndMenu()
        end

        ig.EndMenuBar()
    end

    # The display settings apply to both the editor and the diff
    word_wrap = Ref(cte.IsWordWrapEnabled(editor))
    if ig.Checkbox("Word wrap", word_wrap)
        cte.SetWordWrapEnabled(editor, word_wrap[])
        cte.SetWordWrapEnabled(diff, word_wrap[])
    end

    ig.SameLine()
    show_whitespace = Ref(cte.IsShowWhitespacesEnabled(editor))
    if ig.Checkbox("Show whitespace", show_whitespace)
        cte.SetShowWhitespacesEnabled(editor, show_whitespace[])
        cte.SetShowWhitespacesEnabled(diff, show_whitespace[])
    end

    ig.SameLine()
    if ig.Checkbox("Show changes", show_diff)
        # Make sure the diff gets updated below
        diff_undo_index[] = -1
    end

    ig.SameLine()
    if ig.Button("Clear")
        cte.ClearText(editor)
    end

    ig.SameLine()
    ig.SetNextItemWidth(150)
    ig.SliderFloat("Font size", font_size, 8, 40, "%.0f")

    if show_diff[]
        side_by_side = Ref(cte.GetSideBySideMode(diff))
        if ig.Checkbox("Side-by-side", side_by_side)
            cte.SetSideBySideMode(diff, side_by_side[])
        end

        # The text can still change while the diff is shown, e.g. through the
        # Edit menu, and every change moves the undo index.
        undo_index = cte.GetUndoIndex(editor)
        if undo_index != diff_undo_index[]
            cte.SetText(diff, INITIAL_TEXT, cte.GetText(editor))
            diff_undo_index[] = undo_index
        end
    else
        # Cursor positions are 0-based, like everything else in the upstream API
        cursor = cte.GetMainCursorPosition(editor)
        ig.Text("Line $(cursor.line + 1)/$(cte.GetLineCount(editor)), column $(cursor.index + 1)")
    end

    # The editor or diff fills the rest of the window
    ig.PushFont(C_NULL, font_size[])
    if show_diff[]
        cte.Render(diff, "##diff")
    else
        cte.Render(editor, "##editor")
    end
    ig.PopFont()

    ig.End()
end

function main()
    ig.set_backend(:GlfwOpenGL3)

    editor = make_editor()
    diff = make_diff()
    ctx = ig.CreateContext()

    # ImGui's default font doesn't have Greek letters, math symbols or emoji
    load_fonts()

    ig.render(ctx; window_title="ImGuiColorTextEdit.jl") do
        draw(editor, diff)
    end
end

if abspath(PROGRAM_FILE) == @__FILE__
    main()
end
