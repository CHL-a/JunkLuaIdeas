-- from: https://weenachuangkud.github.io/FastCast2/docs/showcase
-- types already defined, but neglected to type the module

local module = require('./@weenachuangkud>FastCast2')
local types = require('./@weenachuangkud>FastCast2/TypeDefinitions')

export type serial_caster = types.CasterSerial
export type parallel_caster = types.CasterParallel
export type fast_cast_behavior = types.FastCastBehavior
export type fast_cast_module_value = types.FastCastEvents -- alias for FastCastEvents for module use

export type module = {
	VisualizeCasts: boolean;
	DebugLogging: boolean;
	
	new: ()->serial_caster;
	newParallel: ()->parallel_caster;
	newBehavior: ()->fast_cast_behavior;
}


return module :: module
