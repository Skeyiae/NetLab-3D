--!strict
local UIKit = require(script.Parent.Parent.Parent.UI.UIKit)
local Theme = require(script.Parent.Parent.Parent.UI.Theme)
local NetBridge = require(script.Parent.Parent.Parent.Net.NetBridge)
local BrowserApp = {}

type Context = { seatNumber: number }

function BrowserApp.render(container: Frame, context: Context): ()
	local address = UIKit.box(container, "Address", "Alamat situs *.test", {
		Position = UDim2.new(0.02, 0, 0.03, 0),
		Size = UDim2.new(0.76, -8, 0.13, 0),
	})
	local open = UIKit.button(container, "Open", "Buka", {
		Position = UDim2.new(0.8, 0, 0.03, 0),
		Size = UDim2.new(0.18, 0, 0.13, 0),
	})
	local page = UIKit.panel(container, "Page", {
		Position = UDim2.fromScale(0.02, 0.2),
		Size = UDim2.fromScale(0.96, 0.77),
	})
	local message = UIKit.label(page, "Result", "Masukkan alamat *.test lalu pilih Buka.", {
		Position = UDim2.fromScale(0.05, 0.08),
		Size = UDim2.fromScale(0.9, 0.82),
		TextSize = 18,
		TextYAlignment = Enum.TextYAlignment.Top,
	})
	local function submit()
		local url = string.gsub(address.Text, "^%s*(.-)%s*$", "%1")
		if url == "" then
			message.Text = "Alamat belum diisi."
			message.TextColor3 = Theme.Warning
			return
		end
		message.Text = "Meminta halaman ke server simulasi…"
		message.TextColor3 = Theme.Muted
		task.spawn(function()
			local result = NetBridge.invokeAction({
				kind = "host",
				hostId = "pc" .. tostring(context.seatNumber),
				op = "browse",
				params = { url = url },
			})
			message.Text = if typeof(result.output) == "string" then result.output else (result.error or "Tidak ada hasil dari server.")
			message.TextColor3 = if result.ok then Theme.Success else Theme.Text
		end)
	end
	open.Activated:Connect(submit)
	address.FocusLost:Connect(function(enterPressed: boolean)
		if enterPressed then
			submit()
		end
	end)
end

return BrowserApp
