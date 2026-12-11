local module = {}

export type struct = {
	image_label: ImageLabel;
	connection: RBXScriptConnection;
}

function module.new(parent: GuiBase2d, random: Random?)
	random = random or Random.new()
	
	local image_label = Instance.new('ImageLabel')
	image_label.BackgroundTransparency = 1
	image_label.AnchorPoint = Vector2.one * .5
	image_label.Size = UDim2.fromScale(2, 2)
	image_label.ImageContent = Content.fromUri('rbxassetid://11377345564')
	image_label.ImageTransparency = .8
	image_label.ScaleType = Enum.ScaleType.Tile
	image_label.TileSize = UDim2.fromOffset(1028, 1028)
	
	local connection = game:GetService('RunService').RenderStepped:Connect(function(deltaTime: number)
		image_label.Position = UDim2.fromScale(random:NextNumber(), random:NextNumber())
	end)
	
	image_label.Parent = parent
	
	return {
		image_label = image_label;
		connection = connection;
	}
end

return module
