-- TYPES
local Object = require('./Object')
local Class = require('./Class')
local Set = require('./@CHL>Set')
local Destructable = require('./@CHL>Destructable')

type set<T> = Set.simple<T>

export type updatable = {
	can_update: boolean;
	should_disconnect: boolean;
	updatable_priority: number?;

	update: (self:updatable, delta: number) -> ();
} & Destructable.object

export type object = {
	update_thread: thread;
	index_collection: {number};
	collection: {set<updatable>};

	insert_index: (self:object, number) -> ();
	commence: (self:object) -> ();
	add_object: (self:object, updatable, priority: number?) -> ();
	remove_object: (self:object, updatable) -> ();
	update: (self:object, delta: number) -> ();
	get_updatables: (self:object) -> {updatable};
}

-- MAIN
local LuaUTypes = require('./LuaUTypes')

disguise = LuaUTypes.disguise
insert = table.insert

--##################################################################################################################################################################################################################
--##################################################################################################################################################################################################################
--##################################################################################################################################################################################################################

local module = {}
local abstract = {}

function abstract.new(): object
	local self: object = Object.simple.new(abstract)
	
	self.collection = {}
	self.index_collection = {}
	
	return self
end

function abstract.insert_index(self:object, i: number)
	for j, v in self.index_collection do
		if v > i then continue end
		if v == i then return end;
		
		insert(self.index_collection, j, i)
		
		return
	end
	
	insert(self.index_collection, i)
end

function abstract.add_object(self:object, u:updatable, p: number?)
	if u.updatablePriority then
		error(`camel case usage deprecated: {u.class_name or 'N/A'}`)
	end
	
	local p = p or u.updatable_priority or 1
	self:insert_index(p)
	local collection = self.collection
	local map = collection[p] or {}
	
	if not collection[p] then
		collection[p] = map
	end
	
	map[u] = true;
end

function abstract.remove_object(self:object, u:updatable)
	local map = self.collection[u.updatable_priority or 1]
	if not map then return end;
	map[u] = nil;
end

function abstract.get_updatables(self:object)
	local result = {}
	
	for _, v in self.collection do
		for w in v do
			insert(result, w)
		end
	end
	
	return result
end

function abstract.update(self:object, delta: number)
	for _, v in self.index_collection do
		for u in self.collection[v] do
			if u.shouldDisconnect then self:remove_object(u)continue;end
			if not u.can_update then continue end;
			u:update(delta)
		end
	end
end

Class.touch(abstract, '@CHL>RuntimeUpdater')
abstract.commence = Class.abstract_method

--##################################################################################################################################################################################################################
--##################################################################################################################################################################################################################
--##################################################################################################################################################################################################################

module.abstract = abstract

local RunService = game:GetService('RunService')

-- heartbeat
local heart_beat_updater: object = abstract.new()

function heart_beat_updater.commence(self: object)
	if self.update_thread then return end
	
	self.update_thread = RunService.Heartbeat:Connect(function(d)self:update(d)end)
end

heart_beat_updater.class_name = '@CHL>RuntimeUpdater>HeartBeat'
module.heart_beat = heart_beat_updater

-- stepped
local stepped_updater: object = abstract.new()

function stepped_updater.commence(self:object)
	if self.update_thread then return end
	self.update_thread = RunService.Stepped:Connect(function(_, d)
		self:update(d)
	end)
end

stepped_updater.className = '@CHL>RuntimeUpdater>Stepped'
module.stepped = stepped_updater

-- renderstepped
local render_stepped_updater: object = abstract.new()

function render_stepped_updater.commence(self:object)
	if self.update_thread then return end
	
	assert(RunService:IsClient(), 'attempting to a client exclusive updater on a non client')
	
	self.update_thread = RunService.RenderStepped:Connect(function(d)self:update(d)end)
end

render_stepped_updater.className = '@CHL>RuntimeUpdater>RenderStepped'
module.render_stepped = render_stepped_updater

return module
