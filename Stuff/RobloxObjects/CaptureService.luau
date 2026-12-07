local Promise = require('./@CHL>Promise')
local LuaUTypes = require('./LuaUTypes')
local module = {}

type promise<T> = Promise.modified_object<T>

empty = LuaUTypes.empty

module.service = game:GetService('CaptureService')

function module.capture_screenshot(): promise<Content>
	local result = Promise.new(empty)
	
	module.service:CaptureScreenshot(function(data) --i believe this method itself is tacky so it might get a revamp soon
		result:resolve(Content.fromUri(data))
	end)
	
	return result
end

return module
