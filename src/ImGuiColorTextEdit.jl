module ImGuiColorTextEdit

using DocStringExtensions: DocStringExtensions
@static if pkgversion(DocStringExtensions) >= v"0.10"
    const TYPEDSIGNATURES = DocStringExtensions.TypedMethodSignatures(defaults=true)
else
    using DocStringExtensions: TYPEDSIGNATURES
end

export TextEditor, TextDiff, Palette, AutoCompleteConfig, Completions, REPLCompleter, DocumentCompleter

include(joinpath(@__DIR__, "..", "lib", "x86_64-linux-gnu.jl"))

# Used by wrapper.jl for char* returns
string_or_empty(ptr::Ptr{Cchar}) = ptr == C_NULL ? "" : unsafe_string(ptr)

include("wrapper.jl")

"""
$(TYPEDSIGNATURES)

Get the color of `color` in `palette` as a packed `ImU32`.
"""
Base.getindex(palette::Palette, color::lib.Color) = lib.Palette_get(palette, color)

"""
$(TYPEDSIGNATURES)

Set the color of `color` in `palette` to the packed `ImU32` `value`.
"""
Base.setindex!(palette::Palette, value::Integer, color::lib.Color) = lib.Palette_set(palette, value, Int32(color))

"""
$(TYPEDSIGNATURES)

Provide autocomplete suggestions asynchronously, for when the autocomplete
callback called [`SetSuggestionsPromise()`](@ref). If `labels` are given they're
shown in the popup instead of the suggestions, and there must be one for each
suggestion.

This must be called from the rendering thread.
"""
function SetAutoCompleteSuggestions(editor::TextEditor, suggestions::AbstractVector{<:AbstractString},
                                    labels::Union{AbstractVector{<:AbstractString}, Nothing}=nothing)
    if !isnothing(labels) && length(labels) != length(suggestions)
        throw(ArgumentError("Got $(length(labels)) labels for $(length(suggestions)) suggestions"))
    end

    suggestions = String.(suggestions)
    labels = isnothing(labels) ? nothing : String.(labels)

    GC.@preserve suggestions labels begin
        suggestion_ptrs = Ptr{Cchar}[pointer(x) for x in suggestions]
        label_ptrs = isnothing(labels) ? C_NULL : Ptr{Cchar}[pointer(x) for x in labels]
        lib.TextEditor_SetAutoCompleteSuggestions_array(editor, suggestion_ptrs, label_ptrs, length(suggestions))
    end
end

include("completions.jl")

end # ImGuiColorTextEdit
