```@meta
CurrentModule = ImGuiColorTextEdit
CollapsedDocStrings = true
```

# API

!!! note
    We document the bindings here, but this is not a replacement for the
    upstream documentation. For more detail you can click the links in the
    docstrings to the upstream source to view any comments.

All the examples below assume that you have already evaluated:
```julia
using CImGui: CImGui as ig
using ImGuiColorTextEdit: ImGuiColorTextEdit as cte, TextEditor
```

```@contents
Pages = ["api.md"]
Depth = 3
```

## Types

```@docs
TextEditor
TextDiff
AutoCompleteConfig
Palette
Base.getindex(::Palette, ::lib.Color)
Base.setindex!(::Palette, ::Integer, ::lib.Color)
```

## TextEditor

```@ctedocs
Class = TextEditor
```

## TextDiff

```@ctedocs
Class = TextDiff
```

## Autocompletion

The simplest way to set up autocompletion is with [`Completions`](@ref), which
combines one or more [`AbstractCompleter`](@ref)s. For example, to complete like
the Julia REPL does (identifiers, fields, and LaTeX names like `\alpha` to `α`)
and also complete identifiers that are already in the document:
```julia
completions = cte.Completions(cte.REPLCompleter(), cte.DocumentCompleter())
cte.SetAutoCompleteConfig(editor, completions)
```

Other completions can be added by subtyping [`AbstractCompleter`](@ref) and
passing it to [`Completions`](@ref) too. By default the suggestions of all the
completers are merged in order, and completers should return `false` for terms
they don't handle:
```julia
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

    return !isempty(matches)
end

completions = cte.Completions(WordCompleter(["foo", "bar"]), cte.REPLCompleter())
```

```@docs
Completions
SetAutoCompleteConfig(::TextEditor, ::Completions)
REPLCompleter
DocumentCompleter
AbstractCompleter
complete!
trigger_characters
word_characters
replace_from!
```

### Low-level API

An [`AutoCompleteConfig`](@ref) sets a callback that's called with a
`Ptr{AutoCompleteState}` whenever the editor needs suggestions. Create it with
`@cfunction(callback, Cvoid, (Ptr{cte.AutoCompleteState},))`, and use the
`AutoCompleteState` functions below inside the callback. It mustn't throw, since
it's called from C++.

```@docs
SetAutoCompleteSuggestions
```

```@ctedocs
Class = AutoCompleteConfig
```

```@ctedocs
Class = AutoCompleteState
```

```@ctedocs
Class = TrieAutoComplete
```

## Codepoint helpers

```@ctedocs
Class = CodePoint
```

## Everything else

```@ctedocs
Class = <remaining>
```
