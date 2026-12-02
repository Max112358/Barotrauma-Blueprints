-- used to create netlimitedstrings
LuaUserData.RegisterType("Barotrauma.NetLimitedString")
blue_prints.net_limited_string_type = LuaUserData.CreateStatic("Barotrauma.NetLimitedString", true)

-- for accessing component values inside components (wrapped safely for sandbox)
pcall(function ()
    LuaUserData.MakeMethodAccessible(Descriptors["Barotrauma.Item"], "GetInGameEditableProperties")
end)

-- used to create immutable arrays
pcall(function ()
    LuaUserData.RegisterType("System.Collections.Immutable.ImmutableArray")
    LuaUserData.RegisterType("System.Collections.Immutable.ImmutableArray`1")
    blue_prints.immutable_array_type = LuaUserData.CreateStatic("System.Collections.Immutable.ImmutableArray", false)
end)

-- register types for components not in lua yet
pcall(function () LuaUserData.RegisterType('Barotrauma.Items.Components.ConnectionSelectorComponent') end)
pcall(function () LuaUserData.RegisterType('Barotrauma.Items.Components.DemultiplexerComponent') end)
pcall(function () LuaUserData.RegisterType('Barotrauma.Items.Components.MultiplexerComponent') end)
