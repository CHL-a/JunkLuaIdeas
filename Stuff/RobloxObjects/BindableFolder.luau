local InstanceUtils = require('./@CHL>InstanceUtils')
local PluginToolset = require('./@CHL>PluginToolset')

local module = {}

module.is_in_running_server = false

function module.init()
	if not PluginToolset.plugin and game:GetService('RunService'):IsServer() then
		module.is_in_running_server = true
	end
end

function module.get_folder(): Folder
	local parent = script.Parent.Parent
	
	if module.is_in_running_server then
		parent = game:GetService('ServerScriptService')
	end
	
	return InstanceUtils.get_or_create(parent, 'Bindables', 'Folder')
end

function module.static_get_event(name: string): BindableEvent
	return InstanceUtils.get_or_create(
		module.get_folder(),
		name,
		'BindableEvent'
	)
end

function module.static_get_function(name: string): BindableFunction
	return InstanceUtils.get_or_create(
		module.get_folder(),
		name,
		'BindableFunction'
	)
end

module.init()

-- subject to revision

return module
