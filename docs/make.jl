import Changelog
using JSON: JSON
using Documenter.Builder: DocumentPipeline
using Documenter: Remotes, HTML, makedocs, deploydocs, Selectors
using MarkdownAST: MarkdownAST
using ImGuiColorTextEdit: ImGuiColorTextEdit
using DocumenterInterLinks: InterLinks


# This is a helper Selector that behaves in a similar way to @autodocs, except
# that each block selects a single class/group of symbols and the symbols are
# inserted in the order they're defined upstream.
abstract type CTEDocs <: DocumentPipeline end

# Run before Documenter's own ExpandTemplates stage (which is at 2.0), otherwise
# our @ctedocs blocks won't be expanded into @docs blocks in time.
Selectors.order(::Type{CTEDocs}) = 1.9

function Selectors.runner(::Type{CTEDocs}, doc)
    metadata = JSON.parsefile(joinpath(@__DIR__, "wrapper_metadata.json"); dicttype=Dict{String, Any})
    documented_symbols = Set{String}()

    for page in values(doc.blueprint.pages)
        replace!(page.mdast) do node
            if !(node.element isa MarkdownAST.CodeBlock && node.element.info == "@ctedocs")
                return node
            end

            config = Dict{String, String}()
            for line in eachline(IOBuffer(node.element.code))
                parts = split(line, "=")
                config[strip(parts[1])] = strip(parts[2])
            end

            class_methods = if config["Class"] == "<remaining>"
                filter(kv -> kv.first ∉ documented_symbols, metadata)
            else
                filter(kv -> kv.second["class"] == config["Class"], metadata)
            end

            sorted_funcs = sort(collect(keys(class_methods)); by=k -> class_methods[k]["line"])
            union!(documented_symbols, sorted_funcs)

            x = join(sorted_funcs, "\n")

            MarkdownAST.Node(MarkdownAST.CodeBlock("@docs", x))
        end
    end
end

if isdefined(Main, :Revise)
    Revise.revise()
end

links = InterLinks(
    "CImGui" => "https://juliaimgui.github.io/ImGuiDocs.jl/cimgui/stable/"
)

# Build the changelog
Changelog.generate(
    Changelog.Documenter(),
    joinpath(@__DIR__, "src/_changelog.md"),
    joinpath(@__DIR__, "src/changelog.md"),
    repo="JuliaImGui/ImGuiColorTextEdit.jl"
)

makedocs(;
         repo = Remotes.GitHub("JuliaImGui", "ImGuiColorTextEdit.jl"),
         sitename = "ImGuiColorTextEdit",
         format = HTML(; prettyurls=get(ENV, "CI", "false") == "true",
                       size_threshold=2_000_000,
                       size_threshold_warn=2_000_000),
         pagesonly = true,
         warnonly = [:missing_docs],
         pages = [
             "index.md",
             "api.md",
             "changelog.md"
         ],
         modules = [ImGuiColorTextEdit],
         plugins = [links]
         )

deploydocs(; repo="github.com/JuliaImGui/ImGuiColorTextEdit.jl.git")
