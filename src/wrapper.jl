const PtrOrRef{T} = Union{Ptr{T},Ref{T}} where {T}
const VoidablePtrOrRef{T} = Union{Ptr{T},Ref{T},Ptr{Cvoid}} where {T}

const ImVec2 = lib.ImVec2

# cimCTE names these structs with a '_c' suffix, but the
# upstream (and nicer) names are the ones without it.
const DocPos = lib.DocPos_c
const DocSelection = lib.DocSelection_c
const VisPos = lib.VisPos_c

const DocPos_c = lib.DocPos_c
const DocSelection_c = lib.DocSelection_c
const VisPos_c = lib.VisPos_c
const Decorator = lib.Decorator
const CustomCaret = lib.CustomCaret
const CustomLineNumber = lib.CustomLineNumber
const PopupData = lib.PopupData
const Glyph = lib.Glyph
const CodePoint = lib.CodePoint
const Change = lib.Change
const Iterator = lib.Iterator
const Language = lib.Language
const AutoCompleteState = lib.AutoCompleteState
const LineBreakConfig = lib.LineBreakConfig
const TrieAutoComplete = lib.TrieAutoComplete

const Scroll = lib.Scroll
const Scroll_alignTop = lib.alignTop
const Scroll_alignMiddle = lib.alignMiddle
const Scroll_alignBottom = lib.alignBottom

const SquiggleStyle = lib.SquiggleStyle
const SquiggleStyle_wave = lib.SquiggleStyle_wave
const SquiggleStyle_background = lib.SquiggleStyle_background

const Color = lib.Color
const Color_text = lib.text
const Color_keyword = lib.keyword
const Color_declaration = lib.declaration
const Color_number = lib.number
const Color_string = lib.string
const Color_punctuation = lib.punctuation
const Color_preprocessor = lib.preprocessor
const Color_identifier = lib.identifier
const Color_knownIdentifier = lib.knownIdentifier
const Color_comment = lib.comment
const Color_background = lib.background
const Color_cursor = lib.cursor
const Color_selection = lib.selection
const Color_whitespace = lib.whitespace
const Color_matchingBracketBackground = lib.matchingBracketBackground
const Color_matchingBracketActive = lib.matchingBracketActive
const Color_matchingBracketLevel1 = lib.matchingBracketLevel1
const Color_matchingBracketLevel2 = lib.matchingBracketLevel2
const Color_matchingBracketLevel3 = lib.matchingBracketLevel3
const Color_matchingBracketError = lib.matchingBracketError
const Color_lineNumber = lib.lineNumber
const Color_currentLineNumber = lib.currentLineNumber
const Color_currentLineHighlight = lib.currentLineHighlight
const Color_currentLineHighlightBorder = lib.currentLineHighlightBorder
const Color_customColor1 = lib.customColor1
const Color_customColor2 = lib.customColor2
const Color_customColor3 = lib.customColor3
const Color_customColor4 = lib.customColor4
const Color_customColor5 = lib.customColor5
const Color_customColor6 = lib.customColor6
const Color_customColor7 = lib.customColor7
const Color_customColor8 = lib.customColor8
const Color_customColor9 = lib.customColor9
const Color_count = lib.count

const BreakOption = lib.BreakOption
const BreakOption_mustBreak = lib.mustBreak
const BreakOption_allowBreak = lib.allowBreak
const BreakOption_noBreak = lib.noBreak
const BreakOption_undefined = lib.undefined

"""
    TextEditor()

A syntax-highlighting code editor widget, drawn with [`Render()`](@ref).

The underlying C++ object will be freed by the garbage collector, so
don't use a `TextEditor` after the last reference to it goes out of scope.
"""
mutable struct TextEditor
    ptr::Ptr{lib.TextEditor}

    function TextEditor(ptr::Ptr{lib.TextEditor})
        self = new(ptr)
        finalizer(lib.TextEditor_destroy, self)

        return self
    end
end

TextEditor() = TextEditor(lib.TextEditor_TextEditor())

Base.show(io::IO, self::TextEditor) = print(io, TextEditor, "(", self.ptr, ")")

Base.unsafe_convert(::Type{Ptr{lib.TextEditor}}, self::TextEditor) = self.ptr

"""
    TextDiff()

A widget that displays the difference between two texts, drawn with [`Render()`](@ref).

The underlying C++ object will be freed by the garbage collector, so
don't use a `TextDiff` after the last reference to it goes out of scope.
"""
mutable struct TextDiff
    ptr::Ptr{lib.TextDiff}

    function TextDiff(ptr::Ptr{lib.TextDiff})
        self = new(ptr)
        finalizer(lib.TextDiff_destroy, self)

        return self
    end
end

TextDiff() = TextDiff(lib.TextDiff_TextDiff())

Base.show(io::IO, self::TextDiff) = print(io, TextDiff, "(", self.ptr, ")")

Base.unsafe_convert(::Type{Ptr{lib.TextDiff}}, self::TextDiff) = self.ptr

"""
    Palette()

The colors used by a [`TextEditor`](@ref), indexable with a `Color` (e.g. `palette[Color_keyword]`).

The underlying C++ object will be freed by the garbage collector, so
don't use a `Palette` after the last reference to it goes out of scope.
"""
mutable struct Palette
    ptr::Ptr{lib.Palette}
    owned::Bool

    function Palette(ptr::Ptr{lib.Palette}, owned::Bool = true)
        self = new(ptr, owned)
        if owned
            finalizer(lib.Palette_destroy, self)
        end

        return self
    end
end

Palette() = Palette(lib.Palette_Palette())

Base.show(io::IO, self::Palette) = print(io, Palette, "(", self.ptr, ")")

Base.unsafe_convert(::Type{Ptr{lib.Palette}}, self::Palette) = self.ptr

"""
    AutoCompleteConfig()

Autocomplete settings, applied to a [`TextEditor`](@ref) with [`SetAutoCompleteConfig()`](@ref). The editor copies them, so later changes need another `SetAutoCompleteConfig()`.

The underlying C++ object will be freed by the garbage collector, so
don't use a `AutoCompleteConfig` after the last reference to it goes out of scope.
"""
mutable struct AutoCompleteConfig
    ptr::Ptr{lib.AutoCompleteConfig}

    function AutoCompleteConfig(ptr::Ptr{lib.AutoCompleteConfig})
        self = new(ptr)
        finalizer(lib.AutoCompleteConfig_destroy, self)

        return self
    end
end

AutoCompleteConfig() = AutoCompleteConfig(lib.AutoCompleteConfig_AutoCompleteConfig())

Base.show(io::IO, self::AutoCompleteConfig) = print(io, AutoCompleteConfig, "(", self.ptr, ")")

Base.unsafe_convert(::Type{Ptr{lib.AutoCompleteConfig}}, self::AutoCompleteConfig) = self.ptr

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L95).
"""
SetTabSize(self::TextEditor, value::Integer) = lib.TextEditor_SetTabSize(self, value)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L96).
"""
GetTabSize(self::TextEditor) = lib.TextEditor_GetTabSize(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L97).
"""
SetInsertSpacesOnTabs(self::TextEditor, value::Bool) = lib.TextEditor_SetInsertSpacesOnTabs(self, value)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L98).
"""
IsInsertSpacesOnTabs(self::TextEditor) = lib.TextEditor_IsInsertSpacesOnTabs(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L99).
"""
SetLineSpacing(self::TextEditor, value::Real) = lib.TextEditor_SetLineSpacing(self, value)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L100).
"""
GetLineSpacing(self::TextEditor) = lib.TextEditor_GetLineSpacing(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L101).
"""
SetWordWrapEnabled(self::TextEditor, value::Bool) = lib.TextEditor_SetWordWrapEnabled(self, value)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L102).
"""
IsWordWrapEnabled(self::TextEditor) = lib.TextEditor_IsWordWrapEnabled(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L103).
"""
SetReadOnlyEnabled(self::TextEditor, value::Bool) = lib.TextEditor_SetReadOnlyEnabled(self, value)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L104).
"""
IsReadOnlyEnabled(self::TextEditor) = lib.TextEditor_IsReadOnlyEnabled(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L105).
"""
SetFindReplaceEnabled(self::TextEditor, value::Bool) = lib.TextEditor_SetFindReplaceEnabled(self, value)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L106).
"""
IsFindReplaceEnabled(self::TextEditor) = lib.TextEditor_IsFindReplaceEnabled(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L107).
"""
SetCaretsVisible(self::TextEditor, value::Bool) = lib.TextEditor_SetCaretsVisible(self, value)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L108).
"""
IsCaretsVisible(self::TextEditor) = lib.TextEditor_IsCaretsVisible(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L109).
"""
SetAutoIndentEnabled(self::TextEditor, value::Bool) = lib.TextEditor_SetAutoIndentEnabled(self, value)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L110).
"""
IsAutoIndentEnabled(self::TextEditor) = lib.TextEditor_IsAutoIndentEnabled(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L111).
"""
SetShowWhitespacesEnabled(self::TextEditor, value::Bool) = lib.TextEditor_SetShowWhitespacesEnabled(self, value)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L112).
"""
IsShowWhitespacesEnabled(self::TextEditor) = lib.TextEditor_IsShowWhitespacesEnabled(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L113).
"""
SetShowSpacesEnabled(self::TextEditor, value::Bool) = lib.TextEditor_SetShowSpacesEnabled(self, value)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L114).
"""
IsShowSpacesEnabled(self::TextEditor) = lib.TextEditor_IsShowSpacesEnabled(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L115).
"""
SetShowTabsEnabled(self::TextEditor, value::Bool) = lib.TextEditor_SetShowTabsEnabled(self, value)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L116).
"""
IsShowTabsEnabled(self::TextEditor) = lib.TextEditor_IsShowTabsEnabled(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L117).
"""
SetShowLineNumbersEnabled(self::TextEditor, value::Bool) = lib.TextEditor_SetShowLineNumbersEnabled(self, value)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L118).
"""
IsShowLineNumbersEnabled(self::TextEditor) = lib.TextEditor_IsShowLineNumbersEnabled(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L119).
"""
SetShowMiniMapEnabled(self::TextEditor, value::Bool) = lib.TextEditor_SetShowMiniMapEnabled(self, value)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L120).
"""
IsShowMiniMapEnabled(self::TextEditor) = lib.TextEditor_IsShowMiniMapEnabled(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L121).
"""
SetMiniMapColumns(self::TextEditor, value::Integer) = lib.TextEditor_SetMiniMapColumns(self, value)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L122).
"""
GetMiniMapColumns(self::TextEditor) = lib.TextEditor_GetMiniMapColumns(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L123).
"""
SetShowScrollbarMiniMapEnabled(self::TextEditor, value::Bool) =
    lib.TextEditor_SetShowScrollbarMiniMapEnabled(self, value)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L124).
"""
IsShowScrollbarMiniMapEnabled(self::TextEditor) = lib.TextEditor_IsShowScrollbarMiniMapEnabled(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L125).
"""
SetShowPanScrollIndicatorEnabled(self::TextEditor, value::Bool) =
    lib.TextEditor_SetShowPanScrollIndicatorEnabled(self, value)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L126).
"""
IsShowPanScrollIndicatorEnabled(self::TextEditor) = lib.TextEditor_IsShowPanScrollIndicatorEnabled(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L127).
"""
SetMiddleMousePanMode(self::TextEditor) = lib.TextEditor_SetMiddleMousePanMode(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L128).
"""
SetMiddleMouseScrollMode(self::TextEditor) = lib.TextEditor_SetMiddleMouseScrollMode(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L129).
"""
IsMiddleMousePanMode(self::TextEditor) = lib.TextEditor_IsMiddleMousePanMode(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L130).
"""
SetSmoothScrollingEnabled(self::TextEditor, value::Bool) = lib.TextEditor_SetSmoothScrollingEnabled(self, value)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L131).
"""
IsSmoothScrollingEnabled(self::TextEditor) = lib.TextEditor_IsSmoothScrollingEnabled(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L132).
"""
SetShowCurrentLineHighlightEnabled(self::TextEditor, value::Bool) =
    lib.TextEditor_SetShowCurrentLineHighlightEnabled(self, value)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L133).
"""
IsShowCurrentLineHighlightEnabled(self::TextEditor) = lib.TextEditor_IsShowCurrentLineHighlightEnabled(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L134).
"""
SetShowMatchingBrackets(self::TextEditor, value::Bool) = lib.TextEditor_SetShowMatchingBrackets(self, value)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L135).
"""
IsShowingMatchingBrackets(self::TextEditor) = lib.TextEditor_IsShowingMatchingBrackets(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L136).
"""
SetCompletePairedGlyphs(self::TextEditor, value::Bool) = lib.TextEditor_SetCompletePairedGlyphs(self, value)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L137).
"""
IsCompletingPairedGlyphs(self::TextEditor) = lib.TextEditor_IsCompletingPairedGlyphs(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L138).
"""
SetLineFoldingEnabled(self::TextEditor, value::Bool) = lib.TextEditor_SetLineFoldingEnabled(self, value)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L139).
"""
IsLineFoldingEnabled(self::TextEditor) = lib.TextEditor_IsLineFoldingEnabled(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L140).
"""
SetOverwriteEnabled(self::TextEditor, value::Bool) = lib.TextEditor_SetOverwriteEnabled(self, value)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L141).
"""
IsOverwriteEnabled(self::TextEditor) = lib.TextEditor_IsOverwriteEnabled(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L142).
"""
SetLeftMargin(self::TextEditor, value::Integer) = lib.TextEditor_SetLeftMargin(self, value)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L143).
"""
GetLeftMargin(self::TextEditor) = lib.TextEditor_GetLeftMargin(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L144).
"""
SetDecorationLeftMargin(self::TextEditor, value::Integer) = lib.TextEditor_SetDecorationLeftMargin(self, value)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L145).
"""
GetDecorationLeftMargin(self::TextEditor) = lib.TextEditor_GetDecorationLeftMargin(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L146).
"""
SetTextLeftMargin(self::TextEditor, value::Integer) = lib.TextEditor_SetTextLeftMargin(self, value)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L147).
"""
GetTextLeftMargin(self::TextEditor) = lib.TextEditor_GetTextLeftMargin(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L156).
"""
SetText(self::TextEditor, text::Union{String,Ptr{Cchar},Ptr{Cvoid}}) =
    lib.TextEditor_SetText_std_string_view(self, text)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L177).
"""
GetText(self::TextEditor) = string_or_empty(lib.TextEditor_GetText(self))

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L192).
"""
GetSectionText(self::TextEditor, start::lib.DocPos, _end::lib.DocPos) =
    string_or_empty(lib.TextEditor_GetSectionText_DocPos(self, start, _end))

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L193).
"""
GetSectionText(self::TextEditor, selection::lib.DocSelection) =
    string_or_empty(lib.TextEditor_GetSectionText_DocSelection(self, selection))

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L194).
"""
GetCursorText(self::TextEditor, cursor::Integer) = string_or_empty(lib.TextEditor_GetCursorText(self, cursor))

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L195).
"""
GetLineText(self::TextEditor, line::Integer) = string_or_empty(lib.TextEditor_GetLineText(self, line))

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L198).
"""
ReplaceSectionText(self::TextEditor, start::lib.DocPos, _end::lib.DocPos, text::Union{String,Ptr{Cchar},Ptr{Cvoid}}) =
    lib.TextEditor_ReplaceSectionText_DocPos(self, start, _end, text)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L199).
"""
ReplaceSectionText(self::TextEditor, selection::lib.DocSelection, text::Union{String,Ptr{Cchar},Ptr{Cvoid}}) =
    lib.TextEditor_ReplaceSectionText_DocSelection(self, selection, text)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L202).
"""
ClearText(self::TextEditor) = lib.TextEditor_ClearText(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L205).
"""
IsEmpty(self::TextEditor) = lib.TextEditor_IsEmpty(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L206).
"""
GetLineCount(self::TextEditor) = lib.TextEditor_GetLineCount(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L213).
"""
Render(
    self::TextEditor,
    title::Union{String,Ptr{Cchar},Ptr{Cvoid}},
    size::Union{lib.ImVec2,NTuple{2}} = lib.ImVec2(0, 0),
    childFlags::Union{lib.ImGuiChildFlags,lib.ImGuiChildFlags_,Integer} = 0,
    windowFlags::Union{lib.ImGuiWindowFlags,lib.ImGuiWindowFlags_,Integer} = lib.ImGuiWindowFlags_NoMove |
                                                                             lib.ImGuiWindowFlags_HorizontalScrollbar,
) = lib.TextEditor_Render(self, title, size, childFlags, windowFlags)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L216).
"""
SetFocus(self::TextEditor) = lib.TextEditor_SetFocus(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L219).
"""
Cut(self::TextEditor) = lib.TextEditor_Cut(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L220).
"""
Copy(self::TextEditor) = lib.TextEditor_Copy(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L221).
"""
Paste(self::TextEditor) = lib.TextEditor_Paste(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L222).
"""
Undo(self::TextEditor) = lib.TextEditor_Undo(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L223).
"""
Redo(self::TextEditor) = lib.TextEditor_Redo(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L224).
"""
CanUndo(self::TextEditor) = lib.TextEditor_CanUndo(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L225).
"""
CanRedo(self::TextEditor) = lib.TextEditor_CanRedo(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L226).
"""
GetUndoIndex(self::TextEditor) = lib.TextEditor_GetUndoIndex(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L229).
"""
SelectAll(self::TextEditor) = lib.TextEditor_SelectAll(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L230).
"""
SelectLine(self::TextEditor, line::Integer) = lib.TextEditor_SelectLine(self, line)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L231).
"""
SelectLines(self::TextEditor, start::Integer, _end::Integer) = lib.TextEditor_SelectLines(self, start, _end)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L232).
"""
SelectRegion(self::TextEditor, start::lib.DocPos, _end::lib.DocPos) = lib.TextEditor_SelectRegion(self, start, _end)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L233).
"""
SelectToBrackets(self::TextEditor, includeBrackets::Bool = true) =
    lib.TextEditor_SelectToBrackets(self, includeBrackets)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L234).
"""
GrowSelections(self::TextEditor) = lib.TextEditor_GrowSelections(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L235).
"""
ShrinkSelections(self::TextEditor) = lib.TextEditor_ShrinkSelections(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L236).
"""
AddNextOccurrence(self::TextEditor, wholeWord::Bool = false) = lib.TextEditor_AddNextOccurrence(self, wholeWord)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L237).
"""
SelectAllOccurrences(self::TextEditor, wholeWord::Bool = false) = lib.TextEditor_SelectAllOccurrences(self, wholeWord)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L238).
"""
AnyCursorHasSelection(self::TextEditor) = lib.TextEditor_AnyCursorHasSelection(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L239).
"""
AllCursorsHaveSelection(self::TextEditor) = lib.TextEditor_AllCursorsHaveSelection(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L240).
"""
CursorHasSelection(self::TextEditor, cursor::Integer) = lib.TextEditor_CursorHasSelection(self, cursor)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L241).
"""
MainCursorHasSelection(self::TextEditor) = lib.TextEditor_MainCursorHasSelection(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L242).
"""
CurrentCursorHasSelection(self::TextEditor) = lib.TextEditor_CurrentCursorHasSelection(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L243).
"""
ClearCursors(self::TextEditor) = lib.TextEditor_ClearCursors(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L246).
"""
GetNumberOfCursors(self::TextEditor) = lib.TextEditor_GetNumberOfCursors(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L247).
"""
GetCursorPosition(self::TextEditor, cursor::Integer) = lib.TextEditor_GetCursorPosition(self, cursor)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L248).
"""
GetMainCursorPosition(self::TextEditor) = lib.TextEditor_GetMainCursorPosition(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L249).
"""
GetCurrentCursorPosition(self::TextEditor) = lib.TextEditor_GetCurrentCursorPosition(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L250).
"""
GetCursorSelection(self::TextEditor, cursor::Integer) = lib.TextEditor_GetCursorSelection(self, cursor)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L251).
"""
GetMainCursorSelection(self::TextEditor) = lib.TextEditor_GetMainCursorSelection(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L252).
"""
GetCurrentCursorSelection(self::TextEditor) = lib.TextEditor_GetCurrentCursorSelection(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L255).
"""
IsMousePosOverGlyph(self::TextEditor, mousePos::Union{lib.ImVec2,NTuple{2}}) =
    lib.TextEditor_IsMousePosOverGlyph(self, mousePos)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L256).
"""
IsMousePosOverTextArea(self::TextEditor, mousePos::Union{lib.ImVec2,NTuple{2}}) =
    lib.TextEditor_IsMousePosOverTextArea(self, mousePos)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L257).
"""
GetDocPosAtMousePos(self::TextEditor, mousePos::Union{lib.ImVec2,NTuple{2}}) =
    lib.TextEditor_GetDocPosAtMousePos(self, mousePos)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L258).
"""
GetWordAtMousePos(self::TextEditor, mousePos::Union{lib.ImVec2,NTuple{2}}) =
    string_or_empty(lib.TextEditor_GetWordAtMousePos(self, mousePos))

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L267).
"""
ScrollToLine(self::TextEditor, line::Integer, alignment::lib.Scroll = lib.alignMiddle) =
    lib.TextEditor_ScrollToLine(self, line, alignment)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L268).
"""
GetFirstVisibleRow(self::TextEditor) = lib.TextEditor_GetFirstVisibleRow(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L269).
"""
GetLastVisibleRow(self::TextEditor) = lib.TextEditor_GetLastVisibleRow(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L270).
"""
GetFirstVisibleColumn(self::TextEditor) = lib.TextEditor_GetFirstVisibleColumn(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L271).
"""
GetLastVisibleColumn(self::TextEditor) = lib.TextEditor_GetLastVisibleColumn(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L275).
"""
SetCursor(self::TextEditor, pos::lib.DocPos) = lib.TextEditor_SetCursor(self, pos)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L295).
"""
GetLineHeight(self::TextEditor) = lib.TextEditor_GetLineHeight(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L296).
"""
GetGlyphWidth(self::TextEditor) = lib.TextEditor_GetGlyphWidth(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L299).
"""
DocPos2VisPos(self::TextEditor, pos::lib.DocPos) = lib.TextEditor_DocPos2VisPos(self, pos)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L300).
"""
VisPos2DocPos(self::TextEditor, pos::lib.VisPos) = lib.TextEditor_VisPos2DocPos(self, pos)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L304).
"""
DocPos2ScreenPos(self::TextEditor, pos::lib.DocPos) = lib.TextEditor_DocPos2ScreenPos(self, pos)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L307).
"""
IsDocPosVisible(self::TextEditor, pos::lib.DocPos) = lib.TextEditor_IsDocPosVisible(self, pos)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L310).
"""
IsVisPosOverGlyph(self::TextEditor, pos::lib.VisPos) = lib.TextEditor_IsVisPosOverGlyph(self, pos)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L315).
"""
FindWordStart(self::TextEditor, pos::lib.DocPos, wordOnly::Bool = false) =
    lib.TextEditor_FindWordStart(self, pos, wordOnly)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L316).
"""
FindWordEnd(self::TextEditor, pos::lib.DocPos, wordOnly::Bool = false) = lib.TextEditor_FindWordEnd(self, pos, wordOnly)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L319).
"""
SelectFirstOccurrenceOf(
    self::TextEditor,
    text::Union{String,Ptr{Cchar},Ptr{Cvoid}},
    caseSensitive::Bool = true,
    wholeWord::Bool = false,
) = lib.TextEditor_SelectFirstOccurrenceOf(self, text, caseSensitive, wholeWord)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L320).
"""
SelectNextOccurrenceOf(
    self::TextEditor,
    text::Union{String,Ptr{Cchar},Ptr{Cvoid}},
    caseSensitive::Bool = true,
    wholeWord::Bool = false,
) = lib.TextEditor_SelectNextOccurrenceOf(self, text, caseSensitive, wholeWord)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L321).
"""
SelectAllOccurrencesOf(
    self::TextEditor,
    text::Union{String,Ptr{Cchar},Ptr{Cvoid}},
    caseSensitive::Bool = true,
    wholeWord::Bool = false,
) = lib.TextEditor_SelectAllOccurrencesOf(self, text, caseSensitive, wholeWord)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L322).
"""
ReplaceTextInCurrentCursor(self::TextEditor, text::Union{String,Ptr{Cchar},Ptr{Cvoid}}) =
    lib.TextEditor_ReplaceTextInCurrentCursor(self, text)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L323).
"""
ReplaceTextInAllCursors(self::TextEditor, text::Union{String,Ptr{Cchar},Ptr{Cvoid}}) =
    lib.TextEditor_ReplaceTextInAllCursors(self, text)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L327).
"""
OpenFindReplaceWindow(self::TextEditor) = lib.TextEditor_OpenFindReplaceWindow(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L328).
"""
CloseFindReplaceWindow(self::TextEditor) = lib.TextEditor_CloseFindReplaceWindow(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L329).
"""
HasFindString(self::TextEditor) = lib.TextEditor_HasFindString(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L330).
"""
FindNext(self::TextEditor) = lib.TextEditor_FindNext(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L331).
"""
FindAll(self::TextEditor) = lib.TextEditor_FindAll(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L334).
"""
SetFindButtonLabel(self::TextEditor, label::Union{String,Ptr{Cchar},Ptr{Cvoid}}) =
    lib.TextEditor_SetFindButtonLabel(self, label)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L335).
"""
SetFindAllButtonLabel(self::TextEditor, label::Union{String,Ptr{Cchar},Ptr{Cvoid}}) =
    lib.TextEditor_SetFindAllButtonLabel(self, label)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L336).
"""
SetReplaceButtonLabel(self::TextEditor, label::Union{String,Ptr{Cchar},Ptr{Cvoid}}) =
    lib.TextEditor_SetReplaceButtonLabel(self, label)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L337).
"""
SetReplaceAllButtonLabel(self::TextEditor, label::Union{String,Ptr{Cchar},Ptr{Cvoid}}) =
    lib.TextEditor_SetReplaceAllButtonLabel(self, label)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L343).
"""
AddMarker(
    self::TextEditor,
    line::Integer,
    lineNumberColor::Union{lib.ImU32,Integer},
    textColor::Union{lib.ImU32,Integer},
    lineNumberTooltip::Union{String,Ptr{Cchar},Ptr{Cvoid}},
    textTooltip::Union{String,Ptr{Cchar},Ptr{Cvoid}},
) = lib.TextEditor_AddMarker(self, line, lineNumberColor, textColor, lineNumberTooltip, textTooltip)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L344).
"""
ClearMarkers(self::TextEditor) = lib.TextEditor_ClearMarkers(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L345).
"""
HasMarkers(self::TextEditor) = lib.TextEditor_HasMarkers(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L357).
"""
AddSquiggle(
    self::TextEditor,
    start::lib.DocPos,
    _end::lib.DocPos,
    type::Integer,
    color::Union{lib.ImU32,Integer},
    tooltip::Union{String,Ptr{Cchar},Ptr{Cvoid}} = "",
    style::lib.SquiggleStyle = wave,
) = lib.TextEditor_AddSquiggle(self, start, _end, type, color, tooltip, style)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L358).
"""
ClearSquiggles(self::TextEditor, start::lib.DocPos, _end::lib.DocPos) =
    lib.TextEditor_ClearSquiggles_DocPos(self, start, _end)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L359).
"""
ClearSquiggles(self::TextEditor, type::Integer) = lib.TextEditor_ClearSquiggles_size_t(self, type)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L360).
"""
ClearSquiggles(self::TextEditor) = lib.TextEditor_ClearSquiggles_Nil(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L361).
"""
HasSquiggles(self::TextEditor) = lib.TextEditor_HasSquiggles(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L366).
"""
SetChangeCallback(self::TextEditor, cb, delay::Integer = 0) = lib.TextEditor_SetChangeCallback(self, cb, delay)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L371).
"""
ClearChangeCallback(self::TextEditor) = lib.TextEditor_ClearChangeCallback(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L372).
"""
HasChangeCallback(self::TextEditor) = lib.TextEditor_HasChangeCallback(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L393).
"""
ClearTransactionCallback(self::TextEditor) = lib.TextEditor_ClearTransactionCallback(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L394).
"""
HasTransactionCallback(self::TextEditor) = lib.TextEditor_HasTransactionCallback(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L399).
"""
SetInsertor(self::TextEditor, cb) = lib.TextEditor_SetInsertor(self, cb)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L400).
"""
ClearInsertor(self::TextEditor) = lib.TextEditor_ClearInsertor(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L401).
"""
HasInsertor(self::TextEditor) = lib.TextEditor_HasInsertor(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L403).
"""
SetDeletor(self::TextEditor, cb) = lib.TextEditor_SetDeletor(self, cb)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L404).
"""
ClearDeletor(self::TextEditor) = lib.TextEditor_ClearDeletor(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L405).
"""
HasDeletor(self::TextEditor) = lib.TextEditor_HasDeletor(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L414).
"""
SetUserData(self::TextEditor, line::Integer, data::VoidablePtrOrRef{Cvoid}) =
    lib.TextEditor_SetUserData(self, line, data)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L415).
"""
GetUserData(self::TextEditor, line::Integer) = lib.TextEditor_GetUserData(self, line)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L416).
"""
IterateUserData(self::TextEditor, cb) = lib.TextEditor_IterateUserData(self, cb)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L428).
"""
SetLineDecorator(self::TextEditor, width::Integer, cb) = lib.TextEditor_SetLineDecorator(self, width, cb)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L433).
"""
ClearLineDecorator(self::TextEditor) = lib.TextEditor_ClearLineDecorator(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L434).
"""
HasLineDecorator(self::TextEditor) = lib.TextEditor_HasLineDecorator(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L460).
"""
SetCustomCaretRenderer(self::TextEditor, cb) = lib.TextEditor_SetCustomCaretRenderer(self, cb)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L461).
"""
ClearCustomCaretRenderer(self::TextEditor) = lib.TextEditor_ClearCustomCaretRenderer(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L462).
"""
HasCustomCaretRenderer(self::TextEditor) = lib.TextEditor_HasCustomCaretRenderer(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L491).
"""
SetCustomLineNumberRenderer(self::TextEditor, cb) = lib.TextEditor_SetCustomLineNumberRenderer(self, cb)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L492).
"""
ClearCustomLineNumberRenderer(self::TextEditor) = lib.TextEditor_ClearCustomLineNumberRenderer(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L493).
"""
HasCustomLineNumberRenderer(self::TextEditor) = lib.TextEditor_HasCustomLineNumberRenderer(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L505).
"""
SetLineNumberContextMenuCallback(self::TextEditor, cb) = lib.TextEditor_SetLineNumberContextMenuCallback(self, cb)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L506).
"""
ClearLineNumberContextMenuCallback(self::TextEditor) = lib.TextEditor_ClearLineNumberContextMenuCallback(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L507).
"""
HasLineNumberContextMenuCallback(self::TextEditor) = lib.TextEditor_HasLineNumberContextMenuCallback(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L509).
"""
SetTextContextMenuCallback(self::TextEditor, cb) = lib.TextEditor_SetTextContextMenuCallback(self, cb)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L510).
"""
ClearTextContextMenuCallback(self::TextEditor) = lib.TextEditor_ClearTextContextMenuCallback(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L511).
"""
HasTextContextMenuCallback(self::TextEditor) = lib.TextEditor_HasTextContextMenuCallback(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L513).
"""
SetTextHoverCallback(self::TextEditor, cb) = lib.TextEditor_SetTextHoverCallback(self, cb)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L514).
"""
ClearTextHoverCallback(self::TextEditor) = lib.TextEditor_ClearTextHoverCallback(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L515).
"""
HasTextHoverCallback(self::TextEditor) = lib.TextEditor_HasTextHoverCallback(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L518).
"""
FoldAroundLine(self::TextEditor, line::Integer) = lib.TextEditor_FoldAroundLine(self, line)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L519).
"""
UnfoldAroundLine(self::TextEditor, line::Integer) = lib.TextEditor_UnfoldAroundLine(self, line)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L520).
"""
ToggleAtLine(self::TextEditor, line::Integer) = lib.TextEditor_ToggleAtLine(self, line)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L521).
"""
UnfoldAll(self::TextEditor) = lib.TextEditor_UnfoldAll(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L523).
"""
IsLineFoldable(self::TextEditor, line::Integer) = lib.TextEditor_IsLineFoldable(self, line)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L524).
"""
IsLineFolded(self::TextEditor, line::Integer) = lib.TextEditor_IsLineFolded(self, line)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L525).
"""
IsLineVisible(self::TextEditor, line::Integer) = lib.TextEditor_IsLineVisible(self, line)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L526).
"""
IsLineHidden(self::TextEditor, line::Integer) = lib.TextEditor_IsLineHidden(self, line)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L530).
"""
IndentLines(self::TextEditor) = lib.TextEditor_IndentLines(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L531).
"""
DeindentLines(self::TextEditor) = lib.TextEditor_DeindentLines(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L532).
"""
MoveUpLines(self::TextEditor) = lib.TextEditor_MoveUpLines(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L533).
"""
MoveDownLines(self::TextEditor) = lib.TextEditor_MoveDownLines(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L534).
"""
ToggleComments(self::TextEditor) = lib.TextEditor_ToggleComments(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L535).
"""
FilterSelections(self::TextEditor, cb) = lib.TextEditor_FilterSelections(self, cb)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L536).
"""
SelectionToLowerCase(self::TextEditor) = lib.TextEditor_SelectionToLowerCase(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L537).
"""
SelectionToUpperCase(self::TextEditor) = lib.TextEditor_SelectionToUpperCase(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L540).
"""
StripTrailingWhitespaces(self::TextEditor) = lib.TextEditor_StripTrailingWhitespaces(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L541).
"""
FilterLines(self::TextEditor, cb) = lib.TextEditor_FilterLines(self, cb)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L542).
"""
TabsToSpaces(self::TextEditor) = lib.TextEditor_TabsToSpaces(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L543).
"""
SpacesToTabs(self::TextEditor) = lib.TextEditor_SpacesToTabs(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L587).
"""
SetPalette(self::TextEditor, newPalette::Palette) = lib.TextEditor_SetPalette(self, newPalette)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L588).
"""
GetPalette(self::TextEditor) = Palette(lib.TextEditor_GetPalette(self), false)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L589).
"""
SetDefaultPalette(aValue::Palette) = lib.TextEditor_SetDefaultPalette(aValue)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L590).
"""
GetDefaultPalette() = Palette(lib.TextEditor_GetDefaultPalette(), false)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L592).
"""
GetDarkPalette() = Palette(lib.TextEditor_GetDarkPalette(), false)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L593).
"""
GetLightPalette() = Palette(lib.TextEditor_GetLightPalette(), false)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L653).
"""
HasPrevious(self::Ptr{lib.Iterator}) = lib.Iterator_hasPrevious(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L654).
"""
Previous(self::Ptr{lib.Iterator}) = lib.Iterator_previous(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L745).
"""
SetLanguage(self::TextEditor, language::VoidablePtrOrRef{lib.Language}) = lib.TextEditor_SetLanguage(self, language)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L746).
"""
GetLanguage(self::TextEditor) = lib.TextEditor_GetLanguage(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L747).
"""
HasLanguage(self::TextEditor) = lib.TextEditor_HasLanguage(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L748).
"""
GetLanguageName(self::TextEditor) = string_or_empty(lib.TextEditor_GetLanguageName(self))

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L749).
"""
SetLanguageChangeCallback(self::TextEditor, cb) = lib.TextEditor_SetLanguageChangeCallback(self, cb)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L757).
"""
LookupLanguage(name::Union{String,Ptr{Cchar},Ptr{Cvoid}}) = lib.TextEditor_LookupLanguage(name)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L760).
"""
LookupLanguageByExtension(extension::Union{String,Ptr{Cchar},Ptr{Cvoid}}) =
    lib.TextEditor_LookupLanguageByExtension(extension)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L766).
"""
IterateIdentifiers(self::TextEditor, cb) = lib.TextEditor_IterateIdentifiers(self, cb)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L862).
"""
SetAutoCompleteConfig(self::TextEditor, autoCompleteConfig::AutoCompleteConfig) =
    lib.TextEditor_SetAutoCompleteConfig(self, autoCompleteConfig)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L872).
"""
Write(i::Union{String,Ptr{Cchar},Ptr{Cvoid}}, codepoint::Union{lib.ImWchar,Integer,Char}) =
    lib.CodePoint_write(i, codepoint)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L873).
"""
IsLetter(codepoint::Union{lib.ImWchar,Integer,Char}) = lib.CodePoint_isLetter(codepoint)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L874).
"""
IsNumber(codepoint::Union{lib.ImWchar,Integer,Char}) = lib.CodePoint_isNumber(codepoint)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L875).
"""
IsWord(codepoint::Union{lib.ImWchar,Integer,Char}) = lib.CodePoint_isWord(codepoint)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L876).
"""
IsWhiteSpace(codepoint::Union{lib.ImWchar,Integer,Char}) = lib.CodePoint_isWhiteSpace(codepoint)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L877).
"""
IsXidStart(codepoint::Union{lib.ImWchar,Integer,Char}) = lib.CodePoint_isXidStart(codepoint)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L878).
"""
IsXidContinue(codepoint::Union{lib.ImWchar,Integer,Char}) = lib.CodePoint_isXidContinue(codepoint)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L879).
"""
IsLower(codepoint::Union{lib.ImWchar,Integer,Char}) = lib.CodePoint_isLower(codepoint)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L880).
"""
IsUpper(codepoint::Union{lib.ImWchar,Integer,Char}) = lib.CodePoint_isUpper(codepoint)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L881).
"""
IsEastAsian(codepoint::Union{lib.ImWchar,Integer,Char}) = lib.CodePoint_isEastAsian(codepoint)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L882).
"""
GetGlyphWidth(codepoint::Union{lib.ImWchar,Integer,Char}) = lib.CodePoint_getGlyphWidth(codepoint)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L883).
"""
ToUpper(codepoint::Union{lib.ImWchar,Integer,Char}) = lib.CodePoint_toUpper(codepoint)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L884).
"""
ToLower(codepoint::Union{lib.ImWchar,Integer,Char}) = lib.CodePoint_toLower(codepoint)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L895).
"""
IsPairOpener(ch::Union{lib.ImWchar,Integer,Char}) = lib.CodePoint_isPairOpener(ch)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L904).
"""
IsPairCloser(ch::Union{lib.ImWchar,Integer,Char}) = lib.CodePoint_isPairCloser(ch)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L913).
"""
ToPairCloser(ch::Union{lib.ImWchar,Integer,Char}) = lib.CodePoint_toPairCloser(ch)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L921).
"""
ToPairOpener(ch::Union{lib.ImWchar,Integer,Char}) = lib.CodePoint_toPairOpener(ch)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L929).
"""
IsMatchingPair(open::Union{lib.ImWchar,Integer,Char}, close::Union{lib.ImWchar,Integer,Char}) =
    lib.CodePoint_isMatchingPair(open, close)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L933).
"""
IsBracketOpener(ch::Union{lib.ImWchar,Integer,Char}) = lib.CodePoint_isBracketOpener(ch)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L940).
"""
IsBracketCloser(ch::Union{lib.ImWchar,Integer,Char}) = lib.CodePoint_isBracketCloser(ch)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L947).
"""
IsMatchingBrackets(open::Union{lib.ImWchar,Integer,Char}, close::Union{lib.ImWchar,Integer,Char}) =
    lib.CodePoint_isMatchingBrackets(open, close)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L1010).
"""
SetLineBreakConfig(self::TextEditor, newConfig::VoidablePtrOrRef{lib.LineBreakConfig}) =
    lib.TextEditor_SetLineBreakConfig(self, newConfig)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextEditor.h#L1017).
"""
SetImGuiContext(ctx::VoidablePtrOrRef{lib.ImGuiContext}) = lib.TextEditor_SetImGuiContext(ctx)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextDiff.h#L28).
"""
SetSideBySideMode(self::TextDiff, flag::Bool) = lib.TextDiff_SetSideBySideMode(self, flag)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextDiff.h#L29).
"""
GetSideBySideMode(self::TextDiff) = lib.TextDiff_GetSideBySideMode(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextDiff.h#L30).
"""
SetTabSize(self::TextDiff, value::Integer) = lib.TextDiff_SetTabSize(self, value)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextDiff.h#L31).
"""
GetTabSize(self::TextDiff) = lib.TextDiff_GetTabSize(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextDiff.h#L32).
"""
SetLineSpacing(self::TextDiff, value::Real) = lib.TextDiff_SetLineSpacing(self, value)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextDiff.h#L33).
"""
GetLineSpacing(self::TextDiff) = lib.TextDiff_GetLineSpacing(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextDiff.h#L34).
"""
SetWordWrapEnabled(self::TextDiff, value::Bool) = lib.TextDiff_SetWordWrapEnabled(self, value)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextDiff.h#L35).
"""
IsWordWrapEnabled(self::TextDiff) = lib.TextDiff_IsWordWrapEnabled(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextDiff.h#L36).
"""
SetShowWhitespacesEnabled(self::TextDiff, value::Bool) = lib.TextDiff_SetShowWhitespacesEnabled(self, value)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextDiff.h#L37).
"""
IsShowWhitespacesEnabled(self::TextDiff) = lib.TextDiff_IsShowWhitespacesEnabled(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextDiff.h#L38).
"""
SetShowSpacesEnabled(self::TextDiff, value::Bool) = lib.TextDiff_SetShowSpacesEnabled(self, value)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextDiff.h#L39).
"""
IsShowSpacesEnabled(self::TextDiff) = lib.TextDiff_IsShowSpacesEnabled(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextDiff.h#L40).
"""
SetShowTabsEnabled(self::TextDiff, value::Bool) = lib.TextDiff_SetShowTabsEnabled(self, value)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextDiff.h#L41).
"""
IsShowTabsEnabled(self::TextDiff) = lib.TextDiff_IsShowTabsEnabled(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextDiff.h#L42).
"""
SetShowScrollbarMiniMapEnabled(self::TextDiff, value::Bool) = lib.TextDiff_SetShowScrollbarMiniMapEnabled(self, value)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextDiff.h#L43).
"""
IsShowScrollbarMiniMapEnabled(self::TextDiff) = lib.TextDiff_IsShowScrollbarMiniMapEnabled(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextDiff.h#L44).
"""
SetLanguage(self::TextDiff, language::VoidablePtrOrRef{lib.Language}) = lib.TextDiff_SetLanguage(self, language)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextDiff.h#L45).
"""
GetLanguage(self::TextDiff) = lib.TextDiff_GetLanguage(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextDiff.h#L46).
"""
SetColors(self::TextDiff, ac::Union{lib.ImU32,Integer}, dc::Union{lib.ImU32,Integer}) =
    lib.TextDiff_SetColors(self, ac, dc)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextDiff.h#L48).
"""
SetPalette(self::TextDiff, newPalette::Palette) = lib.TextDiff_SetPalette(self, newPalette)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextDiff.h#L49).
"""
GetPalette(self::TextDiff) = Palette(lib.TextDiff_GetPalette(self), false)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextDiff.h#L52).
"""
SetFocus(self::TextDiff) = lib.TextDiff_SetFocus(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextDiff.h#L55).
"""
SetText(self::TextDiff, left::Union{String,Ptr{Cchar},Ptr{Cvoid}}, right::Union{String,Ptr{Cchar},Ptr{Cvoid}}) =
    lib.TextDiff_SetText(self, left, right)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/TextDiff.h#L61).
"""
Render(
    self::TextDiff,
    title::Union{String,Ptr{Cchar},Ptr{Cvoid}},
    size::Union{lib.ImVec2,NTuple{2}} = lib.ImVec2(0, 0),
    childFlags::Union{lib.ImGuiChildFlags,lib.ImGuiChildFlags_,Integer} = 0,
    windowFlags::Union{lib.ImGuiWindowFlags,lib.ImGuiWindowFlags_,Integer} = lib.ImGuiWindowFlags_NoMove,
) = lib.TextDiff_Render(self, title, size, childFlags, windowFlags)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/extras/TrieAutoComplete.h#L42).
"""
Destroy(self::Ptr{lib.TrieAutoComplete}) = lib.TrieAutoComplete_destroy(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/extras/TrieAutoComplete.h#L45).
"""
Connect(self::Ptr{lib.TrieAutoComplete}, editor::TextEditor) = lib.TrieAutoComplete_Connect(self, editor)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/extras/TrieAutoComplete.h#L46).
"""
Disconnect(self::Ptr{lib.TrieAutoComplete}) = lib.TrieAutoComplete_Disconnect(self)

"""
$(TYPEDSIGNATURES)

[Upstream link](https://github.com/goossens/ImGuiColorTextEdit/blob/7515d1c/extras/TrieAutoComplete.h#L47).
"""
IsConnected(self::Ptr{lib.TrieAutoComplete}) = lib.TrieAutoComplete_IsConnected(self)

"""
$(TYPEDSIGNATURES)
"""
SetTriggerOnTyping(self::AutoCompleteConfig, value::Bool) = lib.AutoCompleteConfig_SetTriggerOnTyping(self, value)

"""
$(TYPEDSIGNATURES)
"""
SetTriggerOnShortcut(self::AutoCompleteConfig, value::Bool) = lib.AutoCompleteConfig_SetTriggerOnShortcut(self, value)

"""
$(TYPEDSIGNATURES)
"""
SetTriggerInComments(self::AutoCompleteConfig, value::Bool) = lib.AutoCompleteConfig_SetTriggerInComments(self, value)

"""
$(TYPEDSIGNATURES)
"""
SetTriggerInStrings(self::AutoCompleteConfig, value::Bool) = lib.AutoCompleteConfig_SetTriggerInStrings(self, value)

"""
$(TYPEDSIGNATURES)
"""
SetTriggerCharacters(self::AutoCompleteConfig, characters::Union{String,Ptr{Cchar},Ptr{Cvoid}}) =
    lib.AutoCompleteConfig_SetTriggerCharacters(self, characters)

"""
$(TYPEDSIGNATURES)
"""
SetWordCharacters(self::AutoCompleteConfig, characters::Union{String,Ptr{Cchar},Ptr{Cvoid}}) =
    lib.AutoCompleteConfig_SetWordCharacters(self, characters)

"""
$(TYPEDSIGNATURES)
"""
SetTriggerShortcut(self::AutoCompleteConfig, shortcut::Union{lib.ImGuiKeyChord,Integer}) =
    lib.AutoCompleteConfig_SetTriggerShortcut(self, shortcut)

"""
$(TYPEDSIGNATURES)
"""
SetAutoInsertSingleSuggestions(self::AutoCompleteConfig, value::Bool) =
    lib.AutoCompleteConfig_SetAutoInsertSingleSuggestions(self, value)

"""
$(TYPEDSIGNATURES)
"""
SetTriggerDelay(self::AutoCompleteConfig, milliseconds::Integer) =
    lib.AutoCompleteConfig_SetTriggerDelay(self, milliseconds)

"""
$(TYPEDSIGNATURES)
"""
SetNoSuggestionsLabel(self::AutoCompleteConfig, label::Union{String,Ptr{Cchar},Ptr{Cvoid}}) =
    lib.AutoCompleteConfig_SetNoSuggestionsLabel(self, label)

"""
$(TYPEDSIGNATURES)
"""
SetSuggestionWidth(self::AutoCompleteConfig, width::Integer) = lib.AutoCompleteConfig_SetSuggestionWidth(self, width)

"""
$(TYPEDSIGNATURES)
"""
SetCallback(self::AutoCompleteConfig, cb) = lib.AutoCompleteConfig_SetCallback(self, cb)

"""
$(TYPEDSIGNATURES)
"""
SetUserData(self::AutoCompleteConfig, userData::VoidablePtrOrRef{Cvoid}) =
    lib.AutoCompleteConfig_SetUserData(self, userData)

"""
$(TYPEDSIGNATURES)
"""
GetSearchTerm(self::Ptr{lib.AutoCompleteState}) = string_or_empty(lib.AutoCompleteState_GetSearchTerm(self))

"""
$(TYPEDSIGNATURES)
"""
GetSearchTermStart(self::Ptr{lib.AutoCompleteState}) = lib.AutoCompleteState_GetSearchTermStart(self)

"""
$(TYPEDSIGNATURES)
"""
GetSearchTermEnd(self::Ptr{lib.AutoCompleteState}) = lib.AutoCompleteState_GetSearchTermEnd(self)

"""
$(TYPEDSIGNATURES)
"""
GetReplacementStart(self::Ptr{lib.AutoCompleteState}) = lib.AutoCompleteState_GetReplacementStart(self)

"""
$(TYPEDSIGNATURES)
"""
SetReplacementStart(self::Ptr{lib.AutoCompleteState}, pos::lib.DocPos_c) =
    lib.AutoCompleteState_SetReplacementStart(self, pos)

"""
$(TYPEDSIGNATURES)
"""
GetReplacementEnd(self::Ptr{lib.AutoCompleteState}) = lib.AutoCompleteState_GetReplacementEnd(self)

"""
$(TYPEDSIGNATURES)
"""
SetReplacementEnd(self::Ptr{lib.AutoCompleteState}, pos::lib.DocPos_c) =
    lib.AutoCompleteState_SetReplacementEnd(self, pos)

"""
$(TYPEDSIGNATURES)
"""
InIdentifier(self::Ptr{lib.AutoCompleteState}) = lib.AutoCompleteState_InIdentifier(self)

"""
$(TYPEDSIGNATURES)
"""
InNumber(self::Ptr{lib.AutoCompleteState}) = lib.AutoCompleteState_InNumber(self)

"""
$(TYPEDSIGNATURES)
"""
InComment(self::Ptr{lib.AutoCompleteState}) = lib.AutoCompleteState_InComment(self)

"""
$(TYPEDSIGNATURES)
"""
InString(self::Ptr{lib.AutoCompleteState}) = lib.AutoCompleteState_InString(self)

"""
$(TYPEDSIGNATURES)
"""
GetLanguage(self::Ptr{lib.AutoCompleteState}) = lib.AutoCompleteState_GetLanguage(self)

"""
$(TYPEDSIGNATURES)
"""
GetUserData(self::Ptr{lib.AutoCompleteState}) = lib.AutoCompleteState_GetUserData(self)

"""
$(TYPEDSIGNATURES)
"""
ClearSuggestions(self::Ptr{lib.AutoCompleteState}) = lib.AutoCompleteState_ClearSuggestions(self)

"""
$(TYPEDSIGNATURES)
"""
AddSuggestion(
    self::Ptr{lib.AutoCompleteState},
    suggestion::Union{String,Ptr{Cchar},Ptr{Cvoid}},
    label::Union{String,Ptr{Cchar},Ptr{Cvoid}},
) = lib.AutoCompleteState_AddSuggestion(self, suggestion, label)

"""
$(TYPEDSIGNATURES)
"""
GetSuggestionCount(self::Ptr{lib.AutoCompleteState}) = lib.AutoCompleteState_GetSuggestionCount(self)

"""
$(TYPEDSIGNATURES)
"""
GetSuggestion(self::Ptr{lib.AutoCompleteState}, index::Integer) =
    string_or_empty(lib.AutoCompleteState_GetSuggestion(self, index))

"""
$(TYPEDSIGNATURES)
"""
GetLabel(self::Ptr{lib.AutoCompleteState}, index::Integer) =
    string_or_empty(lib.AutoCompleteState_GetLabel(self, index))

"""
$(TYPEDSIGNATURES)
"""
SetSuggestionsPromise(self::Ptr{lib.AutoCompleteState}, value::Bool) =
    lib.AutoCompleteState_SetSuggestionsPromise(self, value)

public SetTabSize,
    GetTabSize,
    SetInsertSpacesOnTabs,
    IsInsertSpacesOnTabs,
    SetLineSpacing,
    GetLineSpacing,
    SetWordWrapEnabled,
    IsWordWrapEnabled,
    SetReadOnlyEnabled,
    IsReadOnlyEnabled,
    SetFindReplaceEnabled,
    IsFindReplaceEnabled,
    SetCaretsVisible,
    IsCaretsVisible,
    SetAutoIndentEnabled,
    IsAutoIndentEnabled,
    SetShowWhitespacesEnabled,
    IsShowWhitespacesEnabled,
    SetShowSpacesEnabled,
    IsShowSpacesEnabled,
    SetShowTabsEnabled,
    IsShowTabsEnabled,
    SetShowLineNumbersEnabled,
    IsShowLineNumbersEnabled,
    SetShowMiniMapEnabled,
    IsShowMiniMapEnabled,
    SetMiniMapColumns,
    GetMiniMapColumns,
    SetShowScrollbarMiniMapEnabled,
    IsShowScrollbarMiniMapEnabled,
    SetShowPanScrollIndicatorEnabled,
    IsShowPanScrollIndicatorEnabled,
    SetMiddleMousePanMode,
    SetMiddleMouseScrollMode,
    IsMiddleMousePanMode,
    SetSmoothScrollingEnabled,
    IsSmoothScrollingEnabled,
    SetShowCurrentLineHighlightEnabled,
    IsShowCurrentLineHighlightEnabled,
    SetShowMatchingBrackets,
    IsShowingMatchingBrackets,
    SetCompletePairedGlyphs,
    IsCompletingPairedGlyphs,
    SetLineFoldingEnabled,
    IsLineFoldingEnabled,
    SetOverwriteEnabled,
    IsOverwriteEnabled,
    SetLeftMargin,
    GetLeftMargin,
    SetDecorationLeftMargin,
    GetDecorationLeftMargin,
    SetTextLeftMargin,
    GetTextLeftMargin,
    SetText,
    GetText,
    GetSectionText,
    GetCursorText,
    GetLineText,
    ReplaceSectionText,
    ClearText,
    IsEmpty,
    GetLineCount,
    Render,
    SetFocus,
    Cut,
    Copy,
    Paste,
    Undo,
    Redo,
    CanUndo,
    CanRedo,
    GetUndoIndex,
    SelectAll,
    SelectLine,
    SelectLines,
    SelectRegion,
    SelectToBrackets,
    GrowSelections,
    ShrinkSelections,
    AddNextOccurrence,
    SelectAllOccurrences,
    AnyCursorHasSelection,
    AllCursorsHaveSelection,
    CursorHasSelection,
    MainCursorHasSelection,
    CurrentCursorHasSelection,
    ClearCursors,
    GetNumberOfCursors,
    GetCursorPosition,
    GetMainCursorPosition,
    GetCurrentCursorPosition,
    GetCursorSelection,
    GetMainCursorSelection,
    GetCurrentCursorSelection,
    IsMousePosOverGlyph,
    IsMousePosOverTextArea,
    GetDocPosAtMousePos,
    GetWordAtMousePos,
    ScrollToLine,
    GetFirstVisibleRow,
    GetLastVisibleRow,
    GetFirstVisibleColumn,
    GetLastVisibleColumn,
    SetCursor,
    GetLineHeight,
    GetGlyphWidth,
    DocPos2VisPos,
    VisPos2DocPos,
    DocPos2ScreenPos,
    IsDocPosVisible,
    IsVisPosOverGlyph,
    FindWordStart,
    FindWordEnd,
    SelectFirstOccurrenceOf,
    SelectNextOccurrenceOf,
    SelectAllOccurrencesOf,
    ReplaceTextInCurrentCursor,
    ReplaceTextInAllCursors,
    OpenFindReplaceWindow,
    CloseFindReplaceWindow,
    HasFindString,
    FindNext,
    FindAll,
    SetFindButtonLabel,
    SetFindAllButtonLabel,
    SetReplaceButtonLabel,
    SetReplaceAllButtonLabel,
    AddMarker,
    ClearMarkers,
    HasMarkers,
    AddSquiggle,
    ClearSquiggles,
    HasSquiggles,
    SetChangeCallback,
    ClearChangeCallback,
    HasChangeCallback,
    ClearTransactionCallback,
    HasTransactionCallback,
    SetInsertor,
    ClearInsertor,
    HasInsertor,
    SetDeletor,
    ClearDeletor,
    HasDeletor,
    SetUserData,
    GetUserData,
    IterateUserData,
    SetLineDecorator,
    ClearLineDecorator,
    HasLineDecorator,
    SetCustomCaretRenderer,
    ClearCustomCaretRenderer,
    HasCustomCaretRenderer,
    SetCustomLineNumberRenderer,
    ClearCustomLineNumberRenderer,
    HasCustomLineNumberRenderer,
    SetLineNumberContextMenuCallback,
    ClearLineNumberContextMenuCallback,
    HasLineNumberContextMenuCallback,
    SetTextContextMenuCallback,
    ClearTextContextMenuCallback,
    HasTextContextMenuCallback,
    SetTextHoverCallback,
    ClearTextHoverCallback,
    HasTextHoverCallback,
    FoldAroundLine,
    UnfoldAroundLine,
    ToggleAtLine,
    UnfoldAll,
    IsLineFoldable,
    IsLineFolded,
    IsLineVisible,
    IsLineHidden,
    IndentLines,
    DeindentLines,
    MoveUpLines,
    MoveDownLines,
    ToggleComments,
    FilterSelections,
    SelectionToLowerCase,
    SelectionToUpperCase,
    StripTrailingWhitespaces,
    FilterLines,
    TabsToSpaces,
    SpacesToTabs,
    SetPalette,
    GetPalette,
    SetDefaultPalette,
    GetDefaultPalette,
    GetDarkPalette,
    GetLightPalette,
    HasPrevious,
    Previous,
    SetLanguage,
    GetLanguage,
    HasLanguage,
    GetLanguageName,
    SetLanguageChangeCallback,
    LookupLanguage,
    LookupLanguageByExtension,
    IterateIdentifiers,
    SetAutoCompleteConfig,
    Write,
    IsLetter,
    IsNumber,
    IsWord,
    IsWhiteSpace,
    IsXidStart,
    IsXidContinue,
    IsLower,
    IsUpper,
    IsEastAsian,
    ToUpper,
    ToLower,
    IsPairOpener,
    IsPairCloser,
    ToPairCloser,
    ToPairOpener,
    IsMatchingPair,
    IsBracketOpener,
    IsBracketCloser,
    IsMatchingBrackets,
    SetLineBreakConfig,
    SetImGuiContext,
    SetSideBySideMode,
    GetSideBySideMode,
    SetColors,
    Destroy,
    Connect,
    Disconnect,
    IsConnected,
    SetTriggerOnTyping,
    SetTriggerOnShortcut,
    SetTriggerInComments,
    SetTriggerInStrings,
    SetTriggerCharacters,
    SetWordCharacters,
    SetTriggerShortcut,
    SetAutoInsertSingleSuggestions,
    SetTriggerDelay,
    SetNoSuggestionsLabel,
    SetSuggestionWidth,
    SetCallback,
    GetSearchTerm,
    GetSearchTermStart,
    GetSearchTermEnd,
    GetReplacementStart,
    SetReplacementStart,
    GetReplacementEnd,
    SetReplacementEnd,
    InIdentifier,
    InNumber,
    InComment,
    InString,
    ClearSuggestions,
    AddSuggestion,
    GetSuggestionCount,
    GetSuggestion,
    GetLabel,
    SetSuggestionsPromise,
    SetAutoCompleteSuggestions
