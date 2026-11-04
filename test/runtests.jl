using Test

using Aqua: Aqua
using ImGuiColorTextEdit: ImGuiColorTextEdit as cte, TextEditor, TextDiff, Completions, REPLCompleter, DocumentCompleter

using GLFW: GLFW
using ModernGL: ModernGL
using CImGui: CImGui as ig
ig.set_backend(:GlfwOpenGL3)

using ImGuiTestEngine: ImGuiTestEngine as te, @register_test, @imcheck,
    SetRef, ItemClick, ItemCheck, MenuClick

# The example defines make_editor()/make_diff()/draw(), which we test below
include(joinpath(@__DIR__, "..", "examples", "editor.jl"))


@testset "TextEditor" begin
    ctx = ig.CreateContext()
    editor = TextEditor()

    @test cte.IsEmpty(editor)

    cte.SetText(editor, "foo\nbar\n")
    @test cte.GetText(editor) == "foo\nbar\n"
    @test cte.GetLineCount(editor) == 3
    @test cte.GetLineText(editor, 1) == "bar"
    @test cte.GetSectionText(editor, cte.DocPos(0, 0), cte.DocPos(0, 3)) == "foo"

    # Undo/redo
    cte.ReplaceSectionText(editor, cte.DocPos(0, 0), cte.DocPos(0, 3), "baz")
    @test cte.GetText(editor) == "baz\nbar\n"
    @test cte.CanUndo(editor)
    cte.Undo(editor)
    @test cte.GetText(editor) == "foo\nbar\n"

    # Languages and palettes
    cte.SetLanguage(editor, cte.LookupLanguage("C++"))
    @test cte.HasLanguage(editor)
    @test cte.GetLanguageName(editor) == "C++"
    palette = cte.GetDarkPalette()
    cte.SetPalette(editor, palette)
    @test cte.GetPalette(editor)[cte.Color_keyword] == palette[cte.Color_keyword]

    # Smoke test for the finalizer, which is normally run by the GC
    finalize(editor)

    ig.DestroyContext(ctx)
end

@testset "TextDiff" begin
    ctx = ig.CreateContext()
    diff = TextDiff()

    cte.SetText(diff, "foo\n", "bar\n")
    cte.SetSideBySideMode(diff, true)
    @test cte.GetSideBySideMode(diff)

    finalize(diff)
    ig.DestroyContext(ctx)
end

# Run the example under the test engine and poke at it
@testset "Example" begin
    ctx = ig.CreateContext()

    # Don't load/save window state, otherwise the tests would depend on
    # whatever happens to be in imgui.ini.
    ig.GetIO().IniFilename = C_NULL

    engine = te.CreateContext(; exit_on_completion=true)
    editor = make_editor()
    diff = make_diff()

    @register_test(engine, "example", "editor") do
        SetRef("Editor")
        @imcheck cte.GetText(editor) == INITIAL_TEXT

        # Toggling a checkbox should update the editor and the diff
        @imcheck !cte.IsWordWrapEnabled(editor)
        @imcheck !cte.IsWordWrapEnabled(diff)
        ItemCheck("Word wrap")
        @imcheck cte.IsWordWrapEnabled(editor)
        @imcheck cte.IsWordWrapEnabled(diff)
        @imcheck !cte.IsShowWhitespacesEnabled(editor)
        @imcheck !cte.IsShowWhitespacesEnabled(diff)
        @imcheck cte.IsInsertSpacesOnTabs(editor)

        # The font size slider
        te.ItemInputValue("Font size", 20.0)
        @imcheck font_size[] == 20
        te.ItemInputValue("Font size", 15.0)

        # As should clicking the button
        ItemClick("Clear")
        @imcheck cte.IsEmpty(editor)

        # Typing into the editor should end up in the text, and undoing it
        # through the menu should remove it again. Note that GetText() ends a
        # non-empty last line with a newline.
        cte.SetFocus(editor)
        te.Yield()
        te.KeyChars("hi")
        te.Yield()
        te.Yield()
        @imcheck cte.GetText(editor) == "hi\n"

        # Undo is recorded per-keystroke, so undoing through the menu should
        # remove the last character we typed.
        MenuClick("Edit/Undo")
        @imcheck cte.GetText(editor) == "h\n"

        # Tab inserts spaces up to the next tab stop
        cte.SetFocus(editor)
        te.Yield()
        te.KeyPress(ig.ImGuiKey_Tab)
        te.Yield(2)
        @imcheck cte.GetText(editor) == "h   \n"

        # Showing the changes should swap the editor for the diff
        @imcheck !te.ItemExists("Side-by-side")
        ItemCheck("Show changes")
        @imcheck show_diff[]
        @imcheck cte.GetSideBySideMode(diff)
        te.ItemUncheck("Side-by-side")
        @imcheck !cte.GetSideBySideMode(diff)

        # The diff should follow changes made while it's shown
        index = cte.GetUndoIndex(editor)
        MenuClick("Edit/Undo")
        te.Yield()
        @imcheck cte.GetUndoIndex(editor) != index
        @imcheck diff_undo_index[] == cte.GetUndoIndex(editor)

        te.ItemUncheck("Show changes")
        @imcheck !show_diff[]
    end

    ig.render(ctx; engine) do
        draw(editor, diff)
    end

    @test te.GetResultSummary(engine) == te.ImGuiTestEngineResultSummary(1, 1, 0)

    te.DestroyContext(engine)
end

# Completes words from a fixed list, to check that completers can be combined
struct WordCompleter <: cte.AbstractCompleter
    words::Vector{String}
end

function cte.complete!(completer::WordCompleter, state::Ptr{cte.AutoCompleteState})
    term = cte.GetSearchTerm(state)
    if isempty(term)
        return false
    end

    matches = filter(word -> startswith(word, term), completer.words)
    for word in matches
        cte.AddSuggestion(state, word, C_NULL)
    end

    # Leave anything we can't complete to the next completer
    return !isempty(matches)
end

@testset "Julia language and autocomplete" begin
    ctx = ig.CreateContext()
    ig.GetIO().IniFilename = C_NULL

    editor = TextEditor()
    cte.SetLanguage(editor, cte.LookupLanguage("Julia"))
    @test cte.GetLanguageName(editor) == "Julia"

    completions = Completions(WordCompleter(["foobar"]), REPLCompleter(), DocumentCompleter())
    cte.SetTriggerDelay(completions.config, 0)
    cte.SetAutoCompleteConfig(editor, completions)

    # The editor keeps its own copy of the config, and SetAutoCompleteConfig()
    # keeps the completers alive.
    completions = nothing
    GC.gc()

    # Smoke test, these are replaced by the callback once autocomplete starts
    cte.SetAutoCompleteSuggestions(editor, ["a", "b"], ["A", "B"])
    @test_throws ArgumentError cte.SetAutoCompleteSuggestions(editor, ["a"], String[])

    engine = te.CreateContext(; exit_on_completion=true)

    @register_test(engine, "julia", "autocomplete") do
        SetRef("JuliaEditor")
        cte.SetFocus(editor)
        te.Yield()

        # Type `text` and pick the first suggestion
        complete = text -> begin
            te.KeyChars(text)
            te.Yield(3)
            te.KeyPress(ig.ImGuiKey_Tab)
            te.Yield(3)
        end

        # The REPL completes LaTeX names straight to the symbol, and only
        # replaces the part from the backslash.
        complete("x\\alp")
        @imcheck cte.GetText(editor) == "xα\n"

        # The first completer handles the terms it knows about
        complete(" fo")
        @imcheck cte.GetText(editor) == "xα foobar\n"

        # And the REPL handles identifiers and fields too
        complete(" printl")
        @imcheck cte.GetText(editor) == "xα foobar println\n"
        complete(" Base.somethin")
        @imcheck cte.GetText(editor) == "xα foobar println Base.something\n"

        # Emoji names are completed straight to the symbol too
        complete(" \\:pizz")
        @imcheck cte.GetText(editor) == "xα foobar println Base.something 🍕\n"

        # Only the text up to the cursor is replaced, even if it's followed by
        # word characters
        te.KeyChars(" ^2")
        te.KeyPress(ig.ImGuiKey_LeftArrow)
        te.KeyPress(ig.ImGuiKey_LeftArrow)
        complete("\\alp")
        @imcheck cte.GetText(editor) == "xα foobar println Base.something 🍕 α^2\n"

        # Identifiers that the REPL doesn't know about are completed from the
        # document
        te.KeyPress(ig.ImGuiKey_End)
        te.KeyChars(" my_variable")
        te.Yield(3)
        @imcheck issubset(["foobar", "my_variable"], cte.document_identifiers(editor))
        complete(" my_va")
        @imcheck cte.GetText(editor) == "xα foobar println Base.something 🍕 α^2 my_variable my_variable\n"

        # Suggestions from different completers are merged, so the REPL's
        # `println` is followed by `println_custom` from the document.
        te.KeyChars(" println_custom printl")
        te.Yield(3)
        te.KeyPress(ig.ImGuiKey_DownArrow)
        te.Yield()
        te.KeyPress(ig.ImGuiKey_Tab)
        te.Yield(3)
        @imcheck cte.GetText(editor) == "xα foobar println Base.something 🍕 α^2 my_variable my_variable println_custom println_custom\n"

        # Numbers aren't completed, so Tab inserts a tab instead of a global
        cte.ClearText(editor)
        complete("1")
        complete(" 1.")
        @imcheck cte.GetText(editor) == "1\t 1.\t\n"

        # But LaTeX names after a number are
        complete(" 2\\alp")
        @imcheck cte.GetText(editor) == "1\t 1.\t 2α\n"

        # With symbols_only only LaTeX and emoji names are completed
        symbol_completions = Completions(REPLCompleter(; symbols_only=true))
        cte.SetTriggerDelay(symbol_completions.config, 0)
        cte.SetAutoCompleteConfig(editor, symbol_completions)
        cte.ClearText(editor)
        complete("printl")
        complete(" Base.")
        complete(" \\alp")
        complete(" \\:pizz")
        @imcheck cte.GetText(editor) == "printl\t Base.\t α 🍕\n"
    end

    ig.render(ctx; engine) do
        ig.Begin("JuliaEditor")
        cte.Render(editor, "##editor")
        ig.End()
    end

    @test te.GetResultSummary(engine) == te.ImGuiTestEngineResultSummary(1, 1, 0)

    # Note that ig.render() destroys ctx for us
    te.DestroyContext(engine)
end

@testset "Aqua" begin
    Aqua.test_all(cte)
end
