--[[
-------------------------------------------------------------------------------
-- @author Colby Klein
-- @author Landon Manning
-- @copyright 2016
-- @license MIT/X11
-------------------------------------------------------------------------------
                  .'@@@@@@@@@@@@@@#:
              ,@@@@#;            .'@@@@+
           ,@@@'                      .@@@#
         +@@+            ....            .@@@
       ;@@;         '@@@@@@@@@@@@.          @@@
      @@#         @@@@@@@@++@@@@@@@;         `@@;
    .@@`         @@@@@#        #@@@@@          @@@
   `@@          @@@@@` Cirno's  `@@@@#          +@@
   @@          `@@@@@  Perfect   @@@@@           @@+
  @@+          ;@@@@+   Math     +@@@@+           @@
  @@           `@@@@@  Library   @@@@@@           #@'
 `@@            @@@@@@          @@@@@@@           `@@
 :@@             #@@@@@@.    .@@@@@@@@@            @@
 .@@               #@@@@@@@@@@@@;;@@@@@            @@
  @@                  .;+@@#'.   ;@@@@@           :@@
  @@`                            +@@@@+           @@.
  ,@@                            @@@@@           .@@
   @@#          ;;;;;.          `@@@@@           @@
    @@+         .@@@@@          @@@@@           @@`
     #@@         '@@@@@#`    ;@@@@@@          ;@@
      .@@'         @@@@@@@@@@@@@@@           @@#
        +@@'          '@@@@@@@;            @@@
          '@@@`                         '@@@
             #@@@;                  .@@@@:
                :@@@@@@@++;;;+#@@@@@@+`
                      .;'+++++;.
--]]

-- Global CPML object
pcity_cpml = {
	_LICENSE = "CPML is distributed under the terms of the MIT license. See LICENSE.md.",
	_URL = "https://github.com/excessive/cpml",
	_VERSION = "1.2.9",
	_DESCRIPTION = "Cirno's Perfect Math Library: Just about everything you need for 3D games. Hopefully.",
    _mod_name = "pcity_cpml"
}

local mod_path = minetest.get_modpath(pcity_cpml._mod_name)
local modules_path   = mod_path .. "/modules"

local files = {
	"bvh",
	"color",
	"constants",
	"intersect",
	"mat4",
	"mesh",
	"octree",
	"quat",
	"simplex",
	"utils",
	"vec2",
	"vec3",
	"bound2",
	"bound3",
}

for _, file in ipairs(files) do
	pcity_cpml[file] = dofile(modules_path .. "/" .. file .. ".lua")
end

-- Converts minetest vector arguments to CPML vec3. If the argument is a
-- table with no metatable associated with it, this function will look
-- inside and convert any minetest vectors to vec3 (it only supports
-- one level of nesting).
local function cirnoize_args(...)
    local args = {}
    local inputs = {...}
    for _, input in pairs(inputs) do
        if vector.check(input) then
            input = input:to_cpml()
        elseif type(input) == "table" and not getmetatable(input) then
            for k, v in pairs(input) do
                if vector.check(v) then
                    input[k] = v:to_cpml()
                end
            end
        end
        table.insert(args, input)
    end
    return unpack(args)
end

-- Converts returned vec3 values to minetest vectors. If the
-- returned value is a table with no metatable associated with it,
-- this function will look inside and convert any vec3 to minetest
-- vectors (it only supports one level of nesting).
local function minetestize_returns(...)
    local returns = {}
    local inputs = {...}
    for _, input in pairs(inputs) do
        if pcity_cpml.vec3.is_vec3(input) then
            input = input:to_minetest()
        elseif type(input) == "table" and not getmetatable(input) then
            for k, v in pairs(input) do
                if pcity_cpml.vec3.is_vec3(v) then
                    input[k] = v:to_minetest()
                end
            end
        end
        table.insert(returns, input)
    end
    return unpack(returns)
end

-- Creates a proxy function with automatic translation of vector types.
local function proxy_function(func)
    return function(...)
        return minetestize_returns(func(cirnoize_args(...)))
    end
end

-- A global proxy CPML object. Allows calling CPML functions with
-- minetest vectors as arguments, will also automatically convert CPML
-- vec3 returned values to minetest vectors.
pcity_cpml_proxy = {}

for module_name, mod in pairs(pcity_cpml) do
    if type(mod) == "table" then
        pcity_cpml_proxy[module_name] = {}
        for k, v in pairs(mod) do
            if type(v) == "function" then
                pcity_cpml_proxy[module_name][k] = proxy_function(v)
            else
                pcity_cpml_proxy[module_name][k] = v
            end
        end
    end
end

return pcity_cpml, pcity_cpml_proxy
