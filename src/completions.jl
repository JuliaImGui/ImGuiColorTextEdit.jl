using REPL: REPLCompletions

"""
Supertype for autocompleters that can be combined with [`Completions`](@ref).

Subtypes must implement [`complete!`](@ref), and can implement
[`trigger_characters`](@ref) and [`word_characters`](@ref).
"""
abstract type AbstractCompleter end

"""
    complete!(completer::AbstractCompleter, state::Ptr{AutoCompleteState}, editor::TextEditor)::Bool
    complete!(completer::AbstractCompleter, state::Ptr{AutoCompleteState})::Bool

Add suggestions for the current search term to `state` (see the
`AutoCompleteState` functions, e.g. [`GetSearchTerm()`](@ref) and
[`AddSuggestion()`](@ref)). Return `true` if `completer` handled the search term,
otherwise its suggestions are ignored. See [`Completions`](@ref) for how the
suggestions of multiple completers are combined.

Completers that need more context than the search term (e.g. the rest of the
line) can implement the method that takes the `editor`, the others only need to
implement the one without it.

Use [`replace_from!`](@ref) to replace only the end of the search term.
"""
function complete! end

complete!(completer::AbstractCompleter, state::Ptr{AutoCompleteState}, ::TextEditor) = complete!(completer, state)

"""
$(TYPEDSIGNATURES)

Characters (besides letters, digits and `_`) that start autocompletion when
typed.
"""
trigger_characters(::AbstractCompleter) = ""

"""
$(TYPEDSIGNATURES)

Characters (besides letters, digits and `_`) that are part of a search term.
"""
word_characters(::AbstractCompleter) = ""

"""
$(TYPEDSIGNATURES)

Make the picked suggestion replace the search term from byte index `i` onwards,
instead of the whole search term. See also [`SetReplacementStart()`](@ref) and
[`SetReplacementEnd()`](@ref).
"""
function replace_from!(state::Ptr{AutoCompleteState}, i::Integer)
    term = GetSearchTerm(state)
    start = GetSearchTermStart(state)

    # DocPos indices count codepoints, not bytes
    SetReplacementStart(state, DocPos(start.line, start.index + length(term, 1, prevind(term, i))))
end

# The text to insert for a REPL completion
@static if isdefined(REPLCompletions, :named_completion)
    # julia#54800 (Julia 1.12)
    repl_completion_text(completion) = REPLCompletions.named_completion(completion).completion::String
else
    repl_completion_text(completion) = REPLCompletions.completion_text(completion)::String
end

"""
    REPLCompleter(; context_module=Main, symbols_only=false)

Completes like the Julia REPL does, using its completion engine: identifiers and
fields from `context_module` (e.g. `printl` or `Base.so`), LaTeX names (e.g.
`\\alpha` to `α`), emoji names (e.g. `\\:pizza:` to `🍕`), and paths in strings.
Unlike the REPL, LaTeX and emoji names are completed straight to their symbol.

With `symbols_only=true` only LaTeX and emoji names are completed, and
`context_module` is unused.

Like the REPL, this also completes inside strings, so [`Completions`](@ref)
enables [`SetTriggerInStrings()`](@ref) when it includes a `REPLCompleter`. This
is also needed for emoji names, since the editor sees `:pizza` as a symbol and
colors it like a string.

The current line up to the cursor is used as context, so completions that need
the previous lines (e.g. keyword arguments in a multi-line call) aren't
supported.
"""
Base.@kwdef struct REPLCompleter <: AbstractCompleter
    context_module::Module = Main
    symbols_only::Bool = false
end

# `.` is only for fields
trigger_characters(completer::REPLCompleter) = completer.symbols_only ? "\\" : "\\."
# `:+-` are for emoji names like `\:+1:`
word_characters(::REPLCompleter) = "\\^_:+-"

function complete!(completer::REPLCompleter, state::Ptr{AutoCompleteState}, editor::TextEditor)
    # The line up to the cursor. DocPos indices count codepoints, not bytes.
    cursor = GetSearchTermEnd(state)
    line = GetLineText(editor, cursor.line)
    prefix = line[1:nextind(line, 0, Int(cursor.index))]
    if isempty(prefix)
        return false
    end

    if completer.symbols_only
        # This is what completions() tries first, before anything else
        success, (comps, range, should_complete) = REPLCompletions.bslash_completions(prefix, lastindex(prefix))
        if !success
            return false
        end
    else
        comps, range, should_complete = REPLCompletions.completions(prefix, lastindex(prefix), completer.context_module)
    end

    # Things like method signatures are only for showing, not inserting
    if !should_complete || isempty(comps)
        return false
    end

    # After a number the REPL completes the empty identifier following it (as
    # in `2x`), which would suggest every global whenever a number is typed.
    before = prefix[1:prevind(prefix, first(range))]
    if isempty(range) && occursin(r"(?:^|[^\w!′.])\d[\w.]*$", before)
        return false
    end

    # Replace the range that the REPL would, which can start before the search
    # term (e.g. `Base.so`) and ends at the cursor.
    start = length(prefix, 1, prevind(prefix, first(range)))
    SetReplacementStart(state, DocPos(cursor.line, start))
    SetReplacementEnd(state, cursor)

    for text in unique(repl_completion_text.(comps))
        symbol = get(REPLCompletions.latex_symbols, text, nothing)
        if isnothing(symbol)
            symbol = get(REPLCompletions.emoji_symbols, text, nothing)
        end

        if isnothing(symbol)
            AddSuggestion(state, text, C_NULL)
        else
            AddSuggestion(state, symbol, "$(text)  $(symbol)")
        end
    end

    return true
end

# IterateIdentifiers()'s callback takes no user data, so it collects into this
const identifier_buffer = Base.Lockable(Set{String}())

# Called from C++, so must never throw
function collect_identifier(identifier::Cstring)::Cvoid
    try
        push!(identifier_buffer[], unsafe_string(identifier))
    catch ex
        @error "Collecting identifier failed" exception=(ex, catch_backtrace())
    end

    return nothing
end

# The unique identifiers in `editor`, according to its syntax highlighting
function document_identifiers(editor::TextEditor)::Set{String}
    @lock identifier_buffer begin
        buffer = identifier_buffer[]
        IterateIdentifiers(editor, @cfunction(collect_identifier, Cvoid, (Cstring,)))
        identifiers = copy(buffer)
        empty!(buffer)

        identifiers
    end
end

"""
    DocumentCompleter()

Completes identifiers that are already in the document. These come from the
editor's syntax highlighting, so keywords, comments, strings, symbols and macro
names are left out, and a just-typed identifier may be missing until its line has
been recolored.

```julia
completions = Completions(REPLCompleter(), DocumentCompleter())
```
"""
struct DocumentCompleter <: AbstractCompleter end

function complete!(::DocumentCompleter, state::Ptr{AutoCompleteState}, editor::TextEditor)
    term = GetSearchTerm(state)
    if isempty(term)
        return false
    end

    # The term being typed is in the document too
    matches = sort!([word for word in document_identifiers(editor) if word != term && startswith(word, term)])
    for word in matches
        AddSuggestion(state, word, C_NULL)
    end

    return !isempty(matches)
end

# The autocomplete callback used by Completions, which finds the editor and its
# `Completions` through the user data (see EditorCompletions).
function completions_callback(state::Ptr{AutoCompleteState})::Cvoid
    # This is called from C++, so nothing may be thrown from here
    try
        binding = unsafe_pointer_to_objref(GetUserData(state))::EditorCompletions
        editor = binding.editor.value
        if isnothing(editor)
            return nothing
        end

        completions = binding.completions
        start = GetReplacementStart(state)
        stop = GetReplacementEnd(state)

        # The merged suggestions and labels, and the range they replace
        suggestions = String[]
        labels = String[]
        range = nothing

        for completer in completions.completers
            # Start every completer from a clean state
            ClearSuggestions(state)
            SetReplacementStart(state, start)
            SetReplacementEnd(state, stop)

            if !complete!(completer, state, editor::TextEditor)
                continue
            elseif !completions.merge
                return nothing
            end

            # Suggestions replacing a different range than the first completer's
            # can't be shown together with them, so they're dropped.
            completer_range = (GetReplacementStart(state), GetReplacementEnd(state))
            if isnothing(range)
                range = completer_range
            elseif completer_range != range
                continue
            end

            for i in 0:Int(GetSuggestionCount(state)) - 1
                suggestion = GetSuggestion(state, i)
                if suggestion in suggestions
                    continue
                end

                push!(suggestions, suggestion)
                push!(labels, GetLabel(state, i))
            end
        end

        ClearSuggestions(state)
        if isnothing(range)
            range = (start, stop)
        end
        SetReplacementStart(state, range[1])
        SetReplacementEnd(state, range[2])

        for (suggestion, label) in zip(suggestions, labels)
            # Empty labels mean there were none
            AddSuggestion(state, suggestion, isempty(label) ? C_NULL : label)
        end
    catch ex
        @error "Autocompletion failed" exception=(ex, catch_backtrace()) maxlog=1
        ClearSuggestions(state)
    end

    return nothing
end

"""
    Completions(completers::AbstractCompleter...; merge=true)

Combine `completers` into an autocomplete configuration, which is applied with
[`SetAutoCompleteConfig()`](@ref).

By default the suggestions of all completers that handle a search term are
merged, in the order of `completers` and without duplicates. Completers that
replace a different range than the first one (e.g. with
[`replace_from!`](@ref)) are skipped. With `merge=false` only the suggestions
of the first completer that handles the term are shown.

The underlying [`AutoCompleteConfig`](@ref) is in the `config` field, so other
settings can be changed before applying it, e.g.
`SetTriggerInComments(completions.config, true)`.

```julia
completions = Completions(MyCompleter(), REPLCompleter(), DocumentCompleter())
SetAutoCompleteConfig(editor, completions)
```
"""
mutable struct Completions
    completers::Vector{AbstractCompleter}
    config::AutoCompleteConfig
    merge::Bool

    function Completions(completers::AbstractCompleter...; merge::Bool=true)
        config = AutoCompleteConfig()
        self = new(collect(AbstractCompleter, completers), config, merge)

        SetTriggerCharacters(config, join(unique(Iterators.flatten(trigger_characters.(completers)))))
        SetWordCharacters(config, join(unique(Iterators.flatten(word_characters.(completers)))))
        SetTriggerInStrings(config, any(completer -> completer isa REPLCompleter, completers))
        SetCallback(config, @cfunction(completions_callback, Cvoid, (Ptr{AutoCompleteState},)))

        return self
    end
end

Base.show(io::IO, self::Completions) = print(io, Completions, "(", join(self.completers, ", "), "; merge=", self.merge, ")")

# What the callback gets as user data, so it knows which editor it's completing
# for. The editor is only weakly referenced, otherwise `editor_completions` would
# keep its own keys alive.
mutable struct EditorCompletions
    editor::WeakRef
    completions::Completions
end

# The EditorCompletions of each editor, so they aren't garbage collected while
# the editor still has a pointer to them.
const editor_completions = WeakKeyDict{TextEditor, EditorCompletions}()

"""
$(TYPEDSIGNATURES)

Use `completions` for autocompletion in `editor`. A reference to `completions` is
held while `editor` is alive.
"""
function SetAutoCompleteConfig(editor::TextEditor, completions::Completions)
    binding = EditorCompletions(WeakRef(editor), completions)
    editor_completions[editor] = binding

    # The editor copies the config, including the user data
    SetUserData(completions.config, pointer_from_objref(binding))
    SetAutoCompleteConfig(editor, completions.config)
end

function SetAutoCompleteConfig(editor::TextEditor, completer::AbstractCompleter)
    SetAutoCompleteConfig(editor, Completions(completer))
end

public AbstractCompleter, complete!, trigger_characters, word_characters, replace_from!
