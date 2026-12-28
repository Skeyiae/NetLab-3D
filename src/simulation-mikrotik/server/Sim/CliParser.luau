--!strict

local CliParser = {}

export type Command = { menu: string, action: string, target: string?, params: { [string]: string } }

local actions = { add = true, set = true, print = true, remove = true, enable = true, disable = true, setup = true }

local function tokenize(line: string): { string }
	local result: { string } = {}
	local token = ""
	local quoted = false
	local escaped = false
	for index = 1, #line do
		local char = string.sub(line, index, index)
		if escaped then
			token ..= char
			escaped = false
		elseif char == "\\" and quoted then
			escaped = true
		elseif char == '"' then
			quoted = not quoted
		elseif char == " " and not quoted then
			if token ~= "" then
				table.insert(result, token)
				token = ""
			end
		else
			token ..= char
		end
	end
	if token ~= "" then
		table.insert(result, token)
	end
	return result
end

function CliParser.parse(line: string): (Command?, string?)
	local trimmed = string.gsub(line, "^%s*(.-)%s*$", "%1")
	if trimmed == "" then
		return nil, "Perintah kosong"
	end
	if string.sub(trimmed, -1) == "?" then
		return { menu = "", action = "help", params = {} }, nil
	end
	local raw = tokenize(trimmed)
	local tokens = {}
	for _, part in raw do
		if string.find(part, "=", 1, true) then
			table.insert(tokens, part)
		else
			local expanded = string.gsub(part, "/", " ")
			for token in string.gmatch(expanded, "%S+") do
				table.insert(tokens, token)
			end
		end
	end
	local actionIndex = nil
	if tokens[1] == "ping" then
		return { menu = "", action = "ping", target = tokens[2], params = {} }, nil
	end
	if tokens[1] == "system" and tokens[2] == "reset-configuration" then
		actionIndex = 2
	else
		for index = 2, #tokens do
			if actions[tokens[index]] then
				actionIndex = index
				break
			end
		end
	end
	if not actionIndex then
		return nil, `bad command name {tokens[1]}`
	end
	local menuParts = {}
	for index = 1, actionIndex - 1 do
		table.insert(menuParts, tokens[index])
	end
	local target = nil
	local params = {}
	for index = actionIndex + 1, #tokens do
		local key, value = string.match(tokens[index], "^([^=]+)=(.*)$")
		if key and value then
			params[key] = value
		elseif not target then
			target = tokens[index]
		end
	end
	return { menu = table.concat(menuParts, " "), action = tokens[actionIndex], target = target, params = params }, nil
end

return CliParser
