local mp = require("mp")

-- State Machine: 0 = Off, 1 = Live Action, 2 = Anime
local state = 0

-- THE HYBRID: The best for compressed web videos/movies
local hybrid_shaders = {
	"~~/shaders/Anime4K_v4.0/Anime4K_Clamp_Highlights.glsl",
	"~~/shaders/Anime4K_v4.0/Anime4K_Restore_CNN_VL.glsl", -- Cleaning pass
	"~~/shaders/ArtCNN/ArtCNN_C4F32.glsl", -- Quality Upscale
	"~~/shaders/Anime4K_v4.0/Anime4K_AutoDownscalePre_x2.glsl", -- Handle Qtile sizing
	"~~/shaders/Anime4K_v4.0/Anime4K_AutoDownscalePre_x4.glsl",
}

-- The Anime4K Mode A Chain (Highest Quality)
local anime4k_shaders = {
	"~~/shaders/Anime4K_v4.0/Anime4K_Clamp_Highlights.glsl",
	"~~/shaders/Anime4K_v4.0/Anime4K_Restore_CNN_VL.glsl",
	"~~/shaders/Anime4K_v4.0/Anime4K_Upscale_CNN_x2_VL.glsl",
	"~~/shaders/Anime4K_v4.0/Anime4K_AutoDownscalePre_x2.glsl",
	"~~/shaders/Anime4K_v4.0/Anime4K_AutoDownscalePre_x4.glsl",
	"~~/shaders/Anime4K_v4.0/Anime4K_Upscale_CNN_x2_M.glsl",
}

-- The single FSRCNNX shader (Live Action)
local ravu_shaders = {
	"~~/shaders/RAVU/ravu-lite-ar-r4.hook",
}

local function apply_and_sync(shader_list, label)
	-- 1. Momentarily pause to prevent A/V desync
	local was_paused = mp.get_property_native("pause")
	mp.set_property_native("pause", true)

	-- 2. Inject the shaders
	mp.set_property_native("glsl-shaders", shader_list)
	mp.osd_message("SuperRes: " .. label, 2)

	-- 3. Wait 0.5s for GPU compilation, then resume if it wasn't paused by user
	mp.add_timeout(0.5, function()
		if not was_paused then
			mp.set_property_native("pause", false)
		end
	end)
end

local function toggle_upscaler()
	-- Advance the state by 1, wrapping back to 0 after 2
	state = (state + 1) % 4

	if state == 0 then
		-- Clear all shaders
		mp.set_property_native("glsl-shaders", {})
		mp.osd_message("SuperRes: OFF", 2)
	elseif state == 1 then
		-- Apply ArtCNN
		apply_and_sync(hybrid_shaders, "HYBRID HQ (Clean + Sharp)")
	elseif state == 2 then
		-- Apply the full Anime4K chain
		apply_and_sync(anime4k_shaders, "Anime (Anime4K HQ)")
	elseif state == 3 then
		apply_and_sync(ravu_shaders, "Balanced")
	end
end

-- Keybind: Press 'CTRL + 1' to toggle FSRCNNX
mp.add_key_binding(nil, "toggle_upscaler", toggle_upscaler)
