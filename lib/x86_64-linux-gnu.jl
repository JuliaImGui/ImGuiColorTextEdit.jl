module lib

using CEnum: CEnum, @cenum

to_c_type(t::Type) = t
to_c_type_pairs(va_list) = map(enumerate(to_c_type.(va_list))) do (ind, type)
    :(va_list[$ind]::$type)
end

using cimCTE_jll: libcimCTE

# Everything we need from ImGui, imported here so that the generated wrappers
# can refer to all their types as `lib.X`.
using CImGui: ImVec2, ImWchar, ImU32, ImGuiContext, ImDrawList, ImGuiKeyChord,
    ImGuiChildFlags, ImGuiChildFlags_,
    ImGuiWindowFlags, ImGuiWindowFlags_,
    ImGuiWindowFlags_NoMove, ImGuiWindowFlags_HorizontalScrollbar

# cimCTE.h refers to ImGui's vector types by their cimgui names, which CImGui.jl
# generates under their C++ names.
const ImVec2_c = ImVec2


struct DocPos_c
    line::Csize_t
    index::Csize_t
end
function Base.getproperty(x::Ptr{DocPos_c}, f::Symbol)
    f === :line && return Ptr{Csize_t}(x + 0)
    f === :index && return Ptr{Csize_t}(x + 8)
    return getfield(x, f)
end

function Base.setproperty!(x::Ptr{DocPos_c}, f::Symbol, v)
    unsafe_store!(getproperty(x, f), v)
end


const DocPos = DocPos_c

struct DocSelection_c
    start::DocPos_c
    _end::DocPos_c
end
function Base.getproperty(x::Ptr{DocSelection_c}, f::Symbol)
    f === :start && return Ptr{DocPos_c}(x + 0)
    f === :_end && return Ptr{DocPos_c}(x + 16)
    return getfield(x, f)
end

function Base.setproperty!(x::Ptr{DocSelection_c}, f::Symbol, v)
    unsafe_store!(getproperty(x, f), v)
end


const DocSelection = DocSelection_c

struct VisPos_c
    row::Csize_t
    column::Csize_t
end
function Base.getproperty(x::Ptr{VisPos_c}, f::Symbol)
    f === :row && return Ptr{Csize_t}(x + 0)
    f === :column && return Ptr{Csize_t}(x + 8)
    return getfield(x, f)
end

function Base.setproperty!(x::Ptr{VisPos_c}, f::Symbol, v)
    unsafe_store!(getproperty(x, f), v)
end


const VisPos = VisPos_c

struct TextEditor
end

@cenum Scroll::UInt32 begin
    alignTop = 0
    alignMiddle = 1
    alignBottom = 2
end

@cenum SquiggleStyle::UInt32 begin
    SquiggleStyle_wave = 0
    SquiggleStyle_background = 1
end

struct Decorator
    line::Csize_t
    width::Cfloat
    height::Cfloat
    glyphSize::ImVec2_c
    userData::Ptr{Cvoid}
end
function Base.getproperty(x::Ptr{Decorator}, f::Symbol)
    f === :line && return Ptr{Csize_t}(x + 0)
    f === :width && return Ptr{Cfloat}(x + 8)
    f === :height && return Ptr{Cfloat}(x + 12)
    f === :glyphSize && return Ptr{ImVec2_c}(x + 16)
    f === :userData && return Ptr{Ptr{Cvoid}}(x + 24)
    return getfield(x, f)
end

function Base.setproperty!(x::Ptr{Decorator}, f::Symbol, v)
    unsafe_store!(getproperty(x, f), v)
end


struct CustomCaret
    drawList::Ptr{ImDrawList}
    glyphPos::ImVec2_c
    glyphSize::ImVec2_c
    caretVisible::Bool
    caretColor::ImU32
    cursorIndex::Csize_t
end
function Base.getproperty(x::Ptr{CustomCaret}, f::Symbol)
    f === :drawList && return Ptr{Ptr{ImDrawList}}(x + 0)
    f === :glyphPos && return Ptr{ImVec2_c}(x + 8)
    f === :glyphSize && return Ptr{ImVec2_c}(x + 16)
    f === :caretVisible && return Ptr{Bool}(x + 24)
    f === :caretColor && return Ptr{ImU32}(x + 28)
    f === :cursorIndex && return Ptr{Csize_t}(x + 32)
    return getfield(x, f)
end

function Base.setproperty!(x::Ptr{CustomCaret}, f::Symbol, v)
    unsafe_store!(getproperty(x, f), v)
end


struct CustomLineNumber
    drawList::Ptr{ImDrawList}
    pos::ImVec2_c
    size::ImVec2_c
    digits::Csize_t
    lineNumber::Csize_t
    cursorLineNumber::Csize_t
    color::ImU32
end

struct PopupData
    pos::DocPos_c
    userData::Ptr{Cvoid}
end
function Base.getproperty(x::Ptr{PopupData}, f::Symbol)
    f === :pos && return Ptr{DocPos_c}(x + 0)
    f === :userData && return Ptr{Ptr{Cvoid}}(x + 16)
    return getfield(x, f)
end

function Base.setproperty!(x::Ptr{PopupData}, f::Symbol, v)
    unsafe_store!(getproperty(x, f), v)
end


@cenum Color::UInt32 begin
    text = 0
    keyword = 1
    declaration = 2
    number = 3
    string = 4
    punctuation = 5
    preprocessor = 6
    identifier = 7
    knownIdentifier = 8
    comment = 9
    background = 10
    cursor = 11
    selection = 12
    whitespace = 13
    matchingBracketBackground = 14
    matchingBracketActive = 15
    matchingBracketLevel1 = 16
    matchingBracketLevel2 = 17
    matchingBracketLevel3 = 18
    matchingBracketError = 19
    lineNumber = 20
    currentLineNumber = 21
    currentLineHighlight = 22
    currentLineHighlightBorder = 23
    customColor1 = 24
    customColor2 = 25
    customColor3 = 26
    customColor4 = 27
    customColor5 = 28
    customColor6 = 29
    customColor7 = 30
    customColor8 = 31
    customColor9 = 32
    count = 33
end

@cenum BreakOption::UInt32 begin
    mustBreak = 0
    allowBreak = 1
    noBreak = 2
    undefined = 3
end

struct Glyph
    codepoint::ImWchar
    color::Color
    breakOption::BreakOption
    columns::UInt8
    squiggle::UInt32
end
function Base.getproperty(x::Ptr{Glyph}, f::Symbol)
    f === :codepoint && return Ptr{ImWchar}(x + 0)
    f === :color && return Ptr{Color}(x + 4)
    f === :breakOption && return Ptr{BreakOption}(x + 8)
    f === :columns && return Ptr{UInt8}(x + 12)
    f === :squiggle && return Ptr{UInt32}(x + 16)
    return getfield(x, f)
end

function Base.setproperty!(x::Ptr{Glyph}, f::Symbol, v)
    unsafe_store!(getproperty(x, f), v)
end


struct CodePoint
end

mutable struct Change end

mutable struct Palette end

mutable struct Iterator end

mutable struct Language end

mutable struct AutoCompleteState end

mutable struct AutoCompleteConfig end

mutable struct LineBreakConfig end

struct TextDiff
end

struct TrieAutoComplete
end

function TextEditor_TextEditor()
    ccall((:TextEditor_TextEditor, libcimCTE), Ptr{TextEditor}, ())
end

function TextEditor_destroy(self)
    ccall((:TextEditor_destroy, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function DocPos_DocPos_Nil()
    ccall((:DocPos_DocPos_Nil, libcimCTE), Ptr{DocPos}, ())
end

function DocPos_destroy(self)
    ccall((:DocPos_destroy, libcimCTE), Cvoid, (Ptr{DocPos},), self)
end

function DocPos_DocPos_size_t(line, index)
    ccall((:DocPos_DocPos_size_t, libcimCTE), Ptr{DocPos}, (Csize_t, Csize_t), line, index)
end

function DocSelection_DocSelection_Nil()
    ccall((:DocSelection_DocSelection_Nil, libcimCTE), Ptr{DocSelection}, ())
end

function DocSelection_destroy(self)
    ccall((:DocSelection_destroy, libcimCTE), Cvoid, (Ptr{DocSelection},), self)
end

function DocSelection_DocSelection_DocPos(start, _end)
    ccall((:DocSelection_DocSelection_DocPos, libcimCTE), Ptr{DocSelection}, (DocPos_c, DocPos_c), start, _end)
end

function VisPos_VisPos_Nil()
    ccall((:VisPos_VisPos_Nil, libcimCTE), Ptr{VisPos}, ())
end

function VisPos_destroy(self)
    ccall((:VisPos_destroy, libcimCTE), Cvoid, (Ptr{VisPos},), self)
end

function VisPos_VisPos_size_t(row, column)
    ccall((:VisPos_VisPos_size_t, libcimCTE), Ptr{VisPos}, (Csize_t, Csize_t), row, column)
end

function TextEditor_SetTabSize(self, value)
    ccall((:TextEditor_SetTabSize, libcimCTE), Cvoid, (Ptr{TextEditor}, Csize_t), self, value)
end

function TextEditor_GetTabSize(self)
    ccall((:TextEditor_GetTabSize, libcimCTE), Csize_t, (Ptr{TextEditor},), self)
end

function TextEditor_SetInsertSpacesOnTabs(self, value)
    ccall((:TextEditor_SetInsertSpacesOnTabs, libcimCTE), Cvoid, (Ptr{TextEditor}, Bool), self, value)
end

function TextEditor_IsInsertSpacesOnTabs(self)
    ccall((:TextEditor_IsInsertSpacesOnTabs, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_SetLineSpacing(self, value)
    ccall((:TextEditor_SetLineSpacing, libcimCTE), Cvoid, (Ptr{TextEditor}, Cfloat), self, value)
end

function TextEditor_GetLineSpacing(self)
    ccall((:TextEditor_GetLineSpacing, libcimCTE), Cfloat, (Ptr{TextEditor},), self)
end

function TextEditor_SetWordWrapEnabled(self, value)
    ccall((:TextEditor_SetWordWrapEnabled, libcimCTE), Cvoid, (Ptr{TextEditor}, Bool), self, value)
end

function TextEditor_IsWordWrapEnabled(self)
    ccall((:TextEditor_IsWordWrapEnabled, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_SetReadOnlyEnabled(self, value)
    ccall((:TextEditor_SetReadOnlyEnabled, libcimCTE), Cvoid, (Ptr{TextEditor}, Bool), self, value)
end

function TextEditor_IsReadOnlyEnabled(self)
    ccall((:TextEditor_IsReadOnlyEnabled, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_SetFindReplaceEnabled(self, value)
    ccall((:TextEditor_SetFindReplaceEnabled, libcimCTE), Cvoid, (Ptr{TextEditor}, Bool), self, value)
end

function TextEditor_IsFindReplaceEnabled(self)
    ccall((:TextEditor_IsFindReplaceEnabled, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_SetCaretsVisible(self, value)
    ccall((:TextEditor_SetCaretsVisible, libcimCTE), Cvoid, (Ptr{TextEditor}, Bool), self, value)
end

function TextEditor_IsCaretsVisible(self)
    ccall((:TextEditor_IsCaretsVisible, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_SetAutoIndentEnabled(self, value)
    ccall((:TextEditor_SetAutoIndentEnabled, libcimCTE), Cvoid, (Ptr{TextEditor}, Bool), self, value)
end

function TextEditor_IsAutoIndentEnabled(self)
    ccall((:TextEditor_IsAutoIndentEnabled, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_SetShowWhitespacesEnabled(self, value)
    ccall((:TextEditor_SetShowWhitespacesEnabled, libcimCTE), Cvoid, (Ptr{TextEditor}, Bool), self, value)
end

function TextEditor_IsShowWhitespacesEnabled(self)
    ccall((:TextEditor_IsShowWhitespacesEnabled, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_SetShowSpacesEnabled(self, value)
    ccall((:TextEditor_SetShowSpacesEnabled, libcimCTE), Cvoid, (Ptr{TextEditor}, Bool), self, value)
end

function TextEditor_IsShowSpacesEnabled(self)
    ccall((:TextEditor_IsShowSpacesEnabled, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_SetShowTabsEnabled(self, value)
    ccall((:TextEditor_SetShowTabsEnabled, libcimCTE), Cvoid, (Ptr{TextEditor}, Bool), self, value)
end

function TextEditor_IsShowTabsEnabled(self)
    ccall((:TextEditor_IsShowTabsEnabled, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_SetShowLineNumbersEnabled(self, value)
    ccall((:TextEditor_SetShowLineNumbersEnabled, libcimCTE), Cvoid, (Ptr{TextEditor}, Bool), self, value)
end

function TextEditor_IsShowLineNumbersEnabled(self)
    ccall((:TextEditor_IsShowLineNumbersEnabled, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_SetShowMiniMapEnabled(self, value)
    ccall((:TextEditor_SetShowMiniMapEnabled, libcimCTE), Cvoid, (Ptr{TextEditor}, Bool), self, value)
end

function TextEditor_IsShowMiniMapEnabled(self)
    ccall((:TextEditor_IsShowMiniMapEnabled, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_SetMiniMapColumns(self, value)
    ccall((:TextEditor_SetMiniMapColumns, libcimCTE), Cvoid, (Ptr{TextEditor}, Csize_t), self, value)
end

function TextEditor_GetMiniMapColumns(self)
    ccall((:TextEditor_GetMiniMapColumns, libcimCTE), Csize_t, (Ptr{TextEditor},), self)
end

function TextEditor_SetShowScrollbarMiniMapEnabled(self, value)
    ccall((:TextEditor_SetShowScrollbarMiniMapEnabled, libcimCTE), Cvoid, (Ptr{TextEditor}, Bool), self, value)
end

function TextEditor_IsShowScrollbarMiniMapEnabled(self)
    ccall((:TextEditor_IsShowScrollbarMiniMapEnabled, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_SetShowPanScrollIndicatorEnabled(self, value)
    ccall((:TextEditor_SetShowPanScrollIndicatorEnabled, libcimCTE), Cvoid, (Ptr{TextEditor}, Bool), self, value)
end

function TextEditor_IsShowPanScrollIndicatorEnabled(self)
    ccall((:TextEditor_IsShowPanScrollIndicatorEnabled, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_SetMiddleMousePanMode(self)
    ccall((:TextEditor_SetMiddleMousePanMode, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function TextEditor_SetMiddleMouseScrollMode(self)
    ccall((:TextEditor_SetMiddleMouseScrollMode, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function TextEditor_IsMiddleMousePanMode(self)
    ccall((:TextEditor_IsMiddleMousePanMode, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_SetSmoothScrollingEnabled(self, value)
    ccall((:TextEditor_SetSmoothScrollingEnabled, libcimCTE), Cvoid, (Ptr{TextEditor}, Bool), self, value)
end

function TextEditor_IsSmoothScrollingEnabled(self)
    ccall((:TextEditor_IsSmoothScrollingEnabled, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_SetShowCurrentLineHighlightEnabled(self, value)
    ccall((:TextEditor_SetShowCurrentLineHighlightEnabled, libcimCTE), Cvoid, (Ptr{TextEditor}, Bool), self, value)
end

function TextEditor_IsShowCurrentLineHighlightEnabled(self)
    ccall((:TextEditor_IsShowCurrentLineHighlightEnabled, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_SetShowMatchingBrackets(self, value)
    ccall((:TextEditor_SetShowMatchingBrackets, libcimCTE), Cvoid, (Ptr{TextEditor}, Bool), self, value)
end

function TextEditor_IsShowingMatchingBrackets(self)
    ccall((:TextEditor_IsShowingMatchingBrackets, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_SetCompletePairedGlyphs(self, value)
    ccall((:TextEditor_SetCompletePairedGlyphs, libcimCTE), Cvoid, (Ptr{TextEditor}, Bool), self, value)
end

function TextEditor_IsCompletingPairedGlyphs(self)
    ccall((:TextEditor_IsCompletingPairedGlyphs, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_SetLineFoldingEnabled(self, value)
    ccall((:TextEditor_SetLineFoldingEnabled, libcimCTE), Cvoid, (Ptr{TextEditor}, Bool), self, value)
end

function TextEditor_IsLineFoldingEnabled(self)
    ccall((:TextEditor_IsLineFoldingEnabled, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_SetOverwriteEnabled(self, value)
    ccall((:TextEditor_SetOverwriteEnabled, libcimCTE), Cvoid, (Ptr{TextEditor}, Bool), self, value)
end

function TextEditor_IsOverwriteEnabled(self)
    ccall((:TextEditor_IsOverwriteEnabled, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_SetLeftMargin(self, value)
    ccall((:TextEditor_SetLeftMargin, libcimCTE), Cvoid, (Ptr{TextEditor}, Csize_t), self, value)
end

function TextEditor_GetLeftMargin(self)
    ccall((:TextEditor_GetLeftMargin, libcimCTE), Csize_t, (Ptr{TextEditor},), self)
end

function TextEditor_SetDecorationLeftMargin(self, value)
    ccall((:TextEditor_SetDecorationLeftMargin, libcimCTE), Cvoid, (Ptr{TextEditor}, Csize_t), self, value)
end

function TextEditor_GetDecorationLeftMargin(self)
    ccall((:TextEditor_GetDecorationLeftMargin, libcimCTE), Csize_t, (Ptr{TextEditor},), self)
end

function TextEditor_SetTextLeftMargin(self, value)
    ccall((:TextEditor_SetTextLeftMargin, libcimCTE), Cvoid, (Ptr{TextEditor}, Csize_t), self, value)
end

function TextEditor_GetTextLeftMargin(self)
    ccall((:TextEditor_GetTextLeftMargin, libcimCTE), Csize_t, (Ptr{TextEditor},), self)
end

function TextEditor_SetText_std_string_view(self, text)
    ccall((:TextEditor_SetText_std_string_view, libcimCTE), Cvoid, (Ptr{TextEditor}, Ptr{Cchar}), self, text)
end

function TextEditor_GetText(self)
    ccall((:TextEditor_GetText, libcimCTE), Ptr{Cchar}, (Ptr{TextEditor},), self)
end

function TextEditor_GetSectionText_DocPos(self, start, _end)
    ccall((:TextEditor_GetSectionText_DocPos, libcimCTE), Ptr{Cchar}, (Ptr{TextEditor}, DocPos_c, DocPos_c), self, start, _end)
end

function TextEditor_GetSectionText_DocSelection(self, selection)
    ccall((:TextEditor_GetSectionText_DocSelection, libcimCTE), Ptr{Cchar}, (Ptr{TextEditor}, DocSelection_c), self, selection)
end

function TextEditor_GetCursorText(self, cursor)
    ccall((:TextEditor_GetCursorText, libcimCTE), Ptr{Cchar}, (Ptr{TextEditor}, Csize_t), self, cursor)
end

function TextEditor_GetLineText(self, line)
    ccall((:TextEditor_GetLineText, libcimCTE), Ptr{Cchar}, (Ptr{TextEditor}, Csize_t), self, line)
end

function TextEditor_ReplaceSectionText_DocPos(self, start, _end, text)
    ccall((:TextEditor_ReplaceSectionText_DocPos, libcimCTE), Cvoid, (Ptr{TextEditor}, DocPos_c, DocPos_c, Ptr{Cchar}), self, start, _end, text)
end

function TextEditor_ReplaceSectionText_DocSelection(self, selection, text)
    ccall((:TextEditor_ReplaceSectionText_DocSelection, libcimCTE), Cvoid, (Ptr{TextEditor}, DocSelection_c, Ptr{Cchar}), self, selection, text)
end

function TextEditor_ClearText(self)
    ccall((:TextEditor_ClearText, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function TextEditor_IsEmpty(self)
    ccall((:TextEditor_IsEmpty, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_GetLineCount(self)
    ccall((:TextEditor_GetLineCount, libcimCTE), Csize_t, (Ptr{TextEditor},), self)
end

function TextEditor_Render(self, title, size, childFlags, windowFlags)
    ccall((:TextEditor_Render, libcimCTE), Bool, (Ptr{TextEditor}, Ptr{Cchar}, ImVec2_c, ImGuiChildFlags, ImGuiWindowFlags), self, title, size, childFlags, windowFlags)
end

function TextEditor_SetFocus(self)
    ccall((:TextEditor_SetFocus, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function TextEditor_Cut(self)
    ccall((:TextEditor_Cut, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function TextEditor_Copy(self)
    ccall((:TextEditor_Copy, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function TextEditor_Paste(self)
    ccall((:TextEditor_Paste, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function TextEditor_Undo(self)
    ccall((:TextEditor_Undo, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function TextEditor_Redo(self)
    ccall((:TextEditor_Redo, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function TextEditor_CanUndo(self)
    ccall((:TextEditor_CanUndo, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_CanRedo(self)
    ccall((:TextEditor_CanRedo, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_GetUndoIndex(self)
    ccall((:TextEditor_GetUndoIndex, libcimCTE), Csize_t, (Ptr{TextEditor},), self)
end

function TextEditor_SelectAll(self)
    ccall((:TextEditor_SelectAll, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function TextEditor_SelectLine(self, line)
    ccall((:TextEditor_SelectLine, libcimCTE), Cvoid, (Ptr{TextEditor}, Csize_t), self, line)
end

function TextEditor_SelectLines(self, start, _end)
    ccall((:TextEditor_SelectLines, libcimCTE), Cvoid, (Ptr{TextEditor}, Csize_t, Csize_t), self, start, _end)
end

function TextEditor_SelectRegion(self, start, _end)
    ccall((:TextEditor_SelectRegion, libcimCTE), Cvoid, (Ptr{TextEditor}, DocPos_c, DocPos_c), self, start, _end)
end

function TextEditor_SelectToBrackets(self, includeBrackets)
    ccall((:TextEditor_SelectToBrackets, libcimCTE), Cvoid, (Ptr{TextEditor}, Bool), self, includeBrackets)
end

function TextEditor_GrowSelections(self)
    ccall((:TextEditor_GrowSelections, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function TextEditor_ShrinkSelections(self)
    ccall((:TextEditor_ShrinkSelections, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function TextEditor_AddNextOccurrence(self, wholeWord)
    ccall((:TextEditor_AddNextOccurrence, libcimCTE), Cvoid, (Ptr{TextEditor}, Bool), self, wholeWord)
end

function TextEditor_SelectAllOccurrences(self, wholeWord)
    ccall((:TextEditor_SelectAllOccurrences, libcimCTE), Cvoid, (Ptr{TextEditor}, Bool), self, wholeWord)
end

function TextEditor_AnyCursorHasSelection(self)
    ccall((:TextEditor_AnyCursorHasSelection, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_AllCursorsHaveSelection(self)
    ccall((:TextEditor_AllCursorsHaveSelection, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_CursorHasSelection(self, cursor)
    ccall((:TextEditor_CursorHasSelection, libcimCTE), Bool, (Ptr{TextEditor}, Csize_t), self, cursor)
end

function TextEditor_MainCursorHasSelection(self)
    ccall((:TextEditor_MainCursorHasSelection, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_CurrentCursorHasSelection(self)
    ccall((:TextEditor_CurrentCursorHasSelection, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_ClearCursors(self)
    ccall((:TextEditor_ClearCursors, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function TextEditor_GetNumberOfCursors(self)
    ccall((:TextEditor_GetNumberOfCursors, libcimCTE), Csize_t, (Ptr{TextEditor},), self)
end

function TextEditor_GetCursorPosition(self, cursor)
    ccall((:TextEditor_GetCursorPosition, libcimCTE), DocPos_c, (Ptr{TextEditor}, Csize_t), self, cursor)
end

function TextEditor_GetMainCursorPosition(self)
    ccall((:TextEditor_GetMainCursorPosition, libcimCTE), DocPos_c, (Ptr{TextEditor},), self)
end

function TextEditor_GetCurrentCursorPosition(self)
    ccall((:TextEditor_GetCurrentCursorPosition, libcimCTE), DocPos_c, (Ptr{TextEditor},), self)
end

function TextEditor_GetCursorSelection(self, cursor)
    ccall((:TextEditor_GetCursorSelection, libcimCTE), DocSelection_c, (Ptr{TextEditor}, Csize_t), self, cursor)
end

function TextEditor_GetMainCursorSelection(self)
    ccall((:TextEditor_GetMainCursorSelection, libcimCTE), DocSelection_c, (Ptr{TextEditor},), self)
end

function TextEditor_GetCurrentCursorSelection(self)
    ccall((:TextEditor_GetCurrentCursorSelection, libcimCTE), DocSelection_c, (Ptr{TextEditor},), self)
end

function TextEditor_IsMousePosOverGlyph(self, mousePos)
    ccall((:TextEditor_IsMousePosOverGlyph, libcimCTE), Bool, (Ptr{TextEditor}, ImVec2_c), self, mousePos)
end

function TextEditor_IsMousePosOverTextArea(self, mousePos)
    ccall((:TextEditor_IsMousePosOverTextArea, libcimCTE), Bool, (Ptr{TextEditor}, ImVec2_c), self, mousePos)
end

function TextEditor_GetDocPosAtMousePos(self, mousePos)
    ccall((:TextEditor_GetDocPosAtMousePos, libcimCTE), DocPos_c, (Ptr{TextEditor}, ImVec2_c), self, mousePos)
end

function TextEditor_GetWordAtMousePos(self, mousePos)
    ccall((:TextEditor_GetWordAtMousePos, libcimCTE), Ptr{Cchar}, (Ptr{TextEditor}, ImVec2_c), self, mousePos)
end

function TextEditor_ScrollToLine(self, line, alignment)
    ccall((:TextEditor_ScrollToLine, libcimCTE), Cvoid, (Ptr{TextEditor}, Csize_t, Scroll), self, line, alignment)
end

function TextEditor_GetFirstVisibleRow(self)
    ccall((:TextEditor_GetFirstVisibleRow, libcimCTE), Csize_t, (Ptr{TextEditor},), self)
end

function TextEditor_GetLastVisibleRow(self)
    ccall((:TextEditor_GetLastVisibleRow, libcimCTE), Csize_t, (Ptr{TextEditor},), self)
end

function TextEditor_GetFirstVisibleColumn(self)
    ccall((:TextEditor_GetFirstVisibleColumn, libcimCTE), Csize_t, (Ptr{TextEditor},), self)
end

function TextEditor_GetLastVisibleColumn(self)
    ccall((:TextEditor_GetLastVisibleColumn, libcimCTE), Csize_t, (Ptr{TextEditor},), self)
end

function TextEditor_SetCursor(self, pos)
    ccall((:TextEditor_SetCursor, libcimCTE), Cvoid, (Ptr{TextEditor}, DocPos_c), self, pos)
end

function TextEditor_GetLineHeight(self)
    ccall((:TextEditor_GetLineHeight, libcimCTE), Cfloat, (Ptr{TextEditor},), self)
end

function TextEditor_GetGlyphWidth(self)
    ccall((:TextEditor_GetGlyphWidth, libcimCTE), Cfloat, (Ptr{TextEditor},), self)
end

function TextEditor_DocPos2VisPos(self, pos)
    ccall((:TextEditor_DocPos2VisPos, libcimCTE), VisPos_c, (Ptr{TextEditor}, DocPos_c), self, pos)
end

function TextEditor_VisPos2DocPos(self, pos)
    ccall((:TextEditor_VisPos2DocPos, libcimCTE), DocPos_c, (Ptr{TextEditor}, VisPos_c), self, pos)
end

function TextEditor_DocPos2ScreenPos(self, pos)
    ccall((:TextEditor_DocPos2ScreenPos, libcimCTE), ImVec2_c, (Ptr{TextEditor}, DocPos_c), self, pos)
end

function TextEditor_IsDocPosVisible(self, pos)
    ccall((:TextEditor_IsDocPosVisible, libcimCTE), Bool, (Ptr{TextEditor}, DocPos_c), self, pos)
end

function TextEditor_IsVisPosOverGlyph(self, pos)
    ccall((:TextEditor_IsVisPosOverGlyph, libcimCTE), Bool, (Ptr{TextEditor}, VisPos_c), self, pos)
end

function TextEditor_FindWordStart(self, pos, wordOnly)
    ccall((:TextEditor_FindWordStart, libcimCTE), DocPos_c, (Ptr{TextEditor}, DocPos_c, Bool), self, pos, wordOnly)
end

function TextEditor_FindWordEnd(self, pos, wordOnly)
    ccall((:TextEditor_FindWordEnd, libcimCTE), DocPos_c, (Ptr{TextEditor}, DocPos_c, Bool), self, pos, wordOnly)
end

function TextEditor_SelectFirstOccurrenceOf(self, text, caseSensitive, wholeWord)
    ccall((:TextEditor_SelectFirstOccurrenceOf, libcimCTE), Cvoid, (Ptr{TextEditor}, Ptr{Cchar}, Bool, Bool), self, text, caseSensitive, wholeWord)
end

function TextEditor_SelectNextOccurrenceOf(self, text, caseSensitive, wholeWord)
    ccall((:TextEditor_SelectNextOccurrenceOf, libcimCTE), Cvoid, (Ptr{TextEditor}, Ptr{Cchar}, Bool, Bool), self, text, caseSensitive, wholeWord)
end

function TextEditor_SelectAllOccurrencesOf(self, text, caseSensitive, wholeWord)
    ccall((:TextEditor_SelectAllOccurrencesOf, libcimCTE), Cvoid, (Ptr{TextEditor}, Ptr{Cchar}, Bool, Bool), self, text, caseSensitive, wholeWord)
end

function TextEditor_ReplaceTextInCurrentCursor(self, text)
    ccall((:TextEditor_ReplaceTextInCurrentCursor, libcimCTE), Cvoid, (Ptr{TextEditor}, Ptr{Cchar}), self, text)
end

function TextEditor_ReplaceTextInAllCursors(self, text)
    ccall((:TextEditor_ReplaceTextInAllCursors, libcimCTE), Cvoid, (Ptr{TextEditor}, Ptr{Cchar}), self, text)
end

function TextEditor_OpenFindReplaceWindow(self)
    ccall((:TextEditor_OpenFindReplaceWindow, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function TextEditor_CloseFindReplaceWindow(self)
    ccall((:TextEditor_CloseFindReplaceWindow, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function TextEditor_HasFindString(self)
    ccall((:TextEditor_HasFindString, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_FindNext(self)
    ccall((:TextEditor_FindNext, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function TextEditor_FindAll(self)
    ccall((:TextEditor_FindAll, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function TextEditor_SetFindButtonLabel(self, label)
    ccall((:TextEditor_SetFindButtonLabel, libcimCTE), Cvoid, (Ptr{TextEditor}, Ptr{Cchar}), self, label)
end

function TextEditor_SetFindAllButtonLabel(self, label)
    ccall((:TextEditor_SetFindAllButtonLabel, libcimCTE), Cvoid, (Ptr{TextEditor}, Ptr{Cchar}), self, label)
end

function TextEditor_SetReplaceButtonLabel(self, label)
    ccall((:TextEditor_SetReplaceButtonLabel, libcimCTE), Cvoid, (Ptr{TextEditor}, Ptr{Cchar}), self, label)
end

function TextEditor_SetReplaceAllButtonLabel(self, label)
    ccall((:TextEditor_SetReplaceAllButtonLabel, libcimCTE), Cvoid, (Ptr{TextEditor}, Ptr{Cchar}), self, label)
end

function TextEditor_AddMarker(self, line, lineNumberColor, textColor, lineNumberTooltip, textTooltip)
    ccall((:TextEditor_AddMarker, libcimCTE), Cvoid, (Ptr{TextEditor}, Csize_t, ImU32, ImU32, Ptr{Cchar}, Ptr{Cchar}), self, line, lineNumberColor, textColor, lineNumberTooltip, textTooltip)
end

function TextEditor_ClearMarkers(self)
    ccall((:TextEditor_ClearMarkers, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function TextEditor_HasMarkers(self)
    ccall((:TextEditor_HasMarkers, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_AddSquiggle(self, start, _end, type, color, tooltip, style)
    ccall((:TextEditor_AddSquiggle, libcimCTE), Cvoid, (Ptr{TextEditor}, DocPos_c, DocPos_c, Csize_t, ImU32, Ptr{Cchar}, SquiggleStyle), self, start, _end, type, color, tooltip, style)
end

function TextEditor_ClearSquiggles_DocPos(self, start, _end)
    ccall((:TextEditor_ClearSquiggles_DocPos, libcimCTE), Cvoid, (Ptr{TextEditor}, DocPos_c, DocPos_c), self, start, _end)
end

function TextEditor_ClearSquiggles_size_t(self, type)
    ccall((:TextEditor_ClearSquiggles_size_t, libcimCTE), Cvoid, (Ptr{TextEditor}, Csize_t), self, type)
end

function TextEditor_ClearSquiggles_Nil(self)
    ccall((:TextEditor_ClearSquiggles_Nil, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function TextEditor_HasSquiggles(self)
    ccall((:TextEditor_HasSquiggles, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_SetChangeCallback(self, cb, delay)
    ccall((:TextEditor_SetChangeCallback, libcimCTE), Cvoid, (Ptr{TextEditor}, Ptr{Cvoid}, Cint), self, cb, delay)
end

function TextEditor_ClearChangeCallback(self)
    ccall((:TextEditor_ClearChangeCallback, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function TextEditor_HasChangeCallback(self)
    ccall((:TextEditor_HasChangeCallback, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_ClearTransactionCallback(self)
    ccall((:TextEditor_ClearTransactionCallback, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function TextEditor_HasTransactionCallback(self)
    ccall((:TextEditor_HasTransactionCallback, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_SetInsertor(self, cb)
    ccall((:TextEditor_SetInsertor, libcimCTE), Cvoid, (Ptr{TextEditor}, Ptr{Cvoid}), self, cb)
end

function TextEditor_ClearInsertor(self)
    ccall((:TextEditor_ClearInsertor, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function TextEditor_HasInsertor(self)
    ccall((:TextEditor_HasInsertor, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_SetDeletor(self, cb)
    ccall((:TextEditor_SetDeletor, libcimCTE), Cvoid, (Ptr{TextEditor}, Ptr{Cvoid}), self, cb)
end

function TextEditor_ClearDeletor(self)
    ccall((:TextEditor_ClearDeletor, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function TextEditor_HasDeletor(self)
    ccall((:TextEditor_HasDeletor, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_SetUserData(self, line, data)
    ccall((:TextEditor_SetUserData, libcimCTE), Cvoid, (Ptr{TextEditor}, Csize_t, Ptr{Cvoid}), self, line, data)
end

function TextEditor_GetUserData(self, line)
    ccall((:TextEditor_GetUserData, libcimCTE), Ptr{Cvoid}, (Ptr{TextEditor}, Csize_t), self, line)
end

function TextEditor_IterateUserData(self, cb)
    ccall((:TextEditor_IterateUserData, libcimCTE), Cvoid, (Ptr{TextEditor}, Ptr{Cvoid}), self, cb)
end

function TextEditor_SetLineDecorator(self, width, cb)
    ccall((:TextEditor_SetLineDecorator, libcimCTE), Cvoid, (Ptr{TextEditor}, Csize_t, Ptr{Cvoid}), self, width, cb)
end

function TextEditor_ClearLineDecorator(self)
    ccall((:TextEditor_ClearLineDecorator, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function TextEditor_HasLineDecorator(self)
    ccall((:TextEditor_HasLineDecorator, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_SetCustomCaretRenderer(self, cb)
    ccall((:TextEditor_SetCustomCaretRenderer, libcimCTE), Cvoid, (Ptr{TextEditor}, Ptr{Cvoid}), self, cb)
end

function TextEditor_ClearCustomCaretRenderer(self)
    ccall((:TextEditor_ClearCustomCaretRenderer, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function TextEditor_HasCustomCaretRenderer(self)
    ccall((:TextEditor_HasCustomCaretRenderer, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_SetCustomLineNumberRenderer(self, cb)
    ccall((:TextEditor_SetCustomLineNumberRenderer, libcimCTE), Cvoid, (Ptr{TextEditor}, Ptr{Cvoid}), self, cb)
end

function TextEditor_ClearCustomLineNumberRenderer(self)
    ccall((:TextEditor_ClearCustomLineNumberRenderer, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function TextEditor_HasCustomLineNumberRenderer(self)
    ccall((:TextEditor_HasCustomLineNumberRenderer, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_SetLineNumberContextMenuCallback(self, cb)
    ccall((:TextEditor_SetLineNumberContextMenuCallback, libcimCTE), Cvoid, (Ptr{TextEditor}, Ptr{Cvoid}), self, cb)
end

function TextEditor_ClearLineNumberContextMenuCallback(self)
    ccall((:TextEditor_ClearLineNumberContextMenuCallback, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function TextEditor_HasLineNumberContextMenuCallback(self)
    ccall((:TextEditor_HasLineNumberContextMenuCallback, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_SetTextContextMenuCallback(self, cb)
    ccall((:TextEditor_SetTextContextMenuCallback, libcimCTE), Cvoid, (Ptr{TextEditor}, Ptr{Cvoid}), self, cb)
end

function TextEditor_ClearTextContextMenuCallback(self)
    ccall((:TextEditor_ClearTextContextMenuCallback, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function TextEditor_HasTextContextMenuCallback(self)
    ccall((:TextEditor_HasTextContextMenuCallback, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_SetTextHoverCallback(self, cb)
    ccall((:TextEditor_SetTextHoverCallback, libcimCTE), Cvoid, (Ptr{TextEditor}, Ptr{Cvoid}), self, cb)
end

function TextEditor_ClearTextHoverCallback(self)
    ccall((:TextEditor_ClearTextHoverCallback, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function TextEditor_HasTextHoverCallback(self)
    ccall((:TextEditor_HasTextHoverCallback, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_FoldAroundLine(self, line)
    ccall((:TextEditor_FoldAroundLine, libcimCTE), Cvoid, (Ptr{TextEditor}, Csize_t), self, line)
end

function TextEditor_UnfoldAroundLine(self, line)
    ccall((:TextEditor_UnfoldAroundLine, libcimCTE), Cvoid, (Ptr{TextEditor}, Csize_t), self, line)
end

function TextEditor_ToggleAtLine(self, line)
    ccall((:TextEditor_ToggleAtLine, libcimCTE), Cvoid, (Ptr{TextEditor}, Csize_t), self, line)
end

function TextEditor_UnfoldAll(self)
    ccall((:TextEditor_UnfoldAll, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function TextEditor_IsLineFoldable(self, line)
    ccall((:TextEditor_IsLineFoldable, libcimCTE), Bool, (Ptr{TextEditor}, Csize_t), self, line)
end

function TextEditor_IsLineFolded(self, line)
    ccall((:TextEditor_IsLineFolded, libcimCTE), Bool, (Ptr{TextEditor}, Csize_t), self, line)
end

function TextEditor_IsLineVisible(self, line)
    ccall((:TextEditor_IsLineVisible, libcimCTE), Bool, (Ptr{TextEditor}, Csize_t), self, line)
end

function TextEditor_IsLineHidden(self, line)
    ccall((:TextEditor_IsLineHidden, libcimCTE), Bool, (Ptr{TextEditor}, Csize_t), self, line)
end

function TextEditor_IndentLines(self)
    ccall((:TextEditor_IndentLines, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function TextEditor_DeindentLines(self)
    ccall((:TextEditor_DeindentLines, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function TextEditor_MoveUpLines(self)
    ccall((:TextEditor_MoveUpLines, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function TextEditor_MoveDownLines(self)
    ccall((:TextEditor_MoveDownLines, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function TextEditor_ToggleComments(self)
    ccall((:TextEditor_ToggleComments, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function TextEditor_FilterSelections(self, cb)
    ccall((:TextEditor_FilterSelections, libcimCTE), Cvoid, (Ptr{TextEditor}, Ptr{Cvoid}), self, cb)
end

function TextEditor_SelectionToLowerCase(self)
    ccall((:TextEditor_SelectionToLowerCase, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function TextEditor_SelectionToUpperCase(self)
    ccall((:TextEditor_SelectionToUpperCase, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function TextEditor_StripTrailingWhitespaces(self)
    ccall((:TextEditor_StripTrailingWhitespaces, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function TextEditor_FilterLines(self, cb)
    ccall((:TextEditor_FilterLines, libcimCTE), Cvoid, (Ptr{TextEditor}, Ptr{Cvoid}), self, cb)
end

function TextEditor_TabsToSpaces(self)
    ccall((:TextEditor_TabsToSpaces, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function TextEditor_SpacesToTabs(self)
    ccall((:TextEditor_SpacesToTabs, libcimCTE), Cvoid, (Ptr{TextEditor},), self)
end

function Palette_get(self, color)
    ccall((:Palette_get, libcimCTE), ImU32, (Ptr{Palette}, Color), self, color)
end

function TextEditor_SetPalette(self, newPalette)
    ccall((:TextEditor_SetPalette, libcimCTE), Cvoid, (Ptr{TextEditor}, Ptr{Palette}), self, newPalette)
end

function TextEditor_GetPalette(self)
    ccall((:TextEditor_GetPalette, libcimCTE), Ptr{Palette}, (Ptr{TextEditor},), self)
end

function TextEditor_SetDefaultPalette(aValue)
    ccall((:TextEditor_SetDefaultPalette, libcimCTE), Cvoid, (Ptr{Palette},), aValue)
end

function TextEditor_GetDefaultPalette()
    ccall((:TextEditor_GetDefaultPalette, libcimCTE), Ptr{Palette}, ())
end

function TextEditor_GetDarkPalette()
    ccall((:TextEditor_GetDarkPalette, libcimCTE), Ptr{Palette}, ())
end

function TextEditor_GetLightPalette()
    ccall((:TextEditor_GetLightPalette, libcimCTE), Ptr{Palette}, ())
end

function Glyph_Glyph_Nil()
    ccall((:Glyph_Glyph_Nil, libcimCTE), Ptr{Glyph}, ())
end

function Glyph_destroy(self)
    ccall((:Glyph_destroy, libcimCTE), Cvoid, (Ptr{Glyph},), self)
end

function Glyph_Glyph_Wchar(cp)
    ccall((:Glyph_Glyph_Wchar, libcimCTE), Ptr{Glyph}, (ImWchar,), cp)
end

function Glyph_Glyph_WcharColor(cp, col)
    ccall((:Glyph_Glyph_WcharColor, libcimCTE), Ptr{Glyph}, (ImWchar, Color), cp, col)
end

function Iterator_Iterator_Nil()
    ccall((:Iterator_Iterator_Nil, libcimCTE), Ptr{Iterator}, ())
end

function Iterator_destroy(self)
    ccall((:Iterator_destroy, libcimCTE), Cvoid, (Ptr{Iterator},), self)
end

function Iterator_Iterator_GlyphPtr(glyph)
    ccall((:Iterator_Iterator_GlyphPtr, libcimCTE), Ptr{Iterator}, (Ptr{Glyph},), glyph)
end

function Iterator_Iterator_GlyphPtrGlyphPtr(glyph, start)
    ccall((:Iterator_Iterator_GlyphPtrGlyphPtr, libcimCTE), Ptr{Iterator}, (Ptr{Glyph}, Ptr{Glyph}), glyph, start)
end

function Iterator_hasPrevious(self)
    ccall((:Iterator_hasPrevious, libcimCTE), Bool, (Ptr{Iterator},), self)
end

function Iterator_previous(self)
    ccall((:Iterator_previous, libcimCTE), ImWchar, (Ptr{Iterator},), self)
end

function TextEditor_SetLanguage(self, language)
    ccall((:TextEditor_SetLanguage, libcimCTE), Cvoid, (Ptr{TextEditor}, Ptr{Language}), self, language)
end

function TextEditor_GetLanguage(self)
    ccall((:TextEditor_GetLanguage, libcimCTE), Ptr{Language}, (Ptr{TextEditor},), self)
end

function TextEditor_HasLanguage(self)
    ccall((:TextEditor_HasLanguage, libcimCTE), Bool, (Ptr{TextEditor},), self)
end

function TextEditor_GetLanguageName(self)
    ccall((:TextEditor_GetLanguageName, libcimCTE), Ptr{Cchar}, (Ptr{TextEditor},), self)
end

function TextEditor_SetLanguageChangeCallback(self, cb)
    ccall((:TextEditor_SetLanguageChangeCallback, libcimCTE), Cvoid, (Ptr{TextEditor}, Ptr{Cvoid}), self, cb)
end

function TextEditor_LookupLanguage(name)
    ccall((:TextEditor_LookupLanguage, libcimCTE), Ptr{Language}, (Ptr{Cchar},), name)
end

function TextEditor_LookupLanguageByExtension(extension)
    ccall((:TextEditor_LookupLanguageByExtension, libcimCTE), Ptr{Language}, (Ptr{Cchar},), extension)
end

function TextEditor_IterateIdentifiers(self, cb)
    ccall((:TextEditor_IterateIdentifiers, libcimCTE), Cvoid, (Ptr{TextEditor}, Ptr{Cvoid}), self, cb)
end

function TextEditor_SetAutoCompleteConfig(self, autoCompleteConfig)
    ccall((:TextEditor_SetAutoCompleteConfig, libcimCTE), Cvoid, (Ptr{TextEditor}, Ptr{AutoCompleteConfig}), self, autoCompleteConfig)
end

function CodePoint_write(i, codepoint)
    ccall((:CodePoint_write, libcimCTE), Csize_t, (Ptr{Cchar}, ImWchar), i, codepoint)
end

function CodePoint_isLetter(codepoint)
    ccall((:CodePoint_isLetter, libcimCTE), Bool, (ImWchar,), codepoint)
end

function CodePoint_isNumber(codepoint)
    ccall((:CodePoint_isNumber, libcimCTE), Bool, (ImWchar,), codepoint)
end

function CodePoint_isWord(codepoint)
    ccall((:CodePoint_isWord, libcimCTE), Bool, (ImWchar,), codepoint)
end

function CodePoint_isWhiteSpace(codepoint)
    ccall((:CodePoint_isWhiteSpace, libcimCTE), Bool, (ImWchar,), codepoint)
end

function CodePoint_isXidStart(codepoint)
    ccall((:CodePoint_isXidStart, libcimCTE), Bool, (ImWchar,), codepoint)
end

function CodePoint_isXidContinue(codepoint)
    ccall((:CodePoint_isXidContinue, libcimCTE), Bool, (ImWchar,), codepoint)
end

function CodePoint_isLower(codepoint)
    ccall((:CodePoint_isLower, libcimCTE), Bool, (ImWchar,), codepoint)
end

function CodePoint_isUpper(codepoint)
    ccall((:CodePoint_isUpper, libcimCTE), Bool, (ImWchar,), codepoint)
end

function CodePoint_isEastAsian(codepoint)
    ccall((:CodePoint_isEastAsian, libcimCTE), Bool, (ImWchar,), codepoint)
end

function CodePoint_getGlyphWidth(codepoint)
    ccall((:CodePoint_getGlyphWidth, libcimCTE), Csize_t, (ImWchar,), codepoint)
end

function CodePoint_toUpper(codepoint)
    ccall((:CodePoint_toUpper, libcimCTE), ImWchar, (ImWchar,), codepoint)
end

function CodePoint_toLower(codepoint)
    ccall((:CodePoint_toLower, libcimCTE), ImWchar, (ImWchar,), codepoint)
end

function CodePoint_isPairOpener(ch)
    ccall((:CodePoint_isPairOpener, libcimCTE), Bool, (ImWchar,), ch)
end

function CodePoint_isPairCloser(ch)
    ccall((:CodePoint_isPairCloser, libcimCTE), Bool, (ImWchar,), ch)
end

function CodePoint_toPairCloser(ch)
    ccall((:CodePoint_toPairCloser, libcimCTE), ImWchar, (ImWchar,), ch)
end

function CodePoint_toPairOpener(ch)
    ccall((:CodePoint_toPairOpener, libcimCTE), ImWchar, (ImWchar,), ch)
end

function CodePoint_isMatchingPair(open, close)
    ccall((:CodePoint_isMatchingPair, libcimCTE), Bool, (ImWchar, ImWchar), open, close)
end

function CodePoint_isBracketOpener(ch)
    ccall((:CodePoint_isBracketOpener, libcimCTE), Bool, (ImWchar,), ch)
end

function CodePoint_isBracketCloser(ch)
    ccall((:CodePoint_isBracketCloser, libcimCTE), Bool, (ImWchar,), ch)
end

function CodePoint_isMatchingBrackets(open, close)
    ccall((:CodePoint_isMatchingBrackets, libcimCTE), Bool, (ImWchar, ImWchar), open, close)
end

function TextEditor_SetLineBreakConfig(self, newConfig)
    ccall((:TextEditor_SetLineBreakConfig, libcimCTE), Cvoid, (Ptr{TextEditor}, Ptr{LineBreakConfig}), self, newConfig)
end

function TextEditor_SetImGuiContext(ctx)
    ccall((:TextEditor_SetImGuiContext, libcimCTE), Cvoid, (Ptr{ImGuiContext},), ctx)
end

function TextDiff_TextDiff()
    ccall((:TextDiff_TextDiff, libcimCTE), Ptr{TextDiff}, ())
end

function TextDiff_destroy(self)
    ccall((:TextDiff_destroy, libcimCTE), Cvoid, (Ptr{TextDiff},), self)
end

function TextDiff_SetSideBySideMode(self, flag)
    ccall((:TextDiff_SetSideBySideMode, libcimCTE), Cvoid, (Ptr{TextDiff}, Bool), self, flag)
end

function TextDiff_GetSideBySideMode(self)
    ccall((:TextDiff_GetSideBySideMode, libcimCTE), Bool, (Ptr{TextDiff},), self)
end

function TextDiff_SetTabSize(self, value)
    ccall((:TextDiff_SetTabSize, libcimCTE), Cvoid, (Ptr{TextDiff}, Csize_t), self, value)
end

function TextDiff_GetTabSize(self)
    ccall((:TextDiff_GetTabSize, libcimCTE), Csize_t, (Ptr{TextDiff},), self)
end

function TextDiff_SetLineSpacing(self, value)
    ccall((:TextDiff_SetLineSpacing, libcimCTE), Cvoid, (Ptr{TextDiff}, Cfloat), self, value)
end

function TextDiff_GetLineSpacing(self)
    ccall((:TextDiff_GetLineSpacing, libcimCTE), Cfloat, (Ptr{TextDiff},), self)
end

function TextDiff_SetWordWrapEnabled(self, value)
    ccall((:TextDiff_SetWordWrapEnabled, libcimCTE), Cvoid, (Ptr{TextDiff}, Bool), self, value)
end

function TextDiff_IsWordWrapEnabled(self)
    ccall((:TextDiff_IsWordWrapEnabled, libcimCTE), Bool, (Ptr{TextDiff},), self)
end

function TextDiff_SetShowWhitespacesEnabled(self, value)
    ccall((:TextDiff_SetShowWhitespacesEnabled, libcimCTE), Cvoid, (Ptr{TextDiff}, Bool), self, value)
end

function TextDiff_IsShowWhitespacesEnabled(self)
    ccall((:TextDiff_IsShowWhitespacesEnabled, libcimCTE), Bool, (Ptr{TextDiff},), self)
end

function TextDiff_SetShowSpacesEnabled(self, value)
    ccall((:TextDiff_SetShowSpacesEnabled, libcimCTE), Cvoid, (Ptr{TextDiff}, Bool), self, value)
end

function TextDiff_IsShowSpacesEnabled(self)
    ccall((:TextDiff_IsShowSpacesEnabled, libcimCTE), Bool, (Ptr{TextDiff},), self)
end

function TextDiff_SetShowTabsEnabled(self, value)
    ccall((:TextDiff_SetShowTabsEnabled, libcimCTE), Cvoid, (Ptr{TextDiff}, Bool), self, value)
end

function TextDiff_IsShowTabsEnabled(self)
    ccall((:TextDiff_IsShowTabsEnabled, libcimCTE), Bool, (Ptr{TextDiff},), self)
end

function TextDiff_SetShowScrollbarMiniMapEnabled(self, value)
    ccall((:TextDiff_SetShowScrollbarMiniMapEnabled, libcimCTE), Cvoid, (Ptr{TextDiff}, Bool), self, value)
end

function TextDiff_IsShowScrollbarMiniMapEnabled(self)
    ccall((:TextDiff_IsShowScrollbarMiniMapEnabled, libcimCTE), Bool, (Ptr{TextDiff},), self)
end

function TextDiff_SetLanguage(self, language)
    ccall((:TextDiff_SetLanguage, libcimCTE), Cvoid, (Ptr{TextDiff}, Ptr{Language}), self, language)
end

function TextDiff_GetLanguage(self)
    ccall((:TextDiff_GetLanguage, libcimCTE), Ptr{Language}, (Ptr{TextDiff},), self)
end

function TextDiff_SetColors(self, ac, dc)
    ccall((:TextDiff_SetColors, libcimCTE), Cvoid, (Ptr{TextDiff}, ImU32, ImU32), self, ac, dc)
end

function TextDiff_SetPalette(self, newPalette)
    ccall((:TextDiff_SetPalette, libcimCTE), Cvoid, (Ptr{TextDiff}, Ptr{Palette}), self, newPalette)
end

function TextDiff_GetPalette(self)
    ccall((:TextDiff_GetPalette, libcimCTE), Ptr{Palette}, (Ptr{TextDiff},), self)
end

function TextDiff_SetFocus(self)
    ccall((:TextDiff_SetFocus, libcimCTE), Cvoid, (Ptr{TextDiff},), self)
end

function TextDiff_SetText(self, left, right)
    ccall((:TextDiff_SetText, libcimCTE), Cvoid, (Ptr{TextDiff}, Ptr{Cchar}, Ptr{Cchar}), self, left, right)
end

function TextDiff_Render(self, title, size, childFlags, windowFlags)
    ccall((:TextDiff_Render, libcimCTE), Cvoid, (Ptr{TextDiff}, Ptr{Cchar}, ImVec2_c, ImGuiChildFlags, ImGuiWindowFlags), self, title, size, childFlags, windowFlags)
end

function TrieAutoComplete_TrieAutoComplete()
    ccall((:TrieAutoComplete_TrieAutoComplete, libcimCTE), Ptr{TrieAutoComplete}, ())
end

function TrieAutoComplete_destroy(self)
    ccall((:TrieAutoComplete_destroy, libcimCTE), Cvoid, (Ptr{TrieAutoComplete},), self)
end

function TrieAutoComplete_Connect(self, editor)
    ccall((:TrieAutoComplete_Connect, libcimCTE), Cvoid, (Ptr{TrieAutoComplete}, Ptr{TextEditor}), self, editor)
end

function TrieAutoComplete_Disconnect(self)
    ccall((:TrieAutoComplete_Disconnect, libcimCTE), Cvoid, (Ptr{TrieAutoComplete},), self)
end

function TrieAutoComplete_IsConnected(self)
    ccall((:TrieAutoComplete_IsConnected, libcimCTE), Bool, (Ptr{TrieAutoComplete},), self)
end

# no prototype is found for this function at cimCTE.h:511:21, please use with caution
function Palette_Palette()
    ccall((:Palette_Palette, libcimCTE), Ptr{Palette}, ())
end

function Palette_destroy(arg1)
    ccall((:Palette_destroy, libcimCTE), Cvoid, (Ptr{Palette},), arg1)
end

function Palette_set(arg1, arg2, arg3)
    ccall((:Palette_set, libcimCTE), Cvoid, (Ptr{Palette}, ImU32, Cint), arg1, arg2, arg3)
end

function Palette_const_get(arg1, arg2)
    ccall((:Palette_const_get, libcimCTE), ImU32, (Ptr{Palette}, Color), arg1, arg2)
end

function TextEditor_GetText_alloc(self)
    ccall((:TextEditor_GetText_alloc, libcimCTE), Ptr{Cchar}, (Ptr{TextEditor},), self)
end

function TextEditor_GetText_free(ptr)
    ccall((:TextEditor_GetText_free, libcimCTE), Cvoid, (Ptr{Cchar},), ptr)
end

function TextEditor_GetText_static(self)
    ccall((:TextEditor_GetText_static, libcimCTE), Ptr{Cchar}, (Ptr{TextEditor},), self)
end

# no prototype is found for this function at cimCTE.h:523:32, please use with caution
function AutoCompleteConfig_AutoCompleteConfig()
    ccall((:AutoCompleteConfig_AutoCompleteConfig, libcimCTE), Ptr{AutoCompleteConfig}, ())
end

function AutoCompleteConfig_destroy(self)
    ccall((:AutoCompleteConfig_destroy, libcimCTE), Cvoid, (Ptr{AutoCompleteConfig},), self)
end

function AutoCompleteConfig_SetTriggerOnTyping(self, value)
    ccall((:AutoCompleteConfig_SetTriggerOnTyping, libcimCTE), Cvoid, (Ptr{AutoCompleteConfig}, Bool), self, value)
end

function AutoCompleteConfig_SetTriggerOnShortcut(self, value)
    ccall((:AutoCompleteConfig_SetTriggerOnShortcut, libcimCTE), Cvoid, (Ptr{AutoCompleteConfig}, Bool), self, value)
end

function AutoCompleteConfig_SetTriggerInComments(self, value)
    ccall((:AutoCompleteConfig_SetTriggerInComments, libcimCTE), Cvoid, (Ptr{AutoCompleteConfig}, Bool), self, value)
end

function AutoCompleteConfig_SetTriggerInStrings(self, value)
    ccall((:AutoCompleteConfig_SetTriggerInStrings, libcimCTE), Cvoid, (Ptr{AutoCompleteConfig}, Bool), self, value)
end

function AutoCompleteConfig_SetTriggerCharacters(self, characters)
    ccall((:AutoCompleteConfig_SetTriggerCharacters, libcimCTE), Cvoid, (Ptr{AutoCompleteConfig}, Ptr{Cchar}), self, characters)
end

function AutoCompleteConfig_SetWordCharacters(self, characters)
    ccall((:AutoCompleteConfig_SetWordCharacters, libcimCTE), Cvoid, (Ptr{AutoCompleteConfig}, Ptr{Cchar}), self, characters)
end

function AutoCompleteConfig_SetTriggerShortcut(self, shortcut)
    ccall((:AutoCompleteConfig_SetTriggerShortcut, libcimCTE), Cvoid, (Ptr{AutoCompleteConfig}, ImGuiKeyChord), self, shortcut)
end

function AutoCompleteConfig_SetAutoInsertSingleSuggestions(self, value)
    ccall((:AutoCompleteConfig_SetAutoInsertSingleSuggestions, libcimCTE), Cvoid, (Ptr{AutoCompleteConfig}, Bool), self, value)
end

function AutoCompleteConfig_SetTriggerDelay(self, milliseconds)
    ccall((:AutoCompleteConfig_SetTriggerDelay, libcimCTE), Cvoid, (Ptr{AutoCompleteConfig}, Cint), self, milliseconds)
end

function AutoCompleteConfig_SetNoSuggestionsLabel(self, label)
    ccall((:AutoCompleteConfig_SetNoSuggestionsLabel, libcimCTE), Cvoid, (Ptr{AutoCompleteConfig}, Ptr{Cchar}), self, label)
end

function AutoCompleteConfig_SetSuggestionWidth(self, width)
    ccall((:AutoCompleteConfig_SetSuggestionWidth, libcimCTE), Cvoid, (Ptr{AutoCompleteConfig}, Csize_t), self, width)
end

function AutoCompleteConfig_SetCallback(self, cb)
    ccall((:AutoCompleteConfig_SetCallback, libcimCTE), Cvoid, (Ptr{AutoCompleteConfig}, Ptr{Cvoid}), self, cb)
end

function AutoCompleteConfig_SetUserData(self, userData)
    ccall((:AutoCompleteConfig_SetUserData, libcimCTE), Cvoid, (Ptr{AutoCompleteConfig}, Ptr{Cvoid}), self, userData)
end

function AutoCompleteState_GetSearchTerm(self)
    ccall((:AutoCompleteState_GetSearchTerm, libcimCTE), Ptr{Cchar}, (Ptr{AutoCompleteState},), self)
end

function AutoCompleteState_GetSearchTermStart(self)
    ccall((:AutoCompleteState_GetSearchTermStart, libcimCTE), DocPos_c, (Ptr{AutoCompleteState},), self)
end

function AutoCompleteState_GetSearchTermEnd(self)
    ccall((:AutoCompleteState_GetSearchTermEnd, libcimCTE), DocPos_c, (Ptr{AutoCompleteState},), self)
end

function AutoCompleteState_GetReplacementStart(self)
    ccall((:AutoCompleteState_GetReplacementStart, libcimCTE), DocPos_c, (Ptr{AutoCompleteState},), self)
end

function AutoCompleteState_SetReplacementStart(self, pos)
    ccall((:AutoCompleteState_SetReplacementStart, libcimCTE), Cvoid, (Ptr{AutoCompleteState}, DocPos_c), self, pos)
end

function AutoCompleteState_GetReplacementEnd(self)
    ccall((:AutoCompleteState_GetReplacementEnd, libcimCTE), DocPos_c, (Ptr{AutoCompleteState},), self)
end

function AutoCompleteState_SetReplacementEnd(self, pos)
    ccall((:AutoCompleteState_SetReplacementEnd, libcimCTE), Cvoid, (Ptr{AutoCompleteState}, DocPos_c), self, pos)
end

function AutoCompleteState_InIdentifier(self)
    ccall((:AutoCompleteState_InIdentifier, libcimCTE), Bool, (Ptr{AutoCompleteState},), self)
end

function AutoCompleteState_InNumber(self)
    ccall((:AutoCompleteState_InNumber, libcimCTE), Bool, (Ptr{AutoCompleteState},), self)
end

function AutoCompleteState_InComment(self)
    ccall((:AutoCompleteState_InComment, libcimCTE), Bool, (Ptr{AutoCompleteState},), self)
end

function AutoCompleteState_InString(self)
    ccall((:AutoCompleteState_InString, libcimCTE), Bool, (Ptr{AutoCompleteState},), self)
end

function AutoCompleteState_GetLanguage(self)
    ccall((:AutoCompleteState_GetLanguage, libcimCTE), Ptr{Language}, (Ptr{AutoCompleteState},), self)
end

function AutoCompleteState_GetUserData(self)
    ccall((:AutoCompleteState_GetUserData, libcimCTE), Ptr{Cvoid}, (Ptr{AutoCompleteState},), self)
end

function AutoCompleteState_ClearSuggestions(self)
    ccall((:AutoCompleteState_ClearSuggestions, libcimCTE), Cvoid, (Ptr{AutoCompleteState},), self)
end

function AutoCompleteState_AddSuggestion(self, suggestion, label)
    ccall((:AutoCompleteState_AddSuggestion, libcimCTE), Cvoid, (Ptr{AutoCompleteState}, Ptr{Cchar}, Ptr{Cchar}), self, suggestion, label)
end

function AutoCompleteState_GetSuggestionCount(self)
    ccall((:AutoCompleteState_GetSuggestionCount, libcimCTE), Csize_t, (Ptr{AutoCompleteState},), self)
end

function AutoCompleteState_GetSuggestion(self, index)
    ccall((:AutoCompleteState_GetSuggestion, libcimCTE), Ptr{Cchar}, (Ptr{AutoCompleteState}, Csize_t), self, index)
end

function AutoCompleteState_GetLabel(self, index)
    ccall((:AutoCompleteState_GetLabel, libcimCTE), Ptr{Cchar}, (Ptr{AutoCompleteState}, Csize_t), self, index)
end

function AutoCompleteState_SetSuggestionsPromise(self, value)
    ccall((:AutoCompleteState_SetSuggestionsPromise, libcimCTE), Cvoid, (Ptr{AutoCompleteState}, Bool), self, value)
end

function TextEditor_SetAutoCompleteSuggestions_array(self, suggestions, labels, count)
    ccall((:TextEditor_SetAutoCompleteSuggestions_array, libcimCTE), Cvoid, (Ptr{TextEditor}, Ptr{Ptr{Cchar}}, Ptr{Ptr{Cchar}}, Csize_t), self, suggestions, labels, count)
end

function GetDejavu(deja)
    ccall((:GetDejavu, libcimCTE), Cint, (Ptr{Ptr{Cvoid}},), deja)
end

function Getnotosans(noto)
    ccall((:Getnotosans, libcimCTE), Cint, (Ptr{Ptr{Cvoid}},), noto)
end

# no prototype is found for this function at cimCTE.h:567:17, please use with caution
function SetDejavu()
    ccall((:SetDejavu, libcimCTE), Cvoid, ())
end

end # module
