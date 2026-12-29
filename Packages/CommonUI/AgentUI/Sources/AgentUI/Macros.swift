// Created by alrzi.
// Copyright © 2026 alrzi. All rights reserved.

@attached(
    member,
    names: named(Field),
    named(name),
    named(usage),
    named(propertySchemas),
    named(slotSchemas),
    named(make)
)
public macro Component(name: String, description: String) = #externalMacro(
    module: "AgentUIMacros",
    type: "ComponentMacro",
)

@attached(member, names: named(componentTypes), named(includedLeafTypes), named(init), named(render), named(element))
public macro ComponentSet() = #externalMacro(module: "AgentUIMacros", type: "ComponentSetMacro")

@attached(member, names: named(Kind), named(kind), named(init))
public macro ComponentKinds() = #externalMacro(module: "AgentUIMacros", type: "ComponentKindsMacro")

@attached(member, names: named(modifierTypes), named(resolve), named(body), named(modifier))
public macro ModifierSet() = #externalMacro(module: "AgentUIMacros", type: "ModifierSetMacro")

@attached(extension, names: named(Field), named(valueSchema), named(init))
public macro Schema() = #externalMacro(module: "AgentUIMacros", type: "SchemaMacro")

@attached(peer)
public macro Guide(_ rules: GenerationSchema.Property.Rule...) = #externalMacro(
    module: "AgentUIMacros",
    type: "Annotation",
)

@attached(peer)
public macro Slot() = #externalMacro(module: "AgentUIMacros", type: "Annotation")

/// Flatten a set of leaf components into the surrounding component catalog.
@attached(peer)
public macro IncludeLeaves() = #externalMacro(module: "AgentUIMacros", type: "Annotation")
