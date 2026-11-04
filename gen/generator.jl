using JSON: JSON
using Clang: Clang
using Clang.Generators: ExprDAG, BUILDSTAGE_NO_PRINTING, BUILDSTAGE_PRINTING_ONLY,
    build!, create_context, get_default_args, load_options
using CImGuiPack_jll: CImGuiPack_jll
using cimCTE_jll: cimCTE_jll
using JuliaFormatter: format_file
using MacroTools: postwalk, prettify, splitdef


"""
This anonymous module contains the raw bindings from Clang.jl.
"""
bindings_module::Module = Module()

# Arguments that should be left untyped.
const args_to_ignore = Tuple{Symbol, Symbol}[]

# Default arguments that can't be translated to Julia as-is. CImGui.jl doesn't
# generate a zero-argument constructor for ImVec2, and cimCTE passes string
# arguments to C++ as std::string_view's so they can't be NULL.
const default_overrides = Dict("ImVec2()" => "ImVec2(0, 0)",
                               "std::string_view()" => "\"\"")

const function_ignorelist = (
    # Constructors/destructors of the wrapped types, they're handled by
    # write_wrapped_types().
    :TextEditor_TextEditor, :TextEditor_destroy,
    :TextDiff_TextDiff, :TextDiff_destroy,
    :Palette_Palette, :Palette_destroy,
    :AutoCompleteConfig_AutoCompleteConfig, :AutoCompleteConfig_destroy,

    # Constructors/destructors of the plain-data types. These allocate on the
    # heap in C++, whereas in Julia we can just use the struct constructors.
    :DocPos_DocPos_Nil, :DocPos_DocPos_size_t, :DocPos_destroy,
    :DocSelection_DocSelection_Nil, :DocSelection_DocSelection_DocPos, :DocSelection_destroy,
    :VisPos_VisPos_Nil, :VisPos_VisPos_size_t, :VisPos_destroy,
    :Glyph_Glyph_Nil, :Glyph_Glyph_Wchar, :Glyph_Glyph_WcharColor, :Glyph_destroy,
    :Iterator_Iterator_Nil, :Iterator_Iterator_GlyphPtr, :Iterator_Iterator_GlyphPtrGlyphPtr, :Iterator_destroy,

    # These are wrapped by hand as getindex()/setindex!() in
    # src/ImGuiColorTextEdit.jl.
    :Palette_get, :Palette_set, :Palette_const_get,

    # Wrapped by hand in src/ImGuiColorTextEdit.jl to take Julia vectors.
    :TextEditor_SetAutoCompleteSuggestions_array,

    # Alternative memory management schemes for GetText(), we always copy the
    # string into Julia immediately so they're not useful.
    :TextEditor_GetText_alloc, :TextEditor_GetText_free, :TextEditor_GetText_static,

    # Helpers to load the fonts that cimCTE embeds for its own examples.
    :GetDejavu, :SetDejavu, :Getnotosans,

    # This would be generated as `TrieAutoComplete()`, which overwrites the
    # default constructor of the opaque `lib.TrieAutoComplete` struct.
    :TrieAutoComplete_TrieAutoComplete
)

# The C++ objects that we wrap in a Julia struct holding their pointer (see
# write_wrapped_types()). Arguments of these types are annotated with the
# wrapper type, and pointers to them are returned as (non-owning) wrappers.
const wrapped_types = (:TextEditor, :TextDiff, :Palette, :AutoCompleteConfig)

# Descriptions for the docstrings of the wrapper types. Their constructors and
# destructors are always named `X_X()`/`X_destroy()`.
const wrapped_type_docs = Dict(
    :TextEditor => "A syntax-highlighting code editor widget, drawn with [`Render()`](@ref).",
    :TextDiff => "A widget that displays the difference between two texts, drawn with [`Render()`](@ref).",
    :Palette => "The colors used by a [`TextEditor`](@ref), indexable with a `Color` (e.g. `palette[Color_keyword]`).",
    :AutoCompleteConfig => "Autocomplete settings, applied to a [`TextEditor`](@ref) with [`SetAutoCompleteConfig()`](@ref). The editor copies them, so later changes need another `SetAutoCompleteConfig()`."
)

# The wrapped types shadow the raw Clang.jl types, so we don't generate
# top-level aliases for them.
const struct_ignorelist = wrapped_types

# `Language`'s static methods have very short names (C(), Cpp(), etc), so we
# prefix them with the struct name.
const prefixed_structs = ("Language",)

"""
Load cimCTE's function metadata. Keyed by `Symbol` (unlike the raw JSON object,
which is keyed by strings).
"""
function load_definitions()
    defs = Dict{Symbol, Any}()

    for (name, overloads) in JSON.parsefile(cimCTE_jll.cimCTE_definitions)
        overloads = [Dict{Symbol, Any}(Symbol(k) => v for (k, v) in x) for x in overloads]

        # The functions that cimCTE wraps by hand have the struct name in their
        # `funcname` (e.g. `AutoCompleteState_GetSearchTerm`), unlike the
        # generated ones.
        for x in overloads
            prefix = get(x, :stname, "") * "_"
            if prefix != "_" && startswith(get(x, :funcname, ""), prefix)
                x[:funcname] = chopprefix(x[:funcname], prefix)
            end

            # Destructors don't have a `funcname`, so we name them after their
            # C function (`X_destroy()`).
            if get(x, :destructor, false)
                x[:funcname] = "destroy"
            end
        end

        defs[Symbol(name)] = overloads
    end

    return defs
end

# Names that are wrapped by hand in src/ImGuiColorTextEdit.jl instead of being
# generated, but should still be public.
const manual_public_names = ("SetAutoCompleteSuggestions",)

const exports = Symbol[]

struct WrapperMethod
    name::Union{Expr, Symbol}
    internal::Bool
    docstring::String
    expr::Expr
    class::String
    line::Int
end

is_internal(metadata) = startswith(get(metadata, :funcname, ""), "_")

function create_docstring(func_name, overload)
    docstring = "\$(TYPEDSIGNATURES)"

    # The headers that cimCTE was generated from, relative to the root of the
    # upstream repository, at the revision of cimCTE's submodule.
    upstream_repo = "goossens/ImGuiColorTextEdit"
    upstream_rev = "7515d1c"
    upstream_headers = Dict("TextEditor" => "TextEditor.h",
                            "TextDiff" => "TextDiff.h",
                            "TrieAutoComplete" => "extras/TrieAutoComplete.h")

    if haskey(overload, :location)
        header, line = split(overload[:location], ':')
        path = upstream_headers[header]
        link = "https://github.com/$(upstream_repo)/blob/$(upstream_rev)/$(path)#L$(line)"

        docstring *= "\n\n[Upstream link]($link)."
    end

    if is_internal(overload)
        docstring *= """\n
                     !!! warning
                         This function is internal, it may change in the future."""
    end

    return docstring
end

"""
Qualify a type name from the raw bindings so that it can be used in the
generated wrappers. Everything lives in the `lib` submodule, including the ImGui
types that gen/prologue.jl imports from CImGui.jl.
"""
qualify_type(type::Symbol) = :(lib.$type)

"""
Qualify all the symbols in a default value that come from the bindings (e.g.
enum values from ImGui).
"""
function qualify_default(expr)
    postwalk(expr) do x
        if x isa Symbol && !isdefined(Base, x) && is_known_type(string(x))
            qualify_type(x)
        else
            x
        end
    end
end

"""
Check if a C type is a plain type name that exists in the raw bindings.
"""
function is_known_type(type_str)
    parsed_type = Meta.parse(type_str; raise=false)
    if !(parsed_type isa Symbol)
        return false
    end

    try
        # Note that we have to use getproperty() and catch an exception because
        # `bindings_module` is an anonymous module, for which propertynames()
        # doesn't work as usual.
        @invokelatest getproperty(bindings_module, parsed_type)
        true
    catch ex
        if ex isa UndefVarError
            false
        else
            rethrow()
        end
    end
end

"""
Convert a type from the raw bindings to a Julia type annotation.
"""
function bindings_to_jl_type(type_str)
    parsed_type = Meta.parse(type_str)

    # Figure out what other types should be allowed as arguments. Otherwise
    # users would have to be careful to only pass in e.g. Int32's for ImGuiID,
    # which is quite annoying.
    unions = if parsed_type === :ImVec2
        # ImVec2 has special support for NTuple's
        Any[:(NTuple{2})]
    elseif parsed_type === :ImWchar
        # Codepoints are much nicer to pass as Char's or plain Int's
        Any[:Integer, :Char]
    elseif @invokelatest(getproperty(bindings_module, parsed_type)) in (Cint, Cuint)
        Any[:Integer]
    else
        Any[]
    end

    # ImGui always defines type aliases for enum primitive types, and then a
    # separate enum type with a trailing underscore. Here we check if such an
    # enum type exists and add it to the union if so.
    enum_type = Symbol(parsed_type, :_)
    if is_known_type(string(enum_type))
        pushfirst!(unions, qualify_type(enum_type))
    end

    return [qualify_type(parsed_type), unions...]
end

"""
For numeric C arguments, widen to the safest possible Julia type so that people
can e.g. pass Int literals to functions that take in a Int32.
"""
function widen_numeric_type(arg_type, overload_arg_types)
    c_numeric_types = Dict("int" => :Int,
                           "unsigned int" => :UInt,
                           "unsigned long" => :UInt,
                           "size_t" => :UInt,
                           "float" => :Float32,
                           "double" => :Float64)
    if arg_type ∉ keys(c_numeric_types)
        error("Cannot widen a non-numeric type: $(arg_type)")
    end

    check_integral = x -> x in ("int", "unsigned int", "size_t")
    check_floating = x -> x in ("float", "double")
    is_integral = check_integral(arg_type)
    is_floating = !is_integral
    widest_possible_type = [is_integral ? :Integer : :Real]

    # If the type is the same for all overloads we can widen
    if all(==(arg_type), overload_arg_types)
        return widest_possible_type
    end

    # If this is the only numeric type in all the overloads we can widen
    if !any(x -> x in keys(c_numeric_types), overload_arg_types)
        return widest_possible_type
    end

    # If this is the only integral/floating type in all the overloads we can widen
    if (is_integral && !any(check_integral, overload_arg_types)) || (is_floating && !any(check_floating, overload_arg_types))
        return widest_possible_type
    end

    # Otherwise fall back to the matching C type
    return [c_numeric_types[arg_type]]
end

"""
Convert a C argument type to a Julia type annotation, or `nothing` if we can't
handle the type (e.g. function pointers).
"""
function to_jl_type(func_name, func_idx, arg_idx, overloads)
    # Find the type for this argument
    func_args = overloads[func_idx][:argsT]
    arg_info = func_args[arg_idx]
    type_str = arg_info[:type]

    unqualify = x -> replace(x, "const " => "")

    # And the types of the same argument *by name* and *by position* in any other overloads
    arg_name = arg_info[:name]
    overload_arg_types = String[]
    positional_overload_arg_types = String[]
    shares_other_args = false
    for overload_metadata in overloads
        overload_name = Symbol(overload_metadata[:ov_cimguiname])
        if overload_name == func_name || overload_name in function_ignorelist
            continue
        end

        # Get the type of the same argument by name
        overload_args = overload_metadata[:argsT]
        idx = findfirst(x -> x[:name] == arg_name, overload_args)
        if !isnothing(idx)
            push!(overload_arg_types, unqualify(overload_args[idx][:type]))
        end

        # Get the type of the same argument by position
        if arg_idx <= length(overload_args)
            push!(positional_overload_arg_types, unqualify(overload_args[arg_idx][:type]))
        end

        # Check if this overload shares the same types with the other arguments
        if length(overload_args) == length(func_args)
            # Get the types of the other args, except for any arguments that
            # we're explicitly ignoring.
            arg_is_ignored = arg -> (overload_name, Symbol(arg[:name])) in args_to_ignore
            func_args_types = String[arg[:type] for (i, arg) in enumerate(func_args) if i != arg_idx && !arg_is_ignored(arg)]
            overload_args_types = String[arg[:type] for (i, arg) in enumerate(overload_args) if i != arg_idx && !arg_is_ignored(arg)]

            if func_args_types == overload_args_types
                shares_other_args = true
            end
        end
    end

    # Strip const qualifiers and determine if the arg is a pointer type
    unqualified_type = unqualify(type_str)
    is_ptr = unqualified_type != "char*" && unqualified_type[end] == '*'
    if is_ptr
        unqualified_type = unqualified_type[1:end - 1]
    end

    unions = if unqualified_type == "bool"
        [:Bool]
    elseif unqualified_type == "int"
        is_ptr ? [:Int32] : widen_numeric_type(unqualified_type, overload_arg_types)
    elseif unqualified_type == "unsigned int"
        is_ptr ? [:UInt32] : widen_numeric_type(unqualified_type, overload_arg_types)
    elseif unqualified_type == "unsigned long"
        is_ptr ? [:UInt64] : widen_numeric_type(unqualified_type, overload_arg_types)
    elseif unqualified_type == "size_t"
        is_ptr ? [:Csize_t] : widen_numeric_type(unqualified_type, overload_arg_types)
    elseif unqualified_type == "float"
        is_ptr ? [:Float32] : widen_numeric_type(unqualified_type, overload_arg_types)
    elseif unqualified_type == "double"
        is_ptr ? [:Float64] : widen_numeric_type(unqualified_type, overload_arg_types)
    elseif unqualified_type == "char"
        [:Char]
    elseif unqualified_type == "char*"
        # Strings are complicated. Usually we want to pass String objects but
        # sometimes it's also desirable to pass C_NULL. For this reason we try
        # to allow passing a Ptr{Cvoid} to a string argument when possible, but
        # that can cause method ambiguities when one overload takes in a string
        # and the other takes in a pointer. The second will be given a
        # PtrOrRef{T} type which is a type union that includes Ptr{Cvoid}, so if
        # the string overload also allows taking in a Ptr{Cvoid} we might get a
        # method ambiguity.
        #
        # To avoid this we check the types of the arguments in all the overloads
        # with the same name and position. If any of them are non-string
        # pointers we forbid passing a Ptr{Cvoid} to the string overload.
        is_different_ptr = x -> x != unqualified_type && contains(x, "*")
        has_non_string_ptr = (!isnothing(findfirst(is_different_ptr, overload_arg_types))
                              || !isnothing(findfirst(is_different_ptr, positional_overload_arg_types)))

        if has_non_string_ptr
            # Conservative option (only taken if necessary)
            [:String, :(Ptr{Cchar})]
        else
            # Loosest option (preferable)
            [:String, :(Ptr{Cchar}), :(Ptr{Cvoid})]
        end
    elseif unqualified_type == "void"
        [:Cvoid]
    elseif is_known_type(unqualified_type)
        bindings_to_jl_type(unqualified_type)
    else
        # Types we can't handle (function pointers etc) are left unannotated
        return nothing
    end

    return if is_ptr
        # If this argument is the only one that has a different type from the
        # other arguments across all the overloads, and the other overloads all
        # have pointers for this argument too, then we can't allow Ptr{Cvoid}
        # because of method ambiguity.
        correct_ptr_type = shares_other_args ? :PtrOrRef : :VoidablePtrOrRef

        if length(unions) == 1
            :($correct_ptr_type{$(only(unions))})
        else
            ptr_exprs = [:($correct_ptr_type{$T}) for T in unions]
            :(Union{$(ptr_exprs...)})
        end
    else
        if length(unions) == 1
            only(unions)
        else
            :(Union{$(unions...)})
        end
    end
end

"""
Wrap the return value of a ccall. C strings are copied into Julia strings and
pointers to wrapped types are wrapped (without taking ownership of them).
"""
function wrap_return(func_metadata, call)
    ret_type = replace(get(func_metadata, :ret, "void"), "const " => "")

    if ret_type == "char*"
        :(string_or_empty($call))
    elseif endswith(ret_type, "*") && Symbol(chop(ret_type)) in wrapped_types
        type = Symbol(chop(ret_type))
        :($type($call, false))
    else
        call
    end
end

"""
Wrap a single cimCTE function.
"""
function wrap_function!(methods, func_name, func_def, overloads)
    func_idx = findfirst(x -> x[:ov_cimguiname] == string(func_name), overloads)
    func_metadata = overloads[func_idx]

    # Filter out variadic arguments. These are always related to string
    # formatting and it's simpler to let that be done in Julia by the users.
    arg_names = filter(!=(:(va_list...)), func_def[:args])
    arg_types_strs = [func_metadata[:argsT][i][:type] for i in eachindex(arg_names)]

    args = copy(arg_names)
    struct_name = func_metadata[:stname]

    for i in eachindex(args)
        arg_type_str = arg_types_strs[i]
        unqualified_type = replace(arg_type_str, "const " => "")
        wrapped_type = if endswith(unqualified_type, "*") && Symbol(chop(unqualified_type)) in wrapped_types
            Symbol(chop(unqualified_type))
        else
            nothing
        end

        if !isnothing(wrapped_type)
            # The wrapper types are passed to the ccall as-is, their
            # Base.unsafe_convert() methods take care of getting the pointer.
            # ccall() will also keep them alive for the duration of the call.
            args[i] = :($(args[i])::$wrapped_type)
        elseif arg_names[i] == :self && struct_name != ""
            # If this is the `self` argument and this function belongs to a
            # struct, then it must be the self object.
            args[i] = :($(args[i])::Ptr{$(qualify_type(Symbol(struct_name)))})
        elseif (func_name, arg_names[i]) ∉ args_to_ignore
            type = to_jl_type(func_name, func_idx, i, overloads)
            if !isnothing(type)
                args[i] = :($(args[i])::$(type))
            end
        end

        if haskey(func_metadata[:defaults], arg_names[i])
            default = func_metadata[:defaults][arg_names[i]]
            if default == "NULL" || default == "nullptr"
                default = "C_NULL"
            end
            default = get(default_overrides, default, default)

            # Scoped enum values are plain names in C, e.g. `Scroll::alignMiddle`
            # is `alignMiddle`.
            default = replace(default, r"^\w+::(\w+)$" => s"\1")

            # Replace all float literals of the form '1f' or '0.0f' etc with '1f0'/'0.0f0'
            default = replace(default, r"\df" => x -> "$(x[1])f0")

            args[i] = Expr(:kw, args[i], qualify_default(Meta.parse(default)))
        end
    end

    # Create the identifier for the wrapper function. The names are capitalized
    # to match the upstream C++ API.
    capitalized_name = uppercasefirst(string(func_metadata[:funcname]))
    new_identifier = if struct_name in prefixed_structs && isempty(func_metadata[:argsT])
        Symbol(struct_name, :_, capitalized_name)
    else
        Symbol(capitalized_name)
    end

    body = wrap_return(func_metadata, :(lib.$func_name($(arg_names...))))
    func_expr = :($new_identifier($(args...)) = $body)

    docstring = create_docstring(func_name, func_metadata)

    line = haskey(func_metadata, :location) ? parse(Int, split(func_metadata[:location], ':')[end]) : -1

    push!(methods,
          WrapperMethod(new_identifier, is_internal(func_metadata), docstring, prettify(func_expr),
                        struct_name, line))
end

"""
Find the wrapped types that some function returns a pointer to. Those pointers
are owned by C++, so only these types need to keep track of whether they may
free their pointer.
"""
function find_borrowable_types(cte_defs)
    types = Set{Symbol}()

    for overloads in values(cte_defs), overload in overloads
        if Symbol(overload[:ov_cimguiname]) in function_ignorelist
            continue
        end

        ret_type = replace(get(overload, :ret, "void"), "const " => "")
        if endswith(ret_type, "*") && Symbol(chop(ret_type)) in wrapped_types
            push!(types, Symbol(chop(ret_type)))
        end
    end

    return types
end

"""
Write the Julia structs that wrap the C++ objects in `wrapped_types`. Their
pointers are freed by a finalizer, except for the borrowable types (see
[`find_borrowable_types`](@ref)) when they were created from a pointer that C++
owns.
"""
function write_wrapped_types(io, borrowable_types)
    for type in wrapped_types
        is_borrowable = type in borrowable_types

        # Borrowable types have an extra `owned` field, and only free their
        # pointer if they own it.
        field_list = ["ptr::Ptr{lib.$(type)}"]
        new_args = ["ptr"]
        if is_borrowable
            push!(field_list, "owned::Bool")
            push!(new_args, "owned")
        end

        fields = join(field_list, "\n    ")
        constructor_args = is_borrowable ? "ptr::Ptr{lib.$(type)}, owned::Bool=true" : "ptr::Ptr{lib.$(type)}"
        new_call = "new($(join(new_args, ", ")))"

        # The destructors take the wrapper itself thanks to the
        # Base.unsafe_convert() method below.
        finalize = "finalizer(lib.$(type)_destroy, self)"
        if is_borrowable
            finalize = """
                           if owned
                               $(finalize)
                           end"""
        end

        write(io,
              """
              \"\"\"
                  $(type)()

              $(wrapped_type_docs[type])

              The underlying C++ object will be freed by the garbage collector, so
              don't use a `$(type)` after the last reference to it goes out of scope.
              \"\"\"
              mutable struct $(type)
                  $(fields)

                  function $(type)($(constructor_args))
                      self = $(new_call)
                      $(finalize)

                      return self
                  end
              end

              $(type)() = $(type)(lib.$(type)_$(type)())

              Base.show(io::IO, self::$(type)) = print(io, $(type), "(", self.ptr, ")")

              Base.unsafe_convert(::Type{Ptr{lib.$(type)}}, self::$(type)) = self.ptr

              """)
    end
end

"""
Iterate over all the functions in the DAG and create wrapper Expr's for them.
"""
function get_wrappers(dag::ExprDAG)
    methods = WrapperMethod[]
    structs = String[]
    enums = Symbol[]
    cte_defs = load_definitions()

    # Map overloaded C names to the name they're listed under in `cte_defs`
    overload_names = Dict(Symbol(overload[:ov_cimguiname]) => name
                          for (name, overloads) in cte_defs for overload in overloads)

    for node in dag.nodes
        for (i, expr) in enumerate(node.exprs)
            # If this is a generated function, extract the :function from it
            if Meta.isexpr(expr, :macrocall) && expr.args[1] == Symbol("@generated")
                expr = expr.args[3]
            end

            if Meta.isexpr(expr, :function)
                # Wrap regular functions

                func_def = splitdef(expr)
                func_name = func_def[:name]

                if func_name in function_ignorelist
                    continue
                end

                if func_name in keys(cte_defs) && length(cte_defs[func_name]) == 1
                    all_overloads = cte_defs[func_name]

                    wrap_function!(methods, func_name, func_def, all_overloads)
                else
                    # Otherwise this should be an overload, e.g.
                    # `TextEditor_SetText_std_string_view()`, which is listed
                    # under its plain name in `cte_defs`. The field accessors
                    # from Clang.jl (`Base.getproperty()` etc) aren't ours.
                    if !(func_name isa Symbol)
                        continue
                    elseif !haskey(overload_names, func_name)
                        @warn "Skipping '$(func_name)' because it's not in `cte_defs`"
                        continue
                    end

                    abstract_name = overload_names[func_name]

                    all_overloads = cte_defs[abstract_name]
                    for overload_metadata in all_overloads
                        if overload_metadata[:ov_cimguiname] == string(func_name)
                            try
                                wrap_function!(methods, func_name, func_def, all_overloads)
                            catch ex
                                @warn "Couldn't wrap '$(func_name)'" exception=ex
                            end
                        end
                    end
                end
            elseif Meta.isexpr(expr, :struct) && node.id ∉ struct_ignorelist
                struct_name = string(node.id)
                push!(structs, struct_name)
            elseif Meta.isexpr(expr, :macrocall) && expr.args[1] == Symbol("@cenum")
                push!(enums, node.id)
            end
        end
    end

    return methods, structs, enums
end

function rewrite!(dag)
    nodes = dag.nodes

    # Strip symbols from cimgui itself, we get those from CImGui.jl
    for i in reverse(eachindex(nodes))
        node = nodes[i]

        filename = Clang.get_filename(node.cursor)
        if !endswith(filename, "cimCTE.h")
            popat!(nodes, i)
        end
    end
end

function generate()
    cd(@__DIR__) do
        cte_include_dir = joinpath(cimCTE_jll.artifact_dir, "include")
        imgui_include_dir = joinpath(CImGuiPack_jll.artifact_dir, "include")

        cimcte_h = joinpath(cte_include_dir, "cimCTE.h") |> normpath

        local ctx
        options = load_options(joinpath(@__DIR__, "generator.toml"))
        for target in ("x86_64-linux-gnu",)
            @info "processing $target"

            options["general"]["output_file_path"] = joinpath(@__DIR__, "..", "lib", "$target.jl")

            args = get_default_args(target)
            push!(args,
                  "-I$cte_include_dir",
                  "-I$imgui_include_dir",
                  "-DCIMGUI_DEFINE_ENUMS_AND_STRUCTS",
                  # cimgui.h uses 'bool', but that requires an extra header
                  "-includestdbool.h")

            ctx = create_context([cimcte_h], args, options)
            build!(ctx, BUILDSTAGE_NO_PRINTING)

            rewrite!(ctx.dag)

            build!(ctx, BUILDSTAGE_PRINTING_ONLY)
        end

        println()
        @info "Generating wrapper.jl..."
        println()

        # Load the bindings into a module so we can inspect them when generating
        # the wrappers.
        global bindings_module = Module()
        @eval bindings_module using cimCTE_jll: cimCTE_jll
        Base.include(bindings_module, options["general"]["output_file_path"])
        bindings_module = @invokelatest bindings_module.lib

        methods, structs, enums = get_wrappers(ctx.dag)
        output_file = joinpath(@__DIR__, "../src/wrapper.jl")
        open(output_file; write=true) do io
            write(io,
                  """
                  const PtrOrRef{T} = Union{Ptr{T}, Ref{T}} where T
                  const VoidablePtrOrRef{T} = Union{Ptr{T}, Ref{T}, Ptr{Cvoid}} where T

                  const ImVec2 = lib.ImVec2

                  # cimCTE names these structs with a '_c' suffix, but the
                  # upstream (and nicer) names are the ones without it.
                  const DocPos = lib.DocPos_c
                  const DocSelection = lib.DocSelection_c
                  const VisPos = lib.VisPos_c

                  """)

            # Write the struct 'typedefs'
            for s in structs
                write(io, "const $s = lib.$s\n")
            end
            write(io, "\n")

            # Write enum 'typedefs'. The enum values are prefixed with the name
            # of their enum because upstream uses very generic names (cimCTE
            # already prefixes some of them, e.g. `SquiggleStyle_wave`).
            for e in enums
                x = @invokelatest getproperty(bindings_module, e)

                write(io, "const $(e) = lib.$e\n")
                for inst in @invokelatest instances(x)
                    inst_name = @invokelatest Symbol(inst)
                    alias = startswith(string(inst_name), "$(e)_") ? inst_name : Symbol(e, :_, inst_name)
                    write(io, "const $(alias) = lib.$inst_name\n")
                end
                write(io, "\n")
            end

            write_wrapped_types(io, find_borrowable_types(load_definitions()))

            # Write the methods
            for w in methods
                write(io,
                      """
                      \"\"\"
                      $(w.docstring)
                      \"\"\"
                      """)

                # If the function name is exported from Base then we need to explicitly
                # declare a new function with `function` to avoid warnings on 1.12+.
                if Base.isexported(Base, Symbol(w.name))
                    write(io, "function $(w.name) end\n")
                end

                write(io, string(w.expr), "\n\n")
            end

            # Write the `public` and `export` statements
            public_names = unique([[string(w.name) for w in methods if !w.internal && w.name ∉ exports];
                                   collect(manual_public_names)])
            # Filter out methods of another module and internal methods
            filter!(x -> !startswith(x, "lib.") && !startswith(x, "_"), public_names)
            public_names = join(public_names, ", ")

            write(io, """
            public $(public_names)\n
            """)

            if !isempty(exports)
                export_names = join(string.(exports), ", ")
                write(io, """
                export $(export_names)
                """)
            end
        end

        format_file(output_file; margin=120)

        # Write the function metadata file for the docs
        wrapper_metadata = Dict()
        for m in methods
            if m.internal
                continue
            end

            name = string(m.name)
            wrapper_metadata[name] = Dict("class" => m.class, "line" => m.line)
        end
        open(joinpath(@__DIR__, "../docs/wrapper_metadata.json"), "w") do f
            JSON.json(f, wrapper_metadata; pretty=true)
        end
    end

    return nothing
end

# Run automatically if the script is launched from the command-line
if !isempty(Base.PROGRAM_FILE)
    generate()
end
