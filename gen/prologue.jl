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
