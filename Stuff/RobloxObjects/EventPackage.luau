local module = {}
local NamedSignal = require('./@averlyst>NamedSignal')

type default_signal<func_sig = () -> ()> = NamedSignal.Signal<func_sig>


export type signal<func_sig = () -> ()> = {
	get_connections: index<default_signal<func_sig>, 'GetConnections'>;
	once_now: index<default_signal<func_sig>, 'OnceNow'>;
	once: index<default_signal<func_sig>, 'Once'>;
	connect_now: index<default_signal<func_sig>, 'ConnectNow'>;
	connect: index<default_signal<func_sig>, 'Connect'>;
	destroy_now: index<default_signal<func_sig>, 'DestroyNow'>;
	destroy: index<default_signal<func_sig>, 'Destroy'>;
	disconnect_all_now: index<default_signal<func_sig>, 'DisconnectAllNow'>;
	disconnect_all: index<default_signal<func_sig>, 'DisconnectAll'>;
	cancel_all_mutations: index<default_signal<func_sig>, 'CancelAllMutations'>;
	
	fire: index<default_signal<func_sig>, 'Fire'>;
	fire_now: index<default_signal<func_sig>, 'FireNow'>;
	wait: index<default_signal<func_sig>, 'Wait'>;
	wait_now: index<default_signal<func_sig>, 'WaitNow'>;
} & default_signal<func_sig>

function module.init()
	local signal = NamedSignal.new()
	
	local metatable = getmetatable(signal)
	
	for i, v in module.index_add do
		metatable[v] = metatable[i]
	end
	
	signal:Destroy()
end

module.index_add = {
	GetConnections = 'get_connections';
	OnceNow = 'once_now';
	Once = 'once';
	ConnectNow = 'connect_now';
	Connect = 'connect';
	DestroyNow = 'destroy_now';
	Destroy = 'destroy';
	DisconnectAllNow = 'disconnect_all_now';
	DisconnectAll = 'disconnect_all';
	CancelAllMutations = 'cancel_all_mutations';
	
	Fire = 'fire';
	FireNow = 'fire_now';
	Wait = 'wait';
	WaitNow = 'wait_now';
}

module.new = NamedSignal.new
module.from_regular_event = NamedSignal.wrap

--######################################################################################################################################################################################
--######################################################################################################################################################################################
--######################################################################################################################################################################################

return module
