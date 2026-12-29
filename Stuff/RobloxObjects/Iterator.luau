--// TYPES
local Object = require('./Object')
local Class = require('./Class')

-- best definition but the parameters are made on the first call
export type iterator_function<Init, U, T...> = (Init, U)->(U, T...)

export type object<A, B...> = {
	proceed: (self: object<A, B...>) -> (A, B...);
	canProceed: (self: object<A, B...>) -> boolean;
	call: (self: object<A, B...>) -> (A, B...);
	__iter: <B>(self: object<A, B...>) -> iterator_function<nil, A, B...>
} & Class.subclass<Object.object>

--// MAIN
--#####################################################################################
--#####################################################################################
--#####################################################################################

local module = {}

disguise = require('./LuaUTypes').disguise

function module.new<A, B...>(): object<A, B...>
	return Object.from.class(module)
		--disguise(setmetatable({}, module)) :: __object<A...>
end

function module.call<A, B...>(self: object<A, B...>)
	if self:canProceed() then
		return disguise(self):proceed()
	end
end

function module.__iter<A, B...>(self: object<A, B...>): iterator_function<nil, A, B...>
	return function(_: nil, last: A, ...: B...): (A, B...)
		return self:call()
	end
end

module.proceed = Class.abstractMethod
module.canProceed = Class.abstractMethod
module.can_proceed = Class.abstractMethod
Class.make_proper_class(module, '@CHL>Iterator')

--#####################################################################################
--#####################################################################################
--#####################################################################################

export type simple<A, B...> = {
	proceed: (self: simple<A, B...>) -> (A, B...);
	can_proceed: (self: simple<A, B...>) -> boolean;
}
simple = {}

function simple.new<A, B...>(): simple<A, B...>
	return Object.simple.new(simple)
end

function simple.__iter<A, B...>(self: simple<A, B...>): iterator_function<nil, A, B...>
	return function(_: nil, last: A, ...: B...): (A, B...)
		if disguise(self):can_proceed() then
			return disguise(self):proceed()
		end
		return disguise()
	end
end

function simple.declare_iterator_class(CLASS: any)
	assert(CLASS.can_proceed, 'missing can_proceed function')
	assert(CLASS.proceed, 'missing proceed function')
	
	CLASS.__iter = simple.__iter
end

simple.proceed = Class.abstractMethod
simple.can_proceed = Class.abstractMethod

Class.make_proper_class(simple, '@CHL>Iterator>simple')
module.simple = simple

--#####################################################################################
--#####################################################################################
--#####################################################################################

simple_table = {}

export type simple_table<K, V> = {
	index: K;
	map: {[K]: V};
} & simple<K, V>

function simple_table.new<K, V>(map: {[K]: V}): simple_table<K, V>
	local self: simple_table<K, V> = Object.simple.new(simple_table)
	self.index = next(map)
	self.map = map
	return self
end

function simple_table.can_proceed<K, V>(self: simple_table<K, V>): boolean
	return self.index ~= nil
end

function simple_table.proceed<K, V>(self: simple_table<K, V>): (K, V)
	local index, value = self.index, self.map[self.index]
	
	self.index = next(self.map, self.index)
	
	return index, value
end

simple.declare_iterator_class(simple_table)
Class.make_proper_class(simple_table, '@CHL>Iterator>simple_table')
simple.table_iterator = simple_table

--#####################################################################################
--#####################################################################################
--#####################################################################################

simple_array = {}

export type simple_array<T> = {
	map_iterator: simple_table<number, T>;
} & simple<number, T>

function simple_array.new<T>(table_iterator: simple_table<number, T>): simple_array<T>
	local self: simple_array<T> = Object.simple.new(simple_array)
	self.map_iterator = table_iterator
	return self
end

function simple_array.can_proceed<T>(self: simple_array<T>): boolean
	return self.map_iterator:can_proceed()
end

function simple_array.proceed<T>(self: simple_array<T>): T
	local index, value = self.map_iterator:proceed()
	return value
end

simple.declare_iterator_class(simple_array)
Class.make_proper_class(simple_array, '@CHL>Iterator>simple_array')
simple.array_iterator = simple_array

--#####################################################################################
--#####################################################################################
--#####################################################################################

return module
