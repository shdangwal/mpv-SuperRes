````markdown
# mpv-SuperRes-Cycle

A versatile **mpv** Lua script that allows you to cycle through multiple AI upscaling and restoration shader chains with a single keypress. It manages GPU compilation lag automatically to ensure a smooth viewing experience.

---

## ✨ Features

- **One-Key Cycle:** Seamlessly switch between different visual profiles (e.g., Movie HQ, Anime, or Balanced) without restarting the player.
- **Auto-Sync Engine:** The script automatically pauses the video for 500ms when switching shaders. This allows your GPU to compile the complex AI math without causing the audio and video to go out of sync.
- **Window Manager Friendly:** Includes auto-downscaling logic to ensure that even if you use a tiling window manager (like Qtile, i3, or Sway), the shaders won't cause shimmering or artifacts when the window size doesn't perfectly match the video.

---

## 📂 Installation & Setup

### 1. Folder Structure

Ensure your `~/.config/mpv/shaders/` directory is organized as follows for the script to locate the files:

```text
~/.config/mpv/
├── scripts/
│   └── superres.lua
└── shaders/
    ├── Anime4K_v4.0/
    ├── ArtCNN/
    └── RAVU/
```
````

### 2. Configure Your Keybind

The script registers a command named `toggle_upscaler` but does **not** have a default key assigned.

**You must add a line to your `input.conf` file** to choose which key triggers the cycle. Open `~/.config/mpv/input.conf` and add a line with any keyboard input of your choice.

Example (using the `u` key):

```text
u script-binding toggle_upscaler
```

Example (using `CTRL+1`):

```text
CTRL+1 script-binding toggle_upscaler
```

---

## 🛠️ Shader Stack Requirements

For this script to function, you must place the `.glsl` or `.hook` files in the following directory structure inside your `~~/shaders/` folder:

| Mode          | Shaders Required                         | Source                                                                                      |
| :------------ | :--------------------------------------- | :------------------------------------------------------------------------------------------ |
| **Hybrid HQ** | `Anime4K_Restore_CNN_VL`, `ArtCNN_C4F32` | [Anime4K](https://github.com/bloc97/Anime4K) / [ArtCNN](https://github.com/Artoriuz/ArtCNN) |
| **Anime HQ**  | `Anime4K_Upscale_CNN_x2_VL`              | [Anime4K](https://github.com/bloc97/Anime4K)                                                |
| **RAVU**      | `ravu-lite-ar-r4.hook`                   | [bjin/mpv-prescalers](https://github.com/bjin/mpv-prescalers)                               |

---

## 🎮 The Upscaling Cycle

Pressing your chosen key cycles through these states:

1.  **HYBRID HQ:** Ideal for live-action movies and compressed web videos. It uses Anime4K to "clean" compression artifacts and ArtCNN to provide sharp edges.
2.  **Anime (Anime4K HQ):** Specifically tuned for animation. Uses high-quality neural network kernels to restore line art.
3.  **RAVU:** A clean, mathematical upscaler that is excellent for high-quality source files where you want a natural look.
4.  **OFF:** Clears all shaders and returns to default `mpv` scaling.

---

## 🛠️ How to Customize Your Shaders

You can update the script to use different shaders or higher/lower quality versions based on your specific use case or hardware.

### Swapping Shaders

1.  Open `superres.lua` in a text editor.
2.  Locate the shader tables at the top:
    - `local hybrid_shaders = { ... }`
    - `local anime4k_shaders = { ... }`
    - `local ravu_shaders = { ... }`
3.  Update the file paths to point to your preferred `.glsl` or `.hook` files.

### Use Case Recommendations

- **For High-End GPUs:** Use "VL" (Very Large) variants of Anime4K and `ArtCNN_C4F32.glsl`.
- **For Mid-Range/Laptops:** Swap for "L" (Large) or "M" (Medium) variants to prevent frame drops.
- **For Realistic Content:** If you prefer FSRCNNX over ArtCNN, simply replace the ArtCNN path in the `hybrid_shaders` table with your FSRCNNX path.

---

## ⚡ Performance Optimization

To get the most out of these AI shaders, it is recommended to add these lines to your `mpv.conf`:

```text
vo=gpu-next
gpu-api=vulkan  # Use 'opengl' if your drivers prefer it
hwdec=auto-safe # Offloads decoding to free up the GPU for shaders
```

### NVIDIA Linux Cache

If you are on Linux with an NVIDIA GPU, enabling the shader cache will make the "Auto-Sync" almost instantaneous after the first run. Add this to your `.bashrc` or `.zshrc`:

```bash
export __GL_SHADER_DISK_CACHE=1
export __GL_SHADER_DISK_CACHE_SIZE=1073741824 # 1GB
```

---

## 📜 License

MIT

```

```
