local MapLoader = require('@game/ReplicatedStorage/Objects/@CHL>MapLoader')
local PluginAssetImporter = require('./@CHL>PluginAssetImporter')
local Terrain = require('@game/ReplicatedStorage/Objects/@CHL>Terrain')
local Base64 = require('@game/ReplicatedStorage/Objects/@CHL>Base64')
local StringUtils = require('@game/ReplicatedStorage/Objects/@CHL>StringUtils')
local Promise = require('@game/ReplicatedStorage/Objects/@CHL>Promise')
local module = {}

type promise<T> = Promise.modified_object<T>

export type info = {
	workspace: Folder;
	terrain: Folder; -- ?
}

module.space = workspace

function module.info_load(path: string): promise<info>
	return PluginAssetImporter.import(path):upon(function(struct: PluginAssetImporter.import_result)
		if not struct.success then
			error(`Failed to load map: {struct.message}`)
		end
		
		if #struct.instances > 1 then
			warn('current map format may ignore other instances')
		end
		
		local info_module_script = struct.instances[1]
		
		assert(info_module_script:IsA('ModuleScript'), 'info module as first instance required')
		
		local info = require(info_module_script)
		
		return info
	end)
end

function module.terrain_load(module_script: ModuleScript): promise<{Terrain.struct_0}>
	return Promise.try(require, module_script)
		:upon(StringUtils.iterator.byte.new)
		:upon(Base64.decoder.decoder_iterator.new)
		:upon(Terrain.struct_0.collection_deserializer.from_byte_iterator)
		:tap(function(deserializer: Terrain.collection_deserializer_0)
			local iterations = 0
			
			while deserializer:can_proceed() do
				deserializer:proceed()
				iterations += 1
				
				if iterations > 1_000_000 then
					iterations = 0
					task.wait(.1)
				end
			end
		end)
		:upon(function(iterator: Terrain.collection_deserializer_0)
			return iterator.collection
		end)
end

-- may error
function module.load(path: string)
	return module.info_load(path):upon(function(info: info)
		local workspace_folder: Folder = info.workspace
		local terrain_folder: Folder = info.terrain
		
		if terrain_folder then
			for _, module_script in terrain_folder:GetChildren() do
				if not module_script:IsA('ModuleScript') then
					warn('random instance in terrain folder is not module script')
				end
				
				local collection = module.terrain_load(module_script):expect()
				
				for _, struct: Terrain.struct_0 in collection do
					Terrain.struct_0.write_to_terrain(struct, workspace.Terrain)
				end
			end
		end
		
		assert(workspace_folder)
		
		local clone = workspace_folder:Clone()
		
		clone.Name = path
		
		local unanchored = {}
		local scripts = {}
		
		for _, v in clone:GetDescendants() do
			if v:IsA('BasePart') and not v.Anchored then
				table.insert(unanchored, v)
				v.Anchored = true
			elseif v:IsA('Script') and v.Enabled then
				v.Enabled = false
				table.insert(scripts, v)
			end
		end
		
		clone.Parent = module.space
		
		task.wait(10)
		
		for _, v in unanchored do
			v.Anchored = false
		end
		
		for _, v in scripts do
			v.Enabled = true
		end
	end)
end

function module.unload(path: string)
	return module.info_load(path):upon(function(info: info)
		local terrain_folder: Folder = info.terrain
		
		if terrain_folder then
			for _, module_script in terrain_folder:GetChildren() do
				if not module_script:IsA('ModuleScript') then
					warn('random instance in terrain folder is not module script')
				end
				
				local collection = module.terrain_load(module_script):expect()
				
				for _, struct: Terrain.struct_0 in collection do
					workspace.Terrain:FillRegion(struct.region_3, 4, Enum.Material.Air)
					
					-- Terrain.struct_0.write_to_terrain(struct, workspace.Terrain)
				end
			end
		end
		
		local found = module.space:FindFirstChild(path)
		
		if found then
			found:Destroy()
		end
	end)
end

return module
