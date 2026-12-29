local Object = require('./Object')
local Class = require('./Class')
local Iterator = require('./@CHL>Iterator')
local Dash = require('./@roblox>Dash')
local StringUtils = require('./@CHL>StringUtils')

type iterator<U, T...> = Iterator.simple<U, T...>

export type word_iterator = iterator<string>

local module = {}

Dash.promise:await()

compose = Dash.compose
array_iterator = Iterator.simple.array_iterator

--#############################################################################################################################################################################################
--#############################################################################################################################################################################################
--#############################################################################################################################################################################################

snake = {}

function snake.from_word_iterator(word_iterator: word_iterator): string
	local result = ''
	
	if word_iterator:can_proceed() then
		result = word_iterator:proceed():lower()
		
		while word_iterator:can_proceed() do
			result ..= '_'..word_iterator:proceed():lower()
		end
	end
	
	return result
end

function snake.to_words(snake: string): {string} return string.split(snake, '_') end

snake.from_words = compose(array_iterator.from_array, snake.from_word_iterator) :: (words: {string}) -> string

--#############################################################################################################################################################################################
--#############################################################################################################################################################################################
--#############################################################################################################################################################################################

snake_word_iterator = {}

export type snake_word_iterator = {
	snake: string;
	i: number;
} & word_iterator

function snake_word_iterator.new(snake_word: string): snake_word_iterator
	local self: snake_word_iterator = Object.simple.new(snake_word_iterator)
	
	self.snake = snake_word
	self.i = 1
	
	return self
end

function snake_word_iterator.can_proceed(self: snake_word_iterator): boolean return self.i end

function snake_word_iterator.proceed(self: snake_word_iterator): string
	local snake = self.snake
	local found = snake:find('_', self.i)
	local result = if found then snake:sub(self.i, found - 1) else snake:sub(self.i)
	
	self.i = found and found + 1 or nil
	
	return result
end

Class.make_proper_class(snake_word_iterator, '@CHL>StringWordCase>snake')

snake.word_iterator = snake_word_iterator
module.snake = snake

--#############################################################################################################################################################################################
--#############################################################################################################################################################################################
--#############################################################################################################################################################################################

--[[
	Note: Camel case refers to a string word formatting that encompasses both lower camel case and upper camel case
	
	when transforming, for all words, w_i, any character that is not the first character are automatically lowered
	
	if w_i is the first word, then no case is changed but all other words have their first character uppercased automatically
	
	to force w_i to take a case, use camel.upper or camel.lower
]]
camel = {}

function camel.word_normalize(s: string): string
	return s:sub(1,1) .. s:sub(2):lower()
end

function camel.from_word_iterator_with_prefix(prefix: string, word_iterator: word_iterator)
	local normalize = camel.word_normalize
	local result = normalize(prefix)

	while word_iterator:can_proceed() do
		result ..= normalize(word_iterator:proceed():upper())
	end
	
	return result
end

function camel.from_word_iterator(word_iterator: word_iterator): string
	local result
	
	if word_iterator:can_proceed() then
		result = camel.from_word_iterator_with_prefix(
			word_iterator:proceed(),
			word_iterator
		)
	else
		result = ""
	end
	
	return result
end

camel.from_words = compose(array_iterator.from_array, camel.from_word_iterator) :: (words: {string}) -> string

--#############################################################################################################################################################################################
--#############################################################################################################################################################################################
--#############################################################################################################################################################################################

camel_word_iterator = {}

export type camel_word_iterator = {
	camel_word: string;
	i: number;
} & word_iterator

function camel_word_iterator.new(camel_word: string): camel_word_iterator
	local self: camel_word_iterator = Object.simple.new(camel_word_iterator)
	
	self.camel_word = camel_word
	self.i = 1
	
	return self
end

function camel_word_iterator.can_proceed(self: camel_word_iterator): boolean return self.i end

function camel_word_iterator.proceed(self: camel_word_iterator): string
	local camel_word = self.camel_word
	local found = camel_word:find('%u', self.i + 1)
	local result;
	
	if found then
		result = camel_word:sub(self.i, found - 1)
	else
		result = camel_word:sub(self.i)
	end
	
	self.i = found
	
	return result
end

function camel.to_words(camel_word: string): {string}
	local result = {}
	local iterator = camel_word_iterator.new(camel_word)
	
	while iterator:can_proceed() do
		table.insert(result, iterator:proceed())
	end
	
	return result
end

Class.make_proper_class(camel_word_iterator, '@CHL>StringWordCase>camel')

camel.word_iterator = camel_word_iterator
module.camel = camel

--#############################################################################################################################################################################################
--#############################################################################################################################################################################################
--#############################################################################################################################################################################################

upper_camel = {}

function upper_camel.from_word_iterator(word_iterator: word_iterator): string
	local result
	
	if word_iterator:can_proceed() then
		local prefix = word_iterator:proceed():upper()
		result = camel.from_word_iterator_with_prefix(prefix, word_iterator)
	else
		result = ''
	end
	
	return result
end

upper_camel.from_words = compose(array_iterator.from_array, upper_camel.from_word_iterator) :: (words: {string}) -> string
upper_camel.word_iterator = camel_word_iterator
upper_camel.to_words = camel.to_words

camel.upper = upper_camel

--#############################################################################################################################################################################################
--#############################################################################################################################################################################################
--#############################################################################################################################################################################################

lower_camel = {}

function lower_camel.from_word_iterator(word_iterator: word_iterator): string
	local result
	
	if word_iterator:can_proceed() then
		local prefix = word_iterator:proceed():lower()
		result = camel.from_word_iterator_with_prefix(prefix, word_iterator)
	else
		result = ''
	end
	
	return result
end

lower_camel.from_words = compose(array_iterator.from_array, lower_camel.from_word_iterator) :: (words: {string}) -> string
lower_camel.word_iterator = camel_word_iterator
lower_camel.to_words = camel.to_words

camel.lower = lower_camel

--#############################################################################################################################################################################################
--#############################################################################################################################################################################################
--#############################################################################################################################################################################################

return module
